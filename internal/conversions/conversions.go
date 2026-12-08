// Package conversions serves file conversion to the apps: which formats a
// file can become, and jobs that convert files in the background and save
// the results next to them.
package conversions

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/convert"
	"github.com/NeoLabs-Systems/neocloud/internal/files"
	"github.com/NeoLabs-Systems/neolabs-go/httpx"
	"github.com/NeoLabs-Systems/neolabs-go/ratelimit"
)

// Files is the part of the file service conversions use.
type Files interface {
	OpenReadable(ctx context.Context, viewer int64, nodeID string) (files.ReadableFile, error)
	StoreGeneratedStream(ctx context.Context, userID int64, parentID, name string, size int64, content io.Reader) (files.GeneratedFile, error)
}

// Options wires the handler.
type Options struct {
	Files   Files
	Service *convert.Service
	// Notify pushes a live event to an account's open sessions.
	Notify func(userID int64, name string, data map[string]any)
	// ResolveUser names the signed-in account; ok is false for anyone else.
	ResolveUser func(r *http.Request) (userID int64, ok bool)
}

const (
	// MaxFilesPerRequest bounds one request.
	MaxFilesPerRequest = 50
	// maxOpenJobs bounds the queued and running jobs of one account.
	maxOpenJobs = 100
	// keepFinished is how long a finished job stays listed.
	keepFinished = time.Hour
	maxListed    = 200
)

// Handler serves /api/convert.
type Handler struct {
	opts Options
	mu   sync.Mutex
	jobs map[string]*job
	// base is cancelled when the server stops.
	base context.Context
}

// New makes the handler.
func New(ctx context.Context, opts Options) (*Handler, error) {
	if opts.Files == nil || opts.ResolveUser == nil {
		return nil, errors.New("conversions: files and a user resolver are required")
	}
	if opts.Service == nil {
		opts.Service = convert.Default()
	}
	if opts.Notify == nil {
		opts.Notify = func(int64, string, map[string]any) {}
	}
	return &Handler{opts: opts, jobs: map[string]*job{}, base: ctx}, nil
}

// Routes registers the routes.
func (h *Handler) Routes(mux *http.ServeMux) {
	general := ratelimit.New(ratelimit.Config{Window: 15 * time.Minute, Max: 3000,
		Message: map[string]string{"error": "Too many requests, try again later", "code": "RATE_LIMITED"}})
	starts := ratelimit.New(ratelimit.Config{Window: 15 * time.Minute, Max: 300,
		Message: map[string]string{"error": "Too many conversions, try again later", "code": "RATE_LIMITED"}})
	route := func(pattern string, handler func(http.ResponseWriter, *http.Request, int64), limits ...*ratelimit.Limiter) {
		var next http.Handler = http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			userID, ok := h.opts.ResolveUser(r)
			if !ok || userID < 1 {
				httpx.WriteJSON(w, http.StatusUnauthorized, map[string]string{"error": "Unauthorized", "code": "UNAUTHORIZED"})
				return
			}
			handler(w, r, userID)
		})
		for _, l := range limits {
			next = l.Middleware(next)
		}
		mux.Handle(pattern, general.Middleware(next))
	}
	route("GET /api/convert/formats", h.formats)
	route("GET /api/convert/files/{id}", h.fileTargets)
	route("GET /api/convert/jobs", h.list)
	route("POST /api/convert/jobs", h.start, starts)
	route("GET /api/convert/jobs/{id}", h.get)
	route("DELETE /api/convert/jobs/{id}", h.cancel)
}

// formatJSON is a format as the apps see it.
type formatJSON struct {
	ID     string `json:"id"`
	Label  string `json:"label"`
	Ext    string `json:"ext"`
	Family string `json:"family"`
}

// targetJSON is a format a file can become. Which tool does it is the
// server's business, not the user's.
type targetJSON struct {
	formatJSON
	// Fidelity: exact, layout (content kept, look may change) or text.
	Fidelity string `json:"fidelity"`
	// Archive: the result is a ZIP of several files (one per page).
	Archive bool `json:"archive,omitempty"`
}

func formatOf(f convert.Format) formatJSON {
	return formatJSON{ID: f.ID, Label: f.Label, Ext: f.Ext, Family: string(f.Family)}
}

func targetsOf(targets []convert.Target) []targetJSON {
	out := make([]targetJSON, 0, len(targets))
	for _, t := range targets {
		out = append(out, targetJSON{formatJSON: formatOf(t.Format), Fidelity: string(t.Fidelity), Archive: t.Archive})
	}
	return out
}

// formats lists every format and what each can become.
func (h *Handler) formats(w http.ResponseWriter, _ *http.Request, _ int64) {
	all := convert.Formats()
	list := make([]formatJSON, 0, len(all))
	for _, f := range all {
		list = append(list, formatOf(f))
	}
	routes := map[string][]targetJSON{}
	for from, targets := range h.opts.Service.Catalog() {
		routes[from] = targetsOf(targets)
	}
	httpx.WriteJSON(w, http.StatusOK, map[string]any{"formats": list, "targets": routes})
}

// fileTargets lists what one file can become.
func (h *Handler) fileTargets(w http.ResponseWriter, r *http.Request, userID int64) {
	file, err := h.opts.Files.OpenReadable(r.Context(), userID, r.PathValue("id"))
	if err != nil {
		writeErr(w, err)
		return
	}
	from, ok := convert.Detect(file.Name, file.MIME)
	body := map[string]any{"from": nil, "targets": []targetJSON{}, "tooLarge": false}
	if ok {
		body["from"] = formatOf(from)
		body["targets"] = targetsOf(h.opts.Service.Targets(from))
		body["tooLarge"] = file.Size > convert.MaxSourceBytes(from)
	}
	httpx.WriteJSON(w, http.StatusOK, body)
}

func (h *Handler) start(w http.ResponseWriter, r *http.Request, userID int64) {
	var input struct {
		NodeIDs []string `json:"nodeIds"`
		Target  string   `json:"target"`
	}
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 64<<10))
	if err := decoder.Decode(&input); err != nil {
		writeErr(w, refusal(http.StatusBadRequest, "The request is not valid JSON.", "BAD_REQUEST"))
		return
	}
	target, ok := convert.Lookup(input.Target)
	if !ok {
		writeErr(w, refusal(http.StatusBadRequest, "Choose a format to convert to.", "BAD_TARGET"))
		return
	}
	ids := unique(input.NodeIDs)
	if len(ids) == 0 || len(ids) > MaxFilesPerRequest {
		writeErr(w, refusal(http.StatusBadRequest, "Choose 1 to 50 files to convert.", "BAD_REQUEST"))
		return
	}
	// Every file is checked before any job starts, so a request either
	// starts in full or not at all.
	type planned struct {
		file files.ReadableFile
		from convert.Format
	}
	plans := make([]planned, 0, len(ids))
	for _, id := range ids {
		file, err := h.opts.Files.OpenReadable(r.Context(), userID, id)
		if err != nil {
			writeErr(w, err)
			return
		}
		from, ok := convert.Detect(file.Name, file.MIME)
		switch {
		case !ok || !h.opts.Service.Can(from, target):
			writeErr(w, refusal(http.StatusUnprocessableEntity, file.Name+" can’t be converted to "+target.Label+".", "UNSUPPORTED"))
			return
		case file.Size > convert.MaxSourceBytes(from):
			writeErr(w, refusal(http.StatusRequestEntityTooLarge, file.Name+" is too large to convert.", "TOO_LARGE"))
			return
		case file.Size == 0:
			writeErr(w, refusal(http.StatusUnprocessableEntity, file.Name+" is empty.", "EMPTY_FILE"))
			return
		}
		plans = append(plans, planned{file, from})
	}
	h.mu.Lock()
	h.prune(time.Now())
	open := 0
	for _, j := range h.jobs {
		if j.userID == userID && !j.finished() {
			open++
		}
	}
	if open+len(plans) > maxOpenJobs {
		h.mu.Unlock()
		writeErr(w, refusal(http.StatusTooManyRequests, "Too many conversions are waiting. Try again when some have finished.", "TOO_MANY_JOBS"))
		return
	}
	started := make([]jobJSON, 0, len(plans))
	for _, p := range plans {
		j := newJob(h.base, userID, p.file, p.from, target)
		h.jobs[j.id] = j
		started = append(started, j.snapshot())
		go h.run(j)
	}
	h.mu.Unlock()
	httpx.WriteJSON(w, http.StatusAccepted, map[string]any{"jobs": started})
}

func (h *Handler) list(w http.ResponseWriter, _ *http.Request, userID int64) {
	h.mu.Lock()
	h.prune(time.Now())
	out := []jobJSON{}
	for _, j := range h.jobs {
		if j.userID == userID {
			out = append(out, j.snapshot())
		}
	}
	h.mu.Unlock()
	httpx.WriteJSON(w, http.StatusOK, map[string]any{"jobs": newestFirst(out)})
}

func (h *Handler) find(userID int64, id string) (*job, bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	j, ok := h.jobs[id]
	return j, ok && j.userID == userID
}

func (h *Handler) get(w http.ResponseWriter, r *http.Request, userID int64) {
	j, ok := h.find(userID, r.PathValue("id"))
	if !ok {
		writeErr(w, refusal(http.StatusNotFound, "This conversion is not known.", "NOT_FOUND"))
		return
	}
	h.mu.Lock()
	snap := j.snapshot()
	h.mu.Unlock()
	httpx.WriteJSON(w, http.StatusOK, snap)
}

func (h *Handler) cancel(w http.ResponseWriter, r *http.Request, userID int64) {
	j, ok := h.find(userID, r.PathValue("id"))
	if !ok {
		writeErr(w, refusal(http.StatusNotFound, "This conversion is not known.", "NOT_FOUND"))
		return
	}
	j.stop()
	w.WriteHeader(http.StatusNoContent)
}

// prune forgets finished jobs after a while; h.mu is held.
func (h *Handler) prune(now time.Time) {
	for id, j := range h.jobs {
		if j.finished() && now.Sub(j.ended) > keepFinished {
			delete(h.jobs, id)
		}
	}
	if len(h.jobs) <= maxListed*10 {
		return
	}
	for id, j := range h.jobs {
		if j.finished() {
			delete(h.jobs, id)
		}
	}
}

func unique(ids []string) []string {
	seen := map[string]bool{}
	out := make([]string, 0, len(ids))
	for _, id := range ids {
		id = strings.TrimSpace(id)
		if id != "" && !seen[id] {
			seen[id] = true
			out = append(out, id)
		}
	}
	return out
}

// apiError is a refusal with a status and a code the apps can act on.
type apiError struct {
	status        int
	message, code string
}

func (e *apiError) Error() string { return e.message }

func refusal(status int, message, code string) *apiError {
	return &apiError{status, message, code}
}

func writeErr(w http.ResponseWriter, err error) {
	var refused *apiError
	if !errors.As(err, &refused) {
		var coded interface {
			error
			HTTPStatus() int
			ErrorCode() string
		}
		if errors.As(err, &coded) {
			refused = refusal(coded.HTTPStatus(), coded.Error(), coded.ErrorCode())
		}
	}
	if refused == nil {
		slog.Error("conversion request failed", "error", err)
		refused = refusal(http.StatusInternalServerError, "Something went wrong.", "INTERNAL")
	}
	httpx.WriteJSON(w, refused.status, map[string]string{"error": refused.message, "code": refused.code})
}
