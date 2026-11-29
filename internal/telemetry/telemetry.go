// Package telemetry is NeoCloud's NeoAnalytics reporting. It creates the shared
// NeoLabs client from the embedded manifest (neoanalytics.yaml in the repository
// root) and gives the rest of the server small typed helpers, so every event
// name and value the code can send sits in this package and the manifest.
//
// The helpers report to the client set with Use. Before that, and whenever
// ANALYTICS_ENABLED is false, they do nothing.
package telemetry

import (
	"log/slog"
	"net/http"
	"strings"
	"sync/atomic"
	"time"

	"github.com/NeoLabs-Systems/neocloud"
	sdk "github.com/NeoLabs-Systems/neolabs-go/telemetry"
)

// Key is NeoCloud's public NeoAnalytics write key. It only allows sending reports
// that match the manifest.
const Key = "nd_pub_0e646ee2f3709c7b70e602db6a15f0cf"

// Client is the shared NeoLabs telemetry client.
type Client = sdk.Client

// Props are the properties of one event.
type Props = sdk.Props

// Paths the server answers for its own web and native clients.
const (
	ScriptPath = sdk.ScriptPath
	RelayPath  = sdk.RelayPath
)

// Config is what New needs from the server.
type Config struct {
	Version string
	DataDir string
	// Enabled is the server's ANALYTICS_ENABLED setting, read from the
	// environment and the .env file.
	Enabled   bool
	Getenv    func(string) string
	StartedAt time.Time
	Logger    *slog.Logger
}

// New creates the client from the embedded manifest.
func New(cfg Config) (*Client, error) {
	getenv := cfg.Getenv
	if getenv == nil {
		getenv = func(string) string { return "" }
	}
	enabled := cfg.Enabled
	return sdk.New(sdk.Config{
		Manifest: neocloud.Manifest,
		Version:  cfg.Version,
		Channel:  Channel(cfg.Version),
		Key:      Key,
		DataDir:  cfg.DataDir,
		Getenv: func(key string) string {
			// The .env file can switch reporting off too, not only the
			// process environment the client reads by itself.
			if key == "ANALYTICS_ENABLED" && !enabled {
				return "false"
			}
			return getenv(key)
		},
		Logger:    cfg.Logger,
		StartedAt: cfg.StartedAt,
	})
}

// Channel is the release channel a version belongs to.
func Channel(version string) string {
	switch {
	case strings.Contains(version, "-beta"):
		return "beta"
	case strings.Contains(version, "-dev"), version == "" || version == "dev":
		return "dev"
	}
	return "stable"
}

var current atomic.Pointer[Client]

// Use makes c the client the helpers report to.
func Use(c *Client) { current.Store(c) }

// client is the current client; nil is a valid, silent client.
func client() *Client { return current.Load() }

// count adds one to a counter event.
func count(name string, props Props) { client().Count(name, props, 1) }

// File categories derived from a MIME type.
const (
	categoryPhoto    = "photo"
	categoryVideo    = "video"
	categoryAudio    = "audio"
	categoryDocument = "document"
	categoryArchive  = "archive"
	categoryOther    = "other"
)

// Category sorts a MIME type into one of the manifest's file categories.
func Category(mime string) string {
	mime = strings.ToLower(strings.TrimSpace(mime))
	if i := strings.IndexByte(mime, ';'); i >= 0 {
		mime = strings.TrimSpace(mime[:i])
	}
	switch {
	case strings.HasPrefix(mime, "image/"):
		return categoryPhoto
	case strings.HasPrefix(mime, "video/"):
		return categoryVideo
	case strings.HasPrefix(mime, "audio/"):
		return categoryAudio
	case strings.HasPrefix(mime, "text/"),
		mime == "application/pdf", mime == "application/rtf", mime == "application/msword",
		mime == "application/epub+zip", mime == "application/json", mime == "application/xml",
		strings.HasPrefix(mime, "application/vnd.ms-"),
		strings.HasPrefix(mime, "application/vnd.openxmlformats-officedocument."),
		strings.HasPrefix(mime, "application/vnd.oasis.opendocument."):
		return categoryDocument
	case mime == "application/zip", mime == "application/gzip", mime == "application/x-tar",
		mime == "application/x-7z-compressed", mime == "application/vnd.rar", mime == "application/x-rar-compressed",
		mime == "application/x-bzip2", mime == "application/x-xz":
		return categoryArchive
	}
	return categoryOther
}

// FileSize is the band of one file's size.
func FileSize(bytes int64) string {
	const mb = 1 << 20
	switch {
	case bytes < mb:
		return "<1mb"
	case bytes < 10*mb:
		return "1mb-10mb"
	case bytes < 100*mb:
		return "10mb-100mb"
	case bytes < 1024*mb:
		return "100mb-1gb"
	case bytes < 10*1024*mb:
		return "1gb-10gb"
	}
	return "10gb+"
}

// Upload counts one stored file. chunked marks a resumable upload in parts.
func Upload(size int64, mime string, chunked bool) {
	method := "direct"
	if chunked {
		method = "chunked"
	}
	count("uploads", Props{"size": FileSize(size), "category": Category(mime), "method": method})
	client().Step("onboarding", "first_upload")
}

// Download counts one file saved from the app or from a share link.
func Download(size int64, mime string, viaShare bool) {
	via := "app"
	if viaShare {
		via = "share"
	}
	count("downloads", Props{"size": FileSize(size), "category": Category(mime), "via": via})
}

// DownloadZIP counts one ZIP download; its size is not known up front.
func DownloadZIP(viaShare bool) {
	via := "zip"
	if viaShare {
		via = "share"
	}
	count("downloads", Props{"via": via})
}

// ShareLink counts one public link.
func ShareLink(folder bool, mode string, password, expires bool) {
	target := "file"
	if folder {
		target = "folder"
	}
	switch mode {
	case "view", "view_upload", "upload_only":
	default:
		mode = "view"
	}
	count("share_links", Props{"target": target, "mode": mode, "password": boolValue(password), "expires": boolValue(expires)})
	client().Step("onboarding", "first_share")
}

// DeviceConnected counts one client sign-in by platform.
func DeviceConnected(platform string) {
	switch platform {
	case "windows", "macos", "linux", "android", "ios", "lite", "webdav":
	default:
		platform = "other"
	}
	count("devices_connected", Props{"platform": platform})
	client().Step("onboarding", "client_connected")
}

// AdminCreated records the first account of the server.
func AdminCreated() { client().Step("onboarding", "admin_created") }

// Feature actions.
const (
	VaultCreated             = "vault_created"
	ImportStarted            = "import_started"
	ExternalStorageConnected = "external_storage_connected"
	SigningDocumentCreated   = "signing_document_created"
	DocumentEditOpened       = "document_edit_opened"
)

// Action counts one use of a feature (one of the constants above).
func Action(action string) { count("feature_actions", Props{"action": action}) }

// uploadErrorClasses maps the upload API's error codes to the manifest's
// classes; codes not listed here (bad input, missing folders) are not errors
// of the upload itself.
var uploadErrorClasses = map[string]string{
	"QUOTA_EXCEEDED":     "quota_exceeded",
	"FILE_TOO_LARGE":     "too_large",
	"DISK_FULL":          "disk_full",
	"NODE_LIMIT":         "node_limit",
	"CHECKSUM_MISMATCH":  "checksum_mismatch",
	"SIZE_MISMATCH":      "size_mismatch",
	"NAME_EXISTS":        "name_conflict",
	"ETAG_MISMATCH":      "name_conflict",
	"UPLOAD_ABORTED":     "aborted",
	"UPLOAD_NOT_FOUND":   "expired",
	"UPLOAD_INCOMPLETE":  "aborted",
	"WOPI_LOCK_MISMATCH": "name_conflict",
}

// UploadError counts a failed upload from the response's status and error
// code. It reports whether the failure was counted.
func UploadError(status int, code string) bool {
	class, ok := uploadErrorClasses[code]
	if !ok && status >= 500 {
		class, ok = "server_error", true
	}
	if ok {
		client().Error("upload_errors", class)
	}
	return ok
}

// WebDAV counts WebDAV requests by operation and outcome.
func WebDAV(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c := client()
		if !c.Enabled() {
			next.ServeHTTP(w, r)
			return
		}
		sw := &statusWriter{ResponseWriter: w}
		next.ServeHTTP(sw, r)
		operation := "write"
		switch r.Method {
		case http.MethodGet, http.MethodHead, http.MethodOptions, "PROPFIND":
			operation = "read"
		}
		outcome := "ok"
		switch status := sw.code(); {
		case status >= 500:
			outcome = "server_error"
		case status >= 400:
			outcome = "client_error"
		}
		c.Count("webdav_requests", Props{"operation": operation, "outcome": outcome}, 1)
	})
}

func boolValue(v bool) string {
	if v {
		return "true"
	}
	return "false"
}

type statusWriter struct {
	http.ResponseWriter
	status int
}

func (s *statusWriter) WriteHeader(code int) {
	if s.status == 0 {
		s.status = code
	}
	s.ResponseWriter.WriteHeader(code)
}

func (s *statusWriter) Write(b []byte) (int, error) {
	if s.status == 0 {
		s.status = http.StatusOK
	}
	return s.ResponseWriter.Write(b)
}

func (s *statusWriter) Flush() {
	if f, ok := s.ResponseWriter.(http.Flusher); ok {
		f.Flush()
	}
}

func (s *statusWriter) Unwrap() http.ResponseWriter { return s.ResponseWriter }

func (s *statusWriter) code() int {
	if s.status == 0 {
		return http.StatusOK
	}
	return s.status
}
