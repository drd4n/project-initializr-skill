#!/usr/bin/env bash
# Checks the files project-initializr wrote into a project.
# Usage: bash tests/check-generated-project.sh <project directory> [--adoption]
#
# Used for the end-to-end runs (ADR-0002): run the skill in a throwaway folder,
# then point this at it. With --adoption, it also checks that the files that
# existed at HEAD kept their original lines and that nothing was committed.

set -u

project="${1:?usage: check-generated-project.sh <project directory> [--adoption]}"
mode="${2:-new}"
repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
templates="$repository_root/skills/project-initializr/templates"

passed=0
failed=0
pass() { passed=$((passed + 1)); printf '  ok    %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf '  FAIL  %s\n        %s\n' "$1" "$2"; }
check() { if eval "$2"; then pass "$1"; else fail "$1" "${3:-check failed: $2}"; fi; }

cd "$project" || exit 1
echo "checking $project ($mode)"

# --- files exist --------------------------------------------------------------
for file in AGENTS.md CLAUDE.md GEMINI.md README.md .gitignore .claude/settings.json \
            .claude/hooks/adr-reminder.sh docs/adr/template.md \
            docs/adr/0001-development-process.md docs/adr/0002-technical-foundation.md; do
  check "$file exists" "[ -f '$file' ]"
done

# --- no placeholders left -------------------------------------------------------
leftover="$(grep -ln '{{' AGENTS.md CLAUDE.md GEMINI.md README.md docs/adr/*.md 2>/dev/null)"
check "no {{placeholders}} left" "[ -z \"\$leftover\" ]" "placeholders in: $leftover"

# --- instruction files ----------------------------------------------------------
check "AGENTS.md has the workflow" "grep -q 'grill-me → ADR → code' AGENTS.md"
rules="$(sed -n '/^## Project rules from accepted ADRs/,$p' AGENTS.md | grep -E '^- .*ADR-[0-9]{4}' | wc -l | tr -d ' ')"
check "AGENTS.md lists project rules with ADR numbers" "[ \"$rules\" -ge 1 ]" "found $rules rule lines"
check "CLAUDE.md imports AGENTS.md" "grep -q '^@AGENTS.md' CLAUDE.md"
check "GEMINI.md imports AGENTS.md" "grep -q '^@./AGENTS.md' GEMINI.md"

# --- reminder hook ---------------------------------------------------------------
check "hook is the template, byte for byte" "cmp -s .claude/hooks/adr-reminder.sh '$templates/claude/hooks/adr-reminder.sh'"
check "hook is executable" "[ -x .claude/hooks/adr-reminder.sh ]"
if command -v node >/dev/null 2>&1; then
  check "settings.json is valid JSON" "node -e 'JSON.parse(require(\"fs\").readFileSync(\".claude/settings.json\",\"utf8\"))' 2>/dev/null"
fi
check "settings.json registers the hook" "grep -q 'adr-reminder.sh' .claude/settings.json && grep -q 'PreToolUse' .claude/settings.json"
check "ADR template is the template" "cmp -s docs/adr/template.md '$templates/docs/adr/template.md'"
check ".gitignore keeps personal settings and secrets out" "grep -qx '.claude/settings.local.json' .gitignore && grep -qx '.env' .gitignore"

# --- ADRs ------------------------------------------------------------------------
adr_count=0
for adr in docs/adr/[0-9][0-9][0-9][0-9]-*.md; do
  adr_count=$((adr_count + 1))
  missing=""
  grep -q '^- \*\*Status:\*\* Accepted' "$adr" || missing="$missing Status"
  grep -qE '^- \*\*Date:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}' "$adr" || missing="$missing Date"
  grep -q '^- \*\*Grilled:\*\* yes' "$adr" || missing="$missing Grilled"
  for section in Context Decision 'Alternatives considered' Consequences Deferred; do
    grep -q "^## $section" "$adr" || missing="$missing [$section]"
  done
  check "$adr follows the template" "[ -z '$missing' ]" "missing:$missing"
  check "$adr is in the README index" "grep -q '$adr' README.md"
done
for number in $(sed -n '/^## Project rules from accepted ADRs/,$p' AGENTS.md | grep -oE 'ADR-[0-9]{4}' | sort -u | cut -d- -f2); do
  check "AGENTS.md rule ADR-$number exists" "ls docs/adr/$number-*.md >/dev/null 2>&1"
done

# --- mode-specific -----------------------------------------------------------------
if [ "$mode" = "--adoption" ]; then
  check "adoption writes exactly two ADRs" "[ $adr_count -eq 2 ]" "found $adr_count"
  for file in $(git ls-tree --name-only -r HEAD); do
    original_lines_missing="$(git show "HEAD:$file" | grep -v '^[[:space:]]*$' | while IFS= read -r line; do grep -qxF -- "$line" "$file" || printf '%s\n' "$line"; done)"
    check "$file keeps its original lines" "[ -z \"\$original_lines_missing\" ]" "lost: $original_lines_missing"
  done
  check "nothing was committed" "[ -z \"\$(git ls-tree -r --name-only HEAD -- docs/adr/0001-development-process.md)\" ] && [ -n \"\$(git status --porcelain)\" ]" "ADR-0001 is in HEAD, or nothing is uncommitted"
else
  unexpected="$(find . -path ./.git -prune -o -type f -print | sed 's|^\./||' \
    | grep -vE '^(AGENTS\.md|CLAUDE\.md|GEMINI\.md|README\.md|\.gitignore|\.claude/.*|docs/.*)$')"
  check "no code was scaffolded" "[ -z \"\$unexpected\" ]" "unexpected files: $unexpected"
  if [ -d .git ]; then
    check "git: init committed, nothing left uncommitted" "[ \"\$(git rev-list --count HEAD 2>/dev/null)\" -ge 1 ] && [ -z \"\$(git status --porcelain)\" ]" "$(git status --short | head -5)"
    check "git: no remote" "[ -z \"\$(git remote)\" ]"
  fi
fi

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" = "0" ]
