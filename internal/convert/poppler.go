package convert

import (
	"archive/zip"
	"bytes"
	"context"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/pdfcpu/pdfcpu/pkg/api"
	"github.com/pdfcpu/pdfcpu/pkg/pdfcpu/model"
)

// Poppler draws PDF pages as pictures with pdftoppm (poppler-utils, part of
// the standard image). The PDF goes in through stdin and each page comes
// out through stdout: nothing is written to disk.
type Poppler struct{}

func (Poppler) Name() string { return "poppler" }

const (
	// MaxRenderedPages bounds how many pages are drawn.
	MaxRenderedPages = 500
	renderDPI        = 150
)

func init() { api.DisableConfigDir() }

var pdftoppmPath = sync.OnceValue(func() string {
	path, err := exec.LookPath("pdftoppm")
	if err != nil {
		return ""
	}
	return path
})

func (Poppler) Steps() []Step {
	if pdftoppmPath() == "" {
		return nil
	}
	return []Step{
		{From: "pdf", To: "png", Cost: costExact, Final: true, Run: renderPages("png")},
		{From: "pdf", To: "jpg", Cost: costExact, Final: true, Run: renderPages("jpg")},
	}
}

// renderPages draws every page; several pages come back as a ZIP.
func renderPages(format string) func(context.Context, *Value) (*Value, error) {
	return func(ctx context.Context, in *Value) (*Value, error) {
		data, err := in.Bytes()
		if err != nil {
			return nil, err
		}
		pages, err := api.PageCount(ctx, bytes.NewReader(data), model.NewDefaultConfiguration())
		if err != nil || pages < 1 {
			return nil, ErrInvalid
		}
		if pages > MaxRenderedPages {
			return nil, ErrTooLarge
		}
		flag, ext := "-png", ".png"
		if format == "jpg" {
			flag, ext = "-jpeg", ".jpg"
		}
		base := strings.TrimSuffix(filepath.Base(in.Name), filepath.Ext(in.Name))
		var archive bytes.Buffer
		zipped := zip.NewWriter(&archive)
		var single []byte
		total := int64(0)
		for page := 1; page <= pages; page++ {
			number := strconv.Itoa(page)
			args := []string{"-q", "-f", number, "-l", number, "-r", strconv.Itoa(renderDPI), "-cropbox", flag}
			if format == "jpg" {
				args = append(args, "-jpegopt", "quality=90")
			}
			out, err := runTool(ctx, pdftoppmPath(), append(args, "-"), data, MaxOutputBytes-total, 2*time.Minute)
			if err != nil {
				return nil, err
			}
			total += int64(len(out))
			if pages == 1 {
				single = out
				break
			}
			part, err := zipped.CreateHeader(&zip.FileHeader{Name: fmt.Sprintf("%s-%03d%s", base, page, ext), Method: zip.Store})
			if err != nil {
				return nil, err
			}
			if _, err := part.Write(out); err != nil {
				return nil, err
			}
		}
		next := in.derive()
		if single != nil {
			next.Data = single
			return next, nil
		}
		if err := zipped.Close(); err != nil {
			return nil, err
		}
		next.Data, next.Ext = archive.Bytes(), ".zip"
		return next, nil
	}
}

// runTool runs a program with stdin, keeping at most limit bytes of stdout.
func runTool(ctx context.Context, binary string, args []string, stdin []byte, limit int64, timeout time.Duration) ([]byte, error) {
	ctx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()
	command := exec.CommandContext(ctx, binary, args...)
	command.Env = toolEnvironment()
	command.Stdin = bytes.NewReader(stdin)
	command.WaitDelay = time.Second
	out := &cappedBuffer{limit: limit}
	command.Stdout = out
	if err := command.Run(); err != nil {
		if out.over {
			return nil, ErrTooLarge
		}
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		return nil, ErrFailed
	}
	return out.buf.Bytes(), nil
}

// toolEnvironment is all external tools get: no server secrets.
func toolEnvironment() []string {
	path := os.Getenv("PATH")
	if path == "" {
		path = "/usr/bin:/bin"
	}
	return []string{"PATH=" + path, "LANG=C.UTF-8", "HOME=" + os.TempDir()}
}

type cappedBuffer struct {
	buf   bytes.Buffer
	limit int64
	over  bool
}

func (c *cappedBuffer) Write(p []byte) (int, error) {
	if int64(c.buf.Len()+len(p)) > c.limit {
		c.over = true
		return 0, io.ErrShortWrite
	}
	return c.buf.Write(p)
}
