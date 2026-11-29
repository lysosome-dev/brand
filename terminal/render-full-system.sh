#!/usr/bin/env bash
# Full-machine terminal art: real `lysosome scan` output (no --no-system) on a synthetic
# home with code, agent worktrees, local AI models, Docker, Xcode and package caches.
#   terminal/render-full-system.sh <path-to-lysosome-binary> <empty-scratch-dir>
# Needs macOS (APFS clones) and script(1). The scan runs under `env -i` with HOME set to
# the demo home and PATH set to the demo's fake-bin (git plus synthetic docker/xcrun), so
# nothing from the real machine can appear; the demo path is rewritten to /Users/dev.
set -euo pipefail
bin="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; dir="$2"; here="$(cd "$(dirname "$0")" && pwd)"
H="$dir/home"; FB="$dir/fake-bin"
"$here/make-demo-tree.sh" "$H"
"$here/make-demo-system.sh" "$H" "$FB"
capture() { # theme out.ansi
  ( cd "$H" && env -i HOME="$H" PATH="$FB" USER=dev LANG=en_US.UTF-8 TERM=xterm-256color COLORTERM=truecolor \
      LYSOSOME_THEME="$1" /usr/bin/script -q "$dir/full-$1.raw" /bin/sh -c "\"$bin\" scan \"$H/code\" \"$H/.worktrees\" 2>/dev/null" >/dev/null )
  LC_ALL=C perl -pe "s#\Q$H\E#/Users/dev#g; s/\r\$//; s/[\x04\x08]//g" "$dir/full-$1.raw" | perl -0pe 's/\A\^D\n?//; s/\^D\s*\z/\n/' > "$2"
  if grep -q "$HOME\|$H" "$2"; then echo "refusing: a real or scratch path leaked into $2" >&2; exit 1; fi
}
short() { # drop the copy-paste cleanup commands block (like scan-short.ansi) and the closing app tip
  awk '/Suggested cleanup/{skip=1} skip&&/Removing a worktree keeps/{skip=0; getline; next} !skip' "$1" \
    | awk '/Tip: /{next} 1' | perl -0pe 's/\n+\z/\n/' > "$2"; }
capture dark "$dir/full-dark.ansi";   short "$dir/full-dark.ansi" "$here/scan-full-system.ansi"
capture light "$dir/full-light.ansi"; short "$dir/full-light.ansi" "$dir/scan-full-system-light.ansi"
cmd="lysosome scan ~/code ~/.worktrees"; title="example output · synthetic demo"
node "$here/../scripts/ansi-to-svg.mjs" "$here/scan-full-system.ansi" "$here/scan-full-system-dark.svg" --cmd "$cmd" --title "$title" --theme dark
node "$here/../scripts/ansi-to-svg.mjs" "$dir/scan-full-system-light.ansi" "$here/scan-full-system-light.svg" --cmd "$cmd" --title "$title" --theme light
