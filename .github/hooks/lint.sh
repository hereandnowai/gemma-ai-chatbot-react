#!/usr/bin/env bash
# Lints the project after Copilot edits a file.
#
# Every invocation is recorded in .github/hooks/hook-runs.log so there is
# durable proof the hook fired, independent of what any UI displays.
# Watch it live with:  npm run hooks:watch
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)" || exit 0

LOG=".github/hooks/hook-runs.log"
started=$(date +%s)
stamp=$(date '+%Y-%m-%d %H:%M:%S')

# The hook receives its payload on stdin. Capture it — students can see exactly
# what the agent sends, and it identifies which tool triggered the run.
payload=$(cat)
tool=$(printf '%s' "$payload" | jq -r '.toolName // .tool_name // "unknown"' 2>/dev/null || echo unknown)
file=$(printf '%s' "$payload" | jq -r '.toolArgs.path // .toolArgs.filePath // .tool_input.file_path // "-"' 2>/dev/null || echo -)

# Logged BEFORE linting, so a crash or timeout still leaves evidence.
printf '[%s] FIRED   tool=%-12s file=%s\n' "$stamp" "$tool" "$file" >> "$LOG"

# Progress lines surface in the Copilot UI, so a passing run is not silent.
echo '{"type": "progress", "message": "oxlint: checking…", "temporary": true}'

if output=$(npx --no-install oxlint 2>&1); then
  result="PASS"
  echo '{"type": "progress", "message": "oxlint: clean ✓"}'
else
  result="FAIL"
  echo '{"type": "progress", "message": "oxlint: problems found ✗"}'
  jq -nc --arg out "$output" \
    '{additionalContext: ("oxlint reported problems. Fix them before continuing:\n\n" + $out)}'
fi

printf '[%s] %-7s oxlint in %ss\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$result" "$(( $(date +%s) - started ))" >> "$LOG"
exit 0
