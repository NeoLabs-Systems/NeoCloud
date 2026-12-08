// Package container reads and writes the ZIP packages that office documents
// and e-books are made of (OOXML, OpenDocument, EPUB), with limits that hold
// for untrusted files: entry count, size of each part and total size.
package container

import (
	"archive/zip"
	"bytes"
	"errors"
	"io"
	"path"
	"strings"
	"time"
)

const (
	MaxEntries    = 20_000
	MaxPartBytes  = 256 << 20
	MaxTotalBytes = 1 << 30
)

var (
	ErrInvalid  = errors.New("container: not a readable package")
	ErrTooLarge = errors.New("container: package too large")
	ErrMissing  = errors.New("container: part not found")
)

// Reader reads parts of a package by name.
type Reader struct {
	files map[string]*zip.File
	read  int64
}

// Open reads the directory of a package.
func Open(data []byte) (*Reader, error) {
	z, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		return nil, ErrInvalid
	}
	if len(z.File) > MaxEntries {
		return nil, ErrTooLarge
	}
	r := &Reader{files: make(map[string]*zip.File, len(z.File))}
	for _, f := range z.File {
		r.files[Clean(f.Name)] = f
	}
	return r, nil
}

// Clean normalises a part name: no leading slash, no "..", forward slashes.
func Clean(name string) string {
	name = strings.ReplaceAll(name, `\`, "/")
	name = path.Clean("/" + name)
	return strings.TrimPrefix(name, "/")
}

// Resolve turns a target relative to a part into a part name.
func Resolve(base, target string) string {
	if strings.HasPrefix(target, "/") {
		return Clean(target)
	}
	return Clean(path.Join(path.Dir(base), target))
}

// Has reports whether the package holds a part.
func (r *Reader) Has(name string) bool {
	_, ok := r.files[Clean(name)]
	return ok
}

// Names lists the parts.
func (r *Reader) Names() []string {
	names := make([]string, 0, len(r.files))
	for name := range r.files {
		names = append(names, name)
	}
	return names
}

// Read returns a part's bytes.
func (r *Reader) Read(name string) ([]byte, error) {
	f, ok := r.files[Clean(name)]
	if !ok {
		return nil, ErrMissing
	}
	if f.UncompressedSize64 > MaxPartBytes {
		return nil, ErrTooLarge
	}
	rc, err := f.Open()
	if err != nil {
		return nil, ErrInvalid
	}
	defer rc.Close()
	// The header's size may lie; the limit holds for what really inflates.
	data, err := io.ReadAll(io.LimitReader(rc, MaxPartBytes+1))
	if err != nil {
		return nil, ErrInvalid
	}
	if int64(len(data)) > MaxPartBytes {
		return nil, ErrTooLarge
	}
	r.read += int64(len(data))
	if r.read > MaxTotalBytes {
		return nil, ErrTooLarge
	}
	return data, nil
}

// Writer builds a package.
type Writer struct {
	buf bytes.Buffer
	zip *zip.Writer
	err error
}

// fixed is the time written for every part, so the same document always
// gives the same bytes.
var fixed = time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC)

// NewWriter starts a package.
func NewWriter() *Writer {
	w := &Writer{}
	w.zip = zip.NewWriter(&w.buf)
	return w
}

// Store adds a part without compression (the "mimetype" part of ODF and EPUB
// must come first and be stored).
func (w *Writer) Store(name string, data []byte) { w.add(name, data, zip.Store) }

// Add adds a compressed part.
func (w *Writer) Add(name string, data []byte) { w.add(name, data, zip.Deflate) }

// AddString adds a compressed part from text.
func (w *Writer) AddString(name, data string) { w.add(name, []byte(data), zip.Deflate) }

func (w *Writer) add(name string, data []byte, method uint16) {
	if w.err != nil {
		return
	}
	header := &zip.FileHeader{Name: name, Method: method, Modified: fixed}
	part, err := w.zip.CreateHeader(header)
	if err == nil {
		_, err = part.Write(data)
	}
	w.err = err
}

// Bytes finishes the package.
func (w *Writer) Bytes() ([]byte, error) {
	if w.err != nil {
		return nil, w.err
	}
	if err := w.zip.Close(); err != nil {
		return nil, err
	}
	return w.buf.Bytes(), nil
}
