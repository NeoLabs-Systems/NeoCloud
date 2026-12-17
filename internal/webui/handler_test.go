package webui

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/telemetry"
)

func testHandler(t testing.TB) (*Handler, string) {
	t.Helper()
	dir := t.TempDir()
	for name, body := range map[string]string{
		"index.html":                `<!doctype html><html><head><base href="/"></head><body>NeoCloud</body></html>`,
		"flutter_bootstrap.js":      "boot();",
		"flutter_service_worker.js": "worker();",
		"version.json":              `{"version":"test"}`,
		"assets/app.hash.js":        "asset();",
		"precache_manifest.json":    `[{"url":"assets/app.hash.js","urlHashed":true}]`,
	} {
		path := filepath.Join(dir, name)
		if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte(body), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	landing := t.TempDir()
	for name, body := range map[string]string{
		"index.html":  "<html><head></head><body>landing</body></html>",
		"share.html":  "<html>share</html>",
		"status.html": "<html>status</html>",
		"404.html":    "<html>nothing here</html>",
		"css/a.css":   "body{}",
		".env":        "secret",
	} {
		path := filepath.Join(landing, name)
		if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte(body), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	h, err := New(Options{WebDir: dir, LandingDir: landing})
	if err != nil {
		t.Fatal(err)
	}
	return h, dir
}

func serve(h *Handler, method, path string) *httptest.ResponseRecorder {
	mux := http.NewServeMux()
	h.Routes(mux)
	w := httptest.NewRecorder()
	mux.ServeHTTP(w, httptest.NewRequest(method, path, nil))
	return w
}

func TestSPAFallbackAndCachePolicy(t *testing.T) {
	h, _ := testHandler(t)
	for _, path := range []string{"/app/", "/app/index.html", "/app/missing/route"} {
		w := serve(h, http.MethodGet, path)
		if w.Code != http.StatusOK || !strings.Contains(w.Body.String(), `<base href="/app/">`) {
			t.Fatalf("%s response=%d %q", path, w.Code, w.Body.String())
		}
		if got := w.Header().Get("Cache-Control"); got != "no-cache" {
			t.Fatalf("%s Cache-Control=%q", path, got)
		}
	}
}

func TestStaticAssetsSetNoCacheForMutableAndImmutableForHashed(t *testing.T) {
	h, _ := testHandler(t)
	for _, name := range []string{"flutter_bootstrap.js", "flutter_service_worker.js", "version.json"} {
		w := serve(h, http.MethodGet, "/app/"+name)
		if w.Code != http.StatusOK || w.Header().Get("Cache-Control") != "no-cache" {
			t.Fatalf("%s response=%d headers=%v", name, w.Code, w.Header())
		}
	}
	w := serve(h, http.MethodGet, "/app/assets/app.hash.js")
	if w.Code != http.StatusOK || w.Header().Get("Cache-Control") != "public, max-age=31536000, immutable" || !strings.Contains(w.Header().Get("Content-Type"), "javascript") {
		t.Fatalf("hashed asset response=%d headers=%v", w.Code, w.Header())
	}
}

func TestSigningShellHasCredentialSafeHeadersAndLocalOnlyCSP(t *testing.T) {
	h, _ := testHandler(t)
	w := serve(h, http.MethodGet, "/app/sign/abc")
	if w.Code != http.StatusOK || w.Header().Get("Referrer-Policy") != "no-referrer" || w.Header().Get("X-Robots-Tag") != "noindex, nofollow" {
		t.Fatalf("signing response=%d headers=%v", w.Code, w.Header())
	}
	csp := w.Header().Get("Content-Security-Policy")
	for _, required := range []string{"default-src 'self'", "connect-src 'self' data: blob:", "font-src 'self' data:", "frame-ancestors 'none'"} {
		if !strings.Contains(csp, required) {
			t.Errorf("signing CSP missing %q: %s", required, csp)
		}
	}
	if strings.Contains(csp, "gstatic") || strings.Contains(csp, "fonts.googleapis") {
		t.Fatalf("external asset origin in signing CSP: %s", csp)
	}
}

func TestAssetPathCannotEscapeRootAndMissingBuildIsUnavailable(t *testing.T) {
	h, dir := testHandler(t)
	outside := filepath.Join(filepath.Dir(dir), "outside-secret")
	if err := os.WriteFile(outside, []byte("secret"), 0o600); err != nil {
		t.Fatal(err)
	}
	defer os.Remove(outside)
	w := serve(h, http.MethodGet, "/app/%2e%2e/outside-secret")
	if strings.Contains(w.Body.String(), "secret") {
		t.Fatalf("path escaped asset root: %q", w.Body.String())
	}
	missing, err := New(Options{WebDir: filepath.Join(t.TempDir(), "missing"), LandingDir: t.TempDir()})
	if err != nil {
		t.Fatal(err)
	}
	w = serve(missing, http.MethodGet, "/app/")
	if w.Code != http.StatusServiceUnavailable {
		t.Fatalf("missing build status=%d body=%q", w.Code, w.Body.String())
	}
}

func TestHeadAppShellDoesNotReturnBody(t *testing.T) {
	h, _ := testHandler(t)
	w := serve(h, http.MethodHead, "/app/")
	if w.Code != http.StatusOK || w.Body.Len() != 0 {
		t.Fatalf("HEAD status=%d body=%q", w.Code, w.Body.String())
	}
}

func TestLandingShareStatusAndNotFoundPages(t *testing.T) {
	h, _ := testHandler(t)
	for path, want := range map[string]string{"/": "landing", "/status": "status", "/css/a.css": "body{}", "/s/token": "share", "/s/token/": "share"} {
		w := serve(h, http.MethodGet, path)
		if w.Code != http.StatusOK || !strings.Contains(w.Body.String(), want) {
			t.Fatalf("%s response=%d %q", path, w.Code, w.Body.String())
		}
	}
	share := serve(h, http.MethodGet, "/s/token")
	if share.Header().Get("Referrer-Policy") != "no-referrer" || share.Header().Get("Cache-Control") != noStore {
		t.Fatalf("share headers=%v", share.Header())
	}
	for path, accept := range map[string]string{"/nope": "text/html,*/*", "/.env": "text/html", "/../etc/passwd": "text/html"} {
		mux := http.NewServeMux()
		h.Routes(mux)
		r := httptest.NewRequest(http.MethodGet, "/", nil)
		r.URL.Path = path
		r.Header.Set("Accept", accept)
		w := httptest.NewRecorder()
		h.site(w, r)
		if w.Code != http.StatusNotFound || !strings.Contains(w.Body.String(), "nothing here") {
			t.Fatalf("%s response=%d %q", path, w.Code, w.Body.String())
		}
	}
	api := serve(h, http.MethodDelete, "/api/unknown")
	if api.Code != http.StatusNotFound || !strings.Contains(api.Body.String(), `"code":"NOT_FOUND"`) {
		t.Fatalf("api response=%d %q", api.Code, api.Body.String())
	}
	if w := serve(h, http.MethodGet, telemetry.ScriptPath); w.Code == http.StatusOK {
		t.Fatalf("telemetry script served without a client: %d", w.Code)
	}
}

func telemetryClient(t *testing.T, enabled bool) *telemetry.Client {
	t.Helper()
	c, err := telemetry.New(telemetry.Config{Version: "1.0.0", DataDir: t.TempDir(), Enabled: enabled, Getenv: localEndpoint})
	if err != nil {
		t.Fatal(err)
	}
	return c
}

func TestTelemetryOnLandingAndAppButNeverOnSharesOrSigning(t *testing.T) {
	h, _ := testHandler(t)
	h.options.Telemetry = telemetryClient(t, true)
	for path, want := range map[string]bool{"/": true, "/app/": true, "/app/sign/abc": false, "/s/token": false} {
		if got := strings.Contains(serve(h, http.MethodGet, path).Body.String(), telemetry.ScriptPath); got != want {
			t.Errorf("%s telemetry = %v", path, got)
		}
	}
	if w := serve(h, http.MethodGet, telemetry.ScriptPath); w.Code != http.StatusOK || !strings.Contains(w.Body.String(), telemetry.RelayPath) {
		t.Fatalf("script = %d", w.Code)
	}
	w := httptest.NewRecorder()
	mux := http.NewServeMux()
	h.Routes(mux)
	mux.ServeHTTP(w, httptest.NewRequest(http.MethodPost, telemetry.RelayPath, strings.NewReader(`{"events":[{"name":"web_views","props":{"page":"app"}}]}`)))
	if w.Code != http.StatusNoContent {
		t.Fatalf("relay = %d", w.Code)
	}
}

func TestTelemetryDisabledLeavesPagesAlone(t *testing.T) {
	h, _ := testHandler(t)
	h.options.Telemetry = telemetryClient(t, false)
	for _, path := range []string{"/", "/app/"} {
		if strings.Contains(serve(h, http.MethodGet, path).Body.String(), telemetry.ScriptPath) {
			t.Errorf("%s has the telemetry script while reporting is off", path)
		}
	}
	for _, method := range []string{http.MethodGet, http.MethodPost} {
		path := telemetry.ScriptPath
		if method == http.MethodPost {
			path = telemetry.RelayPath
		}
		if w := serve(h, method, path); w.Code != http.StatusNotFound {
			t.Errorf("%s %s while off = %d", method, path, w.Code)
		}
	}
}

// localEndpoint keeps the client under test pointed at a local address; the
// SDK never reports to the real service from tests.
func localEndpoint(key string) string {
	if key == "NEOANALYTICS_ENDPOINT" {
		return "http://127.0.0.1:9/v1/ingest"
	}
	return ""
}

func TestSignedInVisitorsOfTheLandingPageGoToTheApp(t *testing.T) {
	h, _ := testHandler(t)
	h.options.SignedIn = func(r *http.Request) bool { return r.Header.Get("X-Test-Session") == "live" }
	mux := http.NewServeMux()
	h.Routes(mux)
	get := func(path string, signedIn bool) *httptest.ResponseRecorder {
		r := httptest.NewRequest(http.MethodGet, path, nil)
		if signedIn {
			r.Header.Set("X-Test-Session", "live")
		}
		w := httptest.NewRecorder()
		mux.ServeHTTP(w, r)
		return w
	}
	if w := get("/", true); w.Code != http.StatusFound || w.Header().Get("Location") != "/app/?from=landing" {
		t.Fatalf("signed in: %d %q", w.Code, w.Header().Get("Location"))
	}
	if w := get("/?home=1", true); w.Code != http.StatusOK || !strings.Contains(w.Body.String(), "landing") {
		t.Fatalf("way back: %d %q", w.Code, w.Body.String())
	}
	if w := get("/", false); w.Code != http.StatusOK || !strings.Contains(w.Body.String(), "landing") {
		t.Fatalf("signed out: %d %q", w.Code, w.Body.String())
	}
	if w := get("/status", true); w.Code != http.StatusOK {
		t.Fatalf("other pages: %d", w.Code)
	}
}

func BenchmarkLandingAsset(b *testing.B) {
	h, _ := testHandler(b)
	// Model an ordinary home page. Its contents should not be allocated for
	// each stylesheet, image, font or script served from the same directory.
	if err := os.WriteFile(filepath.Join(h.options.LandingDir, "index.html"), []byte(strings.Repeat("x", 16384)), 0600); err != nil {
		b.Fatal(err)
	}
	mux := http.NewServeMux()
	h.Routes(mux)
	r := httptest.NewRequest(http.MethodGet, "/css/a.css", nil)
	b.ReportAllocs()
	for b.Loop() {
		w := httptest.NewRecorder()
		mux.ServeHTTP(w, r)
		if w.Code != http.StatusOK {
			b.Fatal(w.Code)
		}
	}
}
