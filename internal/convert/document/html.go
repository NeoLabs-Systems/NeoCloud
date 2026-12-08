package document

import (
	"bytes"
	"encoding/base64"
	"html"
	"strconv"
	"strings"

	nethtml "golang.org/x/net/html"
	"golang.org/x/net/html/atom"
)

// HTMLOptions adjust how HTML is read.
type HTMLOptions struct {
	// Resolve returns the bytes of a picture the page refers to (an e-book's
	// own files). Pictures given as data: addresses are always read; other
	// addresses are never fetched.
	Resolve func(src string) []byte
}

// ReadHTML reads an HTML page.
func ReadHTML(data []byte) (*Document, error) { return ReadHTMLWith(data, HTMLOptions{}) }

// ReadHTMLWith reads an HTML page with options.
func ReadHTMLWith(data []byte, options HTMLOptions) (*Document, error) {
	b := &Builder{}
	if err := AppendHTML(b, data, options); err != nil {
		return nil, err
	}
	return &b.Doc, b.Err()
}

// AppendHTML reads an HTML page into a builder (an e-book reads each of its
// chapters into one document).
func AppendHTML(b *Builder, data []byte, options HTMLOptions) error {
	root, err := nethtml.Parse(bytes.NewReader([]byte(DecodeText(data))))
	if err != nil {
		return ErrInvalid
	}
	r := &htmlReader{b: b, options: options}
	if b.Doc.Title == "" {
		if title := findElement(root, atom.Title); title != nil {
			b.Doc.Title = strings.TrimSpace(textOf(title))
		}
	}
	body := findElement(root, atom.Body)
	if body == nil {
		body = root
	}
	r.walk(body, Style{}, 0)
	r.flush()
	return nil
}

func findElement(n *nethtml.Node, a atom.Atom) *nethtml.Node {
	if n.Type == nethtml.ElementNode && n.DataAtom == a {
		return n
	}
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		if found := findElement(c, a); found != nil {
			return found
		}
	}
	return nil
}

func textOf(n *nethtml.Node) string {
	var b strings.Builder
	var walk func(*nethtml.Node)
	walk = func(x *nethtml.Node) {
		if x.Type == nethtml.TextNode {
			b.WriteString(x.Data)
		}
		for c := x.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(n)
	return b.String()
}

func attr(n *nethtml.Node, name string) string {
	for _, a := range n.Attr {
		if strings.EqualFold(a.Key, name) {
			return a.Val
		}
	}
	return ""
}

type listState struct {
	ordered bool
	next    int
}

type htmlReader struct {
	b       *Builder
	options HTMLOptions
	runs    []Run
	// pending is the kind of block the collected runs become.
	pending Block
	lists   []listState
}

func (r *htmlReader) flush() {
	runs := TrimRuns(collapseSpace(r.runs, r.pending.Kind == Code))
	if len(runs) > 0 {
		block := r.pending
		block.Runs = runs
		r.b.Add(block)
	}
	r.runs = nil
	r.pending = Block{Kind: Paragraph}
}

// collapseSpace folds white space as browsers do, except in code.
func collapseSpace(runs []Run, keep bool) []Run {
	if keep {
		return runs
	}
	out := make([]Run, 0, len(runs))
	space := true
	for _, run := range runs {
		if run.Text == "\n" {
			out = append(out, run)
			space = true
			continue
		}
		if run.Style.Code && strings.Contains(run.Text, "\n") {
			out = append(out, run)
			space = false
			continue
		}
		var b strings.Builder
		for _, c := range run.Text {
			if c == ' ' || c == '\n' || c == '\t' || c == '\r' || c == '\f' {
				if !space {
					b.WriteByte(' ')
				}
				space = true
				continue
			}
			b.WriteRune(c)
			space = false
		}
		if b.Len() > 0 {
			run.Text = b.String()
			out = append(out, run)
		}
	}
	return out
}

func blockStyle(n *nethtml.Node) (style string) { return strings.ToLower(attr(n, "style")) }

func pageBreakAfter(n *nethtml.Node) bool {
	s := strings.ReplaceAll(blockStyle(n), " ", "")
	return strings.Contains(s, "page-break-after:always") || strings.Contains(s, "break-after:page")
}

func pageBreakBefore(n *nethtml.Node) bool {
	s := strings.ReplaceAll(blockStyle(n), " ", "")
	return strings.Contains(s, "page-break-before:always") || strings.Contains(s, "break-before:page")
}

func alignOf(n *nethtml.Node) Align {
	s := strings.ReplaceAll(blockStyle(n), " ", "") + " " + strings.ToLower(attr(n, "align"))
	switch {
	case strings.Contains(s, "text-align:center") || strings.HasSuffix(s, " center"):
		return AlignCenter
	case strings.Contains(s, "text-align:right") || strings.HasSuffix(s, " right"):
		return AlignEnd
	case strings.Contains(s, "text-align:justify") || strings.HasSuffix(s, " justify"):
		return AlignJustify
	}
	return AlignStart
}

func inlineStyle(n *nethtml.Node, style Style) Style {
	switch n.DataAtom {
	case atom.B, atom.Strong:
		style.Bold = true
	case atom.I, atom.Em, atom.Cite, atom.Var, atom.Dfn:
		style.Italic = true
	case atom.U, atom.Ins:
		style.Underline = true
	case atom.S, atom.Del, atom.Strike:
		style.Strike = true
	case atom.Code, atom.Kbd, atom.Samp, atom.Tt:
		style.Code = true
	case atom.A:
		if href := attr(n, "href"); href != "" && !strings.HasPrefix(strings.ToLower(strings.TrimSpace(href)), "javascript:") {
			style.Link = href
		}
	}
	css := strings.ReplaceAll(blockStyle(n), " ", "")
	if strings.Contains(css, "font-weight:bold") || strings.Contains(css, "font-weight:700") || strings.Contains(css, "font-weight:600") {
		style.Bold = true
	}
	if strings.Contains(css, "font-style:italic") {
		style.Italic = true
	}
	if strings.Contains(css, "text-decoration:underline") {
		style.Underline = true
	}
	if strings.Contains(css, "line-through") {
		style.Strike = true
	}
	return style
}

func (r *htmlReader) walk(n *nethtml.Node, style Style, depth int) {
	if depth > MaxDepth || r.b.Err() != nil {
		return
	}
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		switch c.Type {
		case nethtml.TextNode:
			r.runs = append(r.runs, Run{Text: c.Data, Style: style})
		case nethtml.ElementNode:
			r.element(c, style, depth+1)
		}
	}
}

func (r *htmlReader) element(n *nethtml.Node, style Style, depth int) {
	if pageBreakBefore(n) {
		r.flush()
		r.b.Add(Block{Kind: PageBreak})
	}
	switch n.DataAtom {
	case atom.Script, atom.Style, atom.Head, atom.Noscript, atom.Template, atom.Svg, atom.Iframe, atom.Object, atom.Button, atom.Select, atom.Input, atom.Textarea, atom.Nav:
		// Scripts, forms and navigation (an e-book's table of contents) are
		// not part of the text.
		return
	case atom.Br:
		r.runs = append(r.runs, Run{Text: "\n"})
	case atom.Hr:
		r.flush()
		r.b.Add(Block{Kind: Rule})
	case atom.H1, atom.H2, atom.H3, atom.H4, atom.H5, atom.H6:
		r.flush()
		r.pending = Block{Kind: Heading, Level: int(n.Data[1] - '0'), Align: alignOf(n)}
		r.walk(n, style, depth)
		r.flush()
	case atom.P, atom.Div, atom.Section, atom.Article, atom.Header, atom.Footer, atom.Main, atom.Aside, atom.Address, atom.Figure, atom.Figcaption, atom.Dt, atom.Dd, atom.Dl, atom.Center, atom.Details, atom.Summary, atom.Caption:
		r.flush()
		r.pending = Block{Kind: Paragraph, Align: alignOf(n)}
		if n.DataAtom == atom.Center {
			r.pending.Align = AlignCenter
		}
		inner := style
		if n.DataAtom == atom.Dt || n.DataAtom == atom.Summary {
			inner.Bold = true
		}
		r.walk(n, inner, depth)
		r.flush()
	case atom.Blockquote:
		r.flush()
		r.pending = Block{Kind: Quote}
		r.walk(n, style, depth)
		r.pending.Kind = Quote
		r.flush()
	case atom.Pre:
		r.flush()
		r.pending = Block{Kind: Code}
		code := style
		code.Code = true
		r.runs = append(r.runs, Plain(strings.TrimSuffix(strings.TrimPrefix(textOf(n), "\n"), "\n"))...)
		for i := range r.runs {
			r.runs[i].Style = code
		}
		r.flush()
	case atom.Ul, atom.Ol, atom.Menu:
		r.flush()
		start := 1
		if s, err := strconv.Atoi(attr(n, "start")); err == nil && s > 0 && s < 1e9 {
			start = s
		}
		r.lists = append(r.lists, listState{ordered: n.DataAtom == atom.Ol, next: start})
		r.walk(n, style, depth)
		r.flush()
		r.lists = r.lists[:len(r.lists)-1]
	case atom.Li:
		r.flush()
		item := Block{Kind: ListItem}
		if len(r.lists) > 0 {
			list := &r.lists[len(r.lists)-1]
			item.Level = min(len(r.lists)-1, 8)
			if list.ordered {
				if v, err := strconv.Atoi(attr(n, "value")); err == nil && v > 0 && v < 1e9 {
					list.next = v
				}
				item.Number = list.next
				list.next++
			}
		}
		r.pending = item
		r.walk(n, style, depth)
		if r.pending.Kind == ListItem || len(r.runs) > 0 {
			r.pending = item
		}
		r.flush()
	case atom.Table:
		r.flush()
		if table := r.table(n, depth); table != nil {
			r.b.Add(Block{Kind: Table, Table: table})
		}
	case atom.Img:
		if picture := r.picture(n); picture != nil {
			r.flush()
			r.b.Add(Block{Kind: Image, Image: picture})
		} else if alt := attr(n, "alt"); alt != "" {
			r.runs = append(r.runs, Run{Text: alt, Style: style})
		}
	default:
		r.walk(n, inlineStyle(n, style), depth)
	}
	if pageBreakAfter(n) {
		r.flush()
		r.b.Add(Block{Kind: PageBreak})
	}
}

func (r *htmlReader) picture(n *nethtml.Node) *Picture {
	src := strings.TrimSpace(attr(n, "src"))
	var data []byte
	switch {
	case strings.HasPrefix(src, "data:"):
		if comma := strings.IndexByte(src, ','); comma > 0 && strings.Contains(src[:comma], ";base64") {
			data, _ = base64.StdEncoding.DecodeString(src[comma+1:])
		}
	case r.options.Resolve != nil && src != "":
		data = r.options.Resolve(src)
	}
	mime := SniffImageMIME(data)
	if mime == "" {
		return nil
	}
	picture := &Picture{Data: data, MIME: mime, Alt: attr(n, "alt")}
	if w, err := strconv.ParseFloat(strings.TrimSuffix(attr(n, "width"), "px"), 64); err == nil && w > 0 {
		picture.Width = w * 0.75
	}
	if h, err := strconv.ParseFloat(strings.TrimSuffix(attr(n, "height"), "px"), 64); err == nil && h > 0 {
		picture.Height = h * 0.75
	}
	return picture
}

// table reads rows of a table; nested tables become text of their cell.
func (r *htmlReader) table(n *nethtml.Node, depth int) *TableData {
	table := &TableData{}
	var rows func(*nethtml.Node, bool)
	rows = func(x *nethtml.Node, head bool) {
		for c := x.FirstChild; c != nil; c = c.NextSibling {
			if c.Type != nethtml.ElementNode {
				continue
			}
			switch c.DataAtom {
			case atom.Thead:
				rows(c, true)
			case atom.Tbody, atom.Tfoot:
				rows(c, false)
			case atom.Tr:
				var row []Cell
				header := head
				for cell := c.FirstChild; cell != nil; cell = cell.NextSibling {
					if cell.Type != nethtml.ElementNode || cell.DataAtom != atom.Td && cell.DataAtom != atom.Th {
						continue
					}
					sub := &htmlReader{b: &Builder{}, options: r.options}
					sub.walk(cell, Style{}, depth+1)
					sub.flush()
					var runs []Run
					for i, block := range sub.b.Doc.Blocks {
						if i > 0 {
							runs = append(runs, Run{Text: "\n"})
						}
						if block.Kind == Table {
							runs = append(runs, Plain(textTable(block.Table))...)
							continue
						}
						runs = append(runs, block.Runs...)
					}
					text := RunsText(runs)
					row = append(row, Cell{Runs: Normalize(runs), Numeric: LooksNumeric(text)})
					span, _ := strconv.Atoi(attr(cell, "colspan"))
					for s := 1; s < min(span, 64); s++ {
						row = append(row, Cell{})
					}
					if cell.DataAtom != atom.Th {
						header = false
					}
				}
				if len(row) > 0 {
					table.Rows = append(table.Rows, row)
					if header && len(table.Rows) == table.HeaderRows+1 {
						table.HeaderRows++
					}
				}
			}
		}
	}
	rows(n, false)
	if len(table.Rows) == 0 {
		return nil
	}
	return table
}

// HTMLOutput adjusts how HTML is written.
type HTMLOutput struct {
	// XHTML writes well-formed XML (for e-books).
	XHTML bool
	// Picture returns the address to use for a picture; by default it is
	// embedded as a data: address.
	Picture func(index int, picture *Picture) string
	// NoPageBreaks drops page breaks (each e-book chapter is a page).
	NoPageBreaks bool
}

const htmlCSS = `body{font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,"Noto Sans",Helvetica,Arial,sans-serif;line-height:1.55;color:#1d1f1a;max-width:52rem;margin:2rem auto;padding:0 1.25rem}
h1,h2,h3,h4,h5,h6{line-height:1.25;margin:1.4em 0 .5em}
table{border-collapse:collapse;margin:1em 0}th,td{border:1px solid #c9cbc4;padding:.35em .6em;vertical-align:top}th{background:#f1f2ee;text-align:left}td.num{text-align:right}
pre{background:#f4f5f1;padding:.8em 1em;border-radius:6px;overflow:auto}code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-size:.92em}
blockquote{border-left:3px solid #c9cbc4;margin:1em 0;padding:.1em 1em;color:#55584f}img{max-width:100%;height:auto}hr{border:0;border-top:1px solid #c9cbc4}
.page-break{break-after:page;page-break-after:always}`

// WriteHTML writes the document as a stand-alone HTML page.
func WriteHTML(doc *Document) []byte { return WriteHTMLWith(doc, HTMLOutput{}) }

// WriteHTMLWith writes the document as HTML with options.
func WriteHTMLWith(doc *Document, options HTMLOutput) []byte {
	var out strings.Builder
	title := doc.Title
	if title == "" {
		title = "Document"
	}
	if options.XHTML {
		out.WriteString(`<?xml version="1.0" encoding="UTF-8"?>` + "\n<!DOCTYPE html>\n" + `<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">` + "\n<head>\n<meta charset=\"utf-8\"/>\n")
	} else {
		out.WriteString("<!DOCTYPE html>\n<html>\n<head>\n<meta charset=\"utf-8\">\n<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n")
	}
	out.WriteString("<title>" + html.EscapeString(title) + "</title>\n<style>" + htmlCSS + "</style>\n</head>\n<body>\n")
	WriteHTMLBody(&out, doc.Blocks, options)
	out.WriteString("</body>\n</html>\n")
	return []byte(out.String())
}

// WriteHTMLBody writes blocks as HTML elements.
func WriteHTMLBody(out *strings.Builder, blocks []Block, options HTMLOutput) {
	type open struct {
		ordered bool
	}
	var lists []open
	closeLists := func(level int) {
		for len(lists) > level {
			if lists[len(lists)-1].ordered {
				out.WriteString("</li></ol>\n")
			} else {
				out.WriteString("</li></ul>\n")
			}
			lists = lists[:len(lists)-1]
		}
	}
	br := "<br>"
	if options.XHTML {
		br = "<br/>"
	}
	pictures := 0
	for _, block := range blocks {
		if block.Kind != ListItem {
			closeLists(0)
		}
		align := ""
		switch block.Align {
		case AlignCenter:
			align = ` style="text-align:center"`
		case AlignEnd:
			align = ` style="text-align:right"`
		case AlignJustify:
			align = ` style="text-align:justify"`
		}
		switch block.Kind {
		case Heading:
			level := strconv.Itoa(min(max(block.Level, 1), 6))
			out.WriteString("<h" + level + align + ">" + htmlRuns(block.Runs, br) + "</h" + level + ">\n")
		case ListItem:
			level := block.Level + 1
			ordered := block.Number > 0
			closeLists(level)
			if len(lists) == level {
				if lists[level-1].ordered != ordered {
					closeLists(level - 1)
				} else {
					out.WriteString("</li>\n")
				}
			}
			for len(lists) < level {
				numbered := ordered && len(lists) == level-1
				tag := "<ul>"
				if numbered {
					tag = "<ol>"
					if block.Number > 1 {
						tag = `<ol start="` + strconv.Itoa(block.Number) + `">`
					}
				}
				out.WriteString(tag + "\n")
				if len(lists) < level-1 {
					// A skipped level gets an item of its own to hold the next.
					out.WriteString("<li>")
				}
				lists = append(lists, open{ordered: numbered})
			}
			out.WriteString("<li>" + htmlRuns(block.Runs, br))
		case Code:
			out.WriteString("<pre><code>" + html.EscapeString(block.Text()) + "</code></pre>\n")
		case Quote:
			out.WriteString("<blockquote><p>" + htmlRuns(block.Runs, br) + "</p></blockquote>\n")
		case Rule:
			if options.XHTML {
				out.WriteString("<hr/>\n")
			} else {
				out.WriteString("<hr>\n")
			}
		case PageBreak:
			if !options.NoPageBreaks {
				out.WriteString(`<div class="page-break"></div>` + "\n")
			}
		case Table:
			out.WriteString(htmlTable(block.Table, br))
		case Image:
			if block.Image == nil {
				continue
			}
			pictures++
			src := ""
			if options.Picture != nil {
				src = options.Picture(pictures, block.Image)
			} else {
				src = "data:" + block.Image.MIME + ";base64," + base64.StdEncoding.EncodeToString(block.Image.Data)
			}
			size := ""
			if block.Image.Width > 0 {
				size = ` width="` + strconv.Itoa(int(block.Image.Width/0.75)) + `"`
			}
			end := ">"
			if options.XHTML {
				end = "/>"
			}
			out.WriteString(`<p><img src="` + html.EscapeString(src) + `" alt="` + html.EscapeString(block.Image.Alt) + `"` + size + end + "</p>\n")
		default:
			if len(block.Runs) == 0 {
				out.WriteString("<p>" + br + "</p>\n")
				continue
			}
			out.WriteString("<p" + align + ">" + htmlRuns(block.Runs, br) + "</p>\n")
		}
	}
	closeLists(0)
}

func htmlTable(t *TableData, br string) string {
	if t == nil {
		return ""
	}
	var out strings.Builder
	out.WriteString("<table>\n")
	for r, row := range t.Rows {
		if r == 0 && t.HeaderRows > 0 {
			out.WriteString("<thead>\n")
		}
		if r == t.HeaderRows {
			if r > 0 {
				out.WriteString("</thead>\n")
			}
			out.WriteString("<tbody>\n")
		}
		out.WriteString("<tr>")
		tag := "td"
		if r < t.HeaderRows {
			tag = "th"
		}
		for _, cell := range row {
			class := ""
			if cell.Numeric && tag == "td" {
				class = ` class="num"`
			}
			out.WriteString("<" + tag + class + ">" + htmlRuns(cell.Runs, br) + "</" + tag + ">")
		}
		out.WriteString("</tr>\n")
	}
	if len(t.Rows) > t.HeaderRows {
		out.WriteString("</tbody>\n")
	} else if t.HeaderRows > 0 {
		out.WriteString("</thead>\n")
	}
	out.WriteString("</table>\n")
	return out.String()
}

func htmlRuns(runs []Run, br string) string {
	var out strings.Builder
	for _, r := range runs {
		if r.Text == "\n" {
			out.WriteString(br)
			continue
		}
		text := html.EscapeString(r.Text)
		s := r.Style
		if s.Code {
			text = "<code>" + text + "</code>"
		}
		if s.Strike {
			text = "<s>" + text + "</s>"
		}
		if s.Underline {
			text = "<u>" + text + "</u>"
		}
		if s.Italic {
			text = "<em>" + text + "</em>"
		}
		if s.Bold {
			text = "<strong>" + text + "</strong>"
		}
		if s.Link != "" {
			text = `<a href="` + html.EscapeString(s.Link) + `">` + text + "</a>"
		}
		out.WriteString(text)
	}
	return out.String()
}
