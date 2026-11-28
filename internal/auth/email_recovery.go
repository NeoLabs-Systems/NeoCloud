package auth

import (
	"context"
	"database/sql"
	"errors"
	"log/slog"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/passhash"
	"github.com/NeoLabs-Systems/neolabs-go/servicemail"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

const anonymousMailMin = 350 * time.Millisecond

// recovery is the shared reset, confirmation and email-change flow under the
// live mail settings.
func (h *Handler) recovery() *account.Recovery {
	settings := h.emailSettings()
	r := &account.Recovery{
		DB: h.db, Directory: directory{h},
		ResetPath: "/api/auth/password/reset", ConfirmPath: "/api/auth/email/confirm",
		TTL: h.signupTTL(), RequireChangeConfirmation: settings.EmailChangeConfirmationRequired,
		SignupPending: func(ctx context.Context, id userid.ID) (bool, error) {
			return settings.SignupConfirmationRequired && h.awaitingSignupConfirmation(ctx, accountID(id)), nil
		},
		// A token left over from when confirmation was required must not
		// suppress recovery after the operator turned that policy off.
		CanReset: func(a account.Account) bool {
			return !settings.SignupConfirmationRequired || !h.awaitingSignupConfirmation(context.Background(), accountID(a.ID))
		},
		SetPassword: h.setResetPassword,
		Changed:     h.accountChanged,
		Attempts:    h.resetAttempts,
	}
	if settings.Configured && h.accountMail != nil {
		mail := h.accountMail
		r.Mailer, r.PublicURL = mail, mail.PublicURL()
		r.MessagesFor = func(ctx context.Context) account.Messages { return mail.Messages(contextLanguage(ctx)) }
	}
	return r
}

func (h *Handler) awaitingSignupConfirmation(ctx context.Context, userID int64) bool {
	var exists int
	err := h.db.QueryRowContext(ctx, `SELECT 1 FROM user_email_tokens WHERE user_id = ? AND type = ? AND consumed_at IS NULL LIMIT 1`, userID, account.TokenSignup).Scan(&exists)
	return err == nil
}

// setResetPassword stores a password chosen through a reset link, in the
// transaction that spends the link: a refused password rolls it back, so the
// same link can try again. Every credential of the account ends with it.
func (h *Handler) setResetPassword(ctx context.Context, tx *sql.Tx, id userid.ID, password string) error {
	userID := accountID(id)
	var username, email string
	if err := tx.QueryRowContext(ctx, `SELECT username, COALESCE(email, '') FROM users WHERE id = ?`, userID).Scan(&username, &email); err != nil {
		return err
	}
	if err := h.validatePassword(username, email, password); err != nil {
		var weak authError
		if errors.As(err, &weak) {
			return &account.Error{Status: weak.status, Code: weak.code, Message: weak.message}
		}
		return err
	}
	hash, err := passhash.Hash(password, passhash.DefaultCost)
	if err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `UPDATE users SET password = ?, email_verified_at = COALESCE(email_verified_at, datetime('now')) WHERE id = ?`, hash, userID); err != nil {
		return err
	}
	if err := RevokeCredentials(ctx, tx, userID, "", "", 0); err != nil {
		return err
	}
	uid := strconv.FormatInt(userID, 10)
	_, err = tx.ExecContext(ctx, `DELETE FROM login_failures WHERE account_key IN (?, ?)`, "user:"+uid, "confirm:user:"+uid)
	return err
}

// accountChanged sends the notices of a committed reset or address change.
func (h *Handler) accountChanged(ctx context.Context, e account.Event) {
	language := contextLanguage(ctx)
	switch e.Kind {
	case account.PasswordReset:
		h.cancelDeviceHandoffs(ctx, accountID(e.Account.ID), 0, 0)
		h.noticePasswordChanged(e.Account.Username, e.Email, language)
	case account.EmailChanged:
		if e.Account.Email != "" && !strings.EqualFold(e.Account.Email, e.Email) {
			h.notifyEmailChange(e.Account.Username, e.Account.Email, e.Email, language)
		}
	}
}

func (h *Handler) anonymousMessage(r *http.Request, kind string) string {
	brand, german := h.emailBrand(), requestLanguage(r) == "de"
	switch {
	case kind == account.TokenSignup && german:
		return "Wartet dieses Konto auf die Bestätigung, schickt " + brand + " einen neuen Bestätigungslink."
	case kind == account.TokenSignup:
		return "If that account is waiting for confirmation, " + brand + " sends a new confirmation link."
	case german:
		return "Hat dieses Konto eine bestätigte E-Mail, schickt " + brand + " einen Link zum Zurücksetzen des Passworts."
	}
	return "If that account has a confirmed email, " + brand + " will send a password reset link."
}

// emailChanged answers PUT /api/account/email with the account, plus the
// address waiting for its link.
func (h *Handler) emailChanged(w http.ResponseWriter, r *http.Request, a account.Account, pending string) {
	extra := map[string]any{}
	if pending != "" {
		extra = map[string]any{"emailChangePending": true, "pendingEmail": pending}
	}
	writeAccountPayload(w, r, h, accountID(a.ID), http.StatusOK, extra)
}

func writeAccountPayload(w http.ResponseWriter, r *http.Request, h *Handler, userID int64, status int, extra map[string]any) {
	u, err := h.loadUser(r.Context(), userID)
	if err != nil || u == nil {
		writeError(w, http.StatusInternalServerError, "Could not read account", "INTERNAL_ERROR")
		return
	}
	payload, err := h.payload(r.Context(), u)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "Could not read account", "INTERNAL_ERROR")
		return
	}
	result := map[string]any{"user": payload}
	for key, value := range extra {
		result[key] = value
	}
	writeJSON(w, status, result)
}

func (h *Handler) notifyEmailChange(username, oldEmail, newEmail, language string) {
	if h.sendEmailChangedNotice == nil && h.sendEmailChangedNewNotice == nil {
		return
	}
	go func() {
		if h.sendEmailChangedNotice != nil {
			if err := h.sendEmailChangedNotice(context.Background(), username, oldEmail, newEmail, language); err != nil {
				slog.Warn("email change notice failed", "error", err)
			}
		}
		if h.sendEmailChangedNewNotice != nil {
			if err := h.sendEmailChangedNewNotice(context.Background(), username, newEmail, language); err != nil {
				slog.Warn("email change confirmation notice failed", "error", err)
			}
		}
	}()
}

// liveToken reports whether a mailed link can still be used, for the pages a
// GET shows; it spends nothing.
func (h *Handler) liveToken(ctx context.Context, token string, types ...string) (bool, error) {
	row, err := servicemail.Tokens{DB: h.db}.Find(ctx, h.db, token, "")
	if err != nil || row == nil {
		return false, err
	}
	for _, typ := range types {
		if row.Type == typ {
			return true, nil
		}
	}
	return false, nil
}
