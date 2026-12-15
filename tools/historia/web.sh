#!/bin/bash
# Local browser build for testing, served from .web/publish/wwwroot (python3 -m http.server 8123 -d .web/publish/wwwroot).
#   tools/historia/web.sh build   C# changed: full fast (AOT) build, about 3 minutes
#   tools/historia/web.sh pack    only mod files changed (YAML, Lua, text, art): a few seconds
# Always use the AOT build: a non-AOT publish after an AOT one reuses stale files and crashes at start.
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH="$HOME/.dotnet:$PATH"
if [ "${1:-pack}" = build ]; then
	rm -rf .web/publish
	dotnet publish OpenRA.Web -c Release -p:Aot=true -v quiet -clp:ErrorsOnly
fi
python3 OpenRA.Web/pack.py .web/publish/wwwroot/game.data "${CONTENT:-$HOME/.config/openra/Content}"
