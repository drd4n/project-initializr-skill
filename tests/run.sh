#!/usr/bin/env bash
# Runs every test in this directory. Exit 0 only if all pass.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
status=0
for test_file in *.test.sh; do
  bash "$test_file" || status=1
  echo
done
[ "$status" = 0 ] && echo "All tests passed." || echo "Some tests failed."
exit "$status"
