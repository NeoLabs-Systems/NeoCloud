package convert

import (
	"bytes"
	"context"
	"image"
	"image/color"
	"image/png"
	"strings"
	"testing"

	"github.com/pdfcpu/pdfcpu/pkg/api"
	"github.com/pdfcpu/pdfcpu/pkg/pdfcpu/model"
)

const sampleMarkdown = `# Quarterly report

Some **bold**, *italic* and ` + "`code`" + ` text with a [link](https://example.com).
Umlauts: Grüße aus München — “quotes” and € signs.

## Items

- First item
- Second item
  - Nested item

1. One
2. Two

| Name | Amount |
| --- | --- |
| Apples | 12 |
| Pears | 7.5 |

> A quote.
`

// native is the built-in engine alone: what a server without LibreOffice,
// poppler or FFmpeg can do.
func native() *Service { return New(1, Native{}) }

func mustFormat(t *testing.T, id string) Format {
	t.Helper()
	f, ok := Lookup(id)
	if !ok {
		t.Fatalf("unknown format %q", id)
	}
	return f
}

func convert(t *testing.T, s *Service, name string, data []byte, from, to string) []byte {
	t.Helper()
	result, err := s.ConvertBytes(context.Background(), name, data, mustFormat(t, from), mustFormat(t, to))
	if err != nil {
		t.Fatalf("%s → %s: %v", from, to, err)
	}
	defer result.Close()
	out, err := result.Bytes()
	if err != nil {
		t.Fatalf("%s → %s: read result: %v", from, to, err)
	}
	if len(out) == 0 {
		t.Fatalf("%s → %s: empty result", from, to)
	}
	return out
}

func validPDF(t *testing.T, data []byte) {
	t.Helper()
	if !bytes.HasPrefix(data, []byte("%PDF-")) {
		t.Fatalf("not a PDF: %q", data[:min(len(data), 16)])
	}
	conf := model.NewDefaultConfiguration()
	conf.ValidationMode = model.ValidationRelaxed
	if err := api.Validate(context.Background(), bytes.NewReader(data), conf, nil); err != nil {
		t.Fatalf("invalid PDF: %v", err)
	}
}

// TestDocumentRoundTrips converts Markdown into every document format the
// built-in engine writes and back again, and checks the text survives.
func TestDocumentRoundTrips(t *testing.T) {
	s := native()
	for _, to := range []string{"docx", "odt", "rtf", "html", "epub", "txt", "md"} {
		t.Run(to, func(t *testing.T) {
			out := []byte(sampleMarkdown)
			if to != "md" {
				out = convert(t, s, "report.md", out, "md", to)
			}
			back := out
			if to != "txt" {
				back = convert(t, s, "report."+to, out, to, "txt")
			}
			text := string(back)
			for _, want := range []string{"Quarterly report", "bold", "Grüße aus München", "Nested item", "Apples", "7.5", "A quote."} {
				if !strings.Contains(text, want) {
					t.Errorf("%s round trip lost %q:\n%s", to, want, text)
				}
			}
			pdf := convert(t, s, "report."+to, out, to, "pdf")
			validPDF(t, pdf)
		})
	}
}

func TestSpreadsheetRoundTrips(t *testing.T) {
	s := native()
	csv := []byte("Name,Amount,Date\nApples,12,2024-03-01\nPears,7.5,2024-03-02\n\"Comma, inside\",3,\n")
	for _, to := range []string{"xlsx", "ods", "tsv", "csv"} {
		t.Run(to, func(t *testing.T) {
			out := csv
			if to != "csv" {
				out = convert(t, s, "data.csv", csv, "csv", to)
			}
			back := string(out)
			if to != "csv" {
				back = string(convert(t, s, "data."+to, out, to, "csv"))
			}
			for _, want := range []string{"Apples", "7.5", "\"Comma, inside\"", "Pears"} {
				if !strings.Contains(back, want) {
					t.Errorf("%s round trip lost %q:\n%s", to, want, back)
				}
			}
			validPDF(t, convert(t, s, "data."+to, out, to, "pdf"))
			html := string(convert(t, s, "data."+to, out, to, "html"))
			if !strings.Contains(html, "<table") {
				t.Errorf("%s → html has no table", to)
			}
		})
	}
}

func samplePNG(t *testing.T) []byte {
	t.Helper()
	img := image.NewNRGBA(image.Rect(0, 0, 40, 30))
	for y := 0; y < 30; y++ {
		for x := 0; x < 40; x++ {
			img.Set(x, y, color.NRGBA{uint8(x * 6), uint8(y * 8), 120, uint8(128 + x)})
		}
	}
	var buf bytes.Buffer
	if err := png.Encode(&buf, img); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func TestImageConversions(t *testing.T) {
	s := native()
	src := samplePNG(t)
	for _, to := range []string{"jpg", "webp", "gif", "bmp", "tiff"} {
		t.Run(to, func(t *testing.T) {
			out := convert(t, s, "picture.png", src, "png", to)
			back := convert(t, s, "picture."+to, out, to, "png")
			cfg, err := png.DecodeConfig(bytes.NewReader(back))
			if err != nil || cfg.Width != 40 || cfg.Height != 30 {
				t.Fatalf("%s round trip: %v %dx%d", to, err, cfg.Width, cfg.Height)
			}
		})
	}
	validPDF(t, convert(t, s, "picture.png", src, "png", "pdf"))
	if docx := convert(t, s, "picture.png", src, "png", "docx"); !bytes.HasPrefix(docx, []byte("PK")) {
		t.Error("png → docx is not a ZIP package")
	}
}

// TestEveryDocumentSignable checks every document format reaches PDF with
// the built-in engine alone, so signing never needs LibreOffice for them.
func TestEveryDocumentSignable(t *testing.T) {
	s := native()
	needsOffice := map[string]bool{"doc": true, "xls": true, "ppt": true}
	for _, f := range Formats() {
		if !f.IsDocument() || f.ID == "pdf" {
			continue
		}
		if got := s.Can(f, mustFormat(t, "pdf")); got == needsOffice[f.ID] {
			t.Errorf("%s → pdf without LibreOffice: %v", f.ID, got)
		}
	}
}

func TestPlannerTargets(t *testing.T) {
	s := native()
	targets := s.Targets(mustFormat(t, "pptx"))
	seen := map[string]Target{}
	for _, target := range targets {
		seen[target.Format.ID] = target
	}
	if _, ok := seen["pptx"]; ok {
		t.Error("a format lists itself as a target")
	}
	if seen["pdf"].Fidelity != Layout {
		t.Errorf("pptx → pdf fidelity = %q", seen["pdf"].Fidelity)
	}
	if _, ok := seen["mp3"]; ok {
		t.Error("pptx → mp3 offered")
	}
	if seen["xlsx"].Fidelity != TextOnly {
		t.Errorf("pptx → xlsx fidelity = %q", seen["xlsx"].Fidelity)
	}
}

func TestRejectsGarbage(t *testing.T) {
	s := native()
	for _, from := range []string{"docx", "xlsx", "odt", "epub", "png"} {
		_, err := s.ConvertBytes(context.Background(), "x."+from, []byte("not really"), mustFormat(t, from), mustFormat(t, "pdf"))
		if err == nil {
			t.Errorf("%s garbage converted", from)
		}
	}
}

func TestPopplerAndFFmpeg(t *testing.T) {
	s := Default()
	pdf := convert(t, native(), "report.md", []byte(sampleMarkdown), "md", "pdf")
	if pdftoppmPath() != "" {
		out := convert(t, s, "report.pdf", pdf, "pdf", "png")
		if !bytes.HasPrefix(out, []byte("\x89PNG")) && !bytes.HasPrefix(out, []byte("PK")) {
			t.Errorf("pdf → png gave %q", out[:8])
		}
	}
	if ffmpegFound().path == "" {
		t.Skip("ffmpeg not installed")
	}
	wav := silentWAV(8000)
	for _, to := range []string{"mp3", "flac", "ogg"} {
		if !s.Can(mustFormat(t, "wav"), mustFormat(t, to)) {
			continue
		}
		convert(t, s, "tone.wav", wav, "wav", to)
	}
}

func silentWAV(samples int) []byte {
	var b bytes.Buffer
	le := func(v uint32, n int) {
		for i := 0; i < n; i++ {
			b.WriteByte(byte(v >> (8 * i)))
		}
	}
	data := samples * 2
	b.WriteString("RIFF")
	le(uint32(36+data), 4)
	b.WriteString("WAVEfmt ")
	le(16, 4)
	le(1, 2)
	le(1, 2)
	le(8000, 4)
	le(16000, 4)
	le(2, 2)
	le(16, 2)
	b.WriteString("data")
	le(uint32(data), 4)
	b.Write(make([]byte, data))
	return b.Bytes()
}
