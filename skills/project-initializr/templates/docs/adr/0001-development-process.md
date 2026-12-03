# ADR-0001: Development process and conventions

- **Status:** Accepted
- **Date:** {{DATE}}
- **Grilled:** yes (`/grill-me` session on {{DATE}})

## Context

{{PROJECT_NAME}} is built by people and AI coding agents. Decisions made in a chat get lost, and small unreviewed shortcuts add up. The rules have to travel with the repository, so every agent and every clone gets them.{{ For an existing codebase: one more sentence saying the workflow was adopted on it on DATE; otherwise nothing.}}

Sections 1 and 2 are the workflow this project took on through the project-initializr skill: the user approved them as a whole with the setup recap, rather than grilling each point. Section 3 was grilled.

## Decision

### 1. Grill-me, then ADR, then code

1. Every feature, fix, refactor, or other change starts with a `grill-me` session with the user: one question at a time, each with a recommended answer, until every branch is resolved.
2. The outcome is recorded in `docs/adr/NNNN-kebab-title.md` from `docs/adr/template.md`, and listed in the README's ADR index.
3. Only then is code, or anything outside `docs/`, changed.
4. **One ADR per area.** A change to an existing area updates that area's ADR: the new decision replaces the old one, and the replaced choice moves to *Alternatives considered*. A new area gets a new ADR with the next number. Version control, when the project has it, keeps every earlier version; without it, the entry in *Alternatives considered* is the only record of the replaced choice.
5. `grill-me` and `grill-with-docs` are installed per machine (pinned to `mattpocock/skills@e3b90b5`), not copied into this repository. `grill-with-docs` runs only when the user asks for it, and this project's ADR rules win over its own.

### 2. How it's enforced

- **Instruction files**, committed: `AGENTS.md` holds the workflow and is read by most agents (Codex, Cursor, Copilot, Cline, Amp, OpenCode, Zed, …). `CLAUDE.md` and `GEMINI.md` import it for Claude Code and Gemini CLI.
- **ADR reminder for Claude Code:** `.claude/hooks/adr-reminder.sh`, a `PreToolUse` hook on `Edit|Write|MultiEdit|NotebookEdit`, registered in `.claude/settings.json`. It **warns and never blocks**. When a file outside `docs/` is edited and no ADR is in progress, the agent is reminded on every such edit and the user sees a warning once per session. An ADR is in progress when a file in `docs/adr/` is uncommitted, committed on the current branch since it left its base branch, or committed but not pushed. On integration branches (`main`, `master`, `dev`, `develop`), only uncommitted and unpushed ADRs count. With no remote at all, an ADR committed in the last 24 hours counts; outside git, an ADR modified in the last 24 hours counts. Starting the agent with `ADR_REMINDER=off` silences it for a session.
- `.gitignore` keeps personal agent settings and secrets out of version control.

### 3. Conventions

- **Branches:** {{BRANCH_DECISION}}
- **Agent autonomy:** {{AUTONOMY_DECISION}}
- **Version control:** {{GIT_DECISION: what step 8 does, for example "git, initialized at setup with a first commit on main", "git, cloned from its remote; the setup was committed on main and not pushed", "git, initialized at setup; not committed yet because git had no user name or email", "part of the parent repository <name>; its branch rules apply, and the setup files were left for the user to commit", "an existing git repository; the adoption was committed on <branch> for review", or "not under git yet; the branch convention applies once it is"}}
- **Naming** is a technical convention, recorded in ADR-0002.

## Alternatives considered

These were weighed when the project-initializr workflow was designed:

- **Block edits until an ADR exists:** rejected in favor of warnings. A hard block gets worked around, while a warning keeps the agent and the user aware without stopping legitimate small fixes.
- **Reminder hooks for every agent (Codex, Cursor, Copilot, Gemini CLI, …):** rejected. Their hook systems are built to approve or deny, not to warn, and each has its own changing format. `AGENTS.md` carries the rule for them.
- **Immutable ADRs with "superseded by" chains:** rejected. Readers would have to follow several ADRs to learn the current design.
- **Copying `grill-me` into the repository:** rejected. It's installed per machine instead.

Offered for this project:

{{CONVENTIONS_OFFERED: one bullet per branch, autonomy or git item of the conventions set (naming is recorded in ADR-0002). An accepted item: what was recommended and the alternative offered, for example "**Branches:** recommended model accepted; trunk-based (only main plus short-lived branches) offered, not chosen." A changed item: what was recommended, what the user chose instead, and their reason in their own words. A declined `git init`: "offered, declined", with their reason. Never invent a reason.}}

## Consequences

- Each change starts slower, but every decision is recorded with its reasons, so there are fewer reversals.
- An ADR covers edits only while it counts as in progress: uncommitted; on a feature branch, for as long as work continues on that branch; on an integration branch, until it's pushed; with no remote, for a day after it's committed; without git, for a day after it was last edited. After that, the next change needs a new or updated ADR.
- Right after setup, the reminder stays quiet while the setup ADRs count as in progress: until they're committed, then until they're pushed (with no remote, for about a day; without git, for a day after they're written; after an adoption, while the adoption branch is unmerged). That window is for building what was just grilled.
- Limits: the reminder checks that some ADR is in progress, not that a grill happened or that the ADR covers the edited file; it doesn't see edits made through shell commands; agents other than Claude Code only get the written rules; Claude Code applies project hooks only after the user trusts the project.

## Deferred

- A CI check that fails a pull request without an ADR change, plus branch protection. Revisit if the workflow gets skipped.
- Reminder hooks for agents other than Claude Code. Revisit if their hook systems support warnings that don't block.
