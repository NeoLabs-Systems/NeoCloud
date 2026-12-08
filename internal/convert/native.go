package convert

import (
	"bytes"
	"context"
	"image"
	"image/color"
	"image/draw"
	"image/gif"
	"image/jpeg"
	"image/png"
	"os/exec"
	"path/filepath"
	"strings"
	"sync"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/pdfgen"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/sheet"
	"github.com/NeoLabs-Systems/neocloud/internal/imaging"
	"golang.org/x/image/bmp"
	"golang.org/x/image/tiff"
)

// Native is the built-in engine: Go code that needs nothing installed.
type Native struct{}

func (Native) Name() string { return "built-in" }

// Costs of the built-in steps. A step that keeps everything costs 10; steps
// that lose structure cost more, so that a better path wins when there is
// one.
const (
	costExact  = 10
	costLayout = 30
	costText   = 60
)

type documentReader func(ctx context.Context, data []byte) (*document.Document, error)

func plain(read func([]byte) (*document.Document, error)) documentReader {
	return func(_ context.Context, data []byte) (*document.Document, error) { return read(data) }
}

var rsvgAvailable = sync.OnceValue(func() bool {
	_, err := exec.LookPath("rsvg-convert")
	return err == nil
})

func (Native) Steps() []Step {
	var steps []Step
	readDocument := func(from string, cost int, fidelity Fidelity, read documentReader) {
		steps = append(steps, Step{From: from, To: modelDocument, Cost: cost, Fidelity: fidelity, Run: func(ctx context.Context, in *Value) (*Value, error) {
			data, err := in.Bytes()
			if err != nil {
				return nil, err
			}
			doc, err := read(ctx, data)
			if err != nil {
				return nil, err
			}
			if strings.TrimSpace(doc.Title) == "" {
				doc.Title = strings.TrimSuffix(filepath.Base(in.Name), filepath.Ext(in.Name))
			}
			out := in.derive()
			out.Doc = doc
			return out, nil
		}})
	}
	readDocument("txt", costExact, Exact, plain(document.ReadText))
	readDocument("md", costExact, Exact, plain(document.ReadMarkdown))
	readDocument("html", costExact, Layout, plain(document.ReadHTML))
	readDocument("docx", costExact, Layout, plain(document.ReadDOCX))
	readDocument("odt", costExact, Layout, plain(document.ReadODT))
	readDocument("rtf", costExact, Layout, plain(document.ReadRTF))
	readDocument("epub", costExact, Layout, plain(document.ReadEPUB))
	readDocument("pptx", costLayout, Layout, plain(document.ReadPPTX))
	readDocument("odp", costLayout, Layout, plain(document.ReadODP))
	readDocument("pdf", costText, TextOnly, document.ReadPDF)

	writeDocument := func(to string, write func(ctx context.Context, doc *document.Document) ([]byte, error)) {
		steps = append(steps, Step{From: modelDocument, To: to, Cost: costExact, Run: func(ctx context.Context, in *Value) (*Value, error) {
			data, err := write(ctx, in.Doc)
			if err != nil {
				return nil, err
			}
			out := in.derive()
			out.Data = data
			return out, nil
		}})
	}
	bytesOf := func(write func(*document.Document) []byte) func(context.Context, *document.Document) ([]byte, error) {
		return func(_ context.Context, doc *document.Document) ([]byte, error) { return write(doc), nil }
	}
	orError := func(write func(*document.Document) ([]byte, error)) func(context.Context, *document.Document) ([]byte, error) {
		return func(_ context.Context, doc *document.Document) ([]byte, error) { return write(doc) }
	}
	writeDocument("txt", bytesOf(document.WriteText))
	writeDocument("md", bytesOf(document.WriteMarkdown))
	writeDocument("html", bytesOf(document.WriteHTML))
	writeDocument("rtf", bytesOf(document.WriteRTF))
	writeDocument("docx", orError(document.WriteDOCX))
	writeDocument("odt", orError(document.WriteODT))
	writeDocument("epub", orError(document.WriteEPUB))
	writeDocument("pdf", pdfgen.Render)

	readSheet := func(from string, read func([]byte, string) (*sheet.Workbook, error)) {
		steps = append(steps, Step{From: from, To: modelSheet, Cost: costExact, Run: func(_ context.Context, in *Value) (*Value, error) {
			data, err := in.Bytes()
			if err != nil {
				return nil, err
			}
			book, err := read(data, strings.TrimSuffix(filepath.Base(in.Name), filepath.Ext(in.Name)))
			if err != nil {
				return nil, err
			}
			out := in.derive()
			out.Sheet = book
			return out, nil
		}})
	}
	readSheet("csv", func(data []byte, name string) (*sheet.Workbook, error) { return sheet.ReadDelimited(data, 0, name) })
	readSheet("tsv", func(data []byte, name string) (*sheet.Workbook, error) { return sheet.ReadDelimited(data, '\t', name) })
	readSheet("xlsx", func(data []byte, _ string) (*sheet.Workbook, error) { return sheet.ReadXLSX(data) })
	readSheet("ods", func(data []byte, _ string) (*sheet.Workbook, error) { return sheet.ReadODS(data) })

	writeSheet := func(to string, write func(*sheet.Workbook) ([]byte, error)) {
		steps = append(steps, Step{From: modelSheet, To: to, Cost: costExact, Run: func(_ context.Context, in *Value) (*Value, error) {
			data, err := write(in.Sheet)
			if err != nil {
				return nil, err
			}
			out := in.derive()
			out.Data = data
			return out, nil
		}})
	}
	writeSheet("csv", func(w *sheet.Workbook) ([]byte, error) { return sheet.WriteDelimited(w, ',') })
	writeSheet("tsv", func(w *sheet.Workbook) ([]byte, error) { return sheet.WriteDelimited(w, '\t') })
	writeSheet("xlsx", sheet.WriteXLSX)
	writeSheet("ods", sheet.WriteODS)

	// Spreadsheets become documents of tables, and documents' tables
	// become sheets.
	steps = append(steps,
		Step{From: modelSheet, To: modelDocument, Cost: costExact, Fidelity: Layout, Run: func(_ context.Context, in *Value) (*Value, error) {
			doc, err := sheet.ToDocument(in.Sheet, strings.TrimSuffix(filepath.Base(in.Name), filepath.Ext(in.Name)))
			if err != nil {
				return nil, err
			}
			out := in.derive()
			out.Doc = doc
			return out, nil
		}},
		Step{From: modelDocument, To: modelSheet, Cost: costText, Fidelity: TextOnly, Run: func(_ context.Context, in *Value) (*Value, error) {
			book, err := sheet.FromDocument(in.Doc)
			if err != nil {
				return nil, err
			}
			out := in.derive()
			out.Sheet = book
			return out, nil
		}},
	)

	pictures := []string{"jpg", "png", "webp", "gif", "bmp", "tiff", "heic", "avif"}
	if rsvgAvailable() {
		pictures = append(pictures, "svg")
	}
	for _, from := range pictures {
		steps = append(steps,
			Step{From: from, To: modelImage, Cost: costExact, Run: decodePicture},
			Step{From: from, To: "pdf", Cost: costExact, Run: func(ctx context.Context, in *Value) (*Value, error) {
				data, err := in.Bytes()
				if err != nil {
					return nil, err
				}
				pdf, err := pdfgen.ImagePDF(ctx, data)
				if err != nil {
					return nil, ErrInvalid
				}
				out := in.derive()
				out.Data = pdf
				return out, nil
			}},
			// A picture becomes a document holding it (Word, OpenDocument).
			Step{From: from, To: modelDocument, Cost: costLayout, Fidelity: Layout, Run: func(_ context.Context, in *Value) (*Value, error) {
				data, err := in.Bytes()
				if err != nil {
					return nil, err
				}
				mime := document.SniffImageMIME(data)
				if mime == "" {
					mime = "image/" + strings.TrimPrefix(filepath.Ext(in.Name), ".")
				}
				picture := document.AsPortable(&document.Picture{Data: data, MIME: mime})
				if picture == nil {
					return nil, ErrInvalid
				}
				out := in.derive()
				out.Doc = &document.Document{Title: strings.TrimSuffix(filepath.Base(in.Name), filepath.Ext(in.Name)), Blocks: []document.Block{{Kind: document.Image, Image: picture, Align: document.AlignCenter}}}
				return out, nil
			}},
		)
	}
	for _, to := range []string{"jpg", "png", "webp", "gif", "bmp", "tiff"} {
		steps = append(steps, Step{From: modelImage, To: to, Cost: costExact, Run: encodePicture(to)})
	}
	return steps
}

// MaxPictureEdge bounds the pixels a picture is converted at.
const MaxPictureEdge = 16384

func decodePicture(ctx context.Context, in *Value) (*Value, error) {
	data, err := in.Bytes()
	if err != nil {
		return nil, err
	}
	picture, err := imaging.Decode(ctx, data)
	if err != nil {
		if err == imaging.ErrTooLarge {
			return nil, ErrTooLarge
		}
		return nil, ErrInvalid
	}
	out := in.derive()
	out.Image = picture.Fit(MaxPictureEdge)
	return out, nil
}

func encodePicture(to string) func(context.Context, *Value) (*Value, error) {
	return func(_ context.Context, in *Value) (*Value, error) {
		var buf bytes.Buffer
		var err error
		pixels := in.Image
		switch to {
		case "png":
			err = (&png.Encoder{CompressionLevel: png.DefaultCompression}).Encode(&buf, pixels)
		case "jpg":
			err = jpeg.Encode(&buf, onWhite(pixels), &jpeg.Options{Quality: 90})
		case "webp":
			var data []byte
			data, err = imaging.EncodeWebP(pixels, 90)
			buf.Write(data)
		case "gif":
			err = gif.Encode(&buf, pixels, &gif.Options{NumColors: 256})
		case "bmp":
			err = bmp.Encode(&buf, pixels)
		case "tiff":
			err = tiff.Encode(&buf, pixels, &tiff.Options{Compression: tiff.Deflate, Predictor: true})
		default:
			return nil, ErrUnsupported
		}
		if err != nil {
			return nil, err
		}
		out := in.derive()
		out.Data = buf.Bytes()
		return out, nil
	}
}

// onWhite flattens transparency onto white for formats without it.
func onWhite(source *image.RGBA) image.Image {
	opaque := true
	for i := 3; i < len(source.Pix); i += 4 {
		if source.Pix[i] != 255 {
			opaque = false
			break
		}
	}
	if opaque {
		return source
	}
	out := image.NewRGBA(source.Bounds())
	draw.Draw(out, out.Bounds(), image.NewUniform(color.White), image.Point{}, draw.Src)
	draw.Draw(out, out.Bounds(), source, source.Bounds().Min, draw.Over)
	return out
}
