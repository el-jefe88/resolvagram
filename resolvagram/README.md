# Resolvagram

**Turn DaVinci Resolve (Free, Linux) exports into Instagram-ready MP4s with one command.**

DaVinci Resolve Free on Linux can't encode H.264 video or AAC audio, so what it exports (DNxHR, MPEG-4, PCM audio) gets rejected or mangled by Instagram's uploader. `insta_ready.sh` closes that gap: export from Resolve in the format it *can* make well, run the script, upload the result.

**Resolvagram** is the companion to [Paper Edit → Clips](#related-projects): Paper Edit → Clips gets footage *into* Resolve, Resolvagram gets your finished edit *out* to Instagram. New here? Start with [WORKFLOW_AND_WALKTHROUGH.md](WORKFLOW_AND_WALKTHROUGH.md), or build your command in `resolvagram.html` (open it in any browser).

---

## What it converts

| Property | From Resolve (Linux, Free) | To Instagram-ready MP4 |
|---|---|---|
| Video codec | DNxHR, MPEG-4, or other non-H.264 | H.264 (`libx264`, High profile, level 4.0) |
| Pixel format | 10-bit or 4:2:2 | 8-bit `yuv420p` |
| Audio | Uncompressed linear PCM | AAC stereo, 192 kbps, 44.1 kHz |
| File layout | Metadata at the end | `+faststart` (metadata at the front) |
| Frame rate | Whatever the timeline was | 30 fps by default (`--fps keep` to leave it alone) |

The default run is exactly this command, wrapped in safety checks:

```bash
ffmpeg -i input.mov -c:v libx264 -profile:v high -level 4.0 -pix_fmt yuv420p -crf 20 -r 30 \
       -c:a aac -b:a 192k -ar 44100 -ac 2 -movflags +faststart input_instagram.mp4
```

---

## Quick start

**1. Export from Resolve** (Deliver page → Custom Export):

- Format: **QuickTime**
- Video codec: **DNxHR**, type **DNxHR HQ** (or HQX for 10-bit)
- Audio codec: **Linear PCM**
- Resolution: set the timeline to what you want to post (for example 1080 × 1920 for a Reel) in *Project Settings → Master Settings*.

**2. Convert:**

```bash
chmod +x insta_ready.sh
./insta_ready.sh myedit.mov
# → instagram_ready/myedit_instagram.mp4
```

**3. Upload** the `_instagram.mp4` file. See [UPLOAD_AND_PROMOTE.md](UPLOAD_AND_PROMOTE.md) for the full walkthrough.

---

## Run it from the browser, offline

A web page can't run ffmpeg by itself, so Resolvagram includes a tiny helper that runs on your own computer (Python 3 is already on Debian and Ubuntu, nothing to install):

```bash
python3 resolvagram_server.py
```

Your browser opens `http://127.0.0.1:8765/`. Type your clip names, set the folder that holds them, press **Convert now**, and watch the progress in the page. No internet is used. The helper only accepts connections from your own machine and stops when you press Ctrl+C.

Repo: https://github.com/el-jefe88/resolvagram

---

## Options

```text
./insta_ready.sh [options] file1.mov [file2.mov ...]

  -o, --outdir DIR     output folder (default: ./instagram_ready)
  -f, --format NAME    keep (default) | reel 1080x1920 | portrait 1080x1350
                       | square 1080x1080 | landscape 1920x1080
  -r, --fps N|keep     output frame rate (default 30; above 30 uses level 4.2)
  -c, --crf N          quality, lower = better and bigger (default 20)
      --ffmpeg PATH    use a specific ffmpeg (or set FFMPEG=...)
      --force          overwrite existing outputs (default: skip)
  -n, --dry-run        print the ffmpeg command, run nothing
```

Examples:

```bash
./insta_ready.sh --format reel clip1.mov clip2.mov      # batch, vertical
./insta_ready.sh --format portrait --outdir ~/to_upload edit.mov
./insta_ready.sh --dry-run edit.mov                      # just show the command
```

`reel`, `portrait`, `square` and `landscape` scale the picture to fit and pad with black bars if the aspect ratio differs, so nothing is cropped.

---

## The two-ffmpegs gotcha

Many Linux machines end up with two ffmpeg binaries: a stripped custom build in `/usr/local/bin` (found first on the `PATH`) and the full distribution build in `/usr/bin`. The stripped one often lacks `libx264`, so a plain `ffmpeg` call fails with an "unknown encoder" error.

`insta_ready.sh` tests every ffmpeg it can find and uses the first one that has both `libx264` and the `aac` encoder, then prints which one it picked. To check by hand:

```bash
which -a ffmpeg
/usr/bin/ffmpeg -encoders | grep -E 'libx264| aac '
```

Install the full build if needed: `sudo apt install ffmpeg`.

---

## Requirements

- Linux with `bash` (tested on Debian/Ubuntu)
- An `ffmpeg` build with `libx264` and the native `aac` encoder (the standard `apt install ffmpeg` has both)
- `ffprobe` (ships with ffmpeg) for the post-conversion summary

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Unknown encoder 'libx264'` | A stripped ffmpeg is first on your PATH. Run the script (it finds the right one) or call `/usr/bin/ffmpeg` directly |
| `Error: no ffmpeg with libx264 + aac found` | `sudo apt install ffmpeg` |
| `Permission denied` | `chmod +x insta_ready.sh` |
| Output skipped | It already exists. Add `--force` |
| Black bars on a Reel | The source isn't 9:16. Set the Resolve timeline to 1080 × 1920 before exporting |
| Upload still rejected | Check the file with `ffprobe` (expect `h264`, `yuv420p`, `aac`) and re-check Instagram's current limits |

---

## Publishing this folder to GitHub

```bash
cd resolvagram
git init
git add .
git commit -m "Resolve to Instagram converter"
git branch -M main
git remote add origin https://github.com/el-jefe88/resolvagram.git
git push -u origin main
```

Create the empty repository on github.com first (no README), then run the commands above. Add a license (MIT is a common choice for small tools) via *Add file → Create new file → LICENSE* on GitHub.

---

## Related projects

- **Paper Edit → Clips**: log in/out points from a paper edit, then batch-convert the segments to DNxHR proxies and full-quality files for Resolve.

Together: *paper edit → DNxHR clips → edit in Resolve → Instagram-ready MP4.*
