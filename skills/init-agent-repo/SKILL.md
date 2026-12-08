---
name: init-agent-repo
description: Bootstrap a repo for any coding agent - generate a lean AGENTS.md (build/test commands, directory map, architectural invariants, under 150 lines), CLAUDE.md and GEMINI.md pointers to it, PLAN.md and PROGRESS.md, and on request a PROJECT-PROFILE.md for the multi-agent system. Use when a repo has no AGENTS.md, when asked to "init", "set up agents", "bootstrap" or "onboard" a repo, or when its agent instructions are bloated or live only in CLAUDE.md.
---

# init-agent-repo

`AGENTS.md` is the one instructions file. `CLAUDE.md` and `GEMINI.md` only import it, so every agent reads
the same rules. It loads into every session, so keep it short and factual.

Script and template paths are relative to this skill's folder; run the scripts from the target repo.

## Steps

1. **Detect.** Run `scripts/detect.sh` and use its output. Don't read the script.
2. **Scaffold.** Run `scripts/scaffold.sh` (add `--local-exclude` in an employer or client repo). It creates
   only missing files, ignores them in git, and prints what it did. It never overwrites.
3. **Migrate.** If it reports `migrate`, move the shared content of that file into `AGENTS.md`, leave
   `@AGENTS.md` plus anything specific to that one agent, and show the owner the diff.
4. **Fill `AGENTS.md`:**
   - Commands: take them from the build files and CI config. Run the cheapest one if it takes under a
     minute; otherwise mark it `(unverified)`.
   - Directory map: one line per directory that matters. Skip generated, vendored and build output.
   - Invariants: only rules a newcomer would break without being told, with evidence in the docs or code.
   - Delete any line you can't fill. No generic advice, secrets or file-by-file listings.
5. **Check.** `wc -l AGENTS.md` is under 150, no `<placeholder>` is left, and `git status` shows none of the
   new agent files. Report tracked agent files; don't untrack them.
6. **Agent system** (only if the owner asks for it):
   - Fill `../agent-system/references/PROJECT-PROFILE.template.md`. Ask only for what you can't detect
     (worktree base path, secrets file location, path ownership, attribution rule).
   - Save it as `${AGENT_PROFILES_DIR:-~/.agents/profiles}/<PROJECT>-PROFILE.md`, outside the repo, unless the
     owner wants `.agents/PROJECT-PROFILE.md`.
   - Add a `## Agent system` section to `AGENTS.md`: the `agent-system` skill, the profile path, the
     integration and production branches.
   - Tell the owner to open one session per role and start `controller`, `main-dev`, `sec-dev` or
     `inspector` in each.
