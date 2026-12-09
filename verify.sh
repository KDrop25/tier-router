#!/usr/bin/env bash
# Static check (no API calls): every installed agent has a model+effort pin, and nothing is on Fable unless FABLE=architect.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; DEST="${CLAUDE_HOME:-$HOME/.claude}"; FABLE="${FABLE:-off}"; FAIL=0
[ -f "$DEST/skills/tier-router/SKILL.md" ] || { echo "FAIL skill not installed"; FAIL=1; }
while IFS=$'\t' read -r a _; do a="${a%$'\r'}"; [ -n "$a" ] || continue
  f="$DEST/agents/$a.md"; [ -f "$f" ] || { echo "FAIL $a missing"; FAIL=1; continue; }
  m="$(sed -n 's/^model: //p' "$f" | head -1 | tr -d '\r')"; e="$(sed -n 's/^effort: //p' "$f" | head -1 | tr -d '\r')"
  if [ "$m" = fable ] && { [ "$FABLE" != architect ] || [ "$a" != architect ]; }; then echo "FAIL $a is pinned to fable"; FAIL=1
  elif [ -z "$m" ] || [ -z "$e" ]; then echo "FAIL $a has no pin"; FAIL=1
  else echo "PASS $a $m $e"; fi
done < "$HERE/agents.tsv"
exit $FAIL
