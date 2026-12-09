package sharing

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

// Sharing with people: other accounts on this server, added by their exact
// email address or username (the server offers no way to look accounts up).
// Someone without an account gets a share link instead.

func peopleCount(n int) string {
	if n == 1 {
		return "1 person"
	}
	return fmt.Sprintf("%d people", n)
}

func permissionLabel(p string) string {
	if p == "write" {
		return "can edit"
	}
	return "can view"
}

func members(ctx context.Context, nodeID string) ([]map[string]any, error) {
	got, err := kit.Get(ctx, kit.Path("/api/nodes", nodeID, "members"), nil)
	if err != nil {
		return nil, err
	}
	var out []map[string]any
	for _, m := range kit.Objs(kit.Obj(got)["members"]) {
		out = append(out, map[string]any{
			"id": kit.Str(m, "id"), "who": kit.Or(kit.Str(m, "displayName"), kit.Str(m, "recipient")), "recipient": kit.Str(m, "recipient"),
			"permission": kit.Str(m, "permission"), "expires": kit.Day(kit.Str(m, "expiresAt")), "expired": kit.Bool(m, "expired"),
		})
	}
	return out, nil
}

func listPeople() agent.Tool {
	return agent.Tool{
		Name:        "list_people",
		Description: "Who a file or folder is shared with (other accounts on this server) and whether they can view or edit.",
		Topic:       topic,
		Label:       "Reading who has access",
		Params:      kit.Params(map[string]any{"id": kit.String("The file's or folder's id.")}, "id"),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Node(ctx, kit.Arg(args, "id"))
			if err != nil {
				return agent.Result{}, err
			}
			list, err := members(ctx, kit.Str(n, "id"))
			if err != nil {
				return agent.Result{}, err
			}
			rows := make([][]string, 0, len(list))
			for _, m := range list {
				rows = append(rows, []string{m["who"].(string), permissionLabel(m["permission"].(string)), kit.Or(m["expires"].(string), "never")})
			}
			ui := []agent.Element{}
			if len(rows) > 0 {
				ui = append(ui, agent.TableUI("Shared with", []string{"Person", "Access", "Expires"}, rows))
			}
			return agent.Result{Data: map[string]any{"item": kit.Str(n, "name"), "people": list}, UI: ui, Summary: peopleCount(len(list))}, nil
		},
	}
}

func invitePerson() agent.Tool {
	return agent.Tool{
		Name: "invite_person",
		Description: "Share a file or folder with another account on this server, by their exact email address or username. " +
			"They see it under Shared with me. Only folders can be shared with edit access. Someone without an account needs a share link instead.",
		Topic: topic,
		Write: true,
		Label: "Inviting someone",
		Params: kit.Params(map[string]any{
			"id":         kit.String("The file's or folder's id."),
			"name":       kit.String("Its name, for the approval card."),
			"recipient":  kit.String("Their exact email address or username."),
			"permission": kit.Enum("What they may do; view if not said.", "read", "write"),
			"days":       kit.Integer("Days until access ends; leave out for no end."),
		}, "id", "name", "recipient"),
		Confirm: func(args map[string]any) agent.Confirm {
			rows := []agent.Row{{Label: "With", Value: kit.Arg(args, "recipient")}, {Label: "Access", Value: permissionLabel(kit.Arg(args, "permission"))}}
			if days := kit.IntArg(args, "days", 0); days > 0 {
				rows = append(rows, agent.Row{Label: "Expires", Value: kit.Count(days, "day")})
			}
			return agent.Confirm{Title: "Share " + kit.Arg(args, "name") + " with " + kit.Arg(args, "recipient"), Rows: rows}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			permission := kit.Or(kit.Arg(args, "permission"), "read")
			body := map[string]any{"recipient": strings.TrimSpace(kit.Arg(args, "recipient")), "permission": permission}
			if days := kit.IntArg(args, "days", 0); days > 0 {
				body["expiresAt"] = expiresIn(days)
			}
			got, err := kit.Call(ctx, http.MethodPost, kit.Path("/api/nodes", kit.Str(n, "id"), "members"), body)
			if err != nil {
				if kit.IsStatus(err, http.StatusNotFound) {
					return agent.Result{}, fmt.Errorf("no account here goes by %q; check the exact email or username, or make a share link for someone without an account", kit.Arg(args, "recipient"))
				}
				return agent.Result{}, err
			}
			m := kit.Obj(got)
			who := kit.Or(kit.Str(m, "displayName"), kit.Arg(args, "recipient"))
			return agent.Result{
				Data:    map[string]any{"item": kit.Str(n, "name"), "who": who, "permission": permission},
				Summary: "Shared " + kit.Str(n, "name") + " with " + who,
			}, nil
		},
	}
}

func stopSharingWith() agent.Tool {
	return agent.Tool{
		Name:        "stop_sharing_with",
		Description: "Stop sharing a file or folder with one person. Use the member id from list_people.",
		Topic:       topic,
		Write:       true,
		Label:       "Removing access",
		Params: kit.Params(map[string]any{
			"id":       kit.String("The file's or folder's id."),
			"name":     kit.String("Its name, for the approval card."),
			"memberId": kit.String("The member id from list_people."),
			"who":      kit.String("The person, as list_people names them."),
		}, "id", "name", "memberId", "who"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Stop sharing " + kit.Arg(args, "name") + " with " + kit.Arg(args, "who"), Danger: true}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "id"), kit.Arg(args, "name"))
			if err != nil {
				return agent.Result{}, err
			}
			list, err := members(ctx, kit.Str(n, "id"))
			if err != nil {
				return agent.Result{}, err
			}
			for _, m := range list {
				if m["id"] != kit.Arg(args, "memberId") {
					continue
				}
				who := kit.Arg(args, "who")
				if !strings.EqualFold(m["who"].(string), who) && !strings.EqualFold(m["recipient"].(string), who) {
					return agent.Result{}, fmt.Errorf("that member is %q, not %q; list the people again", m["who"], who)
				}
				if _, err := kit.Call(ctx, http.MethodDelete, kit.Path("/api/nodes", kit.Str(n, "id"), "members", m["id"].(string)), nil); err != nil {
					return agent.Result{}, err
				}
				return agent.Result{Data: map[string]any{"removed": who}, Summary: "Stopped sharing with " + who}, nil
			}
			return agent.Result{}, fmt.Errorf("%s is not shared with that member any more", kit.Str(n, "name"))
		},
	}
}

// expiresIn is the date days from now, as the share APIs take it.
func expiresIn(days int) string { return time.Now().AddDate(0, 0, days).Format("2006-01-02") }
