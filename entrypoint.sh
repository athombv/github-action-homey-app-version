#!/bin/sh
set -eu

cd "${GITHUB_WORKSPACE:-/github/workspace}"

# yargs strips outer quotes from --changelog=value. Only dash-prefixed text needs that form.
case ${2:-} in
  -*) set -- "$1" "--changelog=$2" ;;
  *)  set -- "$1" --changelog "${2:-}" ;;
esac

result=$(homey app version "$@" --json) || {
  status=$?
  printf '%s\n' "$result" >&2
  exit "$status"
}

version=$(printf '%s\n' "$result" | jq -ers '
  select(length == 1) | .[0].version | strings
  | select(test("\\A[^[:space:]]+\\z"))
') || {
  echo "Expected a version from homey app version --json" >&2
  exit 1
}

printf 'version=%s\n' "$version" >> "$GITHUB_OUTPUT"
