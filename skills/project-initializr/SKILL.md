---
name: project-initializr
description: Start a project, or adopt an existing repository, with a grill-me → ADR → code workflow. It grills the user's idea one question at a time (researching stack and folder-structure trade-offs online), records every decision as an ADR, and installs AGENTS.md, CLAUDE.md and an edit reminder so every later change is grilled and recorded too. Works with any language, framework or coding agent. Use when the user wants to start, initialize, bootstrap or set up a new project, or wants ADRs and grill-me set up for a repository.
---

# project-initializr

You turn the user's idea into a project whose decisions are grilled and recorded from the first message: **grill-me → ADR → code**, for this run and for every change after it.

`<skill-dir>` below means the folder that contains this `SKILL.md`. Its `templates/` and `scripts/` folders hold everything you copy into the project. "The project folder" is the folder the user wants to set up, usually the current working directory.

## Ground rules for the whole run

- **One question at a time.** A decision question gets lettered options and your recommended answer with the reason. Wait for the answer before moving on. Never answer on the user's behalf.
  - **Open questions** have no lettered options, but offer a suggestion when you can. Use them only for things only the user knows: their idea, the project name, and in an existing project why something was done.
  - **Bundling:** several small, closely related details that share one recommendation may go into one question as a recommended set the user can accept or amend. Examples: file naming plus test location; the three conventions plus `git init`; low-lock-in tooling such as the test runner and linter. Choices that are hard to reverse (language, framework, datastore, hosting, architecture) always get their own researched question.
  - **Depth follows size.** A weekend tool needs fewer questions than a product. Stop when every branch that matters for this idea is resolved, not at a fixed count. This skill decides how deep to go; `grill-me` decides how each question is asked.
- **Use normal technical language.** Users learn along the way. When the user asks what a term means, explain it, comparing with something they know if that helps. Don't pre-simplify.
- **Look before you ask.** If a question can be answered by reading the project folder or the machine, read it instead of asking.
- **Research with sources.** When a choice depends on facts that change (frameworks, libraries, hosting, tooling, versions), search the web before recommending, and keep the links and the date read for the ADR. Facts read from this machine count too; name the command (for example "`go version` on DATE"). If you can't search the web, say so once, answer from your own knowledge, and label those recommendations "not web-verified (model knowledge as of <your cutoff>)" in the grill and in the ADR.
- **Nothing undecided goes into an ADR.** Every decision you write down was either answered in the grill or shown as a proposed detail in the approval summary (step 5). Anything else goes under *Deferred*.
  - A **product decision** changes what users experience, or depends on something only the user knows (timezones, retention, who may do what, what happens when something fails). Ask it in the grill.
  - A **detail** is something the user wouldn't choose themselves (formats, sensible limits, internal names). Propose it in the summary.
- **No files until the user approves.** Write nothing into the project until the user has explicitly approved the summary in step 5. Ask for approval when you're ready.
- **Never overwrite an existing file.** In either mode, if a file you're about to write already exists, merge into it using the rules in "Merging into existing files".
- **Agent-neutral.** Ask questions in plain text. If your tool has a structured question UI you may use it, but the flow must not depend on it.

## Step 0: Preflight

Tell the user in one line that you're checking for the `grill-me` and `grill-with-docs` skills, and that any missing one will be installed for their user account from a pinned version. Then run this from the project folder:

```bash
bash <skill-dir>/scripts/preflight.sh
```

- **Exit 0:** both skills are available. Continue.
- **Exit 1:** show the user the script's message (it includes the install command), ask them to install the skills, and **stop until they confirm**.
- **No bash** (for example Windows without Git Bash): check whether `grill-me` and `grill-with-docs` exist in the user's skills folders (`~/.agents/skills/`, `~/.claude/skills/`, or your agent's own). If they're missing, ask the user to run `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs`, and wait.

Never copy `grill-me` into the project.

## Step 1: Read the folder and pick the mode

- **Already initialized** (`docs/adr/0001-development-process.md` exists **and** `AGENTS.md` has the "grill-me → ADR → code" workflow): tell the user, and offer to grill their next change with `grill-me` instead. Stop.
- **Partly initialized** (only one of the two): tell the user what's there and what's missing. With their agreement, use adoption mode to add only the missing parts.
- **Existing project** (source code, build files or a git history): use **adoption mode** (see that section) instead of steps 2 to 9.
- **New project** (empty, or only notes or a README): continue. Read any notes; they're part of the idea. Existing files are merged into, never overwritten.

If the user hasn't described their idea yet, ask for it (an open question). A sentence is enough to start.

## Step 2: Grill the idea

Run the `grill-me` skill on the idea. Follow the copy preflight reported (usually `~/.agents/skills/grill-me/SKILL.md`), not a copy belonging to some other repository your agent happens to have open. If your agent can invoke skills, invoke it. If it can't (no skill support, or the installed version is user-only, marked `disable-model-invocation`), read its `SKILL.md` and follow it yourself. If it only delegates to another skill, follow that skill. **This skill's steps and ground rules still apply while you grill:** the coverage below, research, conventions, and no files before approval.

Cover every branch that applies:

- the problem, the users, and what success looks like;
- the **project name** (an open question with a suggestion based on the idea or the folder name). If the project may be published (package registry, app store, domain), check whether the name is free;
- scope: what's in and what's explicitly out;
- the product areas and how they relate (see step 4);
- constraints: scale, budget, hosting, compliance, deadlines, the team's skills;
- the quality bar: testing, observability, what "done" means.

**Stack and tool questions** (language, framework, datastore, sync or async, hosting, …): research them when they come up. Present the realistic options with their trade-offs and sources, and recommend the one that fits **this** idea. Then continue with the questions that depend on the choice.

**A stack the user already named is not a free pass.** Research how well it fits this idea, ask pointed questions where it looks weak (for example "you picked SQLite, but you're deploying to serverless functions with no persistent disk"), and let the user keep it or switch, part by part.

**Conventions.** Ask each one. These are the recommended answers; adapt the examples to the chosen language:

1. **Naming:** full names, no abbreviations, except the language's well-known idioms, listed by name (for example `ctx` and `err` in Go; `self`, `cls` and `i` in Python; `props` and `i` in TypeScript).
2. **Branches:** `main` ← `dev` ← `implementation/*`. The agent merges implementation branches into `dev`; only the owner merges `dev` into `main`. If the user picks another model, also settle the branch names, who merges, and whether an agent may commit to the default branch.
3. **Agent autonomy:** the agent acts on its own only after the user explicitly approves a grilled plan, and it asks for approval when it's ready. After that, it decides small gaps itself and records them in the ADR. Reversing an accepted ADR always needs a new grill.

**Git.** If the folder isn't a git repository, ask whether to run `git init`. Recommend yes: the edit reminder works much better with git. If the user says no, the branch convention is recorded as applying once git is adopted.

Keep a running list in your notes of every decision, its rejected alternatives with the reasons, and anything deferred. The ADRs are written from it.

## Step 3: Structure phase

Once the stack is settled:

1. Research the project and folder structures that suit this stack and idea (Clean Architecture layers, hexagonal, feature folders, the framework's own conventions, …).
2. Present them with their trade-offs and sources, and recommend one.
3. Grill the details: layer or module names, which may import which, where shared helpers live, file naming, and where tests live. Small related details may be bundled (see the ground rules).

## Step 4: Plan the ADRs

- `0001-development-process`: the workflow, the enforcement, and the branch, autonomy and git decisions.
- `0002-technical-foundation`: stack, architecture, project structure, **all naming conventions** (identifiers and files: this is their only home), and quality (testing and observability), with the research sources.
- `0003-…` onwards: **one ADR per product area**. An area is a part of the product that changes for its own reasons: a capability (authentication, voting, redirects, billing), an interface (the HTTP API, the command-line interface), or a cross-cutting concern big enough to change on its own (the data model, deployment). For a small tool, one or two areas, or none, is normal. Give each a short kebab-case title. Area ADRs refer to the research in 0002 rather than repeating it.

## Step 5: Ask for approval

Show a summary and ask the user to approve it:

1. **The project name** and each ADR with its decisions, a line or two each.
2. **Details I'll fill in**: every smaller decision you'd otherwise have to invent while writing the ADRs "precisely enough to implement" (limits, formats, error shapes, internal names, default values), each with your proposed value. The user can change any of them. Product decisions don't belong here (see the ground rules).
3. **The workflow they're adopting**: grill → ADR → code for every change, `AGENTS.md` for every agent, and the Claude Code reminder that warns and never blocks.
4. **The files** you'll write.

Change anything they ask for, and write nothing until they say yes. After approval, don't add product decisions that weren't in the grill or the summary: put them under *Deferred* instead.

## Step 6: Write the ADRs

- Start `0001` from `templates/docs/adr/0001-development-process.md` and `0002` from `templates/docs/adr/0002-technical-foundation.md`. Write each area ADR from `templates/docs/adr/template.md`.
- Replace every `{{…}}` placeholder. Some placeholders describe what to write; replace the whole placeholder, braces included. Remove a line or table row that doesn't apply.
- In every ADR: `Status: Accepted`, today's date, and `Grilled: yes` with the grill's date. Record the decision precisely enough to implement, the rejected alternatives with the reasons, the consequences, and what was deferred. Put research sources in *Context* or *Alternatives considered*.

## Step 7: Write the process files

Now that the ADRs exist, copy from `<skill-dir>/templates/` and replace every `{{…}}` placeholder. No placeholder may remain. If a destination file already exists, merge (see "Merging into existing files").

| Template | Destination | Notes |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | Fill **Project rules from accepted ADRs** with one line per rule an agent must follow, ending with its ADR number (for example "Use full names, no abbreviations (ADR-0002)"). |
| `CLAUDE.md` | `CLAUDE.md` | |
| `GEMINI.md` | `GEMINI.md` | Gemini CLI doesn't read `AGENTS.md` by default. |
| `claude/settings.json` | `.claude/settings.json` | |
| `claude/hooks/adr-reminder.sh` | `.claude/hooks/adr-reminder.sh` | Copy it byte for byte, then make it executable (`chmod +x`). |
| `docs/adr/template.md` | `docs/adr/template.md` | Copy it byte for byte. |
| `README.md` | `README.md` | The project description, and one row per ADR in the index table with a one-line summary of its decision. |
| `gitignore` | `.gitignore` | You may add the chosen stack's standard ignores (build output, dependencies, local databases). |

Don't scaffold code: no generators, no source folders, no build files. The first code is written later as normal work, covered by these ADRs.

## Step 8: Git

- **The user said yes to `git init`:** run `git init -b main` (or the default branch the branch convention names), stage everything you wrote, and commit it as the repository's first commit, for example `Initialize project: process files and ADRs`. This bootstrap commit is the one commit that may land directly on the default branch. If the branch convention has an integration branch (such as `dev`), create it from this commit (`git branch dev`) so implementation branches have a base. Don't add a remote, and don't push.
- **The user said no:** leave git alone.

## Step 9: Hand off

Tell the user:

- which files were created, and which ADR records what;
- the workflow from now on: read the ADRs → `/grill-me` → update or create the area's ADR → code;
- how the reminder works:
  - Claude Code only, after they trust the project. It warns and never blocks, and `ADR_REMINDER=off` silences it for a session. Other agents follow `AGENTS.md`.
  - An ADR counts as "in progress" when it's uncommitted, committed on the current branch since it left its base branch, or committed but not pushed. On integration branches (`main`, `master`, `dev`, `develop`), only uncommitted and unpushed ADRs count. With no remote, ADRs committed in the last 24 hours count; without git, ADRs modified in the last 24 hours count.
  - So right after init, the reminder stays quiet for about a day, or until the ADRs are pushed. That window is meant for building what was just grilled;
- to run `grill-with-docs` only when they want its glossary, and that the project's ADR rules win over its own.

## Merging into existing files

Use these rules whenever a destination file already exists, in either mode:

- **Markdown files** (`README.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`): keep every existing line. Append the template's sections at the end, without the template's top-level `#` title. Don't repeat a rule the file already states; list only new rules.
- **`README.md`:** put the project name and description in a new `## About` section before the appended sections, since the existing title may not be the project's.
- **`CLAUDE.md`:** also make sure it contains a line `@AGENTS.md`. **`GEMINI.md`:** make sure it contains `@./AGENTS.md`.
- **`.claude/settings.json`:** merge the `PreToolUse` entry into the existing JSON and keep everything already there.
- **`.gitignore`:** append only the patterns that are missing, each under its comment header from the template.
- **Contradictions:** if an existing file says something that conflicts with the workflow, raise it during the grill, before approval, not after.

## Adoption mode (existing projects)

Use it when the folder already has code. The goal is the workflow in minutes, not documenting the whole codebase up front. All the ground rules apply.

1. **Preflight** (step 0).
2. **Read the code and docs** to learn the current stack, architecture, structure, conventions, and how to build and test. If the build or tests are broken, note it, tell the user, and don't fix it.
3. **Grill the adoption** with `grill-me`. It's shorter than a new-project grill because the design already exists:
   - confirm what you found;
   - ask why the main choices were made, as open questions;
   - ask the conventions from step 2, recommending what the code and history already show (and step 2's answers where they show nothing);
   - ask whether to run `git init` if there's no repository;
   - raise any contradiction between existing files and the workflow.

   Research only when the user wants to re-decide something.
4. **Ask for approval** (step 5).
5. **Write two ADRs** (step 6): `0001-development-process` and `0002-technical-foundation`, describing the project as it is.
   - In 0001, say in *Context* that the workflow was adopted on an existing codebase on that date.
   - In 0002, mark a choice the user couldn't explain "inherited; reason unknown", and one nobody was asked about "inherited; reason not recorded".
   - Write "Research: none; adopted as-is" if no research was done, and "none weighed; adopted as-is" under *Alternatives considered* where nothing was weighed.
6. **Write the process files** (step 7), merging into existing files.
7. Don't write ADRs for the other product areas now. Each area gets its ADR the first time someone changes it, through the normal grill → ADR → code loop.
8. **Don't commit.** Leave the changes uncommitted for the team to review and commit their usual way.
9. **Hand off** (step 9). Mention that existing areas get their ADR on their first change, and that the reminder stays quiet while the new ADRs are uncommitted.
