package convert

import (
	"context"
	"image"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/sheet"
)

// Fidelity says how much of a file survives a conversion.
type Fidelity string

const (
	// Exact keeps the content and its look as far as the target can hold it.
	Exact Fidelity = "exact"
	// Layout keeps the content and structure; the look may change.
	Layout Fidelity = "layout"
	// TextOnly keeps the text but not the layout (a PDF read for its text).
	TextOnly Fidelity = "text"
)

func (f Fidelity) rank() int {
	switch f {
	case TextOnly:
		return 2
	case Layout:
		return 1
	}
	return 0
}

func worse(a, b Fidelity) Fidelity {
	if b.rank() > a.rank() {
		return b
	}
	return a
}

// Virtual formats: in-memory models that steps pass between each other.
const (
	modelDocument = "@document"
	modelSheet    = "@sheet"
	modelImage    = "@image"
)

// Value is what flows along a conversion: file bytes (in memory or in a
// file of the conversion's private folder), or one of the models.
type Value struct {
	// Name is the source file's name; engines that need an extension use it.
	Name  string
	Data  []byte
	Path  string
	Doc   *document.Document
	Sheet *sheet.Workbook
	Image *image.RGBA
	// Ext overrides the output's extension (pages as images come in a .zip).
	Ext  string
	work *workspace
}

// Step converts one format into another.
type Step struct {
	From, To string
	// Cost orders paths: the cheapest one is used. Lossless built-in steps
	// cost 10.
	Cost     int
	Fidelity Fidelity
	Engine   string
	// Final steps may produce several files packed in a ZIP: nothing can
	// follow them.
	Final bool
	// Streams marks steps that read their input from a file, so a large
	// source is never held in memory.
	Streams bool
	Run     func(ctx context.Context, in *Value) (*Value, error)
}

// Engine offers steps. Steps is asked again for every plan, so an engine
// whose tool was installed or removed is noticed without a restart.
type Engine interface {
	Name() string
	Steps() []Step
}
