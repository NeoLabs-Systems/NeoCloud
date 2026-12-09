// Package review is the assistant's AI review topic: asking AI for names,
// folders and tags, reading what waits in Review, and accepting or declining
// it. It drives the same jobs and suggestions as the Review page, so the
// person's AI switches, rules and excluded folders apply as they do there.
package review

import (
	"context"
	"fmt"
	"net/http"
	"net/url"
	"slices"
	"strings"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

const topic = "review"

// How many files one request asks about, and how long it waits for AI.
const (
	maxFiles = 20
	maxWait  = 45 * time.Second
)

// Register adds the topic and its tools.
func Register(r *agent.Registry) {
	r.AddTopic(agent.Topic{
		Name:     topic,
		Summary:  "Name, tag and sort files with AI: ask for suggestions, see what waits in Review, accept or decline them, and organise whole folders.",
		Keywords: []string{"review", "suggest", "organi", "sort", "tidy", "tag", "name", "vorschl", "sortier", "aufräum", "benenn", "schlagw"},
	})
	r.Add(reviewStatus(), suggestForFiles(), listSuggestions(), decideSuggestions(), acceptChanged(), organizeFolder(), cleanupOverview(), removeEmptyFolders())
}

// jobKinds are what a job can be asked for: the person's AI switches decide
// which run when none is named.
var jobKinds = []string{"names", "folders", "tags"}

// suggestionKinds are the kinds of suggestion Review lists.
var suggestionKinds = []string{"rename", "move", "tags"}

func reviewStatus() agent.Tool {
	return agent.Tool{
		Name:        "review_status",
		Description: "How many AI suggestions (new names, moves, tags) and rule proposals wait in Review.",
		Topic:       topic,
		Label:       "Checking Review",
		Params:      kit.Params(map[string]any{}),
		Run: func(ctx context.Context, _ map[string]any) (agent.Result, error) {
			got, err := kit.Get(ctx, "/api/ai/suggestions/counts", nil)
			if err != nil {
				return agent.Result{}, err
			}
			c := kit.Obj(got)
			pending := kit.Obj(c["pending"])
			total := int(kit.Num(pending, "total"))
			data := map[string]any{
				"waiting": total, "renames": int(kit.Num(pending, "rename")), "moves": int(kit.Num(pending, "move")), "tags": int(kit.Num(pending, "tags")),
				"confident": int(kit.Num(c, "high")), "ruleProposals": int(kit.Num(c, "proposals")),
			}
			ui := []agent.Element{
				agent.StatsUI("Review",
					agent.Stat{Label: "Waiting", Value: kit.Str(pending, "total")},
					agent.Stat{Label: "Confident", Value: kit.Str(c, "high")},
					agent.Stat{Label: "Rule ideas", Value: kit.Str(c, "proposals")}),
				agent.LinkUI("Open Review", "review"),
			}
			return agent.Result{Data: data, UI: ui, Summary: kit.Count(total, "suggestion")}, nil
		},
	}
}

// suggestion is one row of /api/ai/suggestions as the model and tables see it.
func suggestion(s map[string]any) map[string]any {
	n := kit.Obj(s["node"])
	return map[string]any{
		"id": kit.Str(s, "id"), "kind": kit.Str(s, "kind"), "file": kit.Str(n, "name"), "fileId": kit.Str(s, "nodeId"),
		"from": kit.Text(s["from"]), "to": kit.Text(s["to"]), "confidence": kit.Round(kit.Num(s, "confidence"), 2),
		"reason": kit.Clip(kit.Str(s, "reason"), 160),
	}
}

func kindLabel(kind string) string {
	switch kind {
	case "rename":
		return "New name"
	case "move":
		return "New folder"
	case "tags":
		return "Tags"
	}
	return kind
}

// pending lists the pending suggestions matching query, without any for a
// file the model may not see.
func pending(ctx context.Context, query url.Values) ([]map[string]any, error) {
	query.Set("status", "pending")
	query.Set("tier", "all")
	query.Set("limit", "50")
	got, err := kit.Get(ctx, "/api/ai/suggestions", query)
	if err != nil {
		return nil, err
	}
	var out []map[string]any
	for _, s := range kit.Objs(kit.Obj(got)["items"]) {
		if kit.Allowed(ctx, kit.Str(s, "nodeId")) == nil {
			out = append(out, suggestion(s))
		}
	}
	return out, nil
}

func table(title string, items []map[string]any) agent.Element {
	rows := make([][]string, 0, len(items))
	for _, s := range items {
		rows = append(rows, []string{s["file"].(string), kindLabel(s["kind"].(string)), s["to"].(string), fmt.Sprintf("%.0f%%", s["confidence"].(float64)*100)})
	}
	return agent.TableUI(title, []string{"File", "Change", "Suggested", "Sure"}, rows)
}

func suggestForFiles() agent.Tool {
	return agent.Tool{
		Name: "suggest_for_files",
		Description: "Ask AI to suggest names, folders and/or tags for up to 20 files, wait for it and show the suggestions. Nothing changes until " +
			"they are accepted with decide_suggestions or accept_changed. Uses the person's AI usage.",
		Topic: topic,
		Label: "Asking AI for suggestions",
		Params: kit.Params(map[string]any{
			"fileIds": kit.Strings("The files' ids (1–20)."),
			"kinds":   kit.Strings("What to suggest: any of names, folders, tags. Leave out for the person's usual AI features."),
		}, "fileIds"),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			ids := kit.ListArg(args, "fileIds")
			if len(ids) == 0 || len(ids) > maxFiles {
				return agent.Result{}, fmt.Errorf("name 1 to %d files", maxFiles)
			}
			for _, id := range ids {
				if err := kit.Allowed(ctx, id); err != nil {
					return agent.Result{}, err
				}
			}
			body := map[string]any{"nodeIds": ids}
			if kinds := kit.ListArg(args, "kinds"); len(kinds) > 0 {
				for _, k := range kinds {
					if !slices.Contains(jobKinds, k) {
						return agent.Result{}, fmt.Errorf("kinds are names, folders and tags, not %q", k)
					}
				}
				body["kinds"] = kinds
			}
			queued, err := kit.Call(ctx, http.MethodPost, "/api/ai/jobs", body)
			if err != nil {
				return agent.Result{}, err
			}
			finished := wait(ctx, kit.Str(kit.Obj(queued), "batchId"))
			var found []map[string]any
			for _, id := range ids {
				items, err := pending(ctx, url.Values{"nodeId": {id}})
				if err != nil {
					return agent.Result{}, err
				}
				found = append(found, items...)
			}
			data := map[string]any{"suggestions": found}
			if !finished {
				data["note"] = "AI is still working on some files; more suggestions will appear in Review."
			}
			ui := []agent.Element{agent.LinkUI("Open Review", "review")}
			if len(found) > 0 {
				ui = append([]agent.Element{table("Suggestions", found)}, ui...)
			}
			return agent.Result{Data: data, UI: ui, Summary: kit.Count(len(found), "suggestion")}, nil
		},
	}
}

// wait follows a batch of AI jobs until none is pending or running, or the
// wait runs out. It reports whether the batch finished.
func wait(ctx context.Context, batchID string) bool {
	if batchID == "" {
		return false
	}
	deadline := time.Now().Add(maxWait)
	for time.Now().Before(deadline) {
		got, err := kit.Get(ctx, "/api/ai/jobs", url.Values{"batchId": {batchID}})
		if err != nil {
			return false
		}
		s := kit.Obj(got)
		if kit.Num(s, "pending")+kit.Num(s, "running") == 0 {
			return true
		}
		select {
		case <-ctx.Done():
			return false
		case <-time.After(time.Second):
		}
	}
	return false
}

func listSuggestions() agent.Tool {
	return agent.Tool{
		Name:        "list_suggestions",
		Description: "The AI suggestions waiting in Review (newest first, at most 50), optionally of one kind or for one file.",
		Topic:       topic,
		Label:       "Reading suggestions",
		Params: kit.Params(map[string]any{
			"kind":   kit.Enum("Only this kind.", suggestionKinds...),
			"fileId": kit.String("Only for this file."),
		}),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			query := url.Values{}
			if kind := kit.Arg(args, "kind"); kind != "" {
				query.Set("kind", kind)
			}
			if id := kit.Arg(args, "fileId"); id != "" {
				if err := kit.Allowed(ctx, id); err != nil {
					return agent.Result{}, err
				}
				query.Set("nodeId", id)
			}
			items, err := pending(ctx, query)
			if err != nil {
				return agent.Result{}, err
			}
			ui := []agent.Element{agent.LinkUI("Open Review", "review")}
			if len(items) > 0 {
				ui = append([]agent.Element{table("Waiting in Review", items)}, ui...)
			}
			return agent.Result{Data: map[string]any{"suggestions": items}, UI: ui, Summary: kit.Count(len(items), "suggestion")}, nil
		},
	}
}

func decideSuggestions() agent.Tool {
	return agent.Tool{
		Name: "decide_suggestions",
		Description: "Accept or decline AI suggestions from Review. Accepting applies them: files are renamed, moved or tagged. " +
			"Pass each suggestion's id and, in the same order, its change as the person reads it (\"Invoice.pdf → Telekom 2026-03.pdf\").",
		Topic: topic,
		Write: true,
		Label: "Deciding suggestions",
		Params: kit.Params(map[string]any{
			"action":  kit.Enum("What to do with them.", "accept", "decline"),
			"ids":     kit.Strings("The suggestions' ids."),
			"changes": kit.Strings("Each change in words, starting with the file's name, in the order of ids."),
		}, "action", "ids", "changes"),
		Confirm: func(args map[string]any) agent.Confirm {
			changes := kit.ListArg(args, "changes")
			rows := make([]agent.Row, 0, len(changes))
			for _, change := range changes {
				rows = append(rows, agent.Row{Label: "Change", Value: change})
			}
			if kit.Arg(args, "action") == "decline" {
				return agent.Confirm{Title: "Decline " + kit.Count(len(changes), "suggestion"), Rows: rows}
			}
			return agent.Confirm{Title: "Apply " + kit.Count(len(changes), "suggestion"), Rows: rows}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			ids, changes := kit.ListArg(args, "ids"), kit.ListArg(args, "changes")
			if len(ids) == 0 || len(ids) != len(changes) {
				return agent.Result{}, fmt.Errorf("give one change per suggestion id")
			}
			byID, err := waiting(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			for i, id := range ids {
				if err := matches(ctx, byID, id, changes[i]); err != nil {
					return agent.Result{}, err
				}
			}
			action := "accept"
			if kit.Arg(args, "action") == "decline" {
				action = "reject"
			}
			got, err := kit.Call(ctx, http.MethodPost, "/api/ai/suggestions/bulk", map[string]any{"ids": ids, "action": action})
			if err != nil {
				return agent.Result{}, err
			}
			res := kit.Obj(got)
			done, failed := int(kit.Num(res, "done")), kit.Objs(res["failed"])
			data := map[string]any{"done": done, "failed": failed}
			summary := "Applied " + kit.Count(done, "suggestion")
			if action == "reject" {
				summary = "Declined " + kit.Count(done, "suggestion")
			}
			return agent.Result{Data: data, Summary: summary}, nil
		},
	}
}

// waiting is every pending suggestion by id, as the API answers.
func waiting(ctx context.Context) (map[string]map[string]any, error) {
	got, err := kit.Get(ctx, "/api/ai/suggestions", url.Values{"status": {"pending"}, "tier": {"all"}, "limit": {"1000"}})
	if err != nil {
		return nil, err
	}
	byID := map[string]map[string]any{}
	for _, s := range kit.Objs(kit.Obj(got)["items"]) {
		byID[kit.Str(s, "id")] = s
	}
	return byID, nil
}

// matches checks a suggestion id is a pending one the model may act on and
// that the change shown on the approval card names its file.
func matches(ctx context.Context, byID map[string]map[string]any, id, change string) error {
	s, ok := byID[id]
	if !ok {
		return fmt.Errorf("suggestion %s is not waiting in Review any more; list the suggestions again", id)
	}
	if err := kit.Allowed(ctx, kit.Str(s, "nodeId")); err != nil {
		return err
	}
	name := kit.Str(kit.Obj(s["node"]), "name")
	if name != "" && !strings.Contains(strings.ToLower(change), strings.ToLower(name)) {
		return fmt.Errorf("suggestion %s is for %q; describe it with that name", id, name)
	}
	return nil
}

func acceptChanged() agent.Tool {
	return agent.Tool{
		Name: "accept_changed",
		Description: "Accept one AI suggestion with a different value: another name for a rename, other tags for a tags suggestion " +
			"(this is how tags are set), or another folder id for a move.",
		Topic: topic,
		Write: true,
		Label: "Applying a suggestion",
		Params: kit.Params(map[string]any{
			"id":    kit.String("The suggestion's id."),
			"file":  kit.String("The file's name, for the approval card."),
			"name":  kit.String("For a rename: the new name."),
			"tags":  kit.Strings("For tags: the full list of tags."),
			"to":    kit.String("For a move: the folder's id."),
			"where": kit.String("For a move: the folder's name, for the approval card."),
		}, "id", "file"),
		Confirm: func(args map[string]any) agent.Confirm {
			switch {
			case kit.Arg(args, "name") != "":
				return agent.Confirm{Title: "Rename " + kit.Arg(args, "file"), Rows: []agent.Row{{Label: "New name", Value: kit.Arg(args, "name")}}}
			case len(kit.ListArg(args, "tags")) > 0:
				return agent.Confirm{Title: "Tag " + kit.Arg(args, "file"), Rows: []agent.Row{{Label: "Tags", Value: strings.Join(kit.ListArg(args, "tags"), ", ")}}}
			default:
				return agent.Confirm{Title: "Move " + kit.Arg(args, "file"), Rows: []agent.Row{{Label: "To", Value: kit.Arg(args, "where")}}}
			}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			id := kit.Arg(args, "id")
			byID, err := waiting(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			if err := matches(ctx, byID, id, kit.Arg(args, "file")); err != nil {
				return agent.Result{}, err
			}
			var value any
			switch {
			case kit.Arg(args, "name") != "":
				value = kit.Arg(args, "name")
			case len(kit.ListArg(args, "tags")) > 0:
				value = kit.ListArg(args, "tags")
			case kit.Arg(args, "to") != "":
				folder, _, err := kit.Named(ctx, kit.Arg(args, "to"), kit.Arg(args, "where"))
				if err != nil {
					return agent.Result{}, err
				}
				value = kit.Str(folder, "id")
			default:
				return agent.Result{}, fmt.Errorf("give a name, tags or a folder")
			}
			got, err := kit.Call(ctx, http.MethodPost, kit.Path("/api/ai/suggestions", id, "accept"), map[string]any{"value": value})
			if err != nil {
				return agent.Result{}, err
			}
			s := suggestion(kit.Obj(kit.Obj(got)["suggestion"]))
			return agent.Result{Data: s, Summary: "Updated " + kit.Arg(args, "file")}, nil
		},
	}
}

func organizeFolder() agent.Tool {
	return agent.Tool{
		Name: "organize_folder",
		Description: "Ask AI to suggest names, folders and tags for everything in a folder. Suggestions land in Review as AI works " +
			"through the files (it can take a while); nothing changes by itself. For a few files use suggest_for_files instead.",
		Topic: topic,
		Write: true,
		Label: "Asking AI to organise",
		Params: kit.Params(map[string]any{
			"id":   kit.String("The folder's id."),
			"name": kit.String("Its name, for the approval card."),
		}, "id", "name"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Organise " + kit.Arg(args, "name") + " with AI", Rows: []agent.Row{{Label: "Suggestions go to", Value: "Review"}}}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			if kit.Str(n, "type") != "folder" {
				return agent.Result{}, fmt.Errorf("%q is not a folder", kit.Str(n, "name"))
			}
			queued, err := kit.Call(ctx, http.MethodPost, "/api/ai/jobs", map[string]any{"folderId": kit.Str(n, "id")})
			if err != nil {
				return agent.Result{}, err
			}
			count := int(kit.Num(kit.Obj(queued), "queued"))
			return agent.Result{
				Data:    map[string]any{"queued": count, "note": "Suggestions appear in Review as AI works through the files."},
				UI:      []agent.Element{agent.LinkUI("Open Review", "review")},
				Summary: kit.Count(count, "file") + " queued",
			}, nil
		},
	}
}
