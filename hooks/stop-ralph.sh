#!/usr/bin/env bash
# stop-ralph.sh — ADLC Ralph loop driver.
# Blocks session exit while an approved task list has remaining work,
# re-feeding the iteration protocol. Deterministic: decisions come from
# files on disk (ralph.json, tasks.json), never from transcript parsing.
set -euo pipefail

RALPH=".adlc/ralph.json"

# No active loop -> allow stop.
[ -f "$RALPH" ] || exit 0

command -v jq >/dev/null 2>&1 || {
  echo "ADLC: jq is required for the Ralph loop but not installed; loop disabled." >&2
  exit 0
}

ACTIVE=$(jq -r '.active // false' "$RALPH")
[ "$ACTIVE" = "true" ] || exit 0

FEATURE=$(jq -r '.feature // empty' "$RALPH")
TASKS="specs/${FEATURE}/tasks.json"
[ -f "$TASKS" ] || { echo "ADLC: $TASKS not found; loop disabled." >&2; exit 0; }

ITER=$(jq -r '.iteration // 0' "$RALPH")
MAX=$(jq -r '.max_iterations // 30' "$RALPH")

# Safety net: max iterations reached -> deactivate and allow stop.
if [ "$ITER" -ge "$MAX" ]; then
  jq '.active = false' "$RALPH" > "$RALPH.tmp" && mv "$RALPH.tmp" "$RALPH"
  cat <<EOF
{"decision": "approve", "reason": "ADLC Ralph loop: max_iterations ($MAX) reached. Loop deactivated. Review specs/${FEATURE}/progress.md and remaining tasks, then restart /adlc:implement if appropriate."}
EOF
  exit 0
fi

# Count remaining tasks (not done, not blocked).
REMAINING=$(jq '[.tasks[] | select(((.done // false) | not) and (has("blocked") | not))] | length' "$TASKS")
case "$REMAINING" in
  ''|*[!0-9]*)
    echo "ADLC: could not parse $TASKS; loop disabled." >&2
    jq '.active = false' "$RALPH" > "$RALPH.tmp" && mv "$RALPH.tmp" "$RALPH"
    exit 0
    ;;
esac

if [ "$REMAINING" -eq 0 ]; then
  jq '.active = false' "$RALPH" > "$RALPH.tmp" && mv "$RALPH.tmp" "$RALPH"
  exit 0  # All done (or only blocked tasks remain) -> allow stop; /adlc:verify is next.
fi

# Next pending task; if gated and not approved, deactivate and allow stop for human sign-off.
NEXT=$(jq -r '[.tasks[] | select(((.done // false) | not) and (has("blocked") | not))][0]' "$TASKS")
NEXT_ID=$(echo "$NEXT" | jq -r '.id')
NEXT_GATE=$(echo "$NEXT" | jq -r '.gate // false')

if [ "$NEXT_GATE" = "true" ]; then
  APPROVED="false"
  if [ -f ".adlc/gate-approvals.json" ]; then
    APPROVED=$(jq --arg id "$NEXT_ID" '.approved // [] | index($id) != null' .adlc/gate-approvals.json)
  fi
  if [ "$APPROVED" != "true" ]; then
    jq '.active = false' "$RALPH" > "$RALPH.tmp" && mv "$RALPH.tmp" "$RALPH"
    exit 0  # Allow stop; the assistant's last message should be requesting the gate approval.
  fi
fi

# Work remains: increment iteration, reset per-iteration read counter, block the stop.
jq ".iteration = $((ITER + 1))" "$RALPH" > "$RALPH.tmp" && mv "$RALPH.tmp" "$RALPH"
rm -f .adlc/offtarget-count

cat <<EOF
{"decision": "block", "reason": "ADLC Ralph loop — iteration $((ITER + 1))/$MAX. $REMAINING task(s) remain in $TASKS. Follow the iteration protocol from /adlc:implement: (1) read the canon directly (constitution, spec, plan, contract, tasks, tail of progress.md) — trust files, not memory; (2) work ONLY on task $NEXT_ID; (3) if graph mode is enabled, seed .adlc/read-targets.json from the task's files hints + graphify neighbor queries and read only those code files; (4) implement fully, no stubs; (5) run its verify commands plus repo tests — all must pass; (6) mark done in tasks.json and journal in progress.md; (7) commit as 'feat($NEXT_ID): ...', then incrementally refresh the graphify graph and update graph.head_sha; (8) end your turn. If $NEXT_ID is gated and unapproved, deactivate .adlc/ralph.json and ask the human. Do not work on any other task this iteration."}
EOF
exit 0
