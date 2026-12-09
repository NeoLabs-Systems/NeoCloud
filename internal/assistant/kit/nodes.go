package kit

import (
	"context"
	"fmt"
	"strings"
)

// PathOf is a node's folder path ("/" for the root) from the path list
// GET /api/nodes/{id} answers with.
func PathOf(path any) string {
	parts := Objs(path)
	if len(parts) <= 1 {
		return "/"
	}
	names := make([]string, 0, len(parts)-1)
	for _, part := range parts[1:] {
		names = append(names, Str(part, "name"))
	}
	return "/" + strings.Join(names, "/")
}

// Node reads a node the model may see, with its path.
func Node(ctx context.Context, id string) (map[string]any, string, error) {
	if id == "" {
		id = "root"
	}
	got, err := Get(ctx, Path("/api/nodes", id), nil)
	if err != nil {
		return nil, "", err
	}
	n := Obj(Obj(got)["node"])
	if err := Allowed(ctx, Str(n, "id")); err != nil {
		return nil, "", err
	}
	return n, PathOf(Obj(got)["path"]), nil
}

// Named reads a node and checks it is the one the approval card named, so
// the person approves exactly what changes.
func Named(ctx context.Context, id, name string) (map[string]any, string, error) {
	n, path, err := Node(ctx, id)
	if err != nil {
		return nil, "", err
	}
	if !strings.EqualFold(Str(n, "name"), name) {
		return nil, "", fmt.Errorf("that item is called %q, not %q; look it up again", Str(n, "name"), name)
	}
	return n, path, nil
}
