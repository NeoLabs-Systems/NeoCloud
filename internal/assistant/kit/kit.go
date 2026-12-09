// Package kit is what the assistant's tools share: calls into NeoCloud's own
// API as the signed-in person, the AI policy check for anything a model reads,
// argument helpers and number formats.
//
// Tools call the same /api handlers the apps use, in process, with the
// caller's identity already in the context. Validation, permissions and side
// effects therefore stay in one place, and a tool is a thin description
// around a route.
package kit

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
)

type ctxKey struct{}

// caller is who the tools act as: the API, the request the run started from
// (its identity, host and address) and the AI policy check.
type caller struct {
	api   http.Handler
	from  *http.Request
	guard func(context.Context, string) error
}

// With returns ctx whose tool calls go to api as the person of r. guard
// refuses nodes a model must not see.
func With(ctx context.Context, api http.Handler, r *http.Request, guard func(context.Context, string) error) context.Context {
	from := r.Clone(context.Background())
	from.Body = http.NoBody
	return context.WithValue(ctx, ctxKey{}, caller{api: api, from: from, guard: guard})
}

// APIError is a refusal from the API, worded for the model and the person.
type APIError struct {
	Status  int
	Code    string
	Message string
}

func (e *APIError) Error() string { return e.Message }

// IsStatus reports whether err is an API refusal with this status.
func IsStatus(err error, status int) bool {
	var apiErr *APIError
	return errors.As(err, &apiErr) && apiErr.Status == status
}

// Allowed refuses unless the node may reach the model: not in a vault, not in
// a folder excluded from AI, not trashed.
func Allowed(ctx context.Context, nodeID string) error {
	c, ok := ctx.Value(ctxKey{}).(caller)
	if !ok || c.guard == nil {
		return errors.New("kit: no caller in context")
	}
	return c.guard(ctx, nodeID)
}

// Visible keeps the items whose "id" (or idKey) passes Allowed.
func Visible(ctx context.Context, items []map[string]any, idKey string) []map[string]any {
	out := make([]map[string]any, 0, len(items))
	for _, item := range items {
		if Allowed(ctx, Str(item, idKey)) == nil {
			out = append(out, item)
		}
	}
	return out
}

// Call sends one request to the API and decodes the JSON answer. A body of nil
// sends none.
func Call(ctx context.Context, method, path string, body any) (any, error) {
	c, ok := ctx.Value(ctxKey{}).(caller)
	if !ok || c.api == nil {
		return nil, errors.New("kit: no caller in context")
	}
	var reader io.Reader = http.NoBody
	if body != nil {
		data, err := json.Marshal(body)
		if err != nil {
			return nil, err
		}
		reader = bytes.NewReader(data)
	}
	target, err := url.Parse(path)
	if err != nil {
		return nil, err
	}
	r := c.from.Clone(ctx)
	r.Method = method
	r.URL = target
	r.RequestURI = ""
	r.Body = io.NopCloser(reader)
	r.ContentLength = -1
	r.Header.Del("Content-Length")
	r.Header.Del("Content-Type")
	if body != nil {
		r.Header.Set("Content-Type", "application/json")
	}
	w := httptest.NewRecorder()
	c.api.ServeHTTP(w, r)
	var out any
	if w.Body.Len() > 0 {
		if err := json.Unmarshal(w.Body.Bytes(), &out); err != nil {
			return nil, fmt.Errorf("kit: %s %s answered %d with no JSON", method, target.Path, w.Code)
		}
	}
	if w.Code >= 400 {
		return nil, refusal(w.Code, out)
	}
	return out, nil
}

// Get is Call with GET and an optional query.
func Get(ctx context.Context, path string, query url.Values) (any, error) {
	if len(query) > 0 {
		path += "?" + query.Encode()
	}
	return Call(ctx, http.MethodGet, path, nil)
}

// refusal reads NeoCloud's error shape, {"error": message, "code"}, and the
// envelope shape {"error": {"message", "code"}}.
func refusal(status int, body any) error {
	m := Obj(body)
	message, code := Str(m, "error"), Str(m, "code")
	if envelope := Obj(m["error"]); envelope != nil {
		message, code = Str(envelope, "message"), Str(envelope, "code")
	}
	if message == "" {
		message = http.StatusText(status)
	}
	return &APIError{Status: status, Code: code, Message: message}
}

// Path joins escaped segments onto a route: Path("/api/nodes", id).
func Path(base string, segments ...string) string {
	var b strings.Builder
	b.WriteString(base)
	for _, segment := range segments {
		b.WriteByte('/')
		b.WriteString(url.PathEscape(segment))
	}
	return b.String()
}
