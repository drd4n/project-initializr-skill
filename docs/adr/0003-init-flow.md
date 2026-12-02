# ADR-0003: What one run of the skill does

- **Status:** Accepted
- **Date:** 2026-12-02
- **Grilled:** yes (`/grill-me` session on 2026-12-01)

## Context

Users usually start with an idea, not a design. The workflow this skill packages was first used by hand on a real project: the owner's opening prompt gave the goal and the stack, and asked to record decisions as ADRs, to require `grill-me` and an ADR for every change, and to install the skill in the repository. A long grill followed, one question at a time with lettered options and recommendations. ADRs were then written and later consolidated to one per area, and instruction files plus a Claude Code hook enforced the rule. This skill makes that repeatable for anyone, without the parts that belonged to that one project.

## Decision

### The flow

0. **Preflight:** tell the user, then make sure `grill-me` and `grill-with-docs` are installed on the machine (ADR-0004).
1. **Read the folder and pick the mode:**
   - already initialized: stop and offer a grill for the next change;
   - partly initialized, or an existing project: adoption (ADR-0006);
   - new project: continue.

   Then get the idea.
2. **Idea grill:** a full `grill-me` session on the idea, including the **project name**.
   - Stack and tool questions are **researched online when they come up**, then presented with their trade-offs and a recommendation that fits the idea.
   - A stack the user already named is **grilled against the idea**: researched for fit, questioned where it looks weak, then kept or changed by the user, part by part.
   - The grill also asks the three **conventions** (naming, branch model, agent autonomy), recommending the owner's defaults, with the idiom examples adapted to the language: full names; `main` ← `dev` ← `implementation/*`; autonomy only after explicit approval, with the agent asking when it's ready.
   - In a folder that isn't a git repository, it asks **whether to run `git init`**.
3. **Structure phase:** once the stack is known, research the project and folder structure options for that stack, recommend one, and grill the details (layers, import rules, helpers, file naming, test layout). Structure trade-offs are often about layout, not tools, so they get their own phase.
4. **Plan the ADRs:**
   - `0001-development-process`: workflow, enforcement, branches, autonomy, version control.
   - `0002-technical-foundation`: stack, architecture, structure, **all naming conventions**, quality (testing and observability), with sources.
   - `0003-…` onwards: one ADR per product area. An area is a part of the product that changes for its own reasons: a capability, an interface, or a cross-cutting concern big enough to change on its own. Zero areas is fine for a small tool.
5. **Approval:** the project name, each ADR's decisions, the **smaller details the agent would otherwise invent** while writing the ADRs (limits, formats, edge cases) with proposed values, and the file list. Nothing is written before the user says yes, and no product decision is added after approval; anything new goes under *Deferred*.
6. **ADRs** are written first.
7. **Process files**, documents only, with no code skeleton:
   - `AGENTS.md`: the workflow, and a "Project rules from accepted ADRs" list built from the ADRs;
   - `CLAUDE.md` and `GEMINI.md`, both importing `AGENTS.md`;
   - `.claude/settings.json` and the reminder hook (ADR-0005);
   - `docs/adr/template.md`;
   - `README.md`: the development rule and the ADR index;
   - `.gitignore`: personal agent settings and secrets.

   An existing file is never overwritten, in either mode. New sections are appended, and the JSON and `.gitignore` are merged.
8. **Git:** if the user said yes, `git init -b main` (or the convention's default branch) and one bootstrap commit, which is the one commit allowed directly on the default branch. If the branch model has an integration branch like `dev`, it's created from that commit. No remote and no push.
9. **Hand-off:** what was created, how the workflow continues, and how the reminder behaves, including its quiet first day.

### Rules inside the flow

- **Which grill skill:** `grill-me` always, for the idea and for every later change. `grill-with-docs` runs only when the user asks for it, and the project's ADR rules win over its "sparingly" and one-paragraph ADR rules. Its `CONTEXT.md` glossary is welcome.
- **ADR model:** every change gets an ADR from the full template (Status, Date, Grilled, Context, Decision, Alternatives considered, Consequences, Deferred). **One ADR per area, updated in place:** the replaced choice moves to *Alternatives considered*, and git keeps the old text. The README holds the index.
- **Language:** normal technical language, explained when the user asks. Users learn along the way.
- **Questions:** one at a time, with lettered options and a recommendation.
  - Open questions are allowed only for what only the user knows: the idea, the name, and the reasons behind existing code.
  - Small related details that share one recommendation may be bundled. Real trade-offs never are.
  - Depth follows the project's size.
- **Nothing undecided goes into an ADR:** every recorded decision was grilled or shown in the approval summary.
- **The `grill-me` copy to follow** is the user-level one preflight found. This skill's steps still govern while it runs.
- **Research records:** sources (link and date read) go into the ADR. Without web access, the agent says so once and labels its recommendations "not web-verified (model knowledge as of <cutoff>)".
- **No live view:** the grill happens in the chat, and the ADRs are the record.
- **Instruction files:** only `AGENTS.md` carries the rules. Pointer files are added only for agents that don't read `AGENTS.md` by default. In 2026-12 that's Claude Code (`CLAUDE.md` with `@AGENTS.md`) and Gemini CLI (`GEMINI.md` with `@./AGENTS.md`). Codex, Cursor, Copilot, Amp, OpenCode and Zed read `AGENTS.md`, and so does Cline since v3.37.0.

## Alternatives considered

- **Process files only, with the design grilled later:** rejected. The user wouldn't finish with a grilled design.
- **Two skills, an init skill and a separate grill-and-record skill:** rejected. More to install and explain, and `grill-me` plus `AGENTS.md` already cover later changes.
- **`grill-with-docs` for the idea, or for later changes:** rejected by the owner. `grill-me` always.
- **Immutable ADRs with "superseded by" chains:** rejected. The original project used them first, and readers had to follow chains to learn the current design.
- **Research only after the grill:** rejected. Earlier answers could depend on a choice that hadn't been made yet.
- **A minimal running code skeleton, or continuing into the build:** rejected. Init stops at documents, and code is normal work afterwards.
- **Conventions built in without asking, or a process-only ADR-0001:** rejected. Teams have their own branch models and naming habits.
- **Splitting the technical ADR into stack, structure and conventions ADRs:** rejected. They're decided together and depend on each other.
- **A running `docs/init-grill.md`, or a rich visual view:** rejected. The chat plus the ADRs are enough.
- **Stopping without web access, or asking the user for sources:** rejected. That would shut out agents that can't browse.
- **Taking a named stack as given:** rejected. It has to fit the idea.
- **A Cursor rules file copying the workflow:** rejected. Cursor reads `AGENTS.md`, and a copy drifts.
- **Always `git init` and commit, never commit, or never touch git:** rejected. The user decides.
- **Process files before the ADRs:** the first order. Replaced because the README index and the `AGENTS.md` rules summarize ADRs that didn't exist yet.
- **One line per ADR in the approval summary:** the first version. Replaced because the ADRs must be precise enough to implement, and agents filled the difference with decisions the user never saw.
- **Naming conventions in `0001`:** replaced; naming is technical and lives only in `0002`.
- **Name `init-project`:** rejected, because it's easy to confuse with Claude Code's built-in `/init`. **`adr-init`** was rejected as harder to find when looking for "start a project".

### Refinements from the end-to-end runs (2026-12-02)

Four simulated runs (a Go API, a Python CLI with no git, a Next.js app, and an existing Node service) passed every file check, and their reviews found gaps that the steps above now close:
- The ADRs are written **before** the process files that summarize them.
- The approval summary includes the smaller details, because agents otherwise invented product decisions after approval.
- The project name is asked for, because six templates needed it and no step asked.
- Naming has a **single home** in `0002`, as the grill decided. It was also listed in `0001`.
- The bootstrap commit and the `dev` branch are specified.
- Preflight runs from the project folder.
- Existing files are never overwritten in **either** mode.
- Questions may be bundled and scaled to the project.
- "Product area" is defined.
- The `0001` template says that its process sections were accepted at setup rather than grilled point by point, and its wording no longer assumes git.

A regression run on the revised skill passed. It found five more gaps, now closed:
- **Product decisions vs details.** The approval summary's "details" must not hide product decisions (anything users experience or only the user knows); those are asked in the grill.
- **Bundling.** Low-lock-in tooling and the conventions plus `git init` may be bundled; hard-to-reverse choices may not.
- **Preflight** reports where it found each skill, and that's the copy to follow.
- **The summary** names the workflow being adopted.
- **An existing README** gets the project in an `## About` section.

## Consequences

- One command ends with a grilled design and real ADRs. The first code change after init is covered by them.
- A full grill takes a while. The skill trades speed for decisions that are recorded with their reasons.

## Deferred

- Pointer files for Windsurf. Third-party sources say it reads `AGENTS.md`; its official docs weren't checked. Add one if it turns out not to.
