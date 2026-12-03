---
name: init-agent-repo
description: Bootstrap a repo for agent work - generate a lean project CLAUDE.md (build/test commands, directory map, architectural invariants, under 150 lines) plus PLAN.md and PROGRESS.md templates, and on request a PROJECT-PROFILE.md for the multi-agent system (CONTROLLER plus workers). Use when opening a new or existing repo that has no CLAUDE.md, when asked to "init", "set up agents", "bootstrap" or "onboard" a repo, or when the existing CLAUDE.md is bloated and needs trimming.
---

# init-agent-repo

Produce three files at the repo root. Keep the CLAUDE.md factual and short: it loads into every session,
so every line costs tokens forever.

## Steps

1. **Detect, don't guess.** Run `scripts/detect.sh` from the repo root and use its stdout. It lists build
   files, package managers, CI workflows, top-level directories and existing agent files. Do not read
   the script itself.
2. **Confirm commands.** Pick the real build, test, lint and run commands from the build files and CI
   config (CI is the most reliable source). Run the cheapest one (for example a lint or a single test
   task) to prove it works if that takes under a minute; otherwise mark it `(unverified)`.
3. **Map directories.** One line per top-level directory or module that matters, saying what lives there.
   Skip generated, vendored and build output directories.
4. **Find invariants.** Only rules a newcomer would break without being told: layering and dependency
   direction, public API rules, generated-code rules, naming, threading, things that must change
   together. Take them from READMEs, CONTRIBUTING, ADRs and the code. If you can't find evidence, leave it out.
5. **Write the files** from the templates below. If a CLAUDE.md exists, merge: keep its correct, specific
   facts, drop generic advice and anything the code already makes obvious, and show me the diff.
   Never overwrite an existing PLAN.md or PROGRESS.md.
6. **Keep agent files local:** these files are never committed. Make sure `.gitignore` lists `CLAUDE.md`, `AGENTS.md`,
   `PLAN.md`, `PROGRESS.md`, `PROJECT-PROFILE.md` and `.agents/` (append only the missing lines; in an
   employer/client repo write them to `.git/info/exclude` instead). Verify with
   `git check-ignore CLAUDE.md PLAN.md PROGRESS.md`. If `git ls-files` shows one is already tracked, report
   it and leave it. Then check `wc -l CLAUDE.md` is under 150.
7. **Agent system (only if the owner asks for it, or says "use the agent system"):**
   - Fill `../agent-system/references/PROJECT-PROFILE.template.md` (relative to this skill's base directory) from what steps 1-4 found and ask the owner only for
     what can't be detected (worktree base path, secrets file location, path ownership per role).
     Keep it under 60 lines.
   - Save it outside the repo as `${AGENT_PROFILES_DIR:-~/.agents/profiles}/<PROJECT>-PROFILE.md` (it holds local paths).
     Only if the owner asks, put it in the repo as `.agents/PROJECT-PROFILE.md` (ignored per step 6).
   - Add a 3-line `## Agent system` section to the project CLAUDE.md: handbook
     (the `agent-system` skill), the profile path, integration/production branches.
   - Finish by telling the owner to start sessions named after their roles and run `/controller`,
     `/main-dev`, `/sec-dev` or `/inspector` in each.

## CLAUDE.md template

```markdown
# <Project name>

<One sentence: what this is and who uses it.>

## Commands
- Build: `<cmd>`
- Test (all): `<cmd>`
- Test (single): `<cmd>`
- Lint/format: `<cmd>`
- Run: `<cmd>`

## Directory map
- `<dir>/`: <what lives here>

## Architectural invariants
- <rule a newcomer would break>

## Workflow
- Multi-file changes: spec in `PLAN.md`, state in `PROGRESS.md`, approval before code.
- <branching/PR rule if the repo has one>
```

What does not belong in it: generic coding advice (already global), long explanations, file-by-file
listings, secrets, tool tutorials, anything that changes weekly.

## PLAN.md template

```markdown
# Plan: <feature or change>

## Goal
<What done looks like, in one or two sentences.>

## Approach
<Chosen approach and why; rejected alternatives in one line each.>

## Files
- `<path>`: <change>

## Steps
1. <step> -> verify: <command or check>

## Out of scope
- <thing deliberately not done>

Status: DRAFT (awaiting approval)
```

## PROGRESS.md template

```markdown
# Progress: <feature or change>

Plan: PLAN.md | Branch: <branch> | Base: <commit>

## Done
- [x] Step 1: <summary> (commit <sha>, tests: <cmd> -> PASS)

## Next
- [ ] Step 2: <summary>

## Blockers / decisions
- <none>
```
