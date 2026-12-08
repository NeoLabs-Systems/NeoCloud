package document

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// OpenDocument text (.odt), also the text of OpenDocument presentations.

type odfStyle struct {
	parent, display string
	text            Style
	align           Align
	breakBefore     bool
	breakAfter      bool
	heading         int
}

type odfReader struct {
	pkg        *container.Reader
	styles     map[string]*odfStyle
	listStyles map[string]map[int]bool // list style → level → numbered
	b          *Builder
}

func newODFReader(pkg *container.Reader, b *Builder) *odfReader {
	r := &odfReader{pkg: pkg, styles: map[string]*odfStyle{}, listStyles: map[string]map[int]bool{}, b: b}
	if data, err := pkg.Read("styles.xml"); err == nil {
		if root, err := xmltree.Parse(data); err == nil {
			r.readStyles(root.Child("styles"))
			r.readStyles(root.Child("automatic-styles"))
		}
	}
	return r
}

func (r *odfReader) readStyles(parent *xmltree.Node) {
	if parent == nil {
		return
	}
	for _, n := range parent.Children {
		switch n.Name {
		case "style":
			s := &odfStyle{parent: n.Attr("parent-style-name"), display: n.Attr("display-name")}
			if level, err := strconv.Atoi(n.Attr("default-outline-level")); err == nil {
				s.heading = level
			}
			if t := n.Child("text-properties"); t != nil {
				w := t.Attr("font-weight")
				s.text.Bold = w == "bold" || w == "600" || w == "700" || w == "800" || w == "900"
				s.text.Italic = t.Attr("font-style") == "italic" || t.Attr("font-style") == "oblique"
				s.text.Underline = t.Attr("text-underline-style") != "" && t.Attr("text-underline-style") != "none"
				s.text.Strike = t.Attr("text-line-through-style") != "" && t.Attr("text-line-through-style") != "none"
				s.text.Code = isMonospace(t.Attr("font-name")) || isMonospace(t.Attr("font-family"))
			}
			if p := n.Child("paragraph-properties"); p != nil {
				switch p.Attr("text-align") {
				case "center":
					s.align = AlignCenter
				case "end", "right":
					s.align = AlignEnd
				case "justify":
					s.align = AlignJustify
				}
				s.breakBefore = p.Attr("break-before") == "page"
				s.breakAfter = p.Attr("break-after") == "page"
			}
			r.styles[n.Attr("name")] = s
		case "list-style":
			levels := map[int]bool{}
			for _, level := range n.Children {
				l, _ := strconv.Atoi(level.Attr("level"))
				levels[l] = level.Name == "list-level-style-number" && level.Attr("num-format") != ""
			}
			r.listStyles[n.Attr("name")] = levels
		}
	}
}

// resolve follows a style's parents: text styles add up, the nearest
// paragraph settings win.
func (r *odfReader) resolve(name string) odfStyle {
	var out odfStyle
	for depth := 0; name != "" && depth < 16; depth++ {
		s, ok := r.styles[name]
		if !ok {
			break
		}
		out.text.Bold = out.text.Bold || s.text.Bold
		out.text.Italic = out.text.Italic || s.text.Italic
		out.text.Underline = out.text.Underline || s.text.Underline
		out.text.Strike = out.text.Strike || s.text.Strike
		out.text.Code = out.text.Code || s.text.Code
		if out.align == AlignStart {
			out.align = s.align
		}
		out.breakBefore = out.breakBefore || s.breakBefore && depth == 0
		out.breakAfter = out.breakAfter || s.breakAfter && depth == 0
		if out.heading == 0 {
			out.heading = s.heading
			display := strings.ToLower(strings.ReplaceAll(s.display+" "+name, "_20_", " "))
			if out.heading == 0 && (strings.HasPrefix(display, "title") || strings.Contains(display, " title")) {
				out.heading = 1
			}
		}
		name = s.parent
	}
	return out
}

// ReadODT reads an OpenDocument text.
func ReadODT(data []byte) (*Document, error) {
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
	r := newODFReader(pkg, &Builder{})
	r.readStyles(root.Child("automatic-styles"))
	r.b.Doc.Title = odfTitle(pkg)
	r.blocks(root.Path("body", "text"), nil, 0)
	return &r.b.Doc, r.b.Err()
}

func odfTitle(pkg *container.Reader) string {
	data, err := pkg.Read("meta.xml")
	if err != nil {
		return ""
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return ""
	}
	return strings.TrimSpace(root.Path("meta", "title").InnerText())
}

type odfList struct {
	style string
	level int
	next  []int
}

func (r *odfReader) blocks(parent *xmltree.Node, list *odfList, depth int) {
	if parent == nil || depth > MaxDepth {
		return
	}
	// Only an item's first paragraph carries its bullet or number.
	itemUsed := false
	for _, n := range parent.Children {
		if r.b.Err() != nil {
			return
		}
		switch n.Name {
		case "h":
			level, _ := strconv.Atoi(n.Attr("outline-level"))
			r.paragraph(n, Block{Kind: Heading, Level: min(max(level, 1), 6)})
		case "p":
			block := Block{Kind: Paragraph}
			if list != nil && !itemUsed {
				itemUsed = true
				block = Block{Kind: ListItem, Level: min(list.level, 8)}
				if r.listStyles[list.style][list.level+1] {
					for len(list.next) <= list.level {
						list.next = append(list.next, 1)
					}
					block.Number = list.next[list.level]
				}
			}
			r.paragraph(n, block)
		case "list":
			style := n.Attr("style-name")
			next := &odfList{style: style}
			if list != nil {
				next = &odfList{style: list.style, level: list.level + 1, next: list.next}
				if style != "" {
					next.style = style
				}
			}
			for _, item := range n.Children {
				if item.Name != "list-item" && item.Name != "list-header" {
					continue
				}
				r.blocks(item, next, depth+1)
				if r.listStyles[next.style][next.level+1] {
					for len(next.next) <= next.level {
						next.next = append(next.next, 1)
					}
					next.next[next.level]++
				}
			}
		case "table":
			if table := r.table(n, depth); table != nil {
				r.b.Add(Block{Kind: Table, Table: table})
			}
		case "section", "index-body", "table-of-content", "illustration-index", "alphabetical-index", "bibliography", "change", "inserted":
			r.blocks(n, list, depth+1)
		case "frame":
			r.frame(n)
		}
	}
}

func (r *odfReader) paragraph(n *xmltree.Node, block Block) {
	style := r.resolve(n.Attr("style-name"))
	if block.Kind == Paragraph && style.heading > 0 {
		block.Kind, block.Level = Heading, min(style.heading, 6)
	}
	block.Align = style.align
	if style.breakBefore {
		r.b.Add(Block{Kind: PageBreak})
	}
	var frames []*xmltree.Node
	block.Runs = TrimRuns(r.runs(n, style.text, &frames, 0))
	if style.text.Code {
		block.Kind = Code
	}
	if len(block.Runs) > 0 || len(frames) == 0 {
		r.b.Add(block)
	}
	for _, frame := range frames {
		r.frame(frame)
	}
	if style.breakAfter {
		r.b.Add(Block{Kind: PageBreak})
	}
}

func (r *odfReader) runs(parent *xmltree.Node, style Style, frames *[]*xmltree.Node, depth int) []Run {
	if depth > 16 {
		return nil
	}
	var runs []Run
	for _, n := range parent.Children {
		if n.IsText() {
			// Runs of spaces are written as text:s; plain white space folds.
			runs = append(runs, Run{Text: strings.Join(strings.FieldsFunc(n.Text, func(c rune) bool { return c == '\n' || c == '\r' }), ""), Style: style})
			continue
		}
		switch n.Name {
		case "span":
			inner := style
			s := r.resolve(n.Attr("style-name")).text
			inner.Bold, inner.Italic = inner.Bold || s.Bold, inner.Italic || s.Italic
			inner.Underline, inner.Strike, inner.Code = inner.Underline || s.Underline, inner.Strike || s.Strike, inner.Code || s.Code
			runs = append(runs, r.runs(n, inner, frames, depth+1)...)
		case "a":
			linked := style
			linked.Link = n.Attr("href")
			runs = append(runs, r.runs(n, linked, frames, depth+1)...)
		case "s":
			count, err := strconv.Atoi(n.Attr("c"))
			if err != nil || count < 1 {
				count = 1
			}
			runs = append(runs, Run{Text: strings.Repeat(" ", min(count, 200)), Style: style})
		case "tab":
			runs = append(runs, Run{Text: "\t", Style: style})
		case "line-break":
			runs = append(runs, Run{Text: "\n"})
		case "frame":
			*frames = append(*frames, n)
		case "note", "annotation", "bookmark", "bookmark-start", "bookmark-end", "soft-page-break", "sequence-ref", "change-start", "change-end", "deletion":
		default:
			runs = append(runs, r.runs(n, style, frames, depth+1)...)
		}
	}
	return runs
}

func odfLength(value string) float64 {
	units := map[string]float64{"cm": 28.3465, "mm": 2.83465, "in": 72, "pt": 1, "pc": 12, "px": 0.75}
	for unit, factor := range units {
		if strings.HasSuffix(value, unit) {
			n, err := strconv.ParseFloat(strings.TrimSuffix(value, unit), 64)
			if err == nil && n > 0 {
				return n * factor
			}
		}
	}
	return 0
}

func (r *odfReader) frame(n *xmltree.Node) {
	image := n.Child("image")
	if image == nil {
		// Text boxes hold paragraphs.
		if box := n.Child("text-box"); box != nil {
			r.blocks(box, nil, 1)
		}
		return
	}
	href := image.Attr("href")
	if href == "" || strings.Contains(href, "://") {
		return
	}
	data, err := r.pkg.Read(href)
	if err != nil {
		return
	}
	mime := SniffImageMIME(data)
	if mime == "" {
		return
	}
	alt := strings.TrimSpace(n.Child("desc").InnerText() + n.Child("title").InnerText())
	r.b.Add(Block{Kind: Image, Image: &Picture{Data: data, MIME: mime, Width: odfLength(n.Attr("width")), Height: odfLength(n.Attr("height")), Alt: alt}})
}

func (r *odfReader) table(t *xmltree.Node, depth int) *TableData {
	table := &TableData{}
	var rows func(*xmltree.Node, bool)
	rows = func(parent *xmltree.Node, header bool) {
		for _, n := range parent.Children {
			switch n.Name {
			case "table-header-rows":
				rows(n, true)
			case "table-rows", "table-row-group":
				rows(n, header)
			case "table-row":
				repeat, _ := strconv.Atoi(n.Attr("number-rows-repeated"))
				var row []Cell
				for _, c := range n.Children {
					if c.Name != "table-cell" && c.Name != "covered-table-cell" {
						continue
					}
					sub := &odfReader{pkg: r.pkg, styles: r.styles, listStyles: r.listStyles, b: &Builder{}}
					sub.blocks(c, nil, depth+1)
					var runs []Run
					for i, block := range sub.b.Doc.Blocks {
						if i > 0 && len(runs) > 0 {
							runs = append(runs, Run{Text: "\n"})
						}
						runs = append(runs, block.Runs...)
					}
					cell := Cell{Runs: TrimRuns(runs), Numeric: c.Attr("value-type") == "float" || c.Attr("value-type") == "currency" || c.Attr("value-type") == "percentage"}
					columns, _ := strconv.Atoi(c.Attr("number-columns-repeated"))
					for i := 0; i < min(max(columns, 1), 64); i++ {
						row = append(row, cell)
					}
				}
				// Trailing empty cells of a repeated run are padding.
				for len(row) > 0 && len(row[len(row)-1].Runs) == 0 {
					row = row[:len(row)-1]
				}
				for i := 0; i < min(max(repeat, 1), 64); i++ {
					table.Rows = append(table.Rows, row)
					if header {
						table.HeaderRows++
					}
				}
			}
		}
	}
	rows(t, false)
	for len(table.Rows) > 0 && len(table.Rows[len(table.Rows)-1]) == 0 {
		table.Rows = table.Rows[:len(table.Rows)-1]
	}
	if len(table.Rows) == 0 {
		return nil
	}
	return table
}

// WriteODT writes the document as an OpenDocument text.
func WriteODT(doc *Document) ([]byte, error) {
	w := &odtWriter{spans: map[Style]string{}}
	var body strings.Builder
	for i := 0; i < len(doc.Blocks); i++ {
		block := doc.Blocks[i]
		if block.Kind == ListItem {
			end := i
			for end < len(doc.Blocks) && doc.Blocks[end].Kind == ListItem {
				end++
			}
			w.list(&body, doc.Blocks[i:end])
			i = end - 1
			continue
		}
		w.block(&body, block)
	}
	width, height, orientation := "21cm", "29.7cm", "portrait"
	if doc.Landscape {
		width, height, orientation = "29.7cm", "21cm", "landscape"
	}
	pkg := container.NewWriter()
	pkg.Store("mimetype", []byte("application/vnd.oasis.opendocument.text"))
	manifest := `<?xml version="1.0" encoding="UTF-8"?>
<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0" manifest:version="1.3"><manifest:file-entry manifest:full-path="/" manifest:version="1.3" manifest:media-type="application/vnd.oasis.opendocument.text"/><manifest:file-entry manifest:full-path="content.xml" manifest:media-type="text/xml"/><manifest:file-entry manifest:full-path="styles.xml" manifest:media-type="text/xml"/><manifest:file-entry manifest:full-path="meta.xml" manifest:media-type="text/xml"/>`
	for _, picture := range w.pictures {
		manifest += `<manifest:file-entry manifest:full-path="` + picture.name + `" manifest:media-type="` + picture.mime + `"/>`
	}
	manifest += `</manifest:manifest>`
	pkg.AddString("META-INF/manifest.xml", manifest)
	pkg.AddString("meta.xml", `<?xml version="1.0" encoding="UTF-8"?>
<office:document-meta xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:meta="urn:oasis:names:tc:opendocument:xmlns:meta:1.0" xmlns:dc="http://purl.org/dc/elements/1.1/" office:version="1.3"><office:meta><meta:generator>NeoCloud</meta:generator><dc:title>`+xmltree.Escape(doc.Title)+`</dc:title></office:meta></office:document-meta>`)
	pkg.AddString("styles.xml", fmt.Sprintf(odtStyles, width, height, orientation))
	var automatic strings.Builder
	for _, style := range w.order {
		name := w.spans[style]
		automatic.WriteString(`<style:style style:name="` + name + `" style:family="text"><style:text-properties` + odfTextProperties(style) + `/></style:style>`)
	}
	pkg.AddString("content.xml", odfContentHead+`<office:automatic-styles>`+automatic.String()+odtAutomatic+`</office:automatic-styles><office:body><office:text>`+body.String()+`</office:text></office:body></office:document-content>`)
	for _, picture := range w.pictures {
		pkg.Add(picture.name, picture.data)
	}
	return pkg.Bytes()
}

const odfContentHead = `<?xml version="1.0" encoding="UTF-8"?>
<office:document-content xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" xmlns:draw="urn:oasis:names:tc:opendocument:xmlns:drawing:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" xmlns:presentation="urn:oasis:names:tc:opendocument:xmlns:presentation:1.0" office:version="1.3">`

func odfTextProperties(style Style) string {
	props := ""
	if style.Bold {
		props += ` fo:font-weight="bold" style:font-weight-asian="bold" style:font-weight-complex="bold"`
	}
	if style.Italic {
		props += ` fo:font-style="italic" style:font-style-asian="italic" style:font-style-complex="italic"`
	}
	if style.Underline || style.Link != "" {
		props += ` style:text-underline-style="solid" style:text-underline-width="auto" style:text-underline-color="font-color"`
	}
	if style.Strike {
		props += ` style:text-line-through-style="solid"`
	}
	if style.Code {
		props += ` style:font-name="Liberation Mono" fo:font-family="'Liberation Mono', Consolas, monospace"`
	}
	if style.Link != "" {
		props += ` fo:color="#1f5fbf"`
	}
	return props
}

type odfPicture struct {
	name, mime string
	data       []byte
}

type odtWriter struct {
	spans    map[Style]string
	order    []Style
	pictures []odfPicture
}

func (w *odtWriter) span(style Style) string {
	key := style
	key.Link = ""
	if style.Link != "" {
		key.Underline = true
	}
	if name, ok := w.spans[key]; ok {
		return name
	}
	name := "T" + strconv.Itoa(len(w.spans)+1)
	w.spans[key] = name
	w.order = append(w.order, key)
	return name
}

func (w *odtWriter) runs(runs []Run) string {
	var out strings.Builder
	for _, r := range runs {
		if r.Text == "\n" {
			out.WriteString("<text:line-break/>")
			continue
		}
		text := odfText(r.Text)
		if r.Style != (Style{}) && (r.Style.Bold || r.Style.Italic || r.Style.Underline || r.Style.Strike || r.Style.Code || r.Style.Link != "") {
			text = `<text:span text:style-name="` + w.span(r.Style) + `">` + text + `</text:span>`
		}
		if r.Style.Link != "" {
			text = `<text:a xlink:type="simple" xlink:href="` + xmltree.Escape(r.Style.Link) + `">` + text + `</text:a>`
		}
		out.WriteString(text)
	}
	return out.String()
}

// odfText escapes text, keeping runs of spaces and tabs.
func odfText(s string) string {
	var out strings.Builder
	spaces := 0
	flush := func() {
		if spaces == 0 {
			return
		}
		out.WriteString(" ")
		if spaces > 1 {
			out.WriteString(`<text:s text:c="` + strconv.Itoa(spaces-1) + `"/>`)
		}
		spaces = 0
	}
	for i, part := range strings.Split(s, "\t") {
		if i > 0 {
			flush()
			out.WriteString("<text:tab/>")
		}
		for _, c := range part {
			if c == ' ' {
				spaces++
				continue
			}
			flush()
			out.WriteString(xmltree.Escape(string(c)))
		}
		flush()
	}
	return out.String()
}

func alignStyle(a Align) string {
	switch a {
	case AlignCenter:
		return "PCenter"
	case AlignEnd:
		return "PEnd"
	case AlignJustify:
		return "PJustify"
	}
	return "Standard"
}

func (w *odtWriter) block(out *strings.Builder, block Block) {
	switch block.Kind {
	case Heading:
		level := strconv.Itoa(min(max(block.Level, 1), 6))
		out.WriteString(`<text:h text:style-name="Heading_20_` + level + `" text:outline-level="` + level + `">` + w.runs(block.Runs) + `</text:h>`)
	case Code:
		runs := make([]Run, len(block.Runs))
		for i, r := range block.Runs {
			r.Style.Code = false
			runs[i] = r
		}
		out.WriteString(`<text:p text:style-name="Preformatted_20_Text">` + w.runs(runs) + `</text:p>`)
	case Quote:
		out.WriteString(`<text:p text:style-name="Quotations">` + w.runs(block.Runs) + `</text:p>`)
	case Rule:
		out.WriteString(`<text:p text:style-name="Horizontal_20_Line"/>`)
	case PageBreak:
		out.WriteString(`<text:p text:style-name="PBreak"/>`)
	case Table:
		w.table(out, block.Table)
	case Image:
		out.WriteString(`<text:p text:style-name="` + alignStyle(block.Align) + `">` + w.image(block.Image, "as-char") + `</text:p>`)
	default:
		out.WriteString(`<text:p text:style-name="` + alignStyle(block.Align) + `">` + w.runs(block.Runs) + `</text:p>`)
	}
}

// list writes consecutive list items as nested lists.
func (w *odtWriter) list(out *strings.Builder, items []Block) {
	depth := 0
	open := func(numbered bool, start int) {
		style := "LBullet"
		if numbered {
			style = "LNumber"
		}
		out.WriteString(`<text:list text:style-name="` + style + `">`)
		if start > 1 {
			// The first item carries its start number.
			out.WriteString(`<text:list-item text:start-value="` + strconv.Itoa(start) + `">`)
		} else {
			out.WriteString(`<text:list-item>`)
		}
		depth++
	}
	for i, item := range items {
		level := item.Level + 1
		switch {
		case i == 0:
		case level > depth:
		case level == depth:
			if (items[i-1].Number > 0) != (item.Number > 0) && items[i-1].Level == item.Level {
				out.WriteString(`</text:list-item></text:list>`)
				depth--
			} else {
				out.WriteString(`</text:list-item><text:list-item>`)
			}
		default:
			for depth > level {
				out.WriteString(`</text:list-item></text:list>`)
				depth--
			}
			out.WriteString(`</text:list-item><text:list-item>`)
		}
		for depth < level {
			if depth+1 == level {
				open(item.Number > 0, item.Number)
			} else {
				open(false, 0)
			}
		}
		out.WriteString(`<text:p text:style-name="List_20_Paragraph">` + w.runs(item.Runs) + `</text:p>`)
	}
	for depth > 0 {
		out.WriteString(`</text:list-item></text:list>`)
		depth--
	}
}

func (w *odtWriter) table(out *strings.Builder, t *TableData) {
	if t == nil || len(t.Rows) == 0 {
		return
	}
	cols := t.Columns()
	out.WriteString(`<table:table table:style-name="Tbl"><table:table-column table:style-name="TblCol" table:number-columns-repeated="` + strconv.Itoa(cols) + `"/>`)
	for r, row := range t.Rows {
		header := r < t.HeaderRows
		if header && r == 0 {
			out.WriteString(`<table:table-header-rows>`)
		}
		out.WriteString(`<table:table-row>`)
		for c := 0; c < cols; c++ {
			var cell Cell
			if c < len(row) {
				cell = row[c]
			}
			style, para := "TblCell", "Table_20_Contents"
			if header {
				style, para = "TblHead", "Table_20_Heading"
			} else if cell.Numeric {
				para = "TableNumber"
			}
			out.WriteString(`<table:table-cell table:style-name="` + style + `" office:value-type="string"><text:p text:style-name="` + para + `">` + w.runs(cell.Runs) + `</text:p></table:table-cell>`)
		}
		out.WriteString(`</table:table-row>`)
		if header && r == t.HeaderRows-1 {
			out.WriteString(`</table:table-header-rows>`)
		}
	}
	out.WriteString(`</table:table>`)
}

func (w *odtWriter) image(p *Picture, anchor string) string {
	p = AsPortable(p)
	if p == nil {
		return ""
	}
	width, height := ShownSize(p, 481)
	if width <= 0 {
		return ""
	}
	ext := ".png"
	if p.MIME == "image/jpeg" {
		ext = ".jpg"
	}
	name := "Pictures/image" + strconv.Itoa(len(w.pictures)+1) + ext
	w.pictures = append(w.pictures, odfPicture{name: name, mime: p.MIME, data: p.Data})
	desc := ""
	if p.Alt != "" {
		desc = `<svg:desc>` + xmltree.Escape(p.Alt) + `</svg:desc>`
	}
	return fmt.Sprintf(`<draw:frame draw:name="Image%d" text:anchor-type="%s" svg:width="%.2fpt" svg:height="%.2fpt"><draw:image xlink:href="%s" xlink:type="simple" xlink:show="embed" xlink:actuate="onLoad"/>%s</draw:frame>`,
		len(w.pictures), anchor, width, height, name, desc)
}

const odtAutomatic = `<style:style style:name="PCenter" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:text-align="center"/></style:style><style:style style:name="PEnd" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:text-align="end"/></style:style><style:style style:name="PJustify" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:text-align="justify"/></style:style><style:style style:name="PBreak" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:break-after="page"/></style:style><style:style style:name="TableNumber" style:family="paragraph" style:parent-style-name="Table_20_Contents"><style:paragraph-properties fo:text-align="end"/></style:style><style:style style:name="Tbl" style:family="table"><style:table-properties style:width="17cm" table:align="margins" fo:margin-bottom="0.3cm"/></style:style><style:style style:name="TblCol" style:family="table-column"/><style:style style:name="TblCell" style:family="table-cell"><style:table-cell-properties fo:padding="0.08cm" fo:border="0.5pt solid #c9cbc4"/></style:style><style:style style:name="TblHead" style:family="table-cell"><style:table-cell-properties fo:padding="0.08cm" fo:border="0.5pt solid #c9cbc4" fo:background-color="#f1f2ee"/></style:style>`

const odtStyles = `<?xml version="1.0" encoding="UTF-8"?>
<office:document-styles xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" office:version="1.3"><office:font-face-decls><style:font-face style:name="Liberation Sans" svg:font-family="'Liberation Sans'" style:font-family-generic="swiss"/><style:font-face style:name="Liberation Mono" svg:font-family="'Liberation Mono'" style:font-family-generic="modern" style:font-pitch="fixed"/></office:font-face-decls><office:styles>
<style:default-style style:family="paragraph"><style:paragraph-properties fo:margin-bottom="0.2cm" fo:line-height="115%%"/><style:text-properties style:font-name="Liberation Sans" fo:font-size="11pt" fo:language="en" fo:country="US"/></style:default-style>
<style:style style:name="Standard" style:family="paragraph" style:class="text"/>
<style:style style:name="Heading" style:family="paragraph" style:parent-style-name="Standard" style:class="text"><style:paragraph-properties fo:margin-top="0.42cm" fo:margin-bottom="0.21cm" fo:keep-with-next="always"/><style:text-properties fo:font-weight="bold"/></style:style>
<style:style style:name="Heading_20_1" style:display-name="Heading 1" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="1" style:class="text"><style:text-properties fo:font-size="20pt" fo:font-weight="bold"/></style:style>
<style:style style:name="Heading_20_2" style:display-name="Heading 2" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="2" style:class="text"><style:text-properties fo:font-size="16pt" fo:font-weight="bold"/></style:style>
<style:style style:name="Heading_20_3" style:display-name="Heading 3" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="3" style:class="text"><style:text-properties fo:font-size="14pt" fo:font-weight="bold"/></style:style>
<style:style style:name="Heading_20_4" style:display-name="Heading 4" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="4" style:class="text"><style:text-properties fo:font-size="12pt" fo:font-weight="bold"/></style:style>
<style:style style:name="Heading_20_5" style:display-name="Heading 5" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="5" style:class="text"><style:text-properties fo:font-size="11pt" fo:font-weight="bold" fo:font-style="italic"/></style:style>
<style:style style:name="Heading_20_6" style:display-name="Heading 6" style:family="paragraph" style:parent-style-name="Heading" style:default-outline-level="6" style:class="text"><style:text-properties fo:font-size="11pt" fo:font-style="italic"/></style:style>
<style:style style:name="List_20_Paragraph" style:display-name="List Paragraph" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:margin-bottom="0.1cm"/></style:style>
<style:style style:name="Quotations" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:margin-left="0.6cm" fo:padding-left="0.3cm" fo:border-left="1.5pt solid #c9cbc4"/><style:text-properties fo:font-style="italic" fo:color="#55584f"/></style:style>
<style:style style:name="Preformatted_20_Text" style:display-name="Preformatted Text" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:background-color="#f4f5f1" fo:margin-bottom="0cm"/><style:text-properties style:font-name="Liberation Mono" fo:font-size="9.5pt"/></style:style>
<style:style style:name="Horizontal_20_Line" style:display-name="Horizontal Line" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:padding="0cm" fo:border-bottom="0.5pt solid #c9cbc4"/></style:style>
<style:style style:name="Table_20_Contents" style:display-name="Table Contents" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:margin-bottom="0cm"/></style:style>
<style:style style:name="Table_20_Heading" style:display-name="Table Heading" style:family="paragraph" style:parent-style-name="Table_20_Contents"><style:text-properties fo:font-weight="bold"/></style:style>
<text:list-style style:name="LBullet"><text:list-level-style-bullet text:level="1" text:bullet-char="•"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="1.2cm"/></style:list-level-properties></text:list-level-style-bullet><text:list-level-style-bullet text:level="2" text:bullet-char="◦"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="1.8cm"/></style:list-level-properties></text:list-level-style-bullet><text:list-level-style-bullet text:level="3" text:bullet-char="▪"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="2.4cm"/></style:list-level-properties></text:list-level-style-bullet></text:list-style>
<text:list-style style:name="LNumber"><text:list-level-style-number text:level="1" style:num-suffix="." style:num-format="1"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="1.2cm"/></style:list-level-properties></text:list-level-style-number><text:list-level-style-number text:level="2" style:num-suffix="." style:num-format="a"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="1.8cm"/></style:list-level-properties></text:list-level-style-number><text:list-level-style-number text:level="3" style:num-suffix="." style:num-format="i"><style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" fo:text-indent="-0.6cm" fo:margin-left="2.4cm"/></style:list-level-properties></text:list-level-style-number></text:list-style>
</office:styles><office:automatic-styles><style:page-layout style:name="PageLayout"><style:page-layout-properties fo:page-width="%s" fo:page-height="%s" style:print-orientation="%s" fo:margin="2cm"/></style:page-layout></office:automatic-styles><office:master-styles><style:master-page style:name="Standard" style:page-layout-name="PageLayout"/></office:master-styles></office:document-styles>`
