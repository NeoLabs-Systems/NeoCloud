package sync

import (
	"log"
	"strings"
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// logFunc is a log target that hears every line.
type logFunc func(line string)

func (f logFunc) Write(line []byte) (int, error) {
	f(string(line))
	return len(line), nil
}

// A rename on the server never lands on a local file the scan did not see
// under that name, whether it was saved meanwhile or differs only by case.
func TestRemoteMoveNeverOverwritesALocalFile(t *testing.T) {
	kept := func(h *harness, want string) bool {
		for _, rel := range h.localFiles() {
			if h.read(rel) == want {
				return true
			}
		}
		return false
	}

	t.Run("saved during the pass", func(t *testing.T) {
		srv := newFakeServer(t)
		srv.put("Shared/a1.txt", "one")
		srv.put("Shared/a2.txt", "two")
		h := newHarness(t, srv, config.Both)
		h.mustSync()
		srv.rename("Shared/a1.txt", "b1.txt")
		srv.rename("Shared/a2.txt", "b2.txt")
		saved := false
		h.engine.log = log.New(logFunc(func(line string) {
			if !saved && strings.Contains(line, "moved a1.txt") {
				saved = true
				h.write("b2.txt", "written here meanwhile")
			}
		}), "", 0)
		h.mustSync()
		if !saved {
			t.Fatal("the first move was not followed")
		}
		if !kept(h, "written here meanwhile") {
			t.Fatalf("the local file was overwritten: %v", h.localFiles())
		}
		if !kept(h, "two") {
			t.Fatalf("the renamed file is missing: %v", h.localFiles())
		}
	})

	t.Run("edited file of another case", func(t *testing.T) {
		srv := newFakeServer(t)
		srv.put("Shared/a.txt", "a")
		srv.put("Shared/b.txt", "b")
		srv.put("Shared/keep.txt", "keep")
		h := newHarness(t, srv, config.Both)
		h.mustSync()
		srv.del("Shared/b.txt")
		srv.rename("Shared/a.txt", "B.txt")
		h.write("b.txt", "edited here")
		h.mustSync()
		if !kept(h, "edited here") {
			t.Fatalf("the local edit was overwritten: %v", h.localFiles())
		}
	})
}
