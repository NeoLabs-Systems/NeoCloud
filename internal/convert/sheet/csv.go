package sheet

import (
	"bytes"
	"encoding/csv"
	"errors"
	"io"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/document"
)

// ReadDelimited reads CSV (delimiter 0 guesses comma, semicolon or tab) or
// TSV text into a one-sheet workbook.
func ReadDelimited(data []byte, delimiter rune, name string) (*Workbook, error) {
	text := document.DecodeText(data)
	if delimiter == 0 {
		delimiter = guessDelimiter(text)
	}
	reader := csv.NewReader(strings.NewReader(text))
	reader.Comma = delimiter
	reader.FieldsPerRecord = -1
	reader.LazyQuotes = true
	reader.ReuseRecord = false
	s := &Sheet{Name: name}
	cells := 0
	for {
		record, err := reader.Read()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, ErrInvalid
		}
		if len(record) > MaxColumns || len(s.Rows) >= MaxRows {
			return nil, ErrTooLarge
		}
		cells += len(record)
		if cells > MaxCells {
			return nil, ErrTooLarge
		}
		row := make([]Cell, len(record))
		for i, field := range record {
			row[i] = Infer(field)
		}
		s.Rows = append(s.Rows, row)
	}
	w := &Workbook{}
	return w, w.Add(s)
}

// guessDelimiter picks the separator that splits the first lines most
// evenly.
func guessDelimiter(text string) rune {
	lines := strings.SplitN(text, "\n", 11)
	if len(lines) > 10 {
		lines = lines[:10]
	}
	best, bestScore := ',', -1
	for _, candidate := range []rune{',', ';', '\t', '|'} {
		counts := map[int]int{}
		for _, line := range lines {
			if strings.TrimSpace(line) != "" {
				counts[strings.Count(line, string(candidate))]++
			}
		}
		score := 0
		for n, lines := range counts {
			if n > 0 && lines*n > score {
				score = lines * n
			}
		}
		if score > bestScore {
			best, bestScore = candidate, score
		}
	}
	return best
}

// WriteDelimited writes the first sheet as CSV (with a UTF-8 mark so that
// spreadsheet programs read accents right) or as TSV; other sheets are
// appended after a blank line with their name.
func WriteDelimited(w *Workbook, delimiter rune) ([]byte, error) {
	var out bytes.Buffer
	if delimiter == ',' || delimiter == ';' {
		out.WriteString("\xef\xbb\xbf")
	}
	writer := csv.NewWriter(&out)
	writer.Comma = delimiter
	for i, s := range w.Sheets {
		if i > 0 {
			if err := writer.Write([]string{}); err != nil {
				return nil, err
			}
			if err := writer.Write([]string{"# " + s.Name}); err != nil {
				return nil, err
			}
		}
		for _, row := range s.Rows {
			record := make([]string, len(row))
			for c, cell := range row {
				record[c] = cell.Text
				if delimiter == '\t' {
					record[c] = strings.NewReplacer("\t", " ", "\n", " ", "\r", "").Replace(cell.Text)
				}
			}
			if err := writer.Write(record); err != nil {
				return nil, err
			}
		}
	}
	writer.Flush()
	return out.Bytes(), writer.Error()
}
