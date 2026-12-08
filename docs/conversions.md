# File conversion

Any file in Files can be turned into another format: **Convert…** in a file's
menu, or **Convert** in the bar when several files are selected. The new file
is saved next to the original (a file someone shared with you goes into your
own top folder). Signing uses the same converters to turn any document into
the PDF that gets signed.

## What converts to what

| From | To |
| --- | --- |
| Documents: PDF, Word (docx), OpenDocument text (odt), RTF, plain text, Markdown, HTML, EPUB | each other; spreadsheets (the document's tables); PNG/JPG (each page drawn) |
| Spreadsheets: xlsx, ods, CSV, TSV | each other; PDF, Word, HTML and the other documents |
| Presentations: pptx, odp | PDF, the documents (one slide after another) and PNG/JPG |
| Pictures: JPG, PNG, WebP, GIF, BMP, TIFF, HEIC, AVIF, SVG | each other; PDF; Word and the other documents |
| Audio: MP3, M4A, AAC, WAV, FLAC, Ogg Vorbis, Opus | each other |
| Video: MP4, WebM, MKV, MOV, AVI | each other; the audio formats (the sound track); GIF (the first 30 seconds) |

The app shows, for each target, how much survives:

- no mark: content and look are kept as far as the target can hold them;
- *layout*: content and structure are kept, the look may change (a Word
  file made into a PDF without LibreOffice, a slide deck as a document);
- **Text only**: formatting, layout and pictures are lost (a PDF read for its
  words, a document turned into a spreadsheet);
- **One per page**: a PDF drawn as pictures; several pages come as a ZIP.

## Which server does what

Nothing has to be installed for documents, spreadsheets, presentations and
pictures: NeoCloud reads and writes them itself. Other tools are used when
they are there:

| Tool | In the standard image | Adds |
| --- | --- | --- |
| built-in (Go) | always | everything in the table above except audio, video, PDF → pictures and the old binary formats |
| LibreOffice | `-office` image, or installed | the old formats (doc, xls, ppt) and a truer look for Word, Excel and PowerPoint files; preferred over the built-in converters whenever present |
| poppler (`pdftoppm`, `pdftotext`) | yes | PDF → PNG/JPG; better text from PDFs |
| ffmpeg | `-office` image, or installed | audio and video |
| librsvg (`rsvg-convert`) | yes | SVG |

The converters form a graph: each tool offers steps from one format to
another, and a conversion takes the cheapest path of at most four steps
(`internal/convert/planner.go`). A step's fidelity is the worst of its path.
`GET /api/convert/formats` lists what the running server can do; it never
names the tool.

## Privacy and limits

- Documents and pictures are converted in memory. Sound and video are
  decrypted into a private temporary folder (mode 0700, removed right after),
  because ffmpeg reads files; `NEOCLOUD_OFFICE_PREVIEW=false` keeps every
  byte encrypted on disk and turns audio/video conversion off with the
  previews.
- Vault files can't be converted: the server only has their ciphertext.
- Sources up to 100 MB (documents, pictures) or 2 GB (audio, video); results
  up to 4 GB and the account's quota and upload limit. Two conversions run at
  a time; each has 10 minutes.
- External tools get a minimal environment (no server secrets), read only
  the one file (ffmpeg: forced input format, `file:` protocol only) and are
  killed on timeout. The built-in readers are bounded (ZIP entries, XML
  depth, cells, pages) and a crash in one fails only that conversion.

## Code

| Package | What |
| --- | --- |
| `internal/convert` | formats, planner, service, engines (`native.go`, `office.go`, `poppler.go`, `ffmpeg.go`) |
| `internal/convert/document` | the document model and its readers/writers (txt, md, html, docx, odt, rtf, epub, pptx/odp, PDF text) |
| `internal/convert/sheet` | the spreadsheet model (csv/tsv, xlsx, ods) |
| `internal/convert/pdfgen` | the PDF writer (layout, Noto fonts from `internal/fontdata`, pictures, links) |
| `internal/conversions` | the HTTP API and background jobs ([api.md](api.md#file-conversion--apiconvert-session-phone-or-desktop-token)) |
| `flutter_app/lib/main_convert.dart` | the dialog and job follow-up; models in `src/convert/` |

Adding a format: add it to `formats.go`, then a step to an engine that reads
or writes it (for a document, a reader to `@document` and/or a writer from
it); the planner finds every new route by itself.
