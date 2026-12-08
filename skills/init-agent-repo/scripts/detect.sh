#!/usr/bin/env bash
# Print a compact fingerprint of the repo in the current directory for init-agent-repo.
set -u
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1
echo "root: $root"
echo "branch: $(git branch --show-current 2>/dev/null || echo none)"

echo "## build files"
for f in settings.gradle.kts settings.gradle build.gradle.kts build.gradle gradlew package.json pnpm-lock.yaml \
  yarn.lock bun.lockb Cargo.toml go.mod pyproject.toml requirements.txt setup.py Gemfile Makefile \
  CMakeLists.txt Package.swift Podfile pubspec.yaml composer.json pom.xml Dockerfile docker-compose.yml; do
  [ -e "$f" ] && echo "- $f"
done
[ -f package.json ] && command -v python3 >/dev/null && python3 -c \
  'import json;s=json.load(open("package.json")).get("scripts",{});[print(f"  npm script {k}: {v}") for k,v in s.items()]'
[ -f settings.gradle.kts ] && grep -E '^[[:space:]]*include[[:space:](]' settings.gradle.kts | head -30 | sed 's/^/  /'
[ -f settings.gradle ] && grep -E '^[[:space:]]*include[[:space:](]' settings.gradle | head -30 | sed 's/^/  /'

echo "## CI"
for d in .github/workflows .gitlab-ci.yml .circleci bitrise.yml Jenkinsfile; do
  [ -e "$d" ] || continue
  if [ -d "$d" ]; then
    for w in "$d"/*; do
      echo "- $w"
      grep -E '^\s*(run|- run):' "$w" 2>/dev/null | sed 's/^ */    /' | head -12
    done
  else
    echo "- $d"
  fi
done

echo "## top-level dirs"
for d in */; do
  case "$d" in node_modules/|build/|dist/|out/|target/|.gradle/|vendor/) continue;; esac
  n=$(git ls-files "$d" 2>/dev/null | wc -l | tr -d ' ')
  echo "- ${d%/} ($n tracked files)"
done

echo "## agent and doc files"
for f in AGENTS.md CLAUDE.md GEMINI.md .cursorrules PLAN.md PROGRESS.md README.md CONTRIBUTING.md \
  ARCHITECTURE.md docs/adr .claude/settings.json .claude/skills; do
  [ -e "$f" ] && echo "- $f$( [ -f "$f" ] && echo " ($(wc -l <"$f" | tr -d ' ') lines)")"
done
exit 0
