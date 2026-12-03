# ADR-0006: Running the skill in an existing repository

- **Status:** Accepted
- **Date:** 2026-12-03
- **Grilled:** yes (`/grill-me` sessions on 2026-12-01 and 2026-12-03)

## Context

The skill is called an initializer, but public users will run it in repositories that already have code, a README, and maybe an `AGENTS.md` or `CLAUDE.md`. Documenting a large codebase up front could mean dozens of ADRs before the team gets any value.

## Decision

**Light adoption:**

1. Preflight, as for new projects (ADR-0004). All of the skill's ground rules apply.
2. Read the code and docs, including how to build and test, and run the tests when that needs no install step. A broken build or failing tests are reported and recorded in ADR-0002's quality section as the current state, not fixed.
3. Grill the adoption, following the `grill-me` file preflight printed (ADR-0004). It's shorter than a new-project grill because the design exists:
   - confirm what was found;
   - ask why the main choices were made, as open questions;
   - ask the conventions as the same accept-or-change set as a new project (ADR-0003), recommending what the code and history show, and the new-project defaults where they show nothing;
   - confirm, as one set, the structure and code-style details the code shows (layers, import rules, helpers, file naming, test location, formatting), since the structure phase is skipped;
   - run the same git checks as a new project, and ask about `git init` if there's no repository;
   - raise contradictions between existing files and the workflow **before** approval.

   Research only when the user wants to re-decide something.
4. Draft the ADRs in notes, ask for approval, then write the ADRs and the process files, with the same "grill now or note for later" list for anything new found while writing (ADR-0003). **Nothing is overwritten:**
   - Markdown files keep every line and get the template's sections appended, without the template title and without repeating rules already stated.
   - `CLAUDE.md` gets `@AGENTS.md` if it's missing.
   - `.claude/settings.json` gets the hook merged in.
   - `.gitignore` gets only the missing patterns.
5. Write only `0001-development-process` and `0002-technical-foundation`, describing the project as it is:
   - choices nobody could explain are marked "inherited; reason unknown", and ones nobody was asked about "inherited; reason not recorded";
   - with no research, 0002 says "none; adopted as-is";
   - 0001 says the workflow was adopted on an existing codebase.
6. Other product areas get their ADR **the first time someone changes them**, through the normal grill → ADR → code loop.
7. **The adoption is committed on a new branch**, named by the branch convention the grill settled (for example `implementation/adopt-adr-workflow`) and created from the current branch. Only the files the run wrote or changed are committed, in the commit-message style the repository's history shows. Nothing is pushed or merged: the team reviews and merges the branch their usual way.
   - The user's own uncommitted changes stay out of the commit and carry over to the new branch as they are. A file the run changed that also has the user's own uncommitted edits is left out of the commit, and the hand-off says so.
   - If the commit fails (no user name or email, or a pre-commit check), it's never bypassed: no `--no-verify`, no identity set on the user's behalf. The files stay uncommitted on the new branch, and the hand-off says why.
   - If the run just ran `git init`, or the user chose to use a parent repository, nothing is committed and no branch is created. A first commit would hold all of the existing code, and that's the user's to make.
   - The hand-off names the branch and its base, and says that the reminder stays quiet on that branch (its ADRs count as in progress there) and works normally once it's merged and pushed (with no remote, about a day after the merge). If the commit failed, it says why and how to commit.
8. A **partly initialized** repository (an `AGENTS.md` workflow without ADR-0001, or the reverse) uses the same mode to add only the missing parts.

## Alternatives considered

- **New projects only:** rejected. Public users will run it in existing repositories anyway.
- **Full adoption, with an ADR for every existing area up front:** rejected. It's too much work before the team sees any value.
- **Nothing committed, on whatever branch the user was on:** the first version, replaced on 2026-12-03. The changes usually sat on `main`, where whoever committed them would commit straight to it, and the uncommitted ADRs silenced the reminder for every edit, including new work that was never grilled.
- **A new branch without a commit:** rejected. The reminder would still stay silent until someone committed.
- **Keeping it uncommitted, with a clearer hand-off:** rejected. It relies on the user reading the hand-off before their next change.

## Consequences

- A team gets the workflow in minutes, and ADRs build up as areas change, which is when the "why" matters.
- An area's first change takes longer, because its ADR also has to describe the current state.
- The adoption arrives as a branch to review, like any other agent work. Teams that require signed commits or a particular commit format may need to amend that commit.

## Deferred

- An optional "baseline" pass that writes ADRs for all existing areas, if teams ask for it.
