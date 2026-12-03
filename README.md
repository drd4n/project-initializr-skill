# project-initializr

An agent skill that starts a project, or adopts an existing repository, with a **grill-me → ADR → code** workflow, for any language, framework or coding agent.

1. **Grill the idea.** Your agent interviews you one question at a time, each with a recommended answer, until every branch of the design is resolved. Stack and folder-structure choices are researched online, with their trade-offs and sources.
2. **Record every decision as an ADR**, with the alternatives rejected and what was deferred: one ADR per area, indexed in the README.
3. **Keep the rule after init.** `AGENTS.md` tells every agent the workflow, and in Claude Code an edit reminder warns (it never blocks) when code is changed while no ADR is in progress.

## Install

```bash
npx skills add drd4n/project-initializr-skill -g
```

This installs it once for your user account, so it works in every folder. The [`skills` CLI](https://www.npmjs.com/package/skills) links the skill into every coding agent it detects: Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, Amp, OpenCode, Cline and more. A line like `✗ PromptScript does not support global skill installation` is harmless: that one agent is skipped, the others are installed.

To pin the skill inside one repository for your team instead, run the same command without `-g` in that repository. It then lives in `.agents/skills/` there; the skill knows its own files and never commits them for you.

## Use

In an empty folder, or in an existing repository:

```text
/project-initializr I want to build …
```

Or ask your agent to "start a new project with project-initializr".

What happens:

0. **Preflight.** If [`grill-me` and `grill-with-docs`](https://github.com/mattpocock/skills) aren't installed on your machine, they're installed at user level from a pinned, tested commit, with telemetry off. If that fails, the agent stops and tells you how to install them.
1. **Your idea.** A sentence is enough to start.
2. **Idea grill.** Problem, users, project name, scope, product areas and their rules (who may do what, what happens when someone leaves or data is deleted, what users see when something fails, conflicts), constraints and quality bar, one question at a time. Standard answers come as sets you accept or change. Stack choices are researched as they come up. A stack you name yourself is checked against your idea, not taken for granted. You also accept or change the naming, branch and agent-autonomy conventions, and whether to run `git init`, as one set.
3. **Structure phase.** Folder and architecture structure options for your stack, researched and grilled.
4. **Approval.** The agent drafts every ADR first, asks anything the drafts still need, then recaps every decision. Nothing is written until you approve, and anything new that comes up while writing is put to you as "grill now, or note for later?".
5. **ADRs first, then the process files**, documents only. The skill doesn't scaffold code, and existing files are never overwritten. With `git init` (or in a fresh clone), the files go into one first commit, and a `dev` branch is created if your branch model has one. Nothing is pushed. If git has no user name or email, or the folder is inside another repository, the files are left for you to commit.

```text
AGENTS.md                         the workflow + "Project rules from accepted ADRs"
CLAUDE.md, GEMINI.md              import AGENTS.md for Claude Code and Gemini CLI
.claude/settings.json             registers the edit reminder
.claude/hooks/adr-reminder.sh     warns, never blocks
docs/adr/template.md
docs/adr/0001-development-process.md
docs/adr/0002-technical-foundation.md
docs/adr/0003-…                   one per product area
README.md                         development rule + ADR index
.gitignore                        personal agent settings and secrets
```

In an **existing repository**, the skill adds sections to your files instead of overwriting them, writes only ADR-0001 and ADR-0002 describing the project as it is, and commits them on a new branch (for example `implementation/adopt-adr-workflow`) for you to review and merge. Nothing is pushed. Other areas get their ADR the first time they change.

## After init: every change

1. Read the README and the ADRs.
2. `/grill-me` on the change.
3. Update that area's ADR (the replaced choice moves to *Alternatives considered*), or write a new ADR for a new area.
4. Then code.

### The edit reminder (Claude Code)

When a file outside `docs/` is edited and no ADR is in progress, the agent is reminded on every such edit and you see a warning once per session. It never blocks and never changes your permission prompts.

An ADR counts as in progress when a file in `docs/adr/` is:
- uncommitted;
- committed on the current branch since it left its base branch;
- committed but not pushed.

On integration branches (`main`, `master`, `dev`, `develop`), only uncommitted and unpushed ADRs count.

Two fallbacks use a 24-hour window: with no remote at all, an ADR committed in the last 24 hours counts; outside git, an ADR modified in the last 24 hours counts.

Start your agent with `ADR_REMINDER=off` to silence it for a session. Other agents get the rule through `AGENTS.md`.

## Requirements

- An agent that supports skills (or can read a `SKILL.md`).
- `bash` and `git` for the scripts and the reminder: Linux, macOS, or Git Bash on Windows.
- Node.js (`npx`) only to install the grill skills automatically.

## Development

This repository follows its own workflow: see [`AGENTS.md`](AGENTS.md) and the ADRs below.

```bash
bash tests/run.sh
```

| ADR | Decision |
|---|---|
| [0001](docs/adr/0001-development-process.md) | Development process: grill-me → ADR → code, branches, autonomy after explicit approval |
| [0002](docs/adr/0002-technical-foundation.md) | Technical foundation: a `skills` CLI package, agent-neutral Markdown, plain bash scripts and tests, MIT |
| [0003](docs/adr/0003-init-flow.md) | What one run does: preflight → idea grill with research → structure phase → drafted ADRs and approval → ADRs → process files → git |
| [0004](docs/adr/0004-preflight.md) | Preflight: install grill-me and grill-with-docs per machine from a pinned commit, never into projects |
| [0005](docs/adr/0005-edit-reminder.md) | The edit reminder: warn, never block; when an ADR counts as in progress |
| [0006](docs/adr/0006-existing-repositories.md) | Existing repositories: light adoption, nothing overwritten, committed on a new branch for review |

## Credits

The grill skills are by [Matt Pocock](https://github.com/mattpocock/skills) (MIT). This skill installs them; it doesn't copy them.

## License

[MIT](LICENSE)
