#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
launcher="$repo_root/bin/omarchy-ai-launcher"
test_root=$(mktemp -d "${TMPDIR:-/tmp}/omarchy-ai-launcher-test.XXXXXX")
trap 'rm -rf -- "$test_root"' EXIT

project_dir="$test_root/project with spaces"
mkdir -p -- "$project_dir"

cat >"$test_root/menu" <<'EOF'
#!/usr/bin/env bash
case "$1" in
  "Launch mode") printf '%s\n' "${TEST_LAUNCH_MODE:?}" ;;
  "Choose CLI agent") printf '%s\n' "${TEST_CLI_NAME:-Codex}" ;;
  "Choose desktop AI") printf '%s\n' "${TEST_DESKTOP_NAME:-Claude}" ;;
esac
EOF

cat >"$test_root/agent" <<'EOF'
#!/usr/bin/env bash
printf 'pwd=%s\n' "$PWD" >"${TEST_RESULT:?}"
printf 'args=' >>"$TEST_RESULT"
printf '%q ' "$@" >>"$TEST_RESULT"
printf '\n' >>"$TEST_RESULT"
EOF

cat >"$test_root/gio" <<'EOF'
#!/usr/bin/env bash
printf 'pwd=%s\n' "$PWD" >"${TEST_RESULT:?}"
printf 'args=' >>"$TEST_RESULT"
printf '%q ' "$@" >>"$TEST_RESULT"
printf '\n' >>"$TEST_RESULT"
EOF

chmod 0755 "$test_root/menu" "$test_root/agent" "$test_root/gio"

TEST_LAUNCH_MODE="CLI agent" \
TEST_RESULT="$test_root/cli-result" \
OMARCHY_MENU_SELECT_BIN="$test_root/menu" \
OMARCHY_AGENT_BIN="$test_root/agent" \
"$launcher" "$project_dir"

grep -Fqx "pwd=$project_dir" "$test_root/cli-result"
grep -Fq -- '--agent codex' "$test_root/cli-result"
grep -Fq -- '--app-id=org.omarchy.codex' "$test_root/cli-result"

TEST_LAUNCH_MODE="Desktop app" \
TEST_RESULT="$test_root/desktop-result" \
OMARCHY_MENU_SELECT_BIN="$test_root/menu" \
GIO_BIN="$test_root/gio" \
"$launcher" "$project_dir"

grep -Fqx "pwd=$project_dir" "$test_root/desktop-result"
grep -Fq -- 'launch' "$test_root/desktop-result"
grep -Fq -- 'com.anthropic.Claude.desktop' "$test_root/desktop-result"

printf '%s\n' 'launcher smoke test: PASS'
