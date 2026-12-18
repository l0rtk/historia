#!/bin/bash
# One full Watch run at normal speed in headless Chrome.
# Usage: [BATTLE=stalingrad|kursk|alamein|bulge] [URL=https://host/play/] watch_run.sh <name> [outDir]
# A screenshot is taken just after each chapter starts and just before it ends.
set -euo pipefail
cd "$(dirname "$0")"
NAME="${1:-run}"
BATTLE="${BATTLE:-stalingrad}"
OUT="${2:-/tmp/historia-test}/$NAME"
mkdir -p "$OUT"

# Where the battle is in the chapter list, and how many seconds each of its chapters lasts.
case "$BATTLE" in
	stalingrad) ITEM="575,665"; LENGTHS="90 60 180 120 150" ;;
	kursk) ITEM="575,725"; LENGTHS="60 180 150 90 120" ;;
	alamein) ITEM="575,605"; LENGTHS="132 108 84 156 120" ;;
	bulge) ITEM="1025,665"; LENGTHS="90 150 180 75 105" ;;
	*) echo "unknown battle"; exit 1 ;;
esac

STEPS="w:10;c:$ITEM;w:1;c:1025,620;w:9"
N=0
for L in $LENGTHS; do
	N=$((N + 1))
	STEPS="$STEPS;s:c$N-start;w:$((L - 10));s:c$N-end;w:10"
done
# On a busy machine the game can run behind the clock: wait for the script's last line before the last picture
# Every battle stops at key moments: at the first one, choose "Skip all", then go on with the chapter's clock
STEPS="${STEPS/;s:c1-start;/;s:c1-start;u:moment 1:|200;w:3;c:816,783;}"
STEPS="$STEPS;w:15;u:battle ends|180;s:end"
LOGS=4000 node drive.js "${URL:-http://127.0.0.1:8123/}?Debug.PerfText=True" "$OUT" "$STEPS" 2>&1 | grep --line-buffered -E "historia|shot|reached|TIMEOUT|xception|rror" | grep --line-buffered -v "options-time-limit\|enumerated-bot" | tee "$OUT/log.txt"
