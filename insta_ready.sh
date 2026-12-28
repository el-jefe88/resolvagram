#!/bin/bash
#
# insta_ready.sh - turn DaVinci Resolve (Free, Linux) exports into
# Instagram-ready MP4 files (H.264 High + AAC, yuv420p, faststart).
#
# Resolve Free on Linux cannot encode H.264/AAC, so export DNxHR + PCM from
# Resolve, then run this script on the result.
#
# USAGE:
#   ./insta_ready.sh [options] file1.mov [file2.mov ...]
#
# OPTIONS:
#   -o, --outdir DIR     output folder (default: ./instagram_ready)
#   -f, --format NAME    keep      leave the picture size alone (default)
#                        reel      1080x1920 (9:16), padded with black if needed
#                        portrait  1080x1350 (4:5 feed)
#                        square    1080x1080 (1:1)
#                        landscape 1920x1080 (16:9)
#   -r, --fps N|keep     output frame rate (default: 30). Above 30 uses H.264 level 4.2.
#   -c, --crf N          quality, lower = better/bigger (default: 20)
#       --ffmpeg PATH    use a specific ffmpeg (or set the FFMPEG env var)
#       --force          overwrite existing outputs (default: skip them)
#   -n, --dry-run        print the ffmpeg command, run nothing
#   -h, --help           show this help
#
# EXAMPLES:
#   ./insta_ready.sh myedit.mov
#   ./insta_ready.sh --format reel --outdir ~/Videos/to_upload clip1.mov clip2.mov
#   ./insta_ready.sh --dry-run myedit.mov

set -uo pipefail

OUTDIR="instagram_ready"
FORMAT="keep"
FPS="30"
CRF="20"
DRY=0
FORCE=0
FFMPEG_BIN="${FFMPEG:-}"
INPUTS=()

usage() { sed -n '2,/^set -uo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
    case "$1" in
        -o|--outdir) OUTDIR="${2:?missing value for $1}"; shift 2 ;;
        -f|--format) FORMAT="${2:?missing value for $1}"; shift 2 ;;
        -r|--fps)    FPS="${2:?missing value for $1}"; shift 2 ;;
        -c|--crf)    CRF="${2:?missing value for $1}"; shift 2 ;;
        --ffmpeg)    FFMPEG_BIN="${2:?missing value for $1}"; shift 2 ;;
        --force)     FORCE=1; shift ;;
        -n|--dry-run) DRY=1; shift ;;
        -h|--help)   usage; exit 0 ;;
        --)          shift; while [ $# -gt 0 ]; do INPUTS+=("$1"); shift; done ;;
        -*)          echo "Unknown option: $1 (try --help)"; exit 1 ;;
        *)           INPUTS+=("$1"); shift ;;
    esac
done

if [ ${#INPUTS[@]} -eq 0 ]; then
    echo "No input files given. Try: $0 --help"
    exit 1
fi

if [ "$FPS" != "keep" ] && ! { [[ "$FPS" =~ ^[1-9][0-9]{0,2}$ ]] && [ "$FPS" -le 120 ]; }; then
    echo "Error: --fps must be a whole number such as 30, or the word keep."
    exit 1
fi
if ! { [[ "$CRF" =~ ^[1-3][0-9]$ ]] && [ "$CRF" -ge 14 ] && [ "$CRF" -le 30 ]; }; then
    echo "Error: --crf must be a whole number from 14 to 30 (20 is the default)."
    exit 1
fi

# ---- find an ffmpeg that actually has libx264 + aac -------------------------
# A stripped custom build (e.g. in /usr/local/bin) can shadow the full one, so
# we test every ffmpeg on the PATH instead of trusting the first.
can_encode() {
    local enc
    enc="$("$1" -hide_banner -encoders 2>/dev/null)" || return 1
    grep -qE ' libx264 ' <<< "$enc" && grep -qE '^ A[^ ]* +aac ' <<< "$enc"
}

if [ -n "$FFMPEG_BIN" ]; then
    if ! can_encode "$FFMPEG_BIN"; then
        echo "Error: '$FFMPEG_BIN' is missing libx264 or the aac encoder."
        exit 1
    fi
else
    candidates=(/usr/bin/ffmpeg)
    while IFS= read -r p; do candidates+=("$p"); done < <(type -ap ffmpeg 2>/dev/null)
    for c in "${candidates[@]}"; do
        if [ -x "$c" ] && can_encode "$c"; then FFMPEG_BIN="$c"; break; fi
    done
    if [ -z "$FFMPEG_BIN" ]; then
        echo "Error: no ffmpeg with libx264 + aac found."
        echo "Install the full build:  sudo apt install ffmpeg"
        echo "Then check:  /usr/bin/ffmpeg -encoders | grep -E 'libx264| aac '"
        exit 1
    fi
fi

FFPROBE_BIN="${FFMPEG_BIN%ffmpeg}ffprobe"
[ -x "$FFPROBE_BIN" ] || FFPROBE_BIN="ffprobe"

# ---- picture size ------------------------------------------------------------
case "$FORMAT" in
    keep)      VF="" ;;
    reel)      W=1080; H=1920 ;;
    portrait)  W=1080; H=1350 ;;
    square)    W=1080; H=1080 ;;
    landscape) W=1920; H=1080 ;;
    *) echo "Unknown format '$FORMAT' (use keep, reel, portrait, square, landscape)"; exit 1 ;;
esac
if [ "$FORMAT" != "keep" ]; then
    VF="scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2,setsar=1"
fi

LEVEL="4.0"
if [[ "$FPS" =~ ^[0-9]+$ ]] && [ "$FPS" -gt 30 ]; then LEVEL="4.2"; fi

echo "Using ffmpeg: $FFMPEG_BIN"
echo "Format: $FORMAT | fps: $FPS | crf: $CRF | output: $OUTDIR"
[ "$DRY" -eq 0 ] && mkdir -p "$OUTDIR"

ok=0; skipped=0; failed=0

for src in "${INPUTS[@]}"; do
    if [ ! -f "$src" ]; then
        echo "SKIP  $src  (file not found)"
        failed=$((failed + 1)); continue
    fi

    base="$(basename "$src")"
    out="$OUTDIR/${base%.*}_instagram.mp4"

    if [ -e "$out" ] && [ "$FORCE" -eq 0 ] && [ "$DRY" -eq 0 ]; then
        echo "SKIP  $out  (already exists, use --force to overwrite)"
        skipped=$((skipped + 1)); continue
    fi

    cmd=("$FFMPEG_BIN" -hide_banner -loglevel error -stats)
    [ "$FORCE" -eq 1 ] && cmd+=(-y)
    cmd+=(-i "$src")
    [ -n "$VF" ] && cmd+=(-vf "$VF")
    cmd+=(-c:v libx264 -profile:v high -level "$LEVEL" -pix_fmt yuv420p -crf "$CRF")
    [ "$FPS" != "keep" ] && cmd+=(-r "$FPS")
    cmd+=(-c:a aac -b:a 192k -ar 44100 -ac 2 -movflags +faststart "$out")

    if [ "$DRY" -eq 1 ]; then
        printf '%q ' "${cmd[@]}"; echo
        continue
    fi

    echo "CONVERT  $src  ->  $out"
    if "${cmd[@]}"; then
        info="$("$FFPROBE_BIN" -v error -select_streams v:0 \
            -show_entries stream=codec_name,profile,pix_fmt,width,height,r_frame_rate \
            -of csv=p=0 "$out" 2>/dev/null)"
        size="$(du -h "$out" | cut -f1)"
        echo "  done: $size  [video: $info]"
        ok=$((ok + 1))
    else
        echo "  FAILED: $src"
        rm -f "$out"
        failed=$((failed + 1))
    fi
done

[ "$DRY" -eq 1 ] && exit 0
echo ""
echo "Finished: $ok converted, $skipped skipped, $failed failed. Output: $OUTDIR"
[ "$failed" -eq 0 ]
