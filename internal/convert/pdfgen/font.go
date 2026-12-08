package pdfgen

import (
	"fmt"
	"slices"
	"strings"
	"sync"
	"unicode/utf16"

	"github.com/NeoLabs-Systems/neocloud/internal/fontdata"
	"golang.org/x/image/font/sfnt"
	"golang.org/x/image/math/fixed"
)

type face struct {
	name     string
	data     []byte
	sfnt     *sfnt.Font
	unitsPer float64
	ascent   float64 // in em
	descent  float64
	bbox     [4]int
	capH     int
}

var faces = sync.OnceValue(func() [2]*face {
	load := func(name string, data []byte) *face {
		parsed, err := sfnt.Parse(data)
		if err != nil {
			panic("pdfgen: bundled font is damaged: " + err.Error())
		}
		f := &face{name: name, data: data, sfnt: parsed, unitsPer: float64(parsed.UnitsPerEm())}
		var buf sfnt.Buffer
		ppem := fixed.Int26_6(parsed.UnitsPerEm()) << 6
		scale := func(v fixed.Int26_6) int { return int(float64(v) / 64 * 1000 / f.unitsPer) }
		if m, err := parsed.Metrics(&buf, ppem, 0); err == nil {
			f.ascent, f.descent = float64(scale(m.Ascent))/1000, float64(scale(m.Descent))/1000
			f.capH = scale(m.CapHeight)
		}
		if b, err := parsed.Bounds(&buf, ppem, 0); err == nil {
			// sfnt reports y growing downwards.
			f.bbox = [4]int{scale(b.Min.X), -scale(b.Max.Y), scale(b.Max.X), -scale(b.Min.Y)}
		}
		return f
	}
	return [2]*face{load("NotoSans-Regular", fontdata.NotoSansRegular), load("NotoSans-Bold", fontdata.NotoSansBold)}
})

// font is a face as used in one document.
type font struct {
	face     *face
	resource string
	id       int
	buffer   sfnt.Buffer
	glyphs   map[rune]sfnt.GlyphIndex
	advances map[sfnt.GlyphIndex]float64
	used     map[sfnt.GlyphIndex]rune
}

func newFont(f *face, resource string, id int) *font {
	return &font{face: f, resource: resource, id: id, glyphs: map[rune]sfnt.GlyphIndex{},
		advances: map[sfnt.GlyphIndex]float64{}, used: map[sfnt.GlyphIndex]rune{}}
}

func (f *font) glyph(r rune) sfnt.GlyphIndex {
	if g, ok := f.glyphs[r]; ok {
		return g
	}
	g, err := f.face.sfnt.GlyphIndex(&f.buffer, r)
	if err != nil {
		g = 0
	}
	f.glyphs[r] = g
	return g
}

// has reports whether the face draws a character.
func (f *font) has(r rune) bool { return f.glyph(r) != 0 }

// advance is a glyph's width in thousandths of the font size.
func (f *font) advance(g sfnt.GlyphIndex) float64 {
	if w, ok := f.advances[g]; ok {
		return w
	}
	ppem := fixed.Int26_6(f.face.sfnt.UnitsPerEm()) << 6
	units, err := f.face.sfnt.GlyphAdvance(&f.buffer, g, ppem, 0)
	w := 0.0
	if err == nil {
		w = float64(units) / 64 * 1000 / f.face.unitsPer
	}
	f.advances[g] = w
	return w
}

func (f *font) width(s string, size float64) float64 {
	total := 0.0
	for _, r := range s {
		total += f.advance(f.glyph(r))
	}
	return total * size / 1000
}

// encode writes text as glyph ids for Identity-H.
func (f *font) encode(s string) string {
	var out strings.Builder
	out.WriteByte('<')
	for _, r := range s {
		g := f.glyph(r)
		if _, ok := f.used[g]; !ok {
			f.used[g] = r
		}
		fmt.Fprintf(&out, "%04X", g)
	}
	out.WriteByte('>')
	return out.String()
}

// embed writes the font's objects once the document is laid out.
func (f *font) embed(w *writer) {
	glyphs := make([]sfnt.GlyphIndex, 0, len(f.used))
	for g := range f.used {
		glyphs = append(glyphs, g)
	}
	slices.Sort(glyphs)
	var widths strings.Builder
	for _, g := range glyphs {
		fmt.Fprintf(&widths, "%d [%s] ", g, num(f.advance(g)))
	}
	file := w.stream(fmt.Sprintf("/Length1 %d", len(f.face.data)), f.face.data)
	descriptor := w.add(fmt.Sprintf("<< /Type /FontDescriptor /FontName /%s /Flags 32 /FontBBox [%d %d %d %d] /ItalicAngle 0 /Ascent %d /Descent %d /CapHeight %d /StemV 80 /FontFile2 %s >>",
		f.face.name, f.face.bbox[0], f.face.bbox[1], f.face.bbox[2], f.face.bbox[3], int(f.face.ascent*1000), -int(f.face.descent*1000), f.face.capH, ref(file)))
	descendant := w.add(fmt.Sprintf("<< /Type /Font /Subtype /CIDFontType2 /BaseFont /%s /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> /FontDescriptor %s /CIDToGIDMap /Identity /DW 1000 /W [%s] >>",
		f.face.name, ref(descriptor), widths.String()))
	var cmap strings.Builder
	cmap.WriteString("/CIDInit /ProcSet findresource begin\n12 dict begin\nbegincmap\n/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n/CMapName /Adobe-Identity-UCS def\n/CMapType 2 def\n1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n")
	for start := 0; start < len(glyphs); start += 100 {
		chunk := glyphs[start:min(start+100, len(glyphs))]
		fmt.Fprintf(&cmap, "%d beginbfchar\n", len(chunk))
		for _, g := range chunk {
			fmt.Fprintf(&cmap, "<%04X> <", g)
			for _, unit := range utf16.Encode([]rune{f.used[g]}) {
				fmt.Fprintf(&cmap, "%04X", unit)
			}
			cmap.WriteString(">\n")
		}
		cmap.WriteString("endbfchar\n")
	}
	cmap.WriteString("endcmap\nCMapName currentdict /CMap defineresource pop\nend\nend\n")
	toUnicode := w.stream("", []byte(cmap.String()))
	w.set(f.id, fmt.Sprintf("<< /Type /Font /Subtype /Type0 /BaseFont /%s /Encoding /Identity-H /DescendantFonts [%s] /ToUnicode %s >>",
		f.face.name, ref(descendant), ref(toUnicode)))
}
