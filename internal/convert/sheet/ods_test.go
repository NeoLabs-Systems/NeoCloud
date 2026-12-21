package sheet

import (
	"errors"
	"testing"

	"github.com/NeoLabs-Systems/neocloud/internal/convert/container"
)

// A file may claim any repeat count. Counts that add up past the largest
// number must not wrap around the limits.
func TestODSRepeatCountsStayWithinTheLimits(t *testing.T) {
	const most = "9223372036854775807"
	value := `<table-cell value-type="string"><p>x</p></table-cell>`
	for name, rows := range map[string]string{
		"columns": `<table-row><table-cell number-columns-repeated="` + most + `"/><table-cell number-columns-repeated="9223372036854759425"/>` +
			`<table-cell value-type="string" number-columns-repeated="16385"><p>x</p></table-cell></table-row>`,
		"rows": `<table-row number-rows-repeated="` + most + `"/><table-row number-rows-repeated="` + most + `"/><table-row>` + value + `</table-row>`,
	} {
		pkg := container.NewWriter()
		pkg.AddString("content.xml", `<d><body><spreadsheet><table name="a">`+rows+`</table></spreadsheet></body></d>`)
		data, err := pkg.Bytes()
		if err != nil {
			t.Fatal(err)
		}
		if _, err = ReadODS(data); !errors.Is(err, ErrTooLarge) {
			t.Errorf("%s: err=%v, want ErrTooLarge", name, err)
		}
	}

	// Empty cells and rows repeated to the sheet's edge are still fine.
	pkg := container.NewWriter()
	pkg.AddString("content.xml", `<d><body><spreadsheet><table name="a"><table-row>`+value+`<table-cell number-columns-repeated="16383"/></table-row>`+
		`<table-row number-rows-repeated="1048575"><table-cell number-columns-repeated="16384"/></table-row></table></spreadsheet></body></d>`)
	data, err := pkg.Bytes()
	if err != nil {
		t.Fatal(err)
	}
	if w, err := ReadODS(data); err != nil || len(w.Sheets[0].Rows) != 1 {
		t.Fatalf("workbook=%+v err=%v", w, err)
	}

	if got := repeated("99999999999999999999999", MaxColumns); got != MaxColumns+1 {
		t.Fatalf("overflow repeated() = %d, want %d", got, MaxColumns+1)
	}
	if got := repeated("-99999999999999999999999", MaxColumns); got != 1 {
		t.Fatalf("negative overflow repeated() = %d, want 1", got)
	}
}
