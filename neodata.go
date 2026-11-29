// Package neocloud holds what the repository root carries into the binary: the
// NeoData manifest, neodata.yaml, which lists everything the server reports.
package neocloud

import _ "embed"

// Manifest is neodata.yaml.
//
//go:embed neodata.yaml
var Manifest []byte
