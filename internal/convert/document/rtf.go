package document

import (
	"encoding/hex"
	"fmt"
	"regexp"
	"strconv"
	"strings"
)

// Rich Text Format (.rtf).

// Destinations whose text is not part of the document.
var rtfSkipped = map[string]bool{
	"fonttbl": true, "colortbl": true, "stylesheet": true, "info": true, "header": true, "headerl": true, "headerr": true, "headerf": true,
	"footer": true, "footerl": true, "footerr": true, "footerf": true, "footnote": true, "annotation": true, "listtable": true, "listoverridetable": true,
	"rsidtbl": true, "generator": true, "xmlnstbl": true, "themedata": true, "colorschememapping": true, "latentstyles": true, "datastore": true,
	"pnseclvl": true, "objdata": true, "nonshppict": true, "bkmkstart": true, "bkmkend": true, "fldinst": true, "listtext": true, "pntext": true,
	"filetbl": true, "revtbl": true, "pgdsctbl": true, "mmathPr": true, "wgrffmtfilter": true, "template": true, "userprops": true, "docvar": true,
	"atnid": true, "atnauthor": true, "comment": true, "private": true, "passwordhash": true, "xmlopen": true, "sp": true, "sv": true, "sn": true,
}

type rtfField struct{ instr strings.Builder }

type rtfState struct {
	style      Style
	skip       bool
	uc         int
	dest       string
	field      *rtfField
	pictFormat string
	picW, picH float64
}

type rtfReader struct {
	b          *Builder
	src        []byte
	pos        int
	state      rtfState
	stack      []rtfState
	runs       []Run
	para       Block
	inTable    bool
	table      *TableData
	row        []Cell
	cellRuns   []Run
	high       int // first half of a surrogate pair
	pictures   []*Picture
	pict       strings.Builder
	listText   strings.Builder
	listItem   bool
	title      strings.Builder
	pendingUni int
}

var hyperlinkInstr = regexp.MustCompile(`HYPERLINK\s+(?:\\l\s+)?"([^"]+)"`)

// ReadRTF reads a Rich Text Format document.
func ReadRTF(data []byte) (*Document, error) {
	head := strings.TrimPrefix(string(data[:min(len(data), 64)]), "\xef\xbb\xbf")
	if !strings.HasPrefix(strings.TrimLeft(head, " \r\n\t"), `{\rtf`) {
		return nil, ErrInvalid
	}
	r := &rtfReader{b: &Builder{}, src: data, state: rtfState{uc: 1}}
	r.para = Block{Kind: Paragraph}
	r.parse()
	r.endParagraph(false)
	r.flushTable()
	r.b.Doc.Title = strings.TrimSpace(r.title.String())
	return &r.b.Doc, r.b.Err()
}

func (r *rtfReader) parse() {
	for r.pos < len(r.src) && r.b.Err() == nil {
		c := r.src[r.pos]
		switch c {
		case '{':
			if len(r.stack) >= MaxDepth*4 {
				r.b.err = ErrTooLarge
				return
			}
			r.stack = append(r.stack, r.state)
			r.state.dest = ""
			r.pos++
		case '}':
			r.closeGroup()
			r.pos++
		case '\\':
			r.control()
		case '\r', '\n':
			r.pos++
		default:
			r.pos++
			if r.pendingUni > 0 {
				r.pendingUni--
				continue
			}
			r.text(string(CP1252Rune(c)))
		}
	}
}

func (r *rtfReader) closeGroup() {
	ending := r.state
	if len(r.stack) == 0 {
		return
	}
	r.state = r.stack[len(r.stack)-1]
	r.stack = r.stack[:len(r.stack)-1]
	if ending.dest == "pict" {
		r.endPicture(ending)
	}
	r.pendingUni = 0
}

func (r *rtfReader) endPicture(s rtfState) {
	data, err := hex.DecodeString(r.pict.String())
	r.pict.Reset()
	if err != nil || len(data) == 0 || s.pictFormat == "" {
		return
	}
	mime := SniffImageMIME(data)
	if mime == "" {
		return
	}
	r.pictures = append(r.pictures, &Picture{Data: data, MIME: mime, Width: s.picW, Height: s.picH})
}

// control reads one control word or symbol at r.pos.
func (r *rtfReader) control() {
	r.pos++
	if r.pos >= len(r.src) {
		return
	}
	c := r.src[r.pos]
	if !isLetter(c) {
		r.pos++
		switch c {
		case '\\', '{', '}':
			r.text(string(c))
		case '~':
			r.text(" ")
		case '_':
			r.text("‑")
		case '\'':
			if r.pos+2 <= len(r.src) {
				if b, err := strconv.ParseUint(string(r.src[r.pos:r.pos+2]), 16, 8); err == nil {
					r.pos += 2
					if r.pendingUni > 0 {
						r.pendingUni--
						return
					}
					r.text(string(CP1252Rune(byte(b))))
				}
			}
		case '*':
			r.state.skip = true
			r.state.dest = "*"
		case '\n', '\r':
			r.endParagraph(false)
		case '-':
		}
		return
	}
	start := r.pos
	for r.pos < len(r.src) && isLetter(r.src[r.pos]) && r.pos-start < 32 {
		r.pos++
	}
	word := string(r.src[start:r.pos])
	param, hasParam := 0, false
	numStart := r.pos
	if r.pos < len(r.src) && r.src[r.pos] == '-' {
		r.pos++
	}
	for r.pos < len(r.src) && r.src[r.pos] >= '0' && r.src[r.pos] <= '9' && r.pos-numStart < 11 {
		r.pos++
	}
	if r.pos > numStart && !(r.pos == numStart+1 && r.src[numStart] == '-') {
		param, _ = strconv.Atoi(string(r.src[numStart:r.pos]))
		hasParam = true
	} else {
		r.pos = numStart
	}
	if r.pos < len(r.src) && r.src[r.pos] == ' ' {
		r.pos++
	}
	r.word(word, param, hasParam)
}

func isLetter(c byte) bool { return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' }

func (r *rtfReader) word(word string, param int, hasParam bool) {
	on := !hasParam || param != 0
	switch word {
	case "bin":
		// Binary data: skip it.
		r.pos = min(len(r.src), r.pos+max(param, 0))
		return
	case "u":
		if param < 0 {
			param += 65536
		}
		switch {
		case param >= 0xD800 && param < 0xDC00:
			r.high = param
		case param >= 0xDC00 && param < 0xE000 && r.high != 0:
			r.text(string(rune(0x10000 + (r.high-0xD800)<<10 + (param - 0xDC00))))
			r.high = 0
		default:
			r.text(string(rune(param)))
		}
		r.pendingUni = r.state.uc
		return
	case "uc":
		r.state.uc = max(param, 0)
		return
	}
	if rtfSkipped[word] || r.state.dest == "*" && !isKnownDestination(word) {
		r.state.skip = true
		r.state.dest = word
		if word == "fldinst" && r.state.field != nil {
			r.state.skip = false
		}
		if word == "listtext" || word == "pntext" {
			r.state.skip = false
			r.listText.Reset()
		}
		return
	}
	switch word {
	case "title":
		r.state.dest, r.state.skip = "title", false
	case "pict":
		r.state.dest, r.state.skip = "pict", false
		r.pict.Reset()
	case "pngblip":
		r.state.pictFormat = "png"
	case "jpegblip":
		r.state.pictFormat = "jpeg"
	case "picwgoal":
		r.state.picW = float64(param) / 20
	case "pichgoal":
		r.state.picH = float64(param) / 20
	case "field":
		r.state.field = &rtfField{}
	case "fldrslt":
		r.state.dest, r.state.skip = "fldrslt", false
		if r.state.field != nil {
			if m := hyperlinkInstr.FindStringSubmatch(r.state.field.instr.String()); m != nil {
				r.state.style.Link = m[1]
			}
		}
	case "par":
		r.endParagraph(false)
	case "line":
		r.runs = append(r.runs, Run{Text: "\n"})
	case "tab":
		r.text("\t")
	case "page":
		r.endParagraph(false)
		r.flushTable()
		r.b.Add(Block{Kind: PageBreak})
	case "pard":
		r.para = Block{Kind: Paragraph}
		r.inTable = false
		r.listItem = false
	case "intbl":
		r.inTable = true
	case "cell":
		r.endParagraph(true)
		r.row = append(r.row, Cell{Runs: TrimRuns(r.cellRuns), Numeric: LooksNumeric(RunsText(r.cellRuns))})
		r.cellRuns = nil
	case "row":
		if r.table == nil {
			r.table = &TableData{}
		}
		if len(r.row) > 0 {
			r.table.Rows = append(r.table.Rows, r.row)
		}
		r.row = nil
	case "trhdr":
		if r.table == nil {
			r.table = &TableData{}
		}
		if len(r.table.Rows) == r.table.HeaderRows {
			r.table.HeaderRows++
		}
	case "qc":
		r.para.Align = AlignCenter
	case "qr":
		r.para.Align = AlignEnd
	case "qj":
		r.para.Align = AlignJustify
	case "ql":
		r.para.Align = AlignStart
	case "outlinelevel":
		if param >= 0 && param < 6 {
			r.para.Kind, r.para.Level = Heading, param+1
		}
	case "ls":
		r.listItem = true
	case "ilvl":
		r.para.Level = min(max(param, 0), 8)
	case "plain":
		r.state.style = Style{Link: r.state.style.Link}
	case "b":
		r.state.style.Bold = on
	case "i":
		r.state.style.Italic = on
	case "ul", "uld", "uldb", "ulw", "ulth":
		r.state.style.Underline = on
	case "ulnone":
		r.state.style.Underline = false
	case "strike", "striked":
		r.state.style.Strike = on
	case "emdash":
		r.text("—")
	case "endash":
		r.text("–")
	case "bullet":
		r.text("•")
	case "lquote":
		r.text("‘")
	case "rquote":
		r.text("’")
	case "ldblquote":
		r.text("“")
	case "rdblquote":
		r.text("”")
	case "emspace", "enspace", "qmspace":
		r.text(" ")
	}
}

func isKnownDestination(word string) bool {
	switch word {
	case "fldinst", "shppict", "pict", "listtext", "pntext":
		return true
	}
	return false
}

func (r *rtfReader) text(s string) {
	switch {
	case r.state.dest == "pict":
		for _, c := range s {
			if c < 128 && (c >= '0' && c <= '9' || c >= 'a' && c <= 'f' || c >= 'A' && c <= 'F') {
				r.pict.WriteRune(c)
			}
		}
	case r.state.dest == "title":
		r.title.WriteString(s)
	case r.state.dest == "fldinst" && r.state.field != nil:
		r.state.field.instr.WriteString(s)
	case r.state.dest == "listtext" || r.state.dest == "pntext":
		r.listText.WriteString(s)
	case r.state.skip:
	default:
		if r.inTable {
			r.cellRuns = append(r.cellRuns, Run{Text: s, Style: r.state.style})
			return
		}
		r.runs = append(r.runs, Run{Text: s, Style: r.state.style})
	}
}

func (r *rtfReader) endParagraph(inCell bool) {
	if r.inTable || inCell {
		// A paragraph mark inside a cell is a line break in it.
		if !inCell && len(r.cellRuns) > 0 {
			r.cellRuns = append(r.cellRuns, Run{Text: "\n"})
		}
		r.listItem = false
		return
	}
	r.flushTable()
	block := r.para
	block.Runs = TrimRuns(r.runs)
	if r.listItem && block.Kind == Paragraph {
		block.Kind = ListItem
		marker := strings.TrimSpace(r.listText.String())
		if n, err := strconv.Atoi(strings.TrimRight(marker, ".)")); err == nil && n > 0 {
			block.Number = n
		}
	} else if block.Kind != ListItem {
		block.Level = min(block.Level, 6)
		if block.Kind != Heading {
			block.Level = 0
		}
	}
	if len(block.Runs) > 0 || len(r.pictures) == 0 {
		r.b.Add(block)
	}
	for _, picture := range r.pictures {
		r.b.Add(Block{Kind: Image, Image: picture})
	}
	r.pictures = nil
	r.runs = nil
	r.listText.Reset()
	// Paragraph properties stay until \pard, but the list marker is per
	// paragraph.
	r.listItem = false
}

func (r *rtfReader) flushTable() {
	if len(r.row) > 0 {
		if r.table == nil {
			r.table = &TableData{}
		}
		r.table.Rows = append(r.table.Rows, r.row)
		r.row = nil
	}
	if r.table != nil && len(r.table.Rows) > 0 {
		r.b.Add(Block{Kind: Table, Table: r.table})
	}
	r.table = nil
}

// WriteRTF writes the document as Rich Text Format.
func WriteRTF(doc *Document) []byte {
	var out strings.Builder
	out.WriteString(`{\rtf1\ansi\ansicpg1252\deff0\uc1{\fonttbl{\f0\fswiss\fcharset0 Helvetica;}{\f1\fmodern\fcharset0 Courier New;}}{\colortbl;\red31\green95\blue191;\red85\green88\blue79;\red241\green242\blue238;}`)
	if doc.Title != "" {
		out.WriteString(`{\info{\title ` + rtfEscape(doc.Title) + `}}`)
	}
	if doc.Landscape {
		out.WriteString(`\paperw16838\paperh11906\landscape`)
	} else {
		out.WriteString(`\paperw11906\paperh16838`)
	}
	out.WriteString(`\margl1134\margr1134\margt1134\margb1134` + "\n")
	headingSizes := [6]int{40, 32, 28, 24, 22, 22}
	for _, block := range doc.Blocks {
		align := map[Align]string{AlignStart: "", AlignCenter: `\qc`, AlignEnd: `\qr`, AlignJustify: `\qj`}[block.Align]
		switch block.Kind {
		case Heading:
			level := min(max(block.Level, 1), 6)
			fmt.Fprintf(&out, `\pard\plain\outlinelevel%d\sb240\sa120\keepn%s\b\fs%d `, level-1, align, headingSizes[level-1])
			out.WriteString(rtfRuns(block.Runs) + `\par` + "\n")
		case ListItem:
			marker := `\'95`
			if block.Number > 0 {
				marker = strconv.Itoa(block.Number) + "."
			}
			indent := 360 * (block.Level + 2)
			fmt.Fprintf(&out, `\pard\plain\fs22\sa60\fi-360\li%d\tx%d %s\tab `, indent, indent, marker)
			out.WriteString(rtfRuns(block.Runs) + `\par` + "\n")
		case Code:
			out.WriteString(`\pard\plain\f1\fs19\cbpat3 ` + rtfRuns(block.Runs) + `\par` + "\n")
		case Quote:
			out.WriteString(`\pard\plain\fs22\li567\i\cf2 ` + rtfRuns(block.Runs) + `\par` + "\n")
		case Rule:
			out.WriteString(`\pard\plain\brdrb\brdrs\brdrw10\brsp20 \par` + "\n")
		case PageBreak:
			out.WriteString(`\page` + "\n")
		case Table:
			rtfTable(&out, block.Table, doc.Landscape)
		case Image:
			out.WriteString(`\pard\plain` + align + ` ` + rtfPicture(block.Image) + `\par` + "\n")
		default:
			out.WriteString(`\pard\plain\fs22\sa160` + align + ` ` + rtfRuns(block.Runs) + `\par` + "\n")
		}
	}
	out.WriteString("}")
	return []byte(out.String())
}

func rtfTable(out *strings.Builder, t *TableData, landscape bool) {
	if t == nil || len(t.Rows) == 0 {
		return
	}
	cols := max(t.Columns(), 1)
	width := 9638
	if landscape {
		width = 14570
	}
	for r, row := range t.Rows {
		out.WriteString(`\trowd\trgaph108\trleft0`)
		if r < t.HeaderRows {
			out.WriteString(`\trhdr`)
		}
		for c := 1; c <= cols; c++ {
			shade := ""
			if r < t.HeaderRows {
				shade = `\clcbpat3`
			}
			fmt.Fprintf(out, `\clbrdrt\brdrs\brdrw10\clbrdrl\brdrs\brdrw10\clbrdrb\brdrs\brdrw10\clbrdrr\brdrs\brdrw10%s\cellx%d`, shade, width*c/cols)
		}
		out.WriteString("\n")
		for c := 0; c < cols; c++ {
			var cell Cell
			if c < len(row) {
				cell = row[c]
			}
			prefix := `\pard\plain\intbl\fs20 `
			if r < t.HeaderRows {
				prefix = `\pard\plain\intbl\fs20\b `
			} else if cell.Numeric {
				prefix = `\pard\plain\intbl\qr\fs20 `
			}
			out.WriteString(prefix + rtfRuns(cell.Runs) + `\cell` + "\n")
		}
		out.WriteString(`\row` + "\n")
	}
	out.WriteString(`\pard\plain\par` + "\n")
}

func rtfPicture(p *Picture) string {
	p = AsPortable(p)
	if p == nil {
		return ""
	}
	width, height := ShownSize(p, 481)
	pw, ph := PictureSize(p)
	if width <= 0 || pw <= 0 {
		return ""
	}
	kind := `\pngblip`
	if p.MIME == "image/jpeg" {
		kind = `\jpegblip`
	}
	var out strings.Builder
	fmt.Fprintf(&out, `{\pict%s\picw%d\pich%d\picwgoal%d\pichgoal%d `, kind, pw, ph, int(width*20), int(height*20))
	encoded := hex.EncodeToString(p.Data)
	for i := 0; i < len(encoded); i += 128 {
		out.WriteString(encoded[i:min(i+128, len(encoded))] + "\n")
	}
	out.WriteString("}")
	return out.String()
}

func rtfRuns(runs []Run) string {
	var out strings.Builder
	for _, r := range runs {
		if r.Text == "\n" {
			out.WriteString(`\line `)
			continue
		}
		on := ""
		if r.Style.Bold {
			on += `\b`
		}
		if r.Style.Italic {
			on += `\i`
		}
		if r.Style.Underline || r.Style.Link != "" {
			on += `\ul`
		}
		if r.Style.Strike {
			on += `\strike`
		}
		if r.Style.Code {
			on += `\f1`
		}
		text := rtfEscape(r.Text)
		if on != "" {
			text = "{" + on + " " + text + "}"
		}
		if r.Style.Link != "" {
			text = `{\field{\*\fldinst{HYPERLINK "` + rtfEscape(r.Style.Link) + `"}}{\fldrslt{\cf1 ` + text + `}}}`
		}
		out.WriteString(text)
	}
	return out.String()
}

func rtfEscape(s string) string {
	var out strings.Builder
	for _, c := range s {
		switch {
		case c == '\\' || c == '{' || c == '}':
			out.WriteByte('\\')
			out.WriteRune(c)
		case c == '\t':
			out.WriteString(`\tab `)
		case c == '\n':
			out.WriteString(`\line `)
		case c < 0x80:
			out.WriteRune(c)
		case c < 0x10000:
			fmt.Fprintf(&out, `\u%d?`, int16(uint16(c)))
		default:
			// Characters beyond the BMP are written as surrogate pairs.
			c -= 0x10000
			fmt.Fprintf(&out, `\u%d?\u%d?`, int16(uint16(0xD800+(c>>10))), int16(uint16(0xDC00+(c&0x3FF))))
		}
	}
	return out.String()
}
