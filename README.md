# control-tower

One controller, several workers, safe git, any agent. A multi-session workflow for agentic development:
a **CONTROLLER** session plans, reviews and pushes; **worker** sessions each code in their own git
worktree and report back once. Sessions talk through `tower`, which works with any agent that runs in a
terminal: Claude Code, Codex, Gemini CLI, Kimi, DeepSeek-based CLIs and others.

## What you get

| Command | Purpose |
|---|---|
| `/controller` | Start the orchestrator: read the handbook and profile, check git, PRs, worktrees and CI, report status |
| `/main-dev` | Start the main worker: read its handbook sections, confirm its worktree, wait for a task |
| `/sec-dev` | Start a parallel worker |
| `/inspector` | Start the tests/lint/cleanup worker (no behavior changes) |
| `/init-agent-repo` | Bootstrap a repo: lean CLAUDE.md, PLAN.md/PROGRESS.md, agent files ignored, optional project profile |
| `agent-system` (auto) | The rules; loads when a session is named after a role or you say "use the agent system" |
| `tower` (CLI) | Send a message straight into another session, like `SendMessage` but for any agent |

Rules in short: only CONTROLLER pushes and opens PRs; releases need the owner's approval; workers never
message each other; no AI attribution in commits; agent files (CLAUDE.md, PLAN.md, ...) are never committed.
Full protocol: `skills/agent-system/references/AGENT-SYSTEM-GENERIC.md`.

## tower

Every session runs in a tmux pane and takes a callsign. `tower send` types the message into the target's
prompt and presses Enter, so it arrives exactly like input from the owner: an idle agent starts on it
right away, a busy one picks it up when its harness takes queued input. Nothing is written to disk.

```bash
tower callsign MAIN-DEV                       # done for you by /main-dev
tower who                                     # list sessions
tower send MAIN-DEV "Fix the failing login test"
tower send CONTROLLER <<'EOF'                 # long, multi-line specs or results
PASS | 3f2a1c9 | src/login/* | ./gradlew test
EOF
```

Messages arrive prefixed `[TOWER from <SENDER>]`, and the rules treat them as peer messages, never as the
owner. Options: `--no-enter` (paste only), `--flat` (one line, for agents whose input box submits on every
newline). Requires tmux; same machine only.

## Install

**Any agent, any machine** (Claude Code, Codex, Gemini/Antigravity, Cursor, Orca; plain `/controller` names):
```bash
git clone https://github.com/AmmarAlGhifary/control-tower.git ~/.agents/control-tower
~/.agents/control-tower/install.sh                    # skills into ~/.agents/skills + tower into ~/.local/bin
~/.agents/control-tower/install.sh --community        # + curated superpowers/karpathy/skill-creator skills
~/.agents/control-tower/install.sh --global-rules     # + starter ~/.claude/CLAUDE.md if you have none
```
`install.sh` makes `~/.agents/skills` the single skills folder, symlinks `~/.claude/skills`,
`~/.gemini/skills` and `~/.cursor/skills` to it (backing up anything there to `~/.agents/backups/`), and
links this repo's skills and `bin/tower` so `git pull` updates them.

**Claude Code plugin** (commands appear as `/control-tower:controller` etc.; run `install.sh` too if you
want `tower`):
```
/plugin marketplace add AmmarAlGhifary/control-tower
/plugin install control-tower@control-tower
```
Use one method per machine for the skills, not both, or every skill shows up twice.

## Start a team

```bash
cd <repo> && claude                  # then: "init this repo with the agent system"  (creates the profile)
tmux new -s team                     # one pane per session (Ctrl-b % or Ctrl-b " to split)
cd <worktree-1> && claude            # then /controller
cd <worktree-2> && codex             # any agent; then /main-dev (or tell it to follow the main-dev skill)
```
Each role command registers the pane's callsign. Project prefixes such as `BP-CONTROLLER` are fine.
Profiles live in `~/.agents/profiles/<PROJECT>-PROFILE.md` (override with `AGENT_PROFILES_DIR`); they
hold local paths, so keep them out of public repos.

Old role names (GIT-MASTER, MAIN-DEVELOPER, SECONDARY-DEVELOPER, QUALITY-CONTROL-CODE) are still
recognized and map to CONTROLLER, MAIN-DEV, SEC-DEV and INSPECTOR.

## Tests

```bash
bash tests/tower_test.sh             # private tmux server, real panes
```

## License

MIT
