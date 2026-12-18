package sync

import (
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// A file trashed earlier in the day may have the name of a folder whose
// files go to the trash later that day.
func TestTrashFolderNamedLikeTrashedFile(t *testing.T) {
	setup := func(t *testing.T) *harness {
		srv := newFakeServer(t)
		srv.put("Shared/keep.txt", "keep")
		srv.put("Shared/a", "was a file")
		h := newHarness(t, srv, config.Both)
		h.mustSync()
		srv.del("Shared/a")
		h.mustSync()
		if h.trashed()["a"] != "was a file" {
			t.Fatalf("trash after the first deletion: %v", h.trashed())
		}
		srv.put("Shared/a/b.txt", "in the folder")
		srv.put("Shared/a/c.txt", "stays")
		h.mustSync()
		return h
	}

	t.Run("deleted file", func(t *testing.T) {
		h := setup(t)
		h.srv.del("Shared/a/b.txt")
		h.mustSync()
		if h.exists("a/b.txt") {
			t.Error("a/b.txt was deleted in the cloud but is still here")
		}
		if trash := h.trashed(); trash["a"] != "was a file" || trash["a 2/b.txt"] != "in the folder" {
			t.Errorf("trash: %v", trash)
		}
	})

	t.Run("cloud version that lost a conflict", func(t *testing.T) {
		h := setup(t)
		h.configure(func(p *config.Pair) { p.Conflict = config.ConflictPreferLocal })
		h.write("a/b.txt", "local edit")
		h.srv.put("Shared/a/b.txt", "remote edit")
		h.mustSync()
		if got := remoteContent(h, "Shared/a/b.txt"); got != "local edit" {
			t.Errorf("cloud has %q", got)
		}
		if trash := h.trashed(); trash["a 2/b.txt"] != "remote edit" {
			t.Errorf("trash: %v", trash)
		}
	})
}
