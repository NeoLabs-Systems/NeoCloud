// Package files is the assistant's files topic: browse, search and inspect
// the person's files and storage, and make folders, rename, move and trash
// after they approve. Only what the AI policy allows reaches the model: no
// vault content, nothing in a folder excluded from AI.
package files

import (
	"context"
	"fmt"
	"net/http"
	"net/url"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

const topic = "files"

// Register adds the topic and its tools.
func Register(r *agent.Registry) {
	r.AddTopic(agent.Topic{
		Name:     topic,
		Summary:  "Browse, search and inspect files and folders, see storage use, and create, rename, move or trash items.",
		Keywords: []string{"file", "folder", "find", "search", "where", "storage", "space", "quota", "full", "rename", "move", "trash", "delete", "organi", "tidy", "largest", "big", "datei", "ordner", "speicher", "platz", "suche", "verschieb", "umbenenn", "lösch"},
	})
	r.Add(listFolder(), searchFiles(), fileInfo(), storageOverview(), createFolder(), rename(), move(), trash())
}

// item is a node as the model reads it.
func item(n map[string]any) map[string]any {
	out := map[string]any{"id": kit.Str(n, "id"), "name": kit.Str(n, "name"), "type": kit.Str(n, "type")}
	if size := sizeOf(n); size != "" {
		out["size"] = size
	}
	if modified := kit.Day(kit.Str(n, "modifiedAt")); modified != "" {
		out["modified"] = modified
	}
	if path := kit.Str(n, "path"); path != "" {
		out["path"] = path
	}
	return out
}

// visibleChild is a child the model may see: not a vault, not excluded. Its
// folder already passed the policy, so its own flags decide.
func visibleChild(n map[string]any) bool {
	return n["vaultId"] == nil && !kit.Bool(n, "aiExcluded")
}

func kindOf(n map[string]any) string {
	if kit.Str(n, "type") == "folder" {
		return "folder"
	}
	return "file"
}

// sizeOf is a file's size for a table; folders show none.
func sizeOf(n map[string]any) string {
	if kindOf(n) == "file" {
		return kit.Size(kit.Num(n, "size"))
	}
	return ""
}

func listFolder() agent.Tool {
	return agent.Tool{
		Name:        "list_folder",
		Description: "List what is in a folder (the top of their files when no folder is given).",
		Topic:       topic,
		Label:       "Opening a folder",
		Params: kit.Params(map[string]any{
			"folderId": kit.String("The folder's id; leave out for the top folder."),
			"sort":     kit.Enum("Order of the items.", "name", "modified", "size"),
		}),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			folder, path, err := kit.Node(ctx, kit.Arg(args, "folderId"))
			if err != nil {
				return agent.Result{}, err
			}
			sort := kit.Arg(args, "sort")
			query := url.Values{"limit": {"200"}}
			if sort != "" {
				query.Set("sort", sort)
				if sort != "name" {
					query.Set("order", "desc")
				}
			}
			got, err := kit.Get(ctx, kit.Path("/api/folders", kit.Str(folder, "id"), "children"), query)
			if err != nil {
				return agent.Result{}, err
			}
			var items []map[string]any
			var rows [][]string
			hidden := 0
			for _, child := range kit.Objs(kit.Obj(got)["items"]) {
				if !visibleChild(child) {
					hidden++
					continue
				}
				if len(items) < 60 {
					items = append(items, item(child))
					rows = append(rows, []string{kit.Str(child, "name"), kindOf(child), sizeOf(child), kit.Day(kit.Str(child, "modifiedAt"))})
				}
			}
			total := int(kit.Num(kit.Obj(got), "total"))
			data := map[string]any{"folder": kit.Str(folder, "name"), "path": path, "items": items, "total": total}
			if hidden > 0 {
				data["hiddenFromAssistant"] = hidden
			}
			if total-hidden > len(items) {
				data["note"] = "Only the first items are listed; use search_files to find a specific one."
			}
			title := path
			if len(rows) == 0 {
				return agent.Result{Data: data, Summary: "Empty"}, nil
			}
			return agent.Result{Data: data, UI: []agent.Element{agent.TableUI(title, []string{"Name", "Kind", "Size", "Modified"}, rows)}, Summary: kit.Count(total-hidden, "item")}, nil
		},
	}
}

func searchFiles() agent.Tool {
	return agent.Tool{
		Name:        "search_files",
		Description: "Find files and folders by name, AI tags or, with content, the words inside documents.",
		Topic:       topic,
		Label:       "Searching your files",
		Params: kit.Params(map[string]any{
			"query":    kit.String("Words to look for; may be empty when kind or folder narrows the search."),
			"kind":     kit.Enum("Only this kind.", "any", "folder", "image", "video", "audio", "pdf", "document", "archive"),
			"folderId": kit.String("Only inside this folder."),
			"content":  kit.Boolean("Also search the text inside documents."),
		}),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			query := url.Values{"q": {kit.Arg(args, "query")}, "limit": {"40"}}
			if kind := kit.Arg(args, "kind"); kind != "" && kind != "any" {
				query.Set("type", kind)
			}
			if folder := kit.Arg(args, "folderId"); folder != "" {
				if _, _, err := kit.Node(ctx, folder); err != nil {
					return agent.Result{}, err
				}
				query.Set("parentId", folder)
			}
			if kit.Bool(args, "content") {
				query.Set("content", "1")
			}
			if query.Get("q") == "" && query.Get("type") == "" && query.Get("parentId") == "" {
				return agent.Result{}, fmt.Errorf("say what to look for")
			}
			got, err := kit.Get(ctx, "/api/search", query)
			if err != nil {
				return agent.Result{}, err
			}
			found := kit.Visible(ctx, kit.Objs(kit.Obj(got)["items"]), "id")
			if len(found) > 25 {
				found = found[:25]
			}
			items := make([]map[string]any, 0, len(found))
			rows := make([][]string, 0, len(found))
			for _, n := range found {
				entry := item(n)
				if snippet := kit.Str(n, "snippet"); snippet != "" {
					entry["snippet"] = kit.Clip(snippet, 160)
				}
				items = append(items, entry)
				rows = append(rows, []string{kit.Str(n, "name"), kit.Str(n, "path"), sizeOf(n), kit.Day(kit.Str(n, "modifiedAt"))})
			}
			if len(items) == 0 {
				return agent.Result{Data: map[string]any{"items": items, "note": "Nothing found. Vaults and folders excluded from AI are not searched."}, Summary: "Nothing found"}, nil
			}
			return agent.Result{Data: map[string]any{"items": items}, UI: []agent.Element{agent.TableUI("Found", []string{"Name", "Folder", "Size", "Modified"}, rows)}, Summary: kit.Count(len(items), "result")}, nil
		},
	}
}

func fileInfo() agent.Tool {
	return agent.Tool{
		Name:        "file_info",
		Description: "Details of one file or folder: where it is, size, dates, whether it is shared or a favorite, its AI tags.",
		Topic:       topic,
		Label:       "Reading the details",
		Params:      kit.Params(map[string]any{"id": kit.String("The file's or folder's id.")}, "id"),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, path, err := kit.Node(ctx, kit.Arg(args, "id"))
			if err != nil {
				return agent.Result{}, err
			}
			var tags []string
			tagList, _ := n["aiTags"].([]any)
			for _, tag := range tagList {
				if text, ok := tag.(string); ok {
					tags = append(tags, text)
				} else if m := kit.Obj(tag); m != nil {
					tags = append(tags, kit.Or(kit.Str(m, "name"), kit.Str(m, "tag")))
				}
			}
			data := item(n)
			data["path"] = path
			data["created"] = kit.Day(kit.Str(n, "createdAt"))
			data["shared"] = kit.Bool(n, "shared")
			data["favorite"] = kit.Bool(n, "favorite")
			if mime := kit.Str(n, "mime"); mime != "" {
				data["format"] = mime
			}
			if len(tags) > 0 {
				data["tags"] = tags
			}
			facts := []agent.Row{{Label: "Folder", Value: path}, {Label: "Modified", Value: kit.Day(kit.Str(n, "modifiedAt"))}, {Label: "Created", Value: kit.Day(kit.Str(n, "createdAt"))}}
			if kindOf(n) == "file" {
				facts = append([]agent.Row{{Label: "Size", Value: kit.Size(kit.Num(n, "size"))}}, facts...)
			}
			facts = append(facts, agent.Row{Label: "Shared", Value: kit.YesNo(kit.Bool(n, "shared"))})
			if len(tags) > 0 {
				facts = append(facts, agent.Row{Label: "Tags", Value: strings.Join(tags, ", ")})
			}
			return agent.Result{Data: data, UI: []agent.Element{agent.FactsUI(kit.Str(n, "name"), facts...)}, Summary: kit.Str(n, "name")}, nil
		},
	}
}

func storageOverview() agent.Tool {
	return agent.Tool{
		Name:        "storage_overview",
		Description: "How much space they use and where it goes: by type, biggest folders, largest files, trash and old versions.",
		Topic:       topic,
		Label:       "Checking your storage",
		Params:      kit.Params(map[string]any{}),
		Run: func(ctx context.Context, _ map[string]any) (agent.Result, error) {
			usage, err := kit.Get(ctx, "/api/account/usage", nil)
			if err != nil {
				return agent.Result{}, err
			}
			breakdown, err := kit.Get(ctx, "/api/storage/breakdown", nil)
			if err != nil {
				return agent.Result{}, err
			}
			u, b := kit.Obj(usage), kit.Obj(breakdown)
			used, quota := kit.Num(u, "usedBytes"), kit.Num(u, "quotaBytes")
			limit := "no limit"
			if !kit.Bool(u, "unlimited") && quota > 0 {
				limit = kit.Size(quota)
			}
			stats := []agent.Stat{
				{Label: "Used", Value: kit.Size(used), Hint: "of " + limit},
				{Label: "Trash", Value: kit.Size(kit.Num(u, "trashBytes"))},
				{Label: "Old versions", Value: kit.Size(kit.Num(u, "versionBytes"))},
			}
			var labels []string
			var values []float64
			byType := map[string]string{}
			for _, t := range kit.Objs(b["byType"]) {
				if kit.Num(t, "bytes") <= 0 {
					continue
				}
				labels = append(labels, kit.Str(t, "type"))
				values = append(values, kit.Round(kit.Num(t, "bytes")/(1<<20), 1))
				byType[kit.Str(t, "type")] = kit.Size(kit.Num(t, "bytes"))
			}
			var folders []map[string]any
			for _, f := range kit.Visible(ctx, kit.Objs(b["byFolder"]), "id") {
				if len(folders) < 8 {
					folders = append(folders, map[string]any{"id": kit.Str(f, "id"), "name": kit.Str(f, "name"), "size": kit.Size(kit.Num(f, "bytes"))})
				}
			}
			var largest []map[string]any
			var rows [][]string
			for _, n := range kit.Visible(ctx, kit.Objs(b["largest"]), "id") {
				if len(largest) < 10 {
					largest = append(largest, item(n))
					rows = append(rows, []string{kit.Str(n, "name"), kit.Str(n, "path"), kit.Size(kit.Num(n, "size"))})
				}
			}
			data := map[string]any{"used": kit.Size(used), "limit": limit, "trash": kit.Size(kit.Num(u, "trashBytes")), "versions": kit.Size(kit.Num(u, "versionBytes")), "byType": byType, "biggestFolders": folders, "largestFiles": largest}
			ui := []agent.Element{agent.StatsUI("Storage", stats...)}
			if len(labels) > 0 {
				ui = append(ui, agent.ChartUI("bar", "By type", "MB", labels, agent.Series{Name: "Size", Values: values}))
			}
			if len(rows) > 0 {
				ui = append(ui, agent.TableUI("Largest files", []string{"Name", "Folder", "Size"}, rows))
			}
			return agent.Result{Data: data, UI: ui, Summary: kit.Size(used) + " used"}, nil
		},
	}
}

func createFolder() agent.Tool {
	return agent.Tool{
		Name:        "create_folder",
		Description: "Create a folder.",
		Topic:       topic,
		Write:       true,
		Label:       "Creating a folder",
		Params: kit.Params(map[string]any{
			"name":       kit.String("The new folder's name."),
			"parentId":   kit.String("The folder to create it in; leave out for the top folder."),
			"parentName": kit.String("That folder's name, for the approval card; leave out for the top folder."),
		}, "name"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Create folder " + kit.Arg(args, "name"), Rows: []agent.Row{{Label: "In", Value: kit.Or(kit.Arg(args, "parentName"), "Files")}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			parent, path, err := kit.Node(ctx, kit.Arg(args, "parentId"))
			if err != nil {
				return agent.Result{}, err
			}
			if want := kit.Arg(args, "parentName"); want != "" && kit.Arg(args, "parentId") != "" && !strings.EqualFold(want, kit.Str(parent, "name")) {
				return agent.Result{}, fmt.Errorf("that folder is called %q, not %q; look it up again", kit.Str(parent, "name"), want)
			}
			created, err := kit.Call(ctx, http.MethodPost, "/api/folders", map[string]any{"parentId": kit.Str(parent, "id"), "name": kit.Arg(args, "name")})
			if err != nil {
				return agent.Result{}, err
			}
			c := kit.Obj(created)
			return agent.Result{Data: map[string]any{"created": item(c), "in": path}, Summary: "Created " + kit.Str(c, "name")}, nil
		},
	}
}

func rename() agent.Tool {
	return agent.Tool{
		Name:        "rename",
		Description: "Rename a file or folder.",
		Topic:       topic,
		Write:       true,
		Label:       "Renaming",
		Params: kit.Params(map[string]any{
			"id":      kit.String("The item's id."),
			"name":    kit.String("Its current name, for the approval card."),
			"newName": kit.String("The new name, with the file's extension."),
		}, "id", "name", "newName"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Rename " + kit.Arg(args, "name"), Rows: []agent.Row{{Label: "New name", Value: kit.Arg(args, "newName")}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			newName := kit.Arg(args, "newName")
			updated, err := kit.Call(ctx, http.MethodPatch, kit.Path("/api/nodes", kit.Str(n, "id")), map[string]any{"name": newName})
			if err != nil {
				return agent.Result{}, err
			}
			return agent.Result{Data: map[string]any{"renamed": item(kit.Obj(updated))}, Summary: "Renamed to " + kit.Str(kit.Obj(updated), "name")}, nil
		},
	}
}

func move() agent.Tool {
	return agent.Tool{
		Name:        "move",
		Description: "Move a file or folder into another folder.",
		Topic:       topic,
		Write:       true,
		Label:       "Moving",
		Params: kit.Params(map[string]any{
			"id":     kit.String("The item's id."),
			"name":   kit.String("Its name, for the approval card."),
			"toId":   kit.String("The destination folder's id; leave out for the top folder."),
			"toName": kit.String("The destination folder's name, for the approval card."),
		}, "id", "name"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Move " + kit.Arg(args, "name"), Rows: []agent.Row{{Label: "To", Value: kit.Or(kit.Arg(args, "toName"), "Files")}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			to, path, err := kit.Node(ctx, kit.Arg(args, "toId"))
			if err != nil {
				return agent.Result{}, err
			}
			if want := kit.Arg(args, "toName"); want != "" && kit.Arg(args, "toId") != "" && !strings.EqualFold(want, kit.Str(to, "name")) {
				return agent.Result{}, fmt.Errorf("that folder is called %q, not %q; look it up again", kit.Str(to, "name"), want)
			}
			updated, err := kit.Call(ctx, http.MethodPatch, kit.Path("/api/nodes", kit.Str(n, "id")), map[string]any{"parentId": kit.Str(to, "id")})
			if err != nil {
				return agent.Result{}, err
			}
			return agent.Result{Data: map[string]any{"moved": item(kit.Obj(updated)), "to": path}, Summary: "Moved " + kit.Str(n, "name")}, nil
		},
	}
}

func trash() agent.Tool {
	return agent.Tool{
		Name:        "move_to_trash",
		Description: "Move a file or folder to the trash (it can be restored from Trash).",
		Topic:       topic,
		Write:       true,
		Label:       "Moving to trash",
		Params: kit.Params(map[string]any{
			"id":   kit.String("The item's id."),
			"name": kit.String("Its name, for the approval card."),
		}, "id", "name"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Move " + kit.Arg(args, "name") + " to trash", Rows: []agent.Row{{Label: "Restore", Value: "from Trash"}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			if kit.Str(n, "parentId") == "" {
				return agent.Result{}, fmt.Errorf("the top folder cannot be trashed")
			}
			if _, err := kit.Call(ctx, http.MethodDelete, kit.Path("/api/nodes", kit.Str(n, "id")), nil); err != nil {
				return agent.Result{}, err
			}
			return agent.Result{Data: map[string]any{"trashed": kit.Str(n, "name")}, UI: []agent.Element{agent.LinkUI("Open Trash", "trash")}, Summary: "Trashed " + kit.Str(n, "name")}, nil
		},
	}
}
