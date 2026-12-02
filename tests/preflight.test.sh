#!/usr/bin/env bash
# Tests for skills/project-initializr/scripts/preflight.sh, with a fake HOME and
# a stub `npx`, so nothing is installed on this machine.
# Run: bash tests/preflight.test.sh

set -u

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
preflight="$repository_root/skills/project-initializr/scripts/preflight.sh"

work_directory="$(mktemp -d "${TMPDIR:-/tmp}/preflight-test.XXXXXX")"
trap 'rm -rf "$work_directory"' EXIT

passed=0
failed=0
pass() { passed=$((passed + 1)); printf '  ok    %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf '  FAIL  %s\n        %s\n' "$1" "$2"; }

# A stub npx: records its arguments and environment, then acts per STUB_MODE.
stub_directory="$work_directory/bin"
mkdir -p "$stub_directory"
cat > "$stub_directory/npx" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" > "$HOME/npx-arguments"
printf 'DISABLE_TELEMETRY=%s DO_NOT_TRACK=%s\n' "${DISABLE_TELEMETRY:-}" "${DO_NOT_TRACK:-}" > "$HOME/npx-environment"
install_skill() { mkdir -p "$HOME/.agents/skills/$1"; printf -- '---\nname: %s\n---\n' "$1" > "$HOME/.agents/skills/$1/SKILL.md"; }
skills=()
while [ $# -gt 0 ]; do
  [ "$1" = "-s" ] && { skills+=("$2"); shift; }
  shift
done
case "${STUB_MODE:-install}" in
  install) for skill in "${skills[@]}"; do install_skill "$skill"; done; exit 1 ;;  # exit 1 like a partial agent failure
  partial) install_skill "${skills[0]}"; exit 0 ;;
  nothing) exit 1 ;;
esac
STUB
chmod +x "$stub_directory/npx"

new_home() {
  local directory="$work_directory/home-$1"
  mkdir -p "$directory"
  printf '%s' "$directory"
}

add_skill() {  # add_skill <home> <relative skills directory> <name>
  mkdir -p "$1/$2/$3"
  printf -- '---\nname: %s\n---\n' "$3" > "$1/$2/$3/SKILL.md"
}

# run_preflight <home> <path> [stub mode]; sets $exit_code and $output
run_preflight() {
  output="$(cd "$1" && HOME="$1" PATH="$2" STUB_MODE="${3:-install}" "$BASH" "$preflight" 2>&1)"
  exit_code=$?
}

echo "preflight"

home="$(new_home both-present)"
add_skill "$home" .agents/skills grill-me
add_skill "$home" .agents/skills grill-with-docs
run_preflight "$home" "$stub_directory:/usr/bin:/bin"
if [ "$exit_code" = 0 ] && [ ! -e "$home/npx-arguments" ]; then pass "both installed: exit 0 without calling npx"; else fail "both installed: exit 0 without calling npx" "exit $exit_code; $output"; fi

home="$(new_home claude-only)"
add_skill "$home" .claude/skills grill-me
add_skill "$home" .claude/skills grill-with-docs
run_preflight "$home" "$stub_directory:/usr/bin:/bin"
if [ "$exit_code" = 0 ] && [ ! -e "$home/npx-arguments" ]; then pass "installed for Claude Code only: left alone"; else fail "installed for Claude Code only: left alone" "exit $exit_code; $output"; fi

home="$(new_home none)"
run_preflight "$home" "$stub_directory:/usr/bin:/bin" install
arguments="$(cat "$home/npx-arguments" 2>/dev/null)"
environment="$(cat "$home/npx-environment" 2>/dev/null)"
if [ "$exit_code" = 0 ]; then pass "nothing installed: installs and exits 0 even if the CLI exits 1"; else fail "nothing installed: installs and exits 0 even if the CLI exits 1" "exit $exit_code; $output"; fi
case "$arguments" in
  *"skills@1.9.1 add https://github.com/mattpocock/skills/tree/e3b90b5238f38cdea5996e16861dcae28ef52eda -g -s grill-me -s grill-with-docs -y"*)
    pass "installs the pinned commit, user level, both skills" ;;
  *) fail "installs the pinned commit, user level, both skills" "arguments: $arguments" ;;
esac
if [ "$environment" = "DISABLE_TELEMETRY=1 DO_NOT_TRACK=1" ]; then pass "telemetry is off for the install"; else fail "telemetry is off for the install" "$environment"; fi

home="$(new_home one-missing)"
add_skill "$home" .agents/skills grill-me
run_preflight "$home" "$stub_directory:/usr/bin:/bin" install
arguments="$(cat "$home/npx-arguments" 2>/dev/null)"
case "$arguments" in
  *"-s grill-with-docs -y"*) case "$arguments" in *"-s grill-me "*) fail "one missing: installs only that one" "$arguments" ;; *) pass "one missing: installs only that one" ;; esac ;;
  *) fail "one missing: installs only that one" "arguments: $arguments" ;;
esac

home="$(new_home partial)"
run_preflight "$home" "$stub_directory:/usr/bin:/bin" partial
case "$exit_code:$output" in
  1:*"still missing"*"grill-with-docs"*"npx skills@1.9.1 add"*) pass "install leaves one missing: exit 1 with manual instructions" ;;
  *) fail "install leaves one missing: exit 1 with manual instructions" "exit $exit_code; $output" ;;
esac

home="$(new_home failed)"
run_preflight "$home" "$stub_directory:/usr/bin:/bin" nothing
if [ "$exit_code" = 1 ]; then pass "install fails: exit 1"; else fail "install fails: exit 1" "exit $exit_code; $output"; fi

home="$(new_home no-node)"
run_preflight "$home" "$work_directory/empty-path"
case "$exit_code:$output" in
  1:*"npx (Node.js) is not available"*) pass "no npx: exit 1 and explains" ;;
  *) fail "no npx: exit 1 and explains" "exit $exit_code; $output" ;;
esac

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" = "0" ]
