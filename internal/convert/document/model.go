// Package document is the format-neutral model that text documents are read
// into and written from: headings, paragraphs, lists, tables, pictures and
// page breaks with simple inline styles. Every reader turns its format into a
// *Document and every writer turns a *Document into its format, so each new
// format needs one reader and one writer, not one converter per pair.
package document

import (
	"errors"
	"strings"
)

// Limits bound what a reader may build from an untrusted file.
const (
	MaxBlocks     = 200_000
	MaxTextBytes  = 64 << 20
	MaxImages     = 2_000
	MaxImageBytes = 256 << 20
	MaxTableCells = 1_000_000
	MaxDepth      = 64
)

// ErrTooLarge is returned when a document grows past the limits above.
var ErrTooLarge = errors.New("document: too large to convert")

// ErrInvalid is returned for a file that cannot be read as its format.
var ErrInvalid = errors.New("document: the file is damaged or not of this format")

// Kind says what a block is.
type Kind int

const (
	Paragraph Kind = iota
	Heading
	ListItem
	Table
	Image
	Code
	Quote
	Rule
	PageBreak
)

// Style is the inline formatting of a run of text.
type Style struct {
	Bold, Italic, Underline, Strike, Code bool
	Link                                  string
}

// Run is text in one style. A run whose Text is "\n" is a line break.
type Run struct {
	Text  string
	Style Style
}

// Align is a paragraph's horizontal alignment.
type Align int

const (
	AlignStart Align = iota
	AlignCenter
	AlignEnd
	AlignJustify
)

// Block is one part of the document's flow.
type Block struct {
	Kind  Kind
	Runs  []Run
	Level int // heading level 1–6, list nesting from 0
	// Ordered list items carry their number; bullets have 0.
	Number int
	Align  Align
	Table  *TableData
	Image  *Picture
}

// Text is the block's text without styles.
func (b Block) Text() string { return RunsText(b.Runs) }

// TableData is a grid of cells; the first HeaderRows rows are headers.
type TableData struct {
	Rows       [][]Cell
	HeaderRows int
}

// Columns is the widest row's cell count.
func (t *TableData) Columns() int {
	n := 0
	for _, row := range t.Rows {
		n = max(n, len(row))
	}
	return n
}

// Cell is one table cell: runs of text, possibly over several lines.
type Cell struct {
	Runs []Run
	// Numeric cells align to the end in rendered tables.
	Numeric bool
}

// Text is the cell's plain text.
func (c Cell) Text() string { return RunsText(c.Runs) }

// Picture is an embedded image in its original encoding.
type Picture struct {
	Data []byte
	// MIME is the image's media type, e.g. image/png.
	MIME string
	// Width and Height are the shown size in points when the source says;
	// zero lets the writer choose.
	Width, Height float64
	Alt           string
}

// Document is a whole document.
type Document struct {
	Title  string
	Blocks []Block
	// Landscape asks page-based writers for landscape pages (wide tables).
	Landscape bool
}

// RunsText joins the text of runs.
func RunsText(runs []Run) string {
	var b strings.Builder
	for _, r := range runs {
		b.WriteString(r.Text)
	}
	return b.String()
}

// Plain makes runs from unstyled text, turning newlines into line breaks.
func Plain(text string) []Run {
	return Styled(text, Style{})
}

// Styled makes runs of text in one style, turning newlines into line breaks.
func Styled(text string, style Style) []Run {
	if text == "" {
		return nil
	}
	var runs []Run
	for i, line := range strings.Split(text, "\n") {
		if i > 0 {
			runs = append(runs, Run{Text: "\n"})
		}
		if line != "" {
			runs = append(runs, Run{Text: line, Style: style})
		}
	}
	return runs
}

// Builder appends blocks while keeping a document inside the limits.
type Builder struct {
	Doc    Document
	text   int
	images int
	cells  int
	err    error
}

// Err is the first limit that was passed, if any.
func (b *Builder) Err() error { return b.err }

func (b *Builder) count(block Block) bool {
	if b.err != nil {
		return false
	}
	if len(b.Doc.Blocks) >= MaxBlocks {
		b.err = ErrTooLarge
		return false
	}
	for _, r := range block.Runs {
		b.text += len(r.Text)
	}
	if block.Table != nil {
		for _, row := range block.Table.Rows {
			b.cells += len(row)
			for _, c := range row {
				for _, r := range c.Runs {
					b.text += len(r.Text)
				}
			}
		}
	}
	if block.Image != nil {
		b.images++
	}
	if b.text > MaxTextBytes || b.images > MaxImages || b.cells > MaxTableCells {
		b.err = ErrTooLarge
		return false
	}
	return true
}

// Add appends a block. Empty paragraphs are kept only once in a row.
func (b *Builder) Add(block Block) {
	if block.Kind == Paragraph && len(block.Runs) == 0 && len(b.Doc.Blocks) > 0 {
		last := b.Doc.Blocks[len(b.Doc.Blocks)-1]
		if last.Kind == Paragraph && len(last.Runs) == 0 {
			return
		}
	}
	block.Runs = Normalize(block.Runs)
	if b.count(block) {
		b.Doc.Blocks = append(b.Doc.Blocks, block)
	}
}

// Normalize merges neighbouring runs of the same style and drops empty ones.
func Normalize(runs []Run) []Run {
	out := runs[:0:0]
	for _, r := range runs {
		if r.Text == "" {
			continue
		}
		if n := len(out); n > 0 && out[n-1].Style == r.Style && r.Text != "\n" && out[n-1].Text != "\n" {
			out[n-1].Text += r.Text
			continue
		}
		out = append(out, r)
	}
	return out
}

// TrimRuns removes white space at both ends of a paragraph.
func TrimRuns(runs []Run) []Run {
	for len(runs) > 0 {
		t := strings.TrimLeft(runs[0].Text, " \t\r\n")
		if t != "" && runs[0].Text != "\n" {
			runs[0].Text = t
			break
		}
		runs = runs[1:]
	}
	for len(runs) > 0 {
		last := len(runs) - 1
		t := strings.TrimRight(runs[last].Text, " \t\r\n")
		if t != "" && runs[last].Text != "\n" {
			runs[last].Text = t
			break
		}
		runs = runs[:last]
	}
	return runs
}

// SniffImageMIME names the media type of image bytes, or "".
func SniffImageMIME(data []byte) string {
	switch {
	case len(data) > 8 && string(data[:8]) == "\x89PNG\r\n\x1a\n":
		return "image/png"
	case len(data) > 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF:
		return "image/jpeg"
	case len(data) > 6 && (string(data[:6]) == "GIF87a" || string(data[:6]) == "GIF89a"):
		return "image/gif"
	case len(data) > 12 && string(data[:4]) == "RIFF" && string(data[8:12]) == "WEBP":
		return "image/webp"
	case len(data) > 2 && string(data[:2]) == "BM":
		return "image/bmp"
	case len(data) > 4 && (string(data[:4]) == "II*\x00" || string(data[:4]) == "MM\x00*"):
		return "image/tiff"
	}
	return ""
}

// ImageExt is the usual file extension of an image media type.
func ImageExt(mime string) string {
	switch mime {
	case "image/jpeg":
		return ".jpg"
	case "image/gif":
		return ".gif"
	case "image/webp":
		return ".webp"
	case "image/bmp":
		return ".bmp"
	case "image/tiff":
		return ".tiff"
	}
	return ".png"
}
