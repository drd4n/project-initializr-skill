# ADR-0003: What one run of the skill does

- **Status:** Accepted
- **Date:** 2026-12-03
- **Grilled:** yes (`/grill-me` sessions on 2026-12-01 and 2026-12-03)

## Context

Users usually start with an idea, not a design. The workflow this skill packages was first used by hand on a real project: the owner's opening prompt gave the goal and the stack, and asked to record decisions as ADRs, to require `grill-me` and an ADR for every change, and to install the skill in the repository. A long grill followed, one question at a time with lettered options and recommendations. ADRs were then written and later consolidated to one per area, and instruction files plus a Claude Code hook enforced the rule. This skill makes that repeatable for anyone, without the parts that belonged to that one project.

## Decision

### The flow

0. **Preflight:** tell the user, then make sure `grill-me` and `grill-with-docs` are installed on the machine (ADR-0004).
1. **Read the folder and pick the mode:**
   - already initialized: stop and offer a grill for the next change;
   - partly initialized, or an existing project: adoption (ADR-0006);
   - new project: continue. A folder that is empty, holds only notes or a README, or is a fresh clone whose history only adds files like a README, LICENSE or `.gitignore` counts as new.

   The skill's own install files (`.agents/skills/project-initializr/`, `.claude/skills/project-initializr`, `skills-lock.json`) are ignored when picking the mode (ADR-0002). Then get the idea.
2. **Idea grill:** a full grill on the idea, including the **project name**, following the `grill-me` file preflight printed (ADR-0004).
   - Stack and tool questions are **researched online when they come up**, then presented with their trade-offs and a recommendation that fits the idea.
   - A stack the user already named is **grilled against the idea**: researched for fit, questioned where it looks weak, then kept or changed by the user, part by part.
   - Each product area is also grilled for its **rules**: who may do and see what; lifecycle (someone leaves, data is deleted, access is revoked); failures (what users see when something goes wrong); conflicts (ties, double submissions, two people editing at once). A prompt that doesn't apply is skipped with a one-line note. The grill also covers how the project is installed, run or deployed, and whether CI runs it.
   - **Everything the ADRs need is asked here.** Standard answers come as accept-or-change sets; hard-to-reverse choices get their own researched question.
   - The **conventions** (naming, branch model, agent autonomy) and `git init` are asked as **one accept-or-change set that names each item's main alternative**, with the idiom examples adapted to the language. The recommended set: full names (alternative: the language's usual style); `main` ← `dev` ← `implementation/*` (alternative: trunk-based, only `main` plus short-lived branches); the autonomy default below (alternative: the agent decides gaps itself and records them); `git init`: yes.
   - **The recommended autonomy default for generated projects:** the agent acts on its own only after the user explicitly approves a grilled plan, and asks for approval when it's ready. For every gap the ADRs don't cover, it asks the user "grill now, or note for later?"
     - A gap is a choice with more than one reasonable answer that the ADRs don't settle. Following an approved rule isn't a gap.
     - "Note for later" comes with the agent's proposed stopgap, which it uses and records as provisional under the ADR's *Deferred*, with what would bring it back. If there's no safe stopgap, that part waits.
     - Reversing an accepted ADR always needs a new grill.
   - **Git checks** happen before the git question (see step 8 for what each leads to):
     - git not installed: `git init` isn't offered, and ADR-0001 records "not under git yet";
     - git older than 2.28 (no `git init -b`): the user is told to update it;
     - the folder is inside another repository: the user chooses between using the parent repository (recommended) and a separate repository in this folder;
     - the folder is already a repository (a fresh clone): no `git init`.
3. **Structure phase:** once the stack is known, research the project and folder structure options for that stack, recommend one, and grill the details (layers, import rules, helpers, file naming, test layout). Structure trade-offs are often about layout, not tools, so they get their own phase.
4. **Plan and draft the ADRs:**
   - `0001-development-process`: workflow, enforcement, branches, autonomy, version control.
   - `0002-technical-foundation`: stack, architecture, structure, **all naming conventions**, quality (testing and observability), with sources.
   - `0003-…` onwards: one ADR per product area. An area is a part of the product that changes for its own reasons: a capability, an interface, or a cross-cutting concern big enough to change on its own. Zero areas is fine for a small tool.

   Every ADR is **drafted in the agent's notes** before approval. Any choice a draft needs that the grill didn't settle goes back to the user as one more question or set.
5. **Approval:** a recap of the project name, each ADR's decisions, the file list, and what will happen in git (or why nothing will be committed). It adds nothing new: everything in it was answered in the grill. Nothing is written before the user says yes. Items step 6 still finds are decided by the user in its list, without a second approval.
6. **ADRs** are written first. If writing them still turns up a choice the grill didn't settle, the agent doesn't decide it. It leaves the marker `[OPEN: <the question>]` in the ADR, collects every such item and asks once, as a list with the trigger it proposes for each, before step 7: **grill now** (the answer goes into the ADR) or **note for later** (it goes under *Deferred* with that trigger; at setup there's no stopgap, since nothing is built yet). Mechanical items are just written. The agent never decides on its own during setup. ADR-0001's *Version control* line is corrected if step 8 turns out differently.
7. **Process files**, documents only, with no code skeleton:
   - `AGENTS.md`: the workflow, and a "Project rules from accepted ADRs" list built from the ADRs, always including the branch and autonomy rules;
   - `CLAUDE.md` and `GEMINI.md`, both importing `AGENTS.md`;
   - `.claude/settings.json` and the reminder hook (ADR-0005);
   - `docs/adr/template.md`;
   - `README.md`: the development rule and the ADR index;
   - `.gitignore`: personal agent settings and secrets.

   An existing file is never overwritten, in either mode. New sections are appended, and the JSON and `.gitignore` are merged.
8. **Git:** only the files the run wrote are staged, never everything in the folder.
   - The user said yes to `git init`: `git init -b main` (or the convention's default branch), then the setup commit.
   - A fresh clone: the setup commit on the current branch.
   - The **setup commit** is the one commit allowed directly on the default branch. If the branch model has an integration branch like `dev`, it's created from that commit. No remote is added and nothing is pushed.
   - **No commit** when git has no user name or email (the files are staged; the agent doesn't set an identity and doesn't create `dev`), or when the user chose the parent repository (the files are left for the user to commit).
   - Git older than 2.28 at this point: no `git init` and no commit.
   - The user said no, or git isn't installed: git is left alone.
9. **Hand-off:** what was created, how the workflow continues, and how the reminder behaves, including its quiet first day. If nothing was committed, why, and the commands to finish (also when git was declined). In a parent repository, that Claude Code loads `.claude/settings.json` only from the folder it's started in, so the reminder runs when it's started in this folder. If the skill's own install files are in the folder, that they weren't committed and can be removed (`npx skills remove project-initializr`) or committed to pin the skill for the team.

### Rules inside the flow

- **Which grill skill:** `grill-me` always, for the idea and for every later change. `grill-with-docs` runs only when the user asks for it, and the project's ADR rules win over its "sparingly" and one-paragraph ADR rules. Its `CONTEXT.md` glossary is welcome.
- **ADR model:** every change gets an ADR from the full template (Status, Date, Grilled, Context, Decision, Alternatives considered, Consequences, Deferred). **One ADR per area, updated in place:** the replaced choice moves to *Alternatives considered*, and version control, when the project has it, keeps the old text. The README holds the index.
- **Alternatives are recorded as they happened.** Where the user accepted a recommended set, the ADR says so and lists the alternatives that were offered. Rejected alternatives are never invented.
- **Language:** normal technical language, explained when the user asks. Users learn along the way.
- **Questions:** one at a time, with lettered options and a recommendation.
  - Open questions are allowed only for what only the user knows: the idea, the name, and the reasons behind existing code.
  - Small related choices that share one recommendation come as an accept-or-change set. Real trade-offs never do.
  - Depth follows the project's size.
- **Everything in an ADR was asked in the grill.** There is no list of details for the agent to fill in. What the user leaves open goes under *Deferred*.
  - **Mechanical** items, which follow directly from an approved answer or have exactly one sensible answer, are just written. Anything with two reasonable answers, however small, is a choice and goes into a set.
  - *Consequences* and *Deferred* add no new choices: *Deferred* lists only what came up and was left open.
  - The autonomy rule the user picks applies after setup; during setup the agent always asks.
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
- **"Details I'll fill in" in the approval summary:** the second version, replaced on 2026-12-03. The line between a product decision and a detail was unclear, so agents still decided things users care about, and a long list in a summary gets skimmed. Everything is now asked in the grill, and the summary only recaps.
- **Asking each convention as its own question:** rejected. Three or four more questions for choices most users accept as recommended.
- **One convention set without naming the alternatives:** rejected. The user wouldn't see what they're turning down, and ADR-0001 would have nothing true to record.
- **The agent decides gaps itself and records them, as the generated projects' default:** the first default, replaced on 2026-12-03. Users only found those decisions later, in the ADRs. It's still offered as the alternative, and this repository keeps it for itself (ADR-0001).
- **Deciding items found while writing the ADRs after approval:** rejected. The agent never decides on its own during setup.
- **Setting a missing git user name or email for the user, or asking for one:** rejected by the owner. The setup simply isn't committed.
- **A `git init` fallback for git older than 2.28** (`git init` plus `git symbolic-ref HEAD refs/heads/main`): rejected by the owner. The user is told to update git instead.
- **Always a separate repository, or always the parent, for a folder inside another repository:** rejected. It's the user's project, so they choose.
- **Treating a fresh clone with only a README or LICENSE as an existing project:** rejected. There's no design in it to adopt.
- **Name `init-project`:** rejected, because it's easy to confuse with Claude Code's built-in `/init`. **`adr-init`** was rejected as harder to find when looking for "start a project".

### Refinements from the end-to-end runs (2026-12-02)

Four simulated runs (a Go API, a Python CLI with no git, a Next.js app, and an existing Node service) passed every file check, and their reviews found gaps that the steps above now close:
- The ADRs are written **before** the process files that summarize them.
- The approval summary includes the smaller details, because agents otherwise invented product decisions after approval. (Replaced on 2026-12-03: everything is asked in the grill.)
- The project name is asked for, because six templates needed it and no step asked.
- Naming has a **single home** in `0002`, as the grill decided. It was also listed in `0001`.
- The bootstrap commit and the `dev` branch are specified.
- Preflight runs from the project folder.
- Existing files are never overwritten in **either** mode.
- Questions may be bundled and scaled to the project.
- "Product area" is defined.
- The `0001` template says that its process sections were accepted at setup rather than grilled point by point, and its wording no longer assumes git.

A regression run on the revised skill passed. It found five more gaps, now closed:
- **Product decisions vs details.** The approval summary's "details" must not hide product decisions (anything users experience or only the user knows); those are asked in the grill. (Replaced on 2026-12-03 by asking everything in the grill.)
- **Bundling.** Low-lock-in tooling and the conventions plus `git init` may be bundled; hard-to-reverse choices may not.
- **Preflight** reports where it found each skill, and that's the copy to follow.
- **The summary** names the workflow being adopted.
- **An existing README** gets the project in an `## About` section.

### Refinements from the release re-test (2026-12-03)

The re-test after the first release passed every check, and found these gaps, now closed:
- `SKILL.md` said both "ask each convention" and "bundle the conventions". They're now one accept-or-change set that names the alternatives.
- The ADR-0001 template asked for rejected convention options even when the user accepted the recommended set, so agents invented some. It now records what was offered.
- Items found while writing the ADRs after approval fell under conflicting rules. Drafting before approval catches most of them; the rest are asked once, as a list.
- The coverage list didn't ask for each area's rules (who, lifecycle, failures, conflicts).
- The ADR-0001 template's *Consequences* described the reminder wrongly for feature branches, and assumed git.
- Git edge cases had no defined behavior: no user name or email, git older than 2.28, a folder inside another repository, a fresh clone, no git at all.
- Installing without `-g` left the skill's own files in the folder being set up (ADR-0002).

### Refinements from the fix-batch runs (2026-12-03)

Seven simulated runs on the fixed skill (a Go API, a Python CLI without git, a Next.js app on a machine with no git name or email, an adoption, a standup bot, a folder inside a monorepo, and a fresh clone holding the skill's install files) all followed the `grill-me` file preflight printed, and every result passed the checker (the no-identity run failing only the deliberate "not committed" check). Their reviews led to these clarifications:
- "Note for later" at setup has no stopgap; the stopgap belongs to gaps found during a build. Three runs had read it both ways.
- What counts as **mechanical** is defined, and *Consequences* and *Deferred* may not introduce new choices. Several runs had written unasked details into them.
- The recap says what will happen in git, so a fresh clone's commit is approved, not just performed.
- The conventions set comes after the git checks; in a parent repository the branch item becomes the parent's rules. Naming's alternatives are recorded only in ADR-0002.
- Implementation branches are named `implementation/<short-kebab-name>`, and choosing another branch model brings a follow-up set (names, merging, agent commits, pushes and pull requests).
- The coverage list adds "who may see what", installation or deployment and CI, and lets a prompt that doesn't apply be skipped with a note.
- Without a git identity, the files are staged; ADR-0001's *Version control* line is corrected if step 8 differs from it; a declined `git init` gets finishing commands in the hand-off.
- A README that already starts with the project's name and a description gets no `## About` section.
- In a subfolder of another repository, only the folder's own contents decide the mode, and the hand-off says where to start Claude Code.

## Consequences

- One command ends with a grilled design and real ADRs. The first code change after init is covered by them.
- A full grill takes a while, and asking everything in it makes it longer: the fix-batch runs asked 15 to 22 questions for small projects. The skill trades speed for decisions that are recorded with their reasons, and sets keep the standard answers quick.
- Generated projects ask the user about gaps during the build instead of having the agent decide them, so builds pause more often.

## Deferred

- Pointer files for Windsurf. Third-party sources say it reads `AGENTS.md`; its official docs weren't checked. Add one if it turns out not to.
