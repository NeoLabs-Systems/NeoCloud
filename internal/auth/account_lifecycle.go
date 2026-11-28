package auth

import (
	"context"
	"net/http"
	"strconv"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/servicemail"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

// The self-service account lifecycle (reset, email confirmation and change,
// export, deletion, sessions) runs on neolabs-go/account; this file connects
// it to NeoCloud's accounts and routes; its error envelope is NeoCloud's.

// AccountMail delivers the account emails of the shared flows in NeoCloud's
// wording, with links from the configured public URL.
type AccountMail interface {
	servicemail.Mailer
	PublicURL() string
	Messages(language string) account.Messages
}

type languageKey struct{}

// contextLanguage is the language of the request an account email answers.
func contextLanguage(ctx context.Context) string {
	language, _ := ctx.Value(languageKey{}).(string)
	return language
}

// shared serves a route with the shared account handlers. They are built per
// request so live mail settings apply, and the request's language travels
// with the context into mail sent in the background.
func (h *Handler) shared(route func(*account.Handlers) http.HandlerFunc) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ctx := context.WithValue(r.Context(), languageKey{}, requestLanguage(r))
		route(h.accountHandlers()).ServeHTTP(w, r.WithContext(ctx))
	})
}

// accountRoute admits a browser session or the phone app; desktop and lite
// tokens get PHONE_REQUIRED and WebDAV app passwords are no identity here.
func (h *Handler) accountRoute(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if _, _, ok := h.accountRequestUser(w, r); ok {
			next.ServeHTTP(w, r)
		}
	})
}

func (h *Handler) accountHandlers() *account.Handlers {
	return &account.Handlers{
		Directory: directory{h},
		Identify: func(r *http.Request) (userid.ID, bool) {
			identity, ok := CurrentIdentity(r)
			return userid.FromInt(identity.UserID), ok
		},
		CurrentSession:   h.currentSession,
		Reauth:           &h.reauth,
		Recovery:         h.recovery(),
		Pages:            mailPages{h},
		MinLatency:       anonymousMailMin,
		AnonymousMessage: h.anonymousMessage,
		Exporter:         h.exporter(),
		Deleter:          h.deleter(),
		Sessions:         accountSessions{h},
	}
}

func accountID(id userid.ID) int64 {
	n, _ := id.Int64()
	return n
}

// directory finds NeoCloud accounts for the shared flows.
type directory struct{ h *Handler }

func (d directory) Account(ctx context.Context, id userid.ID) (account.Account, error) {
	n, err := id.Int64()
	if err != nil {
		return account.Account{}, account.ErrNotFound
	}
	u, err := d.h.loadUser(ctx, n)
	return toAccount(u, err)
}

func (d directory) Lookup(ctx context.Context, login string) (account.Account, error) {
	return toAccount(d.h.findUser(ctx, login))
}

func toAccount(u *user, err error) (account.Account, error) {
	if err != nil {
		return account.Account{}, err
	}
	if u == nil {
		return account.Account{}, account.ErrNotFound
	}
	return account.Account{
		ID: userid.FromInt(u.ID), Username: u.Username, Email: u.Email.String, EmailVerified: u.EmailVerified.Valid,
		Admin: u.IsAdmin == 1 && !u.DisabledAt.Valid, Disabled: u.DisabledAt.Valid,
	}, nil
}

// AdminDeleteUser serves DELETE /api/admin/users/{id} once the admin routes
// admitted the caller: an admin deletes another account, never their own and
// never an admin's, and never the last admin.
func (h *Handler) AdminDeleteUser() http.Handler {
	return h.shared(func(a *account.Handlers) http.HandlerFunc {
		return a.AdminDeleteAccount(func(r *http.Request) (userid.ID, error) {
			id, err := strconv.ParseInt(r.PathValue("id"), 10, 64)
			if err != nil || id < 1 {
				return "", &account.Error{Status: http.StatusBadRequest, Code: "INVALID_ID", Message: "Invalid user id"}
			}
			return userid.FromInt(id), nil
		}, func(w http.ResponseWriter, _ *http.Request, _ *account.Deletion) {
			writeJSON(w, http.StatusOK, map[string]bool{"success": true})
		})
	})
}
