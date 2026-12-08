// Package convert turns files from one format into another. Formats are the
// nodes of a graph whose edges are conversion steps offered by engines: the
// built-in Go converters (always there), and LibreOffice, poppler and FFmpeg
// when the server has them. A conversion is the cheapest path through the
// graph, so the server always uses the best tool it has and still converts
// documents, spreadsheets and pictures without any of them.
package convert

import (
	"mime"
	"path/filepath"
	"strings"
)

// Family groups formats for clients.
type Family string

const (
	FamilyDocument     Family = "document"
	FamilySpreadsheet  Family = "spreadsheet"
	FamilyPresentation Family = "presentation"
	FamilyImage        Family = "image"
	FamilyAudio        Family = "audio"
	FamilyVideo        Family = "video"
)

// Format is a file format clients may convert from or to.
type Format struct {
	ID     string `json:"id"`
	Label  string `json:"label"`
	Ext    string `json:"ext"`
	MIME   string `json:"mime"`
	Family Family `json:"family"`
	// Extensions that also name the format, besides Ext.
	aliases []string
	mimes   []string
}

var formats = []Format{
	{ID: "pdf", Label: "PDF", Ext: ".pdf", MIME: "application/pdf", Family: FamilyDocument},
	{ID: "docx", Label: "Word", Ext: ".docx", MIME: "application/vnd.openxmlformats-officedocument.wordprocessingml.document", Family: FamilyDocument},
	{ID: "doc", Label: "Word 97–2003", Ext: ".doc", MIME: "application/msword", Family: FamilyDocument},
	{ID: "odt", Label: "OpenDocument Text", Ext: ".odt", MIME: "application/vnd.oasis.opendocument.text", Family: FamilyDocument},
	{ID: "rtf", Label: "Rich Text", Ext: ".rtf", MIME: "application/rtf", Family: FamilyDocument, mimes: []string{"text/rtf"}},
	{ID: "txt", Label: "Plain text", Ext: ".txt", MIME: "text/plain", Family: FamilyDocument, aliases: []string{".text", ".log"}},
	{ID: "md", Label: "Markdown", Ext: ".md", MIME: "text/markdown", Family: FamilyDocument, aliases: []string{".markdown"}, mimes: []string{"text/x-markdown"}},
	{ID: "html", Label: "Web page", Ext: ".html", MIME: "text/html", Family: FamilyDocument, aliases: []string{".htm", ".xhtml"}, mimes: []string{"application/xhtml+xml"}},
	{ID: "epub", Label: "E-book (EPUB)", Ext: ".epub", MIME: "application/epub+zip", Family: FamilyDocument},

	{ID: "xlsx", Label: "Excel", Ext: ".xlsx", MIME: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", Family: FamilySpreadsheet},
	{ID: "xls", Label: "Excel 97–2003", Ext: ".xls", MIME: "application/vnd.ms-excel", Family: FamilySpreadsheet},
	{ID: "ods", Label: "OpenDocument Spreadsheet", Ext: ".ods", MIME: "application/vnd.oasis.opendocument.spreadsheet", Family: FamilySpreadsheet},
	{ID: "csv", Label: "CSV", Ext: ".csv", MIME: "text/csv", Family: FamilySpreadsheet},
	{ID: "tsv", Label: "TSV", Ext: ".tsv", MIME: "text/tab-separated-values", Family: FamilySpreadsheet, aliases: []string{".tab"}},

	{ID: "pptx", Label: "PowerPoint", Ext: ".pptx", MIME: "application/vnd.openxmlformats-officedocument.presentationml.presentation", Family: FamilyPresentation},
	{ID: "ppt", Label: "PowerPoint 97–2003", Ext: ".ppt", MIME: "application/vnd.ms-powerpoint", Family: FamilyPresentation},
	{ID: "odp", Label: "OpenDocument Presentation", Ext: ".odp", MIME: "application/vnd.oasis.opendocument.presentation", Family: FamilyPresentation},

	{ID: "jpg", Label: "JPEG", Ext: ".jpg", MIME: "image/jpeg", Family: FamilyImage, aliases: []string{".jpeg", ".jfif", ".jpe"}},
	{ID: "png", Label: "PNG", Ext: ".png", MIME: "image/png", Family: FamilyImage},
	{ID: "webp", Label: "WebP", Ext: ".webp", MIME: "image/webp", Family: FamilyImage},
	{ID: "gif", Label: "GIF", Ext: ".gif", MIME: "image/gif", Family: FamilyImage},
	{ID: "bmp", Label: "BMP", Ext: ".bmp", MIME: "image/bmp", Family: FamilyImage},
	{ID: "tiff", Label: "TIFF", Ext: ".tiff", MIME: "image/tiff", Family: FamilyImage, aliases: []string{".tif"}},
	{ID: "heic", Label: "HEIC", Ext: ".heic", MIME: "image/heic", Family: FamilyImage, aliases: []string{".heif"}, mimes: []string{"image/heif"}},
	{ID: "avif", Label: "AVIF", Ext: ".avif", MIME: "image/avif", Family: FamilyImage},
	{ID: "svg", Label: "SVG", Ext: ".svg", MIME: "image/svg+xml", Family: FamilyImage},

	{ID: "mp3", Label: "MP3", Ext: ".mp3", MIME: "audio/mpeg", Family: FamilyAudio},
	{ID: "m4a", Label: "AAC (M4A)", Ext: ".m4a", MIME: "audio/mp4", Family: FamilyAudio, mimes: []string{"audio/x-m4a"}},
	{ID: "aac", Label: "AAC", Ext: ".aac", MIME: "audio/aac", Family: FamilyAudio},
	{ID: "wav", Label: "WAV", Ext: ".wav", MIME: "audio/wav", Family: FamilyAudio, mimes: []string{"audio/x-wav", "audio/wave"}},
	{ID: "flac", Label: "FLAC", Ext: ".flac", MIME: "audio/flac", Family: FamilyAudio, mimes: []string{"audio/x-flac"}},
	{ID: "ogg", Label: "Ogg Vorbis", Ext: ".ogg", MIME: "audio/ogg", Family: FamilyAudio, aliases: []string{".oga"}},
	{ID: "opus", Label: "Opus", Ext: ".opus", MIME: "audio/opus", Family: FamilyAudio},

	{ID: "mp4", Label: "MP4", Ext: ".mp4", MIME: "video/mp4", Family: FamilyVideo, aliases: []string{".m4v"}},
	{ID: "webm", Label: "WebM", Ext: ".webm", MIME: "video/webm", Family: FamilyVideo},
	{ID: "mkv", Label: "Matroska (MKV)", Ext: ".mkv", MIME: "video/x-matroska", Family: FamilyVideo},
	{ID: "mov", Label: "QuickTime (MOV)", Ext: ".mov", MIME: "video/quicktime", Family: FamilyVideo},
	{ID: "avi", Label: "AVI", Ext: ".avi", MIME: "video/x-msvideo", Family: FamilyVideo},
}

var (
	byID   = map[string]Format{}
	byExt  = map[string]Format{}
	byMIME = map[string]Format{}
)

func init() {
	for _, f := range formats {
		byID[f.ID] = f
		byExt[f.Ext] = f
		byMIME[f.MIME] = f
		for _, alias := range f.aliases {
			byExt[alias] = f
		}
		for _, m := range f.mimes {
			byMIME[m] = f
		}
	}
}

// Formats lists every format.
func Formats() []Format { return append([]Format(nil), formats...) }

// Lookup finds a format by id.
func Lookup(id string) (Format, bool) {
	f, ok := byID[strings.ToLower(strings.TrimSpace(id))]
	return f, ok
}

// Detect names a file's format from its extension, else its media type.
func Detect(name, mediaType string) (Format, bool) {
	if f, ok := byExt[strings.ToLower(filepath.Ext(name))]; ok {
		return f, true
	}
	if parsed, _, err := mime.ParseMediaType(mediaType); err == nil {
		if f, ok := byMIME[strings.ToLower(parsed)]; ok {
			return f, true
		}
	}
	return Format{}, false
}

// IsDocument reports whether a format holds a document to read or sign:
// texts, spreadsheets and presentations, not pictures, sound or video.
func (f Format) IsDocument() bool {
	return f.Family == FamilyDocument || f.Family == FamilySpreadsheet || f.Family == FamilyPresentation
}

// OutputName is name with its extension replaced by the format's.
func OutputName(name string, ext string) string {
	base := strings.TrimSuffix(name, filepath.Ext(name))
	if strings.TrimSpace(base) == "" {
		base = "converted"
	}
	return base + ext
}
