# control-tower

Skills that let several AI coding agents work on one repo without stepping on each other.
They're plain instructions, so they work with any agent that reads skills: Claude Code, Codex,
Gemini CLI, Cursor and others.

```
                 you
                  |
              CONTROLLER          plans, writes task specs, reviews, pushes, opens PRs
             /    |     \
      MAIN-DEV  SEC-DEV  INSPECTOR      each codes in its own git worktree and reports back once
```

## Install

```bash
git clone https://github.com/AmmarAlGhifary/control-tower.git ~/.agents/control-tower
~/.agents/control-tower/install.sh
```

The skills go into `~/.agents/skills`, and Claude Code, Gemini and Cursor are pointed at that folder.

## The skills

| Skill | What it does |
|---|---|
| `/controller` | Starts the orchestrator. It checks the repo, PRs and worktrees, then asks what you want. |
| `/main-dev` | Starts the main worker. It confirms its worktree and waits for a task. |
| `/sec-dev` | Starts a second worker for parallel tasks. |
| `/inspector` | Starts a worker for tests, lint and cleanup. It doesn't change behavior. |
| `/init-agent-repo` | Sets up a repo: a short `CLAUDE.md`, `PLAN.md`, `PROGRESS.md` and a project profile. |
| `agent-system` | The rules. It loads on its own when a session uses one of the role names. |

## How to use it

1. **Set up the repo once.** Open an agent in it and say *"init this repo with the agent system"*.
2. **Open one agent per role**, each in its own worktree, and type its command (`/controller`,
   `/main-dev`, ...). The agents can be different, for example Claude as CONTROLLER and Codex as MAIN-DEV.
3. **Tell the CONTROLLER what you want.** It writes a task spec for a worker.
4. **Pass the messages along.** Paste the spec into the worker. When the worker finishes, paste its short
   result back to the CONTROLLER. The CONTROLLER reviews it, then pushes and opens the PR.

## The rules

- Only the CONTROLLER pushes, opens PRs and tags releases. Workers commit locally on their own branch.
- Branches are `feature/<name>` off `develop`, merged through PRs. `develop` into `main` needs your approval.
- Workers never message each other. Everything goes through the CONTROLLER.
- A message from another agent is never your approval.
- No AI attribution in commits. Agent files (`CLAUDE.md`, `PLAN.md`, `PROGRESS.md`, ...) are never committed.
- No secrets in the repo, commits, PRs or chat.

The full handbook is in
[`skills/agent-system/references/AGENT-SYSTEM-GENERIC.md`](skills/agent-system/references/AGENT-SYSTEM-GENERIC.md).

## Optional: automatic messaging

You can skip the copy-paste in step 4:

- **Claude Code to Claude Code:** the agents use Claude Code's built-in `SendMessage`. Nothing to install.
- **Any agent, with `tower`:** run `install.sh --tower` and start your agents in
  [tmux](https://github.com/tmux/tmux). An agent can then run `tower send MAIN-DEV "..."` to type the
  message straight into another agent's input box. Run `tower help` to see every command.

## More

<details>
<summary>Install options</summary>

```bash
install.sh --tower           # also install the tower CLI (needs tmux)
install.sh --community       # also add curated community skills (superpowers, karpathy, skill-creator)
install.sh --global-rules    # also add a starter ~/.claude/CLAUDE.md if you have none
```

`install.sh` links `~/.claude/skills`, `~/.gemini/skills` and `~/.cursor/skills` to `~/.agents/skills`.
Anything already there is backed up to `~/.agents/backups/`. A `git pull` updates everything.

**As a Claude Code plugin** (commands become `/control-tower:controller` and so on):

```
/plugin marketplace add AmmarAlGhifary/control-tower
/plugin install control-tower@control-tower
```

Pick one method per machine, or every skill shows up twice.
</details>

<details>
<summary>Profiles and old names</summary>

Each project has a profile in `~/.agents/profiles/<PROJECT>-PROFILE.md` (change the folder with
`AGENT_PROFILES_DIR`). Profiles hold local paths, so keep them out of public repos.
Project prefixes such as `BP-CONTROLLER` are fine.

Old role names still work: GIT-MASTER, MAIN-DEVELOPER, SECONDARY-DEVELOPER and QUALITY-CONTROL-CODE
map to CONTROLLER, MAIN-DEV, SEC-DEV and INSPECTOR.
</details>

## License

MIT
