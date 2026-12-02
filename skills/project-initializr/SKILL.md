---
name: project-initializr
description: Start a project, or adopt an existing repository, with a grill-me → ADR → code workflow. It grills the user's idea one question at a time (researching stack and folder-structure trade-offs online), records every decision as an ADR, and installs AGENTS.md, CLAUDE.md and an edit reminder so every later change is grilled and recorded too. Works with any language, framework or coding agent. Use when the user wants to start, initialize, bootstrap or set up a new project, or wants ADRs and grill-me set up for a repository.
---

# project-initializr

You turn the user's idea into a project whose decisions are grilled and recorded from the first message: **grill-me → ADR → code**, for this run and for every change after it.

`<skill-dir>` below means the folder that contains this `SKILL.md`. Its `templates/` and `scripts/` folders hold everything you copy into the project.

## Ground rules for the whole run

- **One question at a time.** Each question gets lettered options and your recommended answer with the reason. Wait for the answer before moving on. Never answer on the user's behalf, and never skip a branch because it seems obvious.
- **Use normal technical language.** Users learn along the way. When the user asks what a term means, explain it, comparing with something they know if that helps. Don't pre-simplify.
- **Look before you ask.** If a question can be answered by reading the folder, read it instead of asking.
- **Research with sources.** When a choice depends on facts that change (frameworks, libraries, hosting, tooling), search the web before recommending, and keep the links and the date for the ADR. If you can't search the web, say so once, answer from your own knowledge, and label those recommendations "not web-verified (model knowledge as of <your cutoff>)" in the grill and in the ADR.
- **No files until the user approves.** Write nothing into the project until the user has explicitly approved the summary in step 5. Ask for approval when you're ready.
- **Agent-neutral.** Ask questions in plain text. If your tool has a structured question UI, you may use it, but the flow must not depend on it.

## Step 0: Preflight

Run:

```bash
bash <skill-dir>/scripts/preflight.sh
```

- **Exit 0:** `grill-me` and `grill-with-docs` are installed. Continue.
- **Exit 1:** show the user the script's message (it includes the install command), ask them to install the skills, and **stop until they confirm**.
- **No bash** (for example Windows without Git Bash): check whether `grill-me` and `grill-with-docs` exist in the user's skills folders (`~/.agents/skills/`, `~/.claude/skills/`, or your agent's own). If they're missing, ask the user to run `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs`, and wait.

Never copy `grill-me` into the project.

## Step 1: Read the folder and pick the mode

- **Already initialized** (there's a `docs/adr/0001-development-process.md` and an `AGENTS.md` with the "grill-me → ADR → code" workflow): tell the user, and offer to grill their next change with `grill-me` instead. Stop.
- **Existing project** (source code, build files or a git history are present): use **adoption mode** (see that section) instead of steps 2 to 9.
- **New project** (empty, or only a README or notes): continue.

If the user hasn't described their idea yet, ask for it. A sentence is enough to start.

## Step 2: Grill the idea

Run the `grill-me` skill on the idea. If your agent can invoke skills, invoke it. If it can't (no skill support, or the installed version is user-only, marked `disable-model-invocation`), read its `SKILL.md` and follow it yourself. If it only delegates to another skill, follow that skill.

Cover every branch that applies, one question at a time:

- the problem, the users, and what success looks like;
- scope: what's in and what's explicitly out;
- the product areas (data model, API, auth, search, billing, …) and how they relate;
- constraints: scale, budget, hosting, compliance, deadlines, the team's skills;
- the quality bar: testing, observability, what "done" means.

**Stack and tool questions** (language, framework, datastore, sync or async, hosting, …): research them when they come up. Present the realistic options with their trade-offs and sources, and recommend the one that fits **this** idea. Then continue with the questions that depend on the choice.

**A stack the user already named is not a free pass.** Research how well it fits this idea, ask pointed questions where it looks weak (for example "you picked SQLite, but you need many concurrent writers"), and let the user keep it or switch.

**Conventions.** Ask each one, with these recommended answers:

1. **Naming:** full names, no abbreviations, except the language's well-known idioms (`ctx`, `err`, `i`, …), listed by name.
2. **Branches:** `main` ← `dev` ← `implementation/*`. The agent merges implementation branches into `dev`; only the owner merges `dev` into `main`.
3. **Agent autonomy:** the agent acts on its own only after the user explicitly approves a grilled plan, and it asks for approval when it's ready. After that, it decides gaps itself and records them in the ADR. Reversing an accepted ADR always needs a new grill.

**Git.** If the folder isn't a git repository, ask whether to run `git init`. Recommend yes, because the edit reminder works best with git.

Keep a running list of every decision, its rejected alternatives with the reasons, and anything deferred. The ADRs are written from it.

## Step 3: Structure phase

Once the stack is settled:

1. Research the project and folder structures that suit this stack and idea (Clean Architecture layers, hexagonal, feature folders, the framework's own conventions, …).
2. Present them with their trade-offs and sources, and recommend one.
3. Grill the details one at a time: layer or module names, which may import which, where shared helpers live, file naming, and where tests live.

## Step 4: Plan the ADRs

- `0001-development-process`: the workflow, the enforcement, and the three conventions from step 2.
- `0002-technical-foundation`: stack, architecture, project structure, naming conventions, and testing approach, with the research sources.
- `0003-…` onwards: **one ADR per product area** decided in the grill (for example `0003-data-model`, `0004-api`). Give each a short kebab-case title.

## Step 5: Ask for approval

Show a summary: each ADR with its one-line decision, and the list of files you'll write. Ask the user to approve. Change anything they ask for, and write nothing until they say yes.

## Step 6: Write the process files

Copy from `<skill-dir>/templates/` and replace every `{{…}}` placeholder. No placeholder may remain.

| Template | Destination | Notes |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | Fill **Project rules from accepted ADRs** with one line per rule, ending with its ADR number (for example "Use full names, no abbreviations (ADR-0001)"). |
| `CLAUDE.md` | `CLAUDE.md` | |
| `GEMINI.md` | `GEMINI.md` | Gemini CLI doesn't read `AGENTS.md` by default. |
| `claude/settings.json` | `.claude/settings.json` | |
| `claude/hooks/adr-reminder.sh` | `.claude/hooks/adr-reminder.sh` | Copy it byte for byte, then make it executable (`chmod +x`). |
| `docs/adr/template.md` | `docs/adr/template.md` | |
| `README.md` | `README.md` | Fill in the project description, the ADR index rows and the 0002 summary. |
| `gitignore` | `.gitignore` | You may add the chosen stack's standard ignores (build output, dependencies). |

Don't scaffold code: no generators, no source folders, no build files. The first code is written later as normal work, covered by these ADRs.

## Step 7: Write the ADRs

- Start `0001` from `templates/docs/adr/0001-development-process.md`. Fill in the conventions, and add the rejected convention options to *Alternatives considered*.
- Start `0002` from `templates/docs/adr/0002-technical-foundation.md`.
- Write each area ADR from `docs/adr/template.md`.
- In every ADR: `Status: Accepted`, today's date, and `Grilled: yes` with the grill's date. Record the decision precisely enough to implement, the rejected alternatives with the reasons, the consequences, and what was deferred. Put research sources in *Context* or *Alternatives considered*.
- Make sure the README's ADR index and the `AGENTS.md` project rules match the ADRs.

## Step 8: Git

- **The user said yes to `git init`:** run `git init -b <default branch from the branch convention>`, stage everything you wrote, and commit it as the first commit, for example `Initialize project: process files and ADRs`. Don't add a remote, and don't push.
- **The user said no:** leave git alone. The reminder falls back to "an ADR modified in the last 24 hours".

## Step 9: Hand off

Tell the user:

- which files were created, and which ADR records what;
- the workflow from now on: read the ADRs → `/grill-me` → update or create the area's ADR → code;
- how the reminder works: Claude Code only (after they trust the project), it warns and never blocks, and `ADR_REMINDER=off` silences it for a session. Other agents follow `AGENTS.md`;
- to run `grill-with-docs` only when they want its glossary, and that the project's ADR rules win over its own.

## Adoption mode (existing projects)

Use it when the folder already has code. The goal is the workflow in minutes, not documenting the whole codebase up front.

1. **Preflight** (step 0).
2. **Read the code and docs** to learn the current stack, architecture and structure. Then grill the user briefly, one question at a time: confirm what you found, ask why the main choices were made where it isn't obvious, and ask the three conventions from step 2. Recommend the conventions the code already follows.
3. **Ask for approval** of the summary (step 5).
4. **Write the process files** (step 6), but never overwrite an existing file:
   - `README.md`: add the "Development rule" and "Architecture decisions" sections from the template.
   - `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`: add the template's sections to the existing file. In `CLAUDE.md`, add `@AGENTS.md` if it isn't there.
   - `.claude/settings.json`: merge the `PreToolUse` entry into the existing JSON, keeping everything already there.
   - `.gitignore`: append only the missing lines.
   - If a file already says something that contradicts the workflow, show the user and ask.
5. **Write two ADRs:** `0001-development-process` and `0002-technical-foundation`, describing the project as it is. Mark choices the user couldn't explain as "inherited; reason unknown".
6. Don't write ADRs for the other product areas now. Each area gets its ADR the first time someone changes it, through the normal grill → ADR → code loop.
7. **Don't commit.** Leave the changes uncommitted for the team to review and commit their usual way.
8. **Hand off** (step 9). Mention that existing areas get their ADR on their first change.
