package review

import (
	"context"
	"fmt"
	"net/http"
	"slices"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

// Cleanup as Review offers it: duplicate files and empty folders.

func cleanupOverview() agent.Tool {
	return agent.Tool{
		Name:        "cleanup_overview",
		Description: "Duplicate files (exact copies and near-identical photos) and empty folders Review offers to clean up.",
		Topic:       topic,
		Label:       "Looking for clutter",
		Params:      kit.Params(map[string]any{}),
		Run: func(ctx context.Context, _ map[string]any) (agent.Result, error) {
			dupes, err := kit.Get(ctx, "/api/ai/duplicates", nil)
			if err != nil {
				return agent.Result{}, err
			}
			var groups []map[string]any
			var rows [][]string
			for _, g := range kit.Objs(kit.Obj(dupes)["groups"]) {
				var names []string
				for _, item := range kit.Objs(g["items"]) {
					n := kit.Obj(item["node"])
					if kit.Allowed(ctx, kit.Str(n, "id")) == nil {
						names = append(names, kit.Str(n, "name"))
					}
				}
				if len(names) < 2 {
					continue
				}
				groups = append(groups, map[string]any{"kind": kit.Str(g, "kind"), "files": names})
				if len(rows) < 15 {
					rows = append(rows, []string{strings.Join(names, ", "), kit.Str(g, "kind")})
				}
			}
			empty, err := emptyFolders(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			ui := []agent.Element{agent.StatsUI("Cleanup",
				agent.Stat{Label: "Duplicate groups", Value: fmt.Sprint(len(groups))},
				agent.Stat{Label: "Empty folders", Value: fmt.Sprint(len(empty))})}
			if len(rows) > 0 {
				ui = append(ui, agent.TableUI("Duplicates", []string{"Files", "Kind"}, rows))
			}
			ui = append(ui, agent.LinkUI("Open Review", "review"))
			return agent.Result{Data: map[string]any{"duplicates": groups, "emptyFolders": empty}, UI: ui, Summary: kit.Count(len(groups)+len(empty), "item")}, nil
		},
	}
}

// emptyFolders are the empty folders Review offers to remove (made by AI, or
// recently emptied), without any the model may not see.
func emptyFolders(ctx context.Context) ([]map[string]any, error) {
	got, err := kit.Get(ctx, "/api/ai/cleanup/folders", nil)
	if err != nil {
		return nil, err
	}
	var out []map[string]any
	for _, key := range []string{"aiCreated", "recent"} {
		for _, f := range kit.Objs(kit.Obj(got)[key]) {
			if kit.Allowed(ctx, kit.Str(f, "id")) == nil {
				out = append(out, map[string]any{"id": kit.Str(f, "id"), "name": kit.Str(f, "name"), "path": kit.Str(f, "path")})
			}
		}
	}
	return out, nil
}

func removeEmptyFolders() agent.Tool {
	return agent.Tool{
		Name:        "remove_empty_folders",
		Description: "Move empty folders from cleanup_overview to the trash. Pass their ids and, in the same order, their names.",
		Topic:       topic,
		Write:       true,
		Label:       "Removing empty folders",
		Params: kit.Params(map[string]any{
			"ids":   kit.Strings("The folders' ids."),
			"names": kit.Strings("Their names, in the same order."),
		}, "ids", "names"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Move " + kit.Count(len(kit.ListArg(args, "names")), "empty folder") + " to trash",
				Rows: []agent.Row{{Label: "Folders", Value: strings.Join(kit.ListArg(args, "names"), ", ")}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			ids, names := kit.ListArg(args, "ids"), kit.ListArg(args, "names")
			if len(ids) == 0 || len(ids) != len(names) {
				return agent.Result{}, fmt.Errorf("give one name per folder id")
			}
			empty, err := emptyFolders(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			for i, id := range ids {
				at := slices.IndexFunc(empty, func(f map[string]any) bool { return f["id"] == id })
				if at < 0 {
					return agent.Result{}, fmt.Errorf("%q is not an empty folder Review offers; look again", names[i])
				}
				if !strings.EqualFold(empty[at]["name"].(string), names[i]) {
					return agent.Result{}, fmt.Errorf("that folder is called %q, not %q", empty[at]["name"], names[i])
				}
			}
			got, err := kit.Call(ctx, http.MethodPost, "/api/ai/cleanup/folders", map[string]any{"ids": ids})
			if err != nil {
				return agent.Result{}, err
			}
			removed := int(kit.Num(kit.Obj(got), "removed"))
			return agent.Result{
				Data:    map[string]any{"removed": removed, "failed": kit.Objs(kit.Obj(got)["failed"])},
				UI:      []agent.Element{agent.LinkUI("Open Trash", "trash")},
				Summary: "Removed " + kit.Count(removed, "folder"),
			}, nil
		},
	}
}
