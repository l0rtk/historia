# Historia: Battle of Kursk, spec

17 December 2026. Chapter 6 of the story. It follows `docs/stalingrad-spec.md` in everything not said here (Watch and Play, menu, language, branding, testing). Facts come from `reports/Kursk battle game accuracy.md`; where this spec and the report disagree on a fact, the report wins. Items marked **(choice)** were decided while building, not by the report or the owner.

## 1. The map

| | |
|---|---|
| Frame | 220 × 365 km: 100 km west to 120 km east of Kursk, 165 km north to 200 km south |
| Scale | 2 km per cell, three bands drawn larger |
| Size | 135 × 211 cells (`tools/historia/kursk-layout.json`) |
| Tileset | TEMPERAT, summer: no snow |

The frame is the report's. Three bands are stretched so the small battlefields have room, as Stalingrad's city was; the order of places north to south and west to east stays exact **(choice of factors)**:

| Band | Stretch | Why |
|---|---|---|
| 77 to 55 km north of Kursk | 2 × north–south | Ponyri, Olkhovatka, Teploye |
| 14 km west to 24 km east | 1.5 × east–west | Both attack axes |
| 24 to 44 km east | 2.5 × east–west | Prokhorovka field |
| 71 to 107 km south | 1.6 × north–south | Butovo to the Psel and Prokhorovka |
| 179 to 200 km south | 1.6 × north–south | Kharkov, 8 km from the frame edge |

`python3 tools/historia/place.py kursk <km east> <km north>` gives the cell of any real position.

**Rivers** (only those that were obstacles): Psel, Northern Donets, Oka at Orel, Vorskla below Borisovka. A river is water that only a bridge crosses, so the Pena, the Lipovy Donets, the Seim, the Zusha, the Merla and the upper Vorskla (marshy valleys or rear-area rivers) are left out **(choice)**. Bridges: the Psel bend (Totenkopf's bridgehead), Rzhavets and Mikhailovka on the Donets, Orel, Grayvoron and Akhtyrka on the Vorskla. There is no bridge at Oboyan **(choice)**: two bridges that close on one river do not fit, and the Germans never reached it. Courses between sourced points are inferred, and the terrain tool bends a river east–west at each bridge.

**Roads:** the Orel–Kursk–Belgorod–Kharkov railway, the Orel–Bryansk railway through Karachev, the Kursk–Orel highway through Fatezh, Trosna and Kromy, the Oboyan road, the Kharkov–Poltava line. All are drawn as roads.

**Towns:** Kharkov, Kursk, Orel and Belgorod are street grids of buildings; fourteen smaller places are a few blocks; about thirty more are village clusters with a name.

**Soviet minefields** lie in front of the first belt on both faces (anti-tank mines, hidden from the German player).

## 2. Calendar and chapters

Day 0 is 5 July 1943, the last day is 49 (23 August). The battle starts on day −1 (4 July) so the first chapter can show the bulge before the attack. The chapters do not overlap: chapter 4 starts on 18 July, as the report allows.

| # | Days | Dates | Chapter | Watch |
|---|---|---|---|---|
| 1 | −1 to 0 | 4 July | The bulge | 1 min |
| 2 | 0 to 7 | 5–11 July | Citadel | 3 min |
| 3 | 7 to 13 | 12–17 July | The twelfth of July | 2.5 min |
| 4 | 13 to 29 | 18 July–2 August | Kutuzov: the Orel bulge | 1.5 min |
| 5 | 29 to 49 | 3–23 August | Rumyantsev: Belgorod and Kharkov | 2 min |

Watch is 15,000 ticks, 10 minutes. Play runs 2.3 times slower, about 23 minutes. Decisions of April to June are shown as dated events at the start of chapter 1.

## 3. Landmarks

Each has a label and an owner that Watch sets from history and Play from who stands there.

| Landmark | History |
|---|---|
| Orel | German; Soviet 5 August |
| Karachev | German; Soviet 15 August |
| Maloarkhangelsk, Olkhovatka | Soviet throughout |
| Ponyri | Soviet; fought over 7 July, Soviet 8 July, fought over 9–17 July, Soviet from 18 July |
| Teploye | Soviet; fought over 10–12 July |
| Kursk | Soviet throughout |
| Oboyan, Prokhorovka | Soviet throughout |
| Hill 252.2 | Soviet; German 11 July; Soviet again 18 July **(choice of date: the withdrawal ran 16–23 July)** |
| Cherkasskoye | Soviet; German 6 July; Soviet 23 July |
| Belgorod | German; Soviet 5 August |
| Tomarovka | German; Soviet 6 August |
| Bogodukhov | German; Soviet 7 August |
| Akhtyrka | German; fought over from 7 August to the end |
| Kharkov | German; Soviet 23 August |

Place names without an owner: Kromy, Trosna, Fatezh, Glazunovka, Zmiyovka, Gnilets, Samodurovka, Novosil, Khotynets, Dmitrovsk-Orlovsky, Butovo, Bykovka, Yakovlevo, Pokrovka, Verkhopenye, Syrtsevo, Kochetovka, Oktyabrsky state farm, Belenikhino, Rzhavets, Gostishchevo, Melikhovo, Korocha, Borisovka, Grayvoron, Zolochev, Volchansk, Lyubotin, Krasnokutsk, Sudzha, Lgov, Shchigry, Stary Oskol, and the rivers.

## 4. Forces

Two players, USSR and Germany, both playable. About 330 units on 5 July, about 380 on 12 July. One tank unit stands for about 50 tanks, three rifle units for a division.

| Side | Groups |
|---|---|
| Germany, north | XLVII Panzer Corps (the one Tiger unit of the north), XLI Panzer Corps (the two Ferdinand units), XLVI Panzer Corps, XXIII Corps; 2nd Panzer Army on the east and north faces of the Orel bulge; 5th and 8th Panzer in reserve at Orel |
| Germany, south | XLVIII Panzer Corps, Panzer Brigade 10 (the four Panther units, three of which break down in two days), II SS Panzer Corps (leaves the map 17–20 July), III Panzer Corps, Corps Raus on the Donets, LII Corps, XLII Corps in Kharkov; from 11 August the returning panzer divisions at Bogodukhov |
| USSR, north | 13th Army (first belt), its second belt on the Olkhovatka–Ponyri ridge, 2nd Tank Army, 48th and 70th Armies; from 12 July the 11th Guards Army and the Bryansk Front |
| USSR, south | 6th Guards Army, 1st Tank Army, 7th Guards Army, 69th Army, 40th Army; from 7–10 July the 5th Guards Tank Army and 5th Guards Army from the east edge; from 18 July the Steppe Front |
| USSR, centre | The fronts' reserves in Kursk |

Three groups are there so that a city is never empty, not because the report places them **(choice)**: the reserves in Kursk, the reserve at Orel (the report names 5th and 8th Panzer as Army Group Centre's reserve, not where they stood), and XLII Corps, which in history held the Donets south-east of Kharkov and is drawn inside the city.

Units are Red Alert art under period names: T-34, T-70, KV-1, SU-152, Churchill, Katyusha, anti-tank and artillery regiments, rifle and guards divisions; Panzer III and IV, Tiger, Panther, Ferdinand, StuG III, Marder, panzergrenadiers, artillery, infantry divisions. Ferdinands exist only in the north, Panthers only in the south. No T-34-85, IS, Tiger II or any later vehicle.

Rules that carry the report's lessons:

- The Germans break one belt in the north and two in the south, and no more.
- At Prokhorovka on 12 July the Soviet tanks attack from the north-east at 08:30 and the German line barely moves; the 5th Guards Tank Army loses about 40% of its units that day, II SS Panzer Corps almost none.
- Soviet losses do not fall after 12 July: the attacking fronts lose units through both counter-offensives.
- In Play, Soviet tank groups are slowly replaced; German ones are not.
- Each sector opens fire on its real day: the south-west on the afternoon of 4 July, the north at 02:00 on 5 July, the Orel bulge on 12 July, the far south-west on 3 August. Until then its units answer fire but do not start it.

Rules that make it playable **(choice)**: a dug-in unit takes 40% of the damage and deals 150% (the Soviet belts from the start; the Germans around Orel, on the Donets and in the cities from the start, the attacking corps once back on their start lines); all units die more slowly than at Stalingrad; tanks do not run infantry over, because an infantry unit is a division; when German units come within 14 cells of Kursk the Soviet bot sends the reserves of both fronts there.

Left out **(choice)**: the quiet western face (German 2nd Army, Soviet 60th, 65th and 38th Armies), air combat (air power is scripted raids: German to 10 July, Soviet after), SU-122 and SU-76, the Borgward demolition vehicles, the trench lines (the belts are shown by the dug-in groups and the mines), partisans.

## 5. Winning and losing in Play

- **Germany wins** by holding Kursk for two days, or if on 23 August it still holds Orel, Belgorod or Kharkov.
- **The USSR wins** when it holds Orel, Belgorod and Kharkov at once, with Kursk never lost for two days.
- If neither has happened when 23 August ends, Germany has won: it held the line that history lost.

Easy and Normal work as at Stalingrad. The end text says what was achieved and what really happened.

What four kinds of scripted game gave on the final rules (`tools/historia/test/play_run.sh`, 4x speed):

| Game | Easy | Normal |
|---|---|---|
| USSR, no orders | not run | Germany wins on 23 August |
| Germany, no orders | the USSR wins on 19 August | not run |
| USSR, everything to Belgorod, Kharkov and Orel from 12 July | the USSR wins on 31 July | the USSR wins on 4 August |
| Germany, everything to Kursk from 4 July | Germany wins on 12 July | the German army is destroyed by 18 July; the USSR wins on 19 August |

The logs are in `docs/kursk-evidence/play/`. Nobody has played it by hand. A Soviet player who masses everything wins three weeks earlier than history did; the difficulty is not tuned.

## 6. Wording

The report's myth table is followed: "about 500–600 Soviet tanks against about 300 German", "one of the largest tank battles of the war", "the Red Army lost 300–400 tanks that day", "Soviet guns fired first, which delayed the attack by a few hours", "Germany's last big attack in the East", and that historians disagree about how much Sicily mattered. Nothing the report marks as disputed or unknown is shown as fact: no dates for the Oboyan road villages, no airfields, no ramming, no Lucy.

## 7. Not in this version

New art, voice, the western face, weather beyond a dark hour before dawn on 5 July and a storm on the afternoon of 12 July, the Hagen line as a drawn line, the menu background (it stays the Stalingrad map).
