#!/bin/sh
# Generate images with the Codex CLI (ChatGPT subscription) and copy them out.
# Usage: sh gen.sh <prompt-file> <out-dir> [--ref image ...]
set -eu

die() { echo "gen.sh: $*" >&2; exit 1; }

[ $# -ge 2 ] || die "usage: gen.sh <prompt-file> <out-dir> [--ref image ...]"
prompt=$1
out=$2
shift 2
[ -f "$prompt" ] || die "prompt file not found: $prompt"
command -v codex >/dev/null 2>&1 ||
  die "codex CLI not found; install: curl -fsSL https://chatgpt.com/codex/install.sh | sh"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
log=$work/codex.log

# Copy reference images into the work dir, numbered to keep their order.
n=0
while [ $# -gt 0 ]; do
  [ "$1" = --ref ] && [ $# -ge 2 ] || die "unknown or incomplete argument: $1"
  [ -f "$2" ] || die "reference image not found: $2"
  n=$((n + 1))
  cp "$2" "$work/ref_$(printf %02d "$n").${2##*.}"
  shift 2
done
set --
for f in "$work"/ref_*; do
  [ -e "$f" ] && set -- "$@" -i "$f"
done

mkdir -p "$out"

# Run Codex isolated in the empty work dir; the prompt goes in on stdin.
if ! codex exec --ephemeral --skip-git-repo-check --ignore-user-config --ignore-rules \
  -s read-only -C "$work" -c model_reasoning_effort=low "$@" - <"$prompt" >"$log" 2>&1; then
  tail -n 20 "$log" >&2
  die "codex exec failed"
fi

# Take the PNGs from this session's folder, not from paths the model reports.
sid=$(grep -m1 -oiE 'session id: *[0-9a-f-]+' "$log" | awk '{print $NF}' || true)
src=${CODEX_HOME:-$HOME/.codex}/generated_images/$sid
if [ -z "$sid" ] || ! ls "$src"/*.png >/dev/null 2>&1; then
  tail -n 20 "$log" >&2
  die "no image generated"
fi
for f in "$src"/*.png; do
  cp "$f" "$out/"
  echo "$out/$(basename "$f")"
done
