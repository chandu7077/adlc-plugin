#!/usr/bin/env bash
# posttool-12factor.sh — scans files Claude just wrote/edited for common
# 12-factor violations (Factor III config, XI logs, VI processes) and feeds
# findings back to Claude via exit code 2. Advisory but loud.
set -uo pipefail

INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

[ -n "$FILE" ] && [ -f "$FILE" ] || exit 0

case "$FILE" in
  *.md|*.txt|*.json|*.yaml|*.yml|*.toml|*.lock|*test*|*spec*|*.example|*.sample|*node_modules*|*.adlc*) exit 0 ;;
esac

VIOLATIONS=""

# Factor III: hardcoded secrets/credentials
HITS=$(grep -nEi "(api[_-]?key|secret|password|passwd|token|private[_-]?key)[[:space:]]*[:=][[:space:]]*[\"'][A-Za-z0-9_/+=-]{8,}[\"']" "$FILE" 2>/dev/null | head -5) || true
[ -n "$HITS" ] && VIOLATIONS="${VIOLATIONS}Factor III (config) — possible hardcoded secret:\n${HITS}\n"

# Factor III: hardcoded service endpoints
HITS=$(grep -nE "[\"'](https?://localhost|https?://127\.0\.0\.1|mongodb(\+srv)?://[^\"']+|postgres(ql)?://[^\"']+|mysql://[^\"']+|redis://[^\"']+|amqp://[^\"']+)" "$FILE" 2>/dev/null | head -5) || true
[ -n "$HITS" ] && VIOLATIONS="${VIOLATIONS}Factor III/IV (config/backing services) — hardcoded service URL (use env config):\n${HITS}\n"

# Factor XI: file-based logging
HITS=$(grep -nE "(FileHandler\(|RotatingFileHandler|logging\.basicConfig\([^)]*filename|createWriteStream\([^)]*\.log|winston\.transports\.File|appendFileSync\([^)]*\.log)" "$FILE" 2>/dev/null | head -5) || true
[ -n "$HITS" ] && VIOLATIONS="${VIOLATIONS}Factor XI (logs) — writing logs to files instead of stdout/stderr:\n${HITS}\n"

# Factor VI: file/local session state
HITS=$(grep -nE "(session\.FileSystemStore|file:.*session|FileSystemSessionInterface|session_save_path|MemoryStore\(\))" "$FILE" 2>/dev/null | head -5) || true
[ -n "$HITS" ] && VIOLATIONS="${VIOLATIONS}Factor VI (processes) — local/in-process session state won't survive scale-out:\n${HITS}\n"

if [ -n "$VIOLATIONS" ]; then
  printf "ADLC 12-factor scan flagged %s — fix now or, if a false positive, note why in progress.md:\n%b" "$FILE" "$VIOLATIONS" >&2
  exit 2
fi

exit 0
