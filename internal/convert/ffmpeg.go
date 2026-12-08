package convert

import (
	"bufio"
	"bytes"
	"context"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"
)

// FFmpeg converts sound and video when the server has ffmpeg. It reads and
// writes files, so a media file is decrypted into a private temporary folder
// while it is converted; servers set to keep every byte encrypted on disk
// (NEOCLOUD_OFFICE_PREVIEW=false) do not offer it.
type FFmpeg struct{}

func (FFmpeg) Name() string { return "ffmpeg" }

var plainFilesAllowed atomic.Bool

func init() { plainFilesAllowed.Store(true) }

// Configure sets whether conversions may decrypt files into a private
// temporary folder (FFmpeg needs that).
func Configure(allowPlainFiles bool) { plainFilesAllowed.Store(allowPlainFiles) }

type ffmpegTools struct {
	path     string
	encoders map[string]bool
}

var ffmpegFound = sync.OnceValue(func() ffmpegTools {
	path, err := exec.LookPath("ffmpeg")
	if err != nil {
		return ffmpegTools{}
	}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	command := exec.CommandContext(ctx, path, "-hide_banner", "-encoders")
	command.Env = toolEnvironment()
	out, err := command.Output()
	if err != nil {
		return ffmpegTools{}
	}
	encoders := map[string]bool{}
	scanner := bufio.NewScanner(bytes.NewReader(out))
	for scanner.Scan() {
		fields := strings.Fields(scanner.Text())
		if len(fields) >= 2 && len(fields[0]) == 6 {
			encoders[fields[1]] = true
		}
	}
	return ffmpegTools{path: path, encoders: encoders}
})

// demuxers name the reader for each input format. Forcing it means a file
// is only ever read as what its name says: a crafted playlist named .mp4 is
// not followed to other files.
var demuxers = map[string]string{
	"mp3": "mp3", "m4a": "mov", "aac": "aac", "wav": "wav", "flac": "flac", "ogg": "ogg", "opus": "ogg",
	"mp4": "mov", "mov": "mov", "webm": "matroska", "mkv": "matroska", "avi": "avi",
}

type mediaOutput struct {
	encoders []string // all needed
	args     []string
}

var mediaOutputs = map[string]mediaOutput{
	"mp3":  {[]string{"libmp3lame"}, []string{"-vn", "-c:a", "libmp3lame", "-q:a", "2", "-f", "mp3"}},
	"m4a":  {[]string{"aac"}, []string{"-vn", "-c:a", "aac", "-b:a", "192k", "-f", "ipod"}},
	"aac":  {[]string{"aac"}, []string{"-vn", "-c:a", "aac", "-b:a", "192k", "-f", "adts"}},
	"wav":  {[]string{"pcm_s16le"}, []string{"-vn", "-c:a", "pcm_s16le", "-f", "wav"}},
	"flac": {[]string{"flac"}, []string{"-vn", "-c:a", "flac", "-f", "flac"}},
	"ogg":  {[]string{"libvorbis"}, []string{"-vn", "-c:a", "libvorbis", "-q:a", "5", "-f", "ogg"}},
	"opus": {[]string{"libopus"}, []string{"-vn", "-c:a", "libopus", "-b:a", "128k", "-f", "opus"}},
	"mp4":  {[]string{"libx264", "aac"}, []string{"-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", "-f", "mp4"}},
	"mov":  {[]string{"libx264", "aac"}, []string{"-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", "-f", "mov"}},
	"mkv":  {[]string{"libx264", "aac"}, []string{"-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-c:a", "aac", "-b:a", "160k", "-f", "matroska"}},
	"webm": {[]string{"libvpx-vp9", "libopus"}, []string{"-c:v", "libvpx-vp9", "-crf", "32", "-b:v", "0", "-row-mt", "1", "-deadline", "good", "-cpu-used", "4", "-c:a", "libopus", "-b:a", "128k", "-f", "webm"}},
	"avi":  {[]string{"mpeg4", "libmp3lame"}, []string{"-c:v", "mpeg4", "-q:v", "4", "-c:a", "libmp3lame", "-q:a", "3", "-f", "avi"}},
	// The first 30 seconds as an animation 640 pixels wide at most.
	"gif": {[]string{"gif"}, []string{"-t", "30", "-an", "-vf", "fps=12,scale='min(640,iw)':-2:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse", "-loop", "0", "-f", "gif"}},
}

var (
	audioFormats = []string{"mp3", "m4a", "aac", "wav", "flac", "ogg", "opus"}
	videoFormats = []string{"mp4", "webm", "mkv", "mov", "avi"}
)

func (FFmpeg) Steps() []Step {
	tools := ffmpegFound()
	if tools.path == "" || !plainFilesAllowed.Load() {
		return nil
	}
	usable := func(to string) bool {
		for _, encoder := range mediaOutputs[to].encoders {
			if !tools.encoders[encoder] {
				return false
			}
		}
		return true
	}
	var steps []Step
	add := func(from, to string, final bool) {
		if from != to && usable(to) {
			steps = append(steps, Step{From: from, To: to, Cost: costExact, Streams: true, Final: final, Run: ffmpegStep(tools.path, from, to)})
		}
	}
	for _, from := range audioFormats {
		for _, to := range audioFormats {
			add(from, to, false)
		}
	}
	for _, from := range videoFormats {
		for _, to := range videoFormats {
			add(from, to, false)
		}
		for _, to := range audioFormats {
			add(from, to, false)
		}
		add(from, "gif", true)
	}
	return steps
}

func ffmpegStep(binary, from, to string) func(context.Context, *Value) (*Value, error) {
	return func(ctx context.Context, in *Value) (*Value, error) {
		source, err := in.File(byID[from].Ext)
		if err != nil {
			return nil, err
		}
		target, err := in.TempFile(byID[to].Ext)
		if err != nil {
			return nil, err
		}
		args := []string{"-nostdin", "-hide_banner", "-loglevel", "error", "-threads", "2",
			"-protocol_whitelist", "file", "-f", demuxers[from], "-i", "file:" + source,
			"-map_metadata", "0", "-fs", strconv.FormatInt(MaxOutputBytes, 10)}
		args = append(args, mediaOutputs[to].args...)
		args = append(args, "-y", "file:"+target)
		command := exec.CommandContext(ctx, binary, args...)
		command.Env = toolEnvironment()
		command.WaitDelay = 2 * time.Second
		command.Stderr = &cappedBuffer{limit: 64 << 10}
		if err := command.Run(); err != nil {
			_ = os.Remove(target)
			if ctx.Err() != nil {
				return nil, ctx.Err()
			}
			return nil, ErrFailed
		}
		next := in.derive()
		next.Path = target
		return next, nil
	}
}
