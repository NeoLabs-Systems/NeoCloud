package conversions

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"sort"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/convert"
	"github.com/NeoLabs-Systems/neocloud/internal/files"
)

type jobState string

const (
	stateQueued    jobState = "queued"
	stateRunning   jobState = "running"
	stateDone      jobState = "done"
	stateFailed    jobState = "failed"
	stateCancelled jobState = "cancelled"
)

// job converts one file. Its fields after id are guarded by Handler.mu.
type job struct {
	id     string
	userID int64
	file   files.ReadableFile
	from   convert.Format
	to     convert.Format
	ctx    context.Context
	stop   context.CancelFunc

	state    jobState
	created  time.Time
	ended    time.Time
	fidelity convert.Fidelity
	archive  bool
	result   *files.GeneratedFile
	savedIn  string
	errCode  string
	errText  string
}

func newJob(base context.Context, userID int64, file files.ReadableFile, from, to convert.Format) *job {
	ctx, stop := context.WithCancel(base)
	var raw [12]byte
	_, _ = rand.Read(raw[:])
	return &job{id: hex.EncodeToString(raw[:]), userID: userID, file: file, from: from, to: to,
		ctx: ctx, stop: stop, state: stateQueued, created: time.Now()}
}

func (j *job) finished() bool {
	return j.state == stateDone || j.state == stateFailed || j.state == stateCancelled
}

// jobJSON is a job as the apps see it.
type jobJSON struct {
	ID       string     `json:"id"`
	State    jobState   `json:"state"`
	Source   sourceJSON `json:"source"`
	Target   formatJSON `json:"target"`
	Fidelity string     `json:"fidelity,omitempty"`
	Archive  bool       `json:"archive,omitempty"`
	Result   *nodeJSON  `json:"result,omitempty"`
	Error    string     `json:"error,omitempty"`
	Code     string     `json:"code,omitempty"`
	Created  time.Time  `json:"createdAt"`
}

type sourceJSON struct {
	ID   string `json:"id"`
	Name string `json:"name"`
}

type nodeJSON struct {
	ID       string `json:"id"`
	Name     string `json:"name"`
	Size     int64  `json:"size"`
	ParentID string `json:"parentId"`
}

// snapshot copies the job for a response; Handler.mu is held.
func (j *job) snapshot() jobJSON {
	out := jobJSON{ID: j.id, State: j.state, Source: sourceJSON{j.file.ID, j.file.Name}, Target: formatOf(j.to),
		Fidelity: string(j.fidelity), Archive: j.archive, Error: j.errText, Code: j.errCode, Created: j.created}
	if j.result != nil {
		out.Result = &nodeJSON{ID: j.result.ID, Name: j.result.Name, Size: j.result.Size, ParentID: j.savedIn}
	}
	return out
}

// parent is where the result goes: next to the source when it is the
// user's own file, else in their own top folder.
func (j *job) parent() string {
	if j.file.Own && j.file.ParentID != "" {
		return j.file.ParentID
	}
	return "root"
}

func (h *Handler) update(j *job, change func()) {
	h.mu.Lock()
	change()
	snap := j.snapshot()
	h.mu.Unlock()
	h.opts.Notify(j.userID, "convert:job", map[string]any{"job": snap})
}

func (h *Handler) run(j *job) {
	defer j.stop()
	h.update(j, func() { j.state = stateRunning })
	done, err := h.convert(j)
	h.update(j, func() {
		j.ended = time.Now()
		switch {
		case err == nil:
			j.state, j.result, j.savedIn, j.fidelity, j.archive = stateDone, &done.stored, done.parent, done.fidelity, done.archive
		case errors.Is(err, context.Canceled):
			j.state = stateCancelled
		default:
			j.state = stateFailed
			j.errCode, j.errText = explain(err, j)
		}
	})
}

type outcome struct {
	stored   files.GeneratedFile
	parent   string
	fidelity convert.Fidelity
	archive  bool
}

func (h *Handler) convert(j *job) (outcome, error) {
	source := convert.Source{Name: j.file.Name, Size: j.file.Size, Open: func() (io.ReadCloser, error) { return j.file.Open(j.ctx) }}
	result, err := h.opts.Service.Convert(j.ctx, source, j.from, j.to)
	if err != nil {
		return outcome{}, err
	}
	defer result.Close()
	done := outcome{parent: j.parent(), fidelity: result.Fidelity, archive: result.Ext != j.to.Ext}
	name := convert.OutputName(j.file.Name, result.Ext)
	save := func(parent string) error {
		content, err := result.Open()
		if err != nil {
			return err
		}
		defer content.Close()
		done.stored, err = h.opts.Files.StoreGeneratedStream(j.ctx, j.userID, parent, name, result.Size(), content)
		return err
	}
	err = save(done.parent)
	var coded interface{ HTTPStatus() int }
	if err != nil && done.parent != "root" && j.ctx.Err() == nil && errors.As(err, &coded) &&
		(coded.HTTPStatus() == http.StatusNotFound || coded.HTTPStatus() == http.StatusBadRequest) {
		// The folder was moved away or deleted meanwhile: the top folder
		// is always there.
		done.parent = "root"
		err = save(done.parent)
	}
	if err != nil {
		if j.ctx.Err() != nil {
			return outcome{}, context.Canceled
		}
		return outcome{}, err
	}
	return done, nil
}

// explain turns an error into a message for the person who asked.
func explain(err error, j *job) (code, message string) {
	switch {
	case errors.Is(err, convert.ErrUnsupported):
		return "UNSUPPORTED", j.file.Name + " can’t be converted to " + j.to.Label + "."
	case errors.Is(err, convert.ErrTooLarge):
		return "TOO_LARGE", j.file.Name + " is too large to convert."
	case errors.Is(err, convert.ErrInvalid):
		return "UNREADABLE", j.file.Name + " could not be read. It may be damaged or not really a " + j.from.Label + " file."
	case errors.Is(err, context.DeadlineExceeded):
		return "TIMEOUT", "Converting " + j.file.Name + " took too long."
	}
	var coded interface {
		error
		ErrorCode() string
	}
	if errors.As(err, &coded) {
		// Storage refusals (quota, disk space) are already worded for people.
		return coded.ErrorCode(), coded.Error()
	}
	if !errors.Is(err, convert.ErrFailed) {
		slog.Warn("conversion failed", "from", j.from.ID, "to", j.to.ID, "error", err)
	}
	return "FAILED", j.file.Name + " could not be converted to " + j.to.Label + "."
}

// newestFirst orders jobs and keeps the most recent.
func newestFirst(jobs []jobJSON) []jobJSON {
	sort.Slice(jobs, func(a, b int) bool { return jobs[a].Created.After(jobs[b].Created) })
	return jobs[:min(len(jobs), maxListed)]
}
