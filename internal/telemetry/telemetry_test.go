package telemetry

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"slices"
	"sync"
	"testing"
	"time"

	"github.com/NeoLabs-Systems/neocloud"
	"github.com/NeoLabs-Systems/neocloud/internal/schema"
	"github.com/NeoLabs-Systems/neolabs-go/dbx"
	sdk "github.com/NeoLabs-Systems/neolabs-go/telemetry"
	"github.com/NeoLabs-Systems/neolabs-go/telemetry/manifest"
)

func TestManifestParses(t *testing.T) {
	m, err := manifest.Parse(neocloud.Manifest)
	if err != nil {
		t.Fatal(err)
	}
	if m.App != "neocloud" || m.Name != "NeoCloud" {
		t.Fatalf("app = %q %q", m.App, m.Name)
	}
	for _, feature := range []string{"files", "uploads", "shares", "vaults", "sync", "signing", "external-storage"} {
		if !slices.Contains(m.Features, feature) {
			t.Errorf("feature %q missing", feature)
		}
	}
	for _, name := range []string{"uploads", "downloads", "share_links", "devices_connected", "webdav_requests", "feature_actions", "upload_errors", "onboarding", "library", "setup"} {
		if _, ok := m.Events[name]; !ok || manifest.Builtin(name) {
			t.Errorf("event %q not declared", name)
		}
	}
	if len(m.Sections) == 0 {
		t.Fatal("no dashboard sections")
	}
}

func TestCategoryAndFileSize(t *testing.T) {
	for mime, want := range map[string]string{
		"image/heic": "photo", "video/mp4": "video", "audio/flac": "audio", "application/pdf": "document",
		"text/plain; charset=utf-8": "document", "application/vnd.openxmlformats-officedocument.wordprocessingml.document": "document",
		"application/zip": "archive", "application/octet-stream": "other", "": "other",
	} {
		if got := Category(mime); got != want {
			t.Errorf("Category(%q) = %q, want %q", mime, got, want)
		}
	}
	band := manifest.Prop{Type: manifest.TypeBand}
	for size, want := range map[int64]string{0: "<1mb", 5 << 20: "1mb-10mb", 200 << 20: "100mb-1gb", 20 << 30: "10gb+"} {
		got := FileSize(size)
		if got != want || !band.Allows(got) {
			t.Errorf("FileSize(%d) = %q, want %q (allowed %v)", size, got, want, band.Allows(got))
		}
	}
}

type collector struct {
	mu     sync.Mutex
	events []sdk.Event
	got    chan struct{}
}

func (c *collector) server(t *testing.T) *httptest.Server {
	t.Helper()
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		var b sdk.Batch
		raw, _ := io.ReadAll(r.Body)
		if err := json.Unmarshal(raw, &b); err != nil {
			t.Errorf("batch: %v", err)
		}
		c.mu.Lock()
		c.events = append(c.events, b.Events...)
		c.mu.Unlock()
		w.WriteHeader(http.StatusAccepted)
		select {
		case c.got <- struct{}{}:
		default:
		}
	}))
	t.Cleanup(srv.Close)
	return srv
}

func (c *collector) wait(t *testing.T) {
	t.Helper()
	select {
	case <-c.got:
	case <-time.After(5 * time.Second):
		t.Fatal("no batch arrived")
	}
}

func (c *collector) names() map[string]int64 {
	c.mu.Lock()
	defer c.mu.Unlock()
	out := map[string]int64{}
	for _, e := range c.events {
		out[e.Name] += e.Count
	}
	return out
}

// Every helper must produce values the manifest allows; anything else would be
// dropped silently in production.
func TestHelpersSendOnlyDeclaredValues(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	sink := &collector{got: make(chan struct{}, 8)}
	srv := sink.server(t)
	c, err := New(Config{
		Version: "1.2.3-beta.4", DataDir: t.TempDir(), Enabled: true,
		Getenv: func(key string) string {
			if key == "NEOANALYTICS_ENDPOINT" {
				return srv.URL
			}
			return ""
		},
	})
	if err != nil {
		t.Fatal(err)
	}
	Use(c)
	t.Cleanup(func() { Use(nil) })

	db, err := dbx.Open(ctx, filepath.Join(t.TempDir(), "neocloud.db"), dbx.Options{})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = db.Close() })
	if err := dbx.Migrate(ctx, db.W, schema.Steps()); err != nil {
		t.Fatal(err)
	}
	RegisterSnapshots(c, db.W, func() Setup { return Setup{Container: true, OCR: true} })

	c.Start(ctx)
	sink.wait(t)

	AdminCreated()
	Upload(3<<20, "image/jpeg", false)
	Upload(2<<30, "video/mp4", true)
	Download(10, "application/pdf", false)
	Download(10, "", true)
	DownloadZIP(false)
	DownloadZIP(true)
	ShareLink(true, "view_upload", true, false)
	ShareLink(false, "nonsense", false, true)
	DeviceConnected("android")
	DeviceConnected("")
	for _, action := range []string{VaultCreated, ImportStarted, ExternalStorageConnected, SigningDocumentCreated, DocumentEditOpened} {
		Action(action)
	}
	if !UploadError(http.StatusInsufficientStorage, "DISK_FULL") || !UploadError(500, "INTERNAL_ERROR") || UploadError(400, "INVALID_NAME") {
		t.Fatal("upload error classes")
	}
	failing := UploadErrors(func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusRequestEntityTooLarge)
		_, _ = w.Write([]byte(`{"error":"Too large","code":"FILE_TOO_LARGE"}`))
	})
	failing(httptest.NewRecorder(), httptest.NewRequest(http.MethodPut, "/api/upload", nil))
	dav := WebDAV(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodPut {
			w.WriteHeader(http.StatusCreated)
		}
	}))
	dav.ServeHTTP(httptest.NewRecorder(), httptest.NewRequest("PROPFIND", "/dav/", nil))
	dav.ServeHTTP(httptest.NewRecorder(), httptest.NewRequest(http.MethodPut, "/dav/a.txt", nil))

	c.Flush()
	sink.wait(t)

	if dropped := c.Status().Dropped; len(dropped) != 0 {
		t.Fatalf("dropped events: %v", dropped)
	}
	got := sink.names()
	want := map[string]int64{
		"install": 1, "host": 1, "library": 1, "setup": 1,
		"uploads": 2, "downloads": 4, "share_links": 2, "devices_connected": 2,
		"feature_actions": 5, "upload_errors": 3, "webdav_requests": 2,
		// admin_created, first_upload, first_share, client_connected: once each.
		"onboarding": 4,
	}
	for name, n := range want {
		if got[name] != n {
			t.Errorf("%s = %d, want %d (all %v)", name, got[name], n, got)
		}
	}
}

func TestDisabledClientIsSilent(t *testing.T) {
	c, err := New(Config{Version: "1.0.0", DataDir: t.TempDir(), Enabled: false, Getenv: func(string) string { return "" }})
	if err != nil {
		t.Fatal(err)
	}
	Use(c)
	t.Cleanup(func() { Use(nil) })
	Upload(1, "image/png", false)
	if c.Enabled() || c.InstallID() != "" {
		t.Fatal("client reports although ANALYTICS_ENABLED is false")
	}
	if page := c.InjectScript("<html><head></head></html>"); page != "<html><head></head></html>" {
		t.Fatalf("script injected while disabled: %s", page)
	}
}

func TestChannel(t *testing.T) {
	for version, want := range map[string]string{"0.1.2-beta.0": "beta", "1.0.0": "stable", "dev": "dev"} {
		if got := Channel(version); got != want {
			t.Errorf("Channel(%q) = %q, want %q", version, got, want)
		}
	}
}
