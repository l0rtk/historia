#!/bin/bash
# One full Watch run at normal speed in headless Chrome.
# Usage: [BATTLE=stalingrad|kursk|bulge] [URL=https://host/play/] watch_run.sh <name> [outDir]
# A screenshot is taken just after each chapter starts and just before it ends.
set -euo pipefail
cd "$(dirname "$0")"
NAME="${1:-run}"
BATTLE="${BATTLE:-stalingrad}"
OUT="${2:-/tmp/historia-test}/$NAME"
mkdir -p "$OUT"

# Where the battle is in the chapter list, and how many seconds each of its chapters lasts.
# A chapter below the visible part of the list is reached from Kursk's page with the Next button (NAV).
NAV=""
NEXT="c:970,758;w:0.5"
case "$BATTLE" in
	stalingrad) ITEM="700,635"; LENGTHS="90 60 180 120 150" ;;
	kursk) ITEM="700,685"; LENGTHS="60 180 150 90 120" ;;
	bulge) ITEM="700,685"; NAV="$NEXT;$NEXT;$NEXT;$NEXT;$NEXT;"; LENGTHS="90 150 180 75 105" ;;
	*) echo "unknown battle"; exit 1 ;;
esac

STEPS="w:10;c:$ITEM;w:1;${NAV}c:800,615;w:9"
N=0
for L in $LENGTHS; do
	N=$((N + 1))
	STEPS="$STEPS;s:c$N-start;w:$((L - 10));s:c$N-end;w:10"
done
# On a busy machine the game can run behind the clock: wait for the script's last line before the last picture
STEPS="$STEPS;w:15;u:battle ends|180;s:end"
LOGS=4000 node drive.js "${URL:-http://127.0.0.1:8123/}?Debug.PerfText=True" "$OUT" "$STEPS" 2>&1 | grep --line-buffered -E "historia|shot|reached|TIMEOUT|xception|rror" | grep --line-buffered -v "options-time-limit\|enumerated-bot" | tee "$OUT/log.txt"
