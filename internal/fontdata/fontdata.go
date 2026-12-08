// Package fontdata holds the fonts NeoCloud draws into the PDFs it makes: Noto
// Sans subsets (SIL OFL 1.1, fonts/OFL.txt) with Latin, Greek, Cyrillic,
// general punctuation and currency signs.
package fontdata

import _ "embed"

var (
	//go:embed fonts/NotoSans-Regular.subset.ttf
	NotoSansRegular []byte
	//go:embed fonts/NotoSans-Bold.subset.ttf
	NotoSansBold []byte
)
