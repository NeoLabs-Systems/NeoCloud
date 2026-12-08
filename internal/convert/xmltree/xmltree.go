// Package xmltree parses XML into a small tree that readers walk by local
// names. Parsing is bounded: element count, depth and text size.
package xmltree

import (
	"bytes"
	"encoding/xml"
	"errors"
	"io"
	"strings"
)

const (
	MaxNodes = 4_000_000
	MaxDepth = 256
)

var (
	ErrInvalid  = errors.New("xmltree: malformed XML")
	ErrTooLarge = errors.New("xmltree: document too large")
)

// Node is an element. Text holds character data that appears directly in
// it; Children keeps elements and text in document order.
type Node struct {
	Space, Name string
	Attrs       []xml.Attr
	Children    []*Node
	// Text is set on text nodes only (Name == "").
	Text string
}

// IsText reports whether the node is character data.
func (n *Node) IsText() bool { return n != nil && n.Name == "" }

// Attr returns the value of the attribute with this local name; with a
// space prefix like "w:val" only the local part is compared.
func (n *Node) Attr(name string) string {
	if n == nil {
		return ""
	}
	if i := strings.IndexByte(name, ':'); i >= 0 {
		name = name[i+1:]
	}
	for _, a := range n.Attrs {
		if a.Name.Local == name {
			return a.Value
		}
	}
	return ""
}

// AttrNS returns the attribute with this local name in a namespace whose URI
// contains space (e.g. "relationships").
func (n *Node) AttrNS(space, name string) string {
	if n == nil {
		return ""
	}
	for _, a := range n.Attrs {
		if a.Name.Local == name && strings.Contains(a.Name.Space, space) {
			return a.Value
		}
	}
	return ""
}

// HasAttr reports whether an attribute with this local name is present.
func (n *Node) HasAttr(name string) bool {
	if n == nil {
		return false
	}
	for _, a := range n.Attrs {
		if a.Name.Local == name {
			return true
		}
	}
	return false
}

// Child is the first child element with this local name.
func (n *Node) Child(name string) *Node {
	if n == nil {
		return nil
	}
	for _, c := range n.Children {
		if c.Name == name {
			return c
		}
	}
	return nil
}

// Path follows child elements by local name.
func (n *Node) Path(names ...string) *Node {
	for _, name := range names {
		n = n.Child(name)
		if n == nil {
			return nil
		}
	}
	return n
}

// All are the child elements with this local name.
func (n *Node) All(name string) []*Node {
	if n == nil {
		return nil
	}
	var out []*Node
	for _, c := range n.Children {
		if c.Name == name {
			out = append(out, c)
		}
	}
	return out
}

// Find is every descendant element with this local name, in document order,
// not looking inside a match.
func (n *Node) Find(name string) []*Node {
	if n == nil {
		return nil
	}
	var out []*Node
	var walk func(*Node)
	walk = func(x *Node) {
		for _, c := range x.Children {
			if c.Name == name {
				out = append(out, c)
				continue
			}
			walk(c)
		}
	}
	if n != nil {
		walk(n)
	}
	return out
}

// InnerText is all text below the node.
func (n *Node) InnerText() string {
	if n == nil {
		return ""
	}
	if n.IsText() {
		return n.Text
	}
	var b strings.Builder
	var walk func(*Node)
	walk = func(x *Node) {
		for _, c := range x.Children {
			if c.IsText() {
				b.WriteString(c.Text)
			} else {
				walk(c)
			}
		}
	}
	walk(n)
	return b.String()
}

// Parse reads a document and returns its root element.
func Parse(data []byte) (*Node, error) {
	return ParseOptions(data, false)
}

// ParseHTMLish reads XHTML leniently: unknown entities are kept as text and
// HTML's void elements need no closing tag.
func ParseHTMLish(data []byte) (*Node, error) {
	return ParseOptions(data, true)
}

// ParseOptions reads a document; lenient accepts XHTML quirks.
func ParseOptions(data []byte, lenient bool) (*Node, error) {
	decoder := xml.NewDecoder(bytes.NewReader(data))
	decoder.Strict = !lenient
	if lenient {
		decoder.AutoClose = xml.HTMLAutoClose
		decoder.Entity = xml.HTMLEntity
	}
	// Character sets other than UTF-8 are read as Latin-1; office formats
	// are UTF-8 by definition.
	decoder.CharsetReader = func(_ string, input io.Reader) (io.Reader, error) { return latin1Reader{input}, nil }
	root := &Node{}
	stack := []*Node{root}
	count := 0
	for {
		token, err := decoder.Token()
		if err == io.EOF {
			break
		}
		if err != nil {
			if lenient && len(root.Children) > 0 {
				break
			}
			return nil, ErrInvalid
		}
		top := stack[len(stack)-1]
		switch t := token.(type) {
		case xml.StartElement:
			count++
			if count > MaxNodes || len(stack) > MaxDepth {
				return nil, ErrTooLarge
			}
			node := &Node{Space: t.Name.Space, Name: t.Name.Local, Attrs: t.Attr}
			top.Children = append(top.Children, node)
			stack = append(stack, node)
		case xml.EndElement:
			if len(stack) > 1 {
				stack = stack[:len(stack)-1]
			}
		case xml.CharData:
			if len(stack) == 1 {
				continue
			}
			count++
			if count > MaxNodes {
				return nil, ErrTooLarge
			}
			if n := len(top.Children); n > 0 && top.Children[n-1].IsText() {
				top.Children[n-1].Text += string(t)
			} else {
				top.Children = append(top.Children, &Node{Text: string(t)})
			}
		}
	}
	for _, c := range root.Children {
		if !c.IsText() {
			return c, nil
		}
	}
	return nil, ErrInvalid
}

type latin1Reader struct{ r io.Reader }

func (l latin1Reader) Read(p []byte) (int, error) {
	// Each Latin-1 byte may become two UTF-8 bytes.
	half := make([]byte, max(1, len(p)/2))
	n, err := l.r.Read(half)
	out := p[:0]
	for _, c := range half[:n] {
		out = append(out, string(rune(c))...)
	}
	return len(out), err
}

// Escape escapes text for XML content and attributes.
func Escape(s string) string {
	var b strings.Builder
	b.Grow(len(s))
	for _, r := range s {
		switch r {
		case '&':
			b.WriteString("&amp;")
		case '<':
			b.WriteString("&lt;")
		case '>':
			b.WriteString("&gt;")
		case '"':
			b.WriteString("&quot;")
		case '\'':
			b.WriteString("&apos;")
		case '\t', '\n', '\r':
			b.WriteRune(r)
		default:
			// Characters XML 1.0 does not allow are dropped.
			if r < 0x20 || r == 0xFFFE || r == 0xFFFF || (r >= 0xD800 && r <= 0xDFFF) {
				continue
			}
			b.WriteRune(r)
		}
	}
	return b.String()
}
