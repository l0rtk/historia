#!/bin/bash
# One Play game in headless Chrome at 4x speed, driven by a fixed list of orders.
# Usage: [BATTLE=stalingrad|kursk|alamein|bulge] [NORMAL=1] play_run.sh <scenario> [outDir]
# In the Bulge the first side is the USA: its scenarios are usa-idle and usa-win.
#   ussr-idle      play the USSR and give no orders (expected: Germany wins)
#   germany-idle   play Germany and give no orders (expected: the USSR wins)
#   ussr-win       play the USSR to a plan (Stalingrad: from 19 November send everything to Kalach, then Sovetsky, and hold;
#                  Kursk: from 12 July send everything to Belgorod, Kharkov and Orel in turn;
#                  Bulge, as usa-win: from 22 December send everything to Houffalize, St. Vith and Bastogne in turn)
#   germany-win    play Germany to a plan (Stalingrad: send everything along the river bank, landmark by landmark;
#                  Kursk: send everything to Kursk and hold it; Bulge: send everything to St. Vith, then to Dinant, and hold it)
# El Alamein has Britain in the first slot: britain-idle (expected: Germany wins), germany-idle (expected: Britain wins),
#   britain-win (everything to Tel el Aqqaqir, then El Daba and Fuka), germany-win (everything back to El Daba, and hold it),
#   germany-attack (everything to El Alamein station; expected: Britain wins)
set -euo pipefail
cd "$(dirname "$0")"
NAME="${1:?scenario}"
BATTLE="${BATTLE:-stalingrad}"
OUT="${2:-/tmp/historia-test}/$NAME"
mkdir -p "$OUT"

# The small map at 1600x900 is a 220 px square at 1359, 51; a map is drawn in it as large as fits, centred.
# Stalingrad (162 x 178 cells): cell (x, y) is at 1369 + (x - 1) * 1.25, 51 + (y - 1) * 1.25
# Kursk (137 x 213 cells): cell (x, y) is at 1398 + x * 1.033, 51 + y * 1.033
# El Alamein (222 x 153 cells): cell (x, y) is at 1359 + x * 0.991, 85.2 + y * 0.991
# Bulge (198 x 159 cells): cell (x, y) is at 1359 + x * 1.111, 72.7 + y * 1.111
case "$BATTLE" in
	stalingrad) ITEM="575,665"; PX="1369+(X-1)*1.25"; PY="51+(Y-1)*1.25" ;;
	kursk) ITEM="575,725"; PX="1398.2+X*1.0329"; PY="51+Y*1.0329" ;;
	alamein) ITEM="575,605"; PX="1359+X*0.991"; PY="85.2+Y*0.991" ;;
	bulge) ITEM="1025,665"; PX="1359+X*1.1111"; PY="72.7+Y*1.1111" ;;
	*) echo "unknown battle"; exit 1 ;;
esac

# An order: select every unit (Q twice), press A for attack-move, then right-click the target cell on the small map.
at() { echo "k:q;w:0.2;k:q;w:0.3;k:a;w:0.3;r:$(python3 -c "X,Y=$1,$2; print(round($PX), round($PY), sep=',')");w:${3:-20}"; }

SIDE="915,665"; LEVEL="1177,704" # USSR, Normal
case "$BATTLE-$NAME" in
	*-ussr-idle | *-britain-idle | *-usa-idle) ORDERS="" ;;
	*-germany-idle) SIDE="1135,665"; LEVEL="1042,704"; ORDERS="" ;;
	stalingrad-ussr-win)
		RING="$(at 60 90 40);$(at 73 88 40)"
		LEVEL="1042,704"; ORDERS="u:chapter 4 begins|900;$RING;$RING;$RING;$(at 66 89 5)" ;;
	stalingrad-germany-win)
		BANK="$(at 139 46 16);$(at 133 54 12);$(at 128 59 10);$(at 125 64 10);$(at 122 70 10);$(at 116 80 14)"
		SIDE="1135,665"; LEVEL="1042,704"; ORDERS="w:6;$(at 126 50 50);$BANK;$BANK;$BANK;$BANK;$BANK;$BANK;$BANK;$BANK" ;;
	kursk-ussr-win)
		# Belgorod, Kharkov, Orel: each stays Soviet once no German stands next to it
		LEVEL="1042,704"; ORDERS="u:chapter 3 begins|900;$(at 78 161 45);$(at 57 204 45);$(at 54 20 75);$(at 57 204 40);$(at 78 161 30);$(at 54 20 5)" ;;
	kursk-germany-win)
		KURSK="$(at 55 96 30)"
		SIDE="1135,665"; LEVEL="1042,704"; ORDERS="w:6;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK;$KURSK" ;;
	alamein-britain-win)
		# Tel el Aqqaqir first: the Axis does not retreat before it falls. Then the two places that win the battle.
		WEST="$(at 89 22 40);$(at 22 16 60)"
		LEVEL="1042,704"; ORDERS="w:6;$(at 129 57 60);$(at 129 57 50);$WEST;$WEST;$WEST;$WEST" ;;
	alamein-germany-win)
		# Give up the line at once, dig in around El Daba and keep it until 11 November ends
		SIDE="1135,665"; LEVEL="1042,704"; ORDERS="w:6;$(at 89 23 5)" ;;
	alamein-germany-attack)
		# Everything to El Alamein station (expected: the Panzerarmee is destroyed and Britain wins)
		STATION="$(at 187 76 30)"
		SIDE="1135,665"; LEVEL="1042,704"; ORDERS="w:6;$STATION;$STATION;$STATION;$STATION;$STATION;$STATION;$STATION;$STATION;$STATION;$STATION" ;;
	bulge-usa-win)
		# Houffalize, St. Vith, Bastogne: each stays American once no German stands next to it
		CLOSE="$(at 114 78 45);$(at 146 62 45);$(at 103 99 40)"
		LEVEL="1042,704"; ORDERS="u:chapter 3 begins|900;$CLOSE;$CLOSE;$CLOSE;$CLOSE" ;;
	bulge-germany-win)
		# St. Vith for the first two days (a Meuse crossing only counts with a road hub behind it), then everything
		# to Dinant until the game is decided. The orders follow the game's calendar, not the clock: how fast a
		# 4x game really runs depends on the machine.
		DINANT="$(at 12 68 1);u:wins|30"
		SIDE="1135,665"; LEVEL="1042,704"; ORDERS="w:6;$(at 146 62 1);u:chapter 2 begins|900"
		for _ in $(seq 40); do ORDERS="$ORDERS;$DINANT"; done ;;
	*) echo "unknown scenario"; exit 1 ;;
esac

[ "${NORMAL:-}" = 1 ] && LEVEL="1177,704"
STEPS="w:10;c:$ITEM;w:1;c:$LEVEL;w:0.5;c:$SIDE;w:10;s:start;c:842,865;w:1;$ORDERS;s:late;u:wins|${WAIT:-1100};w:3;s:end"
LOGS=4000 node drive.js "${URL:-http://127.0.0.1:8123/}?Debug.PerfText=True" "$OUT" "$STEPS" 2>&1 | grep --line-buffered -E "historia|shot|reached|TIMEOUT|xception|rror" | grep --line-buffered -v "options-time-limit\|enumerated-bot\|selected-units" | tee "$OUT/log.txt"
