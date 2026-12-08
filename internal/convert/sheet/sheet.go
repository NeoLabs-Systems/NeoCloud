// Package sheet is the format-neutral model of spreadsheets: workbooks of
// named sheets holding a grid of values. Readers and writers for CSV, TSV,
// Excel (.xlsx) and OpenDocument (.ods) meet in it, and it turns into a
// document of tables for formats that have no cells (PDF, Word, HTML).
package sheet

import (
	"errors"
	"strconv"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
)

const (
	MaxCells   = 5_000_000
	MaxColumns = 16_384
	MaxRows    = 1_048_576
	MaxSheets  = 256
	// MaxDocumentCells bounds what is laid out as tables on pages.
	MaxDocumentCells = 300_000
)

var (
	ErrInvalid  = errors.New("sheet: the file is damaged or not of this format")
	ErrTooLarge = errors.New("sheet: too large to convert")
)

// Kind is a cell value's type.
type Kind int

const (
	Empty Kind = iota
	Text
	Number
	Bool
	Date
)

// Cell is one value. Text always holds the value as shown; Number holds it
// for numbers, Date holds an ISO date or date-time.
type Cell struct {
	Kind   Kind
	Text   string
	Number float64
}

// Sheet is a named grid.
type Sheet struct {
	Name string
	Rows [][]Cell
}

// Workbook is a set of sheets.
type Workbook struct {
	Sheets []*Sheet
	cells  int
}

// Add appends a sheet, keeping the workbook inside the limits.
func (w *Workbook) Add(s *Sheet) error {
	if len(w.Sheets) >= MaxSheets {
		return ErrTooLarge
	}
	trim(s)
	for _, row := range s.Rows {
		w.cells += len(row)
	}
	if w.cells > MaxCells {
		return ErrTooLarge
	}
	w.Sheets = append(w.Sheets, s)
	return nil
}

// trim drops empty cells at the end of rows and empty rows at the end.
func trim(s *Sheet) {
	for i, row := range s.Rows {
		for len(row) > 0 && row[len(row)-1].Kind == Empty {
			row = row[:len(row)-1]
		}
		s.Rows[i] = row
	}
	for len(s.Rows) > 0 && len(s.Rows[len(s.Rows)-1]) == 0 {
		s.Rows = s.Rows[:len(s.Rows)-1]
	}
}

// Columns is the widest row's cell count.
func (s *Sheet) Columns() int {
	n := 0
	for _, row := range s.Rows {
		n = max(n, len(row))
	}
	return n
}

// TextCell makes a text cell.
func TextCell(text string) Cell {
	if text == "" {
		return Cell{}
	}
	return Cell{Kind: Text, Text: text}
}

// NumberCell makes a number cell shown in its shortest form.
func NumberCell(n float64) Cell {
	return Cell{Kind: Number, Number: n, Text: strconv.FormatFloat(n, 'f', -1, 64)}
}

// Infer reads text typed into a CSV file: plain numbers become numbers,
// everything else stays text.
func Infer(text string) Cell {
	trimmed := strings.TrimSpace(text)
	if trimmed == "" {
		return Cell{}
	}
	// Leading zeros (postal codes, phone numbers) stay text.
	if len(trimmed) > 1 && trimmed[0] == '0' && trimmed[1] != '.' && trimmed[1] != ',' {
		return TextCell(text)
	}
	if n, err := strconv.ParseFloat(trimmed, 64); err == nil && !strings.ContainsAny(trimmed, "xXpPnN_") {
		return Cell{Kind: Number, Number: n, Text: trimmed}
	}
	switch strings.ToUpper(trimmed) {
	case "TRUE", "FALSE":
		return Cell{Kind: Bool, Text: strings.ToUpper(trimmed)}
	}
	return TextCell(text)
}

// ToDocument lays the workbook out as a document: one heading and table per
// sheet, landscape when the sheets are wide.
func ToDocument(w *Workbook, title string) (*document.Document, error) {
	doc := &document.Document{Title: title}
	total := 0
	for i, s := range w.Sheets {
		if len(s.Rows) == 0 {
			continue
		}
		cols := s.Columns()
		total += cols * len(s.Rows)
		if total > MaxDocumentCells {
			return nil, ErrTooLarge
		}
		if cols > 6 {
			doc.Landscape = true
		}
		if i > 0 && len(doc.Blocks) > 0 {
			doc.Blocks = append(doc.Blocks, document.Block{Kind: document.PageBreak})
		}
		if len(w.Sheets) > 1 {
			doc.Blocks = append(doc.Blocks, document.Block{Kind: document.Heading, Level: 2, Runs: document.Plain(s.Name)})
		}
		table := &document.TableData{}
		for _, row := range s.Rows {
			cells := make([]document.Cell, cols)
			for c, cell := range row {
				cells[c] = document.Cell{Runs: document.Plain(cell.Text), Numeric: cell.Kind == Number}
			}
			table.Rows = append(table.Rows, cells)
		}
		if looksLikeHeader(s) {
			table.HeaderRows = 1
		}
		doc.Blocks = append(doc.Blocks, document.Block{Kind: document.Table, Table: table})
	}
	return doc, nil
}

// looksLikeHeader: a first row of text above rows that hold numbers.
func looksLikeHeader(s *Sheet) bool {
	if len(s.Rows) < 2 || len(s.Rows[0]) == 0 {
		return false
	}
	for _, c := range s.Rows[0] {
		if c.Kind != Text && c.Kind != Empty {
			return false
		}
	}
	for _, row := range s.Rows[1:min(len(s.Rows), 20)] {
		for _, c := range row {
			if c.Kind == Number || c.Kind == Date {
				return true
			}
		}
	}
	return len(s.Rows) > 2
}

// FromDocument makes a workbook from a document's tables, one sheet each;
// a document without tables becomes one column of its paragraphs.
func FromDocument(doc *document.Document) (*Workbook, error) {
	w := &Workbook{}
	for _, block := range doc.Blocks {
		if block.Kind != document.Table || block.Table == nil {
			continue
		}
		s := &Sheet{Name: "Table " + strconv.Itoa(len(w.Sheets)+1)}
		for _, row := range block.Table.Rows {
			cells := make([]Cell, len(row))
			for i, c := range row {
				cells[i] = Infer(c.Text())
			}
			s.Rows = append(s.Rows, cells)
		}
		if err := w.Add(s); err != nil {
			return nil, err
		}
	}
	if len(w.Sheets) == 0 {
		s := &Sheet{Name: "Sheet1"}
		for _, block := range doc.Blocks {
			if text := strings.TrimSpace(block.Text()); text != "" {
				s.Rows = append(s.Rows, []Cell{TextCell(text)})
			}
		}
		if err := w.Add(s); err != nil {
			return nil, err
		}
	}
	return w, nil
}

// ColumnName is a column's spreadsheet letter: 0 → A, 26 → AA.
func ColumnName(index int) string {
	name := ""
	for index++; index > 0; index = (index - 1) / 26 {
		name = string(rune('A'+(index-1)%26)) + name
	}
	return name
}

// ParseReference splits a cell reference like "BC12" into zero-based column
// and row; ok is false for anything else.
func ParseReference(ref string) (col, row int, ok bool) {
	i := 0
	for i < len(ref) && ref[i] >= 'A' && ref[i] <= 'Z' {
		col = col*26 + int(ref[i]-'A'+1)
		i++
		if col > MaxColumns {
			return 0, 0, false
		}
	}
	if i == 0 || i == len(ref) {
		return 0, 0, false
	}
	n, err := strconv.Atoi(strings.TrimPrefix(ref[i:], "$"))
	if err != nil || n < 1 || n > MaxRows {
		return 0, 0, false
	}
	return col - 1, n - 1, true
}

// SafeName makes a sheet name that Excel accepts.
func SafeName(name string, index int, used map[string]bool) string {
	name = strings.Map(func(r rune) rune {
		if strings.ContainsRune(`[]:*?/\`, r) {
			return '_'
		}
		return r
	}, strings.TrimSpace(name))
	if r := []rune(name); len(r) > 31 {
		name = string(r[:31])
	}
	if name == "" {
		name = "Sheet" + strconv.Itoa(index+1)
	}
	base := name
	for n := 2; used[strings.ToLower(name)]; n++ {
		suffix := " (" + strconv.Itoa(n) + ")"
		r := []rune(base)
		name = string(r[:min(len(r), 31-len(suffix))]) + suffix
	}
	used[strings.ToLower(name)] = true
	return name
}
