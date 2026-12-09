#!/usr/bin/env bash
# Moves the tier-router skill and its agents into a backup folder.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; DEST="${CLAUDE_HOME:-$HOME/.claude}"
BAK="$DEST/tier-router-backup/uninstall-$(date +%Y%m%d%H%M%S)"; mkdir -p "$BAK"
[ -e "$DEST/skills/tier-router" ] && mv "$DEST/skills/tier-router" "$BAK/skill"
while IFS=$'\t' read -r a _; do a="${a%$'\r'}"; [ -n "$a" ] && [ -e "$DEST/agents/$a.md" ] && mv "$DEST/agents/$a.md" "$BAK/$a.md"; done < "$HERE/agents.tsv"
echo "Removed. Backup: $BAK"
