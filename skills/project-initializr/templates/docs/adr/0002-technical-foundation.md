# ADR-0002: Technical foundation

- **Status:** Accepted
- **Date:** {{DATE}}
- **Grilled:** yes (`/grill-me` session on {{DATE}})

## Context

{{What the project must do that shapes the technical choices: users, scale, constraints (budget, hosting, compliance), the team's skills, and anything the user fixed up front.}}

**Research:** {{One line per researched choice: the sources (link and date read). Mark any recommendation made without web access "not web-verified (model knowledge as of <cutoff>)".}}

## Decision

### Stack

| Concern | Choice | Why |
|---|---|---|
| Language | {{…}} | {{…}} |
| Framework | {{…}} | {{…}} |
| {{Datastore, messaging, hosting, …}} | {{…}} | {{…}} |

{{If the user named the stack: "Chosen by the user; grilled against the idea on DATE." Then the fit findings, and whether anything changed.}}

### Architecture

{{The architecture style and its main parts, and how they talk to each other.}}

### Project structure

```text
{{The agreed folder tree.}}
```

- **Dependency rules:** {{which layer or module may import which}}
- **Shared helpers:** {{where they live and what they may depend on}}
- **File naming:** {{the agreed pattern}}

### Naming conventions

{{The agreed naming rules for code, files, and data, with any named exceptions.}}

### Testing approach

{{Test types, where tests live, what must pass before a change is done.}}

## Alternatives considered

{{One bullet per rejected option, with why: stacks, architecture styles, and structures that were weighed.}}

## Consequences

{{What becomes easier, what becomes harder, and the rules that follow.}}

## Deferred

{{What was explicitly left out, and what would trigger revisiting it.}}
