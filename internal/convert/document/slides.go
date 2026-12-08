package document

import (
	"sort"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// Presentations are read as documents: each slide starts a page with its
// title as a heading, followed by its text, tables and pictures. Layout,
// backgrounds and animations are not kept.

// ReadPPTX reads a PowerPoint presentation.
func ReadPPTX(data []byte) (*Document, error) {
	pkg, err := container.Open(data)
	if err != nil {
		return nil, ErrInvalid
	}
	part := mainPart(pkg, "officeDocument", "ppt/presentation.xml")
	presentation, err := pkg.Read(part)
	if err != nil {
		return nil, ErrInvalid
	}
	root, err := xmltree.Parse(presentation)
	if err != nil {
		return nil, ErrInvalid
	}
	rels := readRelationships(pkg, part)
	b := &Builder{}
	b.Doc.Title = coreTitle(pkg)
	b.Doc.Landscape = true
	if size := root.Child("sldSz"); size != nil {
		cx, _ := strconv.Atoi(size.Attr("cx"))
		cy, _ := strconv.Atoi(size.Attr("cy"))
		b.Doc.Landscape = cx >= cy
	}
	for i, id := range root.Path("sldIdLst").All("sldId") {
		rel, ok := rels[id.AttrNS("relationships", "id")]
		if !ok {
			continue
		}
		slide, err := pkg.Read(rel.target)
		if err != nil {
			continue
		}
		tree, err := xmltree.Parse(slide)
		if err != nil {
			continue
		}
		if i > 0 {
			b.Add(Block{Kind: PageBreak})
		}
		r := &pptxSlide{pkg: pkg, rels: readRelationships(pkg, rel.target), b: b}
		r.shapes(tree.Path("cSld", "spTree"), 0)
		if b.Err() != nil {
			break
		}
	}
	return &b.Doc, b.Err()
}

type pptxSlide struct {
	pkg  *container.Reader
	rels map[string]relationship
	b    *Builder
}

// shapes reads a slide's shapes from top to bottom, then left to right, so
// that text comes out in reading order.
func (s *pptxSlide) shapes(tree *xmltree.Node, depth int) {
	if tree == nil || depth > 16 {
		return
	}
	type placed struct {
		node *xmltree.Node
		x, y int
	}
	var items []placed
	for _, n := range tree.Children {
		switch n.Name {
		case "sp", "pic", "graphicFrame", "grpSp":
			x, y := 0, 0
			if off := n.Find("off"); len(off) > 0 {
				x, _ = strconv.Atoi(off[0].Attr("x"))
				y, _ = strconv.Atoi(off[0].Attr("y"))
			}
			items = append(items, placed{n, x, y})
		}
	}
	sort.SliceStable(items, func(i, j int) bool {
		if abs(items[i].y-items[j].y) > 200000 {
			return items[i].y < items[j].y
		}
		return items[i].x < items[j].x
	})
	// Titles first: a title placeholder is the slide's heading wherever it is.
	sort.SliceStable(items, func(i, j int) bool { return isTitle(items[i].node) && !isTitle(items[j].node) })
	for _, item := range items {
		n := item.node
		switch n.Name {
		case "sp":
			body := n.Child("txBody")
			if body == nil {
				continue
			}
			title := isTitle(n)
			for _, p := range body.All("p") {
				runs := TrimRuns(drawingRuns(p, s.rels))
				if len(runs) == 0 {
					continue
				}
				block := Block{Kind: Paragraph, Runs: runs}
				if title {
					block.Kind, block.Level = Heading, 2
				} else if ppr := p.Child("pPr"); ppr != nil && ppr.Child("buNone") == nil {
					level, _ := strconv.Atoi(ppr.Attr("lvl"))
					if ppr.Child("buChar") != nil || ppr.Child("buAutoNum") != nil || level > 0 {
						block.Kind, block.Level = ListItem, min(level, 8)
					}
				}
				s.b.Add(block)
			}
		case "pic":
			for _, blip := range n.Find("blip") {
				if rel, ok := s.rels[blip.AttrNS("relationships", "embed")]; ok && rel.mode != "External" {
					if data, err := s.pkg.Read(rel.target); err == nil {
						if mime := SniffImageMIME(data); mime != "" {
							s.b.Add(Block{Kind: Image, Image: &Picture{Data: data, MIME: mime}})
						}
					}
				}
			}
		case "graphicFrame":
			if tbl := n.Find("tbl"); len(tbl) > 0 {
				table := &TableData{}
				for _, tr := range tbl[0].All("tr") {
					var row []Cell
					for _, tc := range tr.All("tc") {
						var runs []Run
						for i, p := range tc.Find("p") {
							if i > 0 && len(runs) > 0 {
								runs = append(runs, Run{Text: "\n"})
							}
							runs = append(runs, drawingRuns(p, s.rels)...)
						}
						runs = TrimRuns(runs)
						row = append(row, Cell{Runs: runs, Numeric: LooksNumeric(RunsText(runs))})
					}
					table.Rows = append(table.Rows, row)
				}
				if len(table.Rows) > 0 {
					if tblPr := tbl[0].Child("tblPr"); tblPr != nil && tblPr.Attr("firstRow") == "1" {
						table.HeaderRows = 1
					}
					s.b.Add(Block{Kind: Table, Table: table})
				}
			}
		case "grpSp":
			s.shapes(n, depth+1)
		}
	}
}

func abs(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

func isTitle(n *xmltree.Node) bool {
	for _, ph := range n.Find("ph") {
		switch ph.Attr("type") {
		case "title", "ctrTitle":
			return true
		}
	}
	return false
}

// drawingRuns reads the runs of a DrawingML paragraph (a:p).
func drawingRuns(p *xmltree.Node, rels map[string]relationship) []Run {
	var runs []Run
	for _, n := range p.Children {
		switch n.Name {
		case "r", "fld":
			style := Style{}
			if rpr := n.Child("rPr"); rpr != nil {
				style.Bold = rpr.Attr("b") == "1" || rpr.Attr("b") == "true"
				style.Italic = rpr.Attr("i") == "1" || rpr.Attr("i") == "true"
				style.Underline = rpr.Attr("u") != "" && rpr.Attr("u") != "none"
				style.Strike = rpr.Attr("strike") != "" && rpr.Attr("strike") != "noStrike"
				if link := rpr.Child("hlinkClick"); link != nil {
					if rel, ok := rels[link.AttrNS("relationships", "id")]; ok && rel.mode == "External" {
						style.Link = rel.target
					}
				}
			}
			runs = append(runs, Run{Text: n.Child("t").InnerText(), Style: style})
		case "br":
			runs = append(runs, Run{Text: "\n"})
		}
	}
	return runs
}

// ReadODP reads an OpenDocument presentation.
func ReadODP(data []byte) (*Document, error) {
	pkg, err := container.Open(data)
	if err != nil {
		return nil, ErrInvalid
	}
	content, err := pkg.Read("content.xml")
	if err != nil {
		return nil, ErrInvalid
	}
	root, err := xmltree.Parse(content)
	if err != nil {
		return nil, ErrInvalid
	}
	b := &Builder{}
	b.Doc.Title = odfTitle(pkg)
	b.Doc.Landscape = true
	r := newODFReader(pkg, b)
	r.readStyles(root.Child("automatic-styles"))
	for i, page := range root.Path("body", "presentation").All("page") {
		if i > 0 {
			b.Add(Block{Kind: PageBreak})
		}
		frames := page.All("frame")
		sort.SliceStable(frames, func(i, j int) bool {
			return frames[i].Attr("class") == "title" && frames[j].Attr("class") != "title"
		})
		for _, frame := range frames {
			if frame.Attr("class") == "title" {
				text := strings.TrimSpace(frame.InnerText())
				if text != "" {
					b.Add(Block{Kind: Heading, Level: 2, Runs: Plain(text)})
				}
				continue
			}
			r.frame(frame)
		}
		if b.Err() != nil {
			break
		}
	}
	return &b.Doc, b.Err()
}
