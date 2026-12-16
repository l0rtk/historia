#!/bin/bash
# One Play game in headless Chrome at 4x speed, driven by a fixed list of orders. Usage: [NORMAL=1] play_run.sh <scenario> [outDir]
#   ussr-idle      play the USSR and give no orders (expected: Germany wins)
#   germany-idle   play Germany and give no orders (expected: the USSR wins)
#   ussr-win       play the USSR: from 19 November send everything to Kalach, then Sovetsky, and hold
#   germany-win    play Germany: send everything along the river bank, landmark by landmark
set -euo pipefail
cd "$(dirname "$0")"
NAME="${1:?scenario}"
OUT="${2:-/tmp/historia-test}/$NAME"
mkdir -p "$OUT"

# An order: select every unit (Q twice), press A for attack-move, then right-click the target cell on the small map.
# The small map at 1600x900: cell (x, y) is at 1369 + (x - 1) * 1.25, 51 + (y - 1) * 1.25
at() { echo "k:q;w:0.2;k:q;w:0.3;k:a;w:0.3;r:$(python3 -c "print(round(1369+($1-1)*1.25), round(51+($2-1)*1.25), sep=',')");w:${3:-20}"; }

SIDE="695,637"; LEVEL="957,679" # USSR, Normal
BANK="$(at 139 46 16);$(at 133 54 12);$(at 128 59 10);$(at 125 64 10);$(at 122 70 10);$(at 116 80 14)"
RING="$(at 60 90 40);$(at 73 88 40)"
case "$NAME" in
	ussr-idle) ORDERS="" ;;
	germany-idle) SIDE="907,637"; LEVEL="842,679"; ORDERS="" ;;
	ussr-win) LEVEL="842,679"; ORDERS="u:chapter 4 begins|900;$RING;$RING;$RING;$(at 66 89 5)" ;;
	germany-win) SIDE="907,637"; LEVEL="842,679"; ORDERS="w:6;$(at 126 50 50);$BANK;$BANK;$BANK;$BANK;$BANK;$BANK;$BANK;$BANK" ;;
	*) echo "unknown scenario"; exit 1 ;;
esac

[ "${NORMAL:-}" = 1 ] && LEVEL="957,679"
STEPS="w:10;c:800,505;w:1;c:$LEVEL;w:0.5;c:$SIDE;w:10;s:start;c:893,865;w:1;$ORDERS;s:late;u:wins|${WAIT:-1100};w:3;s:end"
LOGS=4000 node drive.js "${URL:-http://127.0.0.1:8123/}?Debug.PerfText=True" "$OUT" "$STEPS" 2>&1 | grep -E "historia|shot|reached|TIMEOUT|xception|rror" | grep -v "options-time-limit\|enumerated-bot\|selected-units" | tee "$OUT/log.txt"
