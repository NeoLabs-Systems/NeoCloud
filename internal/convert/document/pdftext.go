package document

import (
	"bytes"
	"context"
	"errors"
	"os"
	"os/exec"
	"strings"
	"sync"
	"time"

	pdftext "github.com/giraffesyo/pdf"
)

// PDFs are read for their text only: each page's text, its paragraphs
// separated where the layout leaves a blank line, and a page break between
// pages. Pictures, fonts and layout are not kept.

const maxPDFPages = 2000

var errPDFTextLimit = errors.New("document: PDF text limit")

var pdftotextPath = sync.OnceValue(func() string {
	path, err := exec.LookPath("pdftotext")
	if err != nil {
		return ""
	}
	return path
})

// ReadPDF reads the text layer of a PDF, with poppler's pdftotext when it is
// installed (it keeps the layout better) and the built-in reader otherwise.
func ReadPDF(ctx context.Context, data []byte) (*Document, error) {
	pages, err := pdfPages(ctx, data)
	if err != nil {
		return nil, err
	}
	b := &Builder{}
	for i, page := range pages {
		if i > 0 {
			b.Add(Block{Kind: PageBreak})
		}
		page = normalizeNewlines(page)
		for _, para := range strings.Split(page, "\n\n") {
			var lines []string
			for _, line := range strings.Split(para, "\n") {
				if line = strings.TrimSpace(line); line != "" {
					lines = append(lines, line)
				}
			}
			if len(lines) > 0 {
				b.Add(Block{Kind: Paragraph, Runs: Plain(joinPDFLines(lines))})
			}
		}
	}
	// Trailing page breaks of empty pages are dropped.
	for n := len(b.Doc.Blocks); n > 0 && b.Doc.Blocks[n-1].Kind == PageBreak; n = len(b.Doc.Blocks) {
		b.Doc.Blocks = b.Doc.Blocks[:n-1]
	}
	return &b.Doc, b.Err()
}

// joinPDFLines joins the lines of a paragraph, mending words split by a
// hyphen at the end of a line.
func joinPDFLines(lines []string) string {
	var out strings.Builder
	for i, line := range lines {
		if i > 0 {
			prev := lines[i-1]
			if strings.HasSuffix(prev, "-") && len(prev) > 1 && isLowerStart(line) {
				s := out.String()
				out.Reset()
				out.WriteString(strings.TrimSuffix(s, "-"))
			} else {
				out.WriteString(" ")
			}
		}
		out.WriteString(line)
	}
	return out.String()
}

func isLowerStart(s string) bool {
	for _, r := range s {
		return r >= 'a' && r <= 'z' || r >= 'à' && r <= 'ÿ'
	}
	return false
}

func pdfPages(ctx context.Context, source []byte) ([]string, error) {
	if binary := pdftotextPath(); binary != "" {
		command := exec.CommandContext(ctx, binary, "-q", "-enc", "UTF-8", "-", "-")
		command.Env = []string{"PATH=" + os.Getenv("PATH"), "LANG=C.UTF-8"}
		command.Stdin = bytes.NewReader(source)
		command.WaitDelay = time.Second
		var out bytes.Buffer
		command.Stdout = &limitedBuffer{buf: &out, limit: MaxTextBytes}
		if err := command.Run(); err == nil {
			pages := strings.Split(strings.ToValidUTF8(out.String(), ""), "\f")
			if len(pages) > 1 && strings.TrimSpace(pages[len(pages)-1]) == "" {
				pages = pages[:len(pages)-1]
			}
			return pages, nil
		}
	}
	var pages []string
	size := 0
	_, err := pdftext.ExtractPages(ctx, bytes.NewReader(source), int64(len(source)), pdftext.Options{
		Pages:       []pdftext.PageRange{{First: 1, Last: maxPDFPages}},
		Concurrency: 1,
		Strict:      true,
		Limits: pdftext.Limits{
			MaxStreamBytes: 16 << 20, MaxOperatorsPerPage: 200_000, MaxGlyphsPerPage: 50_000,
			MaxFormDepth: 8, MaxImagesPerPage: 10_000,
		},
	}, func(page pdftext.Page) error {
		if err := ctx.Err(); err != nil {
			return err
		}
		text := page.Text()
		size += len(text)
		if size > MaxTextBytes {
			return errPDFTextLimit
		}
		pages = append(pages, text)
		return nil
	})
	if errors.Is(err, errPDFTextLimit) {
		return nil, ErrTooLarge
	}
	if err != nil {
		return nil, ErrInvalid
	}
	return pages, nil
}

type limitedBuffer struct {
	buf   *bytes.Buffer
	limit int
}

func (l *limitedBuffer) Write(p []byte) (int, error) {
	if l.buf.Len()+len(p) > l.limit {
		return 0, errPDFTextLimit
	}
	return l.buf.Write(p)
}
