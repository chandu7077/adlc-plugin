#!/usr/bin/env bash
# precommit-contract.sh — API contract gate.
# Usage:
#   precommit-contract.sh check <baseline-openapi.yaml> <new-openapi.yaml>
#   precommit-contract.sh lint  <openapi.yaml>
#   precommit-contract.sh install-git-hook   # wires this as .git/hooks/pre-commit
# Used by /adlc:design-api, /adlc:ship, and optionally as a git pre-commit hook.
set -uo pipefail

cmd="${1:-}"

lint_spec() {
  local spec="$1"
  if command -v spectral >/dev/null 2>&1; then
    spectral lint "$spec"
  elif command -v npx >/dev/null 2>&1; then
    npx -y @stoplight/spectral-cli lint "$spec"
  else
    echo "WARN: spectral not available — lint skipped. Self-review against the checklist in templates/openapi-skeleton.yaml." >&2
    return 0
  fi
}

check_breaking() {
  local base="$1" new="$2"
  [ -f "$base" ] || { echo "INFO: no baseline contract at $base — greenfield, breaking-change check skipped."; return 0; }
  [ -f "$new" ]  || { echo "ERROR: new contract $new not found." >&2; return 1; }
  if command -v oasdiff >/dev/null 2>&1; then
    oasdiff breaking "$base" "$new" --fail-on ERR
  else
    echo "WARN: oasdiff not installed — falling back to manual diff. Review removed paths/methods, new required fields, type changes:" >&2
    diff <(grep -E "^\s{2}/" "$base" | sort) <(grep -E "^\s{2}/" "$new" | sort) || true
    echo "Install oasdiff for a real check: go install github.com/oasdiff/oasdiff@latest (or brew install oasdiff)." >&2
  fi
}

case "$cmd" in
  lint)  lint_spec "${2:?usage: lint <spec>}" ;;
  check) check_breaking "${2:?usage: check <baseline> <new>}" "${3:?usage: check <baseline> <new>}" ;;
  install-git-hook)
    hook=".git/hooks/pre-commit"
    [ -d ".git" ] || { echo "ERROR: not a git repo." >&2; exit 1; }
    self="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
    cat > "$hook" <<EOF
#!/usr/bin/env bash
# ADLC pre-commit: lint any staged OpenAPI specs and check for breaking changes vs baseline.
set -e
for spec in \$(git diff --cached --name-only | grep -E "openapi\.ya?ml\$" || true); do
  "$self" lint "\$spec"
  if [ -f "specs/000-baseline/api/openapi.yaml" ] && [ "\$spec" != "specs/000-baseline/api/openapi.yaml" ]; then
    "$self" check "specs/000-baseline/api/openapi.yaml" "\$spec"
  fi
done
EOF
    chmod +x "$hook"
    echo "Installed ADLC contract gate as $hook"
    ;;
  *) echo "usage: $0 {lint <spec> | check <baseline> <new> | install-git-hook}" >&2; exit 1 ;;
esac
