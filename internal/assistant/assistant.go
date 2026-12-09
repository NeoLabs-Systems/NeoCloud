// Package assistant is NeoCloud's in-app assistant: a chat that answers
// questions about NeoCloud and the person's own files, and makes changes for
// them after they approve each one.
//
// The loop is neolabs-go/agent and the conversation API is neolabs-go's
// agent/host. It shows only to people with AI on, opted in, the assistant
// switch on and a smart model that can call tools (ai.CheckAssistant), and
// each turn is metered against their AI budget like every other AI feature.
// Tools live in tools/<topic> and call NeoCloud's own /api handlers in
// process as the signed-in person; anything a model reads goes through the
// AI policy first, so vault content and folders excluded from AI never reach
// it.
package assistant

import (
	"context"
	"log/slog"
	"net/http"
	"strconv"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
	"github.com/NeoLabs-Systems/neolabs-go/agent/host"
	"github.com/NeoLabs-Systems/neolabs-go/llm"
)

// Feature is the name its usage is metered under.
const Feature = "assistant"

// Gate is the AI policy the assistant runs under (ai.Handler).
type Gate interface {
	CheckAssistant(ctx context.Context, userID int64) error
	CheckAssistantTurn(ctx context.Context, userID int64) error
	CheckNode(ctx context.Context, userID int64, nodeID string) error
}

// Chat runs one tool-calling turn on the account's model for a role
// (settings.Handler.ChatWithToolsForUserRole).
type Chat func(ctx context.Context, userID int64, feature, role string, messages []llm.Message, tools []llm.Tool) (*llm.Result, error)

// Options wire the service.
type Options struct {
	Store host.Store
	Gate  Gate
	Chat  Chat
	// Tools registers every topic's tools.
	Tools func(*agent.Registry)
	Log   *slog.Logger
	Now   func() time.Time
}

// Service is the assistant of the running server.
type Service struct {
	opts Options
	api  http.Handler
	host *host.Host
}

// New builds the service; SetAPI must follow before the first run.
func New(opts Options) *Service {
	if opts.Now == nil {
		opts.Now = time.Now
	}
	if opts.Log == nil {
		opts.Log = slog.Default()
	}
	tools := agent.NewRegistry()
	if opts.Tools != nil {
		opts.Tools(tools)
	}
	s := &Service{opts: opts}
	s.host = host.New(host.Options{
		Tools:  tools,
		Caller: s.caller,
		Model: func(_ *http.Request, key host.Key) agent.Model {
			userID, _ := strconv.ParseInt(key.User, 10, 64)
			return model{s: s, userID: userID}
		},
		System: systemPrompt,
		RunContext: func(ctx context.Context, r *http.Request) context.Context {
			return kit.With(ctx, s.api, r, s.guard(r))
		},
		Store:      opts.Store,
		Catalogs:   catalogs,
		WriteError: writeError,
		Log:        opts.Log,
		Now:        opts.Now,
	})
	return s
}

// SetAPI is the API the tools call: the server's own routes, behind the
// identity the request already carries.
func (s *Service) SetAPI(api http.Handler) { s.api = api }

// Routes mounts the assistant API (see neolabs-go/agent/host).
func (s *Service) Routes(mux *http.ServeMux) { s.host.Routes(mux, "/api/assistant") }

// Forget deletes an account's conversation (opting out of AI, account removal).
func (s *Service) Forget(ctx context.Context, userID int64) error {
	return s.host.Forget(ctx, keyOf(userID))
}

func keyOf(userID int64) host.Key { return host.Key{User: strconv.FormatInt(userID, 10)} }
