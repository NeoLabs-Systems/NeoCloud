package application

import (
	"log/slog"
	"net/http"

	"github.com/NeoLabs-Systems/neocloud/internal/telemetry"
	"github.com/NeoLabs-Systems/neocloud/internal/updates"
)

// telemetryRoutes lets administrators see what the server reports to NeoAnalytics
// (installation id, last payload, manifest) and reset the installation id.
func telemetryRoutes(mux *http.ServeMux, client *telemetry.Client, gate updates.Gate, audit updates.Audit) {
	status := client.StatusHandler()
	mux.Handle("GET /api/admin/telemetry", gate(false, func(w http.ResponseWriter, r *http.Request, _ int64) {
		status.ServeHTTP(w, r)
	}))
	mux.Handle("POST /api/admin/telemetry", gate(true, func(w http.ResponseWriter, r *http.Request, adminID int64) {
		status.ServeHTTP(w, r)
		if err := audit(r, adminID, "telemetry.install_id.reset", map[string]any{}); err != nil {
			slog.Error("Could not record the installation id reset in the audit log", "error", err)
		}
	}))
}
