#!/usr/bin/env bash
# Privacy gate: scan files for leak patterns before publishing.
# Generic patterns only — site-specific strings live in a LOCAL blocklist
# (~/.config/orca-bots-sync/blocklist.txt), never in this public script.
# Usage: privacy-scan.sh FILE...   Exit 0 = clean, 1 = hits (do not publish).
# Prints file:line + category only, never the matched content.
set -euo pipefail

BLOCKLIST="${ORCA_SYNC_BLOCKLIST:-$HOME/.config/orca-bots-sync/blocklist.txt}"

PATTERNS=(
  '/Users/[A-Za-z0-9._-]+/'
  '/home/[A-Za-z0-9._-]+/'
  'BEGIN [A-Z ]*PRIVATE KEY'
  'ghp_[A-Za-z0-9]{36}'
  'github_pat_[A-Za-z0-9_]{22,}'
  'sk-[A-Za-z0-9_-]{20,}'
  'AKIA[0-9A-Z]{16}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  '([0-9]{1,3}\.){3}[0-9]{1,3}'
  '(password|passwd|secret)[[:space:]]*[:=]'
  'token[[:space:]]*[:=][[:space:]]*["'"'"'][A-Za-z0-9_-]{16,}'
)

hits=0
for f in "$@"; do
  if [ ! -f "$f" ]; then
    echo "missing: $f" >&2
    exit 1
  fi
  for p in "${PATTERNS[@]}"; do
    if grep -nEq "$p" "$f"; then
      while IFS= read -r ln; do
        echo "HIT $f:$ln [pattern]"
      done < <(grep -nE "$p" "$f" | cut -d: -f1)
      hits=1
    fi
  done
  if [ -f "$BLOCKLIST" ]; then
    while IFS= read -r word; do
      case "$word" in ''|'#'*) continue ;; esac
      if grep -nFq "$word" "$f"; then
        while IFS= read -r ln; do
          echo "HIT $f:$ln [blocklist]"
        done < <(grep -nF "$word" "$f" | cut -d: -f1)
        hits=1
      fi
    done < "$BLOCKLIST"
  fi
done

if [ "$hits" -eq 0 ]; then
  echo "clean"
else
  echo "BLOCKED: privacy hits found — do not publish"
  exit 1
fi