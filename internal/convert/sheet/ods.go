package sheet

import (
	"errors"
	"fmt"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// OpenDocument spreadsheets (.ods).

// ReadODS reads an OpenDocument spreadsheet.
func ReadODS(data []byte) (*Workbook, error) {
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
	w := &Workbook{}
	for _, table := range root.Path("body", "spreadsheet").All("table") {
		s := &Sheet{Name: table.Attr("name")}
		if err := readODSRows(s, table, w.cells); err != nil {
			return nil, err
		}
		if err := w.Add(s); err != nil {
			return nil, err
		}
	}
	if len(w.Sheets) == 0 {
		return nil, ErrInvalid
	}
	return w, nil
}

// readODSRows expands repeated rows and cells, but only as far as values
// follow: files repeat empty cells to the sheet's edge.
func readODSRows(s *Sheet, table *xmltree.Node, used int) error {
	cells := used
	pendingRows := 0
	var walk func(*xmltree.Node) error
	walk = func(parent *xmltree.Node) error {
		for _, n := range parent.Children {
			switch n.Name {
			case "table-header-rows", "table-rows", "table-row-group":
				if err := walk(n); err != nil {
					return err
				}
			case "table-row":
				repeat := repeated(n.Attr("number-rows-repeated"), MaxRows)
				row, err := readODSRow(n, &cells)
				if err != nil {
					return err
				}
				if len(row) == 0 {
					pendingRows = min(pendingRows+repeat, MaxRows+1)
					continue
				}
				if len(s.Rows)+pendingRows+repeat > MaxRows {
					return ErrTooLarge
				}
				for ; pendingRows > 0; pendingRows-- {
					s.Rows = append(s.Rows, nil)
				}
				for i := 0; i < repeat; i++ {
					cells += len(row)
					if cells > MaxCells {
						return ErrTooLarge
					}
					s.Rows = append(s.Rows, row)
				}
			}
		}
		return nil
	}
	return walk(table)
}

// repeated reads a repeat count. One past the limit stands for any larger
// count, so that sums of them cannot overflow.
func repeated(value string, limit int) int {
	n, err := strconv.Atoi(value)
	if err != nil {
		if errors.Is(err, strconv.ErrRange) && !strings.HasPrefix(value, "-") {
			return limit + 1
		}
		return 1
	}
	if n < 1 {
		return 1
	}
	return min(n, limit+1)
}

func readODSRow(row *xmltree.Node, cells *int) ([]Cell, error) {
	var out []Cell
	pending := 0
	for _, c := range row.Children {
		if c.Name != "table-cell" && c.Name != "covered-table-cell" {
			continue
		}
		repeat := repeated(c.Attr("number-columns-repeated"), MaxColumns)
		cell := odsValue(c)
		if cell.Kind == Empty {
			pending = min(pending+repeat, MaxColumns+1)
			continue
		}
		if len(out)+pending+repeat > MaxColumns {
			return nil, ErrTooLarge
		}
		*cells += pending + repeat
		if *cells > MaxCells {
			return nil, ErrTooLarge
		}
		for ; pending > 0; pending-- {
			out = append(out, Cell{})
		}
		for i := 0; i < repeat; i++ {
			out = append(out, cell)
		}
	}
	return out, nil
}

func odsValue(c *xmltree.Node) Cell {
	var lines []string
	for _, p := range c.All("p") {
		lines = append(lines, p.InnerText())
	}
	text := strings.Join(lines, "\n")
	switch c.Attr("value-type") {
	case "float", "currency":
		if n, err := strconv.ParseFloat(c.Attr("value"), 64); err == nil {
			return Cell{Kind: Number, Number: n, Text: tidy(n)}
		}
	case "percentage":
		if n, err := strconv.ParseFloat(c.Attr("value"), 64); err == nil {
			return Cell{Kind: Number, Number: n, Text: tidy(n*100) + "%"}
		}
	case "date":
		value := strings.TrimSuffix(c.Attr("date-value"), "T00:00:00")
		return Cell{Kind: Date, Text: strings.Replace(value, "T", " ", 1)}
	case "time":
		return Cell{Kind: Text, Text: text}
	case "boolean":
		if c.Attr("boolean-value") == "true" {
			return Cell{Kind: Bool, Text: "TRUE"}
		}
		return Cell{Kind: Bool, Text: "FALSE"}
	}
	return TextCell(text)
}

// WriteODS writes the workbook as an OpenDocument spreadsheet.
func WriteODS(w *Workbook) ([]byte, error) {
	var body strings.Builder
	used := map[string]bool{}
	for i, s := range w.Sheets {
		header := looksLikeHeader(s)
		fmt.Fprintf(&body, `<table:table table:name="%s">`, xmltree.Escape(SafeName(s.Name, i, used)))
		if cols := s.Columns(); cols > 0 {
			fmt.Fprintf(&body, `<table:table-column table:number-columns-repeated="%d"/>`, cols)
		}
		for r, row := range s.Rows {
			body.WriteString("<table:table-row>")
			for _, cell := range row {
				style := ""
				if header && r == 0 {
					style = ` table:style-name="Head"`
				}
				switch cell.Kind {
				case Empty:
					body.WriteString("<table:table-cell/>")
				case Number:
					fmt.Fprintf(&body, `<table:table-cell%s office:value-type="float" office:value="%s"><text:p>%s</text:p></table:table-cell>`, style, strconv.FormatFloat(cell.Number, 'g', -1, 64), xmltree.Escape(cell.Text))
				case Bool:
					fmt.Fprintf(&body, `<table:table-cell%s office:value-type="boolean" office:boolean-value="%t"><text:p>%s</text:p></table:table-cell>`, style, cell.Text == "TRUE", cell.Text)
				case Date:
					if _, ok := isoSerial(cell.Text); ok {
						fmt.Fprintf(&body, `<table:table-cell%s office:value-type="date" office:date-value="%s"><text:p>%s</text:p></table:table-cell>`, style, strings.Replace(cell.Text, " ", "T", 1), xmltree.Escape(cell.Text))
						continue
					}
					fallthrough
				default:
					fmt.Fprintf(&body, `<table:table-cell%s office:value-type="string">`, style)
					for _, line := range strings.Split(cell.Text, "\n") {
						body.WriteString("<text:p>" + xmltree.Escape(line) + "</text:p>")
					}
					body.WriteString("</table:table-cell>")
				}
			}
			body.WriteString("</table:table-row>")
		}
		body.WriteString("</table:table>")
	}
	if len(w.Sheets) == 0 {
		body.WriteString(`<table:table table:name="Sheet1"><table:table-row><table:table-cell/></table:table-row></table:table>`)
	}
	pkg := container.NewWriter()
	pkg.Store("mimetype", []byte("application/vnd.oasis.opendocument.spreadsheet"))
	pkg.AddString("META-INF/manifest.xml", `<?xml version="1.0" encoding="UTF-8"?>
<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0" manifest:version="1.3"><manifest:file-entry manifest:full-path="/" manifest:version="1.3" manifest:media-type="application/vnd.oasis.opendocument.spreadsheet"/><manifest:file-entry manifest:full-path="content.xml" manifest:media-type="text/xml"/></manifest:manifest>`)
	pkg.AddString("content.xml", `<?xml version="1.0" encoding="UTF-8"?>
<office:document-content xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" office:version="1.3"><office:automatic-styles><style:style style:name="Head" style:family="table-cell"><style:text-properties fo:font-weight="bold"/></style:style></office:automatic-styles><office:body><office:spreadsheet>`+body.String()+`</office:spreadsheet></office:body></office:document-content>`)
	return pkg.Bytes()
}
