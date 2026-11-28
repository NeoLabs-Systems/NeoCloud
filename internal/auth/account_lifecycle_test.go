package auth

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/runtimeapp"
	"github.com/NeoLabs-Systems/neolabs-go/passhash"
)

const lifecyclePassword = "G7!mQv#2xL9rT4pZ"

// lifecycleServer has two accounts, "cloud-admin" (id 1, the first account is
// the admin) and "cloud-user" (id 2), storage directories, and the admin
// delete route mounted the way the application mounts it behind the admin
// gate.
func lifecycleServer(t *testing.T, options Options) (*runtimeapp.Runtime, http.Handler) {
	t.Helper()
	home := t.TempDir()
	runtime, err := runtimeapp.Open(context.Background(), func(key string) string {
		if key == "NEOCLOUD_HOME" {
			return home
		}
		return ""
	}, home)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = runtime.Close() })
	hash, err := passhash.Hash(lifecyclePassword, 4)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := runtime.DB.W.Exec(`INSERT INTO users(username,email,password) VALUES('cloud-admin','admin@example.test',?),('cloud-user','user@example.test',?)`, hash, hash); err != nil {
		t.Fatal(err)
	}
	options.DB, options.Keys, options.SessionSecret = runtime.DB.W, runtime.Keys, runtime.Config.SessionSecret
	options.BlobDir, options.PreviewDir, options.UploadTmpDir = runtime.Config.Paths.BlobDir, runtime.Config.Paths.PreviewDir, runtime.Config.Paths.UploadTmpDir
	options.DefaultQuotaBytes = 10 << 30
	h, err := New(options)
	if err != nil {
		t.Fatal(err)
	}
	mux := http.NewServeMux()
	h.Routes(mux)
	mux.Handle("DELETE /api/admin/users/{id}", h.AdminDeleteUser())
	return runtime, runtime.SessionMiddleware(IdentityMiddleware(runtime.DB.W, mux))
}

func signIn(t *testing.T, handler http.Handler, username string) *http.Cookie {
	t.Helper()
	login := serveJSON(t, handler, http.MethodPost, "/api/auth/login", map[string]string{"username": username, "password": lifecyclePassword}, nil)
	if login.Code != http.StatusOK {
		t.Fatalf("login %s = %d: %s", username, login.Code, login.Body.String())
	}
	return login.Result().Cookies()[0]
}

func countRows(t *testing.T, runtime *runtimeapp.Runtime, query string, args ...any) int {
	t.Helper()
	var n int
	if err := runtime.DB.W.QueryRow(query, args...).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

// The export is a download of the caller's own data: another account's
// files, sessions and secrets never appear in it.
func TestExportCarriesOnlyTheCallersData(t *testing.T) {
	runtime, handler := lifecycleServer(t, Options{})
	if _, err := runtime.DB.W.Exec(`INSERT INTO nodes(id,user_id,parent_id,type,name,size,etag) VALUES('admin-root',1,NULL,'folder','',0,'e1'),('admin-secret-file',1,'admin-root','file','admin-plans.txt',3,'e2')`); err != nil {
		t.Fatal(err)
	}
	cookie := signIn(t, handler, "cloud-user")
	signIn(t, handler, "cloud-admin")
	refused := serveJSON(t, handler, http.MethodPost, "/api/account/export", map[string]string{}, cookie)
	if refused.Code != http.StatusUnauthorized || !strings.Contains(refused.Body.String(), "WRONG_PASSWORD") {
		t.Fatalf("export without the password = %d: %s", refused.Code, refused.Body.String())
	}
	export := serveJSON(t, handler, http.MethodPost, "/api/account/export", map[string]string{"currentPassword": lifecyclePassword}, cookie)
	if export.Code != http.StatusOK || !strings.HasPrefix(export.Header().Get("Content-Disposition"), `attachment; filename="neocloud-account-cloud-user-`) {
		t.Fatalf("export = %d %v: %s", export.Code, export.Header(), export.Body.String())
	}
	var data map[string]any
	if err := json.Unmarshal(export.Body.Bytes(), &data); err != nil {
		t.Fatalf("export is not one JSON document: %v", err)
	}
	if data["kind"] != "neocloud-account" || data["profile"].(map[string]any)["username"] != "cloud-user" {
		t.Fatalf("export head/profile: %v", data)
	}
	body := export.Body.String()
	for _, foreign := range []string{"admin-plans.txt", "admin@example.test", "cloud-admin", "$2"} {
		if strings.Contains(body, foreign) {
			t.Fatalf("export carries %q: %s", foreign, body)
		}
	}
	if sessions := data["sessions"].([]any); len(sessions) != 1 {
		t.Fatalf("export lists other accounts' sessions: %v", sessions)
	}
}

// One account cannot end another's session, and signing out everywhere ends
// every other browser and device but keeps the caller.
func TestSessionsStayWithinTheAccountAndSignOutEverywhereKeepsTheCaller(t *testing.T) {
	runtime, handler := lifecycleServer(t, Options{})
	admin := signIn(t, handler, "cloud-admin")
	user, userOther := signIn(t, handler, "cloud-user"), signIn(t, handler, "cloud-user")
	serveJSON(t, handler, http.MethodGet, "/api/account/sessions", nil, admin)
	var adminSession int64
	if err := runtime.DB.W.QueryRow(`SELECT id FROM user_sessions WHERE user_id=1`).Scan(&adminSession); err != nil {
		t.Fatal(err)
	}
	foreign := httptest.NewRequest(http.MethodDelete, "/api/account/sessions/"+strconv.FormatInt(adminSession, 10), nil)
	foreign.AddCookie(user)
	refused := httptest.NewRecorder()
	handler.ServeHTTP(refused, foreign)
	if refused.Code != http.StatusNotFound {
		t.Fatalf("revoking another account's session = %d: %s", refused.Code, refused.Body.String())
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, admin); me.Code != http.StatusOK {
		t.Fatalf("the other account was signed out: %d", me.Code)
	}
	if _, err := runtime.DB.W.Exec(`INSERT INTO device_tokens(user_id,name,platform,token_hash) VALUES(2,'Laptop','linux','user-desktop'),(1,'Laptop','linux','admin-desktop')`); err != nil {
		t.Fatal(err)
	}
	everywhere := serveJSON(t, handler, http.MethodPost, "/api/account/sessions/revoke-all", nil, user)
	if everywhere.Code != http.StatusOK || strings.Count(everywhere.Body.String(), `"id":`) != 1 || !strings.Contains(everywhere.Body.String(), `"current":true`) {
		t.Fatalf("sign out everywhere = %d: %s", everywhere.Code, everywhere.Body.String())
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, user); me.Code != http.StatusOK {
		t.Fatalf("the caller was signed out: %d", me.Code)
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, userOther); me.Code != http.StatusUnauthorized {
		t.Fatalf("the other browser stayed signed in: %d", me.Code)
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM device_tokens WHERE revoked_at IS NULL`); n != 1 {
		t.Fatalf("live device tokens = %d; only the other account's stays", n)
	}

	// The phone app signs out everything but itself.
	if _, err := runtime.DB.W.Exec(`INSERT INTO device_tokens(user_id,name,platform,token_hash) VALUES(2,'Phone','android',?)`, passhash.DigestToken("nc_user-phone")); err != nil {
		t.Fatal(err)
	}
	phone := bearerJSON(handler, http.MethodPost, "/api/account/sessions/revoke-all", "nc_user-phone", "")
	if phone.Code != http.StatusOK {
		t.Fatalf("phone sign out everywhere = %d: %s", phone.Code, phone.Body.String())
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, user); me.Code != http.StatusUnauthorized {
		t.Fatalf("the browser stayed signed in after the phone signed out everywhere: %d", me.Code)
	}
	if again := bearerJSON(handler, http.MethodGet, "/api/account/sessions", "nc_user-phone", ""); again.Code != http.StatusOK {
		t.Fatalf("the phone lost its own token: %d", again.Code)
	}
}

// Admin deletion keeps its guards: never the admin's own account, never an
// admin's; another account goes with its rows and files, after the commit.
func TestAdminDeleteGuardsAndErasesAfterCommit(t *testing.T) {
	runtime, handler := lifecycleServer(t, Options{})
	admin, user := signIn(t, handler, "cloud-admin"), signIn(t, handler, "cloud-user")
	del := func(cookie *http.Cookie, id string) *httptest.ResponseRecorder {
		return serveJSON(t, handler, http.MethodDelete, "/api/admin/users/"+id, nil, cookie)
	}
	if self := del(admin, "1"); self.Code != http.StatusBadRequest || !strings.Contains(self.Body.String(), "CANNOT_DELETE_SELF") {
		t.Fatalf("admin deleting themselves = %d: %s", self.Code, self.Body.String())
	}
	if _, err := runtime.DB.W.Exec(`INSERT INTO users(username,email,password,is_admin) VALUES('second-admin','second@example.test','x',1)`); err != nil {
		t.Fatal(err)
	}
	if other := del(admin, "3"); other.Code != http.StatusForbidden || !strings.Contains(other.Body.String(), "ADMIN_ACCOUNT") {
		t.Fatalf("deleting another admin = %d: %s", other.Code, other.Body.String())
	}
	if bad := del(admin, "x"); bad.Code != http.StatusBadRequest || !strings.Contains(bad.Body.String(), "INVALID_ID") {
		t.Fatalf("bad id = %d: %s", bad.Code, bad.Body.String())
	}
	if missing := del(admin, "99"); missing.Code != http.StatusNotFound {
		t.Fatalf("unknown account = %d: %s", missing.Code, missing.Body.String())
	}
	if _, err := runtime.DB.W.Exec(`INSERT INTO nodes(id,user_id,parent_id,type,name,size,etag) VALUES('user-root',2,NULL,'folder','',0,'e');
		INSERT INTO upload_sessions(id,user_id,parent_id,name,conflict,total_size,chunk_size,expires_at,created_by) VALUES('upload-1',2,'user-root','new.txt','rename',10,10,datetime('now','+1 hour'),2)`); err != nil {
		t.Fatal(err)
	}
	paths := []string{
		filepath.Join(runtime.Config.Paths.BlobDir, "2", "ab", "abcdef"),
		filepath.Join(runtime.Config.Paths.PreviewDir, "2", "abcdef", "small"),
		filepath.Join(runtime.Config.Paths.UploadTmpDir, "parts", "upload-1", "0"),
	}
	for _, path := range paths {
		if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte("stored"), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	// A failed erase leaves rows and files alone.
	if _, err := runtime.DB.W.Exec(`CREATE TRIGGER reject_delete BEFORE INSERT ON access_audit_log WHEN NEW.action='account.delete' BEGIN SELECT RAISE(ABORT,'blocked'); END`); err != nil {
		t.Fatal(err)
	}
	if failed := del(admin, "2"); failed.Code != http.StatusInternalServerError {
		t.Fatalf("failing delete = %d: %s", failed.Code, failed.Body.String())
	}
	for _, path := range paths {
		if _, err := os.Stat(path); err != nil {
			t.Fatalf("a failed deletion removed %s: %v", path, err)
		}
	}
	if _, err := runtime.DB.W.Exec(`DROP TRIGGER reject_delete`); err != nil {
		t.Fatal(err)
	}
	if done := del(admin, "2"); done.Code != http.StatusOK || !strings.Contains(done.Body.String(), `"success":true`) {
		t.Fatalf("delete = %d: %s", done.Code, done.Body.String())
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM users WHERE id=2`); n != 0 {
		t.Fatal("the account is still there")
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM access_audit_log WHERE action='account.delete' AND actor_user_id=1 AND detail_json='{"userId":2,"self":false}'`); n != 1 {
		t.Fatal("no audit entry for the deletion")
	}
	for _, path := range []string{filepath.Join(runtime.Config.Paths.BlobDir, "2"), filepath.Join(runtime.Config.Paths.PreviewDir, "2"), filepath.Join(runtime.Config.Paths.UploadTmpDir, "parts", "upload-1")} {
		if _, err := os.Stat(path); !os.IsNotExist(err) {
			t.Fatalf("%s survived the deletion: %v", path, err)
		}
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, user); me.Code != http.StatusUnauthorized {
		t.Fatalf("the deleted account's session still works: %d", me.Code)
	}
}

// Deleting yourself needs the password and the typed username, and erases
// only your account.
func TestSelfDeleteTouchesNoOtherAccount(t *testing.T) {
	runtime, handler := lifecycleServer(t, Options{})
	admin, user := signIn(t, handler, "cloud-admin"), signIn(t, handler, "cloud-user")
	wrong := serveJSON(t, handler, http.MethodPost, "/api/account/delete", map[string]string{"currentPassword": lifecyclePassword, "confirmUsername": "cloud-admin"}, user)
	if wrong.Code != http.StatusBadRequest || !strings.Contains(wrong.Body.String(), "CONFIRMATION_MISMATCH") {
		t.Fatalf("typing another account's name = %d: %s", wrong.Code, wrong.Body.String())
	}
	deleted := serveJSON(t, handler, http.MethodPost, "/api/account/delete", map[string]string{"currentPassword": lifecyclePassword, "confirmUsername": "cloud-user"}, user)
	if deleted.Code != http.StatusOK {
		t.Fatalf("self delete = %d: %s", deleted.Code, deleted.Body.String())
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM users`); n != 1 {
		t.Fatalf("accounts left = %d", n)
	}
	if me := serveJSON(t, handler, http.MethodGet, "/api/auth/me", nil, admin); me.Code != http.StatusOK {
		t.Fatalf("the admin was signed out by another account's deletion: %d", me.Code)
	}
}

// Mail goes out in the language of the request that asked for it, from the
// configured public URL; a GET of a dead link spends nothing and says so.
func TestRecoveryMailFollowsTheRequestLanguageAndDeadLinksSaySo(t *testing.T) {
	mail := &fakeAccountMail{}
	_, handler := lifecycleServer(t, Options{EmailStatus: EmailStatus{Enabled: true, Configured: true}, AccountMail: mail})
	request := httptest.NewRequest(http.MethodPost, "/api/auth/password/forgot", strings.NewReader(`{"account":"cloud-user"}`))
	request.Header.Set("Content-Type", "application/json")
	request.Header.Set("Accept-Language", "de-DE,de;q=0.9")
	handler.ServeHTTP(httptest.NewRecorder(), request)
	if sent := mail.wait(t, 1)[0]; sent.language != "de" || sent.to != "user@example.test" || sent.kind != "reset" {
		t.Fatalf("reset mail = %+v", sent)
	}
	for _, path := range []string{"/api/auth/password/reset?token=dead", "/api/auth/email/confirm?token=dead"} {
		page := httptest.NewRecorder()
		handler.ServeHTTP(page, httptest.NewRequest(http.MethodGet, path, nil))
		if page.Code != http.StatusBadRequest || !strings.Contains(page.Body.String(), "This link does not work") {
			t.Fatalf("GET %s = %d: %s", path, page.Code, page.Body.String())
		}
	}
	missing := serveForm(t, handler, http.MethodPost, "/api/auth/email/confirm", url.Values{}, nil)
	if missing.Code != http.StatusBadRequest || !strings.Contains(missing.Body.String(), "Link incomplete") {
		t.Fatalf("confirm without a token = %d: %s", missing.Code, missing.Body.String())
	}
}

// Only an account that owes its sign-up confirmation gets the link again:
// nobody can put another account on hold by asking for one.
func TestAnonymousResendCannotHoldAnAccountThatOwesNothing(t *testing.T) {
	mail := &fakeAccountMail{}
	runtime, handler := lifecycleServer(t, Options{AccountMail: mail, EmailStatus: EmailStatus{Enabled: true, Configured: true, SignupConfirmationRequired: true}})
	if response := serveJSON(t, handler, http.MethodPost, "/api/auth/email/resend", map[string]string{"account": "cloud-user"}, nil); response.Code != http.StatusOK {
		t.Fatalf("resend = %d: %s", response.Code, response.Body.String())
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM user_email_tokens WHERE type='signup_confirmation'`); n != 0 || mail.count() != 0 {
		t.Fatalf("the resend started a sign-up hold: tokens=%d mails=%d", n, mail.count())
	}
	signIn(t, handler, "cloud-user")

	// The owner's own resend confirms the address without a hold either.
	cookie := signIn(t, handler, "cloud-user")
	resent := serveJSON(t, handler, http.MethodPost, "/api/account/email/resend", nil, cookie)
	if resent.Code != http.StatusOK || !strings.Contains(resent.Body.String(), `"pendingEmail":null`) {
		t.Fatalf("owner resend = %d: %s", resent.Code, resent.Body.String())
	}
	signIn(t, handler, "cloud-user")
	sent := mail.wait(t, 1)[0]
	confirmed := serveForm(t, handler, http.MethodPost, "/api/auth/email/confirm", url.Values{"token": {sent.token}}, nil)
	if confirmed.Code != http.StatusOK || !strings.Contains(confirmed.Body.String(), "Email confirmed") {
		t.Fatalf("confirm = %d: %s", confirmed.Code, confirmed.Body.String())
	}
	if n := countRows(t, runtime, `SELECT COUNT(*) FROM users WHERE id=2 AND email_verified_at IS NOT NULL`); n != 1 {
		t.Fatal("the address is not confirmed")
	}
}
