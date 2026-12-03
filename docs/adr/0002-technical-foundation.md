# ADR-0002: Technical foundation

- **Status:** Accepted
- **Date:** 2026-12-03
- **Grilled:** yes (`/grill-me` sessions on 2026-12-01 and 2026-12-03)

## Context

The audience is anyone at any company, using any coding agent and any language. The skill has to install with one command, run in agents other than Claude Code, and have no runtime dependencies beyond what a developer machine already has.

Research (2026-12-01): the `skills` CLI v1.9.1 (`npx skills add --help`) installs a skill folder into `~/.agents/skills/` and links it into each detected agent (Claude Code, Codex, Cursor, Gemini CLI, Copilot, Amp, OpenCode, Cline, …). The supporting files of an installed skill are copied along with `SKILL.md`.

## Decision

### Distribution

- The skill is installed with the `skills` CLI at user level: `npx skills add <owner>/project-initializr-skill -g`. It runs once per project, so it belongs to the user's machine, not to a project. Its name is **`project-initializr`**, so users type `/project-initializr`.
- The README also documents the project-level install (the same command without `-g`) for teams that want the skill pinned in a repository, and says that the CLI's `✗ PromptScript does not support global skill installation` line is harmless.
- The skill recognizes its own install files (`.agents/skills/project-initializr/`, `.claude/skills/project-initializr`, `skills-lock.json`): it ignores them when picking the mode, never commits them, and mentions them in the hand-off (ADR-0003).
- The repository layout:

```text
skills/project-initializr/
  SKILL.md                     the instructions any agent follows
  scripts/preflight.sh         installs grill-me and grill-with-docs if missing (ADR-0004)
  templates/                   everything copied into a project (ADR-0003, ADR-0005)
    AGENTS.md  CLAUDE.md  GEMINI.md  README.md  gitignore
    claude/settings.json  claude/hooks/adr-reminder.sh
    docs/adr/template.md  docs/adr/0001-development-process.md  docs/adr/0002-technical-foundation.md
docs/adr/                      this repository's decisions
tests/                         plain bash tests
AGENTS.md  CLAUDE.md  GEMINI.md  .claude/   this repository's own workflow (ADR-0001)
```

- Templates for dotfiles are stored without the dot (`gitignore`, `claude/`), and `SKILL.md` maps them to their destinations. Then no installer can skip them as hidden files.

### Languages and portability

- `SKILL.md` and the templates are Markdown. `SKILL.md` is **agent-neutral**: questions are asked in plain text, and no step depends on one agent's tools.
- Scripts are **plain bash and git, with no `jq`** and nothing else to install. Claude Code runs hooks through bash on Linux and macOS and through Git Bash on Windows. Where bash isn't available, `SKILL.md` gives the manual steps.
- Licensed **MIT**.

### Testing approach

- `tests/adr-reminder.test.sh` runs the reminder hook against throwaway git repositories, one test per detection case in ADR-0005, plus output validity and the byte-identical copy check.
- `tests/preflight.test.sh` runs preflight with a fake `HOME` and a stub `npx`, so nothing is installed on the machine.
- `tests/run.sh` runs both.
- `tests/check-generated-project.sh <folder> [--adoption [base branch]]` validates what the skill wrote into a project: every file present, no placeholders or `[OPEN: …]` markers left, the hook byte-identical and executable, every ADR on the template and in the README index, `AGENTS.md` rules pointing at real ADRs, no code scaffolded, the skill's own install files not committed, and the git state (nothing left uncommitted, nothing pushed). With `--adoption`, it checks instead that pre-existing lines were kept and that the run made one commit, holding only its own files, on a new branch off the base branch (default `main`), which is left untouched.
- Before a release: end-to-end runs of the whole skill in throwaway folders with a simulated user in Claude Code: three new projects on different stacks, one adoption of an existing repository, a folder inside a parent repository, and a fresh clone with only a README. Plus one run in a second agent (cursor-agent), an install from GitHub with `-g` into a throwaway home folder, and a real Claude Code session in a generated project to confirm that the hook's output is accepted. Every throwaway folder, marker file and test install is deleted afterwards.

## Alternatives considered

- **A Claude Code plugin:** rejected. It reaches Claude Code only.
- **Both a `skills` CLI layout and a Claude Code plugin marketplace:** rejected. It means two install paths to keep in sync.
- **The hook as a compiled or Node program:** rejected. It would need a runtime on every machine just to print a warning.
- **`bats` for tests:** rejected. It's one more thing to install, and plain bash is enough.
- **Dotfile names inside `templates/`:** rejected, because an installer could skip hidden files.
- **A project-level install (no `-g`) as the README's main command:** the first version, replaced on 2026-12-03. Users run it in the folder they're about to set up, which then isn't empty: the skill could pick the wrong mode, commit its own files, and fail the checker.
- **README with `-g` but no handling in the skill:** rejected. Anyone who installs without `-g` would still hit those problems.

## Consequences

- One install command reaches every agent the `skills` CLI supports.
- Windows users without Git Bash get no reminder hook. The workflow still holds through `AGENTS.md`.
- A simulated user tests the flow and the files, not how a grill feels to a real person.

## Deferred

- Automated end-to-end runs in CI. They need agent credentials and cost tokens per run.
