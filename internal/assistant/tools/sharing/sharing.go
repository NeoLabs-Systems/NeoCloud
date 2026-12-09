// Package sharing is the assistant's sharing topic: public links (list,
// create, turn off) and sharing with other accounts on this server (list,
// invite, stop), changes after the person approves. A new link's address goes
// only to the person (a one-time secret card), never to the model.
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

const topic = "sharing"

// Register adds the topic and its tools.
func Register(r *agent.Registry) {
	r.AddTopic(agent.Topic{
		Name:     topic,
		Summary:  "Share links and sharing with people: list, create or turn off links; invite other accounts on this server to a file or folder, change or stop it.",
		Keywords: []string{"share", "link", "send", "public", "invite", "people", "member", "teilen", "freigabe", "freigeben", "einladen", "person"},
	})
	r.Add(listLinks(), createLink(), revokeLink(), listPeople(), invitePerson(), stopSharingWith())
}

func access(mode string) string {
	switch mode {
	case "view_upload":
		return "view and upload"
	case "upload_only":
		return "upload only"
	}
	return "view"
}

func expiry(share map[string]any) string {
	switch {
	case kit.Bool(share, "expired"):
		return "expired"
	case kit.Str(share, "expiresAt") != "":
		return kit.Day(kit.Str(share, "expiresAt"))
	}
	return "never"
}

// links reads the account's usable links on items the model may see.
func links(ctx context.Context) ([]map[string]any, error) {
	got, err := kit.Get(ctx, "/api/shares", nil)
	if err != nil {
		return nil, err
	}
	return kit.Visible(ctx, kit.Objs(kit.Obj(got)["shares"]), "nodeId"), nil
}

func listLinks() agent.Tool {
	return agent.Tool{
		Name:        "list_links",
		Description: "List their public share links: which item, what visitors can do, expiry and downloads.",
		Topic:       topic,
		Label:       "Reading your share links",
		Params:      kit.Params(map[string]any{}),
		Run: func(ctx context.Context, _ map[string]any) (agent.Result, error) {
			shares, err := links(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			items := make([]map[string]any, 0, len(shares))
			rows := make([][]string, 0, len(shares))
			for _, s := range shares {
				items = append(items, map[string]any{
					"id": kit.Str(s, "id"), "item": kit.Str(s, "nodeName"), "itemId": kit.Str(s, "nodeId"),
					"access": access(kit.Str(s, "mode")), "expires": expiry(s), "password": kit.Bool(s, "hasPassword"),
					"downloads": int(kit.Num(s, "downloadCount")), "usedUp": kit.Bool(s, "exhausted"),
				})
				rows = append(rows, []string{kit.Str(s, "nodeName"), access(kit.Str(s, "mode")), expiry(s), kit.Str(s, "downloadCount")})
			}
			if len(items) == 0 {
				return agent.Result{Data: map[string]any{"links": items}, Summary: "No links"}, nil
			}
			return agent.Result{Data: map[string]any{"links": items}, UI: []agent.Element{agent.TableUI("Share links", []string{"Item", "Visitors can", "Expires", "Downloads"}, rows)}, Summary: kit.Count(len(items), "link")}, nil
		},
	}
}

func createLink() agent.Tool {
	return agent.Tool{
		Name:        "create_link",
		Description: "Create a public link to a file or folder that anyone with it can open. The link is shown to the person, not to you.",
		Topic:       topic,
		Write:       true,
		Label:       "Creating a share link",
		Params: kit.Params(map[string]any{
			"id":          kit.String("The file's or folder's id."),
			"name":        kit.String("Its name, for the approval card."),
			"days":        kit.Integer("Days until the link stops working; leave out for no expiry."),
			"allowUpload": kit.Boolean("Folders only: visitors may also upload."),
		}, "id", "name"),
		Confirm: func(args map[string]any) agent.Confirm {
			expires := "never"
			if days := kit.IntArg(args, "days", 0); days > 0 {
				expires = "in " + kit.Count(days, "day")
			}
			rows := []agent.Row{{Label: "Expires", Value: expires}}
			if kit.Bool(args, "allowUpload") {
				rows = append(rows, agent.Row{Label: "Visitors can", Value: "view and upload"})
			}
			return agent.Confirm{Title: "Share " + kit.Arg(args, "name") + " with a link", Rows: rows}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			id, name := kit.Arg(args, "id"), kit.Arg(args, "name")
			got, err := kit.Get(ctx, kit.Path("/api/nodes", id), nil)
			if err != nil {
				return agent.Result{}, err
			}
			n := kit.Obj(kit.Obj(got)["node"])
			if err := kit.Allowed(ctx, kit.Str(n, "id")); err != nil {
				return agent.Result{}, err
			}
			if !strings.EqualFold(kit.Str(n, "name"), name) {
				return agent.Result{}, fmt.Errorf("that item is called %q, not %q; look it up again", kit.Str(n, "name"), name)
			}
			body := map[string]any{"nodeId": kit.Str(n, "id")}
			expires := "never"
			if days := kit.IntArg(args, "days", 0); days > 0 {
				expires = time.Now().AddDate(0, 0, days).Format("2006-01-02")
				body["expiresAt"] = expires
			}
			if kit.Bool(args, "allowUpload") {
				body["allowUpload"] = true
			}
			created, err := kit.Call(ctx, http.MethodPost, "/api/shares", body)
			if err != nil {
				return agent.Result{}, err
			}
			c := kit.Obj(created)
			return agent.Result{
				Data:    map[string]any{"created": true, "item": kit.Str(n, "name"), "expires": expires, "access": access(kit.Str(c, "mode"))},
				UI:      []agent.Element{agent.SecretUI("Link to "+kit.Str(n, "name"), kit.Str(c, "url"), "Anyone with this link can open it. You find it again under Share.")},
				Summary: "Shared " + kit.Str(n, "name"),
			}, nil
		},
	}
}

func revokeLink() agent.Tool {
	return agent.Tool{
		Name:        "turn_off_link",
		Description: "Turn off a public share link so it stops working.",
		Topic:       topic,
		Write:       true,
		Label:       "Turning off a link",
		Params: kit.Params(map[string]any{
			"id":   kit.String("The link's id from list_links."),
			"item": kit.String("The shared item's name, for the approval card."),
		}, "id", "item"),
		Confirm: func(args map[string]any) agent.Confirm {
			return agent.Confirm{Title: "Turn off the link to " + kit.Arg(args, "item"), Danger: true}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			shares, err := links(ctx)
			if err != nil {
				return agent.Result{}, err
			}
			var found map[string]any
			for _, s := range shares {
				if kit.Str(s, "id") == kit.Arg(args, "id") {
					found = s
				}
			}
			if found == nil {
				return agent.Result{}, fmt.Errorf("no such link; list the links again")
			}
			if !strings.EqualFold(kit.Str(found, "nodeName"), kit.Arg(args, "item")) {
				return agent.Result{}, fmt.Errorf("that link is for %q, not %q", kit.Str(found, "nodeName"), kit.Arg(args, "item"))
			}
			if _, err := kit.Call(ctx, http.MethodDelete, kit.Path("/api/shares", kit.Str(found, "id")), nil); err != nil {
				return agent.Result{}, err
			}
			return agent.Result{Data: map[string]any{"turnedOff": kit.Str(found, "nodeName")}, Summary: "Turned off the link to " + kit.Str(found, "nodeName")}, nil
		},
	}
}
