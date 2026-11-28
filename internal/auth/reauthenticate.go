package auth

import (
	"context"
	"database/sql"
	"errors"
	"net/http"
	"strings"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/passhash"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

// ConfirmIdentity rechecks a signed-in user's password and, when enabled,
// spends one current TOTP or recovery code (account.Reauth, throttled by the
// account's confirmation lockout).
func (h *Handler) ConfirmIdentity(ctx context.Context, userID int64, currentPassword, code string) error {
	return h.reauth.Confirm(ctx, userid.FromInt(userID), currentPassword, strings.TrimSpace(code), false)
}

// confirmPassword asks for the password alone, as a password change does.
func (h *Handler) confirmPassword(ctx context.Context, userID int64, password string) error {
	only := account.Reauth{Lockout: h.lockout, Verifier: someFactors{verifier{h}, true, false}}
	return only.Confirm(ctx, userid.FromInt(userID), password, "", false)
}

// confirmFactor asks for the current 2FA code alone; it passes when 2FA is off.
func (h *Handler) confirmFactor(ctx context.Context, userID int64, code string) error {
	only := account.Reauth{Lockout: h.lockout, Verifier: someFactors{verifier{h}, false, true}}
	return only.Confirm(ctx, userid.FromInt(userID), "", strings.TrimSpace(code), false)
}

// verifier checks NeoCloud's secrets without counting failures; Reauth does
// that.
type verifier struct{ h *Handler }

func (v verifier) Factors(ctx context.Context, id userid.ID) (account.Factors, error) {
	var enabled int
	err := v.h.db.QueryRowContext(ctx, `SELECT enabled FROM user_two_factor WHERE user_id=?`, accountID(id)).Scan(&enabled)
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return account.Factors{}, err
	}
	return account.Factors{Password: true, TwoFactor: enabled == 1}, nil
}

func (v verifier) CheckPassword(ctx context.Context, id userid.ID, password string) (bool, error) {
	var hash string
	err := v.h.db.QueryRowContext(ctx, `SELECT password FROM users WHERE id=?`, accountID(id)).Scan(&hash)
	if errors.Is(err, sql.ErrNoRows) {
		return false, nil
	}
	return err == nil && passhash.Verify(hash, password), err
}

func (v verifier) CheckCode(ctx context.Context, id userid.ID, code string) (bool, error) {
	return v.h.verifySecondFactor(ctx, accountID(id), code)
}

// someFactors narrows a verifier to the password or the code.
type someFactors struct {
	verifier
	password, code bool
}

func (s someFactors) Factors(ctx context.Context, id userid.ID) (account.Factors, error) {
	f, err := s.verifier.Factors(ctx, id)
	return account.Factors{Password: f.Password && s.password, TwoFactor: f.TwoFactor && s.code}, err
}

func writeConfirmError(w http.ResponseWriter, r *http.Request, err error) {
	if account.Describe(err).Status >= http.StatusInternalServerError {
		writeError(w, http.StatusInternalServerError, "Could not verify identity", "INTERNAL_ERROR")
		return
	}
	account.WriteError(w, r, err)
}

// confirmIdentity is ConfirmIdentity for a handler: it answers the refusal.
func (h *Handler) confirmIdentity(w http.ResponseWriter, r *http.Request, userID int64, password, code string) bool {
	if err := h.ConfirmIdentity(r.Context(), userID, password, code); err != nil {
		writeConfirmError(w, r, err)
		return false
	}
	return true
}
