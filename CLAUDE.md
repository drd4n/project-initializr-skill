# project-initializr-skill

@AGENTS.md

## Claude Code specifics

- Run `/grill-me` before any change, then write or update the ADR. Both are required (see `AGENTS.md`).
- `.claude/hooks/adr-reminder.sh` (a `PreToolUse` hook) reminds you when you edit a file outside `docs/` while no ADR is in progress. It never blocks. When it fires, stop and tell the user, unless the change was already grilled and its ADR is written. Don't work around it, for example by editing through shell commands.
