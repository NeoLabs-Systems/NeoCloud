package pdfgen

import (
	"context"
	"errors"
	"fmt"
	"math"
	"slices"
	"strconv"
	"strings"
	"unicode"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
	"golang.org/x/text/unicode/norm"
)

// MaxPages bounds the length of a PDF that is laid out.
const MaxPages = 10_000

// ErrTooLarge is returned for a document that would pass MaxPages.
var ErrTooLarge = errors.New("pdfgen: the document is too long")

const (
	a4Width  = 595.28
	a4Height = 841.89
	margin   = 56.7 // 2 cm
	bodySize = 10.5
	leading  = 1.42
	// italicSkew slants text: the fonts have no italic.
	italicSkew = 0.2126 // tan 12°
)

var headingSizes = [6]float64{20, 16, 13.5, 12, 11, 10.5}

type page struct {
	content strings.Builder
	annots  []string
	images  map[string]int
	started bool // anything drawn below the top margin
}

type renderer struct {
	ctx           context.Context
	w             *writer
	regular, bold *font
	pages         []*page
	cur           *page
	width, height float64
	left, right   float64
	top, bottom   float64
	y             float64
	images        int
}

// Render lays the document out on A4 pages (landscape when it asks).
func Render(ctx context.Context, doc *document.Document) ([]byte, error) {
	r := newRenderer(ctx, doc.Landscape)
	for _, block := range doc.Blocks {
		if err := r.check(); err != nil {
			return nil, err
		}
		r.block(block)
	}
	if err := r.check(); err != nil {
		return nil, err
	}
	return r.finish(doc.Title), nil
}

func newRenderer(ctx context.Context, landscape bool) *renderer {
	r := &renderer{ctx: ctx, w: &writer{}, width: a4Width, height: a4Height}
	if landscape {
		r.width, r.height = a4Height, a4Width
	}
	r.left, r.right, r.top, r.bottom = margin, r.width-margin, r.height-margin, margin
	all := faces()
	r.regular = newFont(all[0], "F1", r.w.reserve())
	r.bold = newFont(all[1], "F2", r.w.reserve())
	r.newPage()
	return r
}

func (r *renderer) check() error {
	if len(r.pages) > MaxPages {
		return ErrTooLarge
	}
	return r.ctx.Err()
}

func (r *renderer) newPage() {
	r.cur = &page{images: map[string]int{}}
	r.pages = append(r.pages, r.cur)
	r.y = r.top
}

// room makes sure height fits below the cursor, starting a page if not.
func (r *renderer) room(height float64) {
	if r.y-height < r.bottom && r.cur.started {
		r.newPage()
	}
}

func (r *renderer) space(points float64) {
	if r.cur.started {
		r.y -= points
	}
}

func (r *renderer) op(format string, args ...any) {
	fmt.Fprintf(&r.cur.content, format, args...)
	r.cur.content.WriteByte('\n')
}

// ----- text --------------------------------------------------------------

type piece struct {
	text   string
	style  document.Style
	font   *font
	size   float64
	width  float64
	space  bool
	broken bool // a hard line break
}

type line struct {
	pieces []piece
	width  float64
	size   float64
	last   bool // the paragraph's last line (not justified)
}

// sanitize keeps what the fonts can draw: other characters become "?",
// control characters are dropped and tabs become spaces.
func (r *renderer) sanitize(text string, code bool) string {
	text = norm.NFC.String(text)
	var out strings.Builder
	for _, c := range text {
		switch {
		case c == '\t':
			if code {
				out.WriteString("    ")
			} else {
				out.WriteByte(' ')
			}
		case c == ' ' || c == ' ' || c == ' ':
			out.WriteByte(' ')
		case c < 0x20 || c >= 0x7f && c < 0xa0 || c == 0x200b || c == 0xfeff || c == 0xad || unicode.Is(unicode.Mn, c) && !r.regular.has(c):
		case r.regular.has(c) && r.bold.has(c):
			out.WriteRune(c)
		default:
			out.WriteByte('?')
		}
	}
	return out.String()
}

// pieces splits runs into words and spaces measured in their style.
func (r *renderer) pieces(runs []document.Run, size float64, forceBold bool) []piece {
	var out []piece
	for _, run := range runs {
		if run.Text == "\n" {
			out = append(out, piece{broken: true, size: size})
			continue
		}
		style := run.Style
		if forceBold {
			style.Bold = true
		}
		f := r.regular
		if style.Bold {
			f = r.bold
		}
		s := size
		if style.Code {
			s = size * 0.92
		}
		text := r.sanitize(run.Text, style.Code)
		for len(text) > 0 {
			i := strings.IndexByte(text, ' ')
			switch {
			case i == 0:
				j := len(text) - len(strings.TrimLeft(text, " "))
				out = append(out, piece{text: text[:j], style: style, font: f, size: s, width: f.width(text[:j], s), space: true})
				text = text[j:]
			case i < 0:
				out = append(out, piece{text: text, style: style, font: f, size: s, width: f.width(text, s)})
				text = ""
			default:
				out = append(out, piece{text: text[:i], style: style, font: f, size: s, width: f.width(text[:i], s)})
				text = text[i:]
			}
		}
	}
	return out
}

// wrap breaks pieces into lines no wider than maxWidth; words longer than
// a line are split between characters.
func wrap(pieces []piece, maxWidth, size float64) []line {
	// A hair of slack: a column sized to exactly its widest word must not
	// split that word over a rounding error.
	maxWidth += 0.01
	var lines []line
	cur := line{size: size}
	var pending []piece
	push := func(last bool) {
		cur.last = last
		lines = append(lines, cur)
		cur = line{size: size}
		pending = nil
	}
	for _, p := range pieces {
		switch {
		case p.broken:
			push(true)
		case p.space:
			if len(cur.pieces) > 0 {
				pending = append(pending, p)
			}
		default:
			spaceWidth := 0.0
			for _, s := range pending {
				spaceWidth += s.width
			}
			if len(cur.pieces) > 0 && cur.width+spaceWidth+p.width > maxWidth {
				push(false)
				spaceWidth = 0
			}
			if p.width > maxWidth {
				for _, chunk := range splitWord(p, maxWidth-cur.width) {
					if len(cur.pieces) > 0 && cur.width+chunk.width > maxWidth {
						push(false)
					}
					cur.pieces = append(cur.pieces, chunk)
					cur.width += chunk.width
					cur.size = math.Max(cur.size, chunk.size)
				}
				continue
			}
			cur.pieces = append(cur.pieces, pending...)
			cur.pieces = append(cur.pieces, p)
			cur.width += spaceWidth + p.width
			cur.size = math.Max(cur.size, p.size)
			pending = nil
		}
	}
	if len(cur.pieces) > 0 || len(lines) == 0 {
		push(true)
	}
	return lines
}

// splitWord cuts a word into pieces that fit: the first into room, the
// rest into full lines.
func splitWord(p piece, room float64) []piece {
	var out []piece
	runes := []rune(p.text)
	start, width := 0, 0.0
	limit := room
	if limit < p.size*2 {
		limit = p.size * 1e6 // nothing fits beside: start on a new line
	}
	for i, c := range runes {
		w := p.font.width(string(c), p.size)
		if width+w > limit && i > start {
			chunk := p
			chunk.text, chunk.width = string(runes[start:i]), width
			out = append(out, chunk)
			start, width = i, 0
		}
		width += w
	}
	chunk := p
	chunk.text, chunk.width = string(runes[start:]), width
	return append(out, chunk)
}

// drawLine draws a line with its baseline at y.
func (r *renderer) drawLine(l line, x, y, maxWidth float64, align document.Align, colour colour) {
	extra := 0.0
	switch align {
	case document.AlignCenter:
		x += (maxWidth - l.width) / 2
	case document.AlignEnd:
		x += maxWidth - l.width
	case document.AlignJustify:
		if !l.last {
			spaces := 0
			for _, p := range l.pieces {
				if p.space {
					spaces++
				}
			}
			if spaces > 0 && l.width > maxWidth*0.75 {
				extra = (maxWidth - l.width) / float64(spaces)
			}
		}
	}
	// Words of one style with the spaces between them are drawn as one
	// string, unless justification spreads them.
	for i := 0; i < len(l.pieces); {
		p := l.pieces[i]
		if p.space {
			x += p.width + extra
			i++
			continue
		}
		text, width := p.text, p.width
		j := i + 1
		for extra == 0 && j+1 < len(l.pieces) && l.pieces[j].space && sameRun(p, l.pieces[j]) && !l.pieces[j+1].space && sameRun(p, l.pieces[j+1]) {
			text += l.pieces[j].text + l.pieces[j+1].text
			width += l.pieces[j].width + l.pieces[j+1].width
			j += 2
		}
		r.drawText(p, text, x, y, width, colour)
		x += width
		i = j
	}
}

func sameRun(a, b piece) bool { return a.style == b.style && a.size == b.size && a.font == b.font }

func (r *renderer) drawText(p piece, text string, x, y, width float64, c colour) {
	if text == "" {
		return
	}
	r.cur.started = true
	style := p.style
	if style.Link != "" {
		c = linkInk
	}
	if style.Code {
		r.op("%s %s %s %s %s re f", codeFill.fill(), num(x-1.5), num(y-p.size*0.28), num(width+3), num(p.size*1.2))
	}
	skew := 0.0
	if style.Italic {
		skew = italicSkew
	}
	r.op("BT /%s %s Tf %s 1 0 %s 1 %s %s Tm %s Tj ET", p.font.resource, num(p.size), c.fill(), num(skew), num(x), num(y), p.font.encode(text))
	if style.Underline || style.Link != "" {
		r.op("%s %s w %s %s m %s %s l S", c.stroke(), num(p.size*0.06), num(x), num(y-p.size*0.12), num(x+width), num(y-p.size*0.12))
	}
	if style.Strike {
		r.op("%s %s w %s %s m %s %s l S", c.stroke(), num(p.size*0.06), num(x), num(y+p.size*0.28), num(x+width), num(y+p.size*0.28))
	}
	if link := strings.TrimSpace(style.Link); strings.HasPrefix(link, "http://") || strings.HasPrefix(link, "https://") || strings.HasPrefix(link, "mailto:") {
		r.cur.annots = append(r.cur.annots, fmt.Sprintf("<< /Type /Annot /Subtype /Link /Rect [%s %s %s %s] /Border [0 0 0] /A << /S /URI /URI %s >> >>",
			num(x), num(y-p.size*0.25), num(x+width), num(y+p.size*0.85), literal(link)))
	}
}

// paragraph flows text between left and right, starting pages as needed.
func (r *renderer) paragraph(runs []document.Run, size float64, left, right float64, align document.Align, c colour, bold bool, decorate func(top, bottom float64)) {
	maxWidth := right - left
	lines := wrap(r.pieces(runs, size, bold), maxWidth, size)
	for _, l := range lines {
		height := l.size * leading
		r.room(height)
		top := r.y
		baseline := top - height/2 - 0.28*l.size
		if decorate != nil {
			decorate(top, top-height)
		}
		r.drawLine(l, left, baseline, maxWidth, align, c)
		r.cur.started = true
		r.y -= height
	}
}

// ----- blocks ------------------------------------------------------------

func (r *renderer) block(b document.Block) {
	switch b.Kind {
	case document.Heading:
		level := min(max(b.Level, 1), 6)
		size := headingSizes[level-1]
		r.space(size * 0.7)
		// A heading never ends a page: keep room for a few lines after it.
		r.room(size*leading*2 + bodySize*leading*3)
		r.paragraph(b.Runs, size, r.left, r.right, b.Align, ink, true, nil)
		r.y -= size * 0.25
	case document.ListItem:
		indent := 16.0 * float64(b.Level+1)
		marker := "•"
		if b.Level%2 == 1 {
			marker = "–"
		}
		if b.Number > 0 {
			marker = strconv.Itoa(b.Number) + "."
		}
		first := true
		r.paragraph(b.Runs, bodySize, r.left+indent+4, r.right, document.AlignStart, ink, false, func(top, bottom float64) {
			if !first {
				return
			}
			first = false
			width := r.regular.width(marker, bodySize)
			baseline := top - (top-bottom)/2 - 0.28*bodySize
			r.op("BT /%s %s Tf %s 1 0 0 1 %s %s Tm %s Tj ET", r.regular.resource, num(bodySize), ink.fill(), num(r.left+indent-width-2), num(baseline), r.regular.encode(marker))
		})
		r.y -= 2
	case document.Quote:
		r.space(2)
		runs := make([]document.Run, len(b.Runs))
		for i, run := range b.Runs {
			run.Style.Italic = true
			runs[i] = run
		}
		r.paragraph(runs, bodySize, r.left+14, r.right, b.Align, muted, false, func(top, bottom float64) {
			r.op("%s %s %s %s %s re f", quoteRule.fill(), num(r.left+2), num(bottom), num(2.2), num(top-bottom))
		})
		r.y -= 6
	case document.Code:
		size := 9.0
		runs := make([]document.Run, len(b.Runs))
		for i, run := range b.Runs {
			run.Style.Code = false
			runs[i] = run
		}
		r.space(2)
		r.paragraph(runs, size, r.left+8, r.right-8, document.AlignStart, ink, false, func(top, bottom float64) {
			r.op("%s %s %s %s %s re f", codeFill.fill(), num(r.left), num(bottom), num(r.right-r.left), num(top-bottom))
		})
		r.y -= 8
	case document.Rule:
		r.space(6)
		r.room(8)
		r.op("%s 0.6 w %s %s m %s %s l S", ruleInk.stroke(), num(r.left), num(r.y), num(r.right), num(r.y))
		r.cur.started = true
		r.y -= 8
	case document.PageBreak:
		if r.cur.started {
			r.newPage()
		}
	case document.Table:
		r.table(b.Table)
	case document.Image:
		r.image(b.Image, b.Align)
	default:
		if len(b.Runs) == 0 {
			r.space(bodySize * leading * 0.6)
			return
		}
		r.paragraph(b.Runs, bodySize, r.left, r.right, b.Align, ink, false, nil)
		r.y -= bodySize * 0.55
	}
}

func (r *renderer) image(p *document.Picture, align document.Align) {
	if p == nil {
		return
	}
	r.images++
	name := "Im" + strconv.Itoa(r.images)
	x, err := embedImage(r.ctx, r.w, name, p.Data)
	if err != nil {
		return
	}
	width, height := p.Width, p.Height
	if width <= 0 || height <= 0 {
		width, height = float64(x.width)*0.75, float64(x.height)*0.75
	}
	maxW, maxH := r.right-r.left, r.top-r.bottom
	scale := math.Min(1, math.Min(maxW/width, maxH/height))
	width, height = width*scale, height*scale
	r.room(height + 4)
	left := r.left
	switch align {
	case document.AlignCenter:
		left += (maxW - width) / 2
	case document.AlignEnd:
		left += maxW - width
	}
	r.cur.images[name] = x.id
	r.op("q %s 0 0 %s %s %s cm /%s Do Q", num(width), num(height), num(left), num(r.y-height), name)
	r.cur.started = true
	r.y -= height + 8
}

// ----- tables ------------------------------------------------------------

type tableCell struct {
	lines   []line
	numeric bool
}

func (r *renderer) table(t *document.TableData) {
	if t == nil || len(t.Rows) == 0 {
		return
	}
	cols := t.Columns()
	if cols == 0 {
		return
	}
	size := math.Max(6, math.Min(9.5, 9.5-0.35*float64(cols-5)))
	pad := math.Max(2.5, size*0.4)
	avail := r.right - r.left
	natural, least := make([]float64, cols), make([]float64, cols)
	measured := make([][][]piece, len(t.Rows))
	for i, row := range t.Rows {
		measured[i] = make([][]piece, cols)
		for c := 0; c < cols && c < len(row); c++ {
			pieces := r.pieces(row[c].Runs, size, i < t.HeaderRows)
			measured[i][c] = pieces
			lineWidth := 0.0
			for _, p := range pieces {
				if p.broken {
					natural[c] = math.Max(natural[c], lineWidth)
					lineWidth = 0
					continue
				}
				lineWidth += p.width
				if !p.space {
					least[c] = math.Max(least[c], math.Min(p.width, avail/4))
				}
			}
			natural[c] = math.Max(natural[c], lineWidth)
		}
	}
	widths := make([]float64, cols)
	sumNatural, sumLeast := 0.0, 0.0
	for c := range natural {
		natural[c] = math.Min(natural[c], avail*0.6) + 2*pad
		least[c] = math.Max(least[c]+2*pad, size*2)
		natural[c] = math.Max(natural[c], least[c])
		sumNatural += natural[c]
		sumLeast += least[c]
	}
	for c := range widths {
		switch {
		case sumNatural <= avail:
			widths[c] = natural[c]
		case sumLeast <= avail:
			widths[c] = least[c] + (natural[c]-least[c])*(avail-sumLeast)/(sumNatural-sumLeast)
		default:
			widths[c] = least[c] * avail / sumLeast
		}
	}
	lineHeight := size * 1.3
	maxLines := max(1, int((r.top-r.bottom-4*pad-lineHeight*3)/lineHeight))
	layout := func(i int) ([]tableCell, float64) {
		cells := make([]tableCell, cols)
		height := 0.0
		for c := 0; c < cols; c++ {
			cells[c].lines = wrap(measured[i][c], widths[c]-2*pad, size)
			if len(cells[c].lines) > maxLines {
				cells[c].lines = cells[c].lines[:maxLines]
			}
			if c < len(t.Rows[i]) {
				cells[c].numeric = t.Rows[i][c].Numeric
			}
			height = math.Max(height, float64(len(cells[c].lines))*lineHeight)
		}
		return cells, height + 2*pad
	}
	drawRow := func(i int, cells []tableCell, height float64) {
		header := i < t.HeaderRows
		x := r.left
		top := r.y
		for c := 0; c < cols; c++ {
			if header {
				r.op("%s %s %s %s %s re f", headFill.fill(), num(x), num(top-height), num(widths[c]), num(height))
			}
			r.op("%s 0.5 w %s %s %s %s re S", ruleInk.stroke(), num(x), num(top-height), num(widths[c]), num(height))
			align := document.AlignStart
			if cells[c].numeric && !header {
				align = document.AlignEnd
			}
			lineTop := top - pad
			for _, l := range cells[c].lines {
				baseline := lineTop - lineHeight/2 - 0.28*size
				r.drawLine(l, x+pad, baseline, widths[c]-2*pad, align, ink)
				lineTop -= lineHeight
			}
			x += widths[c]
		}
		r.cur.started = true
		r.y -= height
	}
	r.space(4)
	for i := range t.Rows {
		if r.ctx.Err() != nil || len(r.pages) > MaxPages {
			return
		}
		cells, height := layout(i)
		if r.y-height < r.bottom && r.cur.started {
			r.newPage()
			// Header rows are repeated on every page of the table.
			if i >= t.HeaderRows {
				for h := 0; h < t.HeaderRows; h++ {
					headerCells, headerHeight := layout(h)
					drawRow(h, headerCells, headerHeight)
				}
			}
		}
		drawRow(i, cells, height)
	}
	r.y -= 10
}

// ----- output ------------------------------------------------------------

func (r *renderer) finish(title string) []byte {
	pagesID := r.w.reserve()
	total := len(r.pages)
	if total > 1 {
		for i, p := range r.pages {
			label := strconv.Itoa(i+1) + " / " + strconv.Itoa(total)
			width := r.regular.width(label, 8)
			fmt.Fprintf(&p.content, "BT /%s 8 Tf %s 1 0 0 1 %s %s Tm %s Tj ET\n", r.regular.resource, muted.fill(), num((r.width-width)/2), num(margin/2), r.regular.encode(label))
		}
	}
	// Only fonts that drew something are embedded.
	var fonts strings.Builder
	for _, f := range []*font{r.regular, r.bold} {
		if len(f.used) > 0 {
			fonts.WriteString("/" + f.resource + " " + ref(f.id) + " ")
			f.embed(r.w)
		} else {
			r.w.set(f.id, "null")
		}
	}
	var kids []string
	for _, p := range r.pages {
		content := r.w.stream("", []byte(p.content.String()))
		var xobjects strings.Builder
		names := make([]string, 0, len(p.images))
		for name := range p.images {
			names = append(names, name)
		}
		slices.Sort(names)
		for _, name := range names {
			xobjects.WriteString("/" + name + " " + ref(p.images[name]) + " ")
		}
		resources := fmt.Sprintf("<< /Font << %s>> /XObject << %s>> >>", fonts.String(), xobjects.String())
		annots := ""
		if len(p.annots) > 0 {
			var ids []string
			for _, a := range p.annots {
				ids = append(ids, ref(r.w.add(a)))
			}
			annots = " /Annots [" + strings.Join(ids, " ") + "]"
		}
		kids = append(kids, ref(r.w.add(fmt.Sprintf("<< /Type /Page /Parent %s /MediaBox [0 0 %s %s] /Resources %s /Contents %s%s >>",
			ref(pagesID), num(r.width), num(r.height), resources, ref(content), annots))))
	}
	r.w.set(pagesID, fmt.Sprintf("<< /Type /Pages /Kids [%s] /Count %d >>", strings.Join(kids, " "), len(kids)))
	catalog := r.w.add(fmt.Sprintf("<< /Type /Catalog /Pages %s >>", ref(pagesID)))
	info := "<< /Producer (NeoCloud) "
	if title = strings.TrimSpace(title); title != "" {
		info += "/Title " + textString(title) + " "
	}
	infoID := r.w.add(info + ">>")
	return r.w.bytes(catalog, infoID)
}

// ImagePDF puts one picture on an A4 page turned to match it.
func ImagePDF(ctx context.Context, data []byte) ([]byte, error) {
	width, height := pictureSize(ctx, data)
	if width <= 0 || height <= 0 {
		return nil, errors.New("pdfgen: the picture could not be read")
	}
	r := newRenderer(ctx, width > height)
	x, err := embedImage(ctx, r.w, "Im1", data)
	if err != nil {
		return nil, err
	}
	inset := 28.35 // 1 cm
	w, h := float64(x.width), float64(x.height)
	scale := math.Min((r.width-2*inset)/w, (r.height-2*inset)/h)
	w, h = w*scale, h*scale
	r.cur.images["Im1"] = x.id
	r.op("q %s 0 0 %s %s %s cm /Im1 Do Q", num(w), num(h), num((r.width-w)/2), num((r.height-h)/2))
	return r.finish(""), nil
}
