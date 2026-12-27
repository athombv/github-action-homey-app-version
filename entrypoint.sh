#!/bin/sh
set -eu

cd "${GITHUB_WORKSPACE:-/github/workspace}"

result=$(homey app version "$1" --changelog="${2:-}" --json) || {
  status=$?
  printf '%s\n' "$result" >&2
  exit "$status"
}

version=$(printf '%s\n' "$result" | jq -ers '
  select(length == 1) | .[0].version
  | strings | select(test("\\A[0-9]+\\.[0-9]+\\.[0-9]+[0-9A-Za-z.+-]*\\z"))
') || {
  echo "Expected a version from homey app version --json" >&2
  exit 1
}

printf 'version=%s\n' "$version" >> "$GITHUB_OUTPUT"
