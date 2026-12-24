#!/usr/bin/env bash
# Precheck for the sync automation: exit 0 if any local bot SOUL evolved
# since its last sync snapshot (or has no snapshot yet), 1 if nothing to do.
# Snapshots are local-only state, never published.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOTS_HOME="${ORCA_BOTS_HOME:-$HOME/.orca/bots}"
SNAP_DIR="${ORCA_SYNC_STATE:-$HOME/.config/orca-bots-sync}/snapshots"

for src in "$REPO_DIR"/bots/*/; do
  name="$(basename "$src")"
  for d in "$BOTS_HOME"/*/; do
    [ -f "$d/bot.json" ] || continue
    bn="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['name'])" "$d/bot.json" 2>/dev/null || true)"
    [ "$bn" = "$name" ] || continue
    snap="$SNAP_DIR/$name.SOUL.md"
    if [ ! -f "$snap" ] || ! cmp -s "$snap" "$d/SOUL.md"; then
      exit 0
    fi
    break
  done
done
exit 1