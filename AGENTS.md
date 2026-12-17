# Historia

A fork of OpenRA. The game is the `ra` mod; work happens on `dev`, upstream's main branch is `bleed`.
Read `docs/how-historia-works.md` before changing engine, traits or game content: it maps each kind of change to its file.

.NET lives in `~/.dotnet`, so run `export PATH=$HOME/.dotnet:$PATH` first.
The original Red Alert art is not in git. It is in `~/.config/openra/Content`, put there by the desktop game's installer.

## What Historia is

A history lesson you watch and play. The menu tells one story, the Second World War, in twelve chapters; each chapter is a real battle that can be watched (two script-driven sides, history always wins) or played as one side. A chapter with no `Map` in `battles.yaml` is shown as coming. Built so far: Stalingrad (chapter 5). A new battle is a map folder with its own data script, plus `Map` and `Sides` on its chapter. Spec: `docs/stalingrad-spec.md`. Facts: `reports/Stalingrad battle game accuracy.md`.

| Part | Where |
| --- | --- |
| Menu (the story: chapter list, chapter page) | `OpenRA.Mods.Common/Historia/HistoriaMenuLogic.cs`, `mods/ra/chrome/historia-menu.yaml`; chapters in `mods/ra/historia/battles.yaml`, their text in `story.ftl` / `story.ka.ftl` beside it |
| Calendar panel and Watch controls | `HistoriaHudLogic.cs`, `mods/ra/chrome/historia-hud.yaml` |
| Script-to-interface bridge, camera, snow | `HistoriaBridge.cs` (world trait), `HistoriaGlobal.cs` (Lua global `Historia`) |
| Battle engine, shared | `mods/ra/scripts/historia-battle.lua`: calendar, keyframe tracking, reinforcements, landmarks, panel, camera |
| A battle | `mods/ra/maps/stalingrad/`: `stalingrad.lua` (its data: calendar, sides, army keyframes, landmarks, events; its rules: supply, weather, who has won), `rules.yaml`, `map.ftl` |
| Menu background | `mods/ra/maps/historia-shellmap/` runs the same script in `shell` mode |
| Logo, load screen, icons, slate skin | drawn by `tools/historia/make_logo.py` |

**A battle is data.** Every army group in `stalingrad.lua` has keyframes `{ day, x, y, strength [, x2, y2] }`; day 0 is 17 July 1942. Watch tracks them (reinforces and wears down to match), Play uses them as arrival dates and as the bot's plan. Positions are cells of `tools/historia/stalingrad-layout.json` (map cell minus the one-cell border).

Rebuild the map after changing the layout, landmarks or houses:

```
./utility.sh ra --historia-terrain tools/historia/stalingrad-layout.json mods/ra/maps/stalingrad   # terrain: map.bin, terrain-actors.yaml, crossings.json
python3 tools/historia/build_map.py        # map.yaml for the battle and for the menu background
python3 tools/historia/check_script.py     # must print "positions to fix: 0"
```

The terrain command reshapes rivers to fit its bridges, so re-run the checker and look at `python3 tools/historia/terrain_view.py mods/ra/maps/stalingrad out.png` before trusting old positions.

**Language.** `x.ftl` is overlaid by `x.ka.ftl` when `Game.Language` is `ka` (the default). Any Georgian key can live in `mods/ra/fluent/historia.ka.ftl`; battle text is in `map.ftl` / `map.ka.ftl`. Use the `Regular`, `Bold`, `MediumBold` and `BigBold` fonts for Georgian; `Title` has no Georgian letters.

**Gotchas**

- The rules checker (`./utility.sh ra --check-yaml`) fails on text keys nothing references. That is why the original main menu and sidebars stay loaded under other names (`mods/ra/chrome/classic-*.yaml`, `common|chrome/mainmenu.yaml`): nothing opens them. A key used only from code needs a default `Text:` in the layout or a `[FluentReference]` constant.
- The browser build ships full culture data (`InvariantGlobalization` is off in `OpenRA.Web`): with it on, every text message that takes a number throws and shows its raw key.
- Watch controls call the script directly (`HistoriaBridge.SendCommand`), not through game orders: fine for a local game, wrong for replays or multiplayer.
- Maps not used by Historia live in `mods/ra/unused-maps/`.

## Three ways it runs

| Version | Where the game runs | Code |
| --- | --- | --- |
| Desktop | Player's computer | `make`, then `./launch-game.sh Game.Mod=ra` |
| Browser | Player's browser, as WebAssembly | `OpenRA.Web/` |
| Stream | AWS server, sent as video, one player per server | `packaging/browser/` |

Browser is the one to develop. Stream came first and lagged on slow connections.

## Browser version

Same engine and mod files as desktop, so rule, map and art changes reach it with a rebuild.

- `WebPlatform.cs`, `WebGraphics.cs`, `Js.cs`: the C# half of graphics, sound and input. `wwwroot/platform.js` is the other half; a function changes in both `Js.cs` and `platform.js`.
- `Lua/Eluant.cs`: replaces the native Lua library with MoonSharp. Its public members must match the original Eluant's exactly (property stays property), because the game is compiled against the original. A mismatch only shows at runtime, as `Method not found`.
- `pack.py`: bundles the mods and original art into `game.data`.

Browsers have one thread and no sockets. A blocking wait (`Task.Wait`, `Thread.Join`, `Monitor.Wait`) freezes the page without an error. Give such code a path under `OperatingSystem.IsBrowser()`; search for that call to see the existing ones. Solo games use an in-process server through `LoopbackLink`. Online multiplayer does not work in the browser.

Build and run locally:

```
tools/historia/web.sh build     # C# changed: fast (AOT) build, about 3 minutes
tools/historia/web.sh pack      # only YAML, Lua, text or art changed: a few seconds
python3 -m http.server 8123 --bind 127.0.0.1 -d .web/publish/wwwroot
```

Always the AOT build: a non-AOT publish after an AOT one reuses stale files and crashes at start. It is working when you can open the page, press Play and start Watch from the battle page. Headless test drivers: `tools/historia/test/README.md`. Game errors appear in the browser console. Settings go in the URL, e.g. `?Debug.PerfText=True` shows the frame rate.

## AWS

One temporary test server in `eu-central-1`, account login through `aws login`. The same account runs unrelated servers: touch only instances named `historia-browser-*`.

`packaging/browser/deploy-aws.sh` starts a new server (about $0.20/hour) and prints the command that deletes it. The server **stays up until deleted**; set `HOURS` to make it delete itself after that many hours. Its address, SSH key and login are in `~/.config/historia-aws/latest`, which stays out of git.

On the server, two Docker containers: `web` (Caddy, HTTPS) and `game` (the stream).

| Address | Serves |
| --- | --- |
| `/` | Stream |
| `/play/` | Browser version, static files from `~/site`, set up in `~/Caddyfile` |

Put the current code at `/play/` with one command. It builds, then updates the running server or starts a new one:

```
packaging/browser/deploy-play.sh     # about 5 minutes; AOT=false for a quicker build that runs slower
```

It is done when it prints `Live at`: by then it has checked that the site serves the new build and opens without a login (`/play/` is public; the stream at `/` keeps its login). Updating restarts `web`, which briefly interrupts the stream.

## Not done yet

- Nobody has played a full game by hand: difficulty of both sides is untuned (`docs/night-report.md` lists what was and was not tested).
- Sound and saved games are untested in the browser. Online multiplayer does not work there.
- Both armies share Red Alert's sprites; German and Soviet art, period flags and voice narration are later steps.
- Open facts from the research (Volga freeze date, Soviet markings, per-division tank counts) are not shown in the game.
