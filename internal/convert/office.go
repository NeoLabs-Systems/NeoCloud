package convert

import (
	"bytes"
	"context"
	"errors"

	"github.com/NeoLabs-Systems/neocloud/internal/documentconvert"
)

// Office converts through LibreOffice when the server has it (the "office"
// image, or LibreOffice installed next to the binary). Its conversions keep
// the look of office files, so they are preferred over the built-in ones,
// and it is the only reader of the old binary formats (.doc, .xls, .ppt).
type Office struct{}

func (Office) Name() string { return "libreoffice" }

// What LibreOffice reads and writes, by kind of document.
var officeRoutes = []struct {
	from, to []string
}{
	{from: []string{"doc", "docx", "odt", "rtf", "txt", "html"}, to: []string{"pdf", "docx", "doc", "odt", "rtf", "txt", "html", "epub"}},
	{from: []string{"xls", "xlsx", "ods", "csv"}, to: []string{"pdf", "xlsx", "xls", "ods", "csv", "html"}},
	{from: []string{"ppt", "pptx", "odp"}, to: []string{"pdf", "pptx", "ppt", "odp"}},
}

// Text formats the built-in engine reads as well as LibreOffice does: it is
// quicker there, so LibreOffice costs more for them.
var simpleSources = map[string]bool{"txt": true, "html": true, "csv": true}

func (Office) Steps() []Step {
	if !documentconvert.Available() {
		return nil
	}
	var steps []Step
	for _, route := range officeRoutes {
		for _, from := range route.from {
			for _, to := range route.to {
				if from == to {
					continue
				}
				cost := 5
				if simpleSources[from] {
					cost = 15
				}
				steps = append(steps, Step{From: from, To: to, Cost: cost, Run: officeStep(from, to)})
			}
		}
	}
	return steps
}

// officeStep converts bytes in format from; the source's own name may name
// another format when an earlier step already converted it.
func officeStep(from, to string) func(context.Context, *Value) (*Value, error) {
	name := "document" + byID[from].Ext
	return func(ctx context.Context, in *Value) (*Value, error) {
		data, err := in.Bytes()
		if err != nil {
			return nil, err
		}
		out, err := documentconvert.Convert(ctx, name, bytes.NewReader(data), to)
		switch {
		case errors.Is(err, documentconvert.ErrTooLarge):
			return nil, ErrTooLarge
		case errors.Is(err, documentconvert.ErrUnavailable), errors.Is(err, documentconvert.ErrUnsupported):
			return nil, ErrUnsupported
		case err != nil:
			return nil, ErrFailed
		}
		next := in.derive()
		next.Data = out
		return next, nil
	}
}
