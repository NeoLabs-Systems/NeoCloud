package files

import (
	"context"
	"io"
	"net/http"
	"os"

	"github.com/NeoLabs-Systems/neocloud/internal/cryptox"
)

// ReadableFile is a file a user may read, opened for a server-side task
// such as a conversion. Open streams the decrypted content.
type ReadableFile struct {
	ID       string
	Name     string
	MIME     string
	Size     int64
	ParentID string
	// Own is false for a file someone shared with the user.
	Own bool
	// Open streams the plaintext; each call starts a new stream.
	Open func(context.Context) (io.ReadCloser, error)
}

// OpenReadable resolves a file the viewer may read (their own or shared with
// them). Vault files are refused: the server only holds their ciphertext.
func (h *Handler) OpenReadable(ctx context.Context, viewer int64, nodeID string) (ReadableFile, error) {
	source, err := h.previewSource(ctx, viewer, nodeID)
	if err != nil {
		return ReadableFile{}, err
	}
	file := ReadableFile{ID: source.nodeID, Name: source.name, MIME: source.mime, Size: source.size, Own: source.ownerID == viewer}
	if file.Own {
		var parent *string
		if err := h.db.QueryRowContext(ctx, `SELECT parent_id FROM nodes WHERE id=? AND user_id=?`, source.nodeID, viewer).Scan(&parent); err != nil {
			return ReadableFile{}, err
		}
		if parent != nil {
			file.ParentID = *parent
		}
	}
	file.Open = func(ctx context.Context) (io.ReadCloser, error) { return h.openPlain(ctx, source) }
	return file, nil
}

// ErrNotReadable means the file does not exist, cannot be read by this user,
// or is in a vault.
var ErrNotReadable = apiError{http.StatusNotFound, "File not found", "NOT_FOUND"}

func (h *Handler) openPlain(ctx context.Context, source previewSource) (io.ReadCloser, error) {
	if source.size == 0 {
		return io.NopCloser(eofReader{}), nil
	}
	if len(source.blobID) < 2 || h.keys == nil {
		return nil, ErrNotReadable
	}
	dek, err := h.keys.GetUserDEK(ctx, h.db, source.ownerID)
	if err != nil {
		return nil, err
	}
	file, err := os.Open(blobPath(h.blobDir, source.ownerID, source.blobID))
	if err != nil {
		return nil, err
	}
	reader, writer := io.Pipe()
	go func() {
		defer file.Close()
		_, err := cryptox.DecryptBlobRange(file, source.size, 0, source.size-1, dek, source.blobID, writer)
		writer.CloseWithError(err)
	}()
	return reader, nil
}

type eofReader struct{}

func (eofReader) Read([]byte) (int, error) { return 0, io.EOF }

// StoreGeneratedStream is StoreGeneratedFile for content too large to hold
// in memory: size is the exact length content will yield.
func (h *Handler) StoreGeneratedStream(ctx context.Context, userID int64, parentID, name string, size int64, content io.Reader) (GeneratedFile, error) {
	return h.storeGenerated(ctx, userID, parentID, name, size, content)
}
