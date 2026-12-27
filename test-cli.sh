#!/bin/sh
# Run with the Homey CLI installed in the Action image.
set -eu

cd "$(dirname "$0")"
workspace=$(mktemp -d)
trap 'rm -rf "$workspace"' EXIT
export GITHUB_WORKSPACE="$workspace" GITHUB_OUTPUT="$workspace/output"

echo '{"id":"com.test.app","version":"1.0.0","name":{"en":"Test"},"compatibility":">=13.0.0"}' > "$workspace/app.json"

for changelog in '"Fix A" and "Fix B"' '- Fix A
- Fix B' '--example'; do
  : > "$GITHUB_OUTPUT"
  sh entrypoint.sh patch "$changelog"

  version=$(sed -n 's/^version=//p' "$GITHUB_OUTPUT")
  jq -e --arg version "$version" --arg text "$changelog" \
    '.[$version].en == $text' "$workspace/.homeychangelog.json" >/dev/null
done

: > "$GITHUB_OUTPUT"
sh entrypoint.sh patch
test "$(cat "$GITHUB_OUTPUT")" = 'version=1.0.4'
jq -e 'has("1.0.4") | not' "$workspace/.homeychangelog.json" >/dev/null
