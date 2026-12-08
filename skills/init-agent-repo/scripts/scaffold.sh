#!/usr/bin/env bash
# Create any missing agent files at the repo root and keep them out of git. Never overwrites.
#   scaffold.sh [--local-exclude]   ignore via .git/info/exclude instead of .gitignore
set -euo pipefail

assets="$(cd "$(dirname "$0")/../assets" && pwd)"
local_exclude=0
case "${1:-}" in
  "") ;;
  --local-exclude) local_exclude=1 ;;
  *) echo "unknown option: $1" >&2; exit 2 ;;
esac
root="$(git rev-parse --show-toplevel)"
cd "$root"

exists() { [ -e "$1" ] || [ -L "$1" ]; }

for f in AGENTS.md PLAN.md PROGRESS.md; do
  if exists "$f"; then echo "keep    $f"; else cp "$assets/$f" "$f"; echo "create  $f"; fi
done

for f in CLAUDE.md GEMINI.md; do
  if ! exists "$f"; then echo "@AGENTS.md" > "$f"; echo "create  $f"
  elif [ "$f" -ef AGENTS.md ] || grep -q '@AGENTS.md' "$f"; then echo "keep    $f"
  else echo "migrate $f (does not import AGENTS.md)"; fi
done

if [ "$local_exclude" = 1 ]; then ignore="$(git rev-parse --git-path info/exclude)"; else ignore=.gitignore; fi
mkdir -p "$(dirname "$ignore")"
for f in AGENTS.md CLAUDE.md GEMINI.md PLAN.md PROGRESS.md PROJECT-PROFILE.md .agents/; do
  if [ -n "$(git ls-files -- "$f")" ]; then echo "tracked $f"; continue; fi
  if git check-ignore -q "$f"; then continue; fi
  if [ -s "$ignore" ] && [ -n "$(tail -c 1 "$ignore")" ]; then echo >> "$ignore"; fi
  echo "$f" >> "$ignore"
  echo "ignore  $f ($ignore)"
done
