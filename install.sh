#!/usr/bin/env bash
# Install/update Orca bot SOULs from this repo into local bot homes.
# Bots themselves must be created by the owner in Orca first (Orca rule:
# a bot cannot create a bot). This script only writes SOUL.md and skills/.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOTS_HOME="${ORCA_BOTS_HOME:-$HOME/.orca/bots}"

if [ ! -d "$BOTS_HOME" ]; then
  echo "Orca bots dir not found: $BOTS_HOME" >&2
  echo "Is Orca installed and has it created any bot yet?" >&2
  exit 1
fi

ok=0
miss=0
for src in "$REPO_DIR"/bots/*/; do
  name="$(basename "$src")"
  target=""
  for d in "$BOTS_HOME"/*/; do
    [ -f "$d/bot.json" ] || continue
    bn="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['name'])" "$d/bot.json" 2>/dev/null || true)"
    if [ "$bn" = "$name" ]; then
      target="$d"
      break
    fi
  done
  if [ -z "$target" ]; then
    echo "MISS  $name — create a bot named '$name' in Orca UI first, then re-run"
    miss=$((miss + 1))
    continue
  fi
  cp "$src/SOUL.md" "$target/SOUL.md"
  if [ -d "$src/skills" ]; then
    mkdir -p "$target/skills"
    cp -R "$src/skills/." "$target/skills/"
  fi
  echo "OK    $name -> $target"
  ok=$((ok + 1))
done

echo "done: $ok installed, $miss missing"
[ "$miss" -eq 0 ]