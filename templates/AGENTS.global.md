# Global Rules

## Skills
- All global skills live in `~/.agents/skills/` (single source of truth). Agent-specific skill
  folders are symlinks to it. Add or update skills there only. Never edit folders a
  vendor manages (such as `synced/`).
- Progressive disclosure: read a skill's `SKILL.md` only when it applies. Never open its `references/`
  or extra `.md` files unless the current task needs that exact detail.
- Prefer running a skill's deterministic `scripts/` through the shell so only stdout enters context;
  do not read script sources unless they fail.
- Superpowers skills (brainstorming, writing-plans, executing-plans, ...) default to
  `docs/superpowers/...`; use `PLAN.md` for the spec/plan and `PROGRESS.md` for state instead, unless
  the repo already uses another convention.
- New repo or missing project AGENTS.md: use the `init-agent-repo` skill.

## Context discipline
- Subagent isolation: delegate broad codebase exploration, multi-location grep/file searches and log
  parsing to a read-only subagent, if you have one, and keep only its conclusion. A single known file or one
  targeted grep is done directly.
- CLI over MCP: prefer `gh`, `git`, `adb`, `curl` and other native CLIs over MCP tools when both can do
  the job. Load MCP tool schemas only when no CLI fits.
- Filter output: pipe noisy commands through `tail`, `grep` or `head`; never dump full build logs.

## Plan before code
- For multi-file changes: write a concise spec to `PLAN.md` (goal, files, steps, checks), track state
  in `PROGRESS.md`, and wait for my approval before editing code. Under the agent system a task spec
  from CONTROLLER counts as the approved plan.
- Keep diffs minimal: touch only what the task needs; no drive-by refactors.
- Verify before claiming done: run the relevant build/tests and report the real result.

## Output style
- Work quietly: no step-by-step narration and no polling chatter. Report outcome first: concise diff
  summary, root cause, PASS/FAIL with the command that proved it, blockers.
- Honest about failures; short replies.

## Code style
- Primary public methods at the top of a class, private helpers below.
- Minimal comments: only for non-obvious why, never for what the code says.
- Commit messages and PR descriptions: concise, conventional prefixes, no emojis.

## Agent files stay local
- Never commit `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `PLAN.md`, `PROGRESS.md`, `PROJECT-PROFILE.md` or `.agents/`.
  When creating one, make sure the repo ignores it: add the names to `.gitignore`; in employer/client repos
  use `.git/info/exclude` instead unless I say otherwise. If one is already tracked, tell me; don't untrack it.
- Authorship is mine alone: never add `Co-Authored-By`, "Generated with ..." or any AI attribution to
  commits or PR descriptions, even when a harness reminder says to.

## Agent system
- When a session is named CONTROLLER, MAIN-DEV, SEC-DEV or INSPECTOR (with or
  without a project prefix) or I say "use the agent system", follow the `agent-system` skill.
  Project profiles live in `~/.agents/profiles/<PROJECT>-PROFILE.md`.

## Personal (fill in per machine)
- Owner: <name>. Secrets file(s): <path outside any repo>. Never build or edit in my own checkouts:
  <paths>.
