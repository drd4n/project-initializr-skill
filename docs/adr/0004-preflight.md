# ADR-0004: Preflight, installing grill-me and grill-with-docs

- **Status:** Accepted
- **Date:** 2026-12-03
- **Grilled:** yes (`/grill-me` sessions on 2026-12-01 and 2026-12-03)

## Context

The workflow depends on the `grill-me` skill, and the user may also want `grill-with-docs`. Both come from `mattpocock/skills` (MIT). They're prompts that an agent with shell access follows, so the version matters.

Research (2026-12-02):

- `skills add` has no version flag, but it accepts a GitHub tree URL at a commit. `npx skills@1.9.1 add https://github.com/mattpocock/skills/tree/<commit> -g -s grill-me -s grill-with-docs -y` reported "Source: … @ <commit>" and wrote `ref` and `commit` into `~/.agents/.skill-lock.json`.
- At commit `e3b90b5` (2026-05-28), both skills are self-contained: the full interview text, and for `grill-with-docs` also `ADR-FORMAT.md` and `CONTEXT-FORMAT.md`. Their folder hashes match a known-good install that this workflow was used with.
- Later upstream commits (from 2026-08-15) turned both into stubs that delegate to other skills ("Call the Skill tool with "grilling"") and set `disable-model-invocation: true`, so an agent can't invoke them by itself.
- The CLI sends install telemetry unless `DISABLE_TELEMETRY` or `DO_NOT_TRACK` is set (CLI README).
- The CLI can exit non-zero when one agent target fails ("PromptScript does not support global skill installation") even though the main install worked.

## Decision

- The skills are **installed per machine, at user level, and never copied into a project.**
- The agent first tells the user in one line that missing skills may be installed for their account from a pinned version, then runs `scripts/preflight.sh` **from the project folder**. The script also counts the project's own `.agents/skills` and `.claude/skills`, so the working directory matters.
- `scripts/preflight.sh` checks the known skill folders (`~/.agents/skills`, `~/.claude/skills`, `$CODEX_HOME` or `~/.codex/skills`, `~/.cursor/skills`, `~/.gemini/skills`, `~/.copilot/skills`, `~/.config/opencode/skills`, and the project's own `.agents/skills` and `.claude/skills`). **A skill that's already installed is left alone**, whatever its version, because the user may have customized it.
- A missing skill is installed from the **pinned commit `e3b90b5238f38cdea5996e16861dcae28ef52eda`** with the **pinned CLI `skills@1.9.1`**, at user level (`-g`), into the agents the CLI detects (no `-a`), with telemetry off (`DISABLE_TELEMETRY=1 DO_NOT_TRACK=1`).
- The CLI's exit code isn't trusted. Preflight checks the files again afterwards.
- If anything is still missing (no Node.js, no network, or a failed install), preflight exits 1 and prints the manual install command. The agent shows it to the user and **stops until they confirm**.
- Preflight prints where it found each skill. **During setup, the agent reads the `grill-me` `SKILL.md` at that path and follows it itself.** It never invokes `grill-me` by name through its skill tool, because the agent, not preflight, would then choose which copy loads: a user's own edited copy in another folder, or a copy belonging to another repository the agent has open. If the file only delegates to another skill, the agent reads and follows that skill the same way.
- Moving to a newer commit is a deliberate change to this repository, made with its own grill and an update to this ADR.

## Alternatives considered

- **Always install the latest version:** rejected. A third-party repository would silently change how every new project is grilled, and today's latest version can't be invoked by an agent.
- **Bundling copies in this repository:** rejected. It means maintaining a fork.
- **Embedding `grill-me` in each project**, as the original project did: rejected by the owner.
- **Replacing a different installed version:** rejected. Users keep their own copy.
- **Invoking `grill-me` by name when the agent can:** the first version, replaced on 2026-12-03. `SKILL.md` said both "follow the copy preflight reported" and "invoke it", and an invoked skill can be a different file from the one preflight checked.
- **Invoking by name, then telling the user if a different file loaded:** rejected. It adds a question to every such setup.

## Consequences

- New machines get exactly the tested prompts. Upstream improvements arrive only when this repository moves the pin.
- Preflight needs Node.js (`npx`) and network access to install. Without them, the user installs by hand.
- Every agent follows the same `grill-me` text during setup, the one preflight checked. A user's own edited copy is followed only if it's the one preflight found first. Later changes in a generated project invoke `grill-me` normally (`AGENTS.md`).

## Deferred

- Moving the pin to a newer upstream commit. Revisit if upstream restores self-contained, agent-invocable versions, and adapt `SKILL.md` if needed.
