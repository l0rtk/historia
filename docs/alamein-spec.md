# Historia: Second Battle of El Alamein, spec

17 December 2026. Chapter 4 of the story. It follows `docs/stalingrad-spec.md` in everything not said here (Watch and Play, menu, language, branding, testing). Facts come from `reports/El Alamein battle game accuracy.md`; where this spec and the report disagree on a fact, the report wins. Items marked **(choice)** were decided while building, not by the report or the owner.

## 1. The map

| | |
|---|---|
| Frame | 140 × 91 km: 115 km west to 25 km east of El Alamein station, 38 km north to 53 km south |
| Scale | 0.75 km per cell, the northern box drawn 2.5 times larger |
| Size | 220 × 151 cells (`tools/historia/alamein-layout.json`) |
| Tileset | DESERT |

The frame and the scale are the report's. The box where the battle was decided is stretched, as Stalingrad's city was; the order of places stays exact **(choice of the factor and of the box's edges)**:

| Band | Stretch | Why |
|---|---|---|
| 22 to 5.5 km west of the station | 2.5 × east–west | Tel el Aqqaqir, Kidney, Point 29, Tel el Eisa and both start lines |
| 11.75 km north to 3.25 km south | 2.5 × north–south | The coastal salient down to Miteirya Ridge |

`python3 tools/historia/place.py alamein <km east> <km north>` gives the cell of any real position.

**What is drawn**

- **The sea** along the whole north edge. The coast runs through the report's six distances (4 km north of the station, 11 km at Tel el Eisa, 17 km at Sidi Abd el Rahman, 28 km at El Daba, 35 km at Fuka); between them it is straight.
- **The Qattara Depression** in the south: a cliff along its lip that nothing crosses, with broken ground below. The lip runs through the three gazetteer points (Minqar Abu Dweis, Naqb Abu Dweis, Naqb al Rahlan) and the south end of the British line; between them it is inferred.
- **Ridges** as lines of boulders that armies walk over: Miteirya, Ruweisat, Alam el Halfa, Tell el Makh Khad, the heights of Himeimat, Jebel Kalakh and El Taqa, and the Fuka escarpment. Their length and direction are not sourced **(choice)**. Kidney and Point 29 get no hill: a flag and a name, as the report asks.
- **The railway and the coast road** from the east edge to the west edge, drawn as one line because they lie closer together than the road tiles can show; in the stretched box the coast road is its own line between the railway and the sea. The **Rahman track** from Sidi Abd el Rahman south past Tel el Aqqaqir. All are drawn as roads.
- **Settlements:** a few desert houses at each station (El Imayid, El Alamein, Tel el Eisa, Sidi Abd el Rahman, Ghazal, El Daba, Galal, Fuka). There were no towns.
- **Minefields:** the Axis "Devil's gardens" as two belts from the sea to the depression, the southern pair being the captured belts January and February: 185 anti-tank mines that everybody can see. A vehicle that drives onto one is damaged (a gun is destroyed) and the mine is gone; men walk over them, and the side that laid them drives over them unharmed. The belts' exact lines are estimates, as in the report. The engine could show a belt that damages; one that only slows was not tried.

Where the report's estimates do not fit each other, the picture was made consistent inside their margins **(choice)**: Thompson's Post stands 2 km west-south-west of the estimate, on the inland side of the railway and west of the British line, as its description requires; the coast road is its own line only where the report places it; the mine belts follow the British line 2 km and 4–5 km to the west.

## 2. Calendar and chapters

Day 0 is 23 October 1942, the last day is 19 (11 November). A day's number is its date and hour: day 10.05 is 2 November, 01:05. The battle opens at midday on 23 October so that the first chapter shows both armies before the barrage.

| # | Days | Dates | Chapter | Watch |
|---|---|---|---|---|
| 1 | 0.5 to 2 | 23–24 October | Lightfoot | 2 min 12 s |
| 2 | 2 to 5.9 | 25–28 October | The dogfight | 1 min 48 s |
| 3 | 5.9 to 10 | night of 28/29 October–1 November | Thompson's Post | 1 min 24 s |
| 4 | 10 to 13 | 2–4 November | Supercharge | 2 min 36 s |
| 5 | 13 to 19 | 5–11 November | Pursuit | 2 min |

Watch is 15,000 ticks, 10 minutes. Play runs 2.3 times slower, about 23 minutes. The five chapters are the report's proposal. What happened before (Alam el Halfa, Montgomery's arrival, Rommel's sick leave, the deception plan Bertram) is shown as dated events at the start of chapter 1. The last five days of the pursuit happened west of the map (Mersa Matruh, Sidi Barrani, Halfaya Pass) and are told as dated events while the map shows the empty battlefield.

## 3. Landmarks

Each has a label and an owner that Watch sets from history and Play from who stands there. Stations are houses; points in the open desert are flags.

| Landmark | History |
|---|---|
| El Alamein station, Tel el Eisa station, Ruweisat Ridge, Alam el Halfa | British throughout |
| Miteirya Ridge | Axis; British from 08:00 on 24 October |
| Kidney | Axis; fought over from 24 October; British from 4 November |
| Point 29 | Axis; British from midnight of 25/26 October; fought over 26–28 October |
| Thompson's Post | Axis; British from 3 November (found empty) |
| Tel el Aqqaqir | Axis; fought over from 2 November; British from 06:15 on 4 November |
| Deir el Munassib | Axis; fought over 23–25 October; British from 4 November **(choice of date: the withdrawal began on the night of 2/3 November)** |
| Qaret el Himeimat | Axis; British from 4 November **(choice of date, as above)** |
| Sidi Abd el Rahman | Axis; British from 5 November **(choice of date: the general retreat was ordered at 17:30 on 4 November)** |
| El Daba, Galal | Axis; British from 5 November **(inferred: on that day the pursuit was already west of both)** |
| Fuka | Axis; British from 6 November |

Place names without an owner: Trig 33, Snipe, Woodcock, El Wishka, Tell el Makh Khad, Deir el Dhib, Deir el Shein, El Mreir, Bab el Qattara, Deir el Muhafid, Deir el Ragil, Jebel Kalakh, El Taqa, Naqb Abu Dweis, Samaket Gaballa, El Imayid, Ghazal, the Rahman track, the sea, the depression, and the roads to Alexandria and Mersa Matruh at the map's edges.

## 4. Forces

Three players: **Britain** against **Germany** and **Italy**. Britain and Germany are playable. Someone who plays Germany commands the Italian divisions too, as Rommel did **(choice)**; in Watch the Italians keep their own colour.

386 units on 23 October (232 British, 154 Axis), in the report's proportions (its "game units" column): one tank unit for about 12 tanks (14 for Italian mediums), twelve infantry units for a division, one gun unit for 30–35 guns.

| Side | Groups, north to south |
|---|---|
| Britain, XXX Corps | 9th Australian Division, 51st (Highland) Division, 2nd New Zealand Division with 9th Armoured Brigade, 1st South African Division, 4th Indian Division; from 1 November the 151st and 152nd Brigades for Supercharge |
| Britain, X Corps | 1st Armoured Division (with the one unit of Churchills), 10th Armoured Division; they start near El Imayid and enter the lanes at 02:00 on 24 October |
| Britain, XIII Corps | 50th (Northumbrian) Division with the Greek brigade, 44th (Home Counties) Division, 7th Armoured Division, the Free French |
| Germany | 164th Light Africa Division, 15th Panzer Division, 90th Light Africa Division, the 88 mm guns and army artillery on the Rahman track, Ramcke Parachute Brigade, 21st Panzer Division |
| Italy | Trento, Bologna, Littorio, Trieste, Brescia, Folgore, Pavia, Ariete |

Where the report gives no place, the groups stand by its order of battle **(choice)**: 90th Light behind Sidi Abd el Rahman and Trieste at Ghazal ("held back near the coast"), Pavia behind Folgore toward Jebel Kalakh (in the line or behind it is unresolved), the Ramcke battalions between Brescia and Folgore.

Units are Red Alert art under period names. British: Sherman, Grant, Crusader, Stuart, Valentine, Churchill (one unit), 25-pounder, Priest, 6-pounder, and infantry named by nation (Australian, Highland, New Zealand, South African, Indian, British, Greek, Free French, motor infantry). German: Panzer III with the short and the long gun, Panzer IV, Pak 38, 88 mm Flak, artillery, infantry, paratroopers. Italian: M13/40, Semovente 75/18, 47 mm anti-tank guns, artillery, infantry, Folgore paratroopers. Shermans are only in the north; Stuarts only with 7th Armoured Division. No Tiger, no rocket launcher, no Panther, no assault gun, no Matilda.

Rules that carry the report's lessons:

- **Fuel.** In Play, from 26 October, when the tanker Proserpina is sunk, every Axis vehicle drives at a little over half speed: an armoured division can cross the map once. In Watch the armies are where history had them, and the sinkings are told as events.
- **Repairs.** British tank groups are replaced in Play up to their strength in history; Axis ones are not. In Watch the British tank line stays near four fifths while the German one collapses.
- **Night.** The calendar has hours: the screen darkens from dusk to dawn, less under the full moon of the first nights than at Supercharge. Every big attack starts in the dark, as it did. The moon's phase after 23 October is computed, not sourced **(choice)**.
- **Dust** hangs over the barrage and the mine lanes on the first night; **rain** greys the screen from midday on 6 November through 7 November and slows every vehicle that is not on the road.
- **Mines** damage tanks in the belts.
- **Digging in.** A unit that has stood on one spot for 375 ticks (a few hours of the calendar) is dug in: it takes 55% of the damage and deals 125%. A unit that moves is in the open. Every unit starts dug in. This is why Rommel's counter-attacks on Point 29 and Snipe cost him his tanks, and why an attack has to be prepared **(choice of the numbers)**.
- **Hitler's order.** In Watch the Axis line stands still from 13:30 on 3 November to 17:30 on 4 November, then breaks.
- **Italian infantry** without vehicles stays where it is after 4 November and is taken prisoner (its units leave the map).

Rules that make it playable **(choice)**: units die more slowly than in Red Alert; tanks do not run infantry over. In Play the Axis bot does not start its retreat before the British hold Tel el Aqqaqir, and then starts it at once; when British troops come within 10 cells of Tel el Aqqaqir it sends its panzer and motorised divisions there, and the British bot sends its armour to El Alamein station when Axis troops come within 14 cells of it.

Left out **(choice)**: aircraft as units (air power is scripted raids, nearly all British), armoured cars, Panzer II and L6 light tanks, the Bishop, mine-clearing flail tanks, mine detectors and cleared lanes as objects, the named tracks (Sun, Moon, Star and the others), the Springbok track (its course was not recovered), a fuel gauge on screen (the fuel rule is told by events and felt in speed), salt marsh and dunes on the coast, the 94 British tanks the report's own table leaves out.

## 5. Winning and losing in Play

- **Britain wins** when it holds El Daba and Fuka at once: the Panzerarmee has lost its supply point and the line it meant to stop on.
- **Germany wins** if Britain has not done that when 11 November ends, or at once by holding El Alamein station for two days (the objective on screen names only the first; it has no room for both).

Easy and Normal work as at Stalingrad. The end text says what was achieved and what really happened.

What scripted games gave on the final rules (`tools/historia/test/play_run.sh`, `BATTLE=alamein`, 4x speed):

| Game | Easy | Normal |
|---|---|---|
| Britain, no orders (`britain-idle`) | Germany wins on 11 November | not run |
| Germany, no orders (`germany-idle`) | the British break through on 4 November; Britain wins on 6 November | not run |
| Britain, everything to Tel el Aqqaqir, then El Daba and Fuka (`britain-win`) | break-through on 24 October with 111 of 232 units left; Britain wins on 27 October | break-through on 24 October with 64 units left; Britain wins on 25 October |
| Germany, everything back to El Daba at once, and hold it (`germany-win`) | Germany wins on 11 November | Germany wins on 11 November |
| Germany, everything to El Alamein station (`germany-attack`) | the Panzerarmee is destroyed by 2 November; Britain wins on 6 November | not run |

Nobody has played it by hand, and the difficulty is not tuned. A British player who throws the whole army at one point on the first night wins about ten days earlier than history did, at the price of half the army or more. Thicker mine belts (535 mines) with stronger digging-in were tried once: the British bot then needed until 8 November and lost two thirds of its units against an Axis player who gave no orders, so the first numbers were kept.

## 6. Wording

The report's myth table is followed: "nearly 900 guns", "about 450,000 mines", both the 2 : 1 in all tanks and the 422 Shermans and Grants against about 120 German tanks that could match them, "about 30 tanks destroyed by 19 guns" at Snipe, "about 70–100" Axis tanks on 2 November, the 9th Armoured Brigade's losses as numbers, "Hitler's order delayed the retreat by a day", "fuel shortage, then rain", Italian units shown fighting and stranded, "the turning point in the desert", Churchill's "end of the beginning". Losses: "about 13,500" for the Eighth Army and "between 30,000 and 60,000, most of them prisoners" for the Axis.

Nothing the report marks as disputed or unknown is shown as fact: no time for Stumme's death or von Thoma's capture, no verdict on whether the battle was needed, no place for Ariete's last stand, no date for Snipe's evacuation, no temperatures or sandstorms, and no statement of which Italian divisions were destroyed on 4 November other than Ariete.

## 7. Not in this version

New art, voice, aircraft, the pursuit west of Fuka as terrain, the menu background (it stays the Stalingrad map).
