package document

import (
	"bytes"
	"context"
	"image"
	_ "image/gif"
	_ "image/jpeg"
	"image/png"

	"github.com/NeoLabs-Systems/neocloud/internal/imaging"
)

// PictureSize reads a picture's pixel size from its header; zero when the
// picture cannot be read.
func PictureSize(p *Picture) (int, int) {
	if p == nil {
		return 0, 0
	}
	if config, _, err := image.DecodeConfig(bytes.NewReader(p.Data)); err == nil {
		return config.Width, config.Height
	}
	if decoded, err := imaging.Decode(context.Background(), p.Data); err == nil {
		return decoded.Size()
	}
	return 0, 0
}

// AsPortable returns the picture as PNG or JPEG, the formats every writer
// and reader understands; other formats are re-encoded as PNG. It returns
// nil for a picture that cannot be decoded.
func AsPortable(p *Picture) *Picture {
	if p == nil {
		return nil
	}
	if p.MIME == "image/png" || p.MIME == "image/jpeg" {
		return p
	}
	decoded, err := imaging.Decode(context.Background(), p.Data)
	if err != nil {
		return nil
	}
	w, h := decoded.Size()
	var out bytes.Buffer
	if err := png.Encode(&out, decoded.Fit(max(w, h))); err != nil {
		return nil
	}
	copy := *p
	copy.Data, copy.MIME = out.Bytes(), "image/png"
	return &copy
}

// ShownSize is the size in points a picture is drawn at: the source's own
// size, else its pixels at 96 dpi, scaled down to fit maxWidth.
func ShownSize(p *Picture, maxWidth float64) (float64, float64) {
	w, h := p.Width, p.Height
	if w <= 0 || h <= 0 {
		pw, ph := PictureSize(p)
		if pw <= 0 || ph <= 0 {
			return 0, 0
		}
		switch {
		case w > 0:
			h = w * float64(ph) / float64(pw)
		case h > 0:
			w = h * float64(pw) / float64(ph)
		default:
			w, h = float64(pw)*0.75, float64(ph)*0.75
		}
	}
	if maxWidth > 0 && w > maxWidth {
		h, w = h*maxWidth/w, maxWidth
	}
	return w, h
}
