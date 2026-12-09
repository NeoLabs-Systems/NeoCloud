// Package help is the assistant's product knowledge: a search over
// knowledge.md, so the system prompt stays short.
package help

import (
	"context"
	_ "embed"
	"sort"
	"strings"
	"unicode"

	"github.com/NeoLabs-Systems/neocloud/internal/assistant/kit"
	"github.com/NeoLabs-Systems/neolabs-go/agent"
)

//go:embed knowledge.md
var knowledge string

// section is one "## " part of the knowledge.
type section struct {
	title, body string
	words       map[string]bool
}

var sections = parse(knowledge)

func parse(text string) []section {
	var out []section
	for _, part := range strings.Split(text, "\n## ")[1:] {
		title, body, _ := strings.Cut(part, "\n")
		out = append(out, section{title: strings.TrimSpace(title), body: strings.TrimSpace(body), words: words(title + " " + body)})
	}
	return out
}

func words(text string) map[string]bool {
	out := map[string]bool{}
	for _, word := range strings.FieldsFunc(strings.ToLower(text), func(r rune) bool { return !unicode.IsLetter(r) && !unicode.IsNumber(r) }) {
		if len(word) > 2 {
			out[stem(word)] = true
		}
	}
	return out
}

// stem drops common English endings so "sharing" finds "share".
func stem(word string) string {
	for _, suffix := range []string{"ing", "ed", "es", "s"} {
		if len(word) > len(suffix)+2 && strings.HasSuffix(word, suffix) {
			return strings.TrimSuffix(word, suffix)
		}
	}
	return word
}

// Search returns up to limit sections, best first.
func Search(query string, limit int) []map[string]any {
	terms := words(query)
	type hit struct {
		s     section
		score int
	}
	var hits []hit
	for _, s := range sections {
		score := 0
		title := words(s.title)
		for term := range terms {
			if title[term] {
				score += 3
			} else if s.words[term] {
				score++
			}
		}
		if score > 0 {
			hits = append(hits, hit{s, score})
		}
	}
	sort.SliceStable(hits, func(a, b int) bool { return hits[a].score > hits[b].score })
	out := []map[string]any{}
	for i := 0; i < len(hits) && i < limit; i++ {
		out = append(out, map[string]any{"topic": hits[i].s.title, "text": hits[i].s.body})
	}
	return out
}

// Register adds the help tool; it is always offered.
func Register(r *agent.Registry) {
	r.Add(agent.Tool{
		Name:        "search_help",
		Description: "Search NeoCloud's help for how a feature works or where to find it in the app.",
		Label:       "Looking it up",
		Params:      kit.Params(map[string]any{"query": kit.String("What to look up, in a few words.")}, "query"),
		Run: func(_ context.Context, args map[string]any) (agent.Result, error) {
			found := Search(kit.Arg(args, "query"), 3)
			if len(found) == 0 {
				return agent.Result{Data: map[string]any{"found": 0, "note": "Nothing in the help matches. Say you are not sure rather than guessing."}, Summary: "Nothing found"}, nil
			}
			return agent.Result{Data: map[string]any{"sections": found}, Summary: kit.Count(len(found), "topic")}, nil
		},
	})
}
