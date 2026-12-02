# ADR-0002: Technical foundation

- **Status:** Accepted
- **Date:** {{DATE}}
- **Grilled:** yes (`/grill-me` session on {{DATE}})

## Context

{{What the project must do that shapes the technical choices: users, scale, constraints (budget, hosting, compliance), the team's skills, and anything the user fixed up front.}}

**Research:** {{One line per researched choice with its sources (link and date read, or the command run on this machine). Mark a recommendation made without web access "not web-verified (model knowledge as of <cutoff>)". For an adopted codebase with no research, write "none; adopted as-is".}}

## Decision

### Stack

| Concern | Choice | Why |
|---|---|---|
| Language | {{…}} | {{…}} |
| Framework or main libraries | {{…, or "none"}} | {{…}} |
| {{Datastore, hosting, … (one row per concern; remove this row if there are none)}} | {{…}} | {{…}} |

{{How the stack was chosen: researched and recommended, or named by the user and grilled against the idea on DATE (with what the fit check found and what changed), or adopted as-is from the existing code.}}

### Architecture

{{The architecture style and its main parts, and how they talk to each other.}}

### Project structure

```text
{{The agreed folder tree.}}
```

- **Dependency rules:** {{which layer or module may import which}}
- **Shared helpers:** {{where they live and what they may depend on}}

### Naming conventions

{{The agreed naming rules for identifiers, files and folders, and data, with the named exceptions. This section is the only place naming is decided.}}

### Configuration and deployment

{{How the project is configured (environment variables, files) and where and how it runs, unless deployment has its own area ADR. Remove this section if it doesn't apply yet.}}

### Quality: testing and observability

{{Test types, where tests live, what must pass before a change is done, and how the running project is observed (logs, errors, metrics) if that was decided.}}

## Alternatives considered

{{One bullet per rejected option, with why: stacks, architecture styles, structures and naming rules that were weighed. For an adopted codebase where nothing was weighed: "none weighed; adopted as-is".}}

## Consequences

{{What becomes easier, what becomes harder, and the rules that follow.}}

## Deferred

{{What was explicitly left out, and what would trigger revisiting it.}}
