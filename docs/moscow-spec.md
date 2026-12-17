# Historia: Battle of Moscow, spec

17 December 2026. Chapter 3 of the story. It follows `docs/stalingrad-spec.md` in everything not said here (Watch and Play, menu, language, branding, testing) and `docs/kursk-spec.md` in how a battle is added. Facts come from `reports/Moscow battle game accuracy.md`; where this spec and the report disagree on a fact, the report wins. Items marked **(choice)** were decided while building, not by the report or the owner.

## 1. The map

| | |
|---|---|
| Frame | 350 × 345 km: 250 km west to 100 km east of the Kremlin, 135 km north to 210 km south |
| Scale | 2 km per cell, three bands drawn larger |
| Size | 190 × 192 cells (`tools/historia/moscow-layout.json`) |
| Tileset | TEMPERAT for the whole battle; frost and snow are a tint and a snowfall, as at Stalingrad |

The report recommends 320 × 335 km and names two cheap extensions. Both are taken in part **(choice)**: the west edge is 30 km further out so that the Vyazma pocket has ground to form on, and the south edge 10 km further so that Shchekino, Dedilovo and Stalinogorsk are not on the map's last row.

Bands drawn larger **(choice of factors)**; the order of places stays exact:

| Band | Stretch | Why |
|---|---|---|
| 60 km west of the Kremlin to the Kremlin | 1.5 × east–west | The north-west approaches, Naro-Fominsk and Kubinka, the western half of Moscow |
| 63 to 5 km north | 1.5 × north–south | Klin, Solnechnogorsk, Yakhroma, Krasnaya Polyana, Kryukovo, Istra, Dedovsk, Khimki |
| 135 to 115 km north | 1.5 × north–south | Kalinin and its bridge |

The report asks for seven magnified places. Tula's ring, Borodino field and the inside of Moscow are not magnified **(choice)**: the map would pass 40,000 cells.

`python3 tools/historia/place.py moscow <km east> <km north>` gives the cell of any real position.

**Rivers** are water that only a bridge crosses. Drawn: the Volga (Rzhev, Staritsa, Kalinin, the "Moscow Sea"), the Moscow–Volga canal from the Volga to Khimki, the Oka (Likhvin, Kaluga, Aleksin, Tarusa, Serpukhov, Kashira, Kolomna), the Nara from Naro-Fominsk to the Oka, and the Istra reservoir as a lake. Left out **(choice)**: the Moskva, Ruza, Lama, Ugra, Istra, Upa and Don (small rivers that would cut the map into rooms; the Lama and Ruza line of late December is where the keyframes stop). Bridges: Rzhev, Staritsa, Kalinin and a second crossing below Kalinin (it stands for the tracks laid over the ice on 5 December) on the Volga; Yakhroma and Khlebnikovo on the canal; Naro-Fominsk and the Warsaw highway on the Nara; Likhvin, Kaluga, Aleksin, Serpukhov and Kashira on the Oka. Courses between sourced points are inferred, and the terrain tool bends a river east–west at each bridge.

**Roads:** the Leningrad, Volokolamsk, Minsk, Kiev and Warsaw highways, the Dmitrov road, the Serpukhov–Tula–Orel road and the Kashira road. Railways are not drawn separately **(choice)**: they ran beside these roads.

**Towns:** Moscow is a street grid about 30 × 20 cells with the Kremlin at its centre; Tula, Kalinin and Kaluga are smaller grids; the other landmarks are a few blocks; about forty more places are village clusters with a name.

**Forest:** no extent was sourced. Trees are scattered over the whole map, thicker north and west of Moscow and thinner in the fields south of the Oka **(choice)**.

## 2. Calendar and chapters

Day 0 is 30 September 1941, the last day is 99 (7 January 1942). The chapters are the report's.

| # | Days | Dates | Chapter | Watch |
|---|---|---|---|---|
| 1 | 0 to 10 | 30 September–9 October | Typhoon | 2 min |
| 2 | 10 to 38 | 10 October–6 November | Mud and the Mozhaisk line | 2 min |
| 3 | 38 to 66 | 7 November–4 December | The parade and the last push | 2.5 min |
| 4 | 66 to 77 | 5–15 December | The counter-blow | 2 min |
| 5 | 77 to 99 | 16 December–7 January | Stand fast | 1.5 min |

Watch is 15,000 ticks, 10 minutes. Play runs 2.3 times slower, about 23 minutes.

**Weather by date** (the report's track; the temperatures are never shown above the report's range):

| Days | Dates | Weather | Rule |
|---|---|---|---|
| 0–6 | to 6 October | Dry autumn | none |
| 6.8–7.3 | night of 6/7 October | First snow, it melts | snowfall for a few hours |
| 7–35 | 7 October–3 November | Rain and mud | every unit moves at 70% |
| 18–28 | 18–28 October | The worst of the mud; German supply falls from about 900 to about 20 tonnes a day | every unit moves at half speed; German units fire at 70% |
| 35 | 4 November | Hard frost: the ground carries again | mud ends; a cold tint from here on |
| 38 | 7 November | Snow over the parade | snowfall from here to the end |
| 65–99 | from 4 December | Frost of −20 to −29 °C on the worst days; German soldiers without winter clothing | German units fire at 80% |
| 77–99 | from 16 December | Snow 30–50 cm deep | every unit moves at 75% |

The numbers are **(choice)**; the dates are the report's. Winter is kept a small effect on purpose: the Germans had been stopped before the deep frost.

## 3. Landmarks

Each has a label and an owner that Watch sets from history and Play from who stands there. Where sources differ on a date, the place is "fought over" between the two dates.

| Landmark | History |
|---|---|
| Moscow (the Kremlin) | Soviet throughout |
| Tula, Serpukhov, Kashira, Dmitrov | Soviet throughout |
| Vyazma | German 7 October |
| Yukhnov | German 5 October |
| Gzhatsk | German 9 October |
| Rzhev | German 14 October |
| Kalinin | fought over 14 October, German 17 October, Soviet 16 December |
| Kaluga | fought over 12 October, German 14 October, fought over 21 December, Soviet 30 December |
| Mozhaisk | German 18 October |
| Maloyaroslavets | German 18 October, Soviet 2 January |
| Naro-Fominsk | fought over 22 October, Soviet 26 December |
| Volokolamsk | German 27 October, Soviet 20 December |
| Klin | German 23 November, Soviet 15 December |
| Solnechnogorsk | German 24 November, Soviet 12 December |
| Istra | fought over 24 November, German 26 November, Soviet 15 December |
| Yakhroma | German 28 November, Soviet 8 December |
| Krasnaya Polyana | German 30 November, Soviet 8 December |
| Stalinogorsk | fought over 22 November, German 25 November, Soviet 11 December |
| Mikhailov | German 23 November, Soviet 7 December |

Names without an owner: about forty towns and villages of the report's table (Khimki, Kryukovo, Lobnya, Dedovsk, Snegiri, Borodino, Kubinka, Zvenigorod, Yushkovo, Medyn, Borovsk, Tarusa, Aleksin, Venev, Staritsa, Zubtsov, Sukhinichi, Kozelsk and others), the rivers, the canal and the reservoirs. Places just off the map are written at its edge as directions ("to Orel").

## 4. Forces

Two players, USSR and Germany, both playable. About 270 units in the first week, about 390 at the start of December. One German infantry division is two units, a Soviet rifle division one and a half, a tank unit about 35 running tanks (the report's rule). The mix is the report's estimate, not a counted table.

| Side | Groups |
|---|---|
| Germany, north | 9th Army; XLI and LVI Motorised Corps (3rd Panzer Group); V Corps |
| Germany, centre | XL, XLVI and LVII Motorised Corps (4th Panzer Group); 4th Army in three parts (VII and IX Corps, XX Corps, XII and XIII Corps); XLIII Corps |
| Germany, south | XXIV and XLVII Motorised Corps and LIII Corps (2nd Panzer Army), from the south edge at the end of October |
| USSR, October | 19th, 20th, 24th and 32nd Armies west of Vyazma, which are surrounded and gone by 14 October; 29th and 31st Armies at Rzhev |
| USSR, the new line | 16th Army (Volokolamsk), 5th Army (Borodino and Mozhaisk), 33rd Army (Naro-Fominsk), 43rd Army (the Warsaw highway, with the Podolsk cadets), 49th Army (Kaluga, then Serpukhov), 30th Army (south of the Moscow Sea), Tula's garrison and 50th Army, the Moscow defence zone in the city |
| USSR, November | The parade troops (7 November, Red Square, then the Volokolamsk highway); Belov's cavalry corps at Kashira; 1st Shock Army at Dmitrov; 20th Army at Lobnya; 10th Army from the east edge |

What is on the map on a given day follows the report: the Germans outnumber the Red Army in October, the Soviet force is destroyed and rebuilt, and in December the two sides are roughly equal with the Soviet armies fresher.

Units are Red Alert art under period names. USSR: rifle division, people's militia, cadets, cavalry, ski battalion, anti-tank guns, artillery, Katyusha, T-26 and BT light tanks, T-60, T-34, KV-1, Matilda and Valentine (two units, from late November). Germany: infantry division, motorised infantry, Panzer III, Panzer IV with the short gun, Panzer 38(t) and 35(t), StuG III, 37 mm anti-tank guns, artillery. Nothing later than 1941.

Rules that carry the report's lessons:

- The German 37 mm gun and the short-gunned Panzer IV are weak against the T-34 and KV; those are few.
- The armies west of Vyazma are surrounded by two pincers that meet at Vyazma on 7 October and are gone a week later; a few units escape to the Mozhaisk line.
- The 4th and 9th Armies stay around the pocket until 14 October, so the Mozhaisk line is attacked by a part of the German force.
- German air raids stop in mid-November; Soviet raids come with the counter-offensive.
- Attacking costs the Red Army: its groups lose units through December.

Rules that make it playable **(choice)**: when German units come within 16 cells of the Kremlin the Soviet bot sends every reserve near Moscow there; an infantry unit is a division, so tanks do not run it over; a dug-in group takes less damage (the Mozhaisk line, Tula, the Nara, and the Germans once they are ordered to stand fast).

## 5. Winning and losing in Play

- **Germany wins** by holding the Kremlin for two days, or if on 7 January it still holds Kalinin, Klin or Kaluga: the front still stands at Moscow's gates.
- **The USSR wins** when, on or after 5 December, it holds Kalinin, Klin, Kaluga and Tula at once and has not lost the Kremlin.

Easy and Normal work as at Stalingrad. The end text says what was achieved and what really happened.

## 6. Wording

The report's myth table is followed. The Panfilov division is shown attacked and falling back near Volokolamsk; the "28" and the quoted words are not shown. Eastern divisions are a handful of named arrivals (32nd Rifle at Borodino, 413th at Tula, 78th on the Volokolamsk highway); the December reserve is "newly raised armies". No −40 °C; "rain and mud slowed the Germans for three weeks; the first frost let them move again"; "German patrols came within about 25–30 km of the Kremlin"; "about half a million or more were captured; the German count was 673,000"; "roughly equal in number; the Soviet armies were fresher"; not "the turning point of the war". Dates the sources give differently are shown as the later, "cleared" date or as fought over.

## 7. Left out

The report lists wishes the engine does not do well, or at all. None of these is built **(choice)**:

- Ice: rivers and reservoirs do not freeze. One permanent crossing below Kalinin stands for the tracks over the ice.
- The blown Istra spillways and the flooding of the Yakhroma and Sestra valleys: dated events in the panel only.
- The armoured train at Dmitrov and the 415-man parachute drop at Teryaeva Sloboda: dated events only.
- The Bryansk pocket, Orel, Mtsensk and Yelets: off the map; dated events, and Guderian's army arrives from the south edge.
- The true start line of 30 September: off the map to the west; the German armies enter from the west edge on 2–6 October.
- Air combat, Moscow's air defence, barricades and anti-tank ditches as objects, burnt villages, white-painted tanks.
- New art, voice, the menu background (it stays the Stalingrad map).
