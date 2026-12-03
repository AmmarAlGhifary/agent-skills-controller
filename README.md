# control-tower

Run several AI coding agents on one repo without them stepping on each other.

- One **CONTROLLER** plans the work, reviews it, and is the only one that pushes.
- **Workers** (MAIN-DEV, SEC-DEV, INSPECTOR) each code in their own git worktree and report back.
- They talk with `tower`, which types a message straight into another agent's terminal.
  It works with any terminal agent: Claude Code, Codex, Gemini CLI, Kimi and others.

```
            you
             |
         CONTROLLER          plans, reviews, pushes, opens PRs
        /    |     \
  MAIN-DEV  SEC-DEV  INSPECTOR      code in their own worktrees, commit locally
```

## Install

```bash
git clone https://github.com/AmmarAlGhifary/control-tower.git ~/.agents/control-tower
~/.agents/control-tower/install.sh
```

This installs the skills and puts `tower` in `~/.local/bin`. You need tmux.

## Use it

1. Set up the repo once. Open an agent in it and say: *"init this repo with the agent system"*.
2. Start tmux and open one pane per agent, each in its own worktree:
   ```bash
   tmux new -s team                  # split panes with Ctrl-b %  or  Ctrl-b "
   cd <worktree-1> && claude         # then type /controller
   cd <worktree-2> && codex          # then type /main-dev
   ```
3. Tell the CONTROLLER what you want. It sends tasks to the workers and they send results back.

## Roles

| Command | Role |
|---|---|
| `/controller` | Plans, reviews, pushes and opens PRs |
| `/main-dev` | Main worker |
| `/sec-dev` | Second worker, for parallel tasks |
| `/inspector` | Tests, lint and cleanup, no behavior changes |
| `/init-agent-repo` | Sets up a repo for agents |

## tower

```bash
tower who                                   # who is online
tower send MAIN-DEV "Fix the failing login test"
tower send CONTROLLER <<'EOF'               # longer messages
PASS | 3f2a1c9 | src/login/* | ./gradlew test
EOF
```

The message lands in the other agent's input as if you had typed it, starting with
`[TOWER from <SENDER>]` so the agent knows it came from another agent and not from you.
Nothing is saved to disk. Both agents must be in tmux on the same machine.

## The rules

- Only the CONTROLLER pushes, opens PRs and tags releases.
- Releases need your approval.
- Workers never message each other.
- No AI attribution in commits.
- Agent files (`CLAUDE.md`, `PLAN.md`, `PROGRESS.md`, ...) are never committed.

Full handbook: [`skills/agent-system/references/AGENT-SYSTEM-GENERIC.md`](skills/agent-system/references/AGENT-SYSTEM-GENERIC.md)

## More

<details>
<summary>Install options</summary>

```bash
install.sh --community       # also add curated community skills (superpowers, karpathy, skill-creator)
install.sh --global-rules    # also add a starter ~/.claude/CLAUDE.md if you have none
```

`install.sh` makes `~/.agents/skills` the one skills folder and links `~/.claude/skills`,
`~/.gemini/skills` and `~/.cursor/skills` to it. Anything already there is backed up to
`~/.agents/backups/`. A `git pull` updates everything.

**As a Claude Code plugin** (commands become `/control-tower:controller` and so on; you still need
`install.sh` for `tower`):

```
/plugin marketplace add AmmarAlGhifary/control-tower
/plugin install control-tower@control-tower
```

Pick one method per machine, or every skill shows up twice.
</details>

<details>
<summary>tower options</summary>

- `tower callsign NAME` names the current pane. The role commands do this for you.
- `--no-enter` pastes the message without submitting it.
- `--flat` sends it as one line, for agents that submit on every newline.
- `tower whoami` and `tower off` show or drop this pane's name.
</details>

<details>
<summary>Profiles and old names</summary>

Each project has a profile in `~/.agents/profiles/<PROJECT>-PROFILE.md` (change the folder with
`AGENT_PROFILES_DIR`). Profiles hold local paths, so keep them out of public repos.
Project prefixes such as `BP-CONTROLLER` are fine.

Old role names still work: GIT-MASTER, MAIN-DEVELOPER, SECONDARY-DEVELOPER and QUALITY-CONTROL-CODE
map to CONTROLLER, MAIN-DEV, SEC-DEV and INSPECTOR.
</details>

## Tests

```bash
bash tests/tower_test.sh
```

## License

MIT
