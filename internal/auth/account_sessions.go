package auth

import (
	"context"
	"crypto/hmac"
	"database/sql"
	"errors"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/ratelimit"
	"github.com/NeoLabs-Systems/neolabs-go/sessionx"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

const browserSessionLifetime = 30 * 24 * time.Hour

// recordSession lists the browser session under the account, so it can be
// shown and revoked without storing its id in readable form.
func (h *Handler) recordSession(r *http.Request, userID int64, session *sessionx.Session) error {
	_, err := h.db.ExecContext(r.Context(), `INSERT INTO user_sessions (user_id, session_hash, ip_address, user_agent, expires_at)
		VALUES (?, ?, ?, ?, ?) ON CONFLICT(session_hash) DO UPDATE SET ip_address = excluded.ip_address, user_agent = excluded.user_agent,
		last_seen_at = datetime('now'), expires_at = excluded.expires_at`, userID, sessionx.HashID(h.secret, session.ID()),
		nullableText(ratelimit.ClientIP(r)), truncateRunes(r.UserAgent(), 500),
		h.now().Add(browserSessionLifetime).UTC().Format("2006-01-02T15:04:05.000Z"))
	return err
}

// recordingSession lists the browser session under the account before the
// list is read; a phone app request carries no session anybody signed in to.
func (h *Handler) recordingSession(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		identity, _ := CurrentIdentity(r)
		if session := sessionx.FromContext(r.Context()); !identity.IsDevice && session != nil {
			if err := h.recordSession(r, identity.UserID, session); err != nil {
				writeError(w, http.StatusInternalServerError, "Could not read sessions", "INTERNAL_ERROR")
				return
			}
		}
		next.ServeHTTP(w, r)
	})
}

// devicePrefix marks the phone app's token as the caller's "session".
const devicePrefix = "device:"

// currentSession names the caller for the session list: the browser's
// session id, or the phone app's device token.
func (h *Handler) currentSession(r *http.Request) string {
	if identity, ok := IdentityFromContext(r.Context()); ok && identity.IsDevice {
		return devicePrefix + strconv.FormatInt(identity.DeviceID, 10)
	}
	if session := sessionx.FromContext(r.Context()); session != nil {
		return session.ID()
	}
	return ""
}

// accountSessions keeps NeoCloud's user_sessions records behind the shared
// session routes.
type accountSessions struct{ h *Handler }

func (s accountSessions) currentHash(current string) string {
	if current == "" || strings.HasPrefix(current, devicePrefix) {
		return ""
	}
	return sessionx.HashID(s.h.secret, current)
}

func (s accountSessions) List(ctx context.Context, user userid.ID, current string) ([]account.Session, error) {
	rows, err := s.h.db.QueryContext(ctx, `SELECT id, session_hash, ip_address, user_agent, created_at, last_seen_at, expires_at
		FROM user_sessions WHERE user_id = ? AND revoked_at IS NULL
		AND (expires_at IS NULL OR datetime(expires_at) > datetime('now'))
		ORDER BY datetime(last_seen_at) DESC, id DESC`, accountID(user))
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	currentHash := s.currentHash(current)
	sessions := make([]account.Session, 0)
	for rows.Next() {
		var id int64
		var item account.Session
		var hash string
		var ip, agent, expiresAt sql.NullString
		if err := rows.Scan(&id, &hash, &ip, &agent, &item.CreatedAt, &item.LastSeenAt, &expiresAt); err != nil {
			return nil, err
		}
		item.ID = strconv.FormatInt(id, 10)
		item.Current = currentHash != "" && hmac.Equal([]byte(hash), []byte(currentHash))
		item.IPAddress, item.UserAgent, item.ExpiresAt = ip.String, agent.String, expiresAt.String
		sessions = append(sessions, item)
	}
	return sessions, rows.Err()
}

func (s accountSessions) Revoke(ctx context.Context, user userid.ID, id, current string) error {
	recordID, err := strconv.ParseInt(id, 10, 64)
	if err != nil || recordID < 1 {
		return &account.Error{Status: http.StatusBadRequest, Code: "INVALID_ID", Message: "Invalid session id"}
	}
	tx, err := s.h.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	var hash string
	err = tx.QueryRowContext(ctx, `SELECT session_hash FROM user_sessions
		WHERE id = ? AND user_id = ? AND revoked_at IS NULL`, recordID, accountID(user)).Scan(&hash)
	if errors.Is(err, sql.ErrNoRows) {
		return account.ErrSessionNotFound
	}
	if err != nil {
		return err
	}
	if currentHash := s.currentHash(current); currentHash != "" && hmac.Equal([]byte(hash), []byte(currentHash)) {
		return account.ErrCurrentSession
	}
	rows, err := tx.QueryContext(ctx, `SELECT sid FROM sessions`)
	if err != nil {
		return err
	}
	var matching []string
	for rows.Next() {
		var sid string
		if err := rows.Scan(&sid); err != nil {
			_ = rows.Close()
			return err
		}
		if hmac.Equal([]byte(sessionx.HashID(s.h.secret, sid)), []byte(hash)) {
			matching = append(matching, sid)
		}
	}
	if err := rows.Close(); err != nil {
		return err
	}
	for _, sid := range matching {
		if _, err := tx.ExecContext(ctx, `DELETE FROM sessions WHERE sid = ?`, sid); err != nil {
			return err
		}
	}
	if _, err := tx.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = datetime('now') WHERE id = ?`, recordID); err != nil {
		return err
	}
	return tx.Commit()
}

// RevokeAll signs out every other browser, device, app password and connected
// app; the caller stays signed in.
func (s accountSessions) RevokeAll(ctx context.Context, user userid.ID, keep string) error {
	userID := accountID(user)
	keepSID, keepHash, keepDevice := "", "", int64(0)
	if device, ok := strings.CutPrefix(keep, devicePrefix); ok {
		keepDevice, _ = strconv.ParseInt(device, 10, 64)
	} else if keep != "" {
		keepSID, keepHash = keep, s.currentHash(keep)
	}
	tx, err := s.h.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if err := RevokeCredentials(ctx, tx, userID, keepSID, keepHash, keepDevice); err != nil {
		return err
	}
	if err := tx.Commit(); err != nil {
		return err
	}
	s.h.cancelDeviceHandoffs(ctx, userID, 0, keepDevice)
	return nil
}

func nullableText(value string) any {
	if value == "" {
		return nil
	}
	return value
}
