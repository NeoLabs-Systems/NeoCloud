package admin

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"net/http"
	"strings"

	requestauth "github.com/NeoLabs-Systems/neocloud/internal/auth"
	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/passhash"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

type cloudAdminDir struct{ db *sql.DB }

func (d cloudAdminDir) Account(ctx context.Context, id userid.ID) (account.Account, error) {
	n, err := id.Int64()
	if err != nil {
		return account.Account{}, account.ErrNotFound
	}
	var a account.Account
	var isAdmin int
	var email, verified, disabled sql.NullString
	err = d.db.QueryRowContext(ctx,
		`SELECT username, email, email_verified_at, is_admin, disabled_at FROM users WHERE id = ?`, n).
		Scan(&a.Username, &email, &verified, &isAdmin, &disabled)
	if errors.Is(err, sql.ErrNoRows) {
		return account.Account{}, account.ErrNotFound
	}
	if err != nil {
		return account.Account{}, err
	}
	a.ID = userid.FromInt(n)
	a.Email = email.String
	a.EmailVerified = verified.Valid
	a.Disabled = disabled.Valid
	a.Admin = isAdmin == 1 && !a.Disabled
	return a, nil
}

func (d cloudAdminDir) Lookup(ctx context.Context, login string) (account.Account, error) {
	var id int64
	err := d.db.QueryRowContext(ctx,
		`SELECT id FROM users WHERE LOWER(username) = LOWER(?) OR LOWER(email) = LOWER(?)`, login, login).Scan(&id)
	if errors.Is(err, sql.ErrNoRows) {
		return account.Account{}, account.ErrNotFound
	}
	if err != nil {
		return account.Account{}, err
	}
	return d.Account(ctx, userid.FromInt(id))
}

func (h *Handler) adminProvisionHandlers(actorID int64) *account.AdminHandlers {
	prov := &account.AdminProvisioner{
		DB:            h.db,
		Directory:     cloudAdminDir{h.db},
		RequireEmail:  false,
		LoginLinkPath: "/app/",
		HashPassword: func(password string) (string, error) {
			return passhash.Hash(password, passhash.DefaultCost)
		},
		ValidatePassword: func(password string, in account.CreateUserInput) error {
			status, message, code, valid := requestauth.ValidateNewPassword(in.Username, in.Email, password)
			if !valid {
				return &account.Error{Status: status, Code: code, Message: message}
			}
			return nil
		},
		InsertUser: func(ctx context.Context, in account.CreateUserInput, hash string, mustChange bool) (account.Account, any, error) {
			tx, err := h.db.BeginTx(ctx, nil)
			if err != nil {
				return account.Account{}, nil, fmt.Errorf("admin: begin create user: %w", err)
			}
			defer tx.Rollback()
			var exists int
			if err := tx.QueryRowContext(ctx, `SELECT 1 FROM users WHERE LOWER(username) = LOWER(?)`, in.Username).Scan(&exists); err == nil {
				return account.Account{}, nil, account.ErrUsernameTaken
			} else if !errors.Is(err, sql.ErrNoRows) {
				return account.Account{}, nil, err
			}
			if in.Email != "" {
				if err := tx.QueryRowContext(ctx, `SELECT 1 FROM users WHERE LOWER(email) = LOWER(?)`, in.Email).Scan(&exists); err == nil {
					return account.Account{}, nil, account.ErrEmailTaken
				} else if !errors.Is(err, sql.ErrNoRows) {
					return account.Account{}, nil, err
				}
			}
			isAdminInt := 0
			if in.Admin {
				isAdminInt = 1
			}
			mustFlag := 0
			if mustChange {
				mustFlag = 1
			}
			var emailVal any
			if in.Email != "" {
				emailVal = in.Email
			}
			res, err := tx.ExecContext(ctx,
				`INSERT INTO users (username, display_name, email, password, is_admin, must_change_password)
				 VALUES (?, ?, ?, ?, ?, ?)`,
				in.Username, in.DisplayName, emailVal, hash, isAdminInt, mustFlag)
			if err != nil {
				return account.Account{}, nil, fmt.Errorf("admin: insert user: %w", err)
			}
			id, err := res.LastInsertId()
			if err != nil {
				return account.Account{}, nil, err
			}
			if _, err := tx.ExecContext(ctx,
				`INSERT INTO access_audit_log(action, actor_user_id, subject_user_id, detail_json) VALUES('account.create', ?, ?, '{}')`,
				actorID, id); err != nil {
				return account.Account{}, nil, err
			}
			if err := tx.Commit(); err != nil {
				return account.Account{}, nil, err
			}
			acc := account.Account{ID: userid.FromInt(id), Username: in.Username, Email: in.Email, Admin: in.Admin}
			return acc, map[string]any{
				"id":                 id,
				"username":           in.Username,
				"displayName":        in.DisplayName,
				"email":              in.Email,
				"isAdmin":            in.Admin,
				"mustChangePassword": mustChange,
			}, nil
		},
		OnAudit: func(ctx context.Context, ev account.AdminEvent) {
			if ev.Action == account.AdminEventLoginLink {
				if targetID, err := ev.SubjectID.Int64(); err == nil {
					_, _ = h.db.ExecContext(ctx,
						`INSERT INTO access_audit_log(action, actor_user_id, subject_user_id, detail_json) VALUES('account.login_link', ?, ?, '{}')`,
						actorID, targetID)
				}
			}
		},
	}
	return &account.AdminHandlers{
		Provisioner: prov,
		Identify:    func(_ *http.Request) (userid.ID, bool) { return userid.FromInt(actorID), true },
		Origin: func(r *http.Request) string {
			scheme := "http"
			if r.TLS != nil || strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https") {
				scheme = "https"
			}
			return scheme + "://" + r.Host
		},
	}
}

func (h *Handler) createUser(w http.ResponseWriter, r *http.Request) {
	actorID, ok := h.authorize(w, r)
	if !ok {
		return
	}
	h.adminProvisionHandlers(actorID).CreateUser().ServeHTTP(w, r)
}

func (h *Handler) createUserLoginLink(w http.ResponseWriter, r *http.Request) {
	actorID, ok := h.authorize(w, r)
	if !ok {
		return
	}
	h.adminProvisionHandlers(actorID).CreateLoginLink().ServeHTTP(w, r)
}
