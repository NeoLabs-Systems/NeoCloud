package assistant

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"strconv"

	requestauth "github.com/NeoLabs-Systems/neocloud/internal/auth"
	"github.com/NeoLabs-Systems/neocloud/internal/settings"
	"github.com/NeoLabs-Systems/neolabs-go/agent/host"
	"github.com/NeoLabs-Systems/neolabs-go/apperr"
	"github.com/NeoLabs-Systems/neolabs-go/httpx"
)

// caller is the signed-in account, from a browser or the phone app (desktop
// tokens don't reach AI). Starting a run also needs the assistant to be
// available for the account right now.
func (s *Service) caller(r *http.Request, use bool) (host.Key, error) {
	identity, ok := requestauth.IdentityFromContext(r.Context())
	if !ok {
		return host.Key{}, apperr.New(http.StatusUnauthorized, "Unauthorized", "UNAUTHORIZED")
	}
	if identity.IsDevice && identity.Platform != "android" && identity.Platform != "ios" {
		return host.Key{}, apperr.New(http.StatusForbidden, "Use a browser or the NeoCloud phone app for this.", "PHONE_REQUIRED")
	}
	if use {
		if err := s.opts.Gate.CheckAssistant(r.Context(), identity.UserID); err != nil {
			return host.Key{}, err
		}
	}
	return keyOf(identity.UserID), nil
}

// guard is what tools check a node with before its name or content reaches
// the model.
func (s *Service) guard(r *http.Request) func(context.Context, string) error {
	identity, _ := requestauth.IdentityFromContext(r.Context())
	return func(ctx context.Context, nodeID string) error {
		return s.opts.Gate.CheckNode(ctx, identity.UserID, nodeID)
	}
}

// statusError is a refusal that knows its status and code (ai.Error).
type statusError interface {
	error
	HTTPStatus() int
	ErrorCode() string
}

// writeError answers in NeoCloud's error shape: {"error": message, "code"}.
func writeError(w http.ResponseWriter, _ *http.Request, err error) {
	status, message, code := refusalOf(err)
	if status >= http.StatusInternalServerError && code == "INTERNAL_ERROR" {
		slog.Error("assistant request failed", "error", err)
	}
	if e, ok := apperr.As(err); ok && e.RetryAfter > 0 {
		w.Header().Set("Retry-After", strconv.Itoa(e.RetryAfter))
	}
	httpx.WriteJSON(w, status, map[string]string{"error": message, "code": code})
}

// refusalOf words any refusal for a client; unknown errors stay generic.
func refusalOf(err error) (status int, message, code string) {
	var refusal statusError
	var chat *settings.AIChatError
	switch e, ok := apperr.As(err); {
	case ok:
		return e.Status, e.Message, e.Code
	case errors.As(err, &refusal):
		return refusal.HTTPStatus(), refusal.Error(), refusal.ErrorCode()
	case errors.As(err, &chat):
		message := settings.AIErrorMessage(err)
		if message == "" {
			message = "The AI model could not answer. Try again in a moment."
		}
		return settings.AIErrorStatus(err), message, settings.AIChatErrorCode(err)
	}
	return http.StatusInternalServerError, "Something went wrong.", "INTERNAL_ERROR"
}
