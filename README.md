# agent-skills-controller

Skills for running several coding agents on one repo without them stepping on each other.
Only tested with Claude Code so far.

One **CONTROLLER** plans, reviews and pushes. **Workers** code in their own git worktrees and report back.

## Install

```bash
git clone https://github.com/AmmarAlGhifary/agent-skills-controller.git ~/.agents/agent-skills-controller
~/.agents/agent-skills-controller/install.sh
```

Add `--global-rules` for starter global rules, or `--community` for extra community skills.

## Use

1. In your repo, say *"init this repo with the agent system"*.
2. Open one agent per role, each in its own worktree: `/controller`, `/main-dev`, `/sec-dev`, `/inspector`.
3. Tell the CONTROLLER what you want, and pass messages between the agents.

To skip the copy-paste, use [control-tower](https://github.com/AmmarAlGhifary/control-tower).

The rules are in the [handbook](skills/agent-system/references/AGENT-SYSTEM-GENERIC.md).

## License

MIT
