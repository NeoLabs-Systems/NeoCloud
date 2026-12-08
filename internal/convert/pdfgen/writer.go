// Package pdfgen lays a document out on pages and writes it as a PDF with
// the bundled Noto Sans fonts embedded: headings, paragraphs with bold,
// italic, underline and links, lists, quotes, code, tables that repeat their
// header on every page, pictures and page numbers. It needs no external
// program, so every server can make PDFs.
package pdfgen

import (
	"bytes"
	"compress/zlib"
	"fmt"
	"strconv"
	"strings"
)

// writer collects numbered PDF objects and serializes them.
type writer struct {
	objects [][]byte // index i holds object i+1
}

// reserve allocates an object number to fill in later.
func (w *writer) reserve() int {
	w.objects = append(w.objects, nil)
	return len(w.objects)
}

func (w *writer) set(id int, body string) { w.objects[id-1] = []byte(body) }

func (w *writer) add(body string) int {
	id := w.reserve()
	w.set(id, body)
	return id
}

// stream adds a compressed stream object with extra dictionary entries.
func (w *writer) stream(dict string, data []byte) int {
	var packed bytes.Buffer
	z, _ := zlib.NewWriterLevel(&packed, zlib.BestSpeed)
	_, _ = z.Write(data)
	_ = z.Close()
	return w.rawStream(dict+" /Filter /FlateDecode", packed.Bytes())
}

// rawStream adds a stream whose data is already encoded.
func (w *writer) rawStream(dict string, data []byte) int {
	id := w.reserve()
	var body bytes.Buffer
	fmt.Fprintf(&body, "<< /Length %d %s >>\nstream\n", len(data), dict)
	body.Write(data)
	body.WriteString("\nendstream")
	w.objects[id-1] = body.Bytes()
	return id
}

func (w *writer) bytes(root, info int) []byte {
	var out bytes.Buffer
	out.WriteString("%PDF-1.7\n%\xe2\xe3\xcf\xd3\n")
	offsets := make([]int, len(w.objects))
	for i, body := range w.objects {
		offsets[i] = out.Len()
		fmt.Fprintf(&out, "%d 0 obj\n", i+1)
		if body == nil {
			out.WriteString("null")
		} else {
			out.Write(body)
		}
		out.WriteString("\nendobj\n")
	}
	xref := out.Len()
	fmt.Fprintf(&out, "xref\n0 %d\n0000000000 65535 f \n", len(w.objects)+1)
	for _, offset := range offsets {
		fmt.Fprintf(&out, "%010d 00000 n \n", offset)
	}
	fmt.Fprintf(&out, "trailer\n<< /Size %d /Root %d 0 R /Info %d 0 R >>\nstartxref\n%d\n%%%%EOF\n", len(w.objects)+1, root, info, xref)
	return out.Bytes()
}

func ref(id int) string { return strconv.Itoa(id) + " 0 R" }

// num writes a number with at most three decimals.
func num(v float64) string {
	s := strconv.FormatFloat(v, 'f', 3, 64)
	s = strings.TrimRight(strings.TrimRight(s, "0"), ".")
	if s == "-0" || s == "" {
		return "0"
	}
	return s
}

// textString writes a PDF text string as UTF-16 with a byte order mark.
func textString(s string) string {
	var out strings.Builder
	out.WriteString("<FEFF")
	for _, r := range s {
		if r > 0xFFFF {
			r -= 0x10000
			fmt.Fprintf(&out, "%04X%04X", 0xD800+(r>>10), 0xDC00+(r&0x3FF))
			continue
		}
		fmt.Fprintf(&out, "%04X", r)
	}
	out.WriteString(">")
	return out.String()
}

// literal escapes an ASCII string for a PDF literal; other characters are
// percent-encoded (for URIs).
func literal(s string) string {
	var out strings.Builder
	out.WriteByte('(')
	for i := 0; i < len(s); i++ {
		c := s[i]
		switch {
		case c == '(' || c == ')' || c == '\\':
			out.WriteByte('\\')
			out.WriteByte(c)
		case c < 0x20 || c >= 0x7F:
			fmt.Fprintf(&out, "%%%02X", c)
		default:
			out.WriteByte(c)
		}
	}
	out.WriteByte(')')
	return out.String()
}

type colour struct{ r, g, b float64 }

func (c colour) fill() string   { return num(c.r) + " " + num(c.g) + " " + num(c.b) + " rg" }
func (c colour) stroke() string { return num(c.r) + " " + num(c.g) + " " + num(c.b) + " RG" }

var (
	ink       = colour{0.11, 0.12, 0.10}
	muted     = colour{0.40, 0.42, 0.38}
	linkInk   = colour{0.12, 0.37, 0.75}
	ruleInk   = colour{0.79, 0.80, 0.77}
	headFill  = colour{0.945, 0.949, 0.933}
	codeFill  = colour{0.957, 0.961, 0.945}
	quoteRule = colour{0.79, 0.80, 0.77}
)
