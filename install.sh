#!/usr/bin/env bash
# Install control-tower skills into the shared skills hub (~/.agents/skills), point
# Claude Code / Gemini / Cursor skill folders at it. Safe to re-run.
#   ./install.sh                 link this repo's skills into the hub
#   ./install.sh --tower         also link the optional `tower` CLI into ~/.local/bin (needs tmux)
#   ./install.sh --community     also install the curated community skills
#   ./install.sh --global-rules  also install templates/CLAUDE.global.md if ~/.claude/CLAUDE.md is missing
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
HUB="$HOME/.agents/skills"
PROFILES="$HOME/.agents/profiles"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.agents/backups/$STAMP"
BIN="${TOWER_BIN_DIR:-$HOME/.local/bin}"
TOWER=0
COMMUNITY=0
GLOBAL_RULES=0
for a in "$@"; do
  case "$a" in
    --tower) TOWER=1 ;;
    --community) COMMUNITY=1 ;;
    --global-rules) GLOBAL_RULES=1 ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

mkdir -p "$HUB" "$PROFILES"

# Point a harness skills folder at the hub, moving any existing skills into the hub first.
link_harness() {
  local dir="$1"
  [ -d "$(dirname "$dir")" ] || return 0
  if [ -L "$dir" ]; then
    [ "$(readlink "$dir")" = "$HUB" ] && { echo "ok     $dir -> hub"; return 0; }
    mkdir -p "$BACKUP"; mv "$dir" "$BACKUP/$(basename "$(dirname "$dir")" | tr -d .)-skills-link"
  elif [ -d "$dir" ]; then
    mkdir -p "$BACKUP"; cp -a "$dir" "$BACKUP/$(basename "$(dirname "$dir")" | tr -d .)-skills"
    for s in "$dir"/* "$dir"/.[!.]*; do
      [ -e "$s" ] || continue
      local name; name="$(basename "$s")"
      if [ -e "$HUB/$name" ]; then echo "keep   $HUB/$name (hub copy wins; old one backed up in $BACKUP)"
      else mv "$s" "$HUB/$name"; fi
    done
    rm -rf "$dir"
  fi
  ln -s "$HUB" "$dir"
  echo "linked $dir -> hub"
}

link_harness "$HOME/.claude/skills"
link_harness "$HOME/.gemini/skills"
link_harness "$HOME/.cursor/skills"

# Link this repo's skills so `git pull` updates them everywhere.
for s in "$REPO"/skills/*/; do
  name="$(basename "$s")"
  target="$HUB/$name"
  if [ -L "$target" ] || [ ! -e "$target" ]; then
    ln -sfn "${s%/}" "$target"
    echo "skill  $name"
  else
    mkdir -p "$BACKUP"; mv "$target" "$BACKUP/$name"
    ln -s "${s%/}" "$target"
    echo "skill  $name (replaced a real folder; backup in $BACKUP)"
  fi
done

# Drop hub links left behind by renamed skills of this repo.
for l in "$HUB"/*; do
  [ -L "$l" ] && [ ! -e "$l" ] || continue
  case "$(readlink "$l")" in "$REPO"/skills/*) rm "$l"; echo "removed stale link $(basename "$l")" ;; esac
done

if [ "$TOWER" = 1 ]; then
  mkdir -p "$BIN"
  ln -sfn "$REPO/bin/tower" "$BIN/tower"
  echo "cli    $BIN/tower"
  case ":$PATH:" in *":$BIN:"*) ;; *) echo "note   add $BIN to PATH to use tower" ;; esac
  command -v tmux >/dev/null || echo "note   tower needs tmux (brew install tmux / apt install tmux)"
fi

if [ "$COMMUNITY" = 1 ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  git clone -q --depth 1 https://github.com/anthropics/skills.git "$tmp/anthropic"
  git clone -q --depth 1 https://github.com/obra/superpowers.git "$tmp/superpowers"
  git clone -q --depth 1 https://github.com/multica-ai/andrej-karpathy-skills.git "$tmp/karpathy"
  copy_skill() { rm -rf "$HUB/$(basename "$1")"; cp -R "$1" "$HUB/"; echo "community $(basename "$1")"; }
  copy_skill "$tmp/anthropic/skills/skill-creator"
  for s in brainstorming writing-plans executing-plans subagent-driven-development test-driven-development \
    requesting-code-review receiving-code-review verification-before-completion; do
    copy_skill "$tmp/superpowers/skills/$s"
  done
  cp "$tmp/superpowers/LICENSE" "$HUB/brainstorming/LICENSE-superpowers.txt"
  copy_skill "$tmp/karpathy/skills/karpathy-guidelines"
  # The upstream brainstorming trigger fires on almost every task; narrow it.
  python3 - "$HUB/brainstorming/SKILL.md" <<'PY'
import re, sys
p = sys.argv[1]; t = open(p).read()
t = re.sub(r'^description: .*$', 'description: Use before building a new feature, component or behavior change whose requirements are unclear - asks the questions, compares approaches and writes a short design spec for approval before any code. Skip for small, fully specified tasks.', t, count=1, flags=re.M)
open(p, 'w').write(t)
PY
fi

if [ "$GLOBAL_RULES" = 1 ]; then
  mkdir -p "$HOME/.claude"
  if [ -e "$HOME/.claude/CLAUDE.md" ]; then
    echo "rules  ~/.claude/CLAUDE.md exists; left alone (template: $REPO/templates/CLAUDE.global.md)"
  else
    cp "$REPO/templates/CLAUDE.global.md" "$HOME/.claude/CLAUDE.md"
    echo "rules  installed ~/.claude/CLAUDE.md (fill in the Personal section)"
  fi
fi

echo "done. Profiles go in $PROFILES/<PROJECT>-PROFILE.md"
