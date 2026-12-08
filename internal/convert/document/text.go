package document

import (
	"bytes"
	"strconv"
	"strings"
	"unicode/utf16"
	"unicode/utf8"
)

// DecodeText turns bytes of unknown encoding into UTF-8: a UTF-8 or UTF-16
// byte order mark is honoured, valid UTF-8 is kept, anything else is read
// as Windows-1252.
func DecodeText(data []byte) string {
	switch {
	case bytes.HasPrefix(data, []byte{0xEF, 0xBB, 0xBF}):
		return strings.ToValidUTF8(string(data[3:]), "�")
	case bytes.HasPrefix(data, []byte{0xFF, 0xFE}), bytes.HasPrefix(data, []byte{0xFE, 0xFF}):
		little := data[0] == 0xFF
		data = data[2:]
		units := make([]uint16, 0, len(data)/2)
		for i := 0; i+1 < len(data); i += 2 {
			if little {
				units = append(units, uint16(data[i])|uint16(data[i+1])<<8)
			} else {
				units = append(units, uint16(data[i])<<8|uint16(data[i+1]))
			}
		}
		return string(utf16.Decode(units))
	case utf8.Valid(data):
		return string(data)
	}
	return DecodeCP1252(data)
}

var cp1252 = [32]rune{
	0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
	0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178,
}

// DecodeCP1252 reads Windows-1252 text.
func DecodeCP1252(data []byte) string {
	var b strings.Builder
	b.Grow(len(data))
	for _, c := range data {
		b.WriteRune(CP1252Rune(c))
	}
	return b.String()
}

// CP1252Rune is the character of one Windows-1252 byte.
func CP1252Rune(c byte) rune {
	if c >= 0x80 && c < 0xA0 {
		return cp1252[c-0x80]
	}
	return rune(c)
}

func normalizeNewlines(s string) string {
	return strings.ReplaceAll(strings.ReplaceAll(s, "\r\n", "\n"), "\r", "\n")
}

// ReadText reads plain text: blank lines separate paragraphs, single line
// breaks stay, a form feed starts a new page.
func ReadText(data []byte) (*Document, error) {
	text := normalizeNewlines(DecodeText(data))
	b := &Builder{}
	for p, page := range strings.Split(text, "\f") {
		if p > 0 {
			b.Add(Block{Kind: PageBreak})
		}
		for _, para := range strings.Split(page, "\n\n") {
			para = strings.Trim(para, "\n")
			if strings.TrimSpace(para) == "" {
				continue
			}
			b.Add(Block{Kind: Paragraph, Runs: Plain(para)})
		}
	}
	return &b.Doc, b.Err()
}

// WriteText writes the document as plain text.
func WriteText(doc *Document) []byte {
	var out strings.Builder
	sep := func() {
		if out.Len() > 0 {
			out.WriteString("\n")
		}
	}
	for i, block := range doc.Blocks {
		switch block.Kind {
		case PageBreak:
			out.WriteString("\f")
			continue
		case Rule:
			sep()
			out.WriteString(strings.Repeat("-", 40) + "\n")
		case Table:
			sep()
			out.WriteString(textTable(block.Table))
		case Image:
			if block.Image != nil && block.Image.Alt != "" {
				sep()
				out.WriteString("[" + block.Image.Alt + "]\n")
			}
		case ListItem:
			// List items of one list stay together.
			if i == 0 || doc.Blocks[i-1].Kind != ListItem {
				sep()
			}
			out.WriteString(strings.Repeat("  ", block.Level) + listMarker(block) + " " + block.Text() + "\n")
		case Heading:
			sep()
			text := block.Text()
			out.WriteString(text + "\n")
			if block.Level <= 2 {
				char := "="
				if block.Level == 2 {
					char = "-"
				}
				out.WriteString(strings.Repeat(char, max(3, utf8.RuneCountInString(text))) + "\n")
			}
		case Quote:
			sep()
			for _, line := range strings.Split(block.Text(), "\n") {
				out.WriteString("> " + line + "\n")
			}
		default:
			sep()
			out.WriteString(block.Text() + "\n")
		}
	}
	return []byte(out.String())
}

func listMarker(block Block) string {
	if block.Number > 0 {
		return strconv.Itoa(block.Number) + "."
	}
	return "•"
}

// textTable lays a table out in aligned columns.
func textTable(t *TableData) string {
	cols := t.Columns()
	widths := make([]int, cols)
	for _, row := range t.Rows {
		for c, cell := range row {
			widths[c] = min(40, max(widths[c], utf8.RuneCountInString(oneLine(cell.Text()))))
		}
	}
	var out strings.Builder
	for _, row := range t.Rows {
		for c := 0; c < cols; c++ {
			text := ""
			if c < len(row) {
				text = oneLine(row[c].Text())
			}
			if c > 0 {
				out.WriteString("  ")
			}
			out.WriteString(text)
			if c < cols-1 {
				out.WriteString(strings.Repeat(" ", max(0, widths[c]-utf8.RuneCountInString(text))))
			}
		}
		out.WriteString("\n")
	}
	return out.String()
}

func oneLine(s string) string { return strings.Join(strings.Fields(s), " ") }
