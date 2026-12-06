// Package neocloud holds what the repository root carries into the binary: the
// NeoAnalytics manifest, neoanalytics.yaml, which lists everything the server reports.
package neocloud

import _ "embed"

// Manifest is neoanalytics.yaml.
//
//go:embed neoanalytics.yaml
var Manifest []byte
