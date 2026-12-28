#!/usr/bin/env bash
# Diagnoses whether the Copilot hook is set up and whether it has ever fired.
#   npm run hooks:doctor
cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)" || exit 1

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$1"; }
info() { printf '    %s\n' "$1"; }

echo "Copilot hook diagnostics"
echo

# --- configuration -----------------------------------------------------------
if [ -f .github/hooks/lint.json ]; then
  if jq -e '.version == 1 and (.hooks | length > 0)' .github/hooks/lint.json >/dev/null 2>&1; then
    ok "lint.json exists and is valid"
    info "events: $(jq -r '.hooks | keys | join(", ")' .github/hooks/lint.json)"
    info "matcher: $(jq -r '.hooks.postToolUse[0].matcher // "(none — matches all tools)"' .github/hooks/lint.json)"
  else
    bad "lint.json is present but invalid (needs version:1 and a hooks object)"
  fi
else
  bad "no .github/hooks/lint.json"
fi

[ -x .github/hooks/lint.sh ] && ok "lint.sh is executable" || bad "lint.sh missing or not executable (chmod +x)"

# --- visibility to each Copilot surface --------------------------------------
if git ls-files --error-unmatch .github/hooks/lint.json >/dev/null 2>&1; then
  ok "committed — the cloud coding agent can see it"
else
  bad "NOT committed — the cloud coding agent will not see it"
  info "Copilot CLI reads your working directory, so local runs still work."
fi

# --- evidence ----------------------------------------------------------------
echo
if [ -s .github/hooks/hook-runs.log ]; then
  runs=$(grep -c FIRED .github/hooks/hook-runs.log)
  ok "the hook HAS fired — $runs run(s) recorded"
  info "last: $(tail -1 .github/hooks/hook-runs.log)"
else
  bad "no runs recorded — the hook has never fired"
  info "If you have run Copilot since setting this up, your Copilot surface"
  info "probably does not read .github/hooks/. GitHub documents it for"
  info "Copilot CLI and the coding agent; VS Code chat may use another path."
fi

echo
echo "Watch live:  npm run hooks:watch"
