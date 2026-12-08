package conversions

import (
	"bytes"
	"context"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/convert"
	"github.com/NeoLabs-Systems/neocloud/internal/files"
)

type fakeFiles struct {
	mu     sync.Mutex
	files  map[string]files.ReadableFile
	data   map[string][]byte
	stored map[string][]byte
	parent map[string]string
}

func (f *fakeFiles) add(id, name, parent string, own bool, content string) {
	data := []byte(content)
	f.data[id] = data
	f.files[id] = files.ReadableFile{ID: id, Name: name, Size: int64(len(data)), ParentID: parent, Own: own,
		Open: func(context.Context) (io.ReadCloser, error) { return io.NopCloser(bytes.NewReader(data)), nil }}
}

func (f *fakeFiles) OpenReadable(_ context.Context, viewer int64, id string) (files.ReadableFile, error) {
	file, ok := f.files[id]
	if !ok || viewer != 7 {
		return files.ReadableFile{}, files.ErrNotReadable
	}
	return file, nil
}

func (f *fakeFiles) StoreGeneratedStream(_ context.Context, _ int64, parentID, name string, size int64, content io.Reader) (files.GeneratedFile, error) {
	data, err := io.ReadAll(content)
	if err != nil || int64(len(data)) != size {
		return files.GeneratedFile{}, io.ErrUnexpectedEOF
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	f.stored[name], f.parent[name] = data, parentID
	return files.GeneratedFile{ID: "new-" + name, Name: name, Size: size}, nil
}

func setup(t *testing.T) (*fakeFiles, http.Handler) {
	t.Helper()
	store := &fakeFiles{files: map[string]files.ReadableFile{}, data: map[string][]byte{}, stored: map[string][]byte{}, parent: map[string]string{}}
	h, err := New(context.Background(), Options{Files: store, Service: convert.New(2, convert.Native{}),
		ResolveUser: func(r *http.Request) (int64, bool) { return 7, r.Header.Get("X-Test-User") == "7" }})
	if err != nil {
		t.Fatal(err)
	}
	mux := http.NewServeMux()
	h.Routes(mux)
	return store, mux
}

func call(t *testing.T, mux http.Handler, method, path, body string) (int, map[string]any) {
	t.Helper()
	r := httptest.NewRequest(method, path, strings.NewReader(body))
	r.Header.Set("X-Test-User", "7")
	r.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	mux.ServeHTTP(w, r)
	var out map[string]any
	_ = json.Unmarshal(w.Body.Bytes(), &out)
	return w.Code, out
}

func TestConvertJobs(t *testing.T) {
	store, mux := setup(t)
	store.add("a", "Notes.md", "folder-1", true, "# Hello\n\nWorld")
	store.add("b", "Shared.csv", "someone-elses", false, "a,b\n1,2\n")

	code, body := call(t, mux, "GET", "/api/convert/files/a", "")
	if code != 200 || !strings.Contains(mustJSON(body["targets"]), `"id":"docx"`) {
		t.Fatalf("targets: %d %v", code, body)
	}
	if strings.Contains(mustJSON(body), "built-in") {
		t.Error("engine names reach the apps")
	}

	code, body = call(t, mux, "POST", "/api/convert/jobs", `{"nodeIds":["a"],"target":"mp3"}`)
	if code != http.StatusUnprocessableEntity || body["code"] != "UNSUPPORTED" {
		t.Fatalf("md → mp3: %d %v", code, body)
	}

	code, body = call(t, mux, "POST", "/api/convert/jobs", `{"nodeIds":["a","b","a"],"target":"pdf"}`)
	if code != http.StatusAccepted || len(body["jobs"].([]any)) != 2 {
		t.Fatalf("start: %d %v", code, body)
	}
	deadline := time.Now().Add(10 * time.Second)
	for {
		_, list := call(t, mux, "GET", "/api/convert/jobs", "")
		done := 0
		for _, j := range list["jobs"].([]any) {
			switch j.(map[string]any)["state"] {
			case "done":
				done++
			case "failed":
				t.Fatalf("job failed: %v", j)
			}
		}
		if done == 2 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("jobs did not finish: %v", list)
		}
		time.Sleep(20 * time.Millisecond)
	}
	if !bytes.HasPrefix(store.stored["Notes.pdf"], []byte("%PDF-")) {
		t.Error("Notes.pdf is not a PDF")
	}
	if store.parent["Notes.pdf"] != "folder-1" || store.parent["Shared.pdf"] != "root" {
		t.Errorf("results saved in %v", store.parent)
	}

	code, _ = call(t, mux, "POST", "/api/convert/jobs", `{"nodeIds":["missing"],"target":"pdf"}`)
	if code != http.StatusNotFound {
		t.Errorf("missing file: %d", code)
	}
}

func mustJSON(v any) string {
	out, _ := json.Marshal(v)
	return string(out)
}
