#!/bin/sh
set -eu

cd "$(dirname "$0")"
workspace=$(mktemp -d)
trap 'rm -rf "$workspace"' EXIT
export GITHUB_WORKSPACE="$workspace" GITHUB_OUTPUT="$workspace/output"
export PATH="$workspace:$PATH"

cat > "$workspace/homey" <<'STUB'
#!/bin/sh
set -eu
test "$#" = 6
test "$1 $2 $3" = "app version patch"
test "$4" = "--changelog"
test "$5" = "Fix app startup"
test "$6" = "--json"
printf '%s\n' "$RESULT"
exit "${EXIT_CODE:-0}"
STUB
chmod +x "$workspace/homey"

run_action() {
  sh entrypoint.sh patch "Fix app startup"
}

export RESULT='{"id":"com.test.app","version":"1.0.1"}'
expected='version=1.0.1'

run_action
test "$(cat "$GITHUB_OUTPUT")" = "$expected"

echo '{"id":"stale","version":"1.0.0"}' > "$workspace/app.json"
: > "$GITHUB_OUTPUT"
run_action
test "$(cat "$GITHUB_OUTPUT")" = "$expected"

: > "$GITHUB_OUTPUT"
export EXIT_CODE=42
status=0
run_action 2>/dev/null || status=$?
test "$status" = 42
test ! -s "$GITHUB_OUTPUT"

unset EXIT_CODE
for RESULT in '' '{}' 'invalid' '{"version":null}' '{"version":""}' '{"version":"1.0.1\nextra=value"}' "$RESULT $RESULT"; do
  if run_action 2>/dev/null; then
    echo "Expected invalid output to fail" >&2
    exit 1
  fi
  test ! -s "$GITHUB_OUTPUT"
done
