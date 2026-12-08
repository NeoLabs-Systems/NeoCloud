package convert

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"os"
	"runtime/debug"
	"sync"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/pdfgen"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/sheet"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

var (
	// ErrUnsupported: no path leads from the source to the target format.
	ErrUnsupported = errors.New("convert: this conversion is not available")
	// ErrTooLarge: the file passes a size limit.
	ErrTooLarge = errors.New("convert: the file is too large to convert")
	// ErrInvalid: the file is damaged or not of the format its name says.
	ErrInvalid = errors.New("convert: the file could not be read")
	// ErrFailed: a tool failed on the file.
	ErrFailed = errors.New("convert: the conversion failed")
)

// Size limits of a source file, by family. Media is converted from a file on
// disk; everything else is held in memory.
const (
	MaxDocumentBytes = int64(100 << 20)
	MaxImageBytes    = int64(100 << 20)
	MaxMediaBytes    = int64(2 << 30)
	// MaxOutputBytes bounds a result.
	MaxOutputBytes = int64(4 << 30)
	Timeout        = 10 * time.Minute
)

// MaxSourceBytes is the largest file of a format that is converted.
func MaxSourceBytes(f Format) int64 {
	switch f.Family {
	case FamilyAudio, FamilyVideo:
		return MaxMediaBytes
	case FamilyImage:
		return MaxImageBytes
	}
	return MaxDocumentBytes
}

// Service plans and runs conversions.
type Service struct {
	engines []Engine
	slots   chan struct{}
}

// New makes a service with the given engines; slots bounds how many
// conversions run at once.
func New(slots int, engines ...Engine) *Service {
	return &Service{engines: engines, slots: make(chan struct{}, max(slots, 1))}
}

// Default is the shared service with every engine: built-in, LibreOffice,
// poppler and FFmpeg. Engines whose tool is missing offer nothing.
func Default() *Service { return shared() }

var shared = sync.OnceValue(func() *Service {
	return New(2, Native{}, Office{}, Poppler{}, FFmpeg{})
})

// Targets lists the formats a file of this format can become.
func (s *Service) Targets(from Format) []Target {
	return targetsFrom(buildGraph(s.engines).routes(from.ID))
}

// Catalog lists, for every format, the ids of the formats it can become.
func (s *Service) Catalog() map[string][]Target {
	g := buildGraph(s.engines)
	out := map[string][]Target{}
	for _, f := range formats {
		if targets := targetsFrom(g.routes(f.ID)); len(targets) > 0 {
			out[f.ID] = targets
		}
	}
	return out
}

// Can reports whether a conversion is available.
func (s *Service) Can(from, to Format) bool {
	_, ok := buildGraph(s.engines).routes(from.ID)[to.ID]
	return ok
}

// Source is the file to convert.
type Source struct {
	Name string
	Size int64
	Open func() (io.ReadCloser, error)
}

// Result is a converted file. Close it when done: it may live in a
// temporary folder.
type Result struct {
	value *Value
	// Ext is the result's extension: the target's, or ".zip" when it holds
	// several files.
	Ext      string
	MIME     string
	Fidelity Fidelity
	Engine   string
}

// Size is the result's length in bytes.
func (r *Result) Size() int64 { return r.value.Size() }

// Open reads the result.
func (r *Result) Open() (io.ReadCloser, error) { return r.value.Open() }

// Bytes reads the whole result.
func (r *Result) Bytes() ([]byte, error) { return r.value.Bytes() }

// Close removes the result's temporary files.
func (r *Result) Close() {
	if r != nil && r.value != nil && r.value.work != nil {
		r.value.work.remove()
	}
}

// ConvertBytes converts a file held in memory.
func (s *Service) ConvertBytes(ctx context.Context, name string, data []byte, from, to Format) (*Result, error) {
	return s.Convert(ctx, Source{Name: name, Size: int64(len(data)), Open: func() (io.ReadCloser, error) {
		return io.NopCloser(bytes.NewReader(data)), nil
	}}, from, to)
}

// Convert turns a file in format from into format to.
func (s *Service) Convert(ctx context.Context, source Source, from, to Format) (result *Result, err error) {
	if source.Size > MaxSourceBytes(from) {
		return nil, ErrTooLarge
	}
	if source.Size <= 0 || source.Open == nil {
		return nil, ErrInvalid
	}
	p, ok := buildGraph(s.engines).routes(from.ID)[to.ID]
	if !ok {
		return nil, ErrUnsupported
	}
	select {
	case s.slots <- struct{}{}:
		defer func() { <-s.slots }()
	case <-ctx.Done():
		return nil, ctx.Err()
	}
	ctx, cancel := context.WithTimeout(ctx, Timeout)
	defer cancel()
	work := &workspace{}
	defer func() {
		// The readers parse untrusted files: a bug in one is this file's
		// error, not the server's.
		if recovered := recover(); recovered != nil {
			slog.Error("a conversion panicked", "from", from.ID, "to", to.ID, "panic", fmt.Sprint(recovered), "stack", string(debug.Stack()))
			result, err = nil, ErrFailed
		}
		if err != nil {
			work.remove()
		}
	}()
	value, err := load(source, from, p.steps[0].Streams, work)
	if err != nil {
		return nil, err
	}
	engine := "built-in"
	for _, step := range p.steps {
		if err := ctx.Err(); err != nil {
			return nil, err
		}
		next, err := step.Run(ctx, value)
		if err != nil {
			return nil, classify(err)
		}
		next.Name, next.work = value.Name, work
		value = next
		if step.Engine != "built-in" {
			engine = step.Engine
		}
	}
	size := value.Size()
	if size == 0 {
		return nil, ErrFailed
	}
	if size > MaxOutputBytes {
		return nil, ErrTooLarge
	}
	result = &Result{value: value, Ext: to.Ext, MIME: to.MIME, Fidelity: p.fidelity, Engine: engine}
	if value.Ext != "" && value.Ext != to.Ext {
		result.Ext, result.MIME = value.Ext, "application/zip"
	}
	return result, nil
}

// load reads the source into memory, or into the private folder for steps
// that stream.
func load(source Source, from Format, toDisk bool, work *workspace) (*Value, error) {
	reader, err := source.Open()
	if err != nil {
		return nil, ErrInvalid
	}
	defer reader.Close()
	limit := MaxSourceBytes(from)
	value := &Value{Name: source.Name, work: work}
	if !toDisk {
		data, err := io.ReadAll(io.LimitReader(reader, limit+1))
		if err != nil {
			return nil, ErrInvalid
		}
		if int64(len(data)) > limit {
			return nil, ErrTooLarge
		}
		value.Data = data
		return value, nil
	}
	path, err := work.path(from.Ext)
	if err != nil {
		return nil, ErrFailed
	}
	file, err := os.OpenFile(path, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0o600)
	if err != nil {
		return nil, ErrFailed
	}
	written, copyErr := io.Copy(file, io.LimitReader(reader, limit+1))
	if closeErr := file.Close(); copyErr == nil {
		copyErr = closeErr
	}
	if copyErr != nil {
		return nil, ErrInvalid
	}
	if written > limit {
		return nil, ErrTooLarge
	}
	value.Path = path
	return value, nil
}

// classify maps the packages' errors onto the service's.
func classify(err error) error {
	switch {
	case errors.Is(err, context.Canceled), errors.Is(err, context.DeadlineExceeded):
		return err
	case errors.Is(err, ErrUnsupported), errors.Is(err, ErrTooLarge), errors.Is(err, ErrInvalid), errors.Is(err, ErrFailed):
		return err
	case errors.Is(err, document.ErrTooLarge), errors.Is(err, sheet.ErrTooLarge), errors.Is(err, container.ErrTooLarge),
		errors.Is(err, xmltree.ErrTooLarge), errors.Is(err, pdfgen.ErrTooLarge):
		return ErrTooLarge
	case errors.Is(err, document.ErrInvalid), errors.Is(err, sheet.ErrInvalid), errors.Is(err, container.ErrInvalid),
		errors.Is(err, container.ErrMissing), errors.Is(err, xmltree.ErrInvalid):
		return ErrInvalid
	}
	slog.Warn("a conversion step failed", "error", err)
	return ErrFailed
}
