# Historia: Battle of Stalingrad, end-to-end spec

Status: agreed in a design interview on 2026-12-16. Items marked **(proposed)** were not confirmed and are the author's pick.

## 1. What we are building

Historia is a history lesson you watch and play. A student opens it in a browser, picks a real battle, and either watches two bots fight it the way it happened, or takes command of one side.

- **Audience:** school students, Georgian first. Many have never played a strategy game.
- **First battle:** Stalingrad, 17 July 1942 to 2 February 1943. More battles follow the same pattern.
- **Platform:** the browser version at `/play/` is the main target. Desktop keeps working as a bonus.
- **Source lesson:** the Georgian "Historia: სტალინგრადის ბრძოლა" page (watch 5 phases, decide, quiz). The game takes over its "watch" step and uses its phase texts. The quiz and the decision cards are **out of scope**.

## 2. The two modes

| | Watch | Play |
|---|---|---|
| Who commands | Two bots | The student commands one side, a bot the other |
| Outcome | Always the historical one | Depends on how you play |
| Length | About 10 minutes, speed control | About 20 to 25 minutes |
| Camera | Automatic, student can take over | Student |
| Fog of war | Off, whole map visible | On |
| Side | Spectator | USSR or Germany, chosen before start |

Both modes share one map and one timeline of real events.

After a battle ends, in either mode, a **quiz** of six questions opens (added 17 December at the owner's request; it had been left out on 16 December). A helper beside it gives hints that grow stronger and never the answer.

Both modes show the **territory overlay** on the minimap (added 16 December at the owner's request; the game view stays clean): each side's ground is softly tinted, a front line runs between them as on a history map, rings mark where the fighting is, and the panel says who leads (share of ground, units, number of battles). A button turns it off. A player sees it built only from the enemy units they can see. The map also carries real place names (towns, stations, rivers, lakes), and the city is rows of buildings on a street grid.

### Watch

- History always wins. Scripted events fire on the timeline; the bots only improvise the fighting in between, so each run is accurate but not identical.
- Five chapters, taken from the lesson. Each shows its date, title and text, and the camera moves to where it happens.
- Controls: pause, speed (slow, normal, fast), jump to any chapter, replay.
- If the fighting drifts from history (for example the Germans are losing too early), the script corrects it quietly with reinforcements or orders so each chapter ends in its historical state.

### Play

- A normal real-time battle. You select units and give orders freely. No decision cards, no pop-up choices.
- **No base building, no ore, no production.** You fight with the real forces and receive reinforcements on the real dates.
- The same events fire as in Watch (bombing of the city, winter, Operation Uranus, the relief attempt), but the result is yours.
- Two difficulty levels: **Easy** (slower enemy bot, a short hint per chapter such as "hold the river bank" or "attack the flanks") and **Normal**.
- A one-minute controls tutorial the first time (select, move, attack, camera).

## 3. Timeline

The battle runs on a visible calendar. Watch compresses about 200 days into about 10 minutes; the calendar runs at a different rate in each chapter (chapter 4 is 5 days in 2 minutes).

| # | Dates | Chapter | What happens on the map | Watch time |
|---|---|---|---|---|
| 1 | Jul to Aug 1942 | Advance to the Volga | German 6th Army (Paulus) crosses the Don and drives east. Soviet 62nd and 64th Armies fall back to the city. 28 Jul: Order No. 227, "Not a step back". | 1.5 min |
| 2 | 23 Aug to 12 Sep 1942 | Germans at the Volga | German tanks reach the Volga at Rynok, north of the city. Mass air raid; the city becomes ruins. 3 Sep: the two German armies join up. 12 Sep: Chuikov takes over the 62nd Army. | 1 min |
| 3 | Sep to Nov 1942 | Fight for every house | Chuikov's 62nd Army holds a narrow strip on the Volga bank. Fighting for the factories, Mamayev Kurgan and Pavlov's House. Reinforcements cross the Volga (13th Guards, night of 14/15 September). 15 Oct: the Tractor Factory falls. The Romanian 3rd Army takes over the northern flank on 10 Oct, the 4th the southern at the end of Oct. | 3 min |
| 4 | 19 to 23 Nov 1942 | Operation Uranus | 19 Nov: Soviet attack from the north on the Romanian 3rd Army. 20 Nov: attack from the south on the Romanian 4th Army. 22 Nov: Soviet tanks seize the Kalach bridge. 23 Nov: the two arms meet at Sovetsky, near Kalach. The 6th Army is surrounded. (Frost from 7 to 9 Nov, ice blocks the ferries 13 to 15 Nov, snow and fog on 19 Nov.) | 2 min |
| 5 | Dec 1942 to 2 Feb 1943 | Encirclement and surrender | Breakout forbidden; air supply covers a fraction of the need. 12 to 23 Dec: Manstein's relief attack from the south-west fails. 10 Jan: the Soviets crush the pocket. 26 Jan: the pocket is cut in two at Mamayev Kurgan. 31 Jan: Paulus is taken prisoner. 2 Feb: the last units surrender. | 2.5 min |

Chapter texts and "what to watch for" questions come from the lesson page, in Georgian, with English translations.

## 4. The map

One map of 200 × 220 km (160 × 176 cells at 1.25 km per cell): from 150 km west to 50 km east and from 100 km north to 120 km south of the city centre. True in layout; the city, a strip 19 km long and 4 km deep, is drawn about four times larger than the steppe with its landmarks in exact north-to-south order. TEMPERAT tileset for the whole battle, with a cold tint from 7 Nov and snowfall from 19 Nov. Each unit stands for a division or part of an army, not for a single tank.

- **Volga** running north-east to south-west past the factories and turning south-east at Krasnoarmeysk, with 25 to 50 km of low east bank kept on the map as the Soviet rear: artillery, reserves, ferry bases. Water tiles, so boats and ferries sail it.
- **Stalingrad** as a long dense strip on the west bank: ruins after chapter 2.
- **Don** in the west with its big bend, and the bridge at **Kalach**.
- **Northern flank** along the Don (Romanian 3rd Army; Soviet bridgeheads at Serafimovich and Kletskaya).
- **Southern flank** in the lake district south of the city (Romanian 4th Army).
- **Kotelnikovo direction** in the south-west, where the relief attempt enters.
- **Airfields** inside the future pocket (Pitomnik, Gumrak) for the air supply.

Named landmarks, built from existing Red Alert buildings and terrain, each with a label: Mamayev Kurgan (a hill), the Tractor Factory, Barrikady and Red October factories, Pavlov's House, the grain elevator, the central railway station, the Volga crossings, Kalach bridge.

Target size: about 400 units alive at once at the peak, and a dense city (about 300 houses on the map). Raised from 300 on 16 December at the owner's request ("more buildings, more people, to look real"); weak school laptops must be checked.

## 5. Sides and forces

| Side | Colour | Formations |
|---|---|---|
| USSR | Red | 62nd Army (Chuikov), 64th Army (Shumilov), 13th Guards Rifle Division, Volga artillery; from November the Southwestern, Don and Stalingrad Fronts |
| Germany | Field grey | 6th Army (Paulus), 4th Panzer Army (Hoth), Luftwaffe; in December the relief force (Manstein) |
| Romania | A third colour, allied to Germany | 3rd Army (north), 4th Army (south). Weaker: mostly infantry, few anti-tank weapons |

- Flags and symbols are the real ones of the period, shown factually as history.
- Units are existing Red Alert art with real names. **(proposed)** starting mapping: rifle infantry for both; medium tank (`2TNK`) as T-34 for the USSR and as Panzer III/IV for Germany with different stats, heavy tank (`3TNK`) as the rare KV-1, light tank (`1TNK`) as T-60/T-70, Panzer 38(t) and Romanian R-2; artillery for both; V2 launcher as Katyusha; Yak as Soviet aircraft and a recoloured plane as Stuka; flak truck as anti-air; supply trucks.
- Removed from the battle: anything that did not exist in 1942 (Tesla, Chrono, Iron Curtain, nuclear weapons, helicopters, jets, mammoth and MAD tanks, hero units).
- New, accurate German and Soviet art is a later step.

## 6. Winning and losing in Play

The battle ends on 2 February 1943 or when one side meets its goal.

- **USSR wins** by holding at least one Volga-bank landmark until 19 November, then closing the ring (Soviet control of both the Kalach bridge and Sovetsky) and destroying or forcing the surrender of the pocket.
- **USSR loses** if the Germans take every Volga-bank landmark and the crossings.
- **Germany wins** by taking the whole Volga bank before 19 November, or, once surrounded, by getting the 6th Army's core out of the ring to the west or linking up with the relief force; this is only practical in the windows 22 to 27 Nov and 19 to 23 Dec, because fuel-starved units move too slowly later.
- **Germany loses** if the pocket is destroyed or still surrounded on 2 February.
- Inside the ring, German units slowly lose strength (supply). Holding both airfields cuts the loss by at most a third (the airlift delivered about 100 tons a day against a 300-ton minimum). Speed drops from 22 Nov (fuel) and firepower from 13 Jan (ammunition).

The end screen says what you achieved and, in two or three sentences, what really happened.

## 7. Menu

Everything from Red Alert that is not needed is hidden, not deleted (skirmish, multiplayer, missions, map editor, extras), so it is easy to bring back and to merge OpenRA updates.

1. **Battle list** is the first screen. Only real, playable battles appear. Today: Stalingrad.
2. **Battle page:** a short introduction and three buttons: Watch, Play as USSR, Play as Germany, plus the Easy/Normal choice.
3. **Settings**, and **Quit** on desktop only.

Nothing else is reachable: no skirmish, multiplayer, missions, replays, map editor, extras, credits, news panel, version or update notices, player profile or login badge. Inside a battle the in-game menu offers only Resume, Restart, Settings and Leave.

## 7a. Logo and branding

The game shows only Historia. No Red Alert, OpenRA or Soviet logo anywhere.

- A new **Historia logo**: the word mark with a neutral history motif (for example a compass rose or a laurel), no star, no hammer and sickle, no faction colours.
- Replaces every place the old logo or icon appears: main menu logo (`logos` in `mods/ra/chrome.yaml`), load screen (`mods/ra/uibits/loadscreen*.png`, `LogoStripeLoadScreen`), mod icons (`mods/ra/icon*.png`, `WebIcon32` in `mod.yaml`), browser page icon and title (`OpenRA.Web/wwwroot/icon.png`, `index.html`), packaging artwork, the window title, and the `README` images.
- The menu background is our own: the Stalingrad map or a plain dark backdrop, not the Red Alert shell map battle.
- Period flags and symbols stay **inside the battle** as history (section 5). They are never used as the game's own branding.

## 8. Language

- Georgian by default, English as a switch.
- Covers our own screens: battle list, battle page, chapter captions, unit and landmark names, objectives, hints, end screen.
- Leftover engine screens (Settings) stay English for now.
- The main game fonts already contain Georgian letters. The large title font does not; titles in Georgian use the main font.

## 9. How it is built

- A new map `mods/ra/maps/stalingrad/` with one Lua script that holds the timeline, shared by both modes. The mode and side come from the battle page.
- The bots are scripted in Lua (attack this landmark, fall back to that line), not the skirmish AI, so they follow history.
- Watch uses the existing spectator view with a new overlay: calendar, caption, chapter and speed controls.
- Menu: new chrome YAML and one new widget logic class for the battle list and battle page.
- Battles are data: adding the next one means a new map folder and an entry in the list, no engine work.
- Engine changes are kept as small as possible. See `AGENTS.md` for the browser build and deployment.

## 10. Build order **(proposed)**

1. New menu with battle list and battle page (buttons start a placeholder map).
2. Stalingrad map: terrain, landmarks, starting forces, unit names.
3. Timeline script and Watch: five chapters, camera, captions, controls.
4. Play for both sides: reinforcements, supply, win and loss rules, Easy and Normal, tutorial.
5. Georgian and English text.
6. Browser build and deploy to `/play/`.

One commit per finished change.

## 11. Done means

- `make check` and `./utility.sh ra --check-yaml` pass; desktop build has no warnings.
- The browser build starts at the battle list, in Georgian, with no Red Alert menu items visible.
- Watch, run three times from start to finish in the browser, ends each time with the German surrender on 2 February, all five chapters shown in order with correct dates, and finishes in 9 to 11 minutes at normal speed.
- Play as USSR and Play as Germany each start, can be won and can be lost; both results were reached in a test.
- No more than about 400 units at once; the browser holds 25 FPS or more during the largest fight on the test machine.
- No unit is named or behaves as post-1942 equipment; accepted stand-ins are those in the report's mapping table.
- **Strict branding check:** a screenshot of every reachable screen (load screen, battle list, battle page, settings tabs, in-game, in-game menu, end screen) and the browser tab shows no Red Alert, OpenRA or Soviet logo and no hidden menu item. Every image file listed in section 7a was opened and looked at, and a text search of the mod's chrome and fluent files for "Red Alert" and "OpenRA" finds nothing a player can see.
- Deployed to `/play/` and a full Watch run checked there.

## 11a. How it is tested

Every change is tested before its commit, and the result is written in the commit message when it is not obvious.

**Where**

- **Local browser build** first: `http://127.0.0.1:<port>/`, no login.
- **Live site** after each deploy: `/play/` on the test server, which opens without a login.
- Driven through the owner's Chrome (Claude in Chrome): real clicks, screenshots, and the browser console read for errors.
- Desktop: build only, plus `make check` and the YAML check. The desktop game is launched once before the final deploy.

**Each change**

- `make check`, `./utility.sh ra --check-yaml`, and the unit tests pass.
- The browser build loads to the battle list with no console errors and no Lua errors.
- The thing that changed is used by hand in the browser and a screenshot is looked at, not assumed.

**Each milestone**

| Milestone | Test |
|---|---|
| Menu | Every button clicked. Screenshot of each screen. No hidden item reachable by mouse or by hotkey. |
| Map | Screenshot of the whole map compared by eye with a real map of the battle: rivers, city, Kalach, flanks and every landmark in the right place and labelled. |
| Watch | Three full runs at normal speed. For each: time taken, a screenshot at the start and end of every chapter, the date shown, who holds each landmark. All must match the timeline. Then pause, each speed, jump to each chapter, replay. |
| Play | One full game per side on Normal, one per side on Easy. A win and a loss reached for each side (losing on purpose counts). Reinforcements arrive on their dates; supply loss starts when the ring closes. |
| Language | Every screen in Georgian and in English. No missing text, no boxes instead of letters, no text cut off or overflowing. |
| Branding | The strict check in section 11. |
| Performance | FPS and tick time recorded during the largest fight (Uranus) in the browser. Unit count recorded. |
| Accuracy | Every date, name, number and landmark in the game checked against `reports/Stalingrad battle game accuracy.md`. Anything the report marks disputed or legend is worded as such. |

**Rules**

- A test that fails is fixed or reported, never skipped silently. What was not tested is listed in the final summary.
- Bugs found while testing get their own commit.
- The final summary gives, for each line of section 11, pass or fail with the evidence (screenshot path, timing, command output).

## 11b. Research

`reports/Stalingrad battle game accuracy.md` is the source of truth for facts: landmark coordinates, forces per phase with suggested unit counts, 60 dated events, the history-to-game mapping table, and wording for disputed stories. Notes behind it are in `research_notes/`. Where this spec and the report disagree on a fact, the report wins.

- **Prototype first**, on a blank 160 × 176 map, before building the real one: a local game where the only human is a spectator; Lua and screen tint in the browser; 300 units at 25 FPS in the browser. Any of these failing changes the design.
- **C# work the design needs** (Lua and YAML cannot do it): pause, speed and jump-to-chapter in a live game; the calendar and caption panel; the Georgian/English switch; turning snowfall on mid-game; smooth camera moves that yield to the student.
- **Accepted gaps:** both sides share sprites (identity by colour, name and markings); no dive-bombers or air combat (German air power is scripted raids); no railway, grain elevator or trench art (labelled stand-ins); the Volga cannot freeze (ferries slow down instead); flat terrain (Mamayev Kurgan gets a range bonus).
- **Wording for students:** raid deaths as a range, never one number; Pavlov's House as a symbol, not a major objective; the Zaitsev duel as legend; cold as "about −25 to −30 °C"; "more than a quarter of a million" surrounded.
- **Open facts to close** before text is final: the date the Volga froze, Soviet markings and flags of 1942, per-division tank counts, exact front lines for 18 Nov and January.

## 12. Not in this version

Quiz, decision cards, other battles, new unit art, voice narration, multiplayer, saving a battle in progress, translating engine screens.
