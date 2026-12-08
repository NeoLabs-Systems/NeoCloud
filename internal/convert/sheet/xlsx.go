package sheet

import (
	"fmt"
	"math"
	"regexp"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
	"github.com/NeoLabs-Systems/neocloud/internal/convert/xmltree"
)

// Excel workbooks (.xlsx). Values are read as Excel last calculated them;
// formulas are not evaluated and formatting beyond dates and percentages is
// not kept.

func rels(pkg *container.Reader, part string) map[string]string {
	out := map[string]string{}
	dir, file := "", part
	if i := strings.LastIndexByte(part, '/'); i >= 0 {
		dir, file = part[:i+1], part[i+1:]
	}
	data, err := pkg.Read(dir + "_rels/" + file + ".rels")
	if err != nil {
		return out
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return out
	}
	for _, rel := range root.All("Relationship") {
		out[rel.Attr("Id")] = container.Resolve(part, rel.Attr("Target"))
	}
	return out
}

var (
	dateCode   = regexp.MustCompile(`(?i)[dmyhs]`)
	codeQuoted = regexp.MustCompile(`"[^"]*"|\[[^\]]*\]|\\.`)
)

type cellFormat struct{ date, percent bool }

func readFormats(pkg *container.Reader, part string) []cellFormat {
	data, err := pkg.Read(part)
	if err != nil {
		return nil
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return nil
	}
	codes := map[int]string{}
	for _, f := range root.Path("numFmts").All("numFmt") {
		id, _ := strconv.Atoi(f.Attr("numFmtId"))
		codes[id] = f.Attr("formatCode")
	}
	var formats []cellFormat
	for _, xf := range root.Path("cellXfs").All("xf") {
		id, _ := strconv.Atoi(xf.Attr("numFmtId"))
		var f cellFormat
		switch {
		case id >= 14 && id <= 22 || id >= 45 && id <= 47:
			f.date = true
		case id == 9 || id == 10:
			f.percent = true
		default:
			if code, ok := codes[id]; ok {
				// Text in quotes and [colour] or [$-locale] parts do not count.
				plain := codeQuoted.ReplaceAllString(code, "")
				f.date = dateCode.MatchString(plain) && !strings.EqualFold(plain, "general")
				f.percent = strings.Contains(plain, "%")
			}
		}
		formats = append(formats, f)
	}
	return formats
}

// tidy rounds away binary noise (0.1+0.2) and writes the shortest form.
func tidy(n float64) string {
	rounded, err := strconv.ParseFloat(strconv.FormatFloat(n, 'g', 15, 64), 64)
	if err != nil {
		rounded = n
	}
	return strconv.FormatFloat(rounded, 'f', -1, 64)
}

// excelDate turns a serial day number into an ISO date or date-time.
func excelDate(serial float64, base1904 bool) string {
	epoch := time.Date(1899, 12, 30, 0, 0, 0, 0, time.UTC)
	if base1904 {
		epoch = time.Date(1904, 1, 1, 0, 0, 0, 0, time.UTC)
	}
	if serial < 0 || serial > 2958466 {
		return tidy(serial)
	}
	t := epoch.Add(time.Duration(math.Round(serial*86400)) * time.Second)
	if t.Hour() == 0 && t.Minute() == 0 && t.Second() == 0 {
		return t.Format("2006-01-02")
	}
	if serial < 1 {
		return t.Format("15:04:05")
	}
	return t.Format("2006-01-02 15:04:05")
}

// ReadXLSX reads an Excel workbook.
func ReadXLSX(data []byte) (*Workbook, error) {
	pkg, err := container.Open(data)
	if err != nil {
		return nil, ErrInvalid
	}
	workbookPart := "xl/workbook.xml"
	if raw, err := pkg.Read("_rels/.rels"); err == nil {
		if root, err := xmltree.Parse(raw); err == nil {
			for _, rel := range root.All("Relationship") {
				if strings.HasSuffix(rel.Attr("Type"), "/officeDocument") {
					workbookPart = container.Clean(rel.Attr("Target"))
				}
			}
		}
	}
	raw, err := pkg.Read(workbookPart)
	if err != nil {
		return nil, ErrInvalid
	}
	workbook, err := xmltree.Parse(raw)
	if err != nil {
		return nil, ErrInvalid
	}
	links := rels(pkg, workbookPart)
	var shared []string
	var formats []cellFormat
	for _, target := range links {
		switch {
		case strings.HasSuffix(target, "sharedStrings.xml"):
			shared = readShared(pkg, target)
		case strings.HasSuffix(target, "styles.xml"):
			formats = readFormats(pkg, target)
		}
	}
	base1904 := workbook.Child("workbookPr").Attr("date1904") == "1" || workbook.Child("workbookPr").Attr("date1904") == "true"
	w := &Workbook{}
	for _, entry := range workbook.Path("sheets").All("sheet") {
		if entry.Attr("state") == "veryHidden" {
			continue
		}
		target, ok := links[entry.AttrNS("relationships", "id")]
		if !ok {
			continue
		}
		raw, err := pkg.Read(target)
		if err != nil {
			continue
		}
		root, err := xmltree.Parse(raw)
		if err != nil {
			return nil, ErrInvalid
		}
		s := &Sheet{Name: entry.Attr("name")}
		if err := readSheetData(s, root.Child("sheetData"), shared, formats, base1904, w.cells); err != nil {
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

func readShared(pkg *container.Reader, part string) []string {
	data, err := pkg.Read(part)
	if err != nil {
		return nil
	}
	root, err := xmltree.Parse(data)
	if err != nil {
		return nil
	}
	var out []string
	for _, si := range root.All("si") {
		var b strings.Builder
		for _, n := range si.Children {
			switch n.Name {
			case "t":
				b.WriteString(n.InnerText())
			case "r":
				b.WriteString(n.Child("t").InnerText())
			}
		}
		out = append(out, b.String())
	}
	return out
}

func readSheetData(s *Sheet, data *xmltree.Node, shared []string, formats []cellFormat, base1904 bool, used int) error {
	if data == nil {
		return nil
	}
	cells := used
	next := 0
	for _, row := range data.All("row") {
		index := next
		if r, err := strconv.Atoi(row.Attr("r")); err == nil && r >= 1 && r <= MaxRows {
			index = r - 1
		}
		next = index + 1
		var values []Cell
		col := 0
		for _, c := range row.All("c") {
			if x, _, ok := ParseReference(c.Attr("r")); ok {
				col = x
			}
			cell := xlsxValue(c, shared, formats, base1904)
			if cell.Kind != Empty {
				if col >= MaxColumns {
					return ErrTooLarge
				}
				cells += col + 1 - len(values)
				if cells > MaxCells {
					return ErrTooLarge
				}
				for len(values) < col {
					values = append(values, Cell{})
				}
				values = append(values, cell)
			}
			col++
		}
		if len(values) == 0 {
			continue
		}
		cells += index - len(s.Rows)
		if cells > MaxCells {
			return ErrTooLarge
		}
		for len(s.Rows) < index {
			s.Rows = append(s.Rows, nil)
		}
		s.Rows = append(s.Rows, values)
	}
	return nil
}

func xlsxValue(c *xmltree.Node, shared []string, formats []cellFormat, base1904 bool) Cell {
	v := c.Child("v").InnerText()
	switch c.Attr("t") {
	case "s":
		i, err := strconv.Atoi(v)
		if err != nil || i < 0 || i >= len(shared) {
			return Cell{}
		}
		return TextCell(shared[i])
	case "inlineStr":
		return TextCell(c.Child("is").InnerText())
	case "str", "e":
		return TextCell(v)
	case "b":
		if v == "1" {
			return Cell{Kind: Bool, Text: "TRUE"}
		}
		return Cell{Kind: Bool, Text: "FALSE"}
	case "d":
		return Cell{Kind: Date, Text: strings.TrimSuffix(v, "T00:00:00")}
	}
	if v == "" {
		return Cell{}
	}
	n, err := strconv.ParseFloat(v, 64)
	if err != nil {
		return TextCell(v)
	}
	style, _ := strconv.Atoi(c.Attr("s"))
	if style >= 0 && style < len(formats) {
		if formats[style].date {
			return Cell{Kind: Date, Number: n, Text: excelDate(n, base1904)}
		}
		if formats[style].percent {
			return Cell{Kind: Number, Number: n, Text: tidy(n*100) + "%"}
		}
	}
	return Cell{Kind: Number, Number: n, Text: tidy(n)}
}

// isoSerial turns an ISO date or date-time into Excel's serial number.
func isoSerial(text string) (float64, bool) {
	for _, layout := range []string{"2006-01-02", "2006-01-02 15:04:05", "2006-01-02T15:04:05", "2006-01-02T15:04:05Z07:00"} {
		if t, err := time.Parse(layout, text); err == nil {
			epoch := time.Date(1899, 12, 30, 0, 0, 0, 0, time.UTC)
			return t.UTC().Sub(epoch).Seconds() / 86400, true
		}
	}
	return 0, false
}

// WriteXLSX writes the workbook as an Excel workbook.
func WriteXLSX(w *Workbook) ([]byte, error) {
	pkg := container.NewWriter()
	var types, sheets, workbookRels strings.Builder
	used := map[string]bool{}
	sheetList := w.Sheets
	if len(sheetList) == 0 {
		sheetList = []*Sheet{{Name: "Sheet1"}}
	}
	for i, s := range sheetList {
		n := i + 1
		fmt.Fprintf(&types, `<Override PartName="/xl/worksheets/sheet%d.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>`, n)
		fmt.Fprintf(&sheets, `<sheet name="%s" sheetId="%d" r:id="rId%d"/>`, xmltree.Escape(SafeName(s.Name, i, used)), n, n)
		fmt.Fprintf(&workbookRels, `<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet%d.xml"/>`, n, n)
		pkg.AddString(fmt.Sprintf("xl/worksheets/sheet%d.xml", n), xlsxSheet(s, i == 0))
	}
	styles := len(sheetList) + 1
	fmt.Fprintf(&workbookRels, `<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>`, styles)
	pkg.AddString("[Content_Types].xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>`+types.String()+`</Types>`)
	pkg.AddString("_rels/.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>`)
	pkg.AddString("docProps/core.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:creator>NeoCloud</dc:creator></cp:coreProperties>`)
	pkg.AddString("xl/workbook.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><bookViews><workbookView/></bookViews><sheets>`+sheets.String()+`</sheets></workbook>`)
	pkg.AddString("xl/_rels/workbook.xml.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">`+workbookRels.String()+`</Relationships>`)
	pkg.AddString("xl/styles.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy-mm-dd hh:mm:ss"/></numFmts><fonts count="2"><font><sz val="11"/><name val="Calibri"/><family val="2"/></font><font><b/><sz val="11"/><name val="Calibri"/><family val="2"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="14" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/><xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>`)
	return pkg.Bytes()
}

func xlsxSheet(s *Sheet, selected bool) string {
	var out strings.Builder
	out.WriteString(`<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">`)
	if selected {
		out.WriteString(`<sheetViews><sheetView workbookViewId="0" tabSelected="1"/></sheetViews>`)
	}
	header := looksLikeHeader(s)
	// Columns as wide as their longest value, within reason.
	if cols := s.Columns(); cols > 0 {
		out.WriteString("<cols>")
		for c := 0; c < cols; c++ {
			width := 8
			for _, row := range s.Rows[:min(len(s.Rows), 500)] {
				if c < len(row) {
					width = max(width, min(60, utf8.RuneCountInString(row[c].Text)+2))
				}
			}
			fmt.Fprintf(&out, `<col min="%d" max="%d" width="%d" customWidth="1"/>`, c+1, c+1, width)
		}
		out.WriteString("</cols>")
	}
	out.WriteString("<sheetData>")
	for r, row := range s.Rows {
		if len(row) == 0 {
			continue
		}
		fmt.Fprintf(&out, `<row r="%d">`, r+1)
		for c, cell := range row {
			ref := ColumnName(c) + strconv.Itoa(r+1)
			style := ""
			if header && r == 0 {
				style = ` s="3"`
			}
			switch cell.Kind {
			case Empty:
				continue
			case Number:
				fmt.Fprintf(&out, `<c r="%s"%s><v>%s</v></c>`, ref, style, strconv.FormatFloat(cell.Number, 'g', -1, 64))
			case Bool:
				v := "0"
				if cell.Text == "TRUE" {
					v = "1"
				}
				fmt.Fprintf(&out, `<c r="%s" t="b"%s><v>%s</v></c>`, ref, style, v)
			case Date:
				if serial, ok := isoSerial(cell.Text); ok {
					s := ` s="1"`
					if strings.Contains(cell.Text, ":") {
						s = ` s="2"`
					}
					fmt.Fprintf(&out, `<c r="%s"%s><v>%s</v></c>`, ref, s, strconv.FormatFloat(serial, 'g', -1, 64))
					continue
				}
				fallthrough
			default:
				fmt.Fprintf(&out, `<c r="%s" t="inlineStr"%s><is><t xml:space="preserve">%s</t></is></c>`, ref, style, xmltree.Escape(cell.Text))
			}
		}
		out.WriteString("</row>")
	}
	out.WriteString("</sheetData></worksheet>")
	return out.String()
}
