#!/usr/bin/env bash
# Tests for skills/project-initializr/templates/claude/hooks/adr-reminder.sh.
# Plain bash + git. Run: bash tests/adr-reminder.test.sh

set -u

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
hook="$repository_root/skills/project-initializr/templates/claude/hooks/adr-reminder.sh"

work_directory="$(mktemp -d "${TMPDIR:-/tmp}/adr-reminder-test.XXXXXX")"
marker_parent="$work_directory/tmp"
mkdir -p "$marker_parent"
trap 'rm -rf "$work_directory"' EXIT

passed=0
failed=0

pass() { passed=$((passed + 1)); printf '  ok    %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf '  FAIL  %s\n        %s\n' "$1" "$2"; }

# git with a fixed identity, no signing, main as the default branch.
g() {
  git -C "$1" -c user.name=Test -c user.email=test@example.com \
    -c commit.gpgsign=false -c init.defaultBranch=main "${@:2}"
}

new_project() {
  local directory="$work_directory/$1"
  mkdir -p "$directory/docs/adr" "$directory/src"
  printf '%s' "$directory"
}

new_git_project() {
  local directory
  directory="$(new_project "$1")"
  g "$directory" init -q
  printf 'code\n' > "$directory/src/main.txt"
  g "$directory" add -A
  g "$directory" commit -q -m "initial code"
  printf '%s' "$directory"
}

seconds_ago_as_touch_time() {
  local epoch=$(( $(date +%s) - $1 ))
  date -d "@$epoch" +%Y%m%d%H%M 2>/dev/null || date -r "$epoch" +%Y%m%d%H%M
}

# run_hook <project_root> <edited_path> <session_id> [tool]
# Sets $output and $last_exit_code.
run_hook() {
  local field="file_path"
  [ "${4:-}" = "NotebookEdit" ] && field="notebook_path"
  output="$(printf '{"session_id":"%s","cwd":"%s","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{"%s":"%s","content":"x"}}' \
    "$3" "$1" "${4:-Edit}" "$field" "$2" \
    | CLAUDE_PROJECT_DIR="$1" TMPDIR="$marker_parent" bash "$hook")"
  last_exit_code=$?
}

is_valid_json() {
  if command -v node >/dev/null 2>&1; then
    node -e 'JSON.parse(require("fs").readFileSync(0, "utf8"))' 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import json, sys; json.load(sys.stdin)' 2>/dev/null
  else
    cat >/dev/null; return 0
  fi
}

# expect <name> <silent|agent-and-user|agent-only> <output>
expect() {
  local name="$1" expectation="$2" output="$3"
  if [ "$last_exit_code" != "0" ]; then fail "$name" "exit code $last_exit_code"; return; fi
  case "$output" in *permissionDecision*) fail "$name" "output contains permissionDecision"; return ;; esac
  case "$expectation" in
    silent)
      [ -z "$output" ] && pass "$name" || fail "$name" "expected no output, got: $output" ;;
    agent-and-user | agent-only)
      if ! printf '%s' "$output" | is_valid_json; then fail "$name" "invalid JSON: $output"; return; fi
      case "$output" in *additionalContext*) ;; *) fail "$name" "no additionalContext: $output"; return ;; esac
      if [ "$expectation" = "agent-and-user" ]; then
        case "$output" in *systemMessage*) pass "$name" ;; *) fail "$name" "no systemMessage: $output" ;; esac
      else
        case "$output" in *systemMessage*) fail "$name" "unexpected systemMessage: $output" ;; *) pass "$name" ;; esac
      fi ;;
  esac
}

# expect_text <name> <text> <output>: the output contains the text.
expect_text() {
  case "$3" in
    *"$2"*) pass "$1" ;;
    *) fail "$1" "expected \"$2\" in: $3" ;;
  esac
}

echo "adr-reminder hook"

# --- paths that never warn -------------------------------------------------
project="$(new_project plain)"
run_hook "$project" "$project/docs/notes.md" s1; expect "edit under docs/ is silent" silent "$output"
run_hook "$project" "/somewhere/else/file.txt" s1; expect "file outside the project is silent" silent "$output"
output="$(printf '{"session_id":"s1","tool_input":{}}' | CLAUDE_PROJECT_DIR="$project" TMPDIR="$marker_parent" bash "$hook")"; last_exit_code=$?
expect "input without a file path is silent" silent "$output"
output="$(printf '{"tool_input":{"file_path":"%s/src/a.txt"}}' "$project" | ADR_REMINDER=off CLAUDE_PROJECT_DIR="$project" bash "$hook")"; last_exit_code=$?
expect "ADR_REMINDER=off is silent" silent "$output"

# --- outside git: 24-hour window --------------------------------------------
run_hook "$project" "$project/src/a.txt" nogit-1; expect "no git, no ADR: warns agent and user" agent-and-user "$output"
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
run_hook "$project" "$project/src/a.txt" nogit-2; expect "no git, ADR changed just now: silent" silent "$output"
touch -t "$(seconds_ago_as_touch_time 172800)" "$project/docs/adr/0001-process.md"
run_hook "$project" "$project/src/a.txt" nogit-3; expect "no git, ADR older than 24 hours: warns" agent-and-user "$output"
printf '# not an ADR\n' > "$project/docs/adr/template.md"
run_hook "$project" "$project/src/a.txt" nogit-4; expect "no git, only template.md changed: warns" agent-and-user "$output"
expect_text "no git: the reminder names the 24-hour check" "none modified in the last 24 hours" "$output"
case "$output" in
  *"not yet pushed"*) fail "no git: the reminder doesn't use the git wording" "got: $output" ;;
  *) pass "no git: the reminder doesn't use the git wording" ;;
esac

# --- git: uncommitted -------------------------------------------------------
project="$(new_git_project uncommitted)"
run_hook "$project" "$project/src/main.txt" git-1; expect "git, nothing in progress: warns" agent-and-user "$output"
expect_text "git: the reminder names the git checks" "none uncommitted, on this branch, or not yet pushed" "$output"
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
run_hook "$project" "$project/src/main.txt" git-2; expect "git, untracked ADR: silent" silent "$output"
g "$project" add -A
run_hook "$project" "$project/src/main.txt" git-3; expect "git, staged ADR: silent" silent "$output"

# --- git, no remote: committed ADR counts for 24 hours -----------------------
g "$project" commit -q -m "ADR"
run_hook "$project" "$project/src/main.txt" git-4; expect "no remote, ADR committed just now on main: silent" silent "$output"
project="$(new_project old-commit)"
g "$project" init -q
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
g "$project" add -A
old_date="$(( $(date +%s) - 172800 )) +0000"
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "old ADR"
run_hook "$project" "$project/src/main.txt" git-5; expect "no remote, ADR committed 2 days ago: warns" agent-and-user "$output"

# --- git: committed on a branch since it left the default branch -------------
g "$project" switch -q -c feature
printf '# ADR 2\n' > "$project/docs/adr/0002-feature.md"
g "$project" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "feature ADR"
printf 'code\n' > "$project/src/feature.txt"
g "$project" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "feature code"
run_hook "$project" "$project/src/feature.txt" git-6; expect "feature branch with an ADR commit (even an old one): silent" silent "$output"
g "$project" switch -q main
g "$project" switch -q -c other-feature
run_hook "$project" "$project/src/main.txt" git-7; expect "fresh branch, ADR only in old main history: warns" agent-and-user "$output"

# --- git with a remote: not pushed vs pushed --------------------------------
remote="$work_directory/remote.git"
git init -q --bare "$remote"
project="$(new_git_project pushed)"
g "$project" remote add origin "$remote"
g "$project" push -q -u origin main 2>/dev/null
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
g "$project" add -A
g "$project" commit -q -m "ADR"
run_hook "$project" "$project/src/main.txt" remote-1; expect "remote, ADR committed but not pushed: silent" silent "$output"
g "$project" push -q origin main 2>/dev/null
run_hook "$project" "$project/src/main.txt" remote-2; expect "remote, ADR committed and pushed: warns" agent-and-user "$output"
g "$project" switch -q -c no-upstream
run_hook "$project" "$project/src/main.txt" remote-3; expect "branch without upstream, ADR already pushed on main: warns" agent-and-user "$output"
printf '# ADR 2\n' > "$project/docs/adr/0002-next.md"
g "$project" add -A
g "$project" commit -q -m "ADR 2"
run_hook "$project" "$project/src/main.txt" remote-4; expect "branch without upstream, ADR committed on it: silent" silent "$output"

# --- main <- dev <- implementation/* (integration branches) -------------------
project="$(new_project dev-model)"
g "$project" init -q
printf '# ADR 1\n' > "$project/docs/adr/0001-process.md"
g "$project" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "setup"
g "$project" switch -q -c dev
printf '# ADR 2\n' > "$project/docs/adr/0002-area.md"
g "$project" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "area ADR merged into dev"
run_hook "$project" "$project/src/main.txt" dev-1; expect "on dev, old ADR on dev but not in main: warns" agent-and-user "$output"
g "$project" switch -q -c implementation/next
run_hook "$project" "$project/src/main.txt" dev-2; expect "implementation branch off dev with no ADR of its own: warns" agent-and-user "$output"
printf '# ADR 3\n' > "$project/docs/adr/0003-next.md"
g "$project" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$project" commit -q -m "next ADR"
run_hook "$project" "$project/src/main.txt" dev-3; expect "implementation branch off dev with its own ADR commit: silent" silent "$output"

remote="$work_directory/remote-dev.git"
git init -q --bare "$remote"
project="$(new_git_project dev-remote)"
g "$project" remote add origin "$remote"
g "$project" push -q -u origin main 2>/dev/null
g "$project" switch -q -c dev
g "$project" push -q -u origin dev 2>/dev/null
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
g "$project" add -A
g "$project" commit -q -m "ADR on dev"
run_hook "$project" "$project/src/main.txt" dev-4; expect "on dev with upstream, ADR not pushed: silent" silent "$output"
g "$project" push -q origin dev 2>/dev/null
run_hook "$project" "$project/src/main.txt" dev-5; expect "on dev with upstream, ADR pushed (not yet in main): warns" agent-and-user "$output"
g "$project" switch -q -c implementation/other
run_hook "$project" "$project/src/main.txt" dev-6; expect "implementation branch without upstream, ADR only on origin/dev: warns" agent-and-user "$output"

# --- git init without a first commit (setup couldn't commit) -------------------
project="$(new_project no-commits)"
g "$project" init -q
run_hook "$project" "$project/src/main.txt" unborn-1; expect "no commits yet, no ADR: warns" agent-and-user "$output"
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
run_hook "$project" "$project/src/main.txt" unborn-2; expect "no commits yet, untracked ADR: silent" silent "$output"

# --- a project folder inside a parent repository -------------------------------
parent="$work_directory/parent"
mkdir -p "$parent/docs/adr"
g "$parent" init -q
printf '# parent ADR\n' > "$parent/docs/adr/0001-parent.md"
printf 'parent code\n' > "$parent/parent.txt"
g "$parent" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$parent" commit -q -m "parent"
project="$parent/new-tool"
mkdir -p "$project/docs/adr" "$project/src"
run_hook "$project" "$project/src/main.txt" nested-1; expect "inside a parent repository, no ADR: warns" agent-and-user "$output"
printf '# ADR\n' > "$project/docs/adr/0001-process.md"
run_hook "$project" "$project/src/main.txt" nested-2; expect "inside a parent repository, untracked ADR in the project: silent" silent "$output"
run_hook "$project" "$project/docs/adr/0001-process.md" nested-3; expect "inside a parent repository, editing the project's docs/: silent" silent "$output"
g "$parent" switch -q -c feature/new-tool
g "$parent" add -A
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$parent" commit -q -m "new tool ADR"
run_hook "$project" "$project/src/main.txt" nested-4; expect "inside a parent repository, ADR committed on the parent's feature branch: silent" silent "$output"
g "$parent" switch -q main
g "$parent" merge -q --no-ff -m "merge" feature/new-tool
GIT_AUTHOR_DATE="$old_date" GIT_COMMITTER_DATE="$old_date" g "$parent" commit -q --amend --no-edit
g "$parent" switch -q -c feature/other
run_hook "$project" "$project/src/main.txt" nested-5; expect "inside a parent repository, ADR only in the parent's old history: warns" agent-and-user "$output"
printf '# parent ADR 2\n' > "$parent/docs/adr/0002-parent-only.md"
run_hook "$project" "$project/src/main.txt" nested-6; expect "inside a parent repository, only the parent's own ADR changed: warns" agent-and-user "$output"

# --- once per session for the user, every edit for the agent -----------------
project="$(new_project sessions)"
run_hook "$project" "$project/src/a.txt" session-a; expect "first warning in a session reaches the user" agent-and-user "$output"
run_hook "$project" "$project/src/b.txt" session-a; expect "second warning in the same session: agent only" agent-only "$output"
run_hook "$project" "$project/src/c.txt" session-b; expect "a new session warns the user again" agent-and-user "$output"
run_hook "$project" "$project/notebook.ipynb" session-c NotebookEdit; expect "NotebookEdit notebook_path is checked" agent-and-user "$output"

# --- awkward paths -----------------------------------------------------------
project="$(new_project 'path with spaces')"
run_hook "$project" "$project/src/a \\\"quoted\\\" name.txt" spaces-1; expect "path with spaces and quotes: valid JSON warning" agent-and-user "$output"

# --- the repository's own hook must be the template ----------------------------
if cmp -s "$hook" "$repository_root/.claude/hooks/adr-reminder.sh"; then
  pass "repository .claude/hooks/adr-reminder.sh matches the template"
else
  fail "repository .claude/hooks/adr-reminder.sh matches the template" "files differ; copy the template over it"
fi

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" = "0" ]
