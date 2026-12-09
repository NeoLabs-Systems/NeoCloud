package application

import (
	"context"
	"database/sql"
	"log/slog"
	"net/http"

	"github.com/NeoLabs-Systems/neocloud/internal/ai"
	"github.com/NeoLabs-Systems/neocloud/internal/assistant"
	assistanttools "github.com/NeoLabs-Systems/neocloud/internal/assistant/tools"
	"github.com/NeoLabs-Systems/neocloud/internal/settings"
)

// mountAssistant serves the in-app assistant on mux. Its tools call mux
// itself as the signed-in person. Turning AI or the assistant off forgets the
// conversation.
func mountAssistant(mux *http.ServeMux, db *sql.DB, aiHandler *ai.Handler, settingsHandler *settings.Handler) {
	service := assistant.New(assistant.Options{
		Store: assistant.Store{DB: db},
		Gate:  aiHandler,
		Chat:  settingsHandler.ChatWithToolsForUserRole,
		Tools: assistanttools.Register,
	})
	service.SetAPI(mux)
	service.Routes(mux)
	settingsHandler.OnChange(func(ctx context.Context, userID int64, patch map[string]any) {
		if !turnsAssistantOff(patch) {
			return
		}
		if err := service.Forget(context.WithoutCancel(ctx), userID); err != nil {
			slog.Error("assistant: forget conversation", "error", err)
		}
	})
}

// turnsAssistantOff reports a settings patch that opts out of AI or switches
// the assistant off.
func turnsAssistantOff(patch map[string]any) bool {
	if optIn, ok := patch["ai_opt_in"].(bool); ok && !optIn {
		return true
	}
	features, _ := patch["ai_features"].(map[string]any)
	on, ok := features[ai.AssistantFeature].(bool)
	return ok && !on
}
