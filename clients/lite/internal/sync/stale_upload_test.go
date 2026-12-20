package sync

import (
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"testing"

	"github.com/neolabs/neocloud/clients/lite/internal/api"
	"github.com/neolabs/neocloud/clients/lite/internal/config"
)

// fakeSessions adds the resumable upload routes to a fakeServer. Like the
// real server, a session keeps the folder, name and conflict mode it was
// created with. Parts fail while offline is set.
type fakeSessions struct {
	offline bool
	created int
}

func (s *fakeSessions) attach(srv *fakeServer) {
	type session struct {
		parent, name, conflict string
		size                   int64
		data                   []byte
	}
	open := map[string]*session{}
	mux := http.NewServeMux()
	mux.Handle("/", srv.srv.Config.Handler)
	status := func(id string, u *session) map[string]any {
		received := []int{}
		if u.data != nil {
			received = append(received, 0)
		}
		return map[string]any{"id": id, "parentId": u.parent, "name": u.name, "size": u.size,
			"partSize": u.size, "partCount": 1, "receivedParts": received}
	}
	mux.HandleFunc("POST /api/uploads", func(w http.ResponseWriter, r *http.Request) {
		var body struct {
			ParentID, Name, Conflict string
			Size                     int64
		}
		json.NewDecoder(r.Body).Decode(&body)
		s.created++
		id := fmt.Sprintf("up%d", s.created)
		open[id] = &session{parent: srv.resolve(body.ParentID), name: body.Name, conflict: body.Conflict, size: body.Size}
		srv.send(w, status(id, open[id]))
	})
	mux.HandleFunc("GET /api/uploads/{id}", func(w http.ResponseWriter, r *http.Request) {
		u := open[r.PathValue("id")]
		if u == nil {
			srv.fail(w, 404, "UPLOAD_NOT_FOUND")
			return
		}
		srv.send(w, status(r.PathValue("id"), u))
	})
	mux.HandleFunc("PUT /api/uploads/{id}/parts/0", func(w http.ResponseWriter, r *http.Request) {
		data, _ := io.ReadAll(r.Body)
		if s.offline {
			srv.fail(w, 503, "UNAVAILABLE")
			return
		}
		open[r.PathValue("id")].data = data
		srv.send(w, map[string]bool{"success": true})
	})
	mux.HandleFunc("POST /api/uploads/{id}/complete", func(w http.ResponseWriter, r *http.Request) {
		u := open[r.PathValue("id")]
		srv.mu.Lock()
		defer srv.mu.Unlock()
		if srv.nodes[u.parent] == nil {
			srv.fail(w, 404, "NOT_FOUND")
			return
		}
		node := srv.child(u.parent, u.name)
		switch {
		case node == nil:
			node = srv.newNode(u.parent, "file", u.name, u.data)
		case u.conflict != "replace":
			srv.fail(w, 409, "NAME_EXISTS")
			return
		default:
			srv.versions = append(srv.versions, node.Etag)
			node.Etag, node.Size = sha(u.data), int64(len(u.data))
			srv.blobs[node.Etag] = u.data
			srv.note(node.ID)
		}
		delete(open, r.PathValue("id"))
		srv.send(w, node)
	})
	srv.srv.Config.Handler = mux
}

// interrupted syncs a pair whose new large file "docs/big.bin" was cut off
// during its upload, so its session is still open.
func interrupted(t *testing.T) (*harness, *fakeSessions, string) {
	srv := newFakeServer(t)
	srv.put("Shared/keep.txt", "keep")
	srv.put("Shared/docs/note.txt", "note")
	sessions := &fakeSessions{}
	sessions.attach(srv)
	h := newHarness(t, srv, config.Both)
	h.mustSync()
	content := strings.Repeat("x", api.SingleUploadLimit)
	h.write("docs/big.bin", content)
	sessions.offline = true
	if h.sync() == nil || sessions.created != 1 {
		t.Fatalf("the upload was not cut off (%d sessions)", sessions.created)
	}
	sessions.offline = false
	return h, sessions, content
}

func TestInterruptedUploadResumes(t *testing.T) {
	h, sessions, content := interrupted(t)
	h.mustSync()
	if remoteContent(h, "Shared/docs/big.bin") != content || sessions.created != 1 {
		t.Errorf("not resumed: %d sessions", sessions.created)
	}
}

func TestInterruptedUploadFolderReplaced(t *testing.T) {
	h, _, content := interrupted(t)
	h.srv.del("Shared/docs")
	h.srv.mkdir("Shared/docs") // same path, another folder
	h.mustSync()
	if remoteContent(h, "Shared/docs/big.bin") != content {
		t.Error("the file was not uploaded into the new folder")
	}
}

func TestInterruptedUploadNameTakenMeanwhile(t *testing.T) {
	h, _, content := interrupted(t)
	h.configure(func(p *config.Pair) { p.Conflict = config.ConflictPreferLocal })
	h.srv.put("Shared/docs/big.bin", "from another device")
	h.mustSync()
	if got := remoteContent(h, "Shared/docs/big.bin"); got != content {
		t.Errorf("cloud still has %.30q", got)
	}
	if trash := h.trashed(); trash["docs/big.bin"] != "from another device" {
		t.Errorf("the cloud version is not in the trash (%d files)", len(trash))
	}
}
