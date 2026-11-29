package application_test

import (
	"strings"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/apptest"
)

func TestTelemetryStatusIsAdminOnly(t *testing.T) {
	server := apptest.Start(t, map[string]string{"NEOANALYTICS_ENDPOINT": "http://127.0.0.1:9/v1/ingest"})
	admin := server.Register(t, "alice")
	member := server.Register(t, "bob")

	member.Expect(t, 403, "GET", "/api/admin/telemetry", nil)
	member.Expect(t, 403, "POST", "/api/admin/telemetry", nil)
	status := admin.Call(t, 200, "GET", "/api/admin/telemetry", nil)
	first, _ := status["install_id"].(string)
	if status["enabled"] != true || status["app"] != "neocloud" || len(first) != 26 {
		t.Fatalf("status = %v", status)
	}
	reset := admin.Call(t, 200, "POST", "/api/admin/telemetry", nil)
	if next, _ := reset["install_id"].(string); len(next) != 26 || next == first {
		t.Fatalf("reset id = %q, was %q", next, first)
	}

	// Browsers only ever talk to this server.
	policy := server.Visitor(t).Expect(t, 200, "GET", "/api/health", nil).Header.Get("Content-Security-Policy")
	if strings.Contains(policy, "data.neo.eu.com") {
		t.Fatalf("policy still allows NeoAnalytics: %q", policy)
	}
	relay := server.Visitor(t).Do(t, "POST", "/_neolabs/telemetry", []byte(`{"events":[{"name":"web_views","props":{"page":"landing"}}]}`), "Content-Type", "application/json")
	if relay.Status != 204 {
		t.Fatalf("relay = %d %s", relay.Status, relay.Body)
	}
}

func TestTelemetryOffKeepsStatusEmpty(t *testing.T) {
	server := apptest.Start(t, map[string]string{"ANALYTICS_ENABLED": "false"})
	admin := server.Register(t, "alice")
	status := admin.Call(t, 200, "GET", "/api/admin/telemetry", nil)
	if status["enabled"] != false || status["install_id"] != "" {
		t.Fatalf("status = %v", status)
	}
	if relay := server.Visitor(t).Do(t, "POST", "/_neolabs/telemetry", []byte(`{}`)); relay.Status != 404 {
		t.Fatalf("relay while off = %d", relay.Status)
	}
}
