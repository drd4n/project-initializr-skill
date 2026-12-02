#!/usr/bin/env bash
# preflight: make sure the grill-me and grill-with-docs skills are installed
# on this machine (user level). They are never copied into a project.
#
# - A skill that is already installed anywhere we know of is left alone,
#   even if it is a different version: the user may have customized it.
# - A missing skill is installed from a pinned, tested commit of
#   mattpocock/skills with the `skills` CLI, telemetry off.
#
# Exit 0: both skills are available.
# Exit 1: something is still missing; stderr says how to install it by hand.

set -u

pinned_commit="e3b90b5238f38cdea5996e16861dcae28ef52eda"
source_url="https://github.com/mattpocock/skills/tree/$pinned_commit"
cli_package="skills@1.9.1"
required_skills=(grill-me grill-with-docs)

home_directory="${HOME:-}"

# Prints the folder of an installed skill and returns 0, or returns 1.
skill_location() {
  local name="$1" directory
  for directory in \
    "$home_directory/.agents/skills" \
    "$home_directory/.claude/skills" \
    "${CODEX_HOME:-$home_directory/.codex}/skills" \
    "$home_directory/.cursor/skills" \
    "$home_directory/.gemini/skills" \
    "$home_directory/.copilot/skills" \
    "$home_directory/.config/opencode/skills" \
    "./.agents/skills" \
    "./.claude/skills"; do
    if [ -f "$directory/$name/SKILL.md" ]; then
      printf '%s' "$directory/$name"; return 0
    fi
  done
  return 1
}

skill_is_installed() { skill_location "$1" >/dev/null; }

report_locations() {
  local name
  for name in "${required_skills[@]}"; do
    echo "preflight: $name: $(skill_location "$name")/SKILL.md"
  done
}

missing_skills() {
  local name
  for name in "${required_skills[@]}"; do
    skill_is_installed "$name" || printf '%s\n' "$name"
  done
}

manual_instructions() {
  {
    printf '\nInstall them yourself, then tell the agent to continue:\n\n'
    printf '  npx %s add %s -g -s grill-me -s grill-with-docs\n\n' "$cli_package" "$source_url"
    printf 'Or copy skills/productivity/grill-me and skills/engineering/grill-with-docs\n'
    printf 'from that commit of https://github.com/mattpocock/skills into your agent'"'"'s skills folder.\n'
  } >&2
}

missing="$(missing_skills)"
if [ -z "$missing" ]; then
  echo "preflight: grill-me and grill-with-docs are installed."
  report_locations
  exit 0
fi

echo "preflight: missing: ${missing//$'\n'/ }"

if ! command -v npx >/dev/null 2>&1; then
  echo "preflight: cannot install automatically: npx (Node.js) is not available." >&2
  manual_instructions
  exit 1
fi

skill_arguments=()
while IFS= read -r name; do
  [ -n "$name" ] && skill_arguments+=(-s "$name")
done <<< "$missing"

echo "preflight: installing from $source_url (user level, telemetry off)..."
# The CLI can report failures for agents that don't support user-level
# installs even when the main install worked, so its exit code is not
# trusted; the files are checked again below instead.
DISABLE_TELEMETRY=1 DO_NOT_TRACK=1 \
  npx -y "$cli_package" add "$source_url" -g "${skill_arguments[@]}" -y </dev/null

missing="$(missing_skills)"
if [ -z "$missing" ]; then
  echo "preflight: grill-me and grill-with-docs are installed."
  report_locations
  exit 0
fi

echo "preflight: still missing after the install: ${missing//$'\n'/ }" >&2
manual_instructions
exit 1
