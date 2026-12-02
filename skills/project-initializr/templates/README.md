# {{PROJECT_NAME}}

{{PROJECT_DESCRIPTION}}

## Development rule: grill-me and an ADR for every change

Every feature, fix, refactor, or other change to this project requires, in order:

1. **A grilling session** with the [`grill-me`](https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda/skills/productivity/grill-me) skill. The plan is stress-tested one question at a time before any code is written.
2. **An ADR** in [`docs/adr/`](docs/adr/) recording the outcome: the decision, the alternatives rejected, and what was deferred. Use [`docs/adr/template.md`](docs/adr/template.md).

There is one ADR per area: a change to an existing area updates that area's ADR (the replaced choice moves to *Alternatives considered*), and a new area gets a new ADR. Agents find the full workflow in [`AGENTS.md`](AGENTS.md). See [ADR-0001](docs/adr/0001-development-process.md).

## Architecture decisions

| ADR | Decision |
|---|---|
| [0001](docs/adr/0001-development-process.md) | Development process: grill-me → ADR → code, and the project's conventions |
| [0002](docs/adr/0002-technical-foundation.md) | {{TECHNICAL_FOUNDATION_SUMMARY}} |
{{AREA_ADR_ROWS}}
