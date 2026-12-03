#!/usr/bin/env bash
# adr-reminder: a Claude Code PreToolUse hook that WARNS (never blocks) when a
# file outside docs/ is edited while no ADR is in progress.
#
# Rule (see docs/adr/0001-development-process.md): grill-me -> ADR -> code.
#
# Output: JSON on stdout for Claude Code. The agent is reminded on every such
# edit (additionalContext); the user sees the warning once per session
# (systemMessage). It never returns a permission decision, so the normal
# permission flow is unchanged. It always exits 0.
#
# Silence it for a session: start the agent with ADR_REMINDER=off.
# Plain bash + git, no jq, so it runs anywhere Claude Code runs bash
# (Linux, macOS, Git Bash on Windows).

[ "${ADR_REMINDER:-}" = "off" ] && exit 0

input="$(cat)"

# Prints the first string value of a top-level-looking JSON field, unescaped.
json_string_field() {
  printf '%s' "$input" \
    | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" \
    | head -n 1 \
    | sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"(.*)\"$/\\1/" \
    | sed -E 's/\\\\/\\/g; s/\\"/"/g; s/\\\//\//g'
}

# Escapes a string for use inside a JSON string literal.
json_escape() {
  printf '%s' "$1" | sed -E 's/\\/\\\\/g; s/"/\\"/g; s/\t/\\t/g'
}

edited_path="$(json_string_field file_path)"
[ -z "$edited_path" ] && edited_path="$(json_string_field notebook_path)"
[ -z "$edited_path" ] && exit 0

session_id="$(json_string_field session_id)"

project_root="${CLAUDE_PROJECT_DIR:-$(json_string_field cwd)}"
[ -z "$project_root" ] && project_root="$(pwd)"

# Normalize Windows separators so the prefix check below works in Git Bash.
edited_path="${edited_path//\\//}"
project_root="${project_root//\\//}"
project_root="${project_root%/}"

case "$edited_path" in
  "$project_root"/*) relative_path="${edited_path#"$project_root"/}" ;;
  /* | [A-Za-z]:/*)  exit 0 ;;   # outside the project: not our concern
  *)                 relative_path="$edited_path" ;;
esac

# Writing docs, including the ADR itself, never needs a reminder.
case "$relative_path" in
  docs/*) exit 0 ;;
esac

adr_file_pattern='docs/adr/[0-9]{4}-[^/]*\.md$'

# True if an ADR changed in a commit reachable from HEAD but not from $1.
adr_changed_since() {
  git -C "$project_root" log --name-only --format= "$1..HEAD" -- docs/adr 2>/dev/null \
    | grep -qE "$adr_file_pattern"
}

# Branches that collect finished work. On these, an ADR committed earlier
# doesn't mean the current edit is covered, so only uncommitted and unpushed
# ADRs count there.
integration_branches="dev develop main master"

is_integration_branch() {
  case " $integration_branches " in *" $1 "*) return 0 ;; esac
  return 1
}

# Prints the merge base between HEAD and the nearest of the given
# references: the one with the fewest commits from the merge base to HEAD.
nearest_merge_base() {
  local reference merge_base count best_base="" best_count=""
  for reference in "$@"; do
    git -C "$project_root" rev-parse -q --verify "$reference" >/dev/null 2>&1 || continue
    merge_base="$(git -C "$project_root" merge-base HEAD "$reference" 2>/dev/null)" || continue
    [ -n "$merge_base" ] || continue
    count="$(git -C "$project_root" rev-list --count "$merge_base..HEAD" 2>/dev/null)" || continue
    if [ -z "$best_count" ] || [ "$count" -lt "$best_count" ]; then
      best_base="$merge_base"; best_count="$count"
    fi
  done
  printf '%s' "$best_base"
}

# What adr_in_progress checked, for the reminder text.
checked="none uncommitted, on this branch, or not yet pushed"

adr_in_progress() {
  if ! git -C "$project_root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    # Not a git repository: an ADR modified in the last 24 hours counts.
    checked="none modified in the last 24 hours"
    find "$project_root/docs/adr" -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-*.md' -mmin -1440 2>/dev/null \
      | grep -q .
    return
  fi

  # 1. Uncommitted (staged, unstaged or untracked) ADR changes.
  git -C "$project_root" status --porcelain --untracked-files=all -- docs/adr 2>/dev/null \
    | grep -qE "$adr_file_pattern" && return 0

  git -C "$project_root" rev-parse -q --verify HEAD >/dev/null || return 1

  local current_branch name base candidates=() remote_candidates=()
  current_branch="$(git -C "$project_root" symbolic-ref -q --short HEAD 2>/dev/null)"
  for name in $integration_branches; do
    [ "$name" = "$current_branch" ] || candidates+=("refs/heads/$name")
    candidates+=("refs/remotes/origin/$name")
    remote_candidates+=("refs/remotes/origin/$name")
  done

  # 2. Committed on this branch since it left its base branch (the nearest
  #    integration branch). Not checked on integration branches themselves.
  if [ -n "$current_branch" ] && ! is_integration_branch "$current_branch"; then
    base="$(nearest_merge_base "${candidates[@]}")"
    if [ -n "$base" ] && adr_changed_since "$base"; then
      return 0
    fi
  fi

  # 3. Committed but not pushed yet.
  if git -C "$project_root" rev-parse -q --verify '@{upstream}' >/dev/null 2>&1; then
    adr_changed_since '@{upstream}' && return 0
  elif [ -n "$(git -C "$project_root" remote 2>/dev/null)" ]; then
    base="$(nearest_merge_base "${remote_candidates[@]}")"
    [ -n "$base" ] && adr_changed_since "$base" && return 0
  else
    # No remote at all, so nothing has been pushed. Count ADR commits from
    # the last 24 hours, so a repository that never gets a remote is not
    # silenced forever by its first ADR.
    git -C "$project_root" log --since='24 hours ago' --name-only --format= HEAD -- docs/adr 2>/dev/null \
      | grep -qE "$adr_file_pattern" && return 0
  fi

  return 1
}

adr_in_progress && exit 0

escaped_path="$(json_escape "$relative_path")"

agent_message="ADR reminder (docs/adr/0001-development-process.md): you are editing ${escaped_path}, but no ADR is in progress (${checked}). This project's rule is grill-me with the user, then write or update the area's ADR in docs/adr/, then code. If this change was already grilled and its ADR is written, carry on. Otherwise stop, tell the user, and run /grill-me first. This edit was not blocked."

user_message="ADR reminder: ${escaped_path} was edited with no ADR in progress (grill-me -> ADR -> code). Shown once per session; start the agent with ADR_REMINDER=off to silence it."

show_user_message=1
if [ -n "$session_id" ]; then
  marker_directory="${TMPDIR:-/tmp}/adr-reminder"
  marker_file="$marker_directory/$(printf '%s' "$session_id" | tr -c 'A-Za-z0-9_-' '_')"
  if [ -e "$marker_file" ]; then
    show_user_message=0
  else
    mkdir -p "$marker_directory" 2>/dev/null && : > "$marker_file" 2>/dev/null
  fi
fi

if [ "$show_user_message" = "1" ]; then
  printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"%s"}}\n' \
    "$user_message" "$agent_message"
else
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"%s"}}\n' \
    "$agent_message"
fi
exit 0
