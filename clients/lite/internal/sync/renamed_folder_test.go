package sync

import (
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// A synced folder renamed on the server is followed; it is not a new one.
func TestRenamedFolderIsNotNew(t *testing.T) {
	one := 1
	for name, edit := range map[string]func(*config.Pair){
		"ask":  func(p *config.Pair) { p.NewFolders = config.NewFoldersAsk },
		"skip": func(p *config.Pair) { p.NewFolders = config.NewFoldersSkip },
		"big": func(p *config.Pair) {
			p.NewFolders, p.BigFolderPromptMB = config.NewFoldersSync, &one
		},
	} {
		t.Run(name, func(t *testing.T) {
			srv := newFakeServer(t)
			srv.put("Shared/Old/a.bin", string(make([]byte, 1<<20+1)))
			srv.put("Shared/keep.txt", "keep")
			h := newHarness(t, srv, config.Both)
			h.configure(edit)
			h.mustSync()
			srv.rename("Shared/Old", "Renamed")
			h.mustSync()
			if !h.exists("Renamed/a.bin") || h.exists("Old") {
				t.Errorf("rename not followed: %v", h.localFiles())
			}
			if trashed := h.trashed(); len(trashed) != 0 {
				t.Errorf("%d synced file(s) went to the trash", len(trashed))
			}
			if asks := h.engine.Status().PairState[h.pair.ID].NewFolders; len(asks) != 0 {
				t.Errorf("asked about a folder that already syncs: %v", asks)
			}
			if pair, _ := h.engine.cfg.Get().Pair(h.pair.ID); len(pair.ExcludePaths) != 0 {
				t.Errorf("excluded a folder that already syncs: %v", pair.ExcludePaths)
			}
		})
	}
}
