package assistant

import (
	"sort"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

// TestGermanCoversTools makes sure every step label, approval title and row
// label of the tools has a German entry.
func TestGermanCoversTools(t *testing.T) {
	de := catalogs["de"]
	registry := agent.NewRegistry()
	tools.Register(registry)
	var missing []string
	need := func(s string) {
		if s != "" && !de.Known(s) {
			missing = append(missing, s)
		}
	}
	for _, tool := range registry.Tools() {
		need(tool.Label)
		if tool.Confirm == nil {
			continue
		}
		args := map[string]any{}
		props, _ := tool.Params["properties"].(map[string]any)
		for name := range props {
			args[name] = "x"
		}
		confirm := tool.Confirm(args)
		need(confirm.Title)
		for _, row := range confirm.Rows {
			need(row.Label)
		}
	}
	if len(missing) > 0 {
		sort.Strings(missing)
		t.Fatalf("no German label for: %q", missing)
	}
	for in, want := range map[string]string{"Move Q3 report.pdf to trash": "Q3 report.pdf in den Papierkorb legen", "Move Q3": "Q3 verschieben", "12 items": "12 Elemente", "of no limit": "von unbegrenzt"} {
		if got := de.Text(in); got != want {
			t.Errorf("%q → %q, want %q", in, got, want)
		}
	}
}
