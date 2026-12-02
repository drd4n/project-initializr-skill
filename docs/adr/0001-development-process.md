# ADR-0001: Development process and conventions

- **Status:** Accepted
- **Date:** 2026-12-02
- **Grilled:** yes (`/grill-me` session on 2026-12-01)

## Context

This repository ships a skill that makes other projects follow **grill-me → ADR → code**. The skill should follow its own rule, so every decision behind it is recorded with its reasons and the rejected options aren't proposed again later.

## Decision

### 1. Grill-me, then ADR, then code

1. Every change to the skill, its templates, its scripts or its tests starts with a `grill-me` session with the owner.
2. The outcome is recorded in `docs/adr/` from `docs/adr/template.md`, and listed in the README's ADR index.
3. Only then are files outside `docs/` changed.
4. **One ADR per area.** A change to an existing area updates that area's ADR: the new decision replaces the old one, and the replaced choice moves to *Alternatives considered*. A new area gets a new ADR with the next number. Git keeps every earlier version.

### 2. How it's enforced

This repository uses exactly what the skill installs in other projects (ADR-0005):

- `AGENTS.md` holds the workflow. `CLAUDE.md` and `GEMINI.md` import it.
- `.claude/hooks/adr-reminder.sh`, registered in `.claude/settings.json`, warns when a file outside `docs/` is edited while no ADR is in progress. It never blocks. It must stay byte-identical to `skills/project-initializr/templates/claude/hooks/adr-reminder.sh`, and `tests/adr-reminder.test.sh` checks that.

### 3. Conventions

- **Naming:** no naming convention.
- **Branches:** `main` ← `dev` ← `implementation/*`. The agent merges implementation branches into `dev`. Only the owner merges `dev` into `main`. `npx skills add` installs from the default branch, so `main` is what the public gets. The first commit on `main` was a bootstrap holding only `LICENSE` and a stub README.
- **Agent autonomy:** an agent acts on its own only after the owner explicitly approves a grilled plan. The agent asks for approval when it judges it's ready (at the end of a grill, before a build, or before a step outside the plan). After that, it runs the plan end to end, decides gaps itself and records them in the relevant ADR. Reversing an accepted decision still needs a grill.

## Alternatives considered

- **Full names, no abbreviations** (the convention the skill recommends to new projects): not wanted here.
- **Autonomy as soon as a plan is grilled, without an explicit approval:** rejected. The owner must approve or confirm first.
- **No ADRs, only a README:** rejected. This repository should show the workflow it sells, and the design has about twenty decisions whose rejected options are worth keeping.
- **A single design document instead of ADRs:** rejected for the same reason ADR-0003 gives generated projects one ADR per area: each area changes on its own.

## Consequences

- Changes to the skill are slower to start, but the reasons behind every rule are written down next to it.
- `main` changes only when the owner merges `dev`, so the public install is always a reviewed state.

## Deferred

- A CI check that fails a pull request without an ADR change, plus branch protection on `main`.
