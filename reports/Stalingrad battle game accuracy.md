# Stalingrad fits the engine, not the spec

The battle can be built accurately on the existing Red Alert assets, but only if the spec changes in about twenty places first. The history is well enough documented to fix a map frame, a force list and a 60-event calendar: every decisive place except the two airlift bases fits inside one **200 km wide by 220 km tall** frame (160 × 176 cells at 1.25 km per cell), the forces swing from a German edge of about 1.4:1 in July to a Soviet edge of about 2:1 on 19 November, and the pocket starved on an airlift that delivered roughly **100 tons a day against a 300-ton survival minimum**. The engine's simulation side needs no new code for any of this: reinforcements, air raids, supply attrition, landmark capture, winter penalties and win conditions are all YAML plus Lua. The limits are visual and interface-level: both armies share one set of sprites (three tank sprites must cover seven real tank types), there is no railway, trench, towed gun or grain-elevator art, the Volga cannot freeze, and Watch-mode speed controls, runtime snowfall and the Georgian/English switch each need a small C# change. The spec is wrong or loose on several historical points, the most visible being that the Uranus pincers met at **Sovetsky on 23 November**, not at Kalach, and that "the city becomes ruins" hides a death toll that sources put anywhere from 955 to 70,000. Everything marked "design inference" below is a recommendation derived from the cited figures, not a sourced fact; nothing in the game-capability findings has been run in-game or in the browser.

## One 200 × 220 km frame holds every decisive place except the airlift bases

The geography that matters is a triangle. The Don's great bend comes within about 55–65 km of the Volga, with **Kalach 73 km due west of the city centre**; XIV Panzer Corps covered "thirty-six miles" from its Don bridgehead at Vertyachy to the Volga at Rynok in about twelve hours on 23 August ([Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html), [Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). The northern Uranus blow came out of Soviet bridgeheads at Serafimovich and Kletskaya against a Romanian 3rd Army front of 138–140 km; the southern blow came through the chain of lakes (Sarpa, Tsatsa, Barmantsak) 40–73 km south of the city; and the relief attempt came up from Kotelnikovo across two parallel steppe rivers, the Aksay and the Myshkova ([Romanian armies](https://en.wikipedia.org/wiki/Romanian_armies_in_the_Battle_of_Stalingrad), [Ziemke ch. XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html), [Operation Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)).

Computed from the cited coordinates, Serafimovich sits 130 km west and 97 km north of the centre, Kotelnikovo 103 km west and 120 km south, and Leninsk 50 km east. A frame running from 150 km west to 50 km east and from 100 km north to 120 km south therefore contains both Uranus start lines, the link-up point, the whole pocket, the relief route and the Soviet east-bank rear. That is 160 × 176 cells at 1.25 km per cell, well inside what already ships (the largest maps are 192 × 192, 204 × 161 and 218 × 146, per the `map.yaml` files under `mods/ra/maps/`). This frame is a design inference. Only **Morozovsk (about 200 km WSW) and Tatsinskaya (about 245 km WSW)**, the airlift bases, fall outside it and need an off-map marker on the western edge ([Morozovsk](https://en.wikipedia.org/wiki/Morozovsk), [Tatsinskaya](https://ru.wikipedia.org/wiki/Тацинская)).

The spec's description of the Volga as "on the east edge, running north to south" needs correcting. The river runs north-east to south-west past the factory district, then south, then turns sharply south-east at Krasnoarmeysk; the west bank slants about 12 km westward between Rynok and the grain elevator, and 25–50 km of low floodplain east of the river (Krasnaya Sloboda, Srednyaya Akhtuba, Leninsk) was the Soviet artillery and supply rear ([Krasnoslobodsk](https://ru.wikipedia.org/wiki/Краснослободск_(Волгоградская_область)), [Srednyaya Akhtuba](https://ru.wikipedia.org/wiki/Средняя_Ахтуба)). The west bank is the high one, a line of bluffs that sheltered Soviet dugouts and landing stages ([Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html)).

### The city is a ribbon 19 km long and at most 4 km deep

The built-up core was "strung out over some twelve miles along the Volga" and nowhere more than two and a half miles deep, with suburbs taking the whole strip from Rynok to Krasnoarmeysk to about 36 km ([Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html)). At 1.25 km per cell that is 16 cells by 3, and Pavlov's House, Station No. 1 and the Univermag all fall in the same cell, while the factory stand-ins are 3 × 3 and 3 × 4 cells each. The city therefore has to be drawn at roughly **four times the scale of the steppe** (about 0.3 km per cell, giving a strip about 65 cells long and 13 deep), keeping the north-to-south order exact and compressing the empty ground north of Orlovka and south of Beketovka to compensate. This is a design inference, and it is consistent with the spec's "schematic in scale but true in layout".

The order along the bank, north to south, is Rynok, Spartakovka, Tractor Factory, Barrikady, Red October, the Lazur chemical plant, Mamayev Kurgan, the oil tanks, Pavlov's House and the central landing, Station No. 1 and the Univermag, the Tsaritsa gully, the grain elevator, Yelshanka, Kuporosnoye, Beketovka and Sarepta/Krasnoarmeysk ([Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html)). Beketovka and Krasnoarmeysk stayed Soviet for the whole battle and belong outside the German line as the southern anchor.

### Landmark table

Reference centre is the Square of the Fallen Fighters, 48.7083 N, 44.5150 E ([ru.wikipedia](https://ru.wikipedia.org/wiki/Площадь_Павших_Борцов)). Coordinates are the modern positions from the linked article. **East and north offsets and distances are calculated from those coordinates and are inferences, not sourced figures**; negative east means west, negative north means south. To place a point on the suggested frame, cell x = (150 + east) / 1.25 and cell y = (100 − north) / 1.25, before the city magnification is applied.

| Landmark (1942 name) | Lat N | Lon E | East km | North km | Distance | Role | Source |
|---|---|---|---|---|---|---|---|
| Rynok | ~48.835 | ~44.655 | +10 | +14 | 17 km NE | Volga reached 23 Aug; Soviet enclave to the end | estimate between Latoshinka and Spartanovka; no article coordinate |
| Spartakovka | 48.8167 | 44.6333 | +9 | +12 | 15 km NE | Gorokhov's northern bridgehead | [ru.wiki](https://ru.wikipedia.org/wiki/Спартановка) |
| Tractor Factory (STZ) | 48.8022 | 44.6061 | +7 | +10 | 12 km NNE | Fell 14–15 Oct; last German pocket 2 Feb | [ru.wiki](https://ru.wikipedia.org/wiki/Волгоградский_тракторный_завод) |
| Barrikady gun factory | 48.776 | 44.580 | +5 | +8 | 9 km NNE | Taken 16–17 Oct | [ru.wiki](https://ru.wikipedia.org/wiki/Баррикады_(производственное_объединение)) |
| Lyudnikov's Island | 48.7738 | 44.5877 | +5 | +7 | 9 km NE | 700 × 400 m pocket cut off 11 Nov | [ru.wiki](https://ru.wikipedia.org/wiki/Остров_Людникова) |
| Red October steel works | 48.762 | 44.562 | +4 | +6 | 7 km NNE | Attacked from 23 Oct, never fully taken | [ru.wiki](https://ru.wikipedia.org/wiki/Красный_Октябрь_(Волгоград)) |
| Mamayev Kurgan (Height 102.0) | 48.7422 | 44.5369 | +2 | +4 | 4 km NNE | Dominant hill; pocket split here 26 Jan | [ru.wiki](https://ru.wikipedia.org/wiki/Мамаев_курган) |
| Pavlov's House | 48.7160 | 44.5317 | +1.2 | +0.9 | 1.5 km NE | Strongpoint on 9 January Square | [ru.wiki](https://ru.wikipedia.org/wiki/Дом_Павлова) |
| Station No. 1 | 48.7125 | 44.5136 | −0.1 | +0.5 | 0.5 km NNW | Changed hands repeatedly 14 Sep | [ru.wiki](https://ru.wikipedia.org/wiki/Волгоград_I) |
| Univermag (Paulus HQ) | 48.7088 | 44.5165 | 0 | 0 | 0.1 km | Paulus captured 31 Jan | [ru.wiki](https://ru.wikipedia.org/wiki/ЦУМ_(Волгоград)) |
| Tsaritsa gully mouth | 48.6975 | 44.5142 | 0 | −1 | 1.2 km S | Splits the centre; Germans at its mouth 24 Sep | [ru.wiki](https://ru.wikipedia.org/wiki/Царица_(приток_Волги)) |
| Grain elevator | 48.6882 | 44.4830 | −2 | −2 | 3.2 km SW | Fight of 17–22 Sep | [ru.wiki](https://ru.wikipedia.org/wiki/Элеватор_(Волгоград)) |
| Kuporosnoye | 48.6539 | 44.4544 | −5 | −6 | 7.5 km SW | Germans on the Volga 10 Sep; splits 62nd from 64th Army | [ru.wiki](https://ru.wikipedia.org/wiki/Купоросный) |
| Beketovka | 48.5896 | 44.4333 | −6 | −13 | 14.5 km SSW | 64th Army anchor; Soviet all battle | [ru.wiki](https://ru.wikipedia.org/wiki/Бекетовка_(Волгоград)) |
| Krasnoarmeysk / Sarepta | 48.517 | 44.567 | +4 | −21 | 22 km S | Southern end of the strip; Volga turns SE | [ru.wiki](https://ru.wikipedia.org/wiki/Красноармейский_район_(Волгоград)) |
| Krasnaya Sloboda | 48.70 | 44.5667 | +4 | −1 | 3.9 km ESE | East-bank ferry base opposite the centre | [ru.wiki](https://ru.wikipedia.org/wiki/Краснослободск_(Волгоградская_область)) |
| Srednyaya Akhtuba | 48.71 | 44.87 | +26 | 0 | 26 km E | East-bank rear | [ru.wiki](https://ru.wikipedia.org/wiki/Средняя_Ахтуба) |
| Leninsk | 48.70 | 45.20 | +50 | −1 | 50 km E | Eastern map edge | [ru.wiki](https://ru.wikipedia.org/wiki/Ленинск_(Волгоградская_область)) |
| Orlovka | 48.8465 | 44.5338 | +1 | +15 | 15 km N | Salient broken into 30 Sep; pocket's NE corner | [ru.wiki](https://ru.wikipedia.org/wiki/Орловка_(село,_Волгоградская_область)) |
| Kotluban station | 48.9479 | 44.2208 | −22 | +27 | 34 km NW | Soviet attacks on the land bridge, Sep | [ru.wiki](https://ru.wikipedia.org/wiki/Котлубань_(станция)) |
| Gumrak airfield | 48.7869 | 44.3497 | −12 | +9 | 15 km NW | Reserve airfield; lost 21/22 Jan | [ru.wiki](https://ru.wikipedia.org/wiki/Гумрак_(аэропорт)) |
| Pitomnik airfield | 48.7425 | 44.2500 | −20 | +4 | 20 km W | Main airlift field; lost 16 Jan (coordinate rounded, good to 2–3 km) | [en.wiki](https://en.wikipedia.org/wiki/Pitomnik_Airfield) |
| Voroponovo station | 48.6812 | 44.3363 | −13 | −3 | 13.5 km WSW | Minor strip; Soviet breakthrough 22 Jan | [ru.wiki](https://ru.wikipedia.org/wiki/Им._Максима_Горького_(станция)) |
| Karpovka | 48.7047 | 43.9767 | −40 | 0 | 40 km W | Pocket strip; fell 13 Jan | [ru.wiki](https://ru.wikipedia.org/wiki/Карповка_(Волгоградская_область)) |
| Marinovka | 48.6894 | 43.8283 | −51 | −2 | 50 km W | Western tip of the pocket | [ru.wiki](https://ru.wikipedia.org/wiki/Мариновка_(Волгоградская_область)) |
| Vertyachy | not found | not found | — | — | ~52 km WNW | German Don crossing 21–22 Aug | distance calculated in notes; [Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| Kalach-na-Donu (bridge) | 48.70 | 43.5167 | −73 | −1 | 73 km W | Don bridge seized 22 Nov | [en.wiki](https://en.wikipedia.org/wiki/Kalach-na-Donu) |
| Sovetsky (link-up) | ~48.645 | ~43.612 | −66 | −7 | ~67 km W | Ring closed 23 Nov; position inferred from modern Pyatimorsk, unconfirmed | [ru.wiki](https://ru.wikipedia.org/wiki/Пятиморск) |
| Rychkovsky (Chir–Don junction) | 48.4711 | 43.2633 | −92 | −26 | 96 km WSW | German bridgehead nearest the pocket | [ru.wiki](https://ru.wikipedia.org/wiki/Рычковский) |
| Nizhny Chir | 48.3642 | 43.0889 | −105 | −38 | 112 km WSW | Chir front; evacuated 14 Dec | [ru.wiki](https://ru.wikipedia.org/wiki/Нижний_Чир) |
| Surovikino | 48.60 | 42.85 | −122 | −12 | 123 km W | Chir line, near west edge | [en.wiki](https://en.wikipedia.org/wiki/Surovikino) |
| Kletskaya | 49.3147 | 43.0619 | −106 | +67 | 126 km WNW | 21st Army bridgehead, 19 Nov | [en.wiki](https://en.wikipedia.org/wiki/Kletskaya) |
| Serafimovich | 49.5833 | 42.7333 | −130 | +97 | 162 km NW | 5th Tank Army bridgehead, 19 Nov | [en.wiki](https://en.wikipedia.org/wiki/Serafimovich_(town)) |
| Kremenskaya–Sirotinskaya | 49.4786 / 49.2556 | 43.4567 / 43.6758 | −77 / −61 | +86 / +61 | 115 / 86 km NW | Bridgehead kept from 16–18 Aug | [ru.wiki](https://ru.wikipedia.org/wiki/Кременская) |
| Perelazovsky | 49.14 | 42.5753 | −142 | +48 | 150 km WNW | Deep objective, reached 21 Nov | [ru.wiki](https://ru.wikipedia.org/wiki/Перелазовский_(Клетский_район)) |
| Lake Sarpa | 48.3578 | 44.6292 | +8 | −39 | 40 km SSE | Start of the southern breakthrough, 20 Nov | [ru.wiki](https://ru.wikipedia.org/wiki/Сарпа_(озеро,_Волгоградская_область)) |
| Lake Tsatsa | 48.1717 | 44.6542 | +10 | −60 | 61 km S | Lake chain | [ru.wiki](https://ru.wikipedia.org/wiki/Цаца_(озеро)) |
| Lake Barmantsak | 48.0603 | 44.6636 | +11 | −72 | 73 km S | Lake chain | [ru.wiki](https://ru.wikipedia.org/wiki/Барманцак) |
| Abganerovo station | 48.1381 | 44.1099 | −30 | −63 | 70 km SSW | 4th Panzer Army axis, Aug | [ru.wiki](https://ru.wikipedia.org/wiki/Абганерово_(станция)) |
| Myshkova at Gromoslavka | 48.1967 | 43.6214 | −66 | −57 | 87 km SW | Furthest point of the relief, 19 Dec | [ru.wiki](https://ru.wikipedia.org/wiki/Громославка) |
| Verkhne-Kumsky | 48.09 | 43.4383 | −80 | −69 | 105 km SW | Three-day tank battle, 13–16 Dec | [ru.wiki](https://ru.wikipedia.org/wiki/Верхнекумский) |
| Aksay village | 47.9569 | 43.9764 | −40 | −84 | 93 km SSW | Aksay river line | [ru.wiki](https://ru.wikipedia.org/wiki/Аксай_(Волгоградская_область)) |
| Kotelnikovo | 47.6333 | 43.1333 | −103 | −120 | 157 km SW | Relief start line; southern map edge | [ru.wiki](https://ru.wikipedia.org/wiki/Котельниково) |
| Morozovsk (off-map) | 48.3667 | 41.8333 | −198 | −38 | 201 km WSW | Airlift base; given up 5 Jan | [en.wiki](https://en.wikipedia.org/wiki/Morozovsk) |
| Tatsinskaya (off-map) | 48.1969 | 41.2731 | −239 | −57 | 246 km WSW | Airlift base; raided 24 Dec | [ru.wiki](https://ru.wikipedia.org/wiki/Тацинская) |

Several positions remain unsourced and should be placed by eye from a period map: the Lazur plant and its rail loop, the central landing stage, Zaitsevsky Island (it lies in the river opposite Barrikady and Red October), Basargino and the Stalingradsky strip, and the numbered Volga crossings. One Wikipedia article gives coordinates for a different village called Sovetsky near Verkhne-Kumsky; do not use it. The pocket itself measured about **50 km east to west and 40 km north to south** on formation, with the outer Soviet ring about 16 km beyond the inner one ([Operation Uranus](https://en.wikipedia.org/wiki/Operation_Uranus)); its outline through Rynok, Orlovka, Kuzmichi, Dmitriyevka, Marinovka, the Karpovka valley and Kuporosnoye is a reconstruction from named places, not a traced period line.

### Terrain and weather the map must carry

The steppe is "generally flat and treeless but cut by deep balkas", which favoured the defender; the city was concrete and brick only in the factories and the centre, with the workers' settlements made of "small, tightly packed, unpainted, one-story, wooden houses" that burned to their chimneys in the August raids ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html), [Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html), [Bombing of Stalingrad](https://en.wikipedia.org/wiki/Bombing_of_Stalingrad)). The season calendar that the sources support is heat and dust to early September, rain and mud around 14–21 October, hard frost from 7–9 November, drift ice on the Volga from 13–15 November that crippled the ferries, snow and fog on 19–20 November, near-freezing weather through much of December and about −26 °C on 26 December ([Ziemke ch. XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html), [Ziemke, Stalingrad to Berlin ch. IV](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-4.html)). The date the main Volga channel froze solid enough to cross was not found in any source read; only a side channel at Zaitsevsky Island is sourced as solid on 4 December ([Остров Людникова](https://ru.wikipedia.org/wiki/Остров_Людникова)).

## Forces swing from a 1.4:1 German edge to a 2:1 Soviet one, and fit in 300 units

The force story has four numbers that matter for balance. In July the Stalingrad Front had about **160,000–187,000 men and 360–400 tanks** against a 6th Army of about **250,000–270,000 men and 500–740 tanks** with up to 1,200 supporting aircraft ([Сталинградская битва](https://ru.wikipedia.org/wiki/Сталинградская_битва), [Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). In the city in mid-September the 62nd Army had about 20,000 men, 90 tanks and 700 mortars, and the Germans could put only six full divisions and parts of three into the streets ([Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad), [globeatwar.com](https://globeatwar.com/node/1406), the latter an unsourced secondary site). For Uranus three Soviet fronts massed about **1.0–1.14 million men, 804–900 tanks and 13,400 guns and mortars** against roughly 400,000 Germans in 6th and 4th Panzer Armies and 143,000–200,000 Romanians; Ziemke rejects Soviet-era claims of near parity and puts the overall ratio at about 2:1 ([Operation Uranus](https://en.wikipedia.org/wiki/Operation_Uranus), [Ziemke, Stalingrad to Berlin ch. III](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html)). By 10 January the Don Front's seven armies had 212,000–281,000 men and about 250 tanks, roughly parity in men with the pocket, but nearly 7,000 guns, launchers and mortars against an army out of fuel and shells ([Operation Koltso](https://en.wikipedia.org/wiki/Operation_Koltso), [Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)).

Three features of the order of battle should shape unit design. German panzer divisions at Stalingrad were weak in tanks: an unsourced but plausible breakdown gives about 275 tanks and assault guns across both German armies in early September, 35–65 per panzer division, so a "panzer division" is one or two tank units, not a tank army ([globeatwar.com](https://globeatwar.com/node/1406)). Soviet rifle divisions in the city burned out in days: the 13th Guards crossed with about 10,000 men and lost 30% in 24 hours, and 62nd Army survived on 82,000 men ferried in over the defence, so its units should be few, weak and constantly replaced ([Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad), [Сталинградская битва](https://ru.wikipedia.org/wiki/Сталинградская_битва)). The Romanian flanks were thin by arithmetic: 3rd Army held 138 km with eight divisions in line and 4th Army about 270 km with seven, armed with nothing heavier than 47 mm anti-tank guns, and their only armoured reserve, XXXXVIII Panzer Corps, had 38 operational tanks in 22nd Panzer and about 122 mostly R-2 light tanks in the Romanian 1st Armoured Division ([Romanian armies](https://en.wikipedia.org/wiki/Romanian_armies_in_the_Battle_of_Stalingrad), [Ziemke ch. XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html), [Ziemke, Stalingrad to Berlin ch. III](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html)).

### Per-phase force table

Historical figures are cited; **every number in the "game units" column is a design inference**, scaled so the map peaks near 285 units alive on 19 November (about 105 Axis to 180 Soviet, matching Ziemke's 2:1) and stays under the spec's 300-unit ceiling. One game unit is one actor; a division is two to four actors.

| Phase | Formation (commander) | Historical strength | Game units (inference) | Suggested mix |
|---|---|---|---|---|
| **1. 17 Jul–22 Aug** | German 6th Army infantry corps (Paulus) | 14–18 divisions, 250,000–270,000 men, ~3,000 guns ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | 32 | 26 rifle, 2 pioneer, 4 artillery |
| | XIV and XXIV Panzer Corps | 500–740 tanks in the army ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва), [Battle of Kalach](https://en.wikipedia.org/wiki/Battle_of_Kalach)) | 10 | 8 tanks, 2 APC |
| | 4th Panzer Army (Hoth), enters SW edge 1–3 Aug | XXXXVIII Panzer Corps, IV Corps, Romanian VI Corps ([Axis OOB](https://en.wikipedia.org/wiki/Axis_order_of_battle_at_the_Battle_of_Stalingrad)) | 12 | 7 rifle, 4 tanks, 1 artillery |
| | Luftflotte 4 (Richthofen) | ~1,200 aircraft ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | 8 | 6 strike aircraft plus scripted bomber runs |
| | Soviet 62nd Army (Kolpakchi, then Lopatin) | Stalingrad Front total 160,000–187,000 men, 360–400 tanks, 340–450 aircraft ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | 16 | 12 rifle, 2 tanks, 2 artillery |
| | 64th Army; 57th/51st Armies in the south | part of the above | 14 | 11 rifle, 2 tanks, 1 artillery |
| | 1st and 4th Tank Armies (counterattack 25–28 Jul) | part of the above | 6 | 6 tanks |
| | Armies on the Don north (bridgeheads); 8th Air Army | part of the above | 8 | 5 rifle, 3 aircraft |
| | *Phase total* | *about 1.4:1 German in men* | *62 Axis, 44 Soviet* | |
| **2. 23 Aug–12 Sep** | XIV Panzer Corps (16th Panzer, 3rd and 60th Motorized) | 120+ tanks, 200+ APCs on 23 Aug ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 8 | 4 tanks, 3 APC, 1 flak truck |
| | LI Corps; VIII and XI Corps on the land bridge | 6th Army ~200,000 in early Sep ([globeatwar](https://globeatwar.com/node/1406)) | 26 | 22 rifle, 4 artillery |
| | 4th Panzer Army (XXXXVIII Pz Corps, IV Corps, Rom. VI Corps) | ~275 tanks and StuG in both armies ([globeatwar](https://globeatwar.com/node/1406)) | 20 | 12 rifle, 5 tanks, 3 APC |
| | Luftflotte 4 | 1,600 sorties, ~1,000 t on 23 Aug ([Bombing of Stalingrad](https://en.wikipedia.org/wiki/Bombing_of_Stalingrad)) | 10 | 6 strike aircraft, bomber waves by airstrike proxy |
| | 62nd Army in the city (Chuikov from 12 Sep) | ~20,000 men, 90 tanks, 700 mortars on 12 Sep ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 12 | 9 rifle, 2 tanks, 1 artillery |
| | 1077th AA Regiment, 10th NKVD Division, militia | 35 AA guns lost 23–24 Aug ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 6 | 3 AA guns, 3 rifle |
| | 64th and 57th Armies (Beketovka, south) | not found | 14 | 11 rifle, 2 tanks, 1 artillery |
| | 1st Guards, 24th, 66th Armies (Kotluban attacks from the north) | not found | 12 | 8 rifle, 4 tanks |
| | East-bank artillery, Volga Flotilla, 8th Air Army | 192 serviceable aircraft on 31 Aug ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 10 | 5 artillery, 2 ferries, 1 gunboat, 2 aircraft |
| | *Phase total* | *German air supremacy, 950 v 226 aircraft* | *64 Axis, 54 Soviet* | |
| **3. 13 Sep–18 Nov** | LI Corps in the city (Seydlitz): 71st, 79th, 94th, 295th, 305th, 389th Inf, 100th Jäger | ~80,000 combat troops, ~110 tanks and StuG ([weaponsandwarfare](https://weaponsandwarfare.com/?p=8361)); front-line infantry 56,500–66,500 by mid-Oct ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)) | 24 | 18 rifle, 4 pioneer (flame/grenade), 2 artillery |
| | 14th and 24th Panzer, StuG battalions | 35–40 tanks each ([globeatwar](https://globeatwar.com/node/1406)) | 5 | 5 medium tanks |
| | XIV Panzer Corps (north), VIII and XI Corps (Don), IV Corps and 29th Motorized (south) | part of 6th/4th Pz Armies | 29 | 21 rifle, 4 tanks, 4 artillery |
| | Army artillery and flak; Luftflotte 4 | 900–1,250 sorties a day at peaks ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 14 | 6 artillery/AA, 8 aircraft |
| | Romanian 3rd Army (Dumitrescu), in line from 10 Oct | 152,492 men, 8 divisions in line + 2 reserve, 138 km ([Romanian armies](https://en.wikipedia.org/wiki/Romanian_armies_in_the_Battle_of_Stalingrad)) | 14 | 13 weak rifle, 1 gun turret |
| | XXXXVIII Panzer Corps (22nd Panzer, Rom. 1st Armoured) | 38 + 122 tanks ([Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html)) | 4 | 1 medium, 3 light tanks |
| | Romanian 4th Army (Constantinescu-Claps), from end Oct | 75,580 men, 7 divisions, ~270 km ([Romanian armies](https://en.wikipedia.org/wiki/Romanian_armies_in_the_Battle_of_Stalingrad)) | 8 | 8 weak rifle |
| | 62nd Army (Chuikov) | 9–10 rifle divisions, 6 brigades on 1 Nov; divisions down to 500–700 men ([62nd Army](https://en.wikipedia.org/wiki/62nd_Army_(Soviet_Union)), [RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | 16 alive, about 20 more fed in by ferry | rifle, 1–2 tanks; 13th Guards = 4 units on 14/15 Sep |
| | 64th Army (Shumilov), 57th and 51st Armies | not found | 18 | 15 rifle, 2 tanks, 1 artillery |
| | East-bank artillery and Katyusha; Volga Flotilla | 82,000 men ferried in during the defence ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | 14 | 6 artillery, 4 rocket, 3 ferries, 1 gunboat |
| | Don Front (Rokossovsky from 28 Sep): 24th, 65th, 66th; 21st in the bridgeheads | not found | 30 | 24 rifle, 4 tanks, 2 artillery |
| | 8th and 16th Air Armies | not found | 4 | 4 aircraft |
| | *Phase total* | *city: German local edge; flanks: static* | *98 Axis, 82 Soviet* | |
| **4. 19–23 Nov** | 6th Army and 4th Panzer Army remnants | 400,000 Germans; 732 aircraft, 402 serviceable ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus)) | 79 | as phase 3, plus 4 supply trucks |
| | Romanian 3rd Army, XXXXVIII Panzer Corps, Romanian 4th Army | 143,296–200,000 Romanians, 134 tanks, 827 guns ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus)) | 26 | as phase 3 |
| | Southwestern Front (Vatutin): 5th Tank Army (Romanenko), 21st Army (Chistyakov), 1st Guards Army | 18 rifle divisions, 1st, 26th and 4th Tank Corps, two cavalry corps ([Red Army OOB](https://en.wikipedia.org/wiki/Red_Army_order_of_battle_at_the_Battle_of_Stalingrad)) | 46 | 24 rifle, 12 tanks, 4 cavalry (jeep), 4 rocket, 2 artillery |
| | Don Front (Rokossovsky): 65th (Batov), 24th (Galanin), 66th (Zhadov) | 24 rifle divisions, 16th Tank Corps ([Red Army OOB](https://en.wikipedia.org/wiki/Red_Army_order_of_battle_at_the_Battle_of_Stalingrad)) | 32 | 26 rifle, 4 tanks, 2 artillery |
| | Stalingrad Front (Yeryomenko): 62nd, 64th, 57th (Tolbukhin), 51st (Trufanov) | 13th Tank Corps, 4th Mechanized Corps (Volsky), 4th Cavalry Corps ([Red Army OOB](https://en.wikipedia.org/wiki/Red_Army_order_of_battle_at_the_Battle_of_Stalingrad)) | 50 | 30 rifle, 11 tanks (half light), 2 cavalry, 4 artillery, 3 river craft |
| | Front artillery and Katyusha; 8th, 16th, 17th Air Armies | 13,400 guns, 115 rocket battalions, 1,000–1,500 aircraft ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus), [Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html)) | 30 | 12 artillery, 8 rocket, 10 aircraft |
| | *Phase total* | *about 2:1 Soviet overall* | *105 Axis, ~160–180 Soviet* | |
| **5. 24 Nov–2 Feb** | 6th Army in the pocket | 250,000–290,000 encircled; 246,000 on rations 18 Dec; ~100 tanks; 25,000 infantry left by 21 Dec ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus), [Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)) | 67 falling to ~40 by 10 Jan and 0 by 2 Feb | attrition by supply condition |
| | LVII Panzer Corps (Kirchner): 6th, 23rd, later 17th Panzer; 12–23 Dec | 232 tanks at start, 19 by 25 Dec ([warhistory.org](https://warhistory.org/2020/11/21/unternehmen-wintergewitter-operation-winter-storm/), [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)) | 10 | 7 tanks, 2 APC, 1 artillery |
| | Romanian VI/VII Corps flanks; Chir front (XXXXVIII Pz Corps, Hollidt) | relief shrank to two divisions by 9 Dec ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)) | 9 | 6 rifle, 3 tanks |
| | Airlift | 298 Ju 52 on 25 Nov; ~94–105 t/day ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html), [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | 3–4 transports in the air at once | scripted fly-overs, not persistent units |
| | Don Front for Koltso: 21st, 24th, 57th, 62nd, 64th, 65th, 66th | 212,000–281,000 men, ~250 tanks, ~7,000 guns ([Koltso](https://en.wikipedia.org/wiki/Operation_Koltso)) | 100 | 60 rifle, 8 tanks, 22 artillery, 10 rocket |
| | 51st Army and 4th Mechanized Corps (Myshkova) | 34,000 men, 77 tanks; ~100 runners in the corps ([Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)) | 10 | 5 rifle, 5 tanks |
| | 2nd Guards Army, released 13 Dec, ready 15 Dec | ~90,000 men ([Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)) | 10 | 6 rifle, 4 tanks |
| | 5th Tank and 5th Shock Armies (Chir); air armies | 71,000 men, 252 tanks ([Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)) | 18 | 8 rifle, 4 tanks, 6 aircraft |
| | *Phase total* | *parity in men at the pocket, crushing Soviet artillery* | *~90 Axis peak, ~138 Soviet* | |

Gaps that the table papers over: no verified per-division tank returns for 14th, 16th or 24th Panzer, no strength figures for 64th Army or for the September Kotluban armies, and no per-corps Soviet tank counts on 19 November were found. The Italian 8th and Hungarian 2nd Armies held the Don upstream and are off this map; the Italians matter only as the off-map cause of the relief's failure when Little Saturn broke their line on 16–19 December ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)).

### The equipment actually used

Soviet armour was mostly T-34: the 62nd Army's tanks on 13 September are given as 78 T-34, 17 KV-1 and 10 T-70, and the 4th Mechanized Corps ran about half T-34 and half light T-70 ([weaponsandwarfare](https://weaponsandwarfare.com/?p=8361), [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)). Army Group B had no more than 500 tanks in November, at least a third of them obsolete Czech models and Panzer II/III; 22nd Panzer ran mostly Panzer 38(t), and the Romanian armoured division about 100–121 R-2 light tanks with 37 mm guns plus 19–21 German Panzer III and IV ([Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html), [Schlacht von Stalingrad](https://de.wikipedia.org/wiki/Schlacht_von_Stalingrad), [Romanian armies](https://en.wikipedia.org/wiki/Romanian_armies_in_the_Battle_of_Stalingrad)). The Tiger appeared only in January 1943 and outside the pocket, so it has no place in the scenario ([Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm)). Soviet firepower was mortar- and rocket-heavy: 115 rocket-launcher battalions for Uranus, and more mortar rounds (990,000) than artillery rounds (911,000) fired in Koltso ([Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html), [Ziemke S4](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-4.html)). German firepower in the city leaned on aircraft: Ju 87 Stukas of StG 1, 2 and 77, He 111 bombers, Bf 109 fighters and Hs 129 ground-attack aircraft, with Ju 52 and He 111 carrying the airlift (269 and 169 of the 495 aircraft lost) ([Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). Soviet reinforcement aircraft included the Yak-1, Yak-7B, Il-2 and Pe-2 ([warhistory.org](https://warhistory.org/2020/10/05/air-war-east-1942-part-iii/)). On the river, the Volga Flotilla used armoured boats, gunboats, tugs with barges and rowing boats, forced to run at night ([balagan.info](https://balagan.info/timeline-of-the-battle-of-stalingrad)). No source read gave the Panzer III / IV / StuG split inside 6th Army or German and Soviet gun holdings by calibre.

## The airlift delivered a seventh of what the army had consumed

Supply is the mechanism that decides phase 5 and it has clean numbers. Sixth Army had consumed about **750 tons a day** before encirclement; 300 tons was the stated bare minimum and about 500 tons per flying day was needed to average it; Göring assured 500–600 ([HistoryNet](https://www.historynet.com/stopped-cold-stalingrad.htm), [Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html)). Richthofen had 298 Ju 52s on 25 November against 500 needed. Delivery averaged about 70 tons a day to 9 December, 90 for 1–23 December and 120 for the first three weeks of January; whole-airlift averages are quoted as 94 or 105 tons a day, and only on 7 December did the lift reach 300 tons ([Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html), [Сталинградская битва](https://ru.wikipedia.org/wiki/Сталинградская_битва), [Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). The lift cost 495 aircraft, flew out about 30,000 wounded, and lost its forward bases in sequence: Tatsinskaya raided on 24 December (72 aircraft destroyed by the German count), Morozovsk given up on 5 January, Pitomnik lost on 16 January, Gumrak on the night of 21/22 January, the last landing on 23 January ([Tatsinskaya Raid](https://en.wikipedia.org/wiki/Tatsinskaya_Raid), [Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)).

The effects are datable and scriptable. Fuel was "almost exhausted" on 22 November and enough for only 20–30 km during Winter Storm; front-line infantry fell to 25,000 by 21 December; artillery ammunition ran out on 13 January; rations were exhausted on 22 January ([Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html), [Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html), [Ziemke S4](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-4.html)). For the game this means the spec's rule that airfields "slow a little" the pocket's decay is right in direction and should be small in size: delivery covered a third of the survival minimum and about a seventh of normal consumption, so holding both airfields should cut attrition by no more than a third (design inference). Bread-ration figures by date exist only in loose secondary sources and should not be quoted as exact.

Casualty figures for the end screen should be given as ranges with their basis. Soviet losses are the best documented: **1,129,619 total, of whom 478,741 killed or missing** (Krivosheev) ([Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). Axis losses across all nations and the whole campaign are estimated at 800,000 to over 1,000,000, but Hungarian and most Italian losses fell on the upper Don, outside this map. In the pocket itself Ziemke gives "somewhat over 200,000" lost and the Soviets counted 147,200 German dead and about 91,000 prisoners, of whom only 5,000–6,000 returned home ([Ziemke S4](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-4.html), [Battle of Stalingrad](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)). No authoritative total for civilian deaths over the whole battle was found.

## Sixty dated events give the script its spine

The battle has three German pushes in the city (13–26 September in the centre and south, 27 September to early October in the workers' settlements, 14 October to the end of the month in the factories) and a last effort on 11 November; then five days of Uranus; then a ten-week siege punctuated by the relief attempt and Koltso ([Ziemke ch. XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html), [Ziemke ch. XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html)). The table gives each event with the script action it implies. "≈" marks dates on which sources differ. The script-action column is a design inference built on the Lua calls catalogued in `OpenRA.Mods.Common/Scripting/Global/` (`Reinforcements.Reinforce`, `ReinforceWithTransport`, `TargetAirstrike`, `Actor.Create`, `actor.Owner`, `GrantCondition`, `Lighting`, `UserInterface.SetMissionText`).

| Date | Event | Script action (inference) | Source |
|---|---|---|---|
| 17 Jul 1942 | First contact on the Chir and Tsimla (official Soviet start; one historian gives 16 Jul) | Start; German columns enter the west edge | [RU](https://ru.wikipedia.org/wiki/Сталинградская_битва) |
| 23 Jul | Directive 45; German main attack in the Don bend | 6th Army attack-moves to the Don | [Case Blue](https://en.wikipedia.org/wiki/Case_Blue) |
| 24 Jul | XIV Panzer Corps halts for lack of fuel | Pause German tanks | [Battle of Kalach](https://en.wikipedia.org/wiki/Battle_of_Kalach) |
| 25–28 Jul | 1st and 4th Tank Armies counterattack | Soviet tank reinforcement | [RU](https://ru.wikipedia.org/wiki/Сталинградская_битва) |
| 28 Jul | Order No. 227, "Not a step back" | Caption only | [RU](https://ru.wikipedia.org/wiki/Сталинградская_битва) |
| 1–3 Aug | 4th Panzer Army turns north-east, reaches Kotelnikovo and the Aksay | Hoth enters from the SW edge | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 7–11 Aug | Kalach pocket closed and cleared; 35,000–50,000 prisoners | Remove trapped 62nd Army units west of the Don | [Battle of Kalach](https://en.wikipedia.org/wiki/Battle_of_Kalach) |
| 15–18 Aug | Don bend cleared; Soviets keep the Kremenskaya–Sirotinskaya bridgehead | Create persistent Soviet bridgehead units | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 21–22 Aug | LI Corps crosses the Don at Vertyachy; two bridges built | Open the Don crossing | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 23 Aug, ≈15:00–16:00 | 16th Panzer reaches the Volga at Rynok after 36 miles in 12 hours | XIV Panzer Corps dash; AA guns at the Tractor Factory engage | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 23 Aug, 15:18 | Mass air raid: ~1,600 sorties, ~1,000 t | Bomber waves; set city buildings to damaged state; pre-placed scorches | [Bombing of Stalingrad](https://en.wikipedia.org/wiki/Bombing_of_Stalingrad) |
| 25 Aug | State of siege declared | Caption | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 29–31 Aug | 4th Panzer Army breaks through to the Karpovka | Hoth advances to Voroponovo | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| ≈2–3 Sep | 6th Army and 4th Panzer Army link up west of the city | Merge fronts | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 5 and 18 Sep | Soviet attacks from the north at Kotluban, repelled | Northern Soviet attack that fails | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 10 Sep | Germans reach the Volga at Kuporosnoye; 62nd Army cut from 64th | Kuporosnoye flips German | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 12 Sep | Chuikov takes command of 62nd Army (named 10–11 Sep) | Caption | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 13 Sep | First assault on the city | LI Corps attack-moves on the centre and Mamayev Kurgan | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 14 Sep | Station No. 1 changes hands repeatedly; Germans at the Volga 15:00 | Contest the station | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| night 14/15 Sep | 13th Guards (10,000 men) crosses the Volga | Ferry reinforcement from Krasnaya Sloboda | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 15–16 Sep | Germans take Mamayev Kurgan; 13th Guards retakes it | Hill flips twice | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 17–22 Sep | Grain elevator fight | Elevator held, then falls | [warhistory.org](https://warhistory.org/2016/05/17/the-grain-elevator-stalingrad/) |
| 24–26 Sep | Germans at the Tsaritsa mouth; Paulus declares the centre secured | South and centre flip German | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| ≈27 Sep | Pavlov's House occupied (see cautions) | Flavour caption only | [Pavlov's House](https://en.wikipedia.org/wiki/Pavlov%27s_House) |
| 27–30 Sep | Second assault: workers' settlements; half of Mamayev Kurgan German; Orlovka broken into | Hill contested; northern salient shrinks | [Mamayev Kurgan](https://en.wikipedia.org/wiki/Mamayev_Kurgan) |
| 28 Sep | Stalingrad Front renamed Don Front (Rokossovsky); Southeast Front renamed Stalingrad Front (Yeryomenko) | Rename owners in captions | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 6 Oct | German attack suspended; battalions average 76 men | Pause German attack | [Ziemke XIX](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-19.html) |
| 10 Oct | Romanian 3rd Army takes over the Don front | Romanian units replace Germans on the northern flank | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 14 Oct | Third assault: Tractor Factory reached 10:00; 1,250 sorties | Largest German attack plus airstrikes | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 15 Oct, 07:00 | Volga reached east of the Tractor Factory; 62nd Army split | Tractor Factory flips German | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 16–17 Oct | Barrikady gun factory taken | Barrikady flips German | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 17–21 Oct | Heavy rain and snow showers, mud | Speed penalty; grey tint | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 23 Oct | 79th Division attacks Red October; then momentum collapses | Red October contested, not taken | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| end Oct | Romanian 4th Army HQ and VII Corps arrive in the south | Romanian units on the lake line | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 1–19 Nov | Volga Flotilla ferries 160,000 men, 430 tanks, 600 guns to Stalingrad Front | Soviet build-up south of the city, hidden by fog of war | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 7–9 Nov | Hard frost | Winter tint begins | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 11 Nov | Operation Hubertus; Lyudnikov's Island cut off | Last German attack with pioneers | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 13–15 Nov | Drift ice blocks the ferries | Stop ferry reinforcements | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 19 Nov, 07:30 | Uranus: 3,500 guns for 80 minutes, then 5th Tank and 21st Armies attack in snow and fog; Romanian line broken by noon | Barrage, then tank corps from Serafimovich and Kletskaya | [Uranus](https://en.wikipedia.org/wiki/Operation_Uranus) |
| 20 Nov, 10:00 | Stalingrad Front attacks through the lakes after a fog delay | 51st and 57th Armies with 4th and 13th Mechanized Corps | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 21 Nov | Hitler's stand-fast order; Paulus abandons Golubinsky | Lock German pocket units from moving west (Watch) | [Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html) |
| 22 Nov | 26th Tank Corps seizes the Kalach bridge before dawn | Bridge flips Soviet | [Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html) |
| 23 Nov, ≈16:00 | 4th Tank Corps meets 4th Mechanized Corps at Sovetsky | Ring closed; grant "encircled" condition | [Uranus](https://en.wikipedia.org/wiki/Operation_Uranus) |
| 24–25 Nov | "Fortress Stalingrad"; airlift begins with 298 Ju 52 | Transport fly-overs start | [Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html) |
| 7 Dec | Best airlift day, 300 t | Caption | [Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html) |
| 12 Dec | Winter Storm starts from Kotelnikovo | LVII Panzer Corps enters the SW edge | [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm) |
| 13–16 Dec | Aksay crossed; tank battle at Verkhne-Kumsky; 2nd Guards Army released | Soviet 4th Mechanized Corps blocks; 2nd Guards enters | [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm) |
| 16 Dec | Little Saturn breaks the Italian 8th Army (off-map) | Caption with off-map arrow | [Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html) |
| 19 Dec | Myshkova reached, 48 km (Ziemke: 35 miles) from the pocket | Furthest German advance; Play breakout window | [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm) |
| 23–24 Dec | Relief called off; 6th Panzer withdrawn; Soviet counter-offensive; Tatsinskaya raided | Relief force retreats; airlift rate cut | [Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html) |
| 29 Dec | Kotelnikovo retaken | Soviet units exit SW | [Winter Storm](https://en.wikipedia.org/wiki/Operation_Winter_Storm) |
| ≈8 Jan 1943 | Soviet ultimatum (sources give 7–9 Jan), rejected | Caption | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 10 Jan | Koltso opens with ~7,000 guns on a 12 km main sector | Barrage; Don Front attacks from the west | [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso) |
| 13 Jan | Karpovka airfield lost; German artillery ammunition gone | Pocket stage 2; German artillery stops firing | [Pitomnik Airfield](https://en.wikipedia.org/wiki/Pitomnik_Airfield) |
| ≈16 Jan | Pitomnik lost (sources give 14–17 Jan); western half to two-thirds of the pocket gone | Airfield flips; attrition speeds up | [Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html) |
| 21/22 Jan | Gumrak lost (sources give 21–23 Jan); rations exhausted | Last airfield flips | [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso) |
| 26 Jan | 21st Army meets 13th Guards north of Mamayev Kurgan; pocket split | Split into south and north groups | [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso) |
| 30 Jan | Paulus promoted field marshal | Caption | [EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad) |
| 31 Jan | Paulus taken prisoner at the Univermag; southern pocket ends | Southern units change owner or are removed | [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso) |
| 2 Feb | Strecker's XI Corps ceases fire at the Tractor Factory, 07:00 | End | [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso) |

Reinforcement dates for the other famous Soviet divisions (95th, 284th, 193rd, 39th Guards, 308th, 37th Guards, 138th) were not found; only the 13th Guards, one regiment of the 284th (17 September) and the 92nd Rifle Brigade are dated. Their arrivals should be scripted as undated "night ferry" top-ups rather than given invented dates.

The counterfactual windows that the Play mode needs are narrow. Paulus, Seydlitz, Richthofen and Pickert all urged a breakout on 22–25 November, while Hitler refused and Manstein advised against an immediate attempt; by 21–26 December the army had fuel for 20–30 km and Paulus judged a breakout impossible without a corridor ([Ziemke S3](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-3.html), [Ziemke ch. XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)). A German breakout win is therefore defensible only in roughly 22–27 November and, marginally, 19–23 December.

## The engine covers the mechanics but not the look

Everything the scenario does can be expressed with existing traits and Lua; almost nothing can be made to look German. The unit, building and terrain inventories below come from `mods/ra/rules/*.yaml`, `mods/ra/weapons/*.yaml` and `mods/ra/tilesets/*.yaml`; civilian building looks were verified by rendering the sprites, while vehicle, aircraft and base-building looks were not rendered and rest on general knowledge of Red Alert art. None of the combinations was run in-game.

### History-to-game mapping table

| Real thing | Existing asset id | Fidelity and compromise |
|---|---|---|
| Rifle infantry, all three armies | `E1` | Good function. One sprite for all sides; identity by colour and tooltip only |
| Romanian infantry (weak, few AT guns) | map-rules clone of `E1` with lower HP/firepower | Good. YAML only |
| Machine gunners | `E1` inside `PBOX`, or an `E1` clone with `M60mg` | Fair. No MG-team art |
| Assault pioneers (Hubertus), Soviet storm groups | `E4` flamethrower, `E2` grenadier | Fair |
| Engineers, bridge repair | `E6` (`RepairsBridges`) | Good |
| Sniper (Zaitsev) | `SNIPER` from `mods/ra/maps/fort-lonestar/` (copy sprite, rules, weapon) | Good art exists but is map-local; optional flavour |
| Anti-tank guns (PaK, ZiS-3) | `GUN` turret, static | Poor. No towed gun art |
| Anti-tank infantry | `E3` with `RedEye` removed | Poor. Bazooka look is anachronistic; consider omitting |
| T-34 | `2TNK` clone (USSR colour) | Fair. See spec change: not the twin-gun `3TNK` |
| KV-1 | `3TNK` | Fair. Rare (about 10–15% of Soviet tanks); twin-barrel look unverified |
| T-60 / T-70 | `1TNK` | Fair |
| Panzer III, Panzer IV, StuG III | `2TNK` clones (German colour) with a weaker gun for the Pz III | Poor visually. Same sprite as the T-34; no turretless StuG |
| Panzer 38(t), Romanian R-2 | `1TNK` (German / Romanian colour) | Fair |
| Field artillery, both sides | `ARTY` | Fair. Self-propelled look, no towed guns or mortars |
| Katyusha | `V2RL`, ideally with a `Burst` salvo weapon in map rules | Fair. One big rocket instead of a rail salvo |
| 88 mm Flak, Soviet AA (1077th Regiment) | `AGUN` (air only, power requirement removed) plus `GUN` for the ground role; `FTRK` mobile | Fair. `AGUN` cannot hit ground targets, which is exactly what the 1077th did |
| Half-tracks, motorised infantry | `APC` | Fair |
| Cavalry corps | `JEEP` (fast, light) | Poor. No horse art; an honest abstraction of mobility |
| Supply trucks | `TRUK` with cash behaviour stripped | Good |
| Ju 87 Stuka, Hs 129 | `YAK` in German colour, or airstrike proxy | Poor. No dive-bombing; a Soviet-designed sprite |
| He 111 (23 August raid) | `BADR.Bomber` via `powerproxy.parabombs`, `SquadSize` raised | Fair function. Sprite is a post-war jet bomber (unverified) |
| Ju 52 airlift | `BADR` fly-over paradropping crates | Poor. Cannot land at `AFLD`; historically drops-only applied after 23 Jan |
| Yak-1, Il-2 | `YAK` | Fair. No air-to-air combat exists in the mod |
| Volga armoured boats | `PT` | Good |
| Ferries, barges | `LST` (5 infantry or vehicles) landing on Beach tiles | Good function. Sea landing-craft look |
| Tractor Factory | `WEAP`, production stripped | Good. It really built tanks |
| Barrikady | `FACT` | Fair |
| Red October | `PROC` | Fair |
| Power station, factory outbuildings | `POWR`, `APWR`, `SILO` | Fair |
| Pavlov's House, apartment blocks | `RUSHOUSE` (grey multi-storey block, gutted damaged frame) | Good |
| Wooden workers' settlements, villages | `V02`–`V11`, `SNOWHUT`, `V01` church | Good. Damaged frames are burnt shells |
| Univermag (Paulus HQ) | `FCOM` or `HOSP` | Fair |
| Grain elevator | `APWR` or a `SILO` cluster | Poor. No tall elevator art |
| Station No. 1 | `FCOM` or `TENT` with a label | Poor. No railway tiles or trains |
| Oil tanks on the bank | `OILB`, `BARL`, `BRL3` | Good. They burn and explode |
| Pitomnik, Gumrak | `AFLD` | Good |
| Kalach and Don bridges | `BR1`/`BR2`/`BR3` or `BRIDGE1/2` plus `BRIDGEHUT` | Good. Destroyable and engineer-repairable |
| Volga | `Water` tiles with Beach shore templates | Good. Navigable; cannot freeze |
| Don, Chir, Aksay, Myshkova, Tsaritsa | `River` templates, crossed only at bridges | Good. Impassable scenery |
| Mamayev Kurgan, west-bank bluff, balkas | Cliff templates | Poor. Terrain is flat; no height advantage unless a `GrantConditionOnTerrain` range bonus is added |
| Trenches, bunkers, wire | `SBAG`, `PBOX`/`HBOX`, `BARB`, `TANKTRAP1/2`, `MINV`/`MINP` | Fair. No trench art |
| Ruined city after 23 August | Building `Health` set low from Lua, `InitialSmudges`, tank husks, Debris tiles | Fair. Destroyed buildings vanish unless kept unkillable in their damaged frame |
| Landmark control | `CTFLAG` or building with `ProximityCapturable`; Lua reads `Owner` | Good on paper, untested |
| Pocket supply attrition, fuel shortage | `ExternalCondition` + negative `ChangesHealth` + `SpeedMultiplier`, granted from Lua | Good on paper, untested |
| Winter cold | Screen tint through the Lua `Lighting` global; unit condition for penalties | Fair. Falling snow cannot be switched on mid-game without C# |
| Order No. 227, morale | Caption, optional firepower condition | Poor. No morale system |
| Period flags and markings | none in `mods/ra/uibits/glyphs*.png` | Needs new chrome art |

### What cannot be represented

Four things need new art and should be accepted as gaps in this version: distinct German and Romanian sprites of any kind, towed guns and mortars, railways and the grain elevator, and period flags. Five things need new C# and should be budgeted now, because the spec assumes them: pause, speed and jump-to-chapter controls in a live game (`World.Timestep` is read-only and the replay control bar works only for replays, `OpenRA.Game/World.cs`); switching snowfall on in November (`WeatherOverlay` is conditional on the world actor and Lua cannot grant world conditions, `OpenRA.Mods.Common/Traits/World/WeatherOverlay.cs`); a Georgian/English switch (`Manifest.FluentCulture` is fixed and `ModData.Languages` is empty, `OpenRA.Game/Manifest.cs`); the calendar and caption overlay beyond the single `MISSION_TEXT` label; and smooth camera moves that yield when the student takes over (Lua has only `Camera.Position`). Three things cannot be done at all with existing mechanics: the tileset cannot change from summer to snow mid-game (`OpenRA.Game/Map/Map.cs`), the Volga cannot become crossable when it freezes, and there is no connectivity query, so "the ring is closed" must be tested as ownership of the Kalach bridge and Sovetsky boxes. The main fonts cover Georgian (39 of 43 Mkhedruli code points in `FreeSans.ttf` and `FreeSansBold.ttf`, missing only archaic letters); the title font `ZoodRangmah.ttf` has none.

The riskiest untested assumptions are a local game in which the only human is a spectator (the lobby refuses to start "without any players", though bots in slots count), post-process tint and MoonSharp Lua in the browser, and 300 units at 25 FPS, for which the repository holds no measurement at all (`AGENTS.md` lists big battles as untested in the browser).

## Eleven stories need careful wording for students

Much of what students "know" about Stalingrad comes from Soviet wartime publicity, German memoirs or film. The game's captions should state the documented core and name the dispute where one exists.

| Story or figure | What the sources read actually say | How to present it |
|---|---|---|
| Deaths in the 23 August raid | Popular figures are 40,000 (Beevor) to 70,000; the city defence committee reported 955 dead for 23–26 August; Overy cites a civil-defence count of 3,931 deaths for July–October and calls 40,000 exaggerated ([Bombing of Stalingrad](https://en.wikipedia.org/wiki/Bombing_of_Stalingrad)) | "Thousands were killed; estimates range from about a thousand recorded dead to tens of thousands." Never a single number |
| Pavlov's House held "58 days" against constant assault | Dates conflict (58 or 60 days); the garrison commander was Lt Afanasiev, not Sgt Pavlov; German and Soviet military archives give the house no special importance; it was lightly damaged ([Pavlov's House](https://en.wikipedia.org/wiki/Pavlov%27s_House)) | A real strongpoint that became a symbol. Do not make it a major objective |
| Zaitsev's duel with a German master sniper | Beevor reports Russian Defence Ministry archives contradict it; kill counts vary (225 or 265, Soviet figures) ([Vasily Zaitsev](https://en.wikipedia.org/wiki/Vasily_Zaitsev_(sniper))) | Zaitsev was real and credited with over 200 kills; the duel is legend |
| −40 °C in November | Ziemke records −7 °C on the Don and just above freezing in the city on 19 November, and −26 °C on 26 December; the −40 °C claim conflicts with these ([Ziemke XXII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-22.html), [Ziemke S4](https://ibiblio.org/hyperwar/USA/USA-EF-Defeat/USA-EF-Defeat-4.html)) | "Down to about −25 to −30 °C in the coldest spells." Winter did not defeat the Germans alone; encirclement did |
| The battle "began on 17 July" | A Soviet convention marking first contact on the Chir; the German main attack began 23 July; some historians start on 23 August ([RU](https://ru.wikipedia.org/wiki/Сталинградская_битва)) | Keep 17 July and say it is the conventional date |
| Order No. 227 | Dated 28 July (one English text says 27); one concrete figure: on 13–15 September 62nd Army's blocking detachment detained 1,218 men, shot 21 and arrested 10 ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | Explain what the order was; avoid both "soldiers were shot in masses" and silence |
| "The pincers met at Kalach" | The Kalach bridge was seized on 22 November; the link-up was at Sovetsky on 23 November about 16:00; the famous newsreel meeting was re-staged ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus)) | "Met near Kalach, at the village of Sovetsky" |
| How many were encircled | 250,000 to about 300,000 depending on date and whether auxiliaries are counted; 246,000 on rations on 18 December; one passage says 330,000 ([Uranus](https://en.wikipedia.org/wiki/Operation_Uranus), [Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)) | "More than a quarter of a million" |
| Prisoners and survivors | About 91,000 at the surrender (107,800 if January captures are included); 22 or 24 generals; 5,000–6,000 returned ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad), [Koltso](https://en.wikipedia.org/wiki/Operation_Koltso)) | "About 91,000 prisoners; only about 5,000–6,000 ever came home" |
| "Göring's promise" doomed the army | Jeschonnek gave the first assurance on 20 November; Göring followed; Richthofen, Fiebig, Pickert and Zeitzler objected; Hitler made the decision ([HistoryNet](https://www.historynet.com/stopped-cold-stalingrad.htm)) | The air force leadership promised what its own field commanders said was impossible |
| The women gunners of the 1077th | The regiment did fight 16th Panzer on 23 August and lost 35 guns, 18 killed, 46 wounded, 74 missing; its claim of 28 tanks for one battery is a claim ([EN](https://en.wikipedia.org/wiki/Battle_of_Stalingrad)) | Tell it with the recorded losses, not "fought to the last" |

Two more items should stay out of captions until checked. Paulus was taken prisoner without signing a general capitulation, so "Paulus surrenders the army" is imprecise ([Ziemke XXIII](https://ibiblio.org/hyperwar/USA/USA-EF-Decision/USA-EF-Decision-23.html)). Chuikov's "hugging the enemy" tactic and the date the Volga froze are standard in the literature but were not confirmed in any source read for this research.

## Twenty changes the spec should make

The spec (`docs/stalingrad-spec.md`) is sound in structure; these are the places where history or the engine contradicts it. Recommendations are design inferences from the findings above.

| # | Spec section | Current text or assumption | Recommended change | Reason |
|---|---|---|---|---|
| 1 | §3 ch. 4, §6 | "the two arms meet at Kalach"; USSR wins by "closing the ring at Kalach" | Kalach bridge taken 22 Nov; arms meet at Sovetsky 23 Nov. Win test = Soviet control of the Kalach bridge box and the Sovetsky box | History; no connectivity query in Lua |
| 2 | §4 | "Volga on the east edge, running north to south" | Volga runs NE–SW past the factories and turns SE at Krasnoarmeysk; keep 25–50 km of east bank on the map | Geography; the east bank holds the artillery, ferries and reserves the spec itself lists |
| 3 | §4 | "about 200 km across" | Fix the frame: 150 km W to 50 km E, 100 km N to 120 km S of the centre (160 × 176 cells). Tatsinskaya and Morozovsk as off-map markers | Puts Serafimovich and Kotelnikovo on the map edges where units enter |
| 4 | §4 | "schematic in scale but true in layout" | State the rule: city drawn at about 4× steppe scale, order of landmarks exact | At 1.25 km per cell the city is 16 × 3 cells |
| 5 | §4 | Landmark list | Add Univermag, Lyudnikov's Island, Kuporosnoye, Beketovka, Krasnaya Sloboda, Sovetsky, Vertyachy, Myshkova, Verkhne-Kumsky; flag station and elevator as weak stand-ins | Each is a scripted event location |
| 6 | §5 | Heavy tank = T-34, medium = Pz IV, light = Pz III | `2TNK` = T-34 and Pz III/IV (different stats per side), `3TNK` = KV-1 (rare), `1TNK` = T-60/T-70, R-2, Pz 38(t) | T-34 was the common tank, not a rare twin-gun heavy; a third of Axis tanks were light |
| 7 | §5 | "a recoloured plane as Stuka" | Say plainly: no dive-bomber, no air-to-air combat; German air power is mostly scripted airstrikes | Engine limit |
| 8 | §5 | USSR: "from November the Southwestern, Don and Stalingrad Fronts" | Don Front and Stalingrad Front exist from 28 Sep; Southwestern Front from 28 Oct. Add the northern armies attacking at Kotluban in September | History; those attacks are why the city did not fall |
| 9 | §5 | Romania holds the flanks in ch. 3 | Romanian 3rd Army arrives 10 Oct, 4th Army at end of Oct; before that German units hold the Don line | History |
| 10 | §5 | "Flags and symbols are the real ones of the period" | Use vehicle and aircraft markings as identifiers (German black-and-white cross, Romanian Michael cross and roundel); decide the flag question separately. New chrome art is required either way | Only German and Romanian markings were verified; Soviet markings and all national flags were not checked in this research; the German state flag of 1942 carries the swastika, which the notes flag as legally restricted in some countries |
| 11 | §3 | Ch. 2 is "23 Aug" only; ch. 3 starts "Sep" | Ch. 2 = 23 Aug–12 Sep (raid, link-up of the two German armies, Kuporosnoye, Chuikov) | Otherwise 20 days fall between chapters |
| 12 | §3 | "13th Guards, mid September" | "night of 14/15 September" | Precise and scriptable |
| 13 | §3 ch. 4 | "Winter begins" at Uranus | Frost 7–9 Nov, ferries blocked by ice 13–15 Nov, snow and fog 19–20 Nov | History; the ice is a Soviet supply crisis worth showing |
| 14 | §3 ch. 5 | "31 Jan: Paulus surrenders" | "Paulus is taken prisoner; the southern pocket ends" | He signed no capitulation; the north fought two more days |
| 15 | §3, §2 | "200 days into about 10 minutes" with fixed chapter times | State that the calendar runs at a different rate per chapter (ch. 4 is 5 days in 2 minutes) | A linear 3 s per day contradicts the chapter times |
| 16 | §6 | Germany wins by breaking out or linking with the relief | Limit to the windows 22–27 Nov and 19–23 Dec; outside them fuel-starved units move too slowly | History |
| 17 | §6 | Airfields slow supply loss "a little" | Tie it to the numbers: at most a one-third reduction with both fields; add fuel (speed) and ammunition (firepower) penalties from 22 Nov and 13 Jan | Delivery was ~100 t against 300 minimum and 750 normal |
| 18 | §9, §10 | "one new widget logic class"; engine changes minimal | List the C# work explicitly: Watch speed/pause/jump, calendar overlay, language switch, snowfall toggle. Move a spectator-only start and a 300-unit browser benchmark to step 1 | Each is impossible in Lua or YAML; both risks are untested |
| 19 | §4, §8 | Winter and tileset unspecified | Choose TEMPERAT for the whole battle with a cold tint from 7 Nov and conditional snowfall from 19 Nov | Tileset cannot change mid-game; TEMPERAT has more debris and small-bridge art and 115 of 200 days are snow-free |
| 20 | §11 | "No unit, building or power that did not exist in 1942 appears" | Reword to "no unit is named or behaves as post-1942 equipment"; list accepted stand-ins | The bomber, rocket-launcher and rocket-soldier sprites are themselves post-war designs |

## Conclusion

The research inverts the expected risk. The history is not the hard part: positions, dates, strengths and supply tonnages are documented well enough to script, and where sources disagree the disagreements are themselves teachable. The hard part is that an honest Stalingrad on this engine is an honest diagram, not a picture: one infantry sprite, three tank sprites and a flat map carry three armies, seven tank types and a hill that decided where artillery could see. That argues for leaning into the diagram, with labels, colours, captions and the calendar doing the work that art cannot, and for spending the scarce C# budget on the overlay and Watch controls rather than on visual fidelity.

Two things should happen before map-building starts. The untested engine assumptions (spectator-only start, tint and Lua in the browser, 300 units at 25 FPS) should be prototyped on a blank 160 × 176 map, because any one failing changes the design. And the remaining source gaps that affect placement and balance, namely a traced front line for 18 November and January, per-division tank returns, the Volga freeze date and the Soviet markings and flags, should be closed from Glantz's trilogy and a period atlas, which were not accessible for this research.
