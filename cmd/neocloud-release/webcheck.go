package main

// The release's web client must be self-contained: local CanvasKit and fonts,
// and no Google CDN.
// google_fonts, which the shared widgets use too, finds the bundled Geist
// files by name.

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

var (
	runtimeFetchingOff = regexp.MustCompile(`GoogleFonts\.config\.allowRuntimeFetching\s*=\s*false`)
	buildConfig        = regexp.MustCompile(`_flutter\.buildConfig\s*=\s*(\{[^;]+\});`)
)

func checkWebBundle(root, web string) error {
	var problems []error
	fail := func(format string, args ...any) { problems = append(problems, fmt.Errorf(format, args...)) }
	read := func(path string) string {
		raw, err := os.ReadFile(path)
		if err != nil {
			fail("%v", err)
		}
		return string(raw)
	}

	entry := filepath.Join(root, "flutter_app", "lib", "main.dart")
	if !runtimeFetchingOff.MatchString(read(entry)) {
		fail("Google Fonts runtime fetching is not disabled")
	}

	bootstrap := read(filepath.Join(web, "flutter_bootstrap.js"))
	var config struct {
		UseLocalCanvasKit bool `json:"useLocalCanvasKit"`
	}
	if match := buildConfig.FindStringSubmatch(bootstrap); match == nil || json.Unmarshal([]byte(match[1]), &config) != nil {
		fail("flutter_bootstrap.js has no parseable Flutter build config")
	} else if !config.UseLocalCanvasKit {
		fail("Flutter is not configured to use local CanvasKit")
	}
	if index := read(filepath.Join(web, "index.html")); strings.Contains(index+bootstrap, "fonts.gstatic.com") || strings.Contains(index+bootstrap, "fonts.googleapis.com") {
		fail("web entry documents emit a remote Google Fonts CDN URL")
	}

	findOne := func(pattern string) string {
		matches, err := filepath.Glob(filepath.Join(web, pattern))
		if err != nil {
			fail("glob %s: %v", pattern, err)
			return ""
		}
		for _, m := range matches {
			if info, err := os.Stat(m); err == nil && info.Mode().IsRegular() && info.Size() > 0 {
				return m
			}
		}
		fail("missing asset matching %s", pattern)
		return ""
	}

	mainJS := findOne("main.dart*.js")
	findOne("main.dart*.wasm")
	required := []string{
		"precache_manifest.json",
		"canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm",
		"canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm",
	}
	for _, asset := range required {
		if info, err := os.Stat(filepath.Join(web, asset)); err != nil || !info.Mode().IsRegular() || info.Size() == 0 {
			fail("missing asset %s", asset)
		}
	}
	for _, face := range []string{
		"Geist-Light", "Geist-Regular", "Geist-Medium", "Geist-SemiBold", "Geist-Bold", "Geist-ExtraBold",
		"GeistMono-Regular", "GeistMono-Medium", "GeistMono-SemiBold", "GeistMono-Bold",
	} {
		findOne("assets/assets/fonts/geist/" + face + "*.ttf")
	}

	if mainJS != "" {
		if baked := regexp.MustCompile(`localhost:3344|127\.0\.0\.1:3344`); baked.MatchString(read(mainJS)) {
			fail("the web client still points at a local dev server")
		}
	}
	return errors.Join(problems...)
}
