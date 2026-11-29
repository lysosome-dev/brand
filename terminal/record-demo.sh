#!/usr/bin/env bash
# Record the demo-video source: a real `lysosome scan`, then a real `lysosome clean --yes`, on the synthetic demo
# tree from make-demo-tree.sh. Writes terminal/demo-<theme>.cast (asciicast v2, real output and real timing; the
# command typed is exactly the command run). Demo videos and ads render it. If agg is
# installed (brew install agg), also writes a
# preview, terminal/demo-<theme>.mp4 (with ffmpeg) or .gif.
#   terminal/record-demo.sh <path-to-lysosome-binary> <empty-scratch-dir> [dark|light]
# Needs macOS (APFS clones keep the ~14 GB tree at ~70 MB of real disk), python3 and git.
#
# Safety: HOME is the scratch tree; clean is limited to --worktrees --artifacts under the two demo roots (no
# caches, no Docker, no gh); the Trash is LYSOSOME_TRASH_DIR=<scratch>/home/.Trash. Nothing outside the scratch
# dir is moved or deleted. The scratch path is rewritten to /Users/dev in the recording.
set -euo pipefail
bin="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; dir="$(mkdir -p "$2" && cd "$2" && pwd -P)"; theme="${3:-dark}"
here="$(cd "$(dirname "$0")" && pwd)"
H="$dir/home"
"$here/make-demo-tree.sh" "$H" >/dev/null
mkdir -p "$dir/bin" "$H/.Trash"
ln -sf "$bin" "$dir/bin/lysosome"   # so the typed command is plain `lysosome`
out="$here/demo-$theme.cast"

python3 "$here/../scripts/record-asciicast.py" --out "$out" --cwd "$H" --cols 120 --rows 40 \
  --title "lysosome scan + clean · synthetic demo" \
  --unset NO_COLOR --unset COLORFGBG \
  --env HOME="$H" --env PATH="$dir/bin:/usr/bin:/bin" --env TERM=xterm-256color --env COLORTERM=truecolor \
  --env LYSOSOME_THEME="$theme" --env LYSOSOME_TRASH_DIR="$H/.Trash" --env GIT_CONFIG_GLOBAL=/dev/null \
  --rewrite "$H=/Users/dev" \
  --step "lysosome scan ~/code ~/.worktrees --no-system" \
  --step "lysosome clean ~/code ~/.worktrees --worktrees --artifacts --no-gh --yes"

# belt and braces: the real user name must not appear anywhere in what we publish
if grep -q "/Users/$(id -un)" "$out"; then echo "refusing: $out contains /Users/$(id -un)" >&2; rm -f "$out"; exit 1; fi

if command -v agg >/dev/null; then
  if [ "$theme" = dark ]; then
    # bg, fg, then the 16 ANSI colors (the CLI uses truecolor for tiers; these cover the rest)
    pal=0b0812,eee8f7,1a1526,ff4d7e,6ef0b0,ffc15e,92a9ff,ff4d7e,6ef0b0,a99fbd,6f6585,ff4d7e,6ef0b0,ffc15e,92a9ff,ff4d7e,6ef0b0,eee8f7
  else
    pal=f6f3fa,1b1426,1b1426,d11d54,0b8a57,a35f00,3a57d1,d11d54,0b8a57,5f5573,8d84a0,d11d54,0b8a57,a35f00,3a57d1,d11d54,0b8a57,1b1426
  fi
  agg --font-family "JetBrains Mono,Menlo" --font-size 16 --theme "$pal" "$out" "${out%.cast}.gif"
  if command -v ffmpeg >/dev/null; then  # mp4 preview for PRs and ad review; the ad itself renders from the .cast
    ffmpeg -loglevel error -y -i "${out%.cast}.gif" -movflags +faststart -pix_fmt yuv420p \
      -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" "${out%.cast}.mp4"
    rm -f "${out%.cast}.gif"
  fi
fi
