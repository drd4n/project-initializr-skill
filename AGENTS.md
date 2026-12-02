# Agent instructions (project-initializr-skill)

## Mandatory workflow: grill-me → ADR → code

Every feature, fix, refactor, or other change to this repository follows this order. No exceptions for "small" changes.

1. **Read first:** `README.md` and every ADR in `docs/adr/`.
2. **Grill:** run the `grill-me` skill on the plan with the user (`/grill-me`). If your tool can't run it, open its `SKILL.md` (usually `~/.agents/skills/grill-me/SKILL.md`) and follow it yourself: ask the user **one question at a time**, each with your recommended answer, until every branch of the design is resolved. Don't skip it, and don't answer the questions on the user's behalf.
3. **Record:** there is one ADR per area. A change to an existing area updates that area's ADR: the new decision replaces the old one, and the replaced choice moves to *Alternatives considered* (git keeps the old text). A new area gets a new ADR from `docs/adr/template.md` (next number, `Status: Accepted`, `Grilled: yes`), listed in the ADR index in `README.md`. Always include rejected alternatives and deferred items. Then update **Project rules from accepted ADRs** below.
4. **Only then** change code or other files outside `docs/`.

If a request contradicts an accepted ADR, stop and say so before doing anything.

### Notes

- `grill-me` and `grill-with-docs` are installed per machine, not kept in this repository. If they're missing, install the pinned version: `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs`.
- Run `grill-with-docs` only when the user asks for it. When it runs, this repository's ADR rules win over its own.
- Claude Code shows an **ADR reminder** (`.claude/hooks/adr-reminder.sh`) when a file outside `docs/` is edited and no ADR is in progress (none uncommitted, committed on this branch, or committed but not pushed). It warns and never blocks.

## Project rules from accepted ADRs

- An agent acts on its own only after the owner explicitly approves a grilled plan; ask for approval when you're ready (ADR-0001).
- Branches: `main` ← `dev` ← `implementation/*`. Merge implementation branches into `dev`; never merge into `main`, that's the owner's job (ADR-0001).
- `.claude/hooks/adr-reminder.sh` must stay byte-identical to `skills/project-initializr/templates/claude/hooks/adr-reminder.sh`. Change the template, then copy it (ADR-0001, ADR-0005).
- `SKILL.md` and the templates must stay agent-neutral and stack-neutral: no step may depend on one agent's tools, and no language or framework is assumed (ADR-0002, ADR-0003).
- Scripts are plain bash and git, with no `jq` or other dependencies. Tests are plain bash: `bash tests/run.sh` must pass (ADR-0002).
- Template files for dotfiles are stored without the dot (`gitignore`, `claude/`) (ADR-0002).
- Never copy `grill-me` into a generated project. Preflight installs the pinned commit `e3b90b5` and leaves existing installs alone; moving the pin needs a grill (ADR-0004).
- The reminder warns and never blocks: it must never return a `permissionDecision` (ADR-0005).
- Never write a generated project's files before the user approves the summary (ADR-0003).
