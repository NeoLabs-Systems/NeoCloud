package document

import (
	"encoding/base64"
	"regexp"
	"strconv"
	"strings"
	"unicode"
)

// Markdown in the CommonMark/GitHub flavour as far as documents need it:
// headings, paragraphs, emphasis, code, links, lists, quotes, rules, pipe
// tables and pictures given as data: addresses.

var (
	mdATX       = regexp.MustCompile(`^(#{1,6})(?:\s+(.*?))?\s*#*\s*$`)
	mdRuleRe    = regexp.MustCompile(`^ {0,3}(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})$`)
	mdBulletRe  = regexp.MustCompile(`^([ \t]*)([-*+])[ \t]+(.*)$`)
	mdNumberRe  = regexp.MustCompile(`^([ \t]*)(\d{1,9})[.)][ \t]+(.*)$`)
	mdFence     = regexp.MustCompile("^ {0,3}(`{3,}|~{3,})")
	mdTableSep  = regexp.MustCompile(`^\s*\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)*\|?\s*$`)
	mdImageOnly = regexp.MustCompile(`^!\[([^\]]*)\]\(([^)\s]+)(?:\s+"[^"]*")?\)$`)
	mdTask      = regexp.MustCompile(`^\[([ xX])\]\s+`)
	mdSetext1   = regexp.MustCompile(`^=+\s*$`)
	mdSetext2   = regexp.MustCompile(`^-+\s*$`)
)

func indentWidth(s string) int {
	width := 0
	for _, r := range s {
		if r == '\t' {
			width += 4
		} else {
			width++
		}
	}
	return width
}

// ReadMarkdown reads Markdown text.
func ReadMarkdown(data []byte) (*Document, error) {
	lines := strings.Split(normalizeNewlines(DecodeText(data)), "\n")
	b := &Builder{}
	var para []string
	flush := func() {
		if len(para) == 0 {
			return
		}
		b.Add(Block{Kind: Paragraph, Runs: TrimRuns(mdParagraphRuns(para))})
		para = nil
	}
	for i := 0; i < len(lines); i++ {
		if b.Err() != nil {
			break
		}
		line := lines[i]
		trimmed := strings.TrimSpace(line)
		switch {
		case trimmed == "":
			flush()
		case mdFence.MatchString(line):
			flush()
			fence := mdFence.FindStringSubmatch(line)[1]
			var code []string
			for i++; i < len(lines); i++ {
				if strings.HasPrefix(strings.TrimSpace(lines[i]), fence[:3]) && strings.Trim(strings.TrimSpace(lines[i]), string(fence[0])) == "" {
					break
				}
				code = append(code, lines[i])
			}
			b.Add(Block{Kind: Code, Runs: Styled(strings.Join(code, "\n"), Style{Code: true})})
		case mdATX.MatchString(trimmed) && indentWidth(line[:len(line)-len(strings.TrimLeft(line, " \t"))]) < 4:
			flush()
			m := mdATX.FindStringSubmatch(trimmed)
			b.Add(Block{Kind: Heading, Level: len(m[1]), Runs: ParseInline(m[2])})
		case len(para) > 0 && mdSetext1.MatchString(trimmed):
			b.Add(Block{Kind: Heading, Level: 1, Runs: ParseInline(strings.Join(para, " "))})
			para = nil
		case len(para) > 0 && mdSetext2.MatchString(trimmed):
			b.Add(Block{Kind: Heading, Level: 2, Runs: ParseInline(strings.Join(para, " "))})
			para = nil
		case mdRuleRe.MatchString(line):
			flush()
			b.Add(Block{Kind: Rule})
		case strings.HasPrefix(trimmed, ">"):
			flush()
			var quote []string
			for ; i < len(lines) && strings.HasPrefix(strings.TrimSpace(lines[i]), ">"); i++ {
				quote = append(quote, strings.TrimPrefix(strings.TrimPrefix(strings.TrimSpace(lines[i]), ">"), " "))
			}
			i--
			b.Add(Block{Kind: Quote, Runs: TrimRuns(mdParagraphRuns(quote))})
		case mdBulletRe.MatchString(line) || mdNumberRe.MatchString(line):
			flush()
			i = readMarkdownList(b, lines, i) - 1
		case strings.Contains(line, "|") && i+1 < len(lines) && mdTableSep.MatchString(lines[i+1]) && strings.Contains(lines[i+1], "-"):
			flush()
			table := &TableData{HeaderRows: 1}
			table.Rows = append(table.Rows, mdTableRow(line))
			for i += 2; i < len(lines) && strings.Contains(lines[i], "|") && strings.TrimSpace(lines[i]) != ""; i++ {
				table.Rows = append(table.Rows, mdTableRow(lines[i]))
			}
			i--
			b.Add(Block{Kind: Table, Table: table})
		case len(para) == 0 && mdImageOnly.MatchString(trimmed):
			m := mdImageOnly.FindStringSubmatch(trimmed)
			if picture := dataPicture(m[2], m[1]); picture != nil {
				b.Add(Block{Kind: Image, Image: picture})
			} else if m[1] != "" {
				b.Add(Block{Kind: Paragraph, Runs: Plain(m[1])})
			}
		default:
			para = append(para, line)
		}
	}
	flush()
	doc := &b.Doc
	return doc, b.Err()
}

// readMarkdownList reads list items from line i and returns the index of
// the first line after the list.
func readMarkdownList(b *Builder, lines []string, i int) int {
	var indents []int
	level := func(indent int) int {
		for len(indents) > 0 && indent < indents[len(indents)-1] {
			indents = indents[:len(indents)-1]
		}
		if len(indents) == 0 || indent > indents[len(indents)-1]+1 {
			indents = append(indents, indent)
		}
		return min(len(indents)-1, 8)
	}
	var current *Block
	var text []string
	emit := func() {
		if current != nil {
			current.Runs = TrimRuns(mdParagraphRuns(text))
			b.Add(*current)
		}
		current, text = nil, nil
	}
	for ; i < len(lines); i++ {
		line := lines[i]
		if m := mdBulletRe.FindStringSubmatch(line); m != nil && !mdRuleRe.MatchString(line) {
			emit()
			item := m[3]
			if task := mdTask.FindStringSubmatch(item); task != nil {
				mark := "☐ "
				if task[1] != " " {
					mark = "☑ "
				}
				item = mark + item[len(task[0]):]
			}
			current, text = &Block{Kind: ListItem, Level: level(indentWidth(m[1]))}, []string{item}
			continue
		}
		if m := mdNumberRe.FindStringSubmatch(line); m != nil {
			emit()
			n, _ := strconv.Atoi(m[2])
			current, text = &Block{Kind: ListItem, Level: level(indentWidth(m[1])), Number: max(1, n)}, []string{m[3]}
			continue
		}
		trimmed := strings.TrimSpace(line)
		if trimmed == "" {
			// A blank line ends the list unless an indented line follows.
			if i+1 < len(lines) && (mdBulletRe.MatchString(lines[i+1]) || mdNumberRe.MatchString(lines[i+1]) || indentWidth(lines[i+1][:len(lines[i+1])-len(strings.TrimLeft(lines[i+1], " \t"))]) >= 2 && strings.TrimSpace(lines[i+1]) != "") {
				continue
			}
			break
		}
		if current != nil && (indentWidth(line[:len(line)-len(strings.TrimLeft(line, " \t"))]) >= 2 || !startsBlock(trimmed)) {
			text = append(text, trimmed)
			continue
		}
		break
	}
	emit()
	return i
}

func startsBlock(trimmed string) bool {
	return strings.HasPrefix(trimmed, "#") || strings.HasPrefix(trimmed, ">") || mdFence.MatchString(trimmed) || mdRuleRe.MatchString(trimmed)
}

func mdTableRow(line string) []Cell {
	line = strings.TrimSpace(line)
	line = strings.TrimPrefix(line, "|")
	if strings.HasSuffix(line, "|") && !strings.HasSuffix(line, `\|`) {
		line = line[:len(line)-1]
	}
	var cells []Cell
	var cur strings.Builder
	for i := 0; i < len(line); i++ {
		switch {
		case line[i] == '\\' && i+1 < len(line) && line[i+1] == '|':
			cur.WriteByte('|')
			i++
		case line[i] == '|':
			cells = append(cells, mdCell(cur.String()))
			cur.Reset()
		default:
			cur.WriteByte(line[i])
		}
	}
	return append(cells, mdCell(cur.String()))
}

func mdCell(text string) Cell {
	text = strings.TrimSpace(text)
	text = strings.ReplaceAll(text, "<br>", "\n")
	return Cell{Runs: ParseInline(text), Numeric: LooksNumeric(text)}
}

// LooksNumeric reports whether text reads as a number or amount.
func LooksNumeric(text string) bool {
	text = strings.TrimSpace(text)
	if text == "" {
		return false
	}
	digits := 0
	for _, r := range text {
		switch {
		case unicode.IsDigit(r):
			digits++
		case strings.ContainsRune("+-.,%  €$£¥'eE()", r):
		default:
			return false
		}
	}
	return digits > 0
}

func dataPicture(src, alt string) *Picture {
	if !strings.HasPrefix(src, "data:image/") {
		return nil
	}
	comma := strings.IndexByte(src, ',')
	if comma < 0 || !strings.Contains(src[:comma], ";base64") {
		return nil
	}
	data, err := base64.StdEncoding.DecodeString(src[comma+1:])
	if err != nil || len(data) == 0 {
		return nil
	}
	mime := SniffImageMIME(data)
	if mime == "" {
		return nil
	}
	return &Picture{Data: data, MIME: mime, Alt: alt}
}

// mdParagraphRuns joins the lines of a paragraph; a line ending in two
// spaces or a backslash breaks the line.
func mdParagraphRuns(lines []string) []Run {
	var runs []Run
	for i, line := range lines {
		hard := strings.HasSuffix(line, "  ") || strings.HasSuffix(line, `\`)
		line = strings.TrimSpace(strings.TrimSuffix(line, `\`))
		runs = append(runs, ParseInline(line)...)
		if i < len(lines)-1 {
			if hard {
				runs = append(runs, Run{Text: "\n"})
			} else {
				runs = append(runs, Run{Text: " "})
			}
		}
	}
	return Normalize(runs)
}

// ParseInline reads Markdown emphasis, code, links and escapes.
func ParseInline(text string) []Run {
	p := inlineParser{src: text}
	p.parse(Style{}, 0, 0)
	return Normalize(p.out)
}

type inlineParser struct {
	src   string
	pos   int
	out   []Run
	depth int
}

func (p *inlineParser) emit(text string, style Style) {
	if text != "" {
		p.out = append(p.out, Run{Text: text, Style: style})
	}
}

// parse reads until the closing delimiter (or the end when close is 0).
func (p *inlineParser) parse(style Style, close byte, closeLen int) bool {
	p.depth++
	defer func() { p.depth-- }()
	var plain strings.Builder
	flush := func() { p.emit(plain.String(), style); plain.Reset() }
	for p.pos < len(p.src) {
		c := p.src[p.pos]
		rest := p.src[p.pos:]
		switch {
		case c == '\\' && p.pos+1 < len(p.src) && strings.IndexByte("\\`*_{}[]()#+-.!|~<>", p.src[p.pos+1]) >= 0:
			plain.WriteByte(p.src[p.pos+1])
			p.pos += 2
		case c == '`':
			ticks := len(rest) - len(strings.TrimLeft(rest, "`"))
			end := strings.Index(rest[ticks:], rest[:ticks])
			if end < 0 {
				plain.WriteString(rest[:ticks])
				p.pos += ticks
				continue
			}
			flush()
			code := style
			code.Code = true
			p.emit(strings.TrimSpace(rest[ticks:ticks+end]), code)
			p.pos += 2*ticks + end
		case close != 0 && p.closes(close, closeLen):
			flush()
			p.pos += closeLen
			return true
		case (c == '*' || c == '_' || c == '~') && p.depth < 16 && p.opens(c):
			length := p.delimiterLength(c)
			inner := style
			switch {
			case c == '~':
				inner.Strike = true
			case length >= 2:
				inner.Bold = true
			default:
				inner.Italic = true
			}
			save, saveOut := p.pos, len(p.out)
			flush()
			p.pos += length
			if !p.parse(inner, c, length) {
				// No closing delimiter: the characters were literal.
				p.out = p.out[:saveOut]
				p.pos = save + length
				plain.WriteString(p.src[save : save+length])
			}
		case c == '!' && strings.HasPrefix(rest, "!["):
			if label, _, n := linkAt(rest[1:]); n > 0 {
				plain.WriteString(label)
				p.pos += 1 + n
				continue
			}
			plain.WriteByte(c)
			p.pos++
		case c == '[':
			if label, target, n := linkAt(rest); n > 0 {
				flush()
				linked := style
				linked.Link = target
				sub := inlineParser{src: label, depth: p.depth}
				sub.parse(linked, 0, 0)
				p.out = append(p.out, sub.out...)
				p.pos += n
				continue
			}
			plain.WriteByte(c)
			p.pos++
		case c == '<' && (strings.HasPrefix(rest, "<http://") || strings.HasPrefix(rest, "<https://") || strings.HasPrefix(rest, "<mailto:")):
			end := strings.IndexByte(rest, '>')
			if end < 0 {
				plain.WriteByte(c)
				p.pos++
				continue
			}
			flush()
			linked := style
			linked.Link = rest[1:end]
			p.emit(strings.TrimPrefix(rest[1:end], "mailto:"), linked)
			p.pos += end + 1
		case c == '<' && (strings.HasPrefix(rest, "<br>") || strings.HasPrefix(rest, "<br/>") || strings.HasPrefix(rest, "<br />")):
			flush()
			p.out = append(p.out, Run{Text: "\n"})
			p.pos += strings.IndexByte(rest, '>') + 1
		default:
			plain.WriteByte(c)
			p.pos++
		}
	}
	flush()
	return close == 0
}

func (p *inlineParser) delimiterLength(c byte) int {
	n := 0
	for p.pos+n < len(p.src) && p.src[p.pos+n] == c && n < 2 {
		n++
	}
	return n
}

// opens: a delimiter run followed by a non-space; '_' not inside a word.
func (p *inlineParser) opens(c byte) bool {
	n := p.delimiterLength(c)
	if c == '~' && n < 2 {
		return false
	}
	next := p.pos + n
	if next >= len(p.src) || p.src[next] == ' ' || p.src[next] == '\t' {
		return false
	}
	if c == '_' && p.pos > 0 && isWordByte(p.src[p.pos-1]) {
		return false
	}
	return true
}

func (p *inlineParser) closes(c byte, length int) bool {
	if p.src[p.pos] != c || p.pos == 0 || p.src[p.pos-1] == ' ' || p.delimiterLength(c) != length {
		return false
	}
	if after := p.pos + length; c == '_' && after < len(p.src) && isWordByte(p.src[after]) {
		return false
	}
	return true
}

func isWordByte(c byte) bool {
	return c >= '0' && c <= '9' || c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' || c >= 0x80
}

// linkAt reads "[label](target)" at the start of s.
func linkAt(s string) (label, target string, n int) {
	depth := 0
	for i := 0; i < len(s); i++ {
		switch s[i] {
		case '\\':
			i++
		case '[':
			depth++
		case ']':
			depth--
			if depth == 0 {
				if i+1 >= len(s) || s[i+1] != '(' {
					return "", "", 0
				}
				end := strings.IndexByte(s[i+2:], ')')
				if end < 0 {
					return "", "", 0
				}
				target = strings.TrimSpace(s[i+2 : i+2+end])
				if sp := strings.IndexAny(target, " \t"); sp >= 0 {
					target = target[:sp]
				}
				return s[1:i], strings.Trim(target, "<>"), i + 3 + end
			}
		}
	}
	return "", "", 0
}

// WriteMarkdown writes the document as Markdown.
func WriteMarkdown(doc *Document) []byte {
	var out strings.Builder
	prev := Kind(-1)
	for _, block := range doc.Blocks {
		if out.Len() > 0 && !(block.Kind == ListItem && prev == ListItem) {
			out.WriteString("\n")
		}
		prev = block.Kind
		switch block.Kind {
		case Heading:
			out.WriteString(strings.Repeat("#", min(max(block.Level, 1), 6)) + " " + mdRuns(block.Runs, true) + "\n")
		case ListItem:
			marker := "-"
			if block.Number > 0 {
				marker = strconv.Itoa(block.Number) + "."
			}
			out.WriteString(strings.Repeat("   ", block.Level) + marker + " " + mdRuns(block.Runs, true) + "\n")
		case Code:
			out.WriteString("```\n" + block.Text() + "\n```\n")
		case Quote:
			for _, line := range strings.Split(mdRuns(block.Runs, false), "\n") {
				out.WriteString("> " + line + "\n")
			}
		case Rule:
			out.WriteString("---\n")
		case PageBreak:
			out.WriteString("<div style=\"page-break-after: always\"></div>\n")
		case Table:
			out.WriteString(mdTable(block.Table))
		case Image:
			if block.Image != nil {
				out.WriteString("![" + mdEscape(block.Image.Alt) + "](data:" + block.Image.MIME + ";base64," + base64.StdEncoding.EncodeToString(block.Image.Data) + ")\n")
			}
		default:
			out.WriteString(mdRuns(block.Runs, false) + "\n")
		}
	}
	return []byte(out.String())
}

func mdTable(t *TableData) string {
	if t == nil || len(t.Rows) == 0 {
		return ""
	}
	cols := t.Columns()
	var out strings.Builder
	row := func(cells []Cell) {
		out.WriteString("|")
		for c := 0; c < cols; c++ {
			text := ""
			if c < len(cells) {
				text = strings.ReplaceAll(strings.ReplaceAll(mdRuns(cells[c].Runs, true), "|", `\|`), "\n", "<br>")
			}
			out.WriteString(" " + text + " |")
		}
		out.WriteString("\n")
	}
	row(t.Rows[0])
	out.WriteString("|" + strings.Repeat(" --- |", cols) + "\n")
	for _, r := range t.Rows[1:] {
		row(r)
	}
	return out.String()
}

var mdSpecial = strings.NewReplacer(`\`, `\\`, "`", "\\`", "*", `\*`, "_", `\_`, "[", `\[`, "]", `\]`, "<", `\<`)

func mdEscape(s string) string { return mdSpecial.Replace(s) }

// mdRuns writes styled runs; oneLine turns line breaks into spaces.
func mdRuns(runs []Run, oneLine bool) string {
	var out strings.Builder
	for _, r := range runs {
		if r.Text == "\n" {
			if oneLine {
				out.WriteString(" ")
			} else {
				out.WriteString("  \n")
			}
			continue
		}
		text := r.Text
		if r.Style.Code {
			if strings.Contains(text, "`") {
				text = "`` " + text + " ``"
			} else {
				text = "`" + text + "`"
			}
		} else {
			text = mdEscape(text)
		}
		// Emphasis may not start or end with space: move it outside.
		lead := text[:len(text)-len(strings.TrimLeft(text, " "))]
		trail := text[len(strings.TrimRight(text, " ")):]
		core := strings.TrimSpace(text)
		if core != "" && !r.Style.Code {
			if r.Style.Strike {
				core = "~~" + core + "~~"
			}
			if r.Style.Italic {
				core = "*" + core + "*"
			}
			if r.Style.Bold {
				core = "**" + core + "**"
			}
		}
		if r.Style.Link != "" && core != "" {
			core = "[" + core + "](" + strings.ReplaceAll(r.Style.Link, ")", "%29") + ")"
		}
		out.WriteString(lead + core + trail)
	}
	return out.String()
}
