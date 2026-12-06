package auth

import (
	"encoding/json"
	"net/http"
	"strconv"

	"github.com/NeoLabs-Systems/neolabs-go/account"
)

func (h *Handler) redeemLoginLink(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Token string `json:"token"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "Invalid JSON request", "INVALID_JSON")
		return
	}
	prov := &account.AdminProvisioner{
		DB:        h.db,
		Directory: h.accountHandlers().Directory,
		Now:       h.now,
	}
	acc, err := prov.RedeemLoginLink(r.Context(), body.Token)
	if err != nil {
		account.WriteError(w, r, err)
		return
	}
	id, err := strconv.ParseInt(string(acc.ID), 10, 64)
	if err != nil {
		account.WriteError(w, r, account.ErrLoginLinkInvalid)
		return
	}
	u, ok := h.signInAccount(w, r, h.db, id)
	if !ok {
		return
	}
	var twoFactor int
	_ = h.db.QueryRowContext(r.Context(), `SELECT enabled FROM user_two_factor WHERE user_id = ?`, u.ID).Scan(&twoFactor)
	if twoFactor == 1 {
		h.establishPendingTwoFactor(w, r, u)
		return
	}
	h.establishSession(w, r, u, accountKey(u, ""))
}
