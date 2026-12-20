package externalstorage

import (
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"
)

func TestStoredSecretsStayWithTheirServer(t *testing.T) {
	f, dav := newFixture(t, Options{AllowPrivate: true}), newDAV(t)
	id := f.connectDAV(owner, dav, "NAS")
	var requests, signedIn atomic.Int32
	other := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		requests.Add(1)
		if _, _, ok := r.BasicAuth(); ok {
			signedIn.Add(1)
		}
		w.WriteHeader(http.StatusUnauthorized)
	}))
	defer other.Close()
	config := map[string]any{"url": other.URL + "/dav", "username": "dav", "password": ""}
	test := f.call(owner, "POST", "/api/external-storage/test", map[string]any{"id": id, "config": config})
	update := f.call(owner, "PATCH", "/api/external-storage/"+id, map[string]any{"config": config})
	if signedIn.Load() != 0 {
		t.Fatal("the stored password was sent to another server")
	}
	f.expect(400, update)
	if got := f.expect(400, test); got["code"] != "EXTERNAL_CONFIG_INVALID" {
		t.Fatal(got)
	}
	config["password"] = "typed"
	if got := f.expect(200, f.call(owner, "POST", "/api/external-storage/test", map[string]any{"id": id, "config": config})); got["code"] != "EXTERNAL_AUTH_FAILED" || requests.Load() == 0 {
		t.Fatal(got, requests.Load())
	}

	previous := settings{"host": "nas.example", "username": "u", "password": "pw", "hostKey": "key"}
	for _, c := range []struct {
		given map[string]any
		kept  bool
	}{
		{map[string]any{"host": "nas.example", "username": "other"}, true},
		{map[string]any{"host": "nas.example", "username": "u", "port": float64(2222)}, false},
		{map[string]any{"host": "other.example", "username": "u"}, false},
	} {
		if cleaned, err := cleanConfig("sftp", c.given, previous); (err == nil) != c.kept || c.kept && (cleaned["password"] != "pw" || cleaned["hostKey"] != "key") {
			t.Fatal(c.given, cleaned, err)
		}
	}
}
