#!/bin/bash
# One full Watch run at normal speed in headless Chrome. Usage: [URL=https://host/play/] watch_run.sh <name> [outDir]
# Chapters last 90, 60, 180, 120 and 150 seconds; a screenshot is taken just after each starts and just before each ends.
set -euo pipefail
cd "$(dirname "$0")"
NAME="${1:-run}"
OUT="${2:-/tmp/historia-test}/$NAME"
mkdir -p "$OUT"
STEPS="w:10;c:800,505;w:1;c:800,590;w:9;s:c1-start;w:80;s:c1-end;w:10;s:c2-start;w:50;s:c2-end;w:10;s:c3-start;w:170;s:c3-end;w:10;s:c4-start;w:110;s:c4-end;w:10;s:c5-start;w:140;s:c5-end;w:25;s:end"
LOGS=4000 node drive.js "${URL:-http://127.0.0.1:8123/}?Debug.PerfText=True" "$OUT" "$STEPS" 2>&1 | grep -E "historia|shot|xception|rror" | grep -v "options-time-limit\|enumerated-bot" | tee "$OUT/log.txt"
