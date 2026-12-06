package telemetry

import (
	"context"
	"database/sql"
	"encoding/json"
	"net/http"

	sdk "github.com/NeoLabs-Systems/neolabs-go/telemetry"
)

// Setup is the state of the optional parts the setup snapshot reports.
type Setup struct {
	Container      bool
	AI             bool
	FullTextSearch bool
	OfficePreview  bool
	OCR            bool
	Email          bool
}

// RegisterSnapshots adds the hourly library and setup snapshots. setup is read
// at each snapshot, so changes in the admin settings show up without a restart.
func RegisterSnapshots(c *Client, db *sql.DB, setup func() Setup) {
	c.Snapshot("library", func(ctx context.Context) (Props, bool) {
		return library(ctx, db)
	})
	if setup != nil {
		c.Snapshot("setup", func(context.Context) (Props, bool) {
			s := setup()
			install := "binary"
			if s.Container {
				install = "container"
			}
			return Props{
				"install": install, "ai": boolValue(s.AI), "full_text_search": boolValue(s.FullTextSearch),
				"office_preview": boolValue(s.OfficePreview), "ocr": boolValue(s.OCR), "email": boolValue(s.Email),
			}, true
		})
	}
}

func library(ctx context.Context, db *sql.DB) (Props, bool) {
	var storage int64
	var files, users, links int
	var vaults, external bool
	err := db.QueryRowContext(ctx, `SELECT
		(SELECT COALESCE(SUM(used_bytes),0) FROM users),
		(SELECT COUNT(*) FROM nodes WHERE type='file' AND trashed_at IS NULL),
		(SELECT COUNT(*) FROM users WHERE disabled_at IS NULL),
		(SELECT COUNT(*) FROM shares WHERE revoked_at IS NULL AND (expires_at IS NULL OR datetime(expires_at)>datetime('now'))),
		EXISTS(SELECT 1 FROM vaults),
		EXISTS(SELECT 1 FROM external_mounts)`).Scan(&storage, &files, &users, &links, &vaults, &external)
	if err != nil {
		return nil, false
	}
	return Props{
		"storage_gib":      sdk.SizeBand(storage),
		"files":            sdk.Band(float64(files), 1, 100, 1000, 10000, 100000, 1000000),
		"users":            sdk.CountBand(users),
		"share_links":      sdk.CountBand(links),
		"vaults":           boolValue(vaults),
		"external_storage": boolValue(external),
	}, true
}

// UploadErrors counts the failures of an upload endpoint by the error code its
// JSON answer carries. Successful answers pass through untouched.
func UploadErrors(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if !client().Enabled() {
			next(w, r)
			return
		}
		capture := &errorCapture{statusWriter: statusWriter{ResponseWriter: w}}
		next(capture, r)
		if status := capture.code(); status >= 400 {
			UploadError(status, capture.errorCode)
		}
	}
}

type errorCapture struct {
	statusWriter
	errorCode string
	seen      bool
}

func (c *errorCapture) Write(b []byte) (int, error) {
	if c.status == 0 {
		c.status = http.StatusOK
	}
	if c.status >= 400 && !c.seen {
		c.seen = true
		var body struct {
			Code string `json:"code"`
		}
		if json.Unmarshal(b, &body) == nil {
			c.errorCode = body.Code
		}
	}
	return c.ResponseWriter.Write(b)
}
