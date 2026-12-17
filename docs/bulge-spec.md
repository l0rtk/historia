# Historia: Battle of the Bulge, spec

17 December 2026. Chapter 11 of the story. It follows `docs/stalingrad-spec.md` and `docs/kursk-spec.md` in everything not said here (Watch and Play, menu, language, branding, testing). Facts come from `reports/Bulge battle game accuracy.md`; where this spec and the report disagree on a fact, the report wins. Items marked **(choice)** were decided while building, not by the report or the owner.

## 1. The map

| | |
|---|---|
| Frame | 135 × 125 km, the report's: 70 km west to 65 km east of Bastogne, 75 km north to 50 km south |
| Scale | 1 km per cell, five bands drawn larger **(choice: the report proposes 0.75 km; with the bands that would be a map half as large again as Stalingrad's)** |
| Size | 179 × 157 cells (`tools/historia/bulge-layout.json`) |
| Tileset | SNOW. The terrain command already takes the tile set from the layout, so Stalingrad's and Kursk's output is unchanged |

Bands are stretched so the small battlefields have room; the order of places north to south and west to east stays exact **(choice of factors)**:

| Band | Stretch | Why |
|---|---|---|
| 58 to 44 km west of Bastogne | 1.5 × east–west | The tip: Dinant, Foy-Notre-Dame, Celles, Conneux |
| 9 km west to 17 km east | 2 × east–west | The Bastogne ring and Peiper's pocket |
| 28 to 50 km east | 1.5 × east–west | Elsenborn Ridge, the Losheim Gap, the Schnee Eifel, the Our |
| 52 to 38 km north | 2 × north–south | Elsenborn Ridge and Peiper's pocket |
| 8 km north to 10 km south | 2 × north–south | The Bastogne ring |

`python3 tools/historia/place.py bulge <km east> <km north>` gives the cell of any real position (Bastogne is 0, 0).

**Rivers.** A river is water that only a bridge crosses, and the terrain tool turns a river east–west at every bridge, so only the rivers and bridges that decided something are drawn **(choice)**:

| River | Bridges |
|---|---|
| Meuse (wide) | Dinant, Namur, Huy. Givet is a name on the bank: it is too near the map edge for a bridge |
| Our | Schönberg, Dasburg, Vianden |
| Sauer (Sûre) | Martelange, Diekirch, Echternach |
| Amblève | Stavelot, Trois-Ponts, Aywaille |
| Ourthe | La Roche, Hotton; Ortheuville on its western branch |

The Amblève begins at Ligneuville and the Ourthe at Houffalize, so those two towns need no bridge. Left out: the Clerve, the Salm, the Lienne, the Wiltz and the second German bridge at Gemünd. River courses between the report's points are inferred, as the report says they are.

**The Trois-Ponts bridge is blown** when the first German unit comes near it, or at 11:30 on 18 December, whichever is first. It stands for the three bridges the engineers blew in front of Peiper.

**Roads:** the seven roads out of Bastogne (to Noville and Houffalize, Longvilly and Clervaux, Wiltz, Martelange and Arlon, Neufchâteau, Marche, La Roche), the St. Vith roads, Peiper's route (Losheim, Honsfeld, Büllingen, Ligneuville, Stavelot, La Gleize, Stoumont), the main road Büllingen–Malmédy–Spa–Liège, the Liège–Houffalize road through Manhay, the Marche–Dinant and Marche–Hotton roads, the Arlon–Luxembourg road. Roads are the fast way through: about a quarter of the ground is forest **(the report says a third, in patches; outlines are estimates)**, thickest on the border from Monschau to the Schnee Eifel, around the Amblève and on the plateau between Houffalize and La Roche; the far west is open.

**Towns:** Bastogne and St. Vith are street grids with their roads meeting inside; Liège, Namur, Dinant, Luxembourg, Arlon, Malmédy, Spa, Verviers, Marche, Houffalize and a dozen more are a few blocks; about sixty villages are a cluster of houses with a name.

**Weather** follows the report's four acts. The ground is the snow tile set throughout; until 22 December it is darkened to mud and mist **(choice: one tile set per map, and 34 of the 41 days had snow cover)**.

| Days | Weather | In the game |
|---|---|---|
| 16–21 December | Mist, drizzle, thaw mud | Dark, grey-brown light; no Allied aircraft, except one strike on Peiper on the afternoon of the 18th |
| 22 December | Snow | Snow falls |
| 23–27 December | Clear frost | Bright, cold light; Allied air raids every day; German vehicles slowed everywhere |
| 28 December–21 January | Overcast, then blizzards and deep snow | Snow falls, dim blue light; no aircraft |
| 22 January | Brilliant sun | Bright; air raids on the retreating columns |
| 23–25 January | not sourced | as 28 December–21 January **(choice)** |

## 2. Calendar and chapters

Day 0 is 16 December 1944, the last day is 40 (25 January 1945). The chapters are the report's.

| # | Days | Dates | Chapter | Watch |
|---|---|---|---|---|
| 1 | 0 to 2 | 16–17 December | Fog | 1.5 min |
| 2 | 2 to 6 | 18–21 December | The roads | 2.5 min |
| 3 | 6 to 11 | 22–26 December | The sky clears | 3 min |
| 4 | 11 to 18 | 27 December–2 January | Last throws | 1.25 min |
| 5 | 18 to 40 | 3–25 January | Closing the bulge | 1.75 min |

Watch is 15,000 ticks, 10 minutes. Play runs 2.3 times slower, about 23 minutes. Hitler's decision of 16 September is a dated event before the first day.

## 3. Landmarks

Each has a label and an owner that Watch sets from history and Play from who stands there.

| Landmark | History |
|---|---|
| Bastogne | American throughout; every road cut by noon on 21 December, relieved 26 December about 16:50 |
| Noville | American; fought over 19 December; German 20 December; American 15 January |
| St. Vith | American; German from the evening of 21 December; American 23 January |
| Schnee Eifel | American; cut off 17 December 09:05; German from the surrender, 19 December 16:00 |
| Elsenborn Ridge, Monschau, Malmédy | American throughout |
| Krinkelt-Rocherath | American; fought over 17–18 December; German from 19 December **(choice of day: the report gives 18–19)** |
| Stavelot | American; German 18 December 08:00; fought over from 19 December; American from 24 December **(choice of the last date: the report has none for the recapture)** |
| Trois-Ponts | American throughout |
| La Gleize | American; German 18 December; American 24 December **(choice between the 23rd and 24th)** |
| Stoumont | American; German 19 December 10:30; American again with La Gleize **(choice: no date in the report)** |
| Fuel dump (Francorchamps road) | American throughout |
| Houffalize | American; German from 21 December **(choice: the day the Germans crossed the Ourthe further west; the report has no date)**; American 16 January |
| Hotton, Marche | American throughout |
| Celles | American; German 24 December; fought over 25 December; American 26 December |
| Dinant | British throughout |
| Namur, Huy, Liège | Allied throughout |
| Arlon, Luxembourg | American throughout |

Place names without an owner: about ninety, from the report's two tables, and the rivers. Among them are the places whose change of hands has no sourced date and so is not scripted as one: Clervaux, Wiltz, La Roche, Rochefort, Echternach, Diekirch, Büllingen, Manhay, Baraque de Fraiture. "Antwerp 164 km" and "Aachen" stand on the north edge and "Trier" on the east edge.

## 4. Forces

Three players: the USA and Germany, both playable, and Britain, which fights on the American side and is always run by the script, as Romania is at Stalingrad. About 210 units on 16 December, about 340 on 24 December, about 390 on 2 January. One armour unit stands for about 25 tanks or assault guns, one infantry unit for about 5,000 men, as in the report's table; the Allied numbers are the report's compressed ones.

| Side | Groups |
|---|---|
| Germany, 6th Panzer Army | LXVII Corps at Monschau; the infantry of I SS Panzer Corps; 12th SS Panzer Division; Kampfgruppe Peiper (one Tiger II unit of its five armour units); the rest of 1st SS Panzer Division; II SS Panzer Corps from 21–23 December; Panzer Brigade 150 (Watch only) |
| Germany, 5th Panzer Army | LXVI Corps (with the second Tiger II unit); LVIII Panzer Corps; 2nd Panzer Division; Panzer Lehr Division; 26th Volksgrenadier Division around Bastogne; 9th Panzer Division from 22 December |
| Germany, 7th Army | LXXXV Corps, LXXX Corps, LIII Corps from late December; a few assault guns and no tanks |
| USA, 16 December | 99th and 2nd Infantry Divisions; 14th Cavalry Group; 106th Infantry Division, with the two regiments on the Schnee Eifel as their own group; 28th Infantry Division; 4th Infantry Division |
| USA, reinforcements | 7th Armored Division at St. Vith (17 December, from the north); 30th Infantry Division (17–19 December, north); the Bastogne garrison: Combat Command B of 10th Armored (18 December, south) and 101st Airborne (19 December, south-west); 82nd Airborne (19–20 December, north-west); 84th Infantry, 3rd Armored and 2nd Armored Divisions of VII Corps (21–25 December, north-west); III Corps of Third Army (22 December, south) and Third Army's later divisions (from 28 December) |
| Britain | 29th Armoured Brigade on the Meuse (by 23 December); XXX Corps near Marche from 1 January |

Units are Red Alert art under period names: Sherman (75 mm), Sherman (76 mm), Stuart, M10, M18 Hellcat, M36 Jackson, towed 3-inch anti-tank guns, 105 mm and 155 mm howitzers, M8 armoured cars, infantry and airborne infantry; Panzer IV, Panther, Tiger II, StuG III, Jagdpanzer IV, Volksgrenadiers, parachute infantry, panzergrenadiers, artillery, rocket launchers. About one Sherman unit in three has the 76 mm gun. No M26 Pershing, no jets, no Tiger I.

Rules that carry the report's lessons:

- **The north does not move.** Elsenborn Ridge, Monschau and Malmédy are held from the first day to the last.
- **Two spearheads.** Peiper ends at Stoumont on 19 December and his vehicles are left at La Gleize on 24 December; 2nd Panzer Division stops at Celles on 24 December, about 6–9 km short of the Meuse, and is destroyed there on 25–26 December.
- **Fuel.** From 20 December a German vehicle more than about 45 km west of its start line drives at half speed; from 24 December one west of Marche barely moves. On the clear days (23–27 December and 22 January) Allied aircraft slow every German vehicle west of the Our. A German side that holds the fuel dump north of Stavelot has none of this: in history it never did.
- **Air.** Raids are scripted: German on Bastogne on 24 and 30 December, Allied on 18 December (Peiper) and daily on 23–27 December and on 22 January. They slow and starve more than they kill.
- **Bastogne** is short of shells from the encirclement to the first supply drop on 23 December (its units fire at about half strength).
- **Replacement.** In Play, American armour groups are slowly replaced; German ones are not. In Watch German armour only falls.
- The Schnee Eifel regiments leave the map at the surrender of 19 December; they are not shown dying.

Rules that make it playable **(choice)**, as at Kursk: units die more slowly than at Stalingrad; tanks do not run infantry over; a dug-in unit takes 40% of the damage (the Bastogne garrison, Elsenborn Ridge, the Meuse bridges, and the Germans once they are back on the Our).

Left out **(choice)**: Operation Greif's jeep teams and the parachute drop as units (they are dated events), the V-weapons, the Luftwaffe apart from two raids, supply drops as aircraft, proximity fuzes, M24 Chaffee and the Sherman "Jumbo", Tiger II at Wardin, the West Wall, Alsace (Nordwind).

## 5. Winning and losing in Play

- **Germany wins** by holding a Meuse crossing (Dinant, Namur, Huy or Liège) for two days.
- **The USA wins** when, after 26 December, it holds Bastogne, St. Vith and Houffalize at once and no Meuse crossing is German.
- If neither has happened when 25 January ends, Germany has won: it kept ground that history lost.

Easy and Normal work as at Stalingrad. The end text says what was achieved and what really happened.

## 6. Wording

The report's myth table is followed: "they stopped, out of fuel, about 6–9 km short of the Meuse"; two spearheads; 2nd Panzer Division, not Panzer Lehr, at Celles; "a few dozen men in disguise did little damage but caused great alarm"; "at least 84 American prisoners were shot at the Baugnez crossroads"; "by noon on 21 December every road was cut"; "Nuts!" and nothing else; "the siege was broken on 26 December; the fighting around Bastogne went on into January"; aircraft slow and starve; "the two armies met on 16 January; most German troops had already pulled back"; "from 20 December Montgomery commanded the armies north of the bulge; it was mainly an American battle"; "the Allied commanders did not believe the warnings"; fog first, snow later. Losses: "about 80,000 American casualties, of whom at least 8,400 were killed, and between 63,000 and 104,000 German; about 3,000 civilians died". The end date is 25 January, with the last ground retaken in the days after.

The massacre at the Baugnez crossroads is a dated event in words. So are the killings at Honsfeld, Büllingen and Wereth, the shooting of Belgian civilians at Bande, and the shooting of German prisoners by American soldiers at Chenogne: the report asks that not only one side's be told. None is depicted.

Nothing the report marks as disputed or unknown is shown as fact: no dates for the fall of Clervaux, Wiltz, Echternach or La Roche, for the Our bridges or for Manhay; no Tiger numbers; no tank strength for Peiper; no "largest battle the US Army fought".

## 7. Not in this version

New art (both armies share Red Alert's sprites, and the bombers are the game's), voice, the menu background (it stays the Stalingrad map), a traced front line (the report has none: the lines are its named places joined up), the southern face of the bulge beyond what the report gives.
