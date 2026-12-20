package sync

import (
	"net/http"
	"os"
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// An edit that reaches the server between the snapshot and the move of a
// renamed file is still downloaded.
func TestRemoteEditDuringLocalMoveIsDownloaded(t *testing.T) {
	srv := newFakeServer(t)
	srv.put("Shared/a.txt", "base")
	h := newHarness(t, srv, config.Both)
	h.mustSync()
	if err := os.Rename(h.path("a.txt"), h.path("b.txt")); err != nil {
		t.Fatal(err)
	}
	routes := srv.srv.Config.Handler
	edited := false
	srv.srv.Config.Handler = http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodPatch && !edited {
			edited = true
			srv.put("Shared/a.txt", "edited in the cloud")
		}
		routes.ServeHTTP(w, r)
	})
	h.mustSync()
	if !edited {
		t.Fatal("the rename was not sent as a move")
	}
	if got := h.read("b.txt"); got != "edited in the cloud" {
		t.Fatalf("b.txt holds %q, the edit was not downloaded", got)
	}
}
