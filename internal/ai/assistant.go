package ai

import (
	"context"
	"errors"
	"net/http"
)

// The in-app assistant shows only to people it can work for: AI is on here,
// they opted in and kept the assistant switch on, the smart role has a model
// that can call tools, and this month's budget is not used up. One check
// serves the status the apps read and every request that starts a run, so
// hiding the launcher is never the only guard.

// AssistantFeature is the assistant's switch in ai_features.
const AssistantFeature = "assistant"

// AssistantState is whether the assistant can run for an account and, when it
// cannot, the refusal code that says why.
type AssistantState struct {
	Available bool   `json:"available"`
	Reason    string `json:"reason,omitempty"`
}

// noToolModel refuses when the smart model cannot call tools.
func noToolModel() error {
	return fail(http.StatusServiceUnavailable, "The assistant needs a smart AI model that can use tools. Pick another one in Settings › AI.", "AI_NO_TOOL_MODEL")
}

func modelsUnavailable() error {
	return fail(http.StatusServiceUnavailable, "No AI model is available for the assistant yet.", codeModelsUnavailable)
}

// assistantRefusal is why the assistant cannot run, or nil. smart is the
// resolved smart role.
func (h *Handler) assistantRefusal(ctx context.Context, userID int64, settings account, smart RoleStatus) error {
	if err := h.assertUsable(settings); err != nil {
		return err
	}
	if err := settings.assertFeature(AssistantFeature); err != nil {
		return err
	}
	if !smart.Ready {
		return modelsUnavailable()
	}
	if !smart.Tools {
		return noToolModel()
	}
	return h.assertWithinBudget(ctx, userID)
}

// stateOf turns a refusal into the state the apps read.
func stateOf(err error) (AssistantState, error) {
	if err == nil {
		return AssistantState{Available: true}, nil
	}
	var refusal *Error
	if errors.As(err, &refusal) {
		return AssistantState{Reason: refusal.Code}, nil
	}
	return AssistantState{}, err
}

// CheckAssistant is nil when the assistant can run for the account, else the
// refusal to answer with. It looks the smart model up, so it is for requests
// that start a run, not for every turn.
func (h *Handler) CheckAssistant(ctx context.Context, userID int64) error {
	settings, err := readSettings(ctx, h.db, userID)
	if err != nil {
		return err
	}
	if err = h.assertUsable(settings); err != nil {
		return err
	}
	smart := RoleStatus{}
	if h.options.ResolveRoles != nil {
		found, err := h.options.ResolveRoles(ctx, userID, settings.settings)
		if err != nil && !errors.Is(err, ErrModelsUnavailable) {
			return err
		}
		smart = found["smart"]
	}
	return h.assistantRefusal(ctx, userID, settings, smart)
}

// CheckAssistantTurn is the cheap check before each model turn of a run: AI
// still on, still opted in, the switch still on, budget left. A change in
// Settings or Admin stops a run at its next turn.
func (h *Handler) CheckAssistantTurn(ctx context.Context, userID int64) error {
	settings, err := readSettings(ctx, h.db, userID)
	if err != nil {
		return err
	}
	if err = h.assertUsable(settings); err != nil {
		return err
	}
	if err = settings.assertFeature(AssistantFeature); err != nil {
		return err
	}
	return h.assertWithinBudget(ctx, userID)
}

// CheckNode refuses unless the account's node may reach a model: not trashed,
// not vault content, not inside a folder excluded from AI.
func (h *Handler) CheckNode(ctx context.Context, userID int64, nodeID string) error {
	return assertAllowed(ctx, h.db, userID, nodeID)
}
