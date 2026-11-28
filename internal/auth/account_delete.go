package auth

import (
	"context"
	"database/sql"
	"errors"
	"net/http"
	"path/filepath"
	"strconv"

	"github.com/NeoLabs-Systems/neocloud/internal/accountdelete"
	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/sessionx"
	"github.com/NeoLabs-Systems/neolabs-go/userid"
)

// deleter erases accounts for self-service and admin deletion. An admin
// account is never deleted by another admin (the role goes first) and the
// last active admin never goes.
func (h *Handler) deleter() *account.Deleter {
	return &account.Deleter{
		DB: h.db, Rule: account.KeepLastAdmin, ProtectAdminTargets: true,
		OtherAdmins: func(ctx context.Context, tx *sql.Tx, id userid.ID) (int, error) {
			var n int
			err := tx.QueryRowContext(ctx, `SELECT COUNT(*) FROM users WHERE is_admin=1 AND disabled_at IS NULL AND id<>?`, accountID(id)).Scan(&n)
			return n, err
		},
		Before: []func(context.Context, *account.Deletion) error{h.stopForDeletion},
		Steps:  []account.Step{h.eraseAccount},
	}
}

// stopForDeletion stops the account's imports before anything is erased.
func (h *Handler) stopForDeletion(ctx context.Context, d *account.Deletion) error {
	if h.blobDir == "" || h.previewDir == "" || h.uploadTmpDir == "" {
		return errors.New("auth: account storage is not configured")
	}
	if h.stopAccount == nil {
		return nil
	}
	return h.stopAccount(ctx, accountID(d.Account.ID))
}

// eraseAccount removes the account's rows, then its blobs, previews and
// unfinished uploads, and tells former share partners.
func (h *Handler) eraseAccount(ctx context.Context, tx *sql.Tx, d *account.Deletion) error {
	userID := accountID(d.Account.ID)
	actor := userID
	if !d.Self() {
		actor = accountID(d.Actor)
	} else {
		var enabled int
		err := tx.QueryRowContext(ctx, `SELECT 1 FROM users WHERE id=? AND disabled_at IS NULL`, userID).Scan(&enabled)
		if errors.Is(err, sql.ErrNoRows) {
			return account.ErrUnauthorized
		}
		if err != nil {
			return err
		}
	}
	partners, err := accountdelete.SharePartners(ctx, tx, userID)
	if err != nil {
		return err
	}
	uploads, err := accountdelete.ListUploadIDs(ctx, tx, userID)
	if err != nil {
		return err
	}
	if err := accountdelete.DeleteRows(ctx, tx, userID, actor); err != nil {
		return err
	}
	uid := strconv.FormatInt(userID, 10)
	d.RemoveAfterCommit(h.blobDir, uid)
	d.RemoveAfterCommit(h.previewDir, uid)
	for _, upload := range uploads {
		if upload != "" && upload != "." && upload != ".." && filepath.Base(upload) == upload {
			d.RemoveAfterCommit(h.uploadTmpDir, filepath.Join("parts", upload))
		}
	}
	d.AfterCommit(func(context.Context) { accountdelete.NotifySharePartners(h.notify, partners) })
	return nil
}

// deletedSelf ends the browser session of an account that deleted itself.
func (h *Handler) deletedSelf(w http.ResponseWriter, r *http.Request, _ *account.Deletion) {
	if identity, _ := IdentityFromContext(r.Context()); !identity.IsDevice {
		if session := sessionx.FromContext(r.Context()); session != nil {
			session.Destroy()
		}
		http.SetCookie(w, &http.Cookie{Name: "neocloud.sid", Value: "", Path: "/", HttpOnly: true, SameSite: http.SameSiteLaxMode, Secure: h.requestSecure(r), MaxAge: -1})
	}
	writeJSON(w, http.StatusOK, map[string]bool{"success": true})
}
