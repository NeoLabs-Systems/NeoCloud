package files

import (
	"io"
	"net/http"
	"testing"
)

func TestFileDownloadRangeFallback(t *testing.T) {
	f := newZIPFixture(t)
	const root = "40000000-0000-4000-8000-000000000001"
	const file = "40000000-0000-4000-8000-000000000002"
	f.addRoot(t, root, 1)
	f.addFile(t, file, root, 1, "test.txt", []byte("0123456789"))
	server := f.server(t, 1)

	for _, tc := range []struct {
		name, header, body, contentRange string
		status                           int
	}{
		{name: "invalid start ignored", header: "bytes=word-4", status: http.StatusOK, body: "0123456789"},
		{name: "invalid end ignored", header: "bytes=2-word", status: http.StatusOK, body: "0123456789"},
		{name: "no range", status: http.StatusOK, body: "0123456789"},
		{name: "valid range", header: "bytes=2-4", status: http.StatusPartialContent, body: "234", contentRange: "bytes 2-4/10"},
		{name: "unsatisfiable", header: "bytes=32-40", status: http.StatusRequestedRangeNotSatisfiable, contentRange: "bytes */10"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			req, err := http.NewRequest(http.MethodGet, server.URL+"/api/files/"+file+"/content?download=1", nil)
			if err != nil {
				t.Fatal(err)
			}
			if tc.header != "" {
				req.Header.Set("Range", tc.header)
			}
			resp, err := server.Client().Do(req)
			if err != nil {
				t.Fatal(err)
			}
			defer resp.Body.Close()
			body, err := io.ReadAll(resp.Body)
			if err != nil || resp.StatusCode != tc.status || string(body) != tc.body || resp.Header.Get("Content-Range") != tc.contentRange {
				t.Fatalf("status=%d body=%q range=%q err=%v", resp.StatusCode, body, resp.Header.Get("Content-Range"), err)
			}
		})
	}
}
