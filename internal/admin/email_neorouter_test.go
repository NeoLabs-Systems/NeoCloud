package admin

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"sync/atomic"
	"testing"
)

// fakeNeoRouter answers the mailbox list the way NeoRouter does for an app key.
func fakeNeoRouter(t *testing.T, failing *atomic.Bool) *httptest.Server {
	t.Helper()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("Authorization") != "Bearer router-key" || r.URL.Path != "/v1/mail/mailboxes" {
			http.Error(w, `{"error":{"message":"not found"}}`, http.StatusNotFound)
			return
		}
		if failing != nil && failing.Load() {
			http.Error(w, "down", http.StatusServiceUnavailable)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"mailboxes":[
			{"id":"mb_send","name":"Support","emailAddress":"support@example.test","displayName":"Neo Support","permissions":["read","send"]},
			{"id":"mb_read","name":"Archive","emailAddress":"archive@example.test","displayName":"","permissions":["read"]}]}`))
	}))
	t.Cleanup(server.Close)
	return server
}

func neoRouterEmailHandler(t *testing.T, envFile string, connection func(context.Context) (string, string), applied *int) *http.ServeMux {
	t.Helper()
	db, _ := testHandler(t)
	h, err := New(Options{DB: db.W, EnvFile: envFile, NeoRouter: connection,
		OnEmailChanged: func() { *applied++ },
		ResolvePrincipal: func(r *http.Request) (Principal, bool) {
			p, ok := r.Context().Value(principalContextKey{}).(testPrincipal)
			return Principal{UserID: p.ID}, ok
		},
	})
	if err != nil {
		t.Fatal(err)
	}
	mux := http.NewServeMux()
	h.ServerConfigRoutes(mux)
	return mux
}

func TestEmailNeoRouterMailboxWithoutConnection(t *testing.T) {
	t.Setenv(emailMailboxKey, "")
	applied := 0
	mux := neoRouterEmailHandler(t, mailEnvFile(t), func(context.Context) (string, string) { return "", "" }, &applied)
	admin := testPrincipal{ID: 1}

	get := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email", "")
	if get.Code != http.StatusOK || !strings.Contains(get.Body.String(), `"neorouterConnected":false`) || !strings.Contains(get.Body.String(), `"neorouterMailbox":""`) {
		t.Fatalf("get=%d %s", get.Code, get.Body.String())
	}
	list := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email/neorouter-mailboxes", "")
	if list.Code != http.StatusOK || !strings.Contains(list.Body.String(), `"connected":false`) || !strings.Contains(list.Body.String(), `"mailboxes":[]`) {
		t.Fatalf("list=%d %s", list.Code, list.Body.String())
	}
	put := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"mb_send"}`)
	if put.Code != http.StatusConflict || applied != 0 {
		t.Fatalf("put=%d applied=%d %s", put.Code, applied, put.Body.String())
	}
}

func TestEmailNeoRouterMailboxIsListedCheckedAndSaved(t *testing.T) {
	t.Setenv(emailMailboxKey, "")
	failing := &atomic.Bool{}
	router := fakeNeoRouter(t, failing)
	envFile := mailEnvFile(t, "NEOCLOUD_EMAIL_FROM=ops@example.test", "NEOCLOUD_EMAIL_SMTP_HOST=smtp.example.test")
	applied := 0
	mux := neoRouterEmailHandler(t, envFile, func(context.Context) (string, string) { return router.URL + "/v1", "router-key" }, &applied)
	admin := testPrincipal{ID: 1}

	denied := adminRequest(mux, testPrincipal{ID: 2}, http.MethodGet, "/api/admin/config/email/neorouter-mailboxes", "")
	if denied.Code != http.StatusForbidden {
		t.Fatalf("non-admin list=%d %s", denied.Code, denied.Body.String())
	}
	list := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email/neorouter-mailboxes", "")
	body := list.Body.String()
	if list.Code != http.StatusOK || !strings.Contains(body, `"connected":true`) || !strings.Contains(body, `"id":"mb_send"`) ||
		!strings.Contains(body, `"emailAddress":"support@example.test"`) || strings.Contains(body, "mb_read") || strings.Contains(body, "router-key") {
		t.Fatalf("list=%d %s", list.Code, body)
	}
	if get := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email", ""); !strings.Contains(get.Body.String(), `"neorouterConnected":true`) {
		t.Fatalf("get=%s", get.Body.String())
	}

	for _, id := range []string{"mb_read", "mb_unknown"} {
		put := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"`+id+`"}`)
		if put.Code != http.StatusBadRequest {
			t.Fatalf("%s put=%d %s", id, put.Code, put.Body.String())
		}
	}
	put := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"mb_send"}`)
	if put.Code != http.StatusOK || applied != 1 || !strings.Contains(put.Body.String(), `"neorouterMailbox":"mb_send"`) || !strings.Contains(put.Body.String(), `"configured":true`) {
		t.Fatalf("put=%d applied=%d %s", put.Code, applied, put.Body.String())
	}
	contents, err := os.ReadFile(envFile)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(contents), `NEOCLOUD_EMAIL_NEOROUTER_MAILBOX="mb_send"`) || !strings.Contains(string(contents), "NEOCLOUD_EMAIL_SMTP_HOST=smtp.example.test") {
		t.Fatalf("env file=%s", contents)
	}

	// A mailbox needs no SMTP server, and SMTP settings stay for switching back.
	clear := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"from":"","smtpHost":""}`)
	if clear.Code != http.StatusOK || !strings.Contains(clear.Body.String(), `"configured":true`) {
		t.Fatalf("clear=%d %s", clear.Code, clear.Body.String())
	}
	back := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":""}`)
	if back.Code != http.StatusOK || !strings.Contains(back.Body.String(), `"configured":false`) || !strings.Contains(back.Body.String(), "SMTP host") {
		t.Fatalf("back=%d %s", back.Code, back.Body.String())
	}

	failing.Store(true)
	if down := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email/neorouter-mailboxes", ""); down.Code != http.StatusBadGateway {
		t.Fatalf("down list=%d %s", down.Code, down.Body.String())
	}
	if down := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"mb_send"}`); down.Code != http.StatusBadGateway {
		t.Fatalf("down put=%d %s", down.Code, down.Body.String())
	}
}

func TestEmailNeoRouterMailboxNeedsConnectionToBeConfigured(t *testing.T) {
	t.Setenv(emailMailboxKey, "")
	applied := 0
	mux := neoRouterEmailHandler(t, mailEnvFile(t, `NEOCLOUD_EMAIL_NEOROUTER_MAILBOX="mb_send"`), func(context.Context) (string, string) { return "", "" }, &applied)
	get := adminRequest(mux, testPrincipal{ID: 1}, http.MethodGet, "/api/admin/config/email", "")
	if !strings.Contains(get.Body.String(), `"configured":false`) || !strings.Contains(get.Body.String(), "NeoRouter connection") {
		t.Fatalf("get=%s", get.Body.String())
	}
}

func TestEmailNeoRouterWithoutEmail(t *testing.T) {
	for _, tc := range []struct {
		code, off string
		pick      int
	}{{"EXTENSION_OFF", `"emailOff":true`, http.StatusConflict}, {"MAIL_NOT_ALLOWED", `"emailOff":false`, http.StatusBadRequest}} {
		t.Run(tc.code, func(t *testing.T) {
			t.Setenv(emailMailboxKey, "")
			t.Setenv("NEOCLOUD_EMAIL_REQUIRE_SIGNUP_CONFIRMATION", "")
			router := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
				w.WriteHeader(http.StatusForbidden)
				_, _ = w.Write([]byte(`{"error":{"code":"` + tc.code + `","message":"No."}}`))
			}))
			defer router.Close()
			applied := 0
			mux := neoRouterEmailHandler(t, mailEnvFile(t, `NEOCLOUD_EMAIL_NEOROUTER_MAILBOX="mb_send"`),
				func(context.Context) (string, string) { return router.URL, "router-key" }, &applied)
			admin := testPrincipal{ID: 1}

			list := adminRequest(mux, admin, http.MethodGet, "/api/admin/config/email/neorouter-mailboxes", "")
			if list.Code != http.StatusOK || !strings.Contains(list.Body.String(), tc.off) || !strings.Contains(list.Body.String(), `"mailboxes":[]`) {
				t.Fatalf("list=%d %s", list.Code, list.Body.String())
			}
			// The saved mailbox does not keep the other settings from changing.
			keep := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"mb_send","requireSignupConfirmation":false}`)
			if keep.Code != http.StatusOK || applied != 1 || !strings.Contains(keep.Body.String(), `"requireSignupConfirmation":false`) {
				t.Fatalf("keep=%d applied=%d %s", keep.Code, applied, keep.Body.String())
			}
			if pick := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":"mb_other"}`); pick.Code != tc.pick || applied != 1 {
				t.Fatalf("pick=%d %s", pick.Code, pick.Body.String())
			}
			if back := adminRequest(mux, admin, http.MethodPut, "/api/admin/config/email", `{"neorouterMailbox":""}`); back.Code != http.StatusOK {
				t.Fatalf("back=%d %s", back.Code, back.Body.String())
			}
		})
	}
}
