package sync

import (
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// A synced file whose name became a folder in the cloud makes way for it;
// the old file goes to the local trash.
func TestFileReplacedByFolderInTheCloud(t *testing.T) {
	srv := newFakeServer(t)
	srv.put("Shared/notes", "old file")
	srv.put("Shared/keep.txt", "keep")
	h := newHarness(t, srv, config.Both)
	h.mustSync()
	srv.del("Shared/notes")
	srv.put("Shared/notes/today.txt", "new file")
	h.mustSync()
	if got := h.read("notes/today.txt"); got != "new file" {
		t.Fatalf("notes/today.txt holds %q", got)
	}
	if got := h.trashed()["notes"]; got != "old file" {
		t.Fatalf("the replaced file is not in the trash: %v", h.trashed())
	}
	h.mustSync()
	if srv.lookup("Shared/notes/today.txt") == nil {
		t.Fatal("the new folder was lost in the cloud")
	}
}
