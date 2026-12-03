# ADR-0005: Keeping the workflow after init, the edit reminder

- **Status:** Accepted
- **Date:** 2026-12-03
- **Grilled:** yes (`/grill-me` sessions on 2026-12-01 and 2026-12-03)

## Context

After init, every change should still go through grill → ADR → code, for any agent and any person. The original project blocked Claude Code edits outside `docs/` until an ADR had uncommitted changes. That raised three problems:

- Other agents got no signal at all.
- Committing the ADR before the code made later edits look uncovered, so the ADR had to stay uncommitted for a whole build.
- A block invites workarounds.

Research (2026-12-01 and 2026-12-02):

- Most agents have their own hook systems (Codex, Cursor, Gemini CLI, GitHub Copilot, Windsurf, Cline), each in its own format. GitHub describes `preToolUse` as approve or deny, with no "allow with a message", and warns: "Do not assume that the same events, input, or output work unchanged across surfaces" (https://docs.github.com/en/copilot/concepts/agents/hooks).
- Claude Code: a `PreToolUse` hook that exits 0 without a `permissionDecision` leaves the normal permission flow unchanged. `hookSpecificOutput.additionalContext` is added to Claude's context, and `systemMessage` is a warning shown to the user. `permissionDecision: "allow"` would skip the permission prompt (https://code.claude.com/docs/en/hooks).

## Decision

### Warn, never block

- **Every agent:** `AGENTS.md` carries the workflow.
- **Claude Code:** `.claude/hooks/adr-reminder.sh`, a `PreToolUse` hook on `Edit|Write|MultiEdit|NotebookEdit`. It always exits 0 and **never returns a `permissionDecision`**.
- Edits under `docs/` and files outside the project never trigger it.

### When an ADR counts as in progress

A file `docs/adr/NNNN-*.md` (`template.md` doesn't count) changed in any of these ways:

1. **Uncommitted:** staged, unstaged or untracked.
2. **Committed on this branch since it left its base branch.** The base is the nearest **integration branch** (`dev`, `develop`, `main`, `master`, local or on `origin`): the one whose merge base with HEAD has the fewest commits up to HEAD. This rule is skipped on integration branches themselves.
3. **Committed but not pushed:** commits after `@{upstream}`. With no upstream, commits after the nearest `origin` integration branch. **With no remote at all, ADR commits from the last 24 hours.**
4. **Outside git:** an ADR modified in the last 24 hours.

The same rules hold in a repository with no commits yet (only uncommitted ADRs can count) and in a project folder inside a larger repository (the paths are read relative to the project folder, and the branches are the parent repository's). `tests/adr-reminder.test.sh` covers both.

Rule 2 was refined after the end-to-end regression run. It first measured from the default branch (`main`). Under the recommended `main` ← `dev` ← `implementation/*` model, any ADR merged into `dev` then counted as in progress on `dev` and on every implementation branch until the owner merged `dev` into `main`, which could silence the reminder for weeks. Measuring from the nearest integration branch, and not applying rule 2 on integration branches, fixes it. `tests/adr-reminder.test.sh` has the cases, and they fail against the old rule.

The last rule in case 3 is a build-time refinement. The grill said "with no upstream, every local commit counts as not pushed". Applied literally, a repository that never gets a remote would be silenced forever by its first ADR. The 24-hour window keeps the intent: the first code after init is covered, and the reminder comes back later.

### Who sees it, and how often

- **The agent:** `additionalContext` on every edit until an ADR is in progress. It names the file, states the rule, and tells the agent to stop and tell the user unless the change was already grilled and recorded. Repeating it means it survives context compaction.
- **The user:** `systemMessage` **once per session**, tracked by a marker file named after the hook's `session_id` in `${TMPDIR:-/tmp}/adr-reminder/`.
- **Off switch:** starting the agent with `ADR_REMINDER=off` silences it for that session.

## Alternatives considered

- **Blocking edits**, as the original project did: rejected by the owner, who wants warnings, not a fence.
- **A git `pre-push` or `pre-commit` hook (blocking or warning):** rejected. Each clone has to switch it on, and it was more than the owner wanted.
- **A CI check with branch protection:** rejected for now (deferred).
- **Native reminder hooks for every agent:** rejected. Hook systems are built to approve or deny, not to warn, and each format differs and changes.
- **Asking the user to confirm each edit (`ask`):** rejected. It's a soft fence, and noisy.
- **Detection by uncommitted ADRs only:** rejected. It warned falsely once the ADR was committed, and forced keeping ADRs uncommitted during a build.
- **Detection by time only:** rejected. It ignores branches and pushes.
- **Measuring rule 2 from the default branch:** the first version. Replaced because it treated everything merged into `dev` as in progress until the owner's next merge into `main`.
- **Warning both the agent and the user on every edit:** chosen at first, then replaced. The user sees it once per session instead.
- **Once per session for both:** rejected. The agent can lose a single reminder to context compaction.
- **Also watching shell commands:** considered after the 2026-12-03 re-test showed an agent writing a file through a shell command on its own, and left out by the owner. The limit stays, and `AGENTS.md` still carries the rule for those edits.

## Consequences

- No one is ever stopped. Claude Code users are reminded at the moment of editing.
- Limits:
  - The hook checks that *some* ADR is in progress, not that a grill happened or that the ADR covers the edited file.
  - It doesn't see edits made through shell commands. This happens in practice: in the 2026-12-03 re-test, an agent wrote a file with `printf … >` without being asked to, and no reminder appeared.
  - Agents other than Claude Code only get `AGENTS.md`.
  - Claude Code applies project hooks only after the user trusts the project.
- In a project folder inside a larger repository, Claude Code loads `.claude/settings.json` only from the folder it's started in. The reminder runs when Claude Code is started in the project folder, not at the parent's root, and the hand-off says so.
- Windows needs Git Bash for the hook to run. Without it, the hook fails quietly and never blocks.
- **A quiet first day.** Right after setup, the reminder stays quiet until the setup ADRs are pushed: with no remote, for about a day; without git, for a day after they're written. The end-to-end runs confirmed it. It's intended, since that window is for building what was just grilled, and the hand-off and the generated ADR-0001 tell the user.
- The reminder text names what it checked: in git, "none uncommitted, on this branch, or not yet pushed"; outside git, "none modified in the last 24 hours". The first version said "on this branch", and then used the git wording outside git too, which was wrong there.
- If setup or adoption left the ADRs uncommitted, the reminder stays quiet until they're committed. On an adoption branch, the adoption ADRs count as in progress until the branch is merged.

## Deferred

- A CI check that fails a pull request without an ADR change.
- Reminder hooks for other agents, if their hook systems gain warnings that don't block.
