# ADR-0006: Running the skill in an existing repository

- **Status:** Accepted
- **Date:** 2026-12-02
- **Grilled:** yes (`/grill-me` session on 2026-12-01)

## Context

The skill is called an initializer, but public users will run it in repositories that already have code, a README, and maybe an `AGENTS.md` or `CLAUDE.md`. Documenting a large codebase up front could mean dozens of ADRs before the team gets any value.

## Decision

**Light adoption:**

1. Preflight, as for new projects (ADR-0004).
2. Read the code and docs. Grill the user briefly to confirm the current stack, architecture and structure and why they were chosen, and ask the three conventions, recommending the ones the code already follows.
3. Ask for approval, then write the process files. **Nothing is overwritten:** the README gets the "Development rule" and "Architecture decisions" sections; `AGENTS.md`, `CLAUDE.md` and `GEMINI.md` get the template's sections added; `.claude/settings.json` gets the hook merged in; `.gitignore` gets only the missing lines. Anything that contradicts the workflow is shown to the user.
4. Write only `0001-development-process` and `0002-technical-foundation`, describing the project as it is. Choices nobody can explain are marked "inherited; reason unknown".
5. Other product areas get their ADR **the first time someone changes them**, through the normal grill → ADR → code loop.
6. **Nothing is committed.** The team reviews and commits the changes their own way.

## Alternatives considered

- **New projects only:** rejected. Public users will run it in existing repositories anyway.
- **Full adoption, with an ADR for every existing area up front:** rejected. It's too much work before the team sees any value.

## Consequences

- A team gets the workflow in minutes, and ADRs build up as areas change, which is when the "why" matters.
- An area's first change takes longer, because its ADR also has to describe the current state.

## Deferred

- An optional "baseline" pass that writes ADRs for all existing areas, if teams ask for it.
