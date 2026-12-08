package document

import (
	"fmt"
	"regexp"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// Word documents (Office Open XML, .docx).

type relationship struct{ target, mode string }

func readRelationships(pkg *container.Reader, part string) map[string]relationship {
	rels := map[string]relationship{}
	dir, file := "", part
	if i := strings.LastIndexByte(part, '/'); i >= 0 {
		dir, file = part[:i+1], part[i+1:]
	}
	data, err := pkg.Read(dir + "_rels/" + file + ".rels")
	if err != nil {
		return rels
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return rels
	}
	for _, rel := range root.All("Relationship") {
		target := rel.Attr("Target")
		mode := rel.Attr("TargetMode")
		if mode != "External" {
			target = container.Resolve(part, target)
		}
		rels[rel.Attr("Id")] = relationship{target: target, mode: mode}
	}
	return rels
}

// mainPart finds the package's main part through its root relationships.
func mainPart(pkg *container.Reader, kind, fallback string) string {
	data, err := pkg.Read("_rels/.rels")
	if err == nil {
		if root, err := xmltree.Parse(data); err == nil {
			for _, rel := range root.All("Relationship") {
				if strings.HasSuffix(rel.Attr("Type"), "/"+kind) {
					return container.Clean(rel.Attr("Target"))
				}
			}
		}
	}
	return fallback
}

// onOff reads an OOXML boolean property: present means on unless its value
// says otherwise.
func onOff(n *xmltree.Node) bool {
	if n == nil {
		return false
	}
	switch strings.ToLower(n.Attr("val")) {
	case "0", "false", "off", "none":
		return false
	}
	return true
}

var headingName = regexp.MustCompile(`(?i)^(?:heading|überschrift|titre|titolo|título|kop)\s*([1-9])$`)

type docxReader struct {
	pkg       *container.Reader
	part      string
	rels      map[string]relationship
	headings  map[string]int // style id → heading level
	styleRuns map[string]Style
	quotes    map[string]bool
	codes     map[string]bool
	formats   map[string]map[int]string // numId → level → numFmt
	counters  map[string][]int
	b         *Builder
}

// ReadDOCX reads a Word document.
func ReadDOCX(data []byte) (*Document, error) {
	pkg, err := container.Open(data)
	if err != nil {
		return nil, ErrInvalid
	}
	part := mainPart(pkg, "officeDocument", "word/document.xml")
	body, err := pkg.Read(part)
	if err != nil {
		return nil, ErrInvalid
	}
	root, err := xmltree.Parse(body)
	if err != nil {
		return nil, ErrInvalid
	}
	r := &docxReader{pkg: pkg, part: part, rels: readRelationships(pkg, part), b: &Builder{},
		headings: map[string]int{}, styleRuns: map[string]Style{}, quotes: map[string]bool{}, codes: map[string]bool{},
		formats: map[string]map[int]string{}, counters: map[string][]int{}}
	r.readStyles()
	r.readNumbering()
	r.b.Doc.Title = coreTitle(pkg)
	if section := root.Path("body", "sectPr", "pgSz"); section != nil && section.Attr("orient") == "landscape" {
		r.b.Doc.Landscape = true
	}
	r.blocks(root.Child("body"), 0)
	return &r.b.Doc, r.b.Err()
}

func coreTitle(pkg *container.Reader) string {
	data, err := pkg.Read("docProps/core.xml")
	if err != nil {
		return ""
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return ""
	}
	return strings.TrimSpace(root.Child("title").InnerText())
}

func (r *docxReader) readStyles() {
	data, err := r.pkg.Read(container.Resolve(r.part, "styles.xml"))
	if err != nil {
		return
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return
	}
	based := map[string]string{}
	for _, style := range root.All("style") {
		id := style.Attr("styleId")
		name := style.Child("name").Attr("val")
		based[id] = style.Child("basedOn").Attr("val")
		lower := strings.ToLower(name)
		switch {
		case headingName.MatchString(name):
			r.headings[id], _ = strconv.Atoi(headingName.FindStringSubmatch(name)[1])
		case lower == "title":
			r.headings[id] = 1
		case lower == "subtitle":
			r.headings[id] = 2
		case strings.Contains(lower, "quote") || strings.Contains(lower, "zitat"):
			r.quotes[id] = true
		case strings.Contains(lower, "code") || strings.Contains(lower, "preformatted") || strings.Contains(lower, "plain text"):
			r.codes[id] = true
		}
		if level := style.Path("pPr", "outlineLvl"); level != nil && r.headings[id] == 0 {
			if n, err := strconv.Atoi(level.Attr("val")); err == nil && n >= 0 && n < 6 {
				r.headings[id] = n + 1
			}
		}
		if rpr := style.Child("rPr"); rpr != nil && style.Attr("type") == "character" {
			r.styleRuns[id] = Style{Bold: onOff(rpr.Child("b")), Italic: onOff(rpr.Child("i")),
				Underline: rpr.Child("u") != nil && rpr.Child("u").Attr("val") != "none", Strike: onOff(rpr.Child("strike"))}
		}
	}
	// Styles based on a heading are headings of the same level.
	for id := range based {
		seen := 0
		for parent := based[id]; parent != "" && seen < 16 && r.headings[id] == 0; parent, seen = based[parent], seen+1 {
			if level := r.headings[parent]; level > 0 {
				r.headings[id] = level
			}
		}
	}
}

func (r *docxReader) readNumbering() {
	data, err := r.pkg.Read(container.Resolve(r.part, "numbering.xml"))
	if err != nil {
		return
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return
	}
	abstract := map[string]map[int]string{}
	for _, a := range root.All("abstractNum") {
		levels := map[int]string{}
		for _, lvl := range a.All("lvl") {
			n, _ := strconv.Atoi(lvl.Attr("ilvl"))
			levels[n] = lvl.Child("numFmt").Attr("val")
		}
		abstract[a.Attr("abstractNumId")] = levels
	}
	for _, num := range root.All("num") {
		r.formats[num.Attr("numId")] = abstract[num.Child("abstractNumId").Attr("val")]
	}
}

func (r *docxReader) blocks(parent *xmltree.Node, depth int) {
	if parent == nil || depth > MaxDepth {
		return
	}
	for _, n := range parent.Children {
		if r.b.Err() != nil {
			return
		}
		switch n.Name {
		case "p":
			r.paragraph(n)
		case "tbl":
			if table := r.table(n, depth); table != nil {
				r.b.Add(Block{Kind: Table, Table: table})
			}
		case "sdt":
			r.blocks(n.Child("sdtContent"), depth+1)
		case "customXml", "ins", "smartTag":
			r.blocks(n, depth+1)
		}
	}
}

func (r *docxReader) paragraph(p *xmltree.Node) {
	block := Block{Kind: Paragraph}
	ppr := p.Child("pPr")
	style := ppr.Child("pStyle").Attr("val")
	if level := r.headings[style]; level > 0 {
		block.Kind, block.Level = Heading, min(level, 6)
	} else if level := ppr.Child("outlineLvl"); level != nil {
		if n, err := strconv.Atoi(level.Attr("val")); err == nil && n >= 0 && n < 6 {
			block.Kind, block.Level = Heading, n+1
		}
	}
	if r.quotes[style] {
		block.Kind = Quote
	}
	if r.codes[style] {
		block.Kind = Code
	}
	switch ppr.Child("jc").Attr("val") {
	case "center":
		block.Align = AlignCenter
	case "right", "end":
		block.Align = AlignEnd
	case "both", "distribute":
		block.Align = AlignJustify
	}
	if num := ppr.Child("numPr"); num != nil && block.Kind == Paragraph {
		id := num.Child("numId").Attr("val")
		level, _ := strconv.Atoi(num.Child("ilvl").Attr("val"))
		level = min(max(level, 0), 8)
		if id != "" && id != "0" {
			block.Kind, block.Level = ListItem, level
			format := r.formats[id][level]
			counters := r.counters[id]
			for len(counters) <= level {
				counters = append(counters, 0)
			}
			counters[level]++
			for deeper := level + 1; deeper < len(counters); deeper++ {
				counters[deeper] = 0
			}
			r.counters[id] = counters
			if format != "" && format != "bullet" && format != "none" {
				block.Number = counters[level]
			}
		}
	}
	if onOff(ppr.Child("pageBreakBefore")) {
		r.b.Add(Block{Kind: PageBreak})
	}
	var pictures []*Picture
	breakAfter := false
	block.Runs = r.runs(p, Style{}, &pictures, &breakAfter, 0)
	if block.Kind == Code {
		for i := range block.Runs {
			block.Runs[i].Style.Code = true
		}
	}
	block.Runs = TrimRuns(block.Runs)
	if len(block.Runs) > 0 || len(pictures) == 0 {
		r.b.Add(block)
	}
	for _, picture := range pictures {
		r.b.Add(Block{Kind: Image, Image: picture})
	}
	if breakAfter {
		r.b.Add(Block{Kind: PageBreak})
	}
}

func (r *docxReader) runs(parent *xmltree.Node, style Style, pictures *[]*Picture, pageBreak *bool, depth int) []Run {
	if depth > 16 {
		return nil
	}
	var runs []Run
	for _, n := range parent.Children {
		switch n.Name {
		case "r":
			runStyle := style
			if rpr := n.Child("rPr"); rpr != nil {
				if onOff(rpr.Child("vanish")) {
					continue
				}
				if s, ok := r.styleRuns[rpr.Child("rStyle").Attr("val")]; ok {
					runStyle.Bold = runStyle.Bold || s.Bold
					runStyle.Italic = runStyle.Italic || s.Italic
					runStyle.Underline = runStyle.Underline || s.Underline
					runStyle.Strike = runStyle.Strike || s.Strike
				}
				if b := rpr.Child("b"); b != nil {
					runStyle.Bold = onOff(b)
				}
				if i := rpr.Child("i"); i != nil {
					runStyle.Italic = onOff(i)
				}
				if u := rpr.Child("u"); u != nil {
					runStyle.Underline = u.Attr("val") != "none"
				}
				if onOff(rpr.Child("strike")) || onOff(rpr.Child("dstrike")) {
					runStyle.Strike = true
				}
				if fonts := rpr.Child("rFonts"); fonts != nil && isMonospace(fonts.Attr("ascii")) {
					runStyle.Code = true
				}
			}
			for _, c := range n.Children {
				switch c.Name {
				case "t":
					runs = append(runs, Run{Text: c.InnerText(), Style: runStyle})
				case "tab", "ptab":
					runs = append(runs, Run{Text: "\t", Style: runStyle})
				case "br", "cr":
					if c.Attr("type") == "page" {
						*pageBreak = true
					} else {
						runs = append(runs, Run{Text: "\n"})
					}
				case "noBreakHyphen":
					runs = append(runs, Run{Text: "‑", Style: runStyle})
				case "sym":
					if code, err := strconv.ParseUint(c.Attr("char"), 16, 32); err == nil && code >= 0x20 && code < 0xF000 {
						runs = append(runs, Run{Text: string(rune(code)), Style: runStyle})
					}
				case "drawing", "pict", "object":
					*pictures = append(*pictures, r.pictures(c)...)
				}
			}
		case "hyperlink":
			linked := style
			if rel, ok := r.rels[n.AttrNS("relationships", "id")]; ok && rel.mode == "External" {
				linked.Link = rel.target
			} else if anchor := n.Attr("anchor"); anchor != "" {
				linked.Link = ""
			}
			runs = append(runs, r.runs(n, linked, pictures, pageBreak, depth+1)...)
		case "ins", "smartTag", "fldSimple", "sdt", "sdtContent", "customXml", "bdo", "dir":
			runs = append(runs, r.runs(n, style, pictures, pageBreak, depth+1)...)
		}
	}
	return runs
}

func isMonospace(font string) bool {
	font = strings.ToLower(font)
	for _, name := range []string{"courier", "consolas", "mono", "menlo", "monaco", "code"} {
		if strings.Contains(font, name) {
			return true
		}
	}
	return false
}

// pictures reads the images a drawing or VML shape refers to.
func (r *docxReader) pictures(n *xmltree.Node) []*Picture {
	var out []*Picture
	width, height := 0.0, 0.0
	if extent := n.Find("extent"); len(extent) > 0 {
		cx, _ := strconv.ParseFloat(extent[0].Attr("cx"), 64)
		cy, _ := strconv.ParseFloat(extent[0].Attr("cy"), 64)
		width, height = cx/12700, cy/12700
	}
	alt := ""
	if doc := n.Find("docPr"); len(doc) > 0 {
		alt = doc[0].Attr("descr")
	}
	var ids []string
	for _, blip := range n.Find("blip") {
		ids = append(ids, blip.AttrNS("relationships", "embed"))
	}
	for _, data := range n.Find("imagedata") {
		ids = append(ids, data.AttrNS("relationships", "id"))
	}
	for _, id := range ids {
		rel, ok := r.rels[id]
		if !ok || rel.mode == "External" {
			continue
		}
		data, err := r.pkg.Read(rel.target)
		if err != nil {
			continue
		}
		if mime := SniffImageMIME(data); mime != "" {
			out = append(out, &Picture{Data: data, MIME: mime, Width: width, Height: height, Alt: alt})
		}
	}
	return out
}

func (r *docxReader) table(t *xmltree.Node, depth int) *TableData {
	table := &TableData{}
	for _, tr := range t.All("tr") {
		var row []Cell
		for _, tc := range tr.All("tc") {
			sub := &docxReader{pkg: r.pkg, part: r.part, rels: r.rels, headings: map[string]int{}, styleRuns: r.styleRuns,
				quotes: map[string]bool{}, codes: map[string]bool{}, formats: r.formats, counters: map[string][]int{}, b: &Builder{}}
			sub.blocks(tc, depth+1)
			var runs []Run
			for i, block := range sub.b.Doc.Blocks {
				if i > 0 && len(runs) > 0 {
					runs = append(runs, Run{Text: "\n"})
				}
				if block.Kind == Table {
					runs = append(runs, Plain(strings.TrimRight(textTable(block.Table), "\n"))...)
					continue
				}
				runs = append(runs, block.Runs...)
			}
			runs = TrimRuns(runs)
			row = append(row, Cell{Runs: runs, Numeric: LooksNumeric(RunsText(runs))})
			if span, err := strconv.Atoi(tc.Path("tcPr", "gridSpan").Attr("val")); err == nil {
				for s := 1; s < min(span, 64); s++ {
					row = append(row, Cell{})
				}
			}
		}
		table.Rows = append(table.Rows, row)
		if onOff(tr.Path("trPr", "tblHeader")) && len(table.Rows) == table.HeaderRows+1 {
			table.HeaderRows++
		}
	}
	if len(table.Rows) == 0 {
		return nil
	}
	return table
}

// WriteDOCX writes the document as a Word document.
func WriteDOCX(doc *Document) ([]byte, error) {
	w := &docxWriter{rels: []string{
		`<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>`,
		`<Relationship Id="rIdNumbering" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>`,
		`<Relationship Id="rIdSettings" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>`,
	}, media: map[string]bool{}}
	var body strings.Builder
	lastTop := 0
	for _, block := range doc.Blocks {
		switch {
		case block.Kind != ListItem:
			w.current, lastTop = 0, 0
		case block.Number > 0 && (w.current == 0 || block.Level == 0 && block.Number <= lastTop):
			// Each numbered list counts from its own start.
			w.nums = append(w.nums, block.Number)
			w.current = len(w.nums) + 1
		}
		if block.Kind == ListItem && block.Level == 0 {
			lastTop = block.Number
		}
		w.block(&body, block)
	}
	if body.Len() == 0 {
		body.WriteString("<w:p/>")
	}
	width, height, orient := 11906, 16838, ""
	if doc.Landscape {
		width, height, orient = 16838, 11906, ` w:orient="landscape"`
	}
	fmt.Fprintf(&body, `<w:sectPr><w:pgSz w:w="%d" w:h="%d"%s/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr>`, width, height, orient)

	pkg := container.NewWriter()
	types := `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Default Extension="jpg" ContentType="image/jpeg"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/><Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/><Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/></Types>`
	pkg.AddString("[Content_Types].xml", types)
	pkg.AddString("_rels/.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/><Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/></Relationships>`)
	pkg.AddString("docProps/core.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><dc:title>`+xmltree.Escape(doc.Title)+`</dc:title><dc:creator>NeoCloud</dc:creator></cp:coreProperties>`)
	pkg.AddString("docProps/app.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties"><Application>NeoCloud</Application></Properties>`)
	pkg.AddString("word/document.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><w:body>`+body.String()+`</w:body></w:document>`)
	pkg.AddString("word/styles.xml", docxStyles)
	pkg.AddString("word/settings.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:defaultTabStop w:val="709"/><w:compat><w:compatSetting w:name="compatibilityMode" w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat></w:settings>`)
	pkg.AddString("word/numbering.xml", w.numbering())
	for _, part := range w.parts {
		pkg.Add(part.name, part.data)
	}
	pkg.AddString("word/_rels/document.xml.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">`+strings.Join(w.rels, "")+`</Relationships>`)
	return pkg.Bytes()
}

type docxPart struct {
	name string
	data []byte
}

type docxWriter struct {
	rels     []string
	parts    []docxPart
	media    map[string]bool
	links    map[string]string
	nums     []int // start number of each numbered list
	current  int   // numbering of the numbered list being written
	pictures int
}

func (w *docxWriter) rel(kind, target string, external bool) string {
	id := "rId" + strconv.Itoa(len(w.rels)+10)
	mode := ""
	if external {
		mode = ` TargetMode="External"`
	}
	w.rels = append(w.rels, `<Relationship Id="`+id+`" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/`+kind+`" Target="`+xmltree.Escape(target)+`"`+mode+`/>`)
	return id
}

func (w *docxWriter) link(target string) string {
	if w.links == nil {
		w.links = map[string]string{}
	}
	if id, ok := w.links[target]; ok {
		return id
	}
	id := w.rel("hyperlink", target, true)
	w.links[target] = id
	return id
}

func (w *docxWriter) block(out *strings.Builder, block Block) {
	ppr := ""
	switch block.Align {
	case AlignCenter:
		ppr += `<w:jc w:val="center"/>`
	case AlignEnd:
		ppr += `<w:jc w:val="right"/>`
	case AlignJustify:
		ppr += `<w:jc w:val="both"/>`
	}
	switch block.Kind {
	case Heading:
		out.WriteString(`<w:p><w:pPr><w:pStyle w:val="Heading` + strconv.Itoa(min(max(block.Level, 1), 6)) + `"/>` + ppr + `</w:pPr>` + w.runs(block.Runs) + `</w:p>`)
	case ListItem:
		num := "1"
		if block.Number > 0 && w.current > 0 {
			num = strconv.Itoa(w.current)
		}
		out.WriteString(`<w:p><w:pPr><w:pStyle w:val="ListParagraph"/><w:numPr><w:ilvl w:val="` + strconv.Itoa(min(block.Level, 8)) + `"/><w:numId w:val="` + num + `"/></w:numPr>` + ppr + `</w:pPr>` + w.runs(block.Runs) + `</w:p>`)
	case Code:
		runs := make([]Run, len(block.Runs))
		for i, r := range block.Runs {
			r.Style.Code = false
			runs[i] = r
		}
		out.WriteString(`<w:p><w:pPr><w:pStyle w:val="Code"/></w:pPr>` + w.runs(runs) + `</w:p>`)
	case Quote:
		out.WriteString(`<w:p><w:pPr><w:pStyle w:val="Quote"/>` + ppr + `</w:pPr>` + w.runs(block.Runs) + `</w:p>`)
	case Rule:
		out.WriteString(`<w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="6" w:space="1" w:color="C9CBC4"/></w:pBdr></w:pPr></w:p>`)
	case PageBreak:
		out.WriteString(`<w:p><w:r><w:br w:type="page"/></w:r></w:p>`)
	case Table:
		w.table(out, block.Table)
	case Image:
		out.WriteString(`<w:p>` + ppr + w.image(block.Image) + `</w:p>`)
	default:
		if ppr != "" {
			ppr = `<w:pPr>` + ppr + `</w:pPr>`
		}
		out.WriteString(`<w:p>` + ppr + w.runs(block.Runs) + `</w:p>`)
	}
}

func (w *docxWriter) runs(runs []Run) string {
	var out strings.Builder
	for _, r := range runs {
		if r.Text == "\n" {
			out.WriteString(`<w:r><w:br/></w:r>`)
			continue
		}
		var rpr strings.Builder
		if r.Style.Link != "" {
			rpr.WriteString(`<w:rStyle w:val="Hyperlink"/>`)
		}
		if r.Style.Code {
			rpr.WriteString(`<w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/>`)
		}
		if r.Style.Bold {
			rpr.WriteString(`<w:b/><w:bCs/>`)
		}
		if r.Style.Italic {
			rpr.WriteString(`<w:i/><w:iCs/>`)
		}
		if r.Style.Strike {
			rpr.WriteString(`<w:strike/>`)
		}
		if r.Style.Underline {
			rpr.WriteString(`<w:u w:val="single"/>`)
		}
		run := `<w:r>`
		if rpr.Len() > 0 {
			run += `<w:rPr>` + rpr.String() + `</w:rPr>`
		}
		for i, part := range strings.Split(r.Text, "\t") {
			if i > 0 {
				run += `<w:tab/>`
			}
			if part != "" {
				run += `<w:t xml:space="preserve">` + xmltree.Escape(part) + `</w:t>`
			}
		}
		run += `</w:r>`
		if r.Style.Link != "" && !strings.HasPrefix(r.Style.Link, "#") {
			run = `<w:hyperlink r:id="` + w.link(r.Style.Link) + `">` + run + `</w:hyperlink>`
		}
		out.WriteString(run)
	}
	return out.String()
}

func (w *docxWriter) table(out *strings.Builder, t *TableData) {
	if t == nil || len(t.Rows) == 0 {
		return
	}
	cols := t.Columns()
	out.WriteString(`<w:tbl><w:tblPr><w:tblStyle w:val="TableGrid"/><w:tblW w:w="5000" w:type="pct"/><w:tblLook w:val="04A0" w:firstRow="1" w:lastRow="0" w:firstColumn="0" w:lastColumn="0" w:noHBand="0" w:noVBand="1"/></w:tblPr><w:tblGrid>`)
	for c := 0; c < cols; c++ {
		out.WriteString(`<w:gridCol/>`)
	}
	out.WriteString(`</w:tblGrid>`)
	for r, row := range t.Rows {
		out.WriteString(`<w:tr>`)
		header := r < t.HeaderRows
		if header {
			out.WriteString(`<w:trPr><w:tblHeader/></w:trPr>`)
		}
		for c := 0; c < cols; c++ {
			var cell Cell
			if c < len(row) {
				cell = row[c]
			}
			shade := ""
			if header {
				shade = `<w:shd w:val="clear" w:color="auto" w:fill="F1F2EE"/>`
			}
			jc := ""
			if cell.Numeric && !header {
				jc = `<w:pPr><w:jc w:val="right"/></w:pPr>`
			}
			runs := cell.Runs
			if header {
				runs = make([]Run, len(cell.Runs))
				for i, run := range cell.Runs {
					run.Style.Bold = true
					runs[i] = run
				}
			}
			out.WriteString(`<w:tc><w:tcPr><w:tcW w:w="0" w:type="auto"/>` + shade + `</w:tcPr><w:p>` + jc + w.runs(runs) + `</w:p></w:tc>`)
		}
		out.WriteString(`</w:tr>`)
	}
	out.WriteString(`</w:tbl><w:p/>`)
}

func (w *docxWriter) image(p *Picture) string {
	p = AsPortable(p)
	if p == nil {
		return ""
	}
	width, height := ShownSize(p, 481)
	if width <= 0 {
		return ""
	}
	w.pictures++
	name := "media/image" + strconv.Itoa(w.pictures) + map[bool]string{true: ".jpg", false: ".png"}[p.MIME == "image/jpeg"]
	w.parts = append(w.parts, docxPart{name: "word/" + name, data: p.Data})
	id := w.rel("image", name, false)
	cx, cy := int64(width*12700), int64(height*12700)
	n := strconv.Itoa(w.pictures)
	return fmt.Sprintf(`<w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="%d" cy="%d"/><wp:docPr id="%s" name="Picture %s" descr="%s"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="%s" name="Picture %s"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="%s"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="%d" cy="%d"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>`,
		cx, cy, n, n, xmltree.Escape(p.Alt), n, n, id, cx, cy)
}

func (w *docxWriter) numbering() string {
	var out strings.Builder
	out.WriteString(`<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:numbering xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">`)
	bullets := []string{"•", "◦", "▪"}
	out.WriteString(`<w:abstractNum w:abstractNumId="0"><w:multiLevelType w:val="hybridMultilevel"/>`)
	for level := 0; level < 9; level++ {
		fmt.Fprintf(&out, `<w:lvl w:ilvl="%d"><w:start w:val="1"/><w:numFmt w:val="bullet"/><w:lvlText w:val="%s"/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="%d" w:hanging="360"/></w:pPr></w:lvl>`, level, bullets[level%3], 720*(level+1))
	}
	out.WriteString(`</w:abstractNum><w:abstractNum w:abstractNumId="1"><w:multiLevelType w:val="hybridMultilevel"/>`)
	formats := []string{"decimal", "lowerLetter", "lowerRoman"}
	for level := 0; level < 9; level++ {
		fmt.Fprintf(&out, `<w:lvl w:ilvl="%d"><w:start w:val="1"/><w:numFmt w:val="%s"/><w:lvlText w:val="%%%d."/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="%d" w:hanging="360"/></w:pPr></w:lvl>`, level, formats[level%3], level+1, 720*(level+1))
	}
	out.WriteString(`</w:abstractNum><w:num w:numId="1"><w:abstractNumId w:val="0"/></w:num>`)
	for i, start := range w.nums {
		fmt.Fprintf(&out, `<w:num w:numId="%d"><w:abstractNumId w:val="1"/><w:lvlOverride w:ilvl="0"><w:startOverride w:val="%d"/></w:lvlOverride></w:num>`, i+2, start)
	}
	out.WriteString(`</w:numbering>`)
	return out.String()
}

const docxStyles = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:eastAsia="Calibri" w:cs="Calibri"/><w:sz w:val="22"/><w:szCs w:val="22"/><w:lang w:val="en-US"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="160" w:line="276" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="360" w:after="120"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:sz w:val="40"/><w:szCs w:val="40"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="280" w:after="100"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:sz w:val="32"/><w:szCs w:val="32"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading3"><w:name w:val="heading 3"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="240" w:after="80"/><w:outlineLvl w:val="2"/></w:pPr><w:rPr><w:b/><w:sz w:val="28"/><w:szCs w:val="28"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading4"><w:name w:val="heading 4"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="200" w:after="60"/><w:outlineLvl w:val="3"/></w:pPr><w:rPr><w:b/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading5"><w:name w:val="heading 5"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:outlineLvl w:val="4"/></w:pPr><w:rPr><w:b/><w:i/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading6"><w:name w:val="heading 6"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:outlineLvl w:val="5"/></w:pPr><w:rPr><w:i/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="ListParagraph"><w:name w:val="List Paragraph"/><w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:spacing w:after="60"/><w:contextualSpacing/></w:pPr></w:style>
<w:style w:type="paragraph" w:styleId="Quote"><w:name w:val="Quote"/><w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:pBdr><w:left w:val="single" w:sz="18" w:space="8" w:color="C9CBC4"/></w:pBdr><w:ind w:left="284"/></w:pPr><w:rPr><w:i/><w:color w:val="55584F"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Code"><w:name w:val="Code"/><w:basedOn w:val="Normal"/><w:pPr><w:shd w:val="clear" w:color="auto" w:fill="F4F5F1"/><w:spacing w:after="0" w:line="240" w:lineRule="auto"/></w:pPr><w:rPr><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/><w:sz w:val="19"/></w:rPr></w:style>
<w:style w:type="character" w:styleId="Hyperlink"><w:name w:val="Hyperlink"/><w:rPr><w:color w:val="1F5FBF"/><w:u w:val="single"/></w:rPr></w:style>
<w:style w:type="table" w:default="1" w:styleId="TableNormal"><w:name w:val="Normal Table"/><w:tblPr><w:tblInd w:w="0" w:type="dxa"/><w:tblCellMar><w:top w:w="0" w:type="dxa"/><w:left w:w="108" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="108" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>
<w:style w:type="table" w:styleId="TableGrid"><w:name w:val="Table Grid"/><w:basedOn w:val="TableNormal"/><w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/></w:pPr><w:tblPr><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/><w:left w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/><w:right w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/><w:insideV w:val="single" w:sz="4" w:space="0" w:color="C9CBC4"/></w:tblBorders><w:tblCellMar><w:top w:w="40" w:type="dxa"/><w:bottom w:w="40" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>
</w:styles>`
