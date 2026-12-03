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
  - **Standard answers come as sets.** Several small, closely related choices that share one recommendation go into one question as a recommended set the user can accept or change. Name each item's main alternative when it has one, so the user sees what they're turning down. Examples: the conventions plus `git init` (step 2); an area's rules (step 2); file naming plus test location; low-lock-in tooling such as the test runner and linter. Choices that are hard to reverse (language, framework, datastore, hosting, architecture) always get their own researched question.
  - **Depth follows size.** A weekend tool needs fewer questions than a product. Stop when every branch that matters for this idea is resolved, not at a fixed count. This skill decides how deep to go; `grill-me` decides how each question is asked.
- **Use normal technical language.** Users learn along the way. When the user asks what a term means, explain it, comparing with something they know if that helps. Don't pre-simplify.
- **Look before you ask.** If a question can be answered by reading the project folder or the machine, read it instead of asking.
- **Research with sources.** When a choice depends on facts that change (frameworks, libraries, hosting, tooling, versions), search the web before recommending, and keep the links and the date read for the ADR. Facts read from this machine count too; name the command (for example "`go version` on DATE"). If you can't search the web, say so once, answer from your own knowledge, and label those recommendations "not web-verified (model knowledge as of <your cutoff>)" in the grill and in the ADR.
- **Everything in an ADR is asked in the grill.** The ADRs must be precise enough to implement, so every choice they need (product rules, limits, formats, error behavior, names) is asked during the grill, with the standard answers grouped into sets. There is no list of details for you to fill in later, and you never decide on the user's behalf. What the user leaves open goes under *Deferred*, with what would bring it back; propose that trigger when the item comes up, so the user sees it.
  - **Mechanical** means the item follows directly from an approved answer (production deploys from the agreed default branch; a file name that follows the agreed naming rule), or it has exactly one sensible answer. Mechanical items are just written.
  - Anything with two reasonable answers is a choice, however small: singular or plural table names, error-code names, what a signed-out visitor sees, user-facing wording, an extra `.gitignore` entry beyond the stack's standard build and dependency output. Put such choices into a set.
  - *Consequences* states what follows from the decisions, and *Deferred* lists only what came up and was left open. Don't add new choices, rules or deferred items there that nobody raised.
- **The autonomy rule the user picks applies after setup.** During setup you always ask, whichever rule they chose.
- **No files until the user approves.** Write nothing into the project until the user has explicitly approved the recap in step 5. Ask for approval when you're ready.
- **Never overwrite an existing file.** In either mode, if a file you're about to write already exists, merge into it using the rules in "Merging into existing files".
- **Agent-neutral.** Ask questions in plain text. If your tool has a structured question UI you may use it, but the flow must not depend on it.

## Step 0: Preflight

Tell the user in one line that you're checking for the `grill-me` and `grill-with-docs` skills, and that any missing one will be installed for their user account from a pinned version. Then run this from the project folder:

```bash
bash <skill-dir>/scripts/preflight.sh
```

- **Exit 0:** both skills are available. The script prints where it found each one; keep the `grill-me` path for step 2. Continue.
- **Exit 1:** show the user the script's message (it includes the install command), ask them to install the skills, and **stop until they confirm**.
- **No bash** (for example Windows without Git Bash): check whether `grill-me` and `grill-with-docs` exist in the user's skills folders (`~/.agents/skills/`, `~/.claude/skills/`, or your agent's own). If they're missing, ask the user to run `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs`, and wait.

Never copy `grill-me` into the project.

## Step 1: Read the folder and pick the mode

Only this folder's own contents and history count. A parent repository's history doesn't make a subfolder an existing project. **Ignore this skill's own install files** while you look: `.agents/skills/project-initializr/`, `.claude/skills/project-initializr`, and `skills-lock.json`. Installing without `-g` puts them in the current folder. They don't make a folder an existing project.

- **Already initialized** (`docs/adr/0001-development-process.md` exists **and** `AGENTS.md` has the "grill-me → ADR → code" workflow): tell the user, and offer to grill their next change with `grill-me` instead. Stop.
- **Partly initialized** (only one of the two: ADR-0001 without the workflow in `AGENTS.md`, or the reverse; an `AGENTS.md` without the workflow doesn't count): tell the user what's there and what's missing. With their agreement, use adoption mode to add only the missing parts.
- **Existing project** (source code, build files, or a git history with more than a README, LICENSE or `.gitignore`): use **adoption mode** (see that section) instead of steps 2 to 9.
- **New project**: continue. That's a folder that is empty, holds only notes or a README, or is a fresh clone whose history only adds files like a README, LICENSE or `.gitignore`. Read any notes; they're part of the idea. Existing files are merged into, never overwritten.

If the user hasn't described their idea yet, ask for it (an open question). A sentence is enough to start.

## Step 2: Grill the idea

Grill the idea with `grill-me`: **read the `SKILL.md` at the path preflight printed** (usually `~/.agents/skills/grill-me/SKILL.md`) **and follow it yourself.** Don't invoke `grill-me` by name through your agent's skill tool: that can load a different copy than the one preflight checked, such as a user's own edited copy or one that belongs to another repository you have open. If that file only delegates to another skill, read and follow that skill's `SKILL.md` the same way. **This skill's steps and ground rules still apply while you grill:** the coverage below, sets, research, conventions, and no files before approval.

Cover every branch that applies:

- the problem, the users, and what success looks like;
- the **project name** (an open question with a suggestion based on the idea or the folder name). If the project may be published (package registry, app store, domain), check whether the name is free;
- scope: what's in and what's explicitly out;
- the product areas and how they relate (see step 4);
- for each product area, its rules:
  - **who** may do and see what;
  - **lifecycle**: what happens when someone leaves, or when data is deleted or access is revoked;
  - **failures**: what users see when something goes wrong;
  - **conflicts**: ties, double submissions, two people editing at once.

  Offer the standard answers as a set, and ask the real trade-offs one at a time. Skip a prompt that doesn't apply (a single-user tool has no conflicts between users) and say so in one line;
- constraints: scale, budget, hosting, compliance, deadlines, the team's skills;
- how it's installed, run or deployed, and whether CI runs it;
- the quality bar: testing, observability, what "done" means.

**Stack and tool questions** (language, framework, datastore, sync or async, hosting, …): research them when they come up. Present the realistic options with their trade-offs and sources, and recommend the one that fits **this** idea. Then continue with the questions that depend on the choice.

**A stack the user already named is not a free pass.** Research how well it fits this idea, ask pointed questions where it looks weak (for example "you picked SQLite, but you're deploying to serverless functions with no persistent disk"), and let the user keep it or switch, part by part.

**Conventions and git.** Ask them together as **one accept-or-change set**, with each item's main alternative named, once the stack is settled (it can come after the structure phase). Adapt the examples to the chosen language. Run the git checks below first: they decide whether the git item is in the set. The recommended set:

1. **Naming:** full names, no abbreviations, except the language's well-known idioms, listed by name (for example `ctx` and `err` in Go; `self`, `cls` and `i` in Python; `props` and `i` in TypeScript). *Alternative: the language's usual style guide.*
2. **Branches:** `main` ← `dev` ← `implementation/<short-kebab-name>`. The agent merges implementation branches into `dev`; only the owner merges `dev` into `main`. *Alternative: trunk-based, only `main` plus short-lived branches.* If the user picks another model, settle its details in a follow-up set: the branch names, who merges, whether an agent may commit to the default branch, and whether the agent pushes or opens pull requests.
3. **Agent autonomy:** the agent acts on its own only after the user explicitly approves a grilled plan, and it asks for approval when it's ready. For every gap the ADRs don't cover, it asks the user "grill now, or note for later?" *Alternative: the agent decides such gaps itself and records them in the ADR.*
   - A gap is a choice with more than one reasonable answer that the ADRs don't settle. Following an approved rule isn't a gap.
   - **Grill now:** grill it and update the ADR before continuing that part.
   - **Note for later:** the agent proposes a stopgap, uses it, and records it under the ADR's *Deferred* as provisional, with what would bring it back. If there's no safe stopgap, that part waits.
   - Reversing an accepted ADR always needs a new grill.
4. **Git:** run `git init` (only when the folder isn't a repository yet; see below). Recommend yes: the edit reminder works much better with git.

Note what you offered and what the user chose. ADR-0001 records it for the branch, autonomy and git items, including the alternatives offered when the user accepted them. Naming, and its offered alternative, is recorded only in ADR-0002.

**Git checks.** Before asking, look at the machine and the folder: `git --version`, `git rev-parse --show-toplevel`, and `git config user.name` / `git config user.email`.

- **Git isn't installed:** leave `git init` out of the set. Tell the user, and record "not under git yet; the branch convention applies once it is".
- **Git is older than 2.28** (it has no `git init -b`): tell the user and recommend updating git before setup ends. If it's still older at step 8, git is skipped there.
- **The folder is inside another repository** (the top level is a parent folder): tell the user, and ask (its own question, before the set) whether to:
  - **A. use the parent repository** (recommended): no `git init` and no commit. The files are left for the user to commit. The set's branch item becomes "the parent repository's branch rules apply": state them if the parent documents them, otherwise ask how branches work there;
  - **B. start a separate repository in this folder:** the parent will see it as an embedded repository.
- **The folder is already a repository** (for example a fresh clone): leave `git init` out of the set. Step 8 commits on the current branch.
- **No user name or email set:** don't ask about it. Step 8 doesn't commit; say so in the recap, and the hand-off says what to do.
- **If the user says no to `git init`:** record that the branch convention applies once git is adopted.

## Step 3: Structure phase

Once the stack is settled:

1. Research the project and folder structures that suit this stack and idea (Clean Architecture layers, hexagonal, feature folders, the framework's own conventions, …).
2. Present them with their trade-offs and sources, and recommend one.
3. Grill the details: layer or module names, which may import which, where shared helpers live, file naming, and where tests live. Small related choices come as a set (see the ground rules).

## Step 4: Plan and draft the ADRs

- `0001-development-process`: the workflow, the enforcement, and the branch, autonomy and git decisions.
- `0002-technical-foundation`: stack, architecture, project structure, **all naming conventions** (identifiers and files: this is their only home), and quality (testing and observability), with the research sources.
- `0003-…` onwards: **one ADR per product area**. An area is a part of the product that changes for its own reasons: a capability (authentication, voting, redirects, billing), an interface (the HTTP API, the command-line interface), or a cross-cutting concern big enough to change on its own (the data model, deployment). For a small tool, one or two areas, or none, is normal. Give each a short kebab-case title. Area ADRs refer to the research in 0002 rather than repeating it.

**Draft every ADR in your notes** now (or in a scratch file outside the project folder), as precisely as step 6 will write it. Drafting shows what the grill missed: any choice a draft needs that the user hasn't answered goes back to them as one more question or set, before approval.

## Step 5: Ask for approval

Show a recap and ask the user to approve it:

1. **The project name** and each ADR with its decisions, a line or two each.
2. **The workflow they're adopting**: grill → ADR → code for every change, `AGENTS.md` for every agent, and the Claude Code reminder that warns and never blocks.
3. **The files** you'll write.
4. **What happens in git:** `git init`, the setup commit and `dev`, or why nothing will be committed (no name or email, a parent repository, git declined).

The recap adds nothing new: everything in it was answered in the grill. If step 6 still turns up items, the user decides them in step 6's list; that needs no second approval. Change anything they ask for, and write nothing until they say yes.

## Step 6: Write the ADRs

- Start `0001` from `templates/docs/adr/0001-development-process.md` and `0002` from `templates/docs/adr/0002-technical-foundation.md`. Write each area ADR from `templates/docs/adr/template.md`.
- Replace every `{{…}}` placeholder. Some placeholders describe what to write; replace the whole placeholder, braces included. Remove a line or table row that doesn't apply.
- In every ADR: `Status: Accepted`, today's date, and `Grilled: yes` with the grill's date. Record the decision precisely enough to implement, the consequences, and what was deferred. Put research sources in *Context* or *Alternatives considered*.
- **Record alternatives as they happened:** the options the user turned down, with the reasons. Where the user accepted a recommended set, say so and list the alternatives that were offered. Never invent a rejected alternative.
- **If writing still turns up a choice the user hasn't answered, don't decide it.** Leave the marker `[OPEN: <the question>]` in the ADR where it belongs (as plain text, never an HTML comment), collect every such item while you write all the ADRs, then ask once, as a list. Show each item with the trigger you'd record for it ("revisit when …"). For each item the user picks:
  - **grill now:** ask it and write the answer into the ADR;
  - **note for later:** write it under *Deferred* with its trigger. At setup nothing is built yet, so there's no stopgap: the item simply waits. (The stopgap in the autonomy rule is for gaps found later, during a build.)

  Do this before step 7, and remove every marker: `grep -rn '\[OPEN:' docs/adr` must find nothing. Mechanical items (see the ground rules) are just written.
- ADR-0001's *Version control* line describes what step 8 will do. If step 8 turns out differently (a commit fails), correct that line before the hand-off.

## Step 7: Write the process files

Now that the ADRs exist, copy from `<skill-dir>/templates/` and replace every `{{…}}` placeholder. No placeholder may remain. If a destination file already exists, merge (see "Merging into existing files").

| Template | Destination | Notes |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | Fill **Project rules from accepted ADRs** with one line per rule an agent must follow, ending with its ADR number (for example "Use full names, no abbreviations (ADR-0002)"). Always include the branch rule (in a parent repository: that the parent's branch rules apply) and the autonomy rule from ADR-0001. |
| `CLAUDE.md` | `CLAUDE.md` | |
| `GEMINI.md` | `GEMINI.md` | Gemini CLI doesn't read `AGENTS.md` by default. |
| `claude/settings.json` | `.claude/settings.json` | |
| `claude/hooks/adr-reminder.sh` | `.claude/hooks/adr-reminder.sh` | Copy it byte for byte, then make it executable (`chmod +x`). |
| `docs/adr/template.md` | `docs/adr/template.md` | Copy it byte for byte. |
| `README.md` | `README.md` | The project description, and one row per ADR in the index table with a one-line summary of its decision. When merging into an existing README, the `## About` section (see the merge rules) takes the description's place. |
| `gitignore` | `.gitignore` | You may add the chosen stack's standard build and dependency output (for example `node_modules/`, `dist/`, the compiled binary). Anything else is a choice for a set. |

Don't scaffold code: no generators, no source folders, no build files. The first code is written later as normal work, covered by these ADRs.

## Step 8: Git

Stage only the files this run wrote (`git add <file> …`), never `git add -A` or `git add .`: the folder may hold other files, including this skill's own install files.

- **The user said yes to `git init`:** run `git init -b main` (or the default branch the branch convention names), then make the setup commit.
- **The folder was already a repository** (a fresh clone): make the setup commit on the current branch.
- **The setup commit:** commit the files you wrote, for example `Initialize project: process files and ADRs`. It's the one commit that may land directly on the default branch. If the branch convention has an integration branch (such as `dev`), create it from this commit (`git branch dev`) so implementation branches have a base. Don't add a remote, and don't push.
- **Don't commit when:**
  - git has no user name or email. Don't set them and don't guess them. Stage the files you wrote, don't commit, and don't create `dev`;
  - the user chose to use a parent repository.
- **Git is still older than 2.28:** skip `git init` and the commit.
- **The user said no, or git isn't installed:** leave git alone.

## Step 9: Hand off

Tell the user:

- which files were created, and which ADR records what;
- the workflow from now on: read the ADRs → `/grill-me` → update or create the area's ADR → code;
- **if nothing was committed**, why, and how to finish:
  - no name or email: the files are staged. Set them (`git config user.name "…"` and `git config user.email "…"`, for this repository or with `--global`), then `git commit`, and `git branch dev` if the convention has it;
  - old git: update git, then `git init -b main`, add the files, commit, and create `dev`;
  - parent repository: commit the files their usual way in the parent repository. Also say that Claude Code loads `.claude/settings.json` only from the folder it's started in: the reminder runs when Claude Code is started in this folder, not at the parent's root;
  - git declined: when they adopt git, `git init -b main`, add the files, commit, and `git branch dev` if the convention has it;
- **if this skill's own install files are in the folder** (`.agents/skills/project-initializr/`, `.claude/skills/project-initializr`, `skills-lock.json`): they weren't committed. Remove them with `npx skills remove project-initializr` (or delete them), or commit them if the team wants the skill pinned in the repository;
- how the reminder works:
  - Claude Code only, after they trust the project. It warns and never blocks, and `ADR_REMINDER=off` silences it for a session. Other agents follow `AGENTS.md`.
  - An ADR counts as "in progress" when it's uncommitted, committed on the current branch since it left its base branch, or committed but not pushed. On integration branches (`main`, `master`, `dev`, `develop`), only uncommitted and unpushed ADRs count. With no remote, ADRs committed in the last 24 hours count; without git, ADRs modified in the last 24 hours count.
  - So right after init, the reminder stays quiet until the ADRs are pushed (with no remote, for about a day); if nothing was committed, until they're committed. That window is meant for building what was just grilled;
- to run `grill-with-docs` only when they want its glossary, and that the project's ADR rules win over its own.

## Merging into existing files

Use these rules whenever a destination file already exists, in either mode:

- **Markdown files** (`README.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`): keep every existing line. Append the template's sections at the end, without the template's top-level `#` title. Don't repeat a rule the file already states; list only new rules.
- **`README.md`:** put the project name and description in a new `## About` section before the appended sections, since the existing title may not be the project's. It replaces the template's description line. Skip it when the existing README already starts with the project's name and a description.
- **`CLAUDE.md`:** also make sure it contains a line `@AGENTS.md`. **`GEMINI.md`:** make sure it contains `@./AGENTS.md`.
- **`.claude/settings.json`:** merge the `PreToolUse` entry into the existing JSON and keep everything already there.
- **`.gitignore`:** append only the patterns that are missing, each under its comment header from the template.
- **Contradictions:** if an existing file says something that conflicts with the workflow, raise it during the grill, before approval, not after.

## Adoption mode (existing projects)

Use it when the folder already has code. The goal is the workflow in minutes, not documenting the whole codebase up front. All the ground rules apply.

1. **Preflight** (step 0).
2. **Read the code and docs** to learn the current stack, architecture, structure, conventions, and how to build and test. Run the tests if that needs no install step. If the build or tests are broken, tell the user, record it in ADR-0002's quality section as the current state, and don't fix it.
3. **Grill the adoption**, following the `grill-me` file preflight printed, as in step 2. It's shorter than a new-project grill because the design already exists:
   - confirm what you found;
   - ask why the main choices were made, as open questions;
   - ask the conventions as step 2's set, recommending what the code and history already show (and step 2's answers where they show nothing);
   - confirm, as one set, the structure and code-style details the code shows (step 3's details: layers, import rules, helpers, file naming, test location, formatting), so ADR-0002 has them;
   - run step 2's git checks, and offer `git init` if there's no repository;
   - raise any contradiction between existing files and the workflow.

   Research only when the user wants to re-decide something.
4. **Draft the ADRs and ask for approval** (steps 4 and 5).
5. **Write two ADRs** (step 6, including its "grill now or note for later" list): `0001-development-process` and `0002-technical-foundation`, describing the project as it is.
   - In 0001, say in *Context* that the workflow was adopted on an existing codebase on that date.
   - In 0002, mark a choice the user couldn't explain "inherited; reason unknown", and one nobody was asked about "inherited; reason not recorded".
   - Write "Research: none; adopted as-is" if no research was done, and "none weighed; adopted as-is" under *Alternatives considered* where nothing was weighed.
6. **Write the process files** (step 7), merging into existing files.
7. Don't write ADRs for the other product areas now. Each area gets its ADR the first time someone changes it, through the normal grill → ADR → code loop.
8. **Commit on a new branch.** Create a branch named by the agreed branch convention (for example `implementation/adopt-adr-workflow`) from the current branch (`git checkout -b <name>`). Commit only the files this run wrote or changed, in the commit-message style the repository's history shows. Don't push and don't merge: the team reviews and merges it their usual way.
   - The user's own uncommitted changes stay out of the commit; they carry over to the new branch as they are. If a file you changed also has the user's own uncommitted edits, leave that file out of the commit and say so.
   - If the commit fails (no user name or email, a pre-commit check), don't bypass it: no `--no-verify`, and don't set a name or email. Leave the files uncommitted on the new branch and say why.
   - If this run just ran `git init`, or the user chose to use a parent repository, don't create a branch and don't commit: a first commit would hold all of their existing code, and that's theirs to make.
9. **Hand off** (step 9). Name the branch and the branch it came from. Mention that existing areas get their ADR on their first change, and that the reminder stays quiet on the adoption branch (its ADRs count as in progress there) and works normally once the branch is merged and pushed (with no remote, about a day after the merge). If the commit failed, say why and how to commit.
