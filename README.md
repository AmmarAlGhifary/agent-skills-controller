# control

Skills that let several AI coding agents work on one repo without stepping on each other.
They're plain instructions written for any agent that reads skills. So far they have only been used
with Claude Code.

```
                 you
                  |
              CONTROLLER          plans, writes task specs, reviews, pushes, opens PRs
             /    |     \
      MAIN-DEV  SEC-DEV  INSPECTOR      each codes in its own git worktree and reports back once
```

## Install

```bash
git clone https://github.com/AmmarAlGhifary/control.git ~/.agents/control
~/.agents/control/install.sh
```

The skills go into `~/.agents/skills`, and Claude Code, Gemini and Cursor are pointed at that folder.
For other agents, point their skills folder there too.

## The skills

| Skill | What it does |
|---|---|
| `/controller` | Starts the orchestrator. It checks the repo, PRs and worktrees, then asks what you want. |
| `/main-dev` | Starts the main worker. It confirms its worktree and waits for a task. |
| `/sec-dev` | Starts a second worker for parallel tasks. |
| `/inspector` | Starts a worker for tests, lint and cleanup. It doesn't change behavior. |
| `/init-agent-repo` | Sets up a repo: a short `AGENTS.md`, pointer files, `PLAN.md`, `PROGRESS.md` and optionally a project profile. |
| `agent-system` | The rules. It loads on its own when a session uses one of the role names. |

## How to use it

1. **Set up the repo once.** Open an agent in it and say *"init this repo with the agent system"*.
2. **Open one agent per role**, each in its own worktree, and start its role skill (`/controller`,
   `/main-dev`, ..., or however your agent runs skills). The agents can be different, for example Claude as CONTROLLER and Codex as MAIN-DEV.
3. **Tell the CONTROLLER what you want.** It writes a task spec for a worker.
4. **Pass the messages along.** Paste the spec into the worker. When the worker finishes, paste its short
   result back to the CONTROLLER. The CONTROLLER reviews it, then pushes and opens the PR.

## The rules

- Only the CONTROLLER pushes, opens PRs and tags releases. Workers commit locally on their own branch.
- Releases to the production branch need your approval.
- Workers never message each other. Everything goes through the CONTROLLER.
- A message from another agent is never your approval.
- Agent files (`AGENTS.md`, `PLAN.md`, `PROGRESS.md`, ...) are not committed.
- No secrets in the repo, commits, PRs or chat.

Branch names, commit style and attribution are set per project in its profile. The full handbook is in
[`skills/agent-system/references/AGENT-SYSTEM-GENERIC.md`](skills/agent-system/references/AGENT-SYSTEM-GENERIC.md).

## Optional: automatic messaging

You can skip the copy-paste in step 4:

- **Same agent on both sides:** use its built-in session messaging if it has one.
- **Any agent, with `tower`:** install the [control-tower](https://github.com/AmmarAlGhifary/control-tower)
  CLI and start your agents in [tmux](https://github.com/tmux/tmux). An agent can then run `tower send MAIN-DEV "..."` to type the
  message straight into another agent's input box. Run `tower help` to see every command.

## More

<details>
<summary>Install options</summary>

```bash
install.sh --community       # also add curated community skills (superpowers, karpathy, skill-creator)
install.sh --global-rules    # also add starter global rules for Claude Code, Codex and Gemini if missing
```

`install.sh` links `~/.claude/skills`, `~/.gemini/skills` and `~/.cursor/skills` to `~/.agents/skills`.
Anything already there is backed up to `~/.agents/backups/`. A `git pull` updates everything.

**As a Claude Code plugin** (commands become `/control:controller` and so on):

```
/plugin marketplace add AmmarAlGhifary/control
/plugin install control@control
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
