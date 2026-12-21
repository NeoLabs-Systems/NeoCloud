package application

import (
	"context"
	"encoding/json"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"
)

// script answers the assistant's model calls in order with tool calls or text,
// and keeps what each call sent.
type script struct {
	mu    sync.Mutex
	turns []obj
	sent  []string
}

func (s *script) answer(request obj) obj {
	s.mu.Lock()
	defer s.mu.Unlock()
	raw, _ := json.Marshal(request)
	s.sent = append(s.sent, string(raw))
	if len(s.turns) == 0 {
		return obj{"role": "assistant", "content": "(no more turns)"}
	}
	next := s.turns[0]
	s.turns = s.turns[1:]
	return next
}

func (s *script) push(turns ...obj) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.turns = append(s.turns, turns...)
}

func callTool(name string, args obj) obj {
	raw, _ := json.Marshal(args)
	return obj{"role": "assistant", "content": "", "tool_calls": []obj{{"id": "c" + name, "type": "function", "function": obj{"name": name, "arguments": string(raw)}}}}
}

func say(text string) obj { return obj{"role": "assistant", "content": text} }

// assistantRun posts a message (or answers an approval) and reads events
// until the run ends.
type assistantRun struct {
	t     *testing.T
	a     *aiAccount
	after int
	// tick runs while waiting, e.g. the AI worker a tool waits for.
	tick func() error
}

func (r *assistantRun) settle() (events []obj, pending obj) {
	r.t.Helper()
	if r.tick != nil {
		// GET /api/assistant/events long-polls for up to 25s. Drive tick
		// concurrently so a tool waiting for the AI worker (e.g.
		// suggest_for_files) cannot deadlock with the long-poll request.
		stop := make(chan struct{})
		done := make(chan struct{})
		errCh := make(chan error, 1)
		go func() {
			defer close(done)
			ticker := time.NewTicker(25 * time.Millisecond)
			defer ticker.Stop()
			for {
				if err := r.tick(); err != nil {
					select {
					case errCh <- err:
					default:
					}
					return
				}
				select {
				case <-stop:
					return
				case <-ticker.C:
				}
			}
		}()
		defer func() {
			close(stop)
			<-done
			select {
			case err := <-errCh:
				r.t.Fatal(err)
			default:
			}
		}()
	}
	deadline := time.Now().Add(20 * time.Second)
	for time.Now().Before(deadline) {
		view := r.a.get("/api/assistant/events?after=" + strconv.Itoa(r.after))
		events = append(events, objects(view["events"])...)
		r.after = int(view["seq"].(float64))
		pending, _ = view["pending"].(obj)
		if view["running"] != true {
			return events, pending
		}
	}
	r.t.Fatal("the assistant run did not end")
	return nil, nil
}

func kinds(events []obj) string {
	var out []string
	for _, event := range events {
		name := str(event, "type")
		if element, ok := event["element"].(obj); ok {
			name += ":" + str(element, "type")
		}
		out = append(out, name)
	}
	return strings.Join(out, " ")
}

func assistantState(a *aiAccount) (bool, string) {
	state, _ := a.get("/api/ai/status")["assistant"].(obj)
	return state["available"] == true, str(state, "reason")
}

func TestAssistantShowsOnlyWithAIAndKeepsVaultsOut(t *testing.T) {
	w := newAIWorld(t)
	model := &script{}
	w.provider.tools = model.answer
	m := w.member

	if on, reason := assistantState(m); on || reason != "AI_DISABLED" {
		t.Fatalf("before AI: available=%v reason=%q", on, reason)
	}
	m.call("POST", "/api/assistant/messages", obj{"text": "hi"}, 403)

	w.enable(obj{})
	if on, reason := assistantState(m); !on {
		t.Fatalf("with AI on: reason=%q", reason)
	}

	projects := m.folder("root", "Projects")
	m.upload("plan.txt", []byte("the plan"), projects, "")
	m.upload("secret-budget.txt", []byte("numbers"), w.vault(projects), "")
	private := m.folder(projects, "Private")
	m.call("PUT", "/api/ai/folders/"+private+"/excluded", obj{"excluded": true}, 200)
	m.upload("diary.txt", []byte("dear diary"), private, "")

	// Reading: the vault and the excluded folder never reach the model.
	model.push(callTool("list_folder", obj{"folderId": projects}), callTool("list_folder", obj{"folderId": private}), say("Projects holds plan.txt."))
	run := &assistantRun{t: t, a: m}
	m.call("POST", "/api/assistant/messages", obj{"text": "What is in my projects folder?"}, 202)
	events, _ := run.settle()
	if got := kinds(events); got != "user tool.start tool.end ui:table tool.start tool.end message end" {
		t.Fatalf("events = %q", got)
	}
	if events[5]["failed"] != true {
		t.Fatalf("listing the excluded folder = %v", events[5])
	}
	for _, sent := range model.sent {
		for _, hidden := range []string{"Tresor", "secret-budget", "diary"} {
			if strings.Contains(sent, hidden) {
				t.Fatalf("the model saw %q", hidden)
			}
		}
	}
	if !strings.Contains(model.sent[1], "plan.txt") {
		t.Fatal("the model did not get the folder listing")
	}

	// Writing waits for approval, then runs as the person.
	model.push(callTool("create_folder", obj{"name": "Invoices", "parentId": projects, "parentName": "Projects"}), say("Created."))
	m.call("POST", "/api/assistant/messages", obj{"text": "Make an Invoices folder in Projects"}, 202)
	events, pending := run.settle()
	if got := kinds(events); got != "user approval end" || pending == nil || str(pending, "title") != "Create folder Invoices" {
		t.Fatalf("events = %q, pending = %v", got, pending)
	}
	if w.count(`SELECT COUNT(*) FROM nodes WHERE name='Invoices' AND trashed_at IS NULL`) != 0 {
		t.Fatal("the folder was made before approval")
	}
	m.call("POST", "/api/assistant/approvals/"+str(pending, "id"), obj{"approve": true}, 202)
	if events, _ = run.settle(); kinds(events) != "decision tool.start tool.end message end" {
		t.Fatalf("after approval = %q", kinds(events))
	}
	if w.count(`SELECT COUNT(*) FROM nodes WHERE name='Invoices' AND parent_id=? AND trashed_at IS NULL`, projects) != 1 {
		t.Fatal("the folder was not made")
	}

	// A share link's address goes to the person only, once.
	model.push(callTool("create_link", obj{"id": projects, "name": "Projects", "days": 7}), say("Here is your link."))
	m.call("POST", "/api/assistant/messages", obj{"text": "Share Projects for a week"}, 202)
	_, pending = run.settle()
	m.call("POST", "/api/assistant/approvals/"+str(pending, "id"), obj{"approve": true}, 202)
	events, _ = run.settle()
	var link string
	for _, event := range events {
		if element, ok := event["element"].(obj); ok && str(element, "type") == "secret" {
			link = str(element, "value")
		}
	}
	if !strings.Contains(link, "/s/") && !strings.Contains(link, "share") {
		t.Fatalf("link = %q in %q", link, kinds(events))
	}
	for _, sent := range model.sent {
		if strings.Contains(sent, link) {
			t.Fatal("the model saw the share link")
		}
	}
	again := m.get("/api/assistant")
	if strings.Contains(jsonOf(again), link) {
		t.Fatal("the link was delivered twice")
	}
	if w.count(`SELECT COUNT(*) FROM ai_usage WHERE user_id=? AND feature='assistant'`, m.id) == 0 {
		t.Fatal("assistant usage was not metered")
	}

	// Turning the assistant off hides it, refuses runs and forgets the chat.
	w.features(obj{"assistant": false})
	if on, reason := assistantState(m); on || reason != "AI_FEATURE_OFF" {
		t.Fatalf("switched off: available=%v reason=%q", on, reason)
	}
	m.call("POST", "/api/assistant/messages", obj{"text": "hi"}, 403)
	if events := objects(m.get("/api/assistant")["events"]); len(events) != 0 {
		t.Fatalf("conversation kept after switching off: %d events", len(events))
	}
	if w.count(`SELECT COUNT(*) FROM assistant_threads WHERE user_id=?`, m.id) != 0 {
		t.Fatal("stored conversation kept after switching off")
	}

	// Another account sees nothing of it.
	if events := objects(w.admin.get("/api/assistant")["events"]); len(events) != 0 {
		t.Fatalf("another account sees %d events", len(events))
	}
}

// approve answers the run's pending approval with yes and waits for the end.
func (r *assistantRun) approve(pending obj) []obj {
	r.t.Helper()
	if pending == nil {
		r.t.Fatal("nothing waits for approval")
	}
	r.a.call("POST", "/api/assistant/approvals/"+str(pending, "id"), obj{"approve": true}, 202)
	events, _ := r.settle()
	return events
}

func failedTools(events []obj) int {
	n := 0
	for _, event := range events {
		if str(event, "type") == "tool.end" && event["failed"] == true {
			n++
		}
	}
	return n
}

func TestAssistantNamesTagsInvitesAndPreparesSigning(t *testing.T) {
	w := newAIWorld(t)
	model := &script{}
	w.provider.tools = model.answer
	m := w.member
	w.enable(obj{"names": true, "tags": true, "folders": false})
	run := &assistantRun{t: t, a: m, tick: func() error {
		for {
			done, err := w.app.aiHandler.RunPass(context.Background())
			if err != nil || done == 0 {
				return err
			}
		}
	}}
	ask := func(text string) ([]obj, obj) {
		t.Helper()
		m.call("POST", "/api/assistant/messages", obj{"text": text}, 202)
		return run.settle()
	}

	// Suggestions: AI is asked, the tool waits for it and shows what it found.
	scan := str(m.file("scan0002.txt", telekomText), "id")
	model.push(callTool("suggest_for_files", obj{"fileIds": []string{scan}}), say("Here is what AI suggests."))
	events, _ := ask("Name and tag my scan")
	if failedTools(events) != 0 || !strings.Contains(kinds(events), "ui:table") {
		t.Fatalf("suggest = %q", kinds(events))
	}
	var rename, tags obj
	for _, s := range m.suggestions("?status=pending&tier=all&nodeId=" + scan) {
		switch str(s, "kind") {
		case "rename":
			rename = s
		case "tags":
			tags = s
		}
	}
	if rename == nil || tags == nil || !strings.Contains(model.sent[len(model.sent)-1], str(rename, "id")) {
		t.Fatalf("suggestions: rename=%v tags=%v", rename, tags)
	}

	// Applying needs an OK and a change that names the right file.
	model.push(callTool("decide_suggestions", obj{"action": "accept", "ids": []string{str(rename, "id")}, "changes": []string{"holiday.txt → x"}}), say("Hm."))
	if events, pending := ask("Apply the name"); pending == nil {
		t.Fatalf("no approval: %q", kinds(events))
	} else if events = run.approve(pending); failedTools(events) != 1 {
		t.Fatalf("a card naming another file must fail: %q", kinds(events))
	}
	model.push(callTool("decide_suggestions", obj{"action": "accept", "ids": []string{str(rename, "id")}, "changes": []string{"scan0002.txt → new name"}}), say("Renamed."))
	_, pending := ask("Apply the name")
	if events = run.approve(pending); failedTools(events) != 0 {
		t.Fatalf("apply = %q", kinds(events))
	}
	renamed := str(m.node(scan), "name")
	if renamed == "scan0002.txt" {
		t.Fatal("the rename was not applied")
	}

	// Tags are set by accepting the tag suggestion with the person's own list.
	model.push(callTool("accept_changed", obj{"id": str(tags, "id"), "file": renamed, "tags": []string{"steuer", "2026"}}), say("Tagged."))
	_, pending = ask("Tag it steuer and 2026")
	if str(pending, "title") != "Tag "+renamed {
		t.Fatalf("card = %v", pending)
	}
	if events = run.approve(pending); failedTools(events) != 0 {
		t.Fatalf("tag = %q", kinds(events))
	}
	if got := jsonOf(m.node(scan)["aiTags"]); got != `["steuer","2026"]` {
		t.Fatalf("tags = %s", got)
	}

	// Sharing with an account on the server, by username; an unknown one is refused.
	model.push(callTool("invite_person", obj{"id": scan, "name": renamed, "recipient": "nobody-here"}), say("No such account."))
	_, pending = ask("Share it with nobody-here")
	if events = run.approve(pending); failedTools(events) != 1 {
		t.Fatalf("unknown recipient = %q", kinds(events))
	}
	model.push(callTool("invite_person", obj{"id": scan, "name": renamed, "recipient": "orgadmin"}), say("Shared."))
	_, pending = ask("Share it with orgadmin")
	if events = run.approve(pending); failedTools(events) != 0 {
		t.Fatalf("invite = %q", kinds(events))
	}
	if shares := objects(w.admin.get("/api/shared-with-me")["shares"]); len(shares) != 1 {
		t.Fatalf("orgadmin sees %d shares", len(shares))
	}

	// A signature request draft with its signers, made through the signing flow.
	contract := str(m.upload("Contract.pdf", onePagePDF("Contract"), "root", ""), "id")
	model.push(callTool("prepare_signing", obj{"fileId": contract, "fileName": "Contract.pdf",
		"signers": []obj{{"name": "Ann Example", "email": "ann@example.test"}}}), say("Draft ready."))
	_, pending = ask("Get Contract.pdf signed by Ann")
	if str(pending, "title") != "Prepare Contract.pdf for signing" {
		t.Fatalf("card = %v", pending)
	}
	events = run.approve(pending)
	if failedTools(events) != 0 || !strings.Contains(kinds(events), "ui:link") {
		t.Fatalf("prepare = %q", kinds(events))
	}
	if w.count(`SELECT COUNT(*) FROM sign_parties p JOIN sign_documents d ON d.id=p.document_id WHERE d.status='draft' AND p.email='ann@example.test'`) != 1 {
		t.Fatal("the draft or its signer is missing")
	}
	for _, sent := range model.sent {
		if strings.Contains(sent, "/sign/") {
			t.Fatal("the model saw a signing link")
		}
	}
}
