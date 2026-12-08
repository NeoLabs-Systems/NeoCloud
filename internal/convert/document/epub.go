package document

import (
	"crypto/sha256"
	"fmt"
	"path"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// E-books (EPUB 2 and 3).

// ReadEPUB reads the chapters of an e-book in reading order.
func ReadEPUB(data []byte) (*Document, error) {
	pkg, err := container.Open(data)
	if err != nil {
		return nil, ErrInvalid
	}
	containerXML, err := pkg.Read("META-INF/container.xml")
	if err != nil {
		return nil, ErrInvalid
	}
	root, err := xmltree.Parse(containerXML)
	if err != nil {
		return nil, ErrInvalid
	}
	rootfiles := root.Find("rootfile")
	if len(rootfiles) == 0 {
		return nil, ErrInvalid
	}
	opfPath := container.Clean(rootfiles[0].Attr("full-path"))
	opfData, err := pkg.Read(opfPath)
	if err != nil {
		return nil, ErrInvalid
	}
	opf, err := xmltree.Parse(opfData)
	if err != nil {
		return nil, ErrInvalid
	}
	b := &Builder{}
	b.Doc.Title = strings.TrimSpace(opf.Path("metadata", "title").InnerText())
	manifest := map[string]string{}
	for _, item := range opf.Path("manifest").All("item") {
		manifest[item.Attr("id")] = container.Resolve(opfPath, item.Attr("href"))
	}
	for i, ref := range opf.Path("spine").All("itemref") {
		if ref.Attr("linear") == "no" {
			continue
		}
		chapter, ok := manifest[ref.Attr("idref")]
		if !ok {
			continue
		}
		page, err := pkg.Read(chapter)
		if err != nil {
			continue
		}
		if i > 0 && len(b.Doc.Blocks) > 0 {
			b.Add(Block{Kind: PageBreak})
		}
		resolve := func(src string) []byte {
			if strings.Contains(src, "://") {
				return nil
			}
			src, _, _ = strings.Cut(src, "#")
			data, _ := pkg.Read(container.Resolve(chapter, src))
			return data
		}
		if err := AppendHTML(b, page, HTMLOptions{Resolve: resolve}); err != nil {
			continue
		}
		if b.Err() != nil {
			break
		}
	}
	// Leading or doubled page breaks from empty chapters are dropped.
	blocks := b.Doc.Blocks[:0]
	for _, block := range b.Doc.Blocks {
		if block.Kind == PageBreak && (len(blocks) == 0 || blocks[len(blocks)-1].Kind == PageBreak) {
			continue
		}
		blocks = append(blocks, block)
	}
	b.Doc.Blocks = blocks
	return &b.Doc, b.Err()
}

type epubChapter struct {
	title  string
	blocks []Block
}

// WriteEPUB writes the document as an EPUB 3 e-book; each top-level heading
// or page break starts a chapter.
func WriteEPUB(doc *Document) ([]byte, error) {
	var chapters []epubChapter
	current := epubChapter{}
	for _, block := range doc.Blocks {
		starts := block.Kind == PageBreak || block.Kind == Heading && block.Level == 1
		if starts && len(current.blocks) > 0 {
			chapters = append(chapters, current)
			current = epubChapter{}
		}
		if block.Kind == PageBreak {
			continue
		}
		if current.title == "" && block.Kind == Heading {
			current.title = strings.TrimSpace(block.Text())
		}
		current.blocks = append(current.blocks, block)
	}
	if len(current.blocks) > 0 || len(chapters) == 0 {
		chapters = append(chapters, current)
	}
	title := doc.Title
	if title == "" {
		title = chapters[0].title
	}
	if title == "" {
		title = "Document"
	}
	type media struct{ name, mime string }
	var images []media
	pkg := container.NewWriter()
	pkg.Store("mimetype", []byte("application/epub+zip"))
	pkg.AddString("META-INF/container.xml", `<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`)
	hash := sha256.New()
	var nav, ncx strings.Builder
	for i, chapter := range chapters {
		name := fmt.Sprintf("chapter%03d.xhtml", i+1)
		label := chapter.title
		if label == "" {
			label = title
			if len(chapters) > 1 {
				label += " " + strconv.Itoa(i+1)
			}
		}
		var body strings.Builder
		WriteHTMLBody(&body, chapter.blocks, HTMLOutput{XHTML: true, NoPageBreaks: true, Picture: func(_ int, p *Picture) string {
			p = AsPortable(p)
			if p == nil {
				return ""
			}
			file := "images/image" + strconv.Itoa(len(images)+1) + ImageExt(p.MIME)
			images = append(images, media{name: file, mime: p.MIME})
			pkg.Add("OEBPS/"+file, p.Data)
			return file
		}})
		page := `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"><head><meta charset="utf-8"/><title>` + xmltree.Escape(label) + `</title><link rel="stylesheet" type="text/css" href="style.css"/></head><body>
` + body.String() + `</body></html>`
		hash.Write([]byte(page))
		pkg.AddString("OEBPS/"+name, page)
		nav.WriteString(`<li><a href="` + name + `">` + xmltree.Escape(label) + `</a></li>`)
		fmt.Fprintf(&ncx, `<navPoint id="p%d" playOrder="%d"><navLabel><text>%s</text></navLabel><content src="%s"/></navPoint>`, i+1, i+1, xmltree.Escape(label), name)
	}
	id := fmt.Sprintf("urn:uuid:%x", hash.Sum(nil)[:16])
	pkg.AddString("OEBPS/style.css", htmlCSS)
	pkg.AddString("OEBPS/nav.xhtml", `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"><head><meta charset="utf-8"/><title>`+xmltree.Escape(title)+`</title></head><body><nav epub:type="toc" id="toc"><h1>`+xmltree.Escape(title)+`</h1><ol>`+nav.String()+`</ol></nav></body></html>`)
	pkg.AddString("OEBPS/toc.ncx", `<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1"><head><meta name="dtb:uid" content="`+id+`"/></head><docTitle><text>`+xmltree.Escape(title)+`</text></docTitle><navMap>`+ncx.String()+`</navMap></ncx>`)
	var manifest, spine strings.Builder
	manifest.WriteString(`<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/><item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/><item id="css" href="style.css" media-type="text/css"/>`)
	for i := range chapters {
		fmt.Fprintf(&manifest, `<item id="c%d" href="chapter%03d.xhtml" media-type="application/xhtml+xml"/>`, i+1, i+1)
		fmt.Fprintf(&spine, `<itemref idref="c%d"/>`, i+1)
	}
	for i, image := range images {
		fmt.Fprintf(&manifest, `<item id="i%d" href="%s" media-type="%s"/>`, i+1, path.Clean(image.name), image.mime)
	}
	pkg.AddString("OEBPS/content.opf", `<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="uid"><metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="uid">`+id+`</dc:identifier><dc:title>`+xmltree.Escape(title)+`</dc:title><dc:language>en</dc:language><meta property="dcterms:modified">2020-01-01T00:00:00Z</meta></metadata><manifest>`+manifest.String()+`</manifest><spine toc="ncx">`+spine.String()+`</spine></package>`)
	return pkg.Bytes()
}
