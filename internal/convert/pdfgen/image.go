package pdfgen

import (
	"bytes"
	"context"
	"fmt"
	"image"
	"image/color"
	"image/jpeg"

	"github.com/NeoLabs-Systems/neocloud/internal/imaging"
)

// MaxImageEdge bounds the pixels of a picture drawn into a PDF: enough for
// print at about 300 dpi on a full A4 page.
const MaxImageEdge = 3600

type xobject struct {
	id            int
	name          string
	width, height int
}

// embedImage adds a picture as an image XObject. Upright JPEGs in RGB or
// grey are copied as they are; everything else is decoded, turned upright
// and stored losslessly with its transparency.
func embedImage(ctx context.Context, w *writer, name string, data []byte) (*xobject, error) {
	if config, err := jpeg.DecodeConfig(bytes.NewReader(data)); err == nil && imaging.ReadExif(data).Orientation <= 1 &&
		config.Width <= MaxImageEdge && config.Height <= MaxImageEdge {
		space := ""
		switch config.ColorModel {
		case color.YCbCrModel, color.RGBAModel:
			space = "/DeviceRGB"
		case color.GrayModel:
			space = "/DeviceGray"
		}
		if space != "" {
			id := w.rawStream(fmt.Sprintf("/Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace %s /BitsPerComponent 8 /Filter /DCTDecode", config.Width, config.Height, space), data)
			return &xobject{id: id, name: name, width: config.Width, height: config.Height}, nil
		}
	}
	picture, err := imaging.Decode(ctx, data)
	if err != nil {
		return nil, err
	}
	return embedPixels(w, name, picture.Fit(MaxImageEdge)), nil
}

// embedPixels stores an image as RGB with an alpha mask when it has one.
func embedPixels(w *writer, name string, pixels *image.RGBA) *xobject {
	bounds := pixels.Bounds()
	width, height := bounds.Dx(), bounds.Dy()
	rgb := make([]byte, 0, width*height*3)
	alpha := make([]byte, 0, width*height)
	opaque := true
	for y := bounds.Min.Y; y < bounds.Max.Y; y++ {
		row := pixels.Pix[(y-bounds.Min.Y)*pixels.Stride:]
		for x := 0; x < width; x++ {
			r, g, b, a := row[x*4], row[x*4+1], row[x*4+2], row[x*4+3]
			// RGBA is premultiplied; PDF wants straight colour.
			if a > 0 && a < 255 {
				r, g, b = byte(int(r)*255/int(a)), byte(int(g)*255/int(a)), byte(int(b)*255/int(a))
			}
			rgb = append(rgb, r, g, b)
			alpha = append(alpha, a)
			if a != 255 {
				opaque = false
			}
		}
	}
	mask := ""
	if !opaque {
		maskID := w.stream(fmt.Sprintf("/Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceGray /BitsPerComponent 8", width, height), alpha)
		mask = " /SMask " + ref(maskID)
	}
	id := w.stream(fmt.Sprintf("/Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB /BitsPerComponent 8%s", width, height, mask), rgb)
	return &xobject{id: id, name: name, width: width, height: height}
}

// pictureSize is a picture's size as shown, read from its header when it
// says, else by decoding it.
func pictureSize(ctx context.Context, data []byte) (int, int) {
	if found := imaging.Inspect(data); found.Width > 0 && found.Height > 0 {
		return found.Width, found.Height
	}
	if picture, err := imaging.Decode(ctx, data); err == nil {
		return picture.Size()
	}
	return 0, 0
}
