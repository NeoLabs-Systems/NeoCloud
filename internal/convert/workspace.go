package convert

import (
	"bytes"
	"io"
	"os"
	"path/filepath"
	"sync"
)

// workspace is a private folder for the files a conversion needs on disk
// (FFmpeg reads and writes files). It is made on first use and removed with
// everything in it when the conversion's result is closed.
type workspace struct {
	mu   sync.Mutex
	dir  string
	next int
}

func (w *workspace) path(ext string) (string, error) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.dir == "" {
		dir, err := os.MkdirTemp("", "neocloud-convert-")
		if err != nil {
			return "", err
		}
		if err := os.Chmod(dir, 0o700); err != nil {
			_ = os.RemoveAll(dir)
			return "", err
		}
		w.dir = dir
	}
	w.next++
	return filepath.Join(w.dir, "file"+itoa(w.next)+ext), nil
}

func (w *workspace) remove() {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.dir != "" {
		_ = os.RemoveAll(w.dir)
		w.dir = ""
	}
}

func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	var b []byte
	for ; n > 0; n /= 10 {
		b = append([]byte{byte('0' + n%10)}, b...)
	}
	return string(b)
}

// Bytes returns the value's bytes, reading them from disk when needed.
func (v *Value) Bytes() ([]byte, error) {
	if v.Path == "" {
		return v.Data, nil
	}
	info, err := os.Stat(v.Path)
	if err != nil {
		return nil, err
	}
	if info.Size() > MaxDocumentBytes*2 {
		return nil, ErrTooLarge
	}
	return os.ReadFile(v.Path)
}

// File returns a path holding the value's bytes, writing them when needed.
func (v *Value) File(ext string) (string, error) {
	if v.Path != "" {
		return v.Path, nil
	}
	path, err := v.work.path(ext)
	if err != nil {
		return "", err
	}
	if err := os.WriteFile(path, v.Data, 0o600); err != nil {
		return "", err
	}
	v.Path = path
	return path, nil
}

// TempFile returns a new path in the conversion's private folder.
func (v *Value) TempFile(ext string) (string, error) { return v.work.path(ext) }

// derive makes the next value of a conversion, sharing its workspace.
func (v *Value) derive() *Value { return &Value{Name: v.Name, work: v.work} }

// Size is the value's length in bytes.
func (v *Value) Size() int64 {
	if v.Path != "" {
		if info, err := os.Stat(v.Path); err == nil {
			return info.Size()
		}
		return 0
	}
	return int64(len(v.Data))
}

// Open reads the value from memory or disk.
func (v *Value) Open() (io.ReadCloser, error) {
	if v.Path != "" {
		return os.Open(v.Path)
	}
	return io.NopCloser(bytes.NewReader(v.Data)), nil
}
