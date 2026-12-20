package photos

import (
	"encoding/binary"
	"math"
	"testing"
)

// A box may claim any 64-bit size. One near the largest number must not wrap
// past the end check: the index worker reads every uploaded movie.
func TestMovieBoxWithAHugeSizeIsIgnored(t *testing.T) {
	inner := make([]byte, 16)
	binary.BigEndian.PutUint32(inner, 1)
	copy(inner[4:], "trak")
	binary.BigEndian.PutUint64(inner[8:], math.MaxInt64)
	moov := make([]byte, 8, 24)
	binary.BigEndian.PutUint32(moov, 24)
	copy(moov[4:], "moov")
	moov = append(moov, inner...)

	if found := parseMovie(moov); found != (probeResult{}) {
		t.Fatalf("found=%+v, want nothing", found)
	}
}
