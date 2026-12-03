# Agent instructions ({{PROJECT_NAME}})

## Mandatory workflow: grill-me → ADR → code

Every feature, fix, refactor, or other change to this project follows this order. No exceptions for "small" changes.

1. **Read first:** `README.md` and every ADR in `docs/adr/`.
2. **Grill:** run the `grill-me` skill on the plan with the user (`/grill-me`). If your tool can't run it, open its `SKILL.md` (usually `~/.agents/skills/grill-me/SKILL.md`) and follow it yourself: ask the user **one question at a time**, each with your recommended answer, until every branch of the design is resolved. Don't skip it, and don't answer the questions on the user's behalf.
3. **Record:** there is one ADR per area. A change to an existing area updates that area's ADR: the new decision replaces the old one, and the replaced choice moves to *Alternatives considered* (version control, if the project has it, keeps the old text). A new area gets a new ADR from `docs/adr/template.md` (next number, `Status: Accepted` once the user agrees, `Grilled: yes`), listed in the ADR index in `README.md`. Always include rejected alternatives and deferred items. Then update **Project rules from accepted ADRs** below.
4. **Only then** change code or other files outside `docs/`.

If a request contradicts an accepted ADR, stop and say so before doing anything.

### Workflow notes

- `grill-me` and `grill-with-docs` are installed per machine, not kept in this repository. If they're missing, install the pinned version: `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs`.
- Run `grill-with-docs` only when the user asks for it. When it runs, this project's ADR rules win over its own: every change gets a full ADR from the template, not a one-paragraph ADR written "sparingly". Its `CONTEXT.md` glossary is welcome.
- Claude Code shows an **ADR reminder** (`.claude/hooks/adr-reminder.sh`) when a file outside `docs/` is edited and no ADR is in progress. It warns and never blocks. An ADR counts as in progress when it is uncommitted, committed on the current branch since it left its base branch, or committed but not pushed yet. On integration branches (`main`, `master`, `dev`, `develop`), only uncommitted and unpushed ADRs count. With no remote, an ADR committed in the last 24 hours counts; outside git, an ADR modified in the last 24 hours counts. Other agents get no reminder, so follow the workflow above yourself.

## Project rules from accepted ADRs

<!-- One line per rule an agent must follow, ending with its ADR number. Update this list whenever an ADR changes. -->

{{PROJECT_RULES}}
