#!/usr/bin/env bash
# Checks the files project-initializr wrote into a project.
# Usage: bash tests/check-generated-project.sh <project directory> [--adoption [base branch]]
#
# Used for the end-to-end runs (ADR-0002): run the skill in a throwaway folder,
# then point this at it. With --adoption, it checks that the files that existed
# on the base branch (default main) kept their original lines, and that the run
# made one commit holding only its own files, on a new branch off the base.

set -u

project="${1:?usage: check-generated-project.sh <project directory> [--adoption [base branch]]}"
mode="${2:-new}"
base_branch="${3:-main}"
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
open_markers="$(grep -ln '\[OPEN:' AGENTS.md README.md docs/adr/*.md 2>/dev/null)"
check "no [OPEN: …] markers left" "[ -z \"\$open_markers\" ]" "markers in: $open_markers"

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

# --- the skill's own install files (installed without -g) ----------------------------
install_files='^(\.agents/skills/project-initializr/.*|\.claude/skills/project-initializr(/.*)?|skills-lock\.json)$'
skill_files='^(AGENTS\.md|CLAUDE\.md|GEMINI\.md|README\.md|\.gitignore|\.claude/settings\.json|\.claude/hooks/adr-reminder\.sh|docs/.*)$'
if [ -d .git ]; then
  committed_install_files="$(git ls-files | grep -E "$install_files")"
  check "the skill's install files are not committed" "[ -z \"\$committed_install_files\" ]" "committed: $committed_install_files"
fi

# --- mode-specific -----------------------------------------------------------------
if [ "$mode" = "--adoption" ]; then
  check "adoption writes exactly two ADRs" "[ $adr_count -eq 2 ]" "found $adr_count"
  for file in $(git ls-tree --name-only -r "$base_branch"); do
    original_lines_missing="$(git show "$base_branch:$file" | grep -v '^[[:space:]]*$' | while IFS= read -r line; do grep -qxF -- "$line" "$file" || printf '%s\n' "$line"; done)"
    check "$file keeps its original lines" "[ -z \"\$original_lines_missing\" ]" "lost: $original_lines_missing"
  done
  current_branch="$(git symbolic-ref -q --short HEAD)"
  check "adoption: on a new branch, not $base_branch" "[ -n '$current_branch' ] && [ '$current_branch' != '$base_branch' ]" "current branch: $current_branch"
  check "adoption: one commit on top of $base_branch" "[ \"\$(git rev-list --count '$base_branch'..HEAD)\" = 1 ]" "$(git log --oneline "$base_branch"..HEAD | head -5)"
  foreign="$(git diff --name-only "$base_branch" HEAD | grep -vE "$skill_files")"
  check "adoption: the commit holds only the skill's files" "[ -z \"\$foreign\" ]" "also committed: $foreign"
  check "adoption: ADR-0001 is committed on the branch" "[ -n \"\$(git ls-tree -r --name-only HEAD -- docs/adr/0001-development-process.md)\" ]"
  check "adoption: $base_branch is untouched" "[ -z \"\$(git ls-tree -r --name-only '$base_branch' -- docs/adr/0001-development-process.md)\" ]" "ADR-0001 is on $base_branch"
  left_over="$(git status --porcelain | sed 's/^...//' | grep -E "$skill_files")"
  check "adoption: none of the skill's files left uncommitted" "[ -z \"\$left_over\" ]" "uncommitted: $left_over"
  check "adoption: nothing pushed" "[ -z \"\$(git branch -r --contains HEAD 2>/dev/null)\" ]"
else
  # Files that were there before the setup commit (a fresh clone's README or
  # LICENSE) aren't the skill's doing.
  preexisting=""
  if [ -d .git ] && git rev-parse -q --verify HEAD~1 >/dev/null 2>&1; then
    preexisting="$(git ls-tree -r --name-only HEAD~1)"
  fi
  unexpected="$(find . -path ./.git -prune -o \( -type f -o -type l \) -print | sed 's|^\./||' \
    | grep -vE "$skill_files" | grep -vE "$install_files" \
    | while IFS= read -r file; do printf '%s\n' "$preexisting" | grep -qxF -- "$file" || printf '%s\n' "$file"; done)"
  check "no code was scaffolded" "[ -z \"\$unexpected\" ]" "unexpected files: $unexpected"
  if [ -d .git ]; then
    uncommitted="$(git status --porcelain --untracked-files=all | sed 's/^...//' | grep -vE "$install_files")"
    commit_count="$(git rev-list --count HEAD 2>/dev/null || echo 0)"
    check "git: setup committed, nothing left uncommitted" "[ \"$commit_count\" -ge 1 ] && [ -z \"\$uncommitted\" ]" "commits: $commit_count; uncommitted: $uncommitted"
    check "git: setup commit not pushed" "[ -z \"\$(git branch -r --contains HEAD 2>/dev/null)\" ]"
  fi
fi

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" = "0" ]
