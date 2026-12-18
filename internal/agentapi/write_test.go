package agentapi

import (
	"encoding/json"
	"net/http"
	"testing"
)

func TestAgentUpdateFollowsAFileRenamedMeanwhile(t *testing.T) {
	h, db, _ := fixture(t)
	const id = "32345678-1234-1234-1234-123456789abc"
	// The rename happens while the new content is being encrypted, when the
	// account's data key is made.
	if _, err := db.W.Exec(`UPDATE users SET wrapped_dek=NULL WHERE id=1`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.W.Exec(`CREATE TRIGGER rename_meanwhile AFTER UPDATE OF wrapped_dek ON users BEGIN
		UPDATE nodes SET name='Contract.md' WHERE id='` + id + `'; END`); err != nil {
		t.Fatal(err)
	}
	updated := serveBody(h, http.MethodPut, "/api/v1/files/"+id+"/content", "Bearer write-only-token", []byte(`{"content":"new terms","baseRevision":"etag-3"}`))
	var item node
	if err := json.Unmarshal(updated.Body.Bytes(), &item); err != nil || updated.Code != http.StatusOK || item.ID != id || item.Path != "/Docs/Contract.md" {
		t.Fatalf("update = %d %s", updated.Code, updated.Body)
	}
	var left int
	if err := db.W.QueryRow(`SELECT COUNT(*) FROM nodes WHERE name='Lease.md'`).Scan(&left); err != nil || left != 0 {
		t.Fatalf("%d files under the old name, %v", left, err)
	}
}
