package assistant

import (
	"context"
	"errors"

	"github.com/NeoLabs-Systems/neolabs-go/llm"
)

// role is the model role the assistant thinks with.
const role = "smart"

// model answers through the account's smart model. Every turn checks the AI
// policy again, so turning AI or the assistant off, or the budget running out,
// stops a run at its next turn; the call itself is metered as "assistant".
type model struct {
	s      *Service
	userID int64
}

func (m model) Chat(ctx context.Context, msgs []llm.Message, tools []llm.Tool) (*llm.Result, error) {
	if err := m.s.opts.Gate.CheckAssistantTurn(ctx, m.userID); err != nil {
		return nil, friendly(err)
	}
	result, err := m.s.opts.Chat(ctx, m.userID, Feature, role, msgs, tools)
	if err != nil {
		if ctx.Err() != nil {
			return nil, errors.New("Stopped.")
		}
		return nil, friendly(err)
	}
	return result, nil
}

// friendly is the refusal as the person reads it in the chat; provider
// details stay in the server log.
func friendly(err error) error {
	_, message, _ := refusalOf(err)
	return errors.New(message)
}
