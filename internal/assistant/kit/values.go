package kit

import (
	"fmt"
	"math"
	"strings"
	"unicode/utf8"
)

// Obj is v as a JSON object, or nil.
func Obj(v any) map[string]any {
	m, _ := v.(map[string]any)
	return m
}

// Objs is v as a list of JSON objects; other entries are skipped.
func Objs(v any) []map[string]any {
	list, _ := v.([]any)
	out := make([]map[string]any, 0, len(list))
	for _, item := range list {
		if m, ok := item.(map[string]any); ok {
			out = append(out, m)
		}
	}
	return out
}

// Str is a text value; numbers are written out.
func Str(m map[string]any, key string) string {
	switch v := m[key].(type) {
	case string:
		return v
	case float64:
		if v == math.Trunc(v) {
			return fmt.Sprintf("%.0f", v)
		}
		return fmt.Sprint(v)
	case nil:
		return ""
	default:
		return fmt.Sprint(v)
	}
}

// Num is a number value, or 0.
func Num(m map[string]any, key string) float64 {
	v, _ := m[key].(float64)
	return v
}

// Bool is a boolean value, or false.
func Bool(m map[string]any, key string) bool {
	v, _ := m[key].(bool)
	return v
}

// Arg is a text argument, trimmed.
func Arg(args map[string]any, key string) string {
	v, _ := args[key].(string)
	return strings.TrimSpace(v)
}

// IntArg is a whole-number argument, or fallback when absent.
func IntArg(args map[string]any, key string, fallback int) int {
	switch v := args[key].(type) {
	case float64:
		return int(v)
	case int:
		return v
	case int64:
		return int(v)
	}
	return fallback
}

// Size writes bytes for people: "0 B", "512 KB", "1.4 GB".
func Size(bytes float64) string {
	units := []string{"B", "KB", "MB", "GB", "TB", "PB"}
	i := 0
	for bytes >= 1024 && i < len(units)-1 {
		bytes /= 1024
		i++
	}
	if i == 0 || bytes >= 100 {
		return fmt.Sprintf("%.0f %s", bytes, units[i])
	}
	return strings.TrimSuffix(fmt.Sprintf("%.1f", bytes), ".0") + " " + units[i]
}

// Count writes a count with its noun: Count(1, "file") is "1 file".
func Count(n int, noun string) string {
	if n == 1 {
		return "1 " + noun
	}
	return fmt.Sprintf("%d %ss", n, noun)
}

// Day is the date part of an ISO time ("2026-12-09T10:00:00Z" → "2026-12-09").
func Day(iso string) string {
	if len(iso) >= 10 {
		return iso[:10]
	}
	return iso
}

// Clip shortens text to n characters.
func Clip(text string, n int) string {
	if utf8.RuneCountInString(text) <= n {
		return text
	}
	return string([]rune(text)[:n-1]) + "…"
}

// Or is value, or fallback when it is empty.
func Or(value, fallback string) string {
	if value == "" {
		return fallback
	}
	return value
}

// YesNo writes a boolean as "yes" or "no".
func YesNo(v bool) string {
	if v {
		return "yes"
	}
	return "no"
}

// Round rounds to places decimals.
func Round(v float64, places int) float64 {
	p := math.Pow(10, float64(places))
	return math.Round(v*p) / p
}

// ListArg is a list argument as strings; anything else is an empty list.
func ListArg(args map[string]any, key string) []string {
	list, _ := args[key].([]any)
	out := make([]string, 0, len(list))
	for _, item := range list {
		if s, ok := item.(string); ok && strings.TrimSpace(s) != "" {
			out = append(out, strings.TrimSpace(s))
		}
	}
	return out
}

// Text is a suggestion's or field's value as a person reads it: a string as
// is, a list joined by commas, an item by its name.
func Text(v any) string {
	switch x := v.(type) {
	case nil:
		return ""
	case string:
		return x
	case []any:
		parts := make([]string, 0, len(x))
		for _, item := range x {
			parts = append(parts, Text(item))
		}
		return strings.Join(parts, ", ")
	case map[string]any:
		for _, key := range []string{"path", "name", "title"} {
			if s := Str(x, key); s != "" {
				return s
			}
		}
		return ""
	default:
		return fmt.Sprint(x)
	}
}
