// Package signing is the assistant's signing topic: signature requests made
// with the app's own signing flow. A draft is made from a file, its signers
// added and its fields found by the same detector as the editor's "Detect
// fields"; the person checks it in the editor or has it sent after approving.
// Signing links never reach the model.
package signing

import (
	"context"
	"fmt"
	"net/http"
	"net/url"
	"sort"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

const topic = "signing"

// Register adds the topic and its tools.
func Register(r *agent.Registry) {
	r.AddTopic(agent.Topic{
		Name:     topic,
		Summary:  "Signature requests: list them, prepare one from a document with its signers and automatically found fields, send it.",
		Keywords: []string{"sign", "signature", "contract", "unterschr", "signier", "vertrag"},
	})
	r.Add(listRequests(), prepare(), send())
}

var statusLabels = map[string]string{
	"draft": "draft", "sent": "sent", "in_progress": "being signed", "finalizing": "finishing", "completed": "signed",
	"canceled": "cancelled", "declined": "declined", "expired": "expired",
}

func statusLabel(s string) string { return kit.Or(statusLabels[s], s) }

// draftTarget opens one document in the signing editor.
func draftTarget(id string) string { return "signing:" + id }

func listRequests() agent.Tool {
	return agent.Tool{
		Name:        "list_signing",
		Description: "The person's signature requests (newest first): title, status and signers.",
		Topic:       topic,
		Label:       "Reading signature requests",
		Params: kit.Params(map[string]any{
			"status": kit.Enum("Only this status.", "draft", "sent", "in_progress", "completed", "canceled", "declined", "expired"),
		}),
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			query := url.Values{"limit": {"30"}}
			if s := kit.Arg(args, "status"); s != "" {
				query.Set("status", s)
			}
			got, err := kit.Get(ctx, "/api/signing/documents", query)
			if err != nil {
				return agent.Result{}, err
			}
			var items []map[string]any
			var rows [][]string
			for _, d := range kit.Objs(kit.Obj(got)["items"]) {
				var signers []string
				for _, p := range kit.Objs(d["parties"]) {
					signers = append(signers, kit.Str(p, "name")+" ("+statusLabel(kit.Str(p, "status"))+")")
				}
				items = append(items, map[string]any{"id": kit.Str(d, "id"), "title": kit.Str(d, "title"), "status": kit.Str(d, "status"),
					"signers": signers, "updated": kit.Day(kit.Str(d, "updatedAt"))})
				rows = append(rows, []string{kit.Str(d, "title"), statusLabel(kit.Str(d, "status")), strings.Join(signers, ", "), kit.Day(kit.Str(d, "updatedAt"))})
			}
			ui := []agent.Element{agent.LinkUI("Open Signatures", "signing")}
			if len(rows) > 0 {
				ui = append([]agent.Element{agent.TableUI("Signature requests", []string{"Title", "Status", "Signers", "Updated"}, rows)}, ui...)
			}
			return agent.Result{Data: map[string]any{"requests": items}, UI: ui, Summary: kit.Count(len(items), "request")}, nil
		},
	}
}

// signer is one person who signs, as the model names them.
type signer struct{ name, email string }

func signersOf(args map[string]any) []signer {
	var out []signer
	for _, s := range kit.Objs(args["signers"]) {
		if name := strings.TrimSpace(kit.Str(s, "name")); name != "" {
			out = append(out, signer{name, strings.TrimSpace(kit.Str(s, "email"))})
		}
	}
	return out
}

func signerText(list []signer, me bool) string {
	var parts []string
	if me {
		parts = append(parts, "you")
	}
	for _, s := range list {
		if s.email != "" {
			parts = append(parts, s.name+" <"+s.email+">")
		} else {
			parts = append(parts, s.name)
		}
	}
	return strings.Join(parts, ", ")
}

func prepare() agent.Tool {
	return agent.Tool{
		Name: "prepare_signing",
		Description: "Make a signature request draft from a document: adds the signers and places the signature, name and date fields it " +
			"finds on the pages automatically. Nothing is sent. Found fields go to the first signer, so with several signers the person " +
			"checks who signs where in the editor. Use send_for_signing to send it.",
		Topic: topic,
		Write: true,
		Label: "Preparing a signature request",
		Params: kit.Params(map[string]any{
			"fileId":   kit.String("The document's file id."),
			"fileName": kit.String("Its name, for the approval card."),
			"signers":  kit.List("Who signs, in order.", map[string]any{"name": kit.String("Their name."), "email": kit.String("Their email address, to send the request to.")}),
			"me":       kit.Boolean("The person signs too, first."),
			"title":    kit.String("A title; the file name if left out."),
		}, "fileId", "fileName"),
		Confirm: func(args map[string]any) agent.Confirm {
			rows := []agent.Row{{Label: "Signers", Value: signerText(signersOf(args), args["me"] == true)}, {Label: "Fields", Value: "found automatically"}}
			return agent.Confirm{Title: "Prepare " + kit.Arg(args, "fileName") + " for signing", Rows: rows}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			n, _, err := kit.Named(ctx, kit.Arg(args, "fileId"), kit.Arg(args, "fileName"))
			if err != nil {
				return agent.Result{}, err
			}
			signers, me := signersOf(args), args["me"] == true
			if len(signers) == 0 && !me {
				return agent.Result{}, fmt.Errorf("name at least one signer")
			}
			parties := make([]map[string]any, 0, len(signers)+1)
			if me {
				name, err := ownName(ctx)
				if err != nil {
					return agent.Result{}, err
				}
				parties = append(parties, map[string]any{"name": name, "isSelf": true})
			}
			for _, s := range signers {
				p := map[string]any{"name": s.name}
				if s.email != "" {
					p["email"] = s.email
				}
				parties = append(parties, p)
			}
			body := map[string]any{"nodeId": kit.Str(n, "id")}
			if title := kit.Arg(args, "title"); title != "" {
				body["title"] = title
			}
			created, err := kit.Call(ctx, http.MethodPost, "/api/signing/documents", body)
			if err != nil {
				return agent.Result{}, err
			}
			doc := kit.Obj(kit.Obj(created)["document"])
			id := kit.Str(doc, "id")
			open := agent.LinkUI("Open the draft", draftTarget(id))
			if _, err := kit.Call(ctx, http.MethodPut, kit.Path("/api/signing/documents", id, "parties"), map[string]any{"parties": parties}); err != nil {
				return agent.Result{Data: map[string]any{"draftId": id, "error": err.Error()}, UI: []agent.Element{open}, Summary: "Draft made"}, nil
			}
			found, err := kit.Call(ctx, http.MethodPost, kit.Path("/api/signing/documents", id, "import-fields"), map[string]any{})
			if err != nil {
				return agent.Result{Data: map[string]any{"draftId": id, "fieldsError": err.Error(), "note": "Fields can be placed in the editor."},
					UI: []agent.Element{open}, Summary: "Draft made"}, nil
			}
			byRole := map[string]int{}
			for _, f := range kit.Objs(kit.Obj(found)["detected"]) {
				byRole[kit.Str(f, "role")]++
			}
			roles := make([]string, 0, len(byRole))
			for role := range byRole {
				roles = append(roles, role)
			}
			sort.Strings(roles)
			facts := []agent.Row{{Label: "Signers", Value: signerText(signers, me)}}
			for _, role := range roles {
				facts = append(facts, agent.Row{Label: fieldLabel(role), Value: fmt.Sprint(byRole[role])})
			}
			data := map[string]any{"draftId": id, "title": kit.Str(doc, "title"), "fieldsFound": byRole, "signers": len(parties)}
			if byRole["signature"] == 0 {
				data["note"] = "No signature line was found; the person places the fields in the editor."
			} else if len(parties) > 1 {
				data["note"] = "Found fields belong to the first signer; the person assigns the others' fields in the editor before sending."
			}
			return agent.Result{
				Data:    data,
				UI:      []agent.Element{agent.FactsUI(kit.Str(doc, "title"), facts...), open},
				Summary: kit.Count(int(kit.Num(kit.Obj(found), "imported")), "field") + " found",
			}, nil
		},
	}
}

func fieldLabel(role string) string {
	switch role {
	case "signature":
		return "Signatures"
	case "initials":
		return "Initials"
	case "date":
		return "Dates"
	case "name":
		return "Names"
	case "place":
		return "Places"
	case "checkbox", "radio":
		return "Checkboxes"
	}
	return "Other fields"
}

// ownName is the signed-in person's name for their own signer entry.
func ownName(ctx context.Context) (string, error) {
	got, err := kit.Get(ctx, "/api/auth/me", nil)
	if err != nil {
		return "", err
	}
	u := kit.Obj(kit.Obj(got)["user"])
	return kit.Or(kit.Str(u, "displayName"), kit.Str(u, "username")), nil
}

func send() agent.Tool {
	return agent.Tool{
		Name: "send_for_signing",
		Description: "Send a prepared signature request: each signer with an email address gets an email with their own signing link. " +
			"Pass the signers exactly as list_signing or prepare_signing showed them.",
		Topic: topic,
		Write: true,
		Label: "Sending for signing",
		Params: kit.Params(map[string]any{
			"id":      kit.String("The request's id."),
			"title":   kit.String("Its title, for the approval card."),
			"signers": kit.String("Who gets it, as shown to the person (names and emails)."),
			"message": kit.String("A short note for the email, in the person's words; leave out for none."),
		}, "id", "title", "signers"),
		Confirm: func(args map[string]any) agent.Confirm {
			rows := []agent.Row{{Label: "To", Value: kit.Arg(args, "signers")}}
			if m := kit.Arg(args, "message"); m != "" {
				rows = append(rows, agent.Row{Label: "Message", Value: m})
			}
			return agent.Confirm{Title: "Send " + kit.Arg(args, "title") + " for signing", Rows: rows}
		},
		Run: func(ctx context.Context, args map[string]any) (agent.Result, error) {
			id := kit.Arg(args, "id")
			got, err := kit.Get(ctx, kit.Path("/api/signing/documents", id), nil)
			if err != nil {
				return agent.Result{}, err
			}
			detail := kit.Obj(got)
			doc := kit.Obj(detail["document"])
			if !strings.EqualFold(kit.Str(doc, "title"), kit.Arg(args, "title")) {
				return agent.Result{}, fmt.Errorf("that request is called %q, not %q; look it up again", kit.Str(doc, "title"), kit.Arg(args, "title"))
			}
			shown := strings.ToLower(kit.Arg(args, "signers"))
			names := map[string]string{}
			for _, p := range kit.Objs(detail["parties"]) {
				names[kit.Str(p, "id")] = kit.Str(p, "name")
				if email := strings.ToLower(kit.Str(p, "email")); email != "" && !strings.Contains(shown, email) {
					return agent.Result{}, fmt.Errorf("the approval card must list every signer's email; %s is missing", kit.Str(p, "email"))
				}
			}
			body := map[string]any{}
			if m := strings.TrimSpace(kit.Arg(args, "message")); m != "" {
				body["message"] = m
			}
			sent, err := kit.Call(ctx, http.MethodPost, kit.Path("/api/signing/documents", id, "send"), body)
			if err != nil {
				return agent.Result{}, err
			}
			// Delivery per signer; the signing links stay out.
			var delivered []map[string]any
			for _, d := range kit.Objs(kit.Obj(sent)["delivery"]) {
				delivered = append(delivered, map[string]any{"signer": names[kit.Str(d, "partyId")], "email": kit.Str(d, "status"), "code": kit.Str(d, "code")})
			}
			return agent.Result{
				Data:    map[string]any{"status": kit.Str(kit.Obj(kit.Obj(sent)["document"]), "status"), "delivery": delivered},
				UI:      []agent.Element{agent.LinkUI("Open Signatures", draftTarget(id))},
				Summary: "Sent " + kit.Str(doc, "title"),
			}, nil
		},
	}
}
