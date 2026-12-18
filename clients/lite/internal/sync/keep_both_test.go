package sync

import (
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// "Keep both" keeps the cloud version even when its download is cut off
// after the local file moved aside.
func TestKeepBothSurvivesAFailedDownload(t *testing.T) {
	srv := newFakeServer(t)
	srv.put("Shared/doc.txt", "cloud version")
	h := newHarness(t, srv, config.Both)
	h.mustSync()
	h.write("doc.txt", "local version, longer")
	if err := h.engine.Resolve(h.pair.ID, "doc.txt", ResolveBoth); err != nil {
		t.Fatal(err)
	}
	srv.failContent = "doc.txt"
	_ = h.sync() // the download fails
	srv.failContent = ""
	h.mustSync()
	if srv.lookup("Shared/doc.txt") == nil {
		t.Fatal("the cloud version was deleted")
	}
	if got := h.read("doc.txt"); got != "cloud version" {
		t.Fatalf("doc.txt holds %q", got)
	}
	if files := h.localFiles(); len(files) != 2 {
		t.Fatalf("not both versions here: %v", files)
	}
}
