# Role startup

Shared by the four role skills. `<ROLE>` is the role you were started as. Anything extra the owner typed with
the command (a profile path, instructions) applies on top.

1. If `$TMUX_PANE` is set and `tower` is on PATH, run `tower callsign <ROLE>`; otherwise skip. If the
   callsign is taken, tell the owner instead of using `--force`.
2. Find the project profile, first match wins: a path the owner gave; the path in the "Agent system"
   section of the repo's `AGENTS.md` or `CLAUDE.md`; `.agents/PROJECT-PROFILE.md` in the repo; the file in
   `${AGENT_PROFILES_DIR:-~/.agents/profiles}/` named `<PROJECT>-PROFILE.md` for this repo. If several match,
   ask. If none exists, suggest the `init-agent-repo` skill and stop.
3. Read the profile and `AGENT-SYSTEM-GENERIC.md` (next to this file): CONTROLLER reads all of it, workers
   only Sections 3, 4, 5 and 8.

Then continue with the steps in your role skill.
