package handoff

import (
	"context"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"testing"
)

// meanwhile runs an action while the upload's body is being read.
type meanwhile struct {
	*strings.Reader
	once   *sync.Once
	action func()
}

func (m meanwhile) Read(p []byte) (int, error) {
	m.once.Do(m.action)
	return m.Reader.Read(p)
}

func TestUploadsAtTheSameTimeStayWithinTheQuota(t *testing.T) {
	db, _, mux, _ := setup(t)
	if _, err := db.W.Exec(`UPDATE users SET quota_bytes=1000 WHERE id=1`); err != nil {
		t.Fatal(err)
	}
	content := strings.Repeat("x", 600)
	paths := []string{}
	for range 2 {
		created := call(mux, laptop, "POST", "/api/handoff/offers", `{"targetId":"d:2","files":[{"name":"a.txt","size":600}]}`)
		expect(t, created, 201, "")
		o := decodeOffer(t, created)
		paths = append(paths, "/api/handoff/offers/"+o.ID+"/files/"+strconv.FormatInt(o.Files[0].ID, 10))
	}
	body := meanwhile{strings.NewReader(content), &sync.Once{}, func() {
		expect(t, call(mux, laptop, "PUT", paths[1], content), 200, "")
	}}
	r := httptest.NewRequest("PUT", paths[0], body)
	r = r.WithContext(context.WithValue(r.Context(), identityKey{}, laptop))
	w := httptest.NewRecorder()
	mux.ServeHTTP(w, r)
	expect(t, w, 413, "QUOTA_EXCEEDED")
	if got := used(t, db); got != 600 {
		t.Fatalf("used %d of 1000", got)
	}
}
