package convert

import (
	"container/heap"
	"sort"
	"strings"
)

// maxSteps bounds a conversion's path.
const maxSteps = 4

type plan struct {
	steps    []Step
	cost     int
	fidelity Fidelity
}

type graph map[string][]Step

func buildGraph(engines []Engine) graph {
	g := graph{}
	for _, engine := range engines {
		for _, step := range engine.Steps() {
			step.Engine = engine.Name()
			if step.Fidelity == "" {
				step.Fidelity = Exact
			}
			g[step.From] = append(g[step.From], step)
		}
	}
	return g
}

type node struct {
	format string
	plan   plan
	index  int
}

type queue []*node

func (q queue) Len() int { return len(q) }
func (q queue) Less(i, j int) bool {
	if q[i].plan.cost != q[j].plan.cost {
		return q[i].plan.cost < q[j].plan.cost
	}
	return len(q[i].plan.steps) < len(q[j].plan.steps)
}
func (q queue) Swap(i, j int)  { q[i], q[j] = q[j], q[i]; q[i].index, q[j].index = i, j }
func (q *queue) Push(x any)    { n := x.(*node); n.index = len(*q); *q = append(*q, n) }
func (q *queue) Pop() any      { old := *q; n := old[len(old)-1]; *q = old[:len(old)-1]; return n }
func (q queue) empty() bool    { return len(q) == 0 }
func isVirtual(id string) bool { return strings.HasPrefix(id, "@") }

// routes finds the cheapest plan from a format to every format it reaches.
// A plan never passes through the source again, and only its last step may
// be final.
func (g graph) routes(from string) map[string]plan {
	best := map[string]plan{}
	done := map[string]bool{}
	q := &queue{{format: from, plan: plan{fidelity: Exact}}}
	for !q.empty() {
		current := heap.Pop(q).(*node)
		if done[current.format] {
			continue
		}
		done[current.format] = true
		if current.format != from {
			best[current.format] = current.plan
		}
		if len(current.plan.steps) >= maxSteps || len(current.plan.steps) > 0 && current.plan.steps[len(current.plan.steps)-1].Final {
			continue
		}
		for _, step := range g[current.format] {
			if done[step.To] || step.To == from {
				continue
			}
			next := plan{
				steps:    append(append([]Step(nil), current.plan.steps...), step),
				cost:     current.plan.cost + step.Cost,
				fidelity: worse(current.plan.fidelity, step.Fidelity),
			}
			heap.Push(q, &node{format: step.To, plan: next})
		}
	}
	for id := range best {
		if isVirtual(id) {
			delete(best, id)
		}
	}
	return best
}

// Target is a format a file can be converted to.
type Target struct {
	Format
	Fidelity Fidelity `json:"fidelity"`
	// Engine names the tool that does the main work ("built-in",
	// "libreoffice", "poppler", "ffmpeg").
	Engine string `json:"engine"`
	// Archive is set when the result is a ZIP of several files (each page
	// of a PDF as a picture).
	Archive bool `json:"archive,omitempty"`
}

func targetsFrom(routes map[string]plan) []Target {
	var out []Target
	for id, p := range routes {
		f, ok := byID[id]
		if !ok {
			continue
		}
		engine := "built-in"
		for _, step := range p.steps {
			if step.Engine != "built-in" {
				engine = step.Engine
			}
		}
		out = append(out, Target{Format: f, Fidelity: p.fidelity, Engine: engine, Archive: p.steps[len(p.steps)-1].Final})
	}
	order := map[string]int{}
	for i, f := range formats {
		order[f.ID] = i
	}
	sort.Slice(out, func(i, j int) bool { return order[out[i].ID] < order[out[j].ID] })
	return out
}
