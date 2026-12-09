package kit

import "sort"

// Small JSON-schema builders, so a tool's parameters read like a form.

// Params is an object schema; required names the fields that must be present.
func Params(props map[string]any, required ...string) map[string]any {
	schema := map[string]any{"type": "object", "properties": props}
	if len(required) > 0 {
		schema["required"] = required
	}
	return schema
}

// String is a text field.
func String(description string) map[string]any {
	return map[string]any{"type": "string", "description": description}
}

// Enum is a text field with fixed values.
func Enum(description string, values ...string) map[string]any {
	list := make([]any, len(values))
	for i, v := range values {
		list[i] = v
	}
	return map[string]any{"type": "string", "description": description, "enum": list}
}

// Integer is a whole-number field.
func Integer(description string) map[string]any {
	return map[string]any{"type": "integer", "description": description}
}

// Boolean is a yes/no field.
func Boolean(description string) map[string]any {
	return map[string]any{"type": "boolean", "description": description}
}

// Strings is a list of strings.
func Strings(description string) map[string]any {
	return map[string]any{"type": "array", "description": description, "items": map[string]any{"type": "string"}}
}

// List is a list of objects with the given properties, all required.
func List(description string, props map[string]any) map[string]any {
	item := Params(props)
	required := make([]string, 0, len(props))
	for name := range props {
		required = append(required, name)
	}
	sort.Strings(required)
	item["required"] = required
	return map[string]any{"type": "array", "description": description, "items": item}
}
