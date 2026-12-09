#!/usr/bin/env bash
# Installs the tier-router skill and its 8 pinned agents into ~/.claude (or $CLAUDE_HOME).
#   PROFILE=lean (default) | balanced | max | cost      tables: profiles/*.tsv
#   FABLE=off (default) | architect                     opt-in: pins the architect to the Fable model
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${CLAUDE_HOME:-$HOME/.claude}"
PROFILE="${PROFILE:-lean}"; FABLE="${FABLE:-off}"
TABLE="$HERE/profiles/$PROFILE.tsv"
[ -f "$TABLE" ] || { echo "unknown PROFILE=$PROFILE (lean|balanced|max|cost)"; exit 1; }
case "$FABLE" in off|architect) ;; *) echo "FABLE must be off or architect"; exit 1 ;; esac
mkdir -p "$DEST/skills" "$DEST/agents"
BAK="$DEST/tier-router-backup/$(date +%Y%m%d%H%M%S)"; mkdir -p "$BAK"
[ -e "$DEST/skills/tier-router" ] && cp -R "$DEST/skills/tier-router" "$BAK/skill"
rm -rf "$DEST/skills/tier-router"; cp -R "$HERE/skills/tier-router" "$DEST/skills/tier-router"
echo "Profile: $PROFILE · Fable: $FABLE"
while IFS=$'\t' read -r a rung; do
  a="${a%$'\r'}"; rung="${rung%$'\r'}"; [ -n "$a" ] || continue
  [ -e "$DEST/agents/$a.md" ] && cp "$DEST/agents/$a.md" "$BAK/$a.md"
  cp "$HERE/agents/$a.md" "$DEST/agents/$a.md"
  # a row named after the agent overrides the row for its rung
  pin="$(tr -d '\r' < "$TABLE" | awk -F'\t' -v a="$a" -v r="$rung" '$1==a{am=$2;ae=$3} $1==r{rm=$2;re=$3} END{if(am!="")print am" "ae; else print rm" "re}')"
  m="${pin%% *}"; e="${pin##* }"
  if [ "$FABLE" = architect ] && [ "$a" = architect ]; then m=fable; e=high; fi
  [ -n "$m" ] && [ -n "$e" ] || { echo "profile $PROFILE has no pin for $a ($rung)"; exit 1; }
  sed -i.tmp -e "s/^model: .*/model: $m/" -e "s/^effort: .*/effort: $e/" "$DEST/agents/$a.md"; rm -f "$DEST/agents/$a.md.tmp"
  printf '  %-10s %-7s %-7s %s\n' "$a" "$rung" "$m" "$e"
done < "$HERE/agents.tsv"
[ "$FABLE" = architect ] && echo "NOTE: Fable is enabled for the architect because you asked for it. It is costly; re-run without FABLE to turn it off."
echo "Done. Start a new Claude Code session; the skill is /tier-router (or let it trigger on a multi-step task)."
