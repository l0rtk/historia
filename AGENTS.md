# Historia

A fork of OpenRA. The game is the `ra` mod; work happens on `dev`, upstream's main branch is `bleed`.
Read `docs/how-historia-works.md` before changing engine, traits or game content: it maps each kind of change to its file.

.NET lives in `~/.dotnet`, so run `export PATH=$HOME/.dotnet:$PATH` first.
The original Red Alert art is not in git. It is in `~/.config/openra/Content`, put there by the desktop game's installer.

## What Historia is

A history lesson you watch and play, made by a Georgian school team for school students (tried by grades 10 and 11). The pitch's promise: the student is not a reader of history but its investigator. One session is one real event: watch it unfold, then join in as one side, then check what you understood with a quiz whose AI helper guides but never gives the answer. The balance matters: only a game teaches nothing, only a lesson is the textbook again. Georgian first, English second. The team's pitch (`HISTORIA_Pitch_Deck.pptx`, `HISTORIA_Pitch_Script.md`, kept outside the repo) is the source of the ideas, not of the look: its colours were not liked, and the deck itself is not to be changed.

The menu tells one story, the Second World War, in twelve chapters; each chapter is a real battle that can be watched (two script-driven sides, history always wins) or played as one side. A chapter with no `Map` in `battles.yaml` is shown as coming. Built so far: El Alamein (chapter 4), Stalingrad (5), Kursk (6) and the Bulge (11). A new battle is a map folder with its own data script, plus `Map` and `Sides` on its chapter, a quiz, a book and a picture (`tools/historia/story-art`). Specs: `docs/<battle>-spec.md`. Facts: `reports/<battle> battle game accuracy.md`.

| Part | Where |
| --- | --- |
| Menu (the story: chapter list, chapter page) | `OpenRA.Mods.Common/Historia/HistoriaMenuLogic.cs`, `mods/ra/chrome/historia-menu.yaml`; chapters in `mods/ra/historia/battles.yaml`, their text in `story.ftl` / `story.ka.ftl` beside it |
| Landing page | `OpenRA.Web/wwwroot/landing.js` and `.css`: one screen over the game's canvas until the game starts, almost no words (the user's wish). `main.js` downloads the game behind it. The 3D battlefields are `landing-scene.js` (plain WebGL 2, no library); their land, houses and trees come from each battle's map by `/usr/bin/python3 tools/historia/make_scene.py` (after `make_book.py`), colours are `AIR` in the scene file, fonts by `make_fonts.py`. Western battles come first, Normandy at the start, then Stalingrad and Kursk (the user's wish). Normandy is not built as a battle, so its land and armies are drawn by `make_scene.py` (estimates) and the page marks it "soon"; once it is built, add it to `BUILT` in landing.js and give it its map. A new battle needs a line in `BATTLES` (make_scene), `AIR`, and `ORDER` and `names` (landing.js). `Historia.Open=<battle>` in the URL opens the menu at that battle. The logo is the sword from the team's pitch deck |
| Reading book | `OpenRA.Web/wwwroot/book.js`, drawn by the web page (browser version only), opened by `HistoriaBridge.OpenBook`. Its map is `battle-map.js`, shared with the quiz. Text: `tools/historia/book/<battle>.json`. Everything else in it (calendar, army positions, events, names, map sheet) is taken from the battle's own files by `python3 tools/historia/make_book.py`: rerun it after changing a battle |
| Quiz after a battle | Questions: `OpenRA.Web/wwwroot/quiz/<battle>.json` (English and Georgian). Window: `OpenRA.Web/wwwroot/quiz.js`, drawn by the web page, so it exists only in the browser version. `show` is the day and place the map jumps to on a right answer, `read` the book page about it. The game opens it with a `historia:quiz:` link (`HistoriaBridge.OpenQuiz`, Lua `Historia.Quiz`) |
| Quiz helper (hints, never the answer) | `tools/historia/tutor/server.py`, asks Claude through a Nakle gateway on the test server (container `tutor`, served at `/tutor`; gateway address in `~/.config/historia-aws/tutor-gateway`, out of git), or through `claude -p` when run locally (port 8140). Public, so capped at 20 answers a minute and 500 a day in all. Without it the quiz works and says the helper is not available |
| Date, territory bar and Watch controls (pause, ½× to 8×, chapters, camera) | `HistoriaHudLogic.cs`, `mods/ra/chrome/historia-hud.yaml` |
| Key moments | Watch stops at each on a card: `HistoriaMomentWidget.cs`, data in `Moments` in `<battle>.lua`, text `moment-*` in `map.ftl`. While a battle runs only the date and a territory bar show: the user found the old text panel annoying (a battle without `Moments` still gets it). Play never stops |
| Details | While a battle is paused, dots on places and units, each opening a card: `HistoriaDetailsWidget.cs` (shares `HistoriaCardWidget.cs` with the key moments), data in `Details` in `<battle>.lua`, text `detail-*` in `map.ftl`. They never open by themselves (the user's wish) |
| Script-to-interface bridge, camera, snow | `HistoriaBridge.cs` (world trait), `HistoriaGlobal.cs` (Lua global `Historia`) |
| Battle engine, shared | `mods/ra/scripts/historia-battle.lua`: calendar, keyframe tracking, reinforcements, landmarks, panel, camera |
| A battle | `mods/ra/maps/<battle>/` (`stalingrad`, `kursk`, `alamein`, `bulge`): `<battle>.lua` (its data: calendar, sides, army keyframes, landmarks, events; its rules: supply, weather, who has won), `rules.yaml` (script, place names, units, landmarks), `map.ftl` |
| Rules and text every battle shares | `mods/ra/rules/historia-battle.yaml`, `mods/ra/fluent/historia-battle.ftl` (and `.ka.ftl`); each battle's `map.yaml` lists them before its own |
| Menu background | `mods/ra/maps/historia-shellmap/` runs the Stalingrad script in `shell` mode |
| Logo, load screen, icons, slate skin | drawn by `tools/historia/make_logo.py` |

**A battle is data.** Every army group in `<battle>.lua` has keyframes `{ day, x, y, strength [, x2, y2] }`; day 0 is 17 July 1942 at Stalingrad and 5 July 1943 at Kursk. Watch tracks them (reinforces and wears down to match), Play uses them as arrival dates and as the bot's plan. Positions are cells of `tools/historia/<battle>-layout.json` (map cell minus the one-cell border). What stands on the terrain (players, landmarks, towns, villages, minefields) is `tools/historia/<battle>-map.json`. The Kursk map stretches its battlefields: `python3 tools/historia/place.py kursk <km east> <km north>` turns a real position into a cell.

Rebuild the map after changing the layout, landmarks or houses:

```
./utility.sh ra --historia-terrain tools/historia/kursk-layout.json mods/ra/maps/kursk   # terrain: map.bin, terrain-actors.yaml, crossings.json
python3 tools/historia/build_map.py [battle]        # map.yaml for the battle (no name: every battle, and the menu background)
python3 tools/historia/check_script.py [battle]     # must print "positions to fix: 0"
```

The terrain command reshapes rivers to fit its bridges, so re-run the checker and look at `python3 tools/historia/terrain_view.py mods/ra/maps/<battle> out.png` before trusting old positions. Trees move whenever the layout changes, and a keyframe end on a tree counts as a position to fix.

**Phones.** `platform.js` makes the game for the long side of the screen and draws it smaller on small screens (at least 1000 × 720 game pixels), so the menus fit. One finger drags the map, two zoom, a long press is the right button. Starting asks for full screen sideways; where the browser cannot (iPhone), a note asks to turn the phone.

**Language.** `x.ftl` is overlaid by `x.ka.ftl` when `Game.Language` is `ka` (the default). Any Georgian key can live in `mods/ra/fluent/historia.ka.ftl`; battle text is in `map.ftl` / `map.ka.ftl`. Use the `Regular`, `Bold`, `MediumBold` and `BigBold` fonts for Georgian; `Title` has no Georgian letters.

**Gotchas**

- The rules checker (`./utility.sh ra --check-yaml`) fails on text keys nothing references. That is why the original main menu and sidebars stay loaded under other names (`mods/ra/chrome/classic-*.yaml`, `common|chrome/mainmenu.yaml`): nothing opens them. A key used only from code needs a default `Text:` in the layout or a `[FluentReference]` constant.
- The browser build ships full culture data (`InvariantGlobalization` is off in `OpenRA.Web`): with it on, every text message that takes a number throws and shows its raw key.
- Watch controls call the script directly (`HistoriaBridge.SendCommand`), not through game orders: fine for a local game, wrong for replays or multiplayer.
- Lua scripts load in no fixed order: a battle script must not use engine functions at file level, only inside its own functions.
- Maps not used by Historia live in `mods/ra/unused-maps/`.
- The Watch camera follows its target on a spring with a top speed (`CameraEase`, `CameraSpeed` on `HistoriaBridge`): it starts and stops gently. The user found the old one jerky.
- The Watch camera takes any movement it did not make as the viewer scrolling and stops following (it logs `historia camera: left to the viewer`). That is why `historia-battle.yaml` turns screen shake off.
- In Lua, `actor.Destroy()` waits behind what the unit is doing: call `actor.Stop()` first, or the unit lives on until it finishes its move.
- Run at most two headless test browsers at once. With five, the game fell behind the clock and a Watch run did not reach its end inside the test's time.
- A removal (`-Trait:`) inside a shared template fails when an actor that inherits it has no such trait: put removals on the actor (see `^Place`).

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

https://historia.ge (name in `~/.config/historia-aws/domain`, DNS at domenebi.ge) leads to `/play/` on the same server.

Put the current code at `/play/` with one command. It builds, then updates the running server or starts a new one. While the server answers over SSH it needs no AWS login (that login lasts only a day); a new server, or a new address of this machine, does:

```
packaging/browser/deploy-play.sh     # about 5 minutes; AOT=false for a quicker build that runs slower
```

It is done when it prints `Live at`: by then it has checked that the site serves the new build and opens without a login (`/play/` is public; the stream at `/` keeps its login). Updating restarts `web`, which briefly interrupts the stream.

## Not done yet

What the pitch promises that is not built:

- After Play, the student's own plan beside what really happened. Play ends with a text only.
- Players making their own historical events with AI, and paying schools or users (the business model).
- Better graphics. A 3D look over the same engine was tried on El Alamein (branch `look3d`) and turned down; what to do instead is open.

Also:

- Nobody has played a full game by hand: difficulty of both sides is untuned (`docs/night-report.md` lists what was and was not tested).
- Kursk: the western face of the bulge is left out, and its Play balance was only tried with scripted games (`docs/kursk-spec.md`, section 5). The menu background is still the Stalingrad map.
- Phones were tested only as simulated phones in a desktop browser, not on a real one. Sound and saved games are untested in the browser. Online multiplayer does not work there.
- Both armies share Red Alert's sprites; German and Soviet art, period flags and voice narration are later steps.
- Open facts from the research (Volga freeze date, Soviet markings, per-division tank counts) are not shown in the game.
