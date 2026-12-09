// Package tools registers every topic of the assistant. A topic is a package
// under tools/ with a Register function; add one here to offer it.
package tools

import (
	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools/files"
	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools/help"
	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools/review"
	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools/sharing"
	"github.com/NeoLabs-Systems/neocloud/internal/assistant/tools/signing"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

// Register adds all topics and their tools.
func Register(r *agent.Registry) {
	help.Register(r)
	files.Register(r)
	sharing.Register(r)
	review.Register(r)
	signing.Register(r)
}
