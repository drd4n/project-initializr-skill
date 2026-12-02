# ADR-0006: Running the skill in an existing repository

- **Status:** Accepted
- **Date:** 2026-12-02
- **Grilled:** yes (`/grill-me` session on 2026-12-01)

## Context

The skill is called an initializer, but public users will run it in repositories that already have code, a README, and maybe an `AGENTS.md` or `CLAUDE.md`. Documenting a large codebase up front could mean dozens of ADRs before the team gets any value.

## Decision

**Light adoption:**

1. Preflight, as for new projects (ADR-0004). All of the skill's ground rules apply.
2. Read the code and docs, including how to build and test. A broken build or failing tests get noted and reported, not fixed.
3. Grill the adoption with `grill-me`. It's shorter than a new-project grill because the design exists:
   - confirm what was found;
   - ask why the main choices were made, as open questions;
   - ask the three conventions, recommending what the code and history show (and the new-project defaults where they show nothing);
   - ask about `git init` if there's no repository;
   - raise contradictions between existing files and the workflow **before** approval.

   Research only when the user wants to re-decide something.
4. Ask for approval, then write the ADRs and the process files. **Nothing is overwritten:**
   - Markdown files keep every line and get the template's sections appended, without the template title and without repeating rules already stated.
   - `CLAUDE.md` gets `@AGENTS.md` if it's missing.
   - `.claude/settings.json` gets the hook merged in.
   - `.gitignore` gets only the missing patterns.
5. Write only `0001-development-process` and `0002-technical-foundation`, describing the project as it is:
   - choices nobody could explain are marked "inherited; reason unknown", and ones nobody was asked about "inherited; reason not recorded";
   - with no research, 0002 says "none; adopted as-is";
   - 0001 says the workflow was adopted on an existing codebase.
6. Other product areas get their ADR **the first time someone changes them**, through the normal grill → ADR → code loop.
7. **Nothing is committed.** The team reviews and commits the changes their own way. The hand-off says that the reminder stays quiet while the new ADRs are uncommitted.
8. A **partly initialized** repository (an `AGENTS.md` workflow without ADR-0001, or the reverse) uses the same mode to add only the missing parts.

## Alternatives considered

- **New projects only:** rejected. Public users will run it in existing repositories anyway.
- **Full adoption, with an ADR for every existing area up front:** rejected. It's too much work before the team sees any value.

## Consequences

- A team gets the workflow in minutes, and ADRs build up as areas change, which is when the "why" matters.
- An area's first change takes longer, because its ADR also has to describe the current state.

## Deferred

- An optional "baseline" pass that writes ADRs for all existing areas, if teams ask for it.
