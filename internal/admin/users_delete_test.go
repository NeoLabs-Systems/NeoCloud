package admin

import (
	"net/http"
	"testing"
)

// Deleting an account is the shared account deletion (auth tests cover its
// rules); this route only admits current admins to it.
func TestDeleteUserAdmitsOnlyAdmins(t *testing.T) {
	reached := 0
	_, mux := testHandlerDeleting(t, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		reached++
		w.WriteHeader(http.StatusOK)
	}))
	for _, p := range []testPrincipal{{ID: 2}, {ID: 1, Device: true, Platform: "linux"}} {
		if response := adminRequest(mux, p, http.MethodDelete, "/api/admin/users/2", ""); response.Code != http.StatusForbidden {
			t.Fatalf("%+v delete=%d %s", p, response.Code, response.Body.String())
		}
	}
	if reached != 0 {
		t.Fatal("a non-admin reached account deletion")
	}
	if response := adminRequest(mux, testPrincipal{ID: 1}, http.MethodDelete, "/api/admin/users/2", ""); response.Code != http.StatusOK || reached != 1 {
		t.Fatalf("admin delete=%d reached=%d", response.Code, reached)
	}
}
