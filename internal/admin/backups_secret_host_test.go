package admin

import (
	"context"
	"net/http"
	"strings"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/cryptox"
)

// A saved password belongs to the server it was entered for. Pointing the
// target at another one asks for it again.
func TestBackupSecretsStayWithTheirServer(t *testing.T) {
	db, _ := testHandler(t)
	keys, err := cryptox.NewKeyring(strings.Repeat("3", 64))
	if err != nil {
		t.Fatal(err)
	}
	var used map[string]any
	h, err := New(Options{
		DB: db.W, Keys: keys,
		ResolvePrincipal: func(r *http.Request) (Principal, bool) {
			p, ok := r.Context().Value(principalContextKey{}).(testPrincipal)
			return Principal{UserID: p.ID, Device: p.Device, Platform: p.Platform}, ok
		},
		OnBackupTargetTest: func(_ context.Context, _ string, config map[string]any) (map[string]any, error) {
			used = config
			return config, nil
		},
	})
	if err != nil {
		t.Fatal(err)
	}
	mux := http.NewServeMux()
	h.Routes(mux)
	for _, c := range []struct{ name, typ, saved, same, other string }{
		{"sftp host", "sftp", `"host":"a.example","port":22,"username":"u","path":"/b","password":"kept-secret"`, `"host":"a.example","port":22,"username":"u","path":"/new"`, `"host":"b.example","port":22,"username":"u","path":"/b"`},
		{"sftp port", "sftp", `"host":"a.example","port":22,"username":"u","path":"/b","privateKey":"kept-secret"`, `"host":"a.example","port":22,"username":"v","path":"/b"`, `"host":"a.example","port":2222,"username":"u","path":"/b"`},
		{"webdav", "webdav", `"url":"https://a.example/dav","username":"u","password":"kept-secret"`, `"url":"https://a.example/other","username":"u"`, `"url":"http://b.example/dav","username":"u"`},
		{"s3", "s3", `"endpoint":"https://a.example","bucket":"b","accessKeyId":"k","secretAccessKey":"kept-secret"`, `"endpoint":"https://a.example","bucket":"c","accessKeyId":"k"`, `"endpoint":"https://b.example","bucket":"b","accessKeyId":"k"`},
	} {
		created := adminRequest(mux, testPrincipal{ID: 1}, "POST", "/api/admin/backups/targets", `{"name":"`+c.name+`","type":"`+c.typ+`","config":{`+c.saved+`}}`)
		if created.Code != 201 {
			t.Fatalf("%s: create=%d %s", c.name, created.Code, created.Body.String())
		}
		var id int64
		if err = db.W.QueryRow(`SELECT id FROM backup_targets WHERE name=?`, c.name).Scan(&id); err != nil {
			t.Fatal(err)
		}
		target := "/api/admin/backups/targets/" + itoa(id)
		// What the target's own test signs in with.
		secretSent := func() bool {
			if res := adminRequest(mux, testPrincipal{ID: 1}, "POST", target+"/test", "{}"); res.Code != 200 {
				t.Fatalf("%s: test=%d %s", c.name, res.Code, res.Body.String())
			}
			for _, value := range used {
				if value == "kept-secret" {
					return true
				}
			}
			return false
		}
		if res := adminRequest(mux, testPrincipal{ID: 1}, "PUT", target, `{"config":{`+c.same+`}}`); res.Code != 200 || !secretSent() {
			t.Errorf("%s: the same server lost its secret: %d %s", c.name, res.Code, res.Body.String())
		}
		res := adminRequest(mux, testPrincipal{ID: 1}, "PUT", target, `{"config":{`+c.other+`}}`)
		if res.Code == 200 && secretSent() {
			t.Errorf("%s: the stored secret was sent to another server", c.name)
		} else if res.Code != 400 || !strings.Contains(res.Body.String(), "BACKUP_CONFIG_INVALID") {
			t.Errorf("%s: change=%d %s", c.name, res.Code, res.Body.String())
		}
	}
}
