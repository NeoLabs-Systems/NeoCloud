package main

// The download buttons at the top of a GitHub release: one shields.io badge per
// app and server build, linking straight to its file once attached and grey
// "building" until then, plus the Docker image. Kept between two markers so a
// refresh replaces only this part of the notes.

import (
	"context"
	"encoding/json"
	"fmt"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/NeoLabs-Systems/neocloud/internal/updates"
)

const (
	notesStart  = "<!-- neocloud-download:start -->"
	notesEnd    = "<!-- neocloud-download:end -->"
	dockerImage = "ghcr.io/neolabs-systems/neocloud"
)

func escape(value string) string { return strings.ReplaceAll(url.QueryEscape(value), "+", "%20") }

func badgeSegment(value string) string {
	value = strings.ReplaceAll(value, "-", "--")
	value = strings.ReplaceAll(value, "_", "__")
	return escape(value)
}

func downloadCentreURL(tag, repository string) string {
	if repository = strings.TrimSpace(repository); repository == "" {
		repository = updates.Repo
	}
	owner, repo, ok := strings.Cut(repository, "/")
	if !ok || owner == "" || repo == "" {
		owner, repo = "neolabs-systems", "NeoCloud"
	}
	base := fmt.Sprintf("https://%s.github.io/%s/downloads.html", strings.ToLower(owner), repo)
	if strings.TrimSpace(tag) == "" {
		return base
	}
	return base + "?tag=" + escape(tag)
}

// downloadNotes renders the Download Centre section of a release's notes.
func downloadNotes(tag, repository string, _ []string) string {
	centreURL := downloadCentreURL(tag, repository)
	badgeURL := "https://img.shields.io/badge/" + badgeSegment("Download Centre") + "-" + badgeSegment("NeoCloud "+tag) + "-b07d2b?style=for-the-badge"
	return strings.Join([]string{
		notesStart, "", `<p align="center">`, "  <strong>Download NeoCloud " + tag + "</strong>", "</p>", "",
		`<p align="center">`,
		fmt.Sprintf(`  <a href="%s"><img alt="Open NeoCloud Download Centre" src="%s"></a>`, centreURL, badgeURL),
		"</p>", "",
		fmt.Sprintf(`<p align="center"><sub>Apps, CLI &amp; Lite executables, checksums, and all versions are available in the <a href="%s">NeoCloud Download Centre</a>. Server: <code>docker pull %s:%s</code></sub></p>`,
			centreURL, dockerImage, strings.TrimPrefix(tag, "v")),
		"", "---", "", notesEnd,
	}, "\n")
}

// mergeDownloadNotes replaces the download section of body, or prepends it.
func mergeDownloadNotes(body, section string) string {
	current := strings.TrimPrefix(body, "\uFEFF")
	start, end := strings.Index(current, notesStart), strings.Index(current, notesEnd)
	if start >= 0 && end > start {
		parts := []string{}
		for _, part := range []string{strings.TrimSpace(current[:start]), section, strings.TrimSpace(current[end+len(notesEnd):])} {
			if part != "" {
				parts = append(parts, part)
			}
		}
		return strings.Join(parts, "\n\n") + "\n"
	}
	if strings.TrimSpace(current) == "" {
		return section + "\n"
	}
	return section + "\n\n" + strings.TrimLeft(current, " \t\r\n")
}

func updateDownloadNotes(ctx context.Context, tag, repository string, dryRun bool) error {
	if repository == "" {
		repository = os.Getenv("GITHUB_REPOSITORY")
	}
	if repository == "" {
		repository = updates.Repo
	}
	// `gh release view` also finds a draft, which the tags API does not.
	out, err := exec.CommandContext(ctx, "gh", "release", "view", tag, "--repo", repository, "--json", "body,assets").Output()
	if err != nil {
		return fmt.Errorf("gh release view: %w", err)
	}
	var found struct {
		Body   string `json:"body"`
		Assets []struct {
			Name string `json:"name"`
		} `json:"assets"`
	}
	if err := json.Unmarshal(out, &found); err != nil {
		return err
	}
	var names []string
	for _, asset := range found.Assets {
		names = append(names, asset.Name)
	}
	body := mergeDownloadNotes(found.Body, downloadNotes(tag, repository, names))
	if dryRun {
		fmt.Print(body)
		return nil
	}
	directory, err := os.MkdirTemp("", "neocloud-release-notes-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(directory)
	notes := filepath.Join(directory, "notes.md")
	if err := os.WriteFile(notes, []byte(body), 0o600); err != nil {
		return err
	}
	edit := exec.CommandContext(ctx, "gh", "release", "edit", tag, "--repo", repository, "--notes-file", notes)
	edit.Stdout, edit.Stderr = os.Stdout, os.Stderr
	return edit.Run()
}
