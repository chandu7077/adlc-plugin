#!/usr/bin/env bash
# pretool-graph-first.sh — advisory "speed bump" for graph-first reading.
# Allows: canon files, anything in .adlc/read-targets.json, and the first N
# off-target reads per iteration. Beyond N, denies with instructions to either
# query the Graphify graph or deliberately add the file to read-targets
# (self-serve escape hatch -> audit trail in progress.md).
set -uo pipefail

ALLOWANCE=5

# Only active when graph mode is enabled.
[ -f ".adlc/state.json" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0
ENABLED=$(jq -r '.graph.enabled // false' .adlc/state.json 2>/dev/null)
[ "$ENABLED" = "true" ] || exit 0

INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$FILE" ] || exit 0

REL="${FILE#"$PWD"/}"

# Canon + meta paths: always allowed silently.
case "$REL" in
  constitution.md|README.md|specs/*|.adlc/*|*.graphifyignore|GRAPH_REPORT.md|graph.json|.env.example) exit 0 ;;
esac
# Non-code docs/config are cheap; don't police them.
case "$REL" in
  *.md|*.lock|package.json|pyproject.toml|go.mod|Cargo.toml) exit 0 ;;
esac

# In read-targets? Allowed silently.
if [ -f ".adlc/read-targets.json" ]; then
  HIT=$(jq --arg f "$REL" '.targets // [] | index($f) != null' .adlc/read-targets.json 2>/dev/null)
  [ "$HIT" = "true" ] && exit 0
fi

# Off-target: count against the per-iteration allowance.
COUNT_FILE=".adlc/offtarget-count"
COUNT=$(cat "$COUNT_FILE" 2>/dev/null || echo 0)
case "$COUNT" in ''|*[!0-9]*) COUNT=0 ;; esac

if [ "$COUNT" -lt "$ALLOWANCE" ]; then
  echo $((COUNT + 1)) > "$COUNT_FILE"
  exit 0
fi

cat <<EOF
{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": "ADLC graph-first: '$REL' is not in .adlc/read-targets.json and the $ALLOWANCE free exploratory reads for this iteration are used. Query the Graphify graph for this component and its neighbors first, then add the genuinely needed files to .adlc/read-targets.json (with a one-line reason in progress.md) and retry. This keeps code context flowing through the knowledge graph instead of raw file reads."}}
EOF
exit 0
