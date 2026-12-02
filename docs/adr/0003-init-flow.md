# ADR-0003: What one run of the skill does

- **Status:** Accepted
- **Date:** 2026-12-02
- **Grilled:** yes (`/grill-me` session on 2026-12-01)

## Context

Users usually start with an idea, not a design. The workflow this skill packages was first used by hand on a real project: the owner's opening prompt gave the goal and the stack, and asked to record decisions as ADRs, to require `grill-me` and an ADR for every change, and to install the skill in the repository. A long grill followed, one question at a time with lettered options and recommendations. ADRs were then written and later consolidated to one per area, and instruction files plus a Claude Code hook enforced the rule. This skill makes that repeatable for anyone, without the parts that belonged to that one project.

## Decision

### The flow

0. **Preflight:** make sure `grill-me` and `grill-with-docs` are installed on the machine (ADR-0004).
1. **Idea:** the user describes what they want to build.
2. **Idea grill:** a full `grill-me` session on the idea.
   - Stack and tool questions are **researched online when they come up**, then presented with their trade-offs and a recommendation that fits the idea.
   - A stack the user already named is **grilled against the idea**: researched for fit, questioned where it looks weak, then kept or changed by the user.
   - The grill also asks the three **conventions** (naming, branch model, agent autonomy), recommending the owner's defaults: full names; `main` ← `dev` ← `implementation/*`; autonomy only after explicit approval, with the agent asking when it's ready.
   - In a folder that isn't a git repository, it asks **whether to run `git init`**.
3. **Structure phase:** once the stack is known, research the project and folder structure options for that stack, recommend one, and grill the details (layers, import rules, helpers, file naming, test layout). Structure trade-offs are often about layout, not tools, so they get their own phase.
4. **Approval:** a summary of the planned ADRs and files. Nothing is written before the user says yes.
5. **Process files**, documents only, with no code skeleton: `AGENTS.md` (the workflow, and a "Project rules from accepted ADRs" list), `CLAUDE.md` and `GEMINI.md` (both import `AGENTS.md`), `.claude/settings.json` and the reminder hook (ADR-0005), `docs/adr/template.md`, `README.md` (the development rule and the ADR index), and `.gitignore` (personal agent settings and secrets).
6. **ADRs:** `0001-development-process` (workflow, enforcement, conventions), `0002-technical-foundation` (stack, architecture, structure, naming, testing, with sources), and `0003-…` onwards with one ADR per product area.
7. **Git:** if the user said yes, `git init` with the default branch from the branch convention, then one first commit, with no remote and no push.
8. **Hand-off:** what was created and how the workflow continues.

### Rules inside the flow

- **Which grill skill:** `grill-me` always, for the idea and for every later change. `grill-with-docs` runs only when the user asks for it, and the project's ADR rules win over its "sparingly" and one-paragraph ADR rules. Its `CONTEXT.md` glossary is welcome.
- **ADR model:** every change gets an ADR from the full template (Status, Date, Grilled, Context, Decision, Alternatives considered, Consequences, Deferred). **One ADR per area, updated in place:** the replaced choice moves to *Alternatives considered*, and git keeps the old text. The README holds the index.
- **Language:** normal technical language, explained when the user asks. Users learn along the way.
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
- **Name `init-project`:** rejected, because it's easy to confuse with Claude Code's built-in `/init`. **`adr-init`** was rejected as harder to find when looking for "start a project".

## Consequences

- One command ends with a grilled design and real ADRs. The first code change after init is covered by them.
- A full grill takes a while. The skill trades speed for decisions that are recorded with their reasons.

## Deferred

- Pointer files for Windsurf. Third-party sources say it reads `AGENTS.md`; its official docs weren't checked. Add one if it turns out not to.
