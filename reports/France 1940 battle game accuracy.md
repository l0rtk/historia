# France 1940 needs a wide map, weak panzers

The Battle of France can be built accurately from what is documented, and its shape is the opposite of Stalingrad's or Kursk's: a strip 340 km wide and 210 km tall across which seven panzer divisions drove from the Luxembourg border to the Channel in ten days while the best Allied armies stood north of them in Belgium. One frame from **245 km west to 95 km east of Sedan and from 40 km south to 170 km north (170 × 105 cells at 2 km per cell)** holds every Fall Gelb place from Fort Eben-Emael to Boulogne and Dunkirk, plus Compiègne for the armistice; Paris and the rest of Fall Rot are edge markers and narration. The two sides were about equal in men and divisions, and the Allies had roughly twice the guns and more tanks (**about 3,250 French, 310 British and 270 Belgian against about 2,440 German**), so a force list of about 185 German and 210 Allied units keeps the truth only if **six German tank units in ten are machine-gun and 20 mm light tanks** and no German tank on screen out-guns a Char B1 bis or a Matilda II. The script has 56 sourced dated events that fall into five chapters broken at 13 May (the Meuse), 16 May (the breakout), 21 May (Arras) and the evening of 26 May (the halt lifted, Dynamo begun), with a caption-only epilogue to 25 June. The engine needs four things it has not needed before: a glider landing on a fort roof, assault crossings of a river by boat followed by a pontoon bridge, armour frozen on a canal line for three days, and an evacuation by sea in which units leave the map from a harbour mole. The lesson's hardest job is to undo the familiar picture: Germany did not have more or better tanks, the Stukas at Sedan killed 56 men and broke nerves, not bunkers, the halt order came from Rundstedt before Hitler, and 71% of the men saved at Dunkirk left from the harbour, not the beaches. Two limits apply to everything below. Every figure was read from English, French and German Wikipedia, two chapters of the British official history and a few web pages that cite the standard historians; the books themselves (Frieser, Jentz, Zaloga, Doughty, Horne) were not opened. And no traced front line, no weather record for 10–27 May, no river widths and no clean split of losses at 4 June were found, so those are reconstructions or blanks, marked as such.

## One 340 × 210 km frame holds Sedan, Eben-Emael and Dunkirk

Everything that mattered in Fall Gelb lies north-west of Sedan. The Channel coast at Boulogne and the mouth of the Somme is 237 km west of the town; Fort Eben-Emael is 53 km east and 122 km north; Dunkirk is 182 km west and 148 km north; Stonne, the southern shoulder of the breakthrough, is only 17 km south. Paris, at 188 km west and 94 km south, and every Fall Rot objective except Compiègne fall outside that band. These offsets, and every "east km / north km" figure, distance marked as computed and cell number in this report, are **calculated from modern gazetteer coordinates** (east = longitude difference × 111.32 × cos of mean latitude, north = latitude difference × 111.19) and are inferences, not sourced distances. The reference point is Sedan at 49.7019 N, 4.9403 E, a town the sources place "on the east bank of the Meuse" ([GeoNames](https://download.geonames.org/export/dump/), [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940))). Coordinates are GeoNames records for the town or village centre, filtered by country and département; only Sedan, Stonne, Montcornet and Eben-Emael could be cross-checked against Wikipedia, and all four agree within 200 m.

Three frames were weighed, all design inferences. **The recommended frame A runs from −245 to +95 km east and from −40 to +170 km north of Sedan: 340 × 210 km.** At 2 km per cell that is 170 × 105 cells, inside the widths the project has already built (192 × 192, 204 × 161 and 218 × 146 cells are recorded, and the Kursk frame is 110 × 183); at 1.5 km per cell it is 227 × 140, wider than anything recorded, and the engine's practical maximum was not checked. To place a point, cell x = (245 + east) / 2 and cell y = (170 − north) / 2 before any magnification. Sedan then sits at cell 122, 85, in the lower right third, which is honest: the battle runs away from it to the north-west. Frame A puts Antwerp, Bruges and Ostend on the top row; moving the north edge to +175 km (108 rows) gives them room. A tighter frame B, −245 to +35 east and −25 to +160 north (280 × 185 km, 140 × 93 cells), keeps Sedan to the sea and Dunkirk but loses Eben-Emael, the Albert Canal bridges, Liège, Bastogne, Luxembourg, the German start line, Antwerp and Compiègne, which removes most of chapter 1. An epilogue frame reaching Paris would be 340 × 270 km and would still exclude the Loire, Lyon, Cherbourg and the Swiss border, so **Fall Rot is better told with edge arrows and captions than by enlarging the map.**

Off frame A and needing edge markers are Paris (−188, −94), Reims (−66, −49), Verdun (+32, −60), Rouen (−277, −29), Saint-Valery-en-Caux (−302, +18), Dover (−257, +158), Rotterdam (−32, +247), Moerdijk and Breda to the north, and Trier, Bitburg, Cologne and Koblenz to the east. Thionville and Forges-les-Eaux sit exactly on the edges. Two quarters of the frame are empty: the sea north-west of the Boulogne–Nieuport coast, about a tenth of the map, and Germany east of the river Our. The south-east corner (Longwy, Thionville, the Maginot Line) and the Champagne strip south of the Aisne see no Fall Gelb fighting except at La Ferté.

### Seven small fields need magnifying, Sedan and Dunkirk most

At 2 km per cell, Glaire, Floing, Torcy, Sedan, Wadelincourt, Frénois and Balan all fall in a block of 3 × 3 cells, and the whole fight from the river to Stonne fits in about 4 × 10. These sectors should be drawn at several times the scale of the country around them, keeping the order of places exact, as the Stalingrad map enlarges its city strip. In order of need, with real sizes from the tables below (the sizes are computed, the ranking is a design judgement): **Sedan and the ground to Stonne**, 8 km of river from Donchery to Bazeilles and 19 km from Floing south to Stonne; **Dunkirk**, a perimeter Mardyck–Bergues–Furnes–Nieuport of about 37 × 10 km (18 × 5 cells) with the harbour, mole, Malo, Zuydcoote and Bray-Dunes in five cells of coast; **Eben-Emael and its three bridges**, 9 km north to south by 3 km, with Maastricht in the next cell; **Dinant–Houx–Bouvignes–Anhée**, 7 km of river in one column of four cells, with the west-bank villages running 14 km west to Flavion; the **Monthermé loop**, about 2 × 2 km, a single cell; **Arras**, eleven named villages in about 7 × 4 cells; and the **Abbeville bridgehead**, about 6 × 10 km. Hannut and Gembloux are borderline, and Calais and Boulogne, at one or two cells each, need enlarging only if their sieges are played. The sourced sizes of the smallest objects set the limit of what a cell can show: the fort at Eben-Emael measured 730 × 910 m, the gap between Sedan's bunkers 305 and 211 was 1.8–2 km, the chord across the Monthermé isthmus 1,200 m, the Boulogne perimeter 9.7 km and the Calais walls 13 km round ([Battle of Fort Eben-Emael](https://en.wikipedia.org/wiki/Battle_of_Fort_Eben-Emael), [Percée de Sedan](https://fr.wikipedia.org/wiki/Percée_de_Sedan), [Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé), [Battle of Boulogne (1940)](https://en.wikipedia.org/wiki/Battle_of_Boulogne_(1940)), [Siege of Calais (1940)](https://en.wikipedia.org/wiki/Siege_of_Calais_(1940))).

### Landmark table

Latitudes and longitudes are modern positions from [GeoNames](https://download.geonames.org/export/dump/), except Fort Eben-Emael, which is from [Battle of Fort Eben-Emael](https://en.wikipedia.org/wiki/Battle_of_Fort_Eben-Emael). East and north offsets from Sedan and cells (frame A, 2 km per cell) are calculated and are inferences. Roles are sourced in the sections that follow unless the row says otherwise. Names are the 1940 forms the sources use.

| Place (1940 name) | Lat N | Lon E | East km | North km | Cell x, y | Role |
|---|---|---|---|---|---|---|
| Sedan | 49.7019 | 4.9403 | +0 | +0 | 122, 85 | Reference point. Taken 12 May; Meuse forced 13 May |
| Fort Eben-Emael | 50.7972 | 5.6808 | +53 | +122 | 149, 24 | Glider assault 10 May; surrendered 12:30, 11 May (coordinate from en.wiki) |
| Veldwezelt bridge (village) | 50.8680 | 5.6310 | +49 | +130 | 147, 20 | Albert Canal bridge, taken intact 10 May |
| Vroenhoven bridge (village) | 50.8261 | 5.6399 | +50 | +125 | 147, 23 | Albert Canal bridge, taken intact 10 May |
| Canne (now Kanne) bridge (village) | 50.8133 | 5.6695 | +52 | +124 | 148, 23 | Albert Canal bridge, blown by the Belgians 10 May |
| Maastricht | 50.8483 | 5.6889 | +53 | +127 | 149, 21 | Meuse bridges blown 10 May |
| Liège | 50.6337 | 5.5675 | +45 | +104 | 145, 33 | Fortress ring; Belgian III Corps left it to avoid encirclement |
| Hannut | 50.6714 | 5.0790 | +10 | +108 | 127, 31 | Tank battle 12-13 May |
| Merdorp | 50.6488 | 4.9996 | +4 | +105 | 125, 32 | Hannut ridge strongpoint, 12-13 May |
| Perwez | 50.6243 | 4.8135 | −9 | +103 | 118, 34 | Belgian anti-tank obstacle; attacked morning 14 May |
| Gembloux | 50.5615 | 4.6989 | −17 | +96 | 114, 37 | Battle 14-15 May; centre of the Gembloux gap |
| Ernage | 50.5948 | 4.6759 | −19 | +99 | 113, 35 | Key village of 15 May |
| Wavre | 50.7172 | 4.6014 | −24 | +113 | 110, 29 | Dyle line: south end of BEF, north end of French First Army |
| Louvain (now Leuven) | 50.8796 | 4.7009 | −17 | +131 | 114, 20 | Dyle line: north end of BEF sector |
| Namur | 50.4669 | 4.8675 | −5 | +85 | 120, 42 | Fortress; south anchor of the Dyle line; Sambre joins Meuse |
| Antwerp | 51.2139 | 4.3906 | −39 | +168 | 103, 1 | North anchor of the Dyle (KW) line; fell 18/19 May |
| Brussels | 50.8505 | 4.3488 | −42 | +128 | 101, 21 | Occupied 17 May |
| Dinant | 50.2581 | 4.9117 | −2 | +62 | 121, 54 | 7th Panzer crossing sector; bridge blown about 16:00, 12 May |
| Houx | 50.3022 | 4.8985 | −3 | +67 | 121, 52 | First German crossing of the Meuse (weir and lock), evening 12 May |
| Flavion | 50.2494 | 4.7168 | −16 | +61 | 114, 55 | French 1st Armoured Division destroyed, 15 May |
| Philippeville | 50.1961 | 4.5437 | −28 | +55 | 108, 58 | On Rommel's road west |
| Givet | 50.1380 | 4.8255 | −8 | +48 | 118, 61 | Last French town on the Meuse; the Dyle plan line ran Givet-Namur |
| Monthermé | 49.8847 | 4.7301 | −15 | +20 | 115, 75 | 6th Panzer crossing 13 May; breakout 15 May |
| Charleville (now Charleville-Mézières) | 49.7685 | 4.7249 | −15 | +7 | 115, 81 | Army Group A HQ; Hitler's visit 24 May |
| Bouillon | 49.7932 | 5.0670 | +9 | +10 | 127, 80 | Semois crossing, 12 May |
| Mouzaive | 49.8535 | 4.9624 | +2 | +17 | 123, 77 | Semois crossing of 1st Panzer, night 11/12 May |
| Neufchâteau (Belgium) | 49.8407 | 5.4353 | +36 | +15 | 140, 77 | On the Ardennes approach to Sedan (role not sourced here) |
| Bodange | 49.8540 | 5.6978 | +54 | +17 | 150, 77 | Belgian Chasseurs Ardennais held 1st Panzer about 8 hours, 10 May |
| Martelange | 49.8319 | 5.7366 | +57 | +14 | 151, 78 | On the Ardennes approach to Sedan (role not sourced here) |
| Luxembourg | 49.6098 | 6.1327 | +86 | −10 | 165, 90 | Occupied 10 May |
| Donchery | 49.6958 | 4.8742 | −5 | −1 | 120, 85 | 2nd Panzer crossing, 13 May |
| Floing (Gaulier) | 49.7222 | 4.9295 | −1 | +2 | 122, 84 | 1st Panzer crossing and pontoon bridge, 13-14 May |
| Wadelincourt | 49.6854 | 4.9403 | +0 | −2 | 122, 86 | 10th Panzer crossing, 13 May |
| Bulson | 49.6272 | 4.9163 | −2 | −8 | 122, 89 | Ridge behind Sedan; panic 13 May, tank fight 14 May |
| Chémery-sur-Bar | 49.6000 | 4.8667 | −5 | −11 | 120, 91 | Reached 14 May |
| Omicourt | 49.6312 | 4.8322 | −8 | −8 | 119, 89 | Ardennes Canal bridge found intact, 14 May |
| Stonne | 49.5501 | 4.9264 | −1 | −17 | 122, 93 | Changed hands 17 times, 15-17 May |
| Villy (ouvrage of La Ferté) | 49.5944 | 5.2267 | +21 | −12 | 133, 91 | West end of the Maginot Line; fell 19 May (village coordinate, not the fort's) |
| Montmédy | 49.5210 | 5.3684 | +31 | −20 | 138, 95 | Between La Ferté and Longuyon (role not sourced here) |
| Longuyon | 49.4418 | 5.6051 | +48 | −29 | 146, 99 | East end of French Second Army front |
| Montcornet | 49.6953 | 4.0167 | −67 | −1 | 89, 85 | Reached 15 May; de Gaulle's attack 17 May |
| Crécy-sur-Serre | 49.6959 | 3.6245 | −95 | −1 | 75, 85 | De Gaulle's second attack, 19 May (date not confirmed here) |
| Laon | 49.5631 | 3.6271 | −95 | −15 | 75, 93 | One of the roads cut at Montcornet led here |
| Rethel | 49.5098 | 4.3674 | −41 | −21 | 102, 96 | On the Aisne; Weygand line |
| Saint-Quentin | 49.8489 | 3.2876 | −119 | +16 | 63, 77 | Reached about 18 May (date not confirmed here) |
| Le Cateau | 50.1000 | 3.5500 | −100 | +44 | 73, 63 | Rommel reached it night 16/17 May |
| Avesnes | 50.1237 | 3.9257 | −73 | +47 | 86, 62 | On Rommel's night drive, 16/17 May |
| Cambrai | 50.1760 | 3.2347 | −122 | +53 | 61, 59 | French attack 22 May |
| Péronne | 49.9322 | 2.9363 | −144 | +26 | 51, 72 | On the Somme; French attack 23 May |
| Arras | 50.2930 | 2.7819 | −154 | +66 | 45, 52 | British counter-attack 21 May; retreat ordered early 23 May |
| Amiens | 49.9000 | 2.3000 | −190 | +22 | 28, 74 | Occupied about 19-20 May; French attack 23 May |
| Abbeville | 50.1052 | 1.8355 | −223 | +45 | 11, 63 | Taken 20:30, 20 May; bridgehead fought over 27 May-4 June |
| Noyelles-sur-Mer | 50.1855 | 1.7074 | −232 | +54 | 7, 58 | Channel reached, night 20/21 May |
| Boulogne | 50.7249 | 1.6137 | −237 | +114 | 4, 28 | Attacked 22 May; surrendered 25 May |
| Calais | 50.9519 | 1.8563 | −219 | +139 | 13, 16 | Besieged 23-26 May |
| Gravelines | 50.9865 | 2.1281 | −200 | +143 | 23, 14 | Mouth of the Aa; west end of the Canal Line |
| Saint-Omer | 50.7483 | 2.2609 | −191 | +116 | 27, 27 | Canal Line; German bridgeheads 23-24 May |
| Aire | 50.6387 | 2.3988 | −181 | +104 | 32, 33 | Canal Line |
| Béthune | 50.5296 | 2.6400 | −164 | +92 | 40, 39 | Canal Line |
| La Bassée | 50.5342 | 2.8062 | −152 | +93 | 46, 39 | Canal Line; crossed 27 May |
| Lens | 50.4330 | 2.8279 | −151 | +81 | 47, 44 | South end of the halt-order line |
| Lille | 50.6339 | 3.0551 | −134 | +104 | 55, 33 | Pocket 28-31 May |
| Cassel | 50.8011 | 2.4853 | −175 | +122 | 35, 24 | Hill-top strongpoint; garrison left night of 29 May |
| Wormhoudt (now Wormhout) | 50.8813 | 2.4690 | −176 | +131 | 35, 19 | Strongpoint and massacre, 28 May (date not confirmed here) |
| Ypres | 50.8511 | 2.8857 | −146 | +128 | 49, 21 | East flank; Ypres-Comines canal battle 26-28 May |
| Courtrai (now Kortrijk) | 50.8280 | 3.2649 | −119 | +125 | 63, 22 | Lys line broken 24-26 May |
| Ghent | 51.0500 | 3.7167 | −87 | +150 | 79, 10 | Fell 23 May |
| Bergues | 50.9688 | 2.4324 | −178 | +141 | 33, 15 | South-west corner of the Dunkirk perimeter |
| Dunkirk | 51.0344 | 2.3768 | −182 | +148 | 31, 11 | Evacuation 26/27 May-4 June; fell 4 June |
| Malo-les-Bains | 51.0452 | 2.3997 | −180 | +149 | 32, 10 | Beach; last French troops captured here 4 June |
| Bray-Dunes | 51.0779 | 2.5167 | −172 | +153 | 36, 9 | Beach; lorry piers |
| La Panne (now De Panne) | 51.0979 | 2.5937 | −167 | +155 | 39, 7 | Beach; Gort's headquarters |
| Furnes (now Veurne) | 51.0732 | 2.6680 | −161 | +152 | 42, 9 | Perimeter, attacked 29-31 May |
| Nieuport (now Nieuwpoort) | 51.1301 | 2.7513 | −155 | +159 | 45, 6 | East end of the perimeter |
| Compiègne | 49.4179 | 2.8261 | −153 | −32 | 46, 101 | Armistice signed nearby, 22 June |
| Rethondes | 49.4159 | 2.9392 | −144 | −32 | 50, 101 | Village by the armistice clearing |
| Paris | 48.8534 | 2.3488 | −188 | −94 | off frame | Open city 10 June; occupied 14 June |

Further on-frame places, same source and method; their roles appear in the text below.

| Place | Lat N | Lon E | East km | North km | Cell x, y |
|---|---|---|---|---|---|
| Eben-Emael village | 50.7940 | 5.6669 | +52 | +121 | 148, 24 |
| Tongeren (Tongres) | 50.7805 | 5.4648 | +37 | +120 | 141, 25 |
| Crehen | 50.6598 | 5.0633 | +9 | +107 | 127, 32 |
| Thisnes | 50.6658 | 5.0438 | +7 | +107 | 126, 31 |
| Jandrain | 50.6744 | 4.9802 | +3 | +108 | 124, 31 |
| Orp-le-Grand | 50.7033 | 4.9891 | +3 | +111 | 124, 29 |
| Jauche | 50.6814 | 4.9556 | +1 | +109 | 123, 31 |
| Tienen (Tirlemont) | 50.8075 | 4.9378 | −0 | +123 | 122, 24 |
| Huy | 50.5189 | 5.2328 | +21 | +91 | 133, 40 |
| Oreye | 50.7319 | 5.3582 | +30 | +115 | 137, 28 |
| Perbais | 50.6099 | 4.6549 | −20 | +101 | 112, 35 |
| Cortil-Noirmont | 50.5811 | 4.6434 | −21 | +98 | 112, 36 |
| Chastre | 50.6007 | 4.6340 | −22 | +100 | 112, 35 |
| Koningshooikt | 51.0961 | 4.6099 | −23 | +155 | 111, 7 |
| Mechelen | 51.0257 | 4.4776 | −33 | +147 | 106, 11 |
| Charleroi | 50.4114 | 4.4445 | −35 | +79 | 105, 46 |
| Mons | 50.4541 | 3.9523 | −71 | +84 | 87, 43 |
| Bouvignes | 50.2738 | 4.8979 | −3 | +64 | 121, 53 |
| Yvoir | 50.3279 | 4.8806 | −4 | +70 | 120, 50 |
| Anhee | 50.3104 | 4.8783 | −4 | +68 | 120, 51 |
| Haut-le-Wastia | 50.3051 | 4.8417 | −7 | +67 | 119, 51 |
| Onhaye | 50.2415 | 4.8407 | −7 | +60 | 119, 55 |
| Anthee | 50.2402 | 4.7620 | −13 | +60 | 116, 55 |
| Beaumont (B) | 50.2370 | 4.2393 | −50 | +59 | 97, 55 |
| Hastiere | 50.2185 | 4.8245 | −8 | +57 | 118, 56 |
| Fumay | 49.9913 | 4.7077 | −17 | +32 | 114, 69 |
| Revin | 49.9404 | 4.6350 | −22 | +27 | 112, 72 |
| Nouzonville | 49.8137 | 4.7474 | −14 | +12 | 116, 79 |
| Rocroi | 49.9261 | 4.5222 | −30 | +25 | 107, 73 |
| Vresse | 49.8728 | 4.9306 | −1 | +19 | 122, 75 |
| Alle | 49.8412 | 4.9701 | +2 | +15 | 124, 77 |
| Herbeumont | 49.7809 | 5.2358 | +21 | +9 | 133, 81 |
| Cugnon | 49.8022 | 5.2027 | +19 | +11 | 132, 79 |
| Bertrix | 49.8560 | 5.2554 | +23 | +17 | 134, 76 |
| Paliseul | 49.9040 | 5.1354 | +14 | +22 | 130, 74 |
| Libramont | 49.9174 | 5.3732 | +31 | +24 | 138, 73 |
| Bastogne | 50.0035 | 5.7184 | +56 | +34 | 150, 68 |
| Witry | 49.8594 | 5.6128 | +48 | +18 | 147, 76 |
| Nives | 49.9128 | 5.6014 | +47 | +23 | 146, 73 |
| Arlon | 49.6833 | 5.8167 | +63 | −2 | 154, 86 |
| Florenville | 49.6998 | 5.3074 | +26 | −0 | 136, 85 |
| Marche-en-Famenne | 50.2268 | 5.3442 | +29 | +58 | 137, 56 |
| La Roche-en-Ardenne | 50.1836 | 5.5755 | +46 | +54 | 145, 58 |
| Houffalize | 50.1324 | 5.7896 | +61 | +48 | 153, 61 |
| Ciney | 50.2945 | 5.1002 | +11 | +66 | 128, 52 |
| Beauraing | 50.1104 | 4.9555 | +1 | +45 | 123, 62 |
| Vianden | 49.9350 | 6.2089 | +91 | +26 | 168, 72 |
| Diekirch | 49.8669 | 6.1545 | +87 | +18 | 166, 76 |
| Aachen | 50.7766 | 6.0834 | +81 | +119 | 163, 25 |
| Glaire | 49.7167 | 4.9167 | −2 | +2 | 122, 84 |
| Bazeilles | 49.6765 | 4.9775 | +3 | −3 | 124, 86 |
| Balan | 49.6888 | 4.9648 | +2 | −1 | 123, 86 |
| Torcy (Sedan) | 49.7019 | 4.9300 | −1 | +0 | 122, 85 |
| Frenois | 49.6887 | 4.9022 | −3 | −1 | 121, 86 |
| Saint-Menges | 49.7387 | 4.9263 | −1 | +4 | 122, 83 |
| Fleigneux | 49.7479 | 4.9486 | +1 | +5 | 123, 82 |
| Noyers-Pont-Maugis | 49.6616 | 4.9374 | −0 | −4 | 122, 87 |
| Cheveuges | 49.6666 | 4.8782 | −4 | −4 | 120, 87 |
| Chehery | 49.6424 | 4.8731 | −5 | −7 | 120, 88 |
| Connage | 49.6256 | 4.8484 | −7 | −8 | 119, 89 |
| Maisoncelle-et-Villers | 49.5966 | 4.9111 | −2 | −12 | 121, 91 |
| Dom-le-Mesnil (Bar mouth, Pont-a-Bar) | 49.6901 | 4.8036 | −10 | −1 | 118, 86 |
| Vendresse | 49.6032 | 4.7936 | −11 | −11 | 117, 90 |
| Le Mont-Dieu | 49.5474 | 4.8647 | −5 | −17 | 120, 94 |
| La Besace | 49.5571 | 4.9611 | +1 | −16 | 123, 93 |
| Raucourt | 49.6034 | 4.9570 | +1 | −11 | 123, 90 |
| Mouzon | 49.6071 | 5.0757 | +10 | −11 | 127, 90 |
| Carignan | 49.6316 | 5.1680 | +16 | −8 | 131, 89 |
| La Ferte-sur-Chiers | 49.5756 | 5.2428 | +22 | −14 | 133, 92 |
| Longwy | 49.5217 | 5.7619 | +59 | −20 | 152, 95 |
| Stenay | 49.4949 | 5.1861 | +18 | −23 | 131, 97 |
| Le Chesne | 49.5134 | 4.7642 | −13 | −21 | 116, 95 |
| La Horgne | 49.6266 | 4.6689 | −20 | −8 | 113, 89 |
| Bouvellemont | 49.5838 | 4.6619 | −20 | −13 | 112, 92 |
| Poix-Terron | 49.6504 | 4.6415 | −22 | −6 | 112, 88 |
| Signy-l'Abbaye | 49.6983 | 4.4211 | −37 | −0 | 104, 85 |
| Attigny | 49.4785 | 4.5780 | −26 | −25 | 109, 97 |
| Vouziers | 49.3979 | 4.7012 | −17 | −34 | 114, 102 |
| Chateau-Porcien | 49.5274 | 4.2453 | −50 | −19 | 97, 95 |
| Chaumont-Porcien | 49.6506 | 4.2508 | −50 | −6 | 98, 88 |
| Juniville | 49.3967 | 4.3828 | −40 | −34 | 102, 102 |
| Rozoy-sur-Serre | 49.7096 | 4.1290 | −58 | +1 | 93, 85 |
| Dizy-le-Gros | 49.6292 | 4.0233 | −66 | −8 | 89, 89 |
| Clermont-les-Fermes | 49.6677 | 3.9376 | −72 | −4 | 86, 87 |
| Marle | 49.7401 | 3.7706 | −84 | +4 | 80, 83 |
| Hirson | 49.9226 | 4.0826 | −62 | +25 | 92, 73 |
| Vervins | 49.8351 | 3.9093 | −74 | +15 | 85, 78 |
| Guise | 49.9006 | 3.6280 | −94 | +22 | 75, 74 |
| Ribemont | 49.7954 | 3.4589 | −107 | +10 | 69, 80 |
| La Fere | 49.6629 | 3.3663 | −113 | −4 | 66, 87 |
| Saint-Simon (Crozat canal) | 49.7459 | 3.1777 | −127 | +5 | 59, 83 |
| Soissons | 49.3817 | 3.3236 | −117 | −36 | 64, 103 |
| Berry-au-Bac | 49.4034 | 3.9014 | −75 | −33 | 85, 102 |
| Neufchatel-sur-Aisne | 49.4313 | 4.0341 | −65 | −30 | 90, 100 |
| Landrecies | 50.1250 | 3.6917 | −90 | +47 | 78, 61 |
| Maubeuge | 50.2788 | 3.9727 | −69 | +64 | 88, 53 |
| Valenciennes | 50.3591 | 3.5251 | −101 | +73 | 72, 48 |
| Conde-sur-l'Escaut | 50.4544 | 3.5888 | −97 | +84 | 74, 43 |
| Maulde | 50.5023 | 3.4337 | −108 | +89 | 69, 41 |
| Douai | 50.3707 | 3.0792 | −133 | +74 | 56, 48 |
| Haubourdin | 50.6083 | 2.9914 | −139 | +101 | 53, 35 |
| Lomme | 50.6436 | 2.9872 | −139 | +105 | 53, 33 |
| Armentieres | 50.6857 | 2.8821 | −147 | +109 | 49, 30 |
| Comines | 50.7615 | 3.0106 | −137 | +118 | 54, 26 |
| Hazebrouck | 50.7237 | 2.5373 | −171 | +114 | 37, 28 |
| Hoymille | 50.9719 | 2.4474 | −177 | +141 | 34, 14 |
| Spycker | 50.9691 | 2.3218 | −186 | +141 | 29, 15 |
| Mardyck | 51.0195 | 2.2599 | −190 | +147 | 27, 12 |
| Bourbourg | 50.9478 | 2.1958 | −195 | +139 | 25, 16 |
| Watten | 50.8368 | 2.2135 | −194 | +126 | 25, 22 |
| Rosendael | 51.0420 | 2.4049 | −180 | +149 | 32, 10 |
| Zuydcoote | 51.0610 | 2.4934 | −174 | +151 | 36, 9 |
| Ghyvelde | 51.0528 | 2.5264 | −171 | +150 | 37, 10 |
| Teteghem | 51.0186 | 2.4445 | −177 | +146 | 34, 12 |
| Hondschoote | 50.9780 | 2.5837 | −167 | +142 | 39, 14 |
| Ham | 49.7472 | 3.0730 | −134 | +5 | 55, 82 |
| Albert | 50.0009 | 2.6510 | −164 | +33 | 40, 68 |
| Doullens | 50.1572 | 2.3402 | −186 | +51 | 29, 60 |
| Corbie | 49.9067 | 2.5068 | −175 | +23 | 35, 74 |
| Picquigny | 49.9441 | 2.1438 | −201 | +27 | 22, 72 |
| Hangest-sur-Somme | 49.9809 | 2.0645 | −206 | +31 | 19, 69 |
| Airaines | 49.9683 | 1.9427 | −215 | +30 | 15, 70 |
| Mareuil-Caubert | 50.0682 | 1.8306 | −223 | +41 | 11, 65 |
| Huppy | 50.0252 | 1.7638 | −228 | +36 | 9, 67 |
| Moyenneville | 50.0708 | 1.7503 | −229 | +41 | 8, 64 |
| Cambron | 50.1108 | 1.7702 | −227 | +45 | 9, 62 |
| Saint-Valery-sur-Somme | 50.1833 | 1.6333 | −237 | +54 | 4, 58 |
| Bapaume | 50.1038 | 2.8497 | −150 | +45 | 48, 63 |
| Vimy | 50.3724 | 2.8103 | −152 | +75 | 46, 48 |
| Duisans | 50.3063 | 2.6865 | −161 | +67 | 42, 51 |
| Warlus | 50.2748 | 2.6687 | −163 | +64 | 41, 53 |
| Berneville | 50.2664 | 2.6713 | −162 | +63 | 41, 54 |
| Dainville | 50.2810 | 2.7260 | −158 | +64 | 43, 53 |
| Achicourt | 50.2743 | 2.7578 | −156 | +64 | 44, 53 |
| Agny | 50.2591 | 2.7600 | −156 | +62 | 44, 54 |
| Beaurains | 50.2660 | 2.7947 | −154 | +63 | 46, 54 |
| Mercatel | 50.2355 | 2.7958 | −154 | +59 | 46, 55 |
| Wancourt | 50.2473 | 2.8695 | −148 | +61 | 48, 55 |
| Tilloy | 50.2752 | 2.8146 | −152 | +64 | 46, 53 |
| Carvin | 50.4924 | 2.9581 | −142 | +88 | 52, 41 |
| Saint-Venant | 50.6195 | 2.5395 | −171 | +102 | 37, 34 |
| Lestrem (Le Paradis) | 50.6199 | 2.6865 | −161 | +102 | 42, 34 |
| Hesdin | 50.3735 | 2.0382 | −207 | +75 | 19, 48 |
| Montreuil | 50.4637 | 1.7635 | −227 | +85 | 9, 43 |
| Etaples | 50.5219 | 1.6332 | −236 | +91 | 4, 39 |
| Samer | 50.6384 | 1.7463 | −228 | +104 | 9, 33 |
| Desvres | 50.6688 | 1.8348 | −221 | +108 | 12, 31 |
| Le Portel | 50.7056 | 1.5757 | −240 | +112 | 3, 29 |
| Saint-Martin-Boulogne | 50.7269 | 1.6186 | −237 | +114 | 4, 28 |
| Wimereux | 50.7696 | 1.6114 | −237 | +119 | 4, 26 |
| Marquise | 50.8129 | 1.7079 | −230 | +124 | 7, 23 |
| Coquelles | 50.9346 | 1.7988 | −223 | +137 | 11, 16 |
| Sangatte | 50.9456 | 1.7532 | −227 | +138 | 9, 16 |
| Guines | 50.8671 | 1.8702 | −218 | +130 | 13, 20 |
| Les Attaques | 50.9096 | 1.9296 | −214 | +134 | 15, 18 |
| Marck | 50.9490 | 1.9433 | −213 | +139 | 16, 16 |
| Tournai | 50.6071 | 3.3893 | −111 | +101 | 67, 35 |
| Oudenaarde (Audenarde) | 50.8517 | 3.6089 | −95 | +128 | 75, 21 |
| Bruges | 51.2089 | 3.2242 | −122 | +168 | 62, 1 |
| Menen (Menin) | 50.7972 | 3.1225 | −129 | +122 | 58, 24 |
| Wervik | 50.7807 | 3.0385 | −135 | +120 | 55, 25 |
| Wytschaete | 50.7863 | 2.8837 | −146 | +121 | 49, 25 |
| Roeselare (Roulers) | 50.9465 | 3.1227 | −129 | +138 | 58, 16 |
| Tielt (Thielt) | 50.9993 | 3.3271 | −115 | +144 | 65, 13 |
| Diksmuide (Dixmude) | 51.0325 | 2.8638 | −147 | +148 | 49, 11 |
| Poperinge | 50.8539 | 2.7266 | −157 | +128 | 44, 21 |
| Bulskamp | 51.0423 | 2.6494 | −163 | +149 | 41, 10 |
| Thionville | 49.3599 | 6.1604 | +88 | −38 | 167, 104 |
| Forges-les-Eaux | 49.6139 | 1.5445 | −245 | −10 | 0, 90 |
| Ostend | 51.2155 | 2.9270 | −143 | +168 | 51, 1 |
| Saint-Vith | 50.2815 | 6.1272 | +85 | +64 | 165, 53 |
| Caubert (Mont de Caubert) | 50.0777 | 1.8186 | −224 | +42 | 11, 64 |
| Bienfay | 50.0688 | 1.7787 | −227 | +41 | 9, 65 |
| Villers-sur-Mareuil | 50.0647 | 1.8062 | −225 | +40 | 10, 65 |
| Saint-Pierre-Brouck | 50.8959 | 2.1866 | −196 | +133 | 25, 19 |
| Holque | 50.8545 | 2.2035 | −195 | +128 | 25, 21 |
| Leffe | 50.2668 | 4.9078 | −2 | +63 | 121, 54 |
| Anseremme | 50.2400 | 4.8990 | −3 | +60 | 121, 55 |
| Wanze (Mehaigne mouth) | 50.5391 | 5.2085 | +19 | +93 | 132, 38 |
| Baincthun | 50.7099 | 1.6807 | −232 | +112 | 6, 29 |
| Acq | 50.3472 | 2.6574 | −163 | +72 | 41, 49 |
| Mont-Saint-Eloi | 50.3511 | 2.6925 | −161 | +72 | 42, 49 |
| Mezieres | 49.7605 | 4.7268 | −15 | +7 | 115, 82 |
| Chateau-Regnault | 49.8586 | 4.7340 | −15 | +17 | 115, 76 |
| Corbion | 49.7977 | 5.0075 | +5 | +11 | 125, 80 |
| Sugny | 49.8150 | 4.9022 | −3 | +13 | 121, 79 |
| Fays-les-Veneurs | 49.8661 | 5.1612 | +16 | +18 | 130, 76 |
| Illy | 49.7359 | 4.9616 | +2 | +4 | 123, 83 |
| Givonne | 49.7210 | 4.9879 | +3 | +2 | 124, 84 |
| Haraucourt | 49.6231 | 4.9619 | +2 | −9 | 123, 89 |
| Tannay | 49.5256 | 4.8328 | −8 | −20 | 119, 95 |
| Beaumont-en-Argonne | 49.5380 | 5.0578 | +8 | −18 | 127, 94 |
| Inor | 49.5469 | 5.1627 | +16 | −17 | 131, 94 |
| Flize | 49.6987 | 4.7717 | −12 | −0 | 116, 85 |
| Launois-sur-Vence | 49.6534 | 4.5395 | −29 | −5 | 108, 88 |
| Liart | 49.7682 | 4.3421 | −43 | +7 | 101, 81 |
| Dercy | 49.7039 | 3.6855 | −90 | +0 | 77, 85 |
| Mortiers | 49.6876 | 3.6678 | −92 | −2 | 77, 86 |
| Le Catelet | 50.0017 | 3.2447 | −122 | +33 | 62, 68 |
| Marcoing | 50.1211 | 3.1732 | −127 | +47 | 59, 62 |
| Solre-le-Chateau | 50.1743 | 4.0890 | −61 | +53 | 92, 59 |
| Cerfontaine | 50.1705 | 4.4103 | −38 | +52 | 104, 59 |
| Le Quesnoy | 50.2480 | 3.6366 | −93 | +61 | 76, 55 |
| Noyon | 49.5833 | 3.0000 | −140 | −13 | 53, 92 |
| Chauny | 49.6151 | 3.2186 | −124 | −10 | 60, 90 |
| Aumale | 49.7698 | 1.7559 | −229 | +8 | 8, 81 |
| Le Crotoy | 50.2160 | 1.6250 | −237 | +57 | 4, 56 |
| Pont-Remy | 50.0500 | 1.9167 | −217 | +39 | 14, 66 |
| Lumbres | 50.7069 | 2.1208 | −201 | +112 | 22, 29 |
| Ardres | 50.8579 | 1.9817 | −210 | +129 | 17, 21 |
| Loon-Plage | 50.9965 | 2.2177 | −193 | +144 | 26, 13 |
| Fort-Mardyck | 51.0290 | 2.3072 | −187 | +148 | 29, 11 |
| Deinze | 50.9817 | 3.5310 | −100 | +142 | 72, 14 |
| Izegem | 50.9140 | 3.2138 | −123 | +135 | 61, 18 |
| Nevele | 51.0353 | 3.5457 | −99 | +148 | 73, 11 |
| Lier | 51.1313 | 4.5704 | −26 | +159 | 109, 6 |
| Hasselt | 50.9311 | 5.3378 | +28 | +137 | 137, 17 |
| Briegden | 50.8756 | 5.6325 | +49 | +131 | 147, 20 |
| Vise | 50.7376 | 5.6991 | +54 | +115 | 150, 27 |
| Andenne | 50.4894 | 5.0951 | +11 | +88 | 128, 41 |
| Clervaux | 50.0547 | 6.0314 | +78 | +39 | 162, 65 |
| Wiltz | 49.9655 | 5.9339 | +71 | +29 | 158, 70 |
| Monschau | 50.5546 | 6.2400 | +93 | +95 | 169, 38 |
| Saint-Hubert | 50.0267 | 5.3740 | +31 | +36 | 138, 67 |
| Rochefort | 50.1631 | 5.2216 | +20 | +51 | 133, 59 |
| Gedinne | 49.9804 | 4.9367 | −0 | +31 | 122, 70 |
| Marchovelette | 50.5230 | 4.9406 | +0 | +91 | 123, 39 |
| Beauvechain | 50.7820 | 4.7718 | −12 | +120 | 117, 25 |
| Aalst | 50.9360 | 4.0355 | −64 | +137 | 90, 16 |
| Ninove | 50.8278 | 4.0266 | −65 | +125 | 90, 22 |
| Halle | 50.7338 | 4.2345 | −50 | +115 | 97, 28 |
| Dendermonde | 51.0287 | 4.1011 | −60 | +148 | 93, 11 |
| Eeklo | 51.1870 | 3.5565 | −98 | +165 | 73, 2 |
| Bavay | 50.2983 | 3.7937 | −82 | +66 | 81, 52 |
| Les Hautes-Rivieres | 49.8860 | 4.8419 | −7 | +20 | 119, 75 |
| Etalle | 49.6739 | 5.6002 | +48 | −3 | 146, 87 |
| Habay-la-Neuve | 49.7282 | 5.6474 | +51 | +3 | 148, 84 |
| Fauvillers | 49.8512 | 5.6640 | +52 | +17 | 149, 77 |
| Strainchamps | 49.8804 | 5.6854 | +54 | +20 | 149, 75 |
| Wailly | 50.2461 | 2.7200 | −159 | +61 | 43, 55 |

The coordinates were tested against the distances the sources print, and most agree within the difference between a road and a straight line: La Ferté is "20 km east of Sedan" against 24 km computed, Bulson "10–11 km south" against 8.5, Chémery 5 km from Bulson against 4.7, Hesdin 48 km from Boulogne against 49, Lille "over 64 km" from Dunkirk against 65 ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Battle of Boulogne (1940)](https://en.wikipedia.org/wiki/Battle_of_Boulogne_(1940)), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk)). Three printed distances do not fit, and the coordinates should win: Wikipedia's "Charleville-Mézières about 25 km north-west of Sedan" (17 km west-north-west by coordinates), the Hannut article's "Oreye about 11 km northeast" (21 km), and the Calais article's "Gravelines roughly 50 km from Dunkirk" (18 km). Useful computed distances are Sedan–Dinant 62 km, Sedan–Montcornet 67, Sedan–Abbeville 227, Hannut–Gembloux 30, Louvain–Wavre 19, Wavre–Namur 34, Calais–Dunkirk 38, Gravelines–Dunkirk 18, Dunkirk–La Panne 17 and Dunkirk–Dover 75.

Seven positions are stand-ins and should be corrected from a map before anything is drawn on them: the three Albert Canal bridges are placed at their village centres (each bridge is at the edge of its village, up to 1 km off); the ouvrage of La Ferté is placed at Villy; Le Paradis at Lestrem; Mont de Caubert at the hamlet of Caubert; Hill 111 at Arras is known only as "1 km north-west of Wailly"; Amiens and Le Cateau have coordinates visibly rounded to a tenth of a degree; and Gaulier, Pont-Neuf, Bellevue, La Boulette, Hills 246, 247 and 301 and the Marfée wood at Sedan have no coordinate at all (Gaulier is taken as Floing). A map maker should also know the name traps. There are three Montcornets (the battle is in Aisne), three Waillys, two Warlus and two Moyennevilles, a Comines on each side of the border and several Beaumonts (Rommel's is in Hainaut). Modern maps print Leuven for Louvain, Tienen for Tirlemont, Kanne for Canne, Kortrijk for Courtrai, Veurne for Furnes, Nieuwpoort for Nieuport, De Panne for La Panne, Diksmuide for Dixmude, Ieper for Ypres, Wormhout for Wormhoudt, the Scheldt for the Escaut and the Leie for the Lys; Charleville and Mézières were two towns in 1940.

### The campaign is a sequence of water lines with few decisive crossings

The fighting moves from one water line to the next: the Albert Canal and the Meuse (10–15 May), the Dyle (14–16 May), the Senne, Dendre and Escaut (16–21 May), the Canal Line and the Lys (23–28 May), the Dunkirk canals (29 May–4 June), then the Somme and Aisne. The **Meuse**, 925 km long, passes Verdun, Stenay, Sedan, Charleville-Mézières, Givet, Dinant, Namur, Huy and Liège before turning north to Maastricht; the Chiers joins it at Bazeilles, the Bar near Dom-le-Mesnil, the Semois at Monthermé, the Lesse at Anseremme, the Sambre at Namur and the Ourthe at Liège ([Meuse](https://en.wikipedia.org/wiki/Meuse)). French planners treated it as an obstacle that would buy time, and on 12 May they blew its bridges "except at Mézières" ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). **No width or depth for the Meuse at any crossing point was found, so none should be printed.**

At the **Albert Canal**, the Belgian delaying line from Antwerp to Liège, gliders left Cologne at 04:30 on 10 May. Group Granite (85 men, 11 gliders, 9 of which landed on the fort) took the surface of Eben-Emael; Group Steel (92 men) landed at Veldwezelt at 05:20 and Group Concrete (96 men) at Vroenhoven at 05:15, and both took their bridges intact; Group Iron (90 men) landed at Canne at 05:28, where the Belgians blew the bridge. Relief reached Veldwezelt at 21:30 and Vroenhoven at 21:40 that evening, and **the fort surrendered at 12:30 on 11 May** with more than 1,000 prisoners ([Battle of Fort Eben-Emael](https://en.wikipedia.org/wiki/Battle_of_Fort_Eben-Emael)). The Belgian 4th and 7th Divisions held the west bank for nearly 36 hours before the Germans advanced past Tongeren ([Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)).

In the **Ardennes**, Panzergruppe Kleist had more than 41,140 vehicles and only four march routes; on 13 May a traffic jam about 250 km long ran from the Meuse back toward the Rhine on one of them ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). Belgian Chasseurs Ardennais held 1st Panzer at Bodange for about eight hours on 10 May. The Semois was crossed at Mouzaive in the night of 11/12 May and at Bouillon on 12 May by 1st Panzer, at Cugnon and Herbeumont by 10th Panzer, and at Vresse by 2nd Panzer, which reached Sedan last. Guderian's spearhead stood on the Meuse on the evening of 12 May, 57 hours after the start, where the French had allowed at most 60 ([Percée de Sedan](https://fr.wikipedia.org/wiki/Percée_de_Sedan), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). The four routes themselves are not named in any source read.

At **Sedan** the three crossings of 13 May span about 8 km of river. 1st Panzer crossed at Gaulier near Floing, in the centre, where the river bends north to Glaire and a 2 km gap between Bunker 305 and Bunker 211 at the Pont Neuf was the key weakness. 2nd Panzer crossed at Donchery, at the western end, after 3 km of open ground. 10th Panzer crossed at Wadelincourt, 2 km south of Sedan, across 600–800 m of flat meadow, after French guns had destroyed 81 of its 96 boats near Bazeilles. Hill 247 above Gaulier fell about 20:00, Frénois by 20:10, Hill 301 about 22:40, and the Col de la Boulette, 3 km south of Sedan, around midnight. The pontoon bridge at Gaulier was ready by about 01:00 on 14 May and the first tanks crossed at 07:20 ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Percée de Sedan](https://fr.wikipedia.org/wiki/Percée_de_Sedan)). The French second line lay about 10 km behind the river on the Bulson ridge; German tanks reached it first on 14 May, and fighting at Bulson, Chéhéry and Connage pushed the French back to Chémery. The turn west was made possible by **two bridges over the Ardennes Canal found intact at Malmy and Omicourt on 14 May**; the Bar valley there was the boundary between the French Second and Ninth Armies. Stonne, on high ground overlooking Sedan, then changed hands 17 times: first German at 08:00 on 15 May, last German at about 17:30–17:45 on 17 May ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Bataille de Stonne](https://fr.wikipedia.org/wiki/Bataille_de_Stonne)).

At **Monthermé** the French blew the bridge at 07:00 on 12 May. 6th Panzer crossed in rubber boats about 15:00 on 13 May and held the peninsula inside the river loop by 19:00, but could not break the line across its base that evening or on 14 May. A bridge was in service in the night of 14/15 May, tanks crossed at dawn, and Reinhardt's corps advanced 59.5 km to Montcornet that day ([Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé)). At **Dinant** Belgian engineers destroyed the Houx rail bridge at 14:45 on 12 May and the Dinant bridge shortly after 16:00. The first German crossing of the Meuse was at Houx, 5 km downstream, by lock no. 4 and a weir with a footbridge to an island; **the weir had been left intact so that the river upstream would not drop**, and French artillery was firing on the crossing by 22:30 on 12 May. 7th Panzer took Leffe late on 12 May, its riflemen crossed toward Bouvignes from 03:30 on 13 May, and Rommel burned houses in Leffe for smoke. Haut-le-Wastia fell about midday on 13 May, was retaken by French dragoons at about 07:00 on 14 May and lost again; the French 1st Armoured Division was beaten at Flavion on 15 May ([Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940))).

North of the Meuse the tank battle of 12–13 May was fought on a ridge that "ran from Hannut through Crehen to Merdorp", between two streams in cuts two to three metres deep, the Petite Gette and the Mehaigne. The **Gembloux gap** behind it, 20–30 km of open country between Wavre and Namur with "few natural obstacles", had one anti-tank obstacle that mattered: the Namur–Brussels railway line at Gembloux and Ernage, where German tanks were held on 15 May ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut), [Battle of Gembloux (1940)](https://en.wikipedia.org/wiki/Battle_of_Gembloux_(1940))). The **Dyle line** ran from Antwerp along the Dyle to Louvain and Wavre, across the gap to Namur, then along the Meuse to Givet, with the BEF on about 20 km from Louvain to Wavre and the French First Army on about 35 km from Wavre to Namur. The retreat ordered on 16 May went in three night bounds, to the Senne (16/17 May), the Dendre (17/18) and the Escaut (18/19) ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)).

The **Canal Line** is where the panzers stopped. From north to south the British held Gravelines, St Momelin, St Omer, Robecq, Hinges, Béthune, La Bassée and Raches, with Hazebrouck and Cassel behind, and sluices were opened to flood the system; the stretch from Gravelines to La Bassée measures about 77 km along the table's points (computed). Germans crossed "from St Omer to the south of Aire" on 23 May and held bridgeheads between St Omer and Robecq and at St Pierre Brouck on 24 May. Rundstedt's directive after Hitler's visit fixed the halt: "the general line Lens–Béthune–Aire–St Omer–Gravelines (Canal Line) will not be passed" ([Ellis, ch. IX](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-9.html)). The **Dunkirk perimeter** ran in a half circle from Nieuport through Furnes, Bulskamp and Bergues to Gravelines along canals "about 7 miles (11 km) from the coast", French in the west and British in the east; by 29 May its land side was the Bergues–Furnes and Furnes–Nieuport canals ([Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk), [Bataille de Dunkerque](https://fr.wikipedia.org/wiki/Bataille_de_Dunkerque)). The **Somme**, 245 km long through Saint-Quentin, Ham, Péronne, Corbie, Amiens and Abbeville, has a steep-sided valley whose flat bottom is fen and pools left by peat cutting, with a canal beside it ([Somme (river)](https://en.wikipedia.org/wiki/Somme_(river))). River and canal courses between the table's towns must be drawn from a map; these notes fix only the points they pass.

The **Maginot Line** proper (142 ouvrages, 352 casemates, about 5,000 blockhouses) ran from Switzerland to the Luxembourg corner, with a lighter extension along the Belgian border. Sources disagree on where it "ended" (Longwy, La Ferté 20 km east of Sedan, or Sedan itself); the fort of La Ferté was taken on 19 May after a four-day assault in which its whole crew of 107 died ([Maginot Line](https://en.wikipedia.org/wiki/Maginot_Line), [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940))). At Sedan itself the defence was 103 pillboxes, 42 from before the war and 61 built by 10 May, on a belt 6 km deep.

### The front can be given honestly at five moments, as named places

No source read traces a front line village by village. What follows joins sourced anchor places; the joins are inferences. On **10 May** the German side stood on the frontiers from Aachen past Monschau and the river Our at Vianden to Echternach; the Belgian covering line was the Albert Canal from Antwerp to Liège and the Meuse from Liège to Namur; and the Allied main line, once occupied, ran Antwerp, Louvain, Wavre, Gembloux, Namur, the Meuse by Dinant, Givet, Monthermé and Charleville to Sedan, then Mouzon, La Ferté, Montmédy and Longuyon ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)). By the evening of **12 May** the Germans were on the Meuse at Sedan, Monthermé and Dinant–Houx, and the French cavalry held Tirlemont–Hannut–Huy. On **14–15 May** the Dyle position was held from Louvain to Namur while the Sedan bridgehead reached Bulson, Chémery and the Ardennes Canal and Reinhardt reached Montcornet ([Battle of Gembloux (1940)](https://en.wikipedia.org/wiki/Battle_of_Gembloux_(1940)), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)).

The turning-point line of **20–21 May** is a corridor. Its southern wall ran from Noyelles and Abbeville along the Somme by Amiens and Péronne, then (by reconstruction from the rivers) by Ham and La Fère to the Aisne at Rethel and Attigny and so to Stonne; German outposts already stood south of the Somme at Moyenneville and Huppy. Its northern wall was the Escaut by Audenarde, Tournai and Maulde, then Valenciennes, Douai and the Arras salient, with only Allied garrisons west of Arras at Boulogne, Calais and on the Canal Line. **At Arras the corridor was 40 km wide** ([Battle of Abbeville](https://en.wikipedia.org/wiki/Battle_of_Abbeville), [Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940))). For **25 May** the British official history gives an explicit list, the best line in the notes: the BEF held 87 miles with seven divisions on Dunkirk–St Omer–Aire–Béthune–Carvin–Raches, facing west and south; the French First Army held Denain–St Amand–Bourghelles; the BEF again held the old frontier defences to Halluin; and the Belgians held the Lys to Ghent. Facing the Canal Line that day were 1st, 3rd, 4th, 6th, 7th and 8th Panzer, with 2nd at Boulogne and 10th at Calais ([Ellis, ch. IX](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-9.html)). On 26 May the pocket was "about 60 miles (97 km) deep and 15 miles (24 km) wide" ([Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk)). On **4 June** Dunkirk was gone and the front was the Weygand line, from the sea along the Somme, with German bridgeheads south of the river at Abbeville, Amiens and Péronne, then the Aisne to the Sedan–Stonne area and the Maginot Line eastward: 965 km held by 64 French divisions in fortified "hedgehog" villages ([Fall Rot](https://en.wikipedia.org/wiki/Fall_Rot)).

### Four kinds of country, and towns distinctive enough to draw

The **Ardennes** are "forests, rough terrain, rolling hills" averaging 350–400 m, cut by steep-sided valleys; Allied generals thought them "impenetrable to massed vehicular traffic" and expected a crossing to take "at least 15 days" ([Ardennes](https://en.wikipedia.org/wiki/Ardennes)). West of the Meuse the Belgian and Picard plain is "easy tank country". Flanders north of the Béthune–Cassel line is wet lowland with canals, "marshy country unsuitable for tanks", ending in dunes and beach from Gravelines to Nieuport. The Somme floor is marsh. These are hills and forest, not mountains: the highest sourced ground on the map is Stonne at 338–340 m.

The drawable landmarks are sourced. **Eben-Emael** is a fort with one side on the canal and walls 4.3 m thick. **Dinant** has a bridge facing the Collégiale Notre-Dame, a citadel above the town, the Château de Crèvecœur over Bouvignes, and at Houx an island, a lock and a weir. **Monthermé** is a river loop under wooded slopes with a blown bridge whose metal frame still stood out of the water. **Sedan** has open meadows before the river, concrete bunkers on the south bank, the Marfée heights and wood behind, and a textile mill on the bank at Gaulier. **Stonne** was a hilltop village of 74 people between two forests, with a butte called the Pain de Sucre, and was entirely destroyed ([Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940)), [Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé), [Stonne](https://fr.wikipedia.org/wiki/Stonne)). **Montcornet** is a road junction with swampy ground that trapped B1 bis tanks. **Cassel** stands on a hill at the meeting of five roads. **Boulogne** has a harbour at the mouth of the Liane, steep streets up to a walled Haute Ville and the Mont Lambert ridge above it; **Calais** has Vauban walls with twelve bastions and a citadel ringed by water ([Battle of Boulogne (1940)](https://en.wikipedia.org/wiki/Battle_of_Boulogne_(1940)), [Siege of Calais (1940)](https://en.wikipedia.org/wiki/Siege_of_Calais_(1940))).

**Dunkirk** needs the most care. Its docks were wrecked and its oil tanks set alight in the raids of 27 May; the East Mole was a breakwater about 1.4–1.6 km long, not built for ships to berth, from which nearly 200,000 men embarked; the beach, "the longest sand beach in Europe", runs east by Malo-les-Bains, Zuydcoote, Bray-Dunes and La Panne and shelves so gently that small craft stopped about 100 yards out and men waded. Piers were improvised at Bray-Dunes and La Panne from lorries driven out at low tide, weighted with sandbags and decked with planks. Ninety per cent of the town was destroyed ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Ellis, ch. XIV](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-14.html), [Bataille de Dunkerque](https://fr.wikipedia.org/wiki/Bataille_de_Dunkerque)). Three sea routes led to Dover: Z, 72 km along the coast under German guns; X, 102 km; and Y, 161 km. Two wrecks can be placed: the cargo ship Clan Macalister off Zuydcoote from 29 May and the barge Ethel Everard at La Panne from 1 June.

### Weather is sourced for a handful of days, all at the end

For 10–27 May nothing usable on weather was found, though air operations on the scale of 10, 13 and 14 May imply flying weather. What is sourced: poor visibility at Hannut on the evening of 12 May; over Dunkirk, weather "not suitable for dive or low-level bombing" on 28 May, bad weather grounding the Luftwaffe on 30 and 31 May, and a clear morning with heavy air attack on 1 June, "only two-and-a-half good flying days in the whole operation" ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut), [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk)). One secondary article, citing the Meteorological Office chart for 26 May, describes a slow Atlantic low with overcast, rain, light winds and cloud as low as 300 feet, a ridge clearing the sky by 1 June, a sea that stayed smooth throughout, and smoke from the burning oil tanks drifting over the beaches and hiding troops from aircraft ([WeatherWorks](https://weatherworksinc.com/news/Dunkirk-Evacuation-Weather)). A sound schedule is therefore green late-spring country with no snow and no mud; fair weather to 27 May, **labelled as assumed**; a black smoke column over Dunkirk for the whole of chapter 5; a calm grey sea; overcast with few aircraft on 28–31 May; a clear sky and heavy bombing on 1 June. Conditions that are sourced and belong on screen are refugee columns on the roads, which slowed French movement and crowded the Arras roads on 21 May, the Ardennes traffic jam, darkness for the Houx crossing and smoke at Dinant ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940))). Do not script fog or thunderstorms on other dates.

## Equal armies, unequal placing: about 185 German units against 210 Allied

On 10 May the two sides were about equal in men and divisions. English Wikipedia's infobox gives Germany 141 divisions, 7,378 guns, 2,445 tanks and 3.3 million men against 135 Allied divisions, 13,974 guns and 3,383–4,071 French tanks; the German article gives 144 Allied divisions with 2,862,000 men; Frieser, as cited, counts 135 German divisions earmarked for the offensive with about 3 million men, 2,439 tanks and 7,378 guns, and notes that Germany had only about 120,000 motor vehicles to the French Army's 300,000 ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). **The Allies had about twice the guns** (France 10,700, Belgium 1,338, the BEF 1,280, the Netherlands 656) **and more tanks**: Frieser's front-line count is 3,254 French on the North-East Front, 310 British, about 270 Belgian light vehicles and 40 Dutch armoured cars ([Jentz tables and Frieser figures](https://chris-intel-corner.blogspot.com/2013/11/wwii-myths-german-tank-strength-in.html)). The spread in French totals (2,268; 3,254; about 3,400; 3,700; 4,071) is mostly a counting rule: 3,254 is the front, Zaloga's 4,071 appears to include depots and other theatres. Germany had the edge only in the air.

What decided the campaign was placing. Army Group B (Bock) had 29½ divisions with 3 panzer divisions for the Netherlands and central Belgium; **Army Group A (Rundstedt) had 45½ divisions with 7 of the 10 panzer divisions** for the Ardennes; Army Group C (Leeb) had 18 divisions facing the Maginot Line ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). From Jentz's table Army Group A's seven panzer divisions held 1,774 tanks and Army Group B's three held 808 (sums computed). They struck the two weakest French armies. At Sedan, Guderian's corps of up to 60,000 men, 771–788 tanks and 141 guns, with 303 flak guns, faced the 55th Division of older reservists and the 71st, inserted that morning: about 20,000 men and 174 guns ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940))).

### Order of battle

Formations are from the [Order of battle for the Battle of France](https://en.wikipedia.org/wiki/Order_of_battle_for_the_Battle_of_France), a page Wikipedia itself flags as under-cited and which is visibly wrong in places (it lists a Belgian corps under a French army and some German divisions twice). Treat division lists as a draft to check against a printed order of battle.

| Command | Commander | Formations and place |
|---|---|---|
| **Army Group B** | Bock | |
| 18th Army (Netherlands, later Antwerp and the Dunkirk perimeter) | Küchler | X Corps, XXVI Corps with 9th Panzer (Hubicki) and the SS-Verfügungs Division, 1st Cavalry Division; 7th Flieger and 22nd Air Landing Divisions under the Luftwaffe |
| 6th Army (central Belgium) | Reichenau | XVI Corps (Hoepner): 3rd and 4th Panzer. IV, IX, XI, XXVII Corps: infantry |
| **Army Group A** | Rundstedt | |
| 4th Army (Dinant) | Kluge | XV Corps (Hoth): 5th Panzer, 7th Panzer (Rommel). II, V, VIII Corps: infantry |
| Panzergruppe Kleist | Kleist | XIX Corps (Guderian): 1st (Kirchner), 2nd (Veiel), 10th (Schaal) Panzer, Infantry Regiment Großdeutschland, at Sedan. XLI Corps (Reinhardt): 6th, 8th Panzer, at Monthermé. XIV Corps (Wietersheim): 2nd, 13th, 29th Motorised |
| 12th Army | List | III, VI, XVIII Corps: infantry and 1st Mountain Division |
| 16th Army (Luxembourg, south flank) | Busch | VII, XIII, XXIII Corps: infantry |
| **Army Group C** (off the map) | Leeb | 1st Army (Witzleben), 7th Army (Dollmann) |
| **French Army Group 1** | Billotte (fatally injured 23 May), then Blanchard | |
| 7th Army (coast, to Breda) | Giraud | 1st DLM, 9th and 25th Motorised, 21st, 60th, 68th Infantry |
| BEF (Dyle, Louvain–Wavre) | Gort | I Corps: 1st, 2nd, 48th. II Corps (Brooke): 3rd, 4th, 50th. III Corps: 42nd, 44th. GHQ: 5th, the labour divisions 12th, 23rd, 46th, and 1st Army Tank Brigade |
| 1st Army (Gembloux gap) | Blanchard | Cavalry Corps (Prioux): 2nd and 3rd DLM. III, IV, V Corps: 1st and 15th Motorised, 1st Moroccan, 2nd and 5th North African, 101st |
| 9th Army (Meuse, Namur to west of Sedan) | Corap, replaced by Giraud about 15 May | II Corps: 5th Motorised, 4th DLC. XI Corps: 18th, 22nd Infantry, 1st DLC. XLI Corps: 61st Infantry, 102nd Fortress Division (Monthermé), 3rd Spahi Brigade. Reserve 4th North African, 53rd |
| 2nd Army (Sedan to Longuyon) | Huntziger | X Corps (Grandsard): 55th (Lafontaine, Sedan), 71st, 3rd North African. XVIII Corps: 1st and 3rd Colonial, 41st. 2nd and 5th DLC. Reserve 4th and 7th Tank Battalions (FCM 36), 205th and 213th Infantry Regiments |
| Armoured reserve | | 1st DCR (Bruneau), 2nd DCR (Bruché), 3rd DCR (Brocard), 3rd Motorised; 4th DCR (de Gaulle) formed during the battle |
| **Army Groups 2 and 3** (Maginot Line and Rhine, off the map) | Prételat; Besson | 3rd, 4th, 5th, 8th Armies; the British 51st (Highland) Division on the Saar |
| Belgian Army (Albert Canal, then Antwerp–Louvain, then the Lys) | King Leopold III | 22 divisions: 18 infantry, 2 Chasseurs Ardennais, 2 cavalry; Group K in the Ardennes |
| Dutch Army (off the map) | Winkelman | I–IV Corps, Light Division, Peel Division |

The supreme commander was Gamelin until 19–20 May, then Weygand; Georges commanded the North-East Front ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). No strength in men was found for any single army on either side.

### German tanks by division on 10 May

This is Jentz's table (Panzertruppen vol. 1) as reproduced on a blog; the copy dropped its empty cells and the column assignment was rebuilt by the researcher, checked by the fact that every column adds to the printed total ([Jentz tables](https://chris-intel-corner.blogspot.com/2013/11/wwii-myths-german-tank-strength-in.html)). The 7th Panzer row and the 3rd and 4th Panzer rows are confirmed independently ([7th Panzer Division](https://en.wikipedia.org/wiki/7th_Panzer_Division_(Wehrmacht)), [Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut)). The English Sedan article prints 1st Panzer's row shifted one column, giving it Panzer 35(t)s it never had; that is an error on that page.

| Division | Corps, army group | Pz I | Pz II | Pz III | Pz IV | 35(t) | 38(t) | Command | Total |
|---|---|---|---|---|---|---|---|---|---|
| 1st Panzer | XIX, A | 52 | 98 | 58 | 40 | | | 8 | 256 |
| 2nd Panzer | XIX, A | 45 | 115 | 58 | 32 | | | 16 | 266 |
| 10th Panzer | XIX, A | 44 | 113 | 58 | 32 | | | 18 | 265 |
| 6th Panzer | XLI, A | | 60 | | 31 | 118 | | 14 | 223 |
| 8th Panzer | XLI, A | | 58 | | 23 | | 116 | 15 | 212 |
| 5th Panzer | XV, A | 97 | 120 | 52 | 32 | | | 26 | 327 |
| 7th Panzer | XV, A | 34 | 68 | | 24 | | 91 | 8 | 225 |
| 3rd Panzer | XVI, B | 117 | 129 | 42 | 26 | | | 27 | 341 |
| 4th Panzer | XVI, B | 135 | 105 | 40 | 24 | | | 10 | 314 |
| 9th Panzer | XXVI, B | 30 | 54 | 41 | 16 | | | 12 | 153 |
| **Total** | | 554 | 920 | 349 | 280 | 118 | 207 | 154 | 2,582 |

**Panzer I and II were 1,474 of 2,428 gun tanks, 61 per cent** (computed). Only 629 tanks, the Panzer III and IV, carried a 37 mm or 75 mm gun on a German chassis; the 325 Czech-built tanks, all in 6th, 7th and 8th Panzer, carried 37 mm guns. A panzer division at Hannut had about 12,000–13,000 men, 330–340 tanks, 48–60 guns and about 56 armoured cars ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut)).

The French tank park, by the German article's table, was about 3,200: 900 Renault R 35, 770 Hotchkiss H 39, 450 AMR 35 and AMC 35, 300 SOMUA S 35, 278 Renault FT, 274 Char B1 bis, 145 Char D1 and D2 and 100 FCM 36 ([Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). Each light mechanised division (DLM) had 260 tanks and 44 Panhard 178 armoured cars; Prioux's two at Hannut listed 176 S 35 and 172 H 35, and most Hotchkiss carried the short 37 mm SA 18. The FCM 36 served only in the 4th and 7th Battalions, both behind Sedan ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut), [Armée française en 1940](https://fr.wikipedia.org/wiki/Arm%C3%A9e_fran%C3%A7aise_en_1940)). The British tanks at Arras were 58 Matilda I, armed with a machine gun only, and **16 Matilda II** ([Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940))). No sourced split of French tanks between the armoured divisions and the infantry-support battalions was obtained, nor a type breakdown of the BEF's 310.

### Per-phase force table

Historical figures are the ones cited above. **Every number in the "game units" and "mix" columns is a design inference**, at about one tank unit per 50 tanks, about one and a half infantry units per division and one artillery unit per about 500 guns, with Army Group C, the Maginot armies and the Italian front left off the map.

| Side and formation, 10 May | Historical strength | Game units (inference) | Suggested mix (inference) |
|---|---|---|---|
| Army Group B: 18th and 6th Armies | 29½ divisions; 808 tanks in 3rd, 4th and 9th Panzer | 65 | 16 tank (7 Pz I, 6 Pz II, 2 Pz III, 1 Pz IV), 40 infantry, 2 glider or paratroop, 5 artillery, 2 Flak 88 |
| Army Group A: 4th, 12th, 16th Armies, Panzergruppe Kleist | 45½ divisions; 1,774 tanks in 7 panzer divisions | 120 | 34 tank (6 Pz I, 12 Pz II, 5 Pz III, 4 Pz IV, 2 Pz 35(t), 4 Pz 38(t), 1 StuG III), 6 motorised infantry, 65 infantry, 9 artillery, 4 Flak 88, 2 assault engineers with boats |
| *Germany* | *75 divisions, about 2,580 tanks* | *185* | *31 of 49 tank units are Pz I and II* |
| French 7th, 1st, 9th, 2nd Armies and armoured reserve | about 40 divisions in the frame (a reading of the order of battle, not a sourced count); 3,254 tanks on the whole front | 120 | 44 tank (5 B1 bis, 6 S 35, 13 H 35/39, 14 R 35, 2 FCM 36, 2 D2, 2 FT), 4 AMR or Panhard, 55 infantry including North African, Moroccan and colonial, 3 fortress, 9 artillery, 5 anti-tank |
| BEF | 10 field divisions, 310 tanks | 30 | 20 infantry, 3 light tank, 1 Matilda I, 1 Matilda II, 4 artillery, 1 anti-tank |
| Belgian Army | 22 divisions, about 270 T-13 and T-15 | 45 | 35 infantry (2 Chasseurs Ardennais in the Ardennes), 4 T-13, 6 artillery |
| Dutch Army | 10 divisions | 15 | 13 infantry, 1 armoured car, 1 artillery |
| *Allies* | | *210* | |

| Chapter | Dates | German units | Allied units | Local fights (inference from cited strengths) |
|---|---|---|---|---|
| 1 | 10–12 May | 185 | 210 | Hannut: 13 German tank units against 10 French (6 S 35, 4 H 35) |
| 2 | 13–15 May | 185 | about 190 | Sedan: about 15 tank units, 4 infantry, 2 engineers and most of the aircraft against 6 infantry, 3 fortress, 3 artillery; 2 FCM 36 units counter-attack on 14 May. Dinant: 11 tank units. Monthermé: 8, held two days by 1 fortress unit |
| 3 | 16–20 May | about 175 | about 165 | 9th Army, 1st DCR and 102nd Fortress Division removed. 4th DCR: 3 tank units at Montcornet, losing half. Two weak British labour-division units destroyed 19–20 May |
| 4 | 21–26 May | about 170, tank units at three-quarters strength | about 140 | Arras: 1 Matilda I, 1 Matilda II, 2 infantry and 1 French S 35 unit against 4 tank, 5 infantry and a gun line with 1 Flak 88 |
| 5 | 26 May–4 June | about 150 round the pocket | about 80 falling to 0 | Belgians (about 30) removed 28 May; Lille (about 12) 31 May; about 25 British and 12 French units leave by sea or are captured; 6–8 destroyers and 10–15 small craft at any time |
| Epilogue | 5–25 June | 104–142 divisions | 64–66 divisions | Narration only |

Four cautions, all this report's own. First, the recommended frame stops at Antwerp, so the 15 Dutch units and the part of 18th Army that fought in Holland (roughly 20 of Army Group B's 65) belong in captions, not on the map; that brings the 10 May screen to about 360, with 18th Army entering from the north edge once Antwerp falls on 18/19 May. Second, the gliders at Eben-Emael were 363 men in four groups; two "glider" units are symbols, not a scaled force. Third, Belgian and Dutch infantry is over-represented if scaled by division count, since those divisions were smaller and poorly equipped, and the table already thins them. Fourth, the proportions that carry the lesson must survive any rebalancing: **Allied artillery outnumbers German about 2 to 1; Allied tank units outnumber German about 60 to 49 but are spread along the whole front, while 34 of the 49 German tank units start in the Ardennes; German aircraft outnumber Allied about 3 to 2.** The share of French tanks inside the frame is not sourced; the 44 units assume about two-thirds.

### Movements the keyframes must reproduce

The German side needs four arrows in Army Group A and two in Army Group B. **XIX Corps** goes Luxembourg–Bodange–Bouillon–Sedan (evening 12 May), across the Meuse on 13 May, to Bulson and over the Ardennes Canal on 14 May, to Montcornet, then Amiens and Abbeville on 20 May (90 km that day; Abbeville taken at 20:30, the coast west of Noyelles reached at 02:00 on 21 May), and from 22 May north to Boulogne (2nd Panzer), Calais and Gravelines ([Battle of Abbeville](https://en.wikipedia.org/wiki/Battle_of_Abbeville), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). **XLI Corps** is stuck at Monthermé from 13 to 15 May, then reaches Montcornet the same afternoon. **XV Corps** crosses at Houx and Dinant on 12–13 May, destroys 1st DCR at Flavion on 15 May, runs through Philippeville and Avesnes to Le Cateau in the night of 16/17 May (7th Panzer made 48 km in 24 hours on 15 May), reaches Arras on 20 May and is struck there on 21 May ([7th Panzer Division](https://en.wikipedia.org/wiki/7th_Panzer_Division_(Wehrmacht)), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). **XIV Motorised Corps** follows to line the Somme flank; that routing, and XLI Corps' route after Montcornet toward the Aa, are the researcher's reading, not sourced. In the north **XVI Corps** goes Maastricht–Hannut (12–13 May)–Gembloux (14–15 May), and the infantry of 6th and 18th Armies follows the Allied retreat to the Escaut, the Lys and the Dunkirk perimeter.

The Allied side needs three movements: the run forward to the Dyle and toward Breda (10–14 May; the British 3rd Division was at Louvain on the night of 11 May); the retreat by three night bounds to the Escaut (16–19 May); and the collapse into the Lille and Dunkirk pockets (22–31 May). Reserves arrive piecemeal and should be scripted as such: the two FCM 36 battalions reach Bulson ridge at 08:45 on 14 May, 17 hours after their first order; Flavigny's XXI Corps (3rd DCR, 3rd Motorised, nearly 300 tanks) does not attack as planned and fights at Stonne instead; 2nd DCR is overrun near Saint-Quentin on 16 May; 4th DCR attacks at Montcornet on 17 May and again on 19 May ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)).

Strength should wear along sourced points. Hannut gives the rule: about 160 German tanks were knocked out against 105 French, but only 49 German tanks were written off, because Germany held the field and repaired the rest, while every French tank left behind was lost ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)). **German tank units should recover after a won fight; Allied ones should not.** Kleist reported up to 50 per cent of his tanks out of action on 23 May, and Jentz counts 649 German tanks written off in May, a quarter of the starting force, so German armour should stand at about three-quarters by the halt and German infantry barely worn ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Jentz tables](https://chris-intel-corner.blogspot.com/2013/11/wwii-myths-german-tank-strength-in.html)). On the Allied side 61 divisions were gone by 4 June ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)).

### The equipment actually used, and what must not appear

The German tank arm of 1940 was mostly machine-gun and 20 mm light tanks. The Panzer I carried two machine guns and the Panzer II a 20 mm gun, and both were largely ineffective against Allied tanks; most Panzer IIs had not yet received their add-on armour. The **Panzer III carried the 37 mm gun** and the **Panzer IV the short 7.5 cm L/24**, in models Ausf. A to D, and it struggled against the S 35 and the Char B1. The Czech-built Panzer 35(t) (all 118 in 6th Panzer) and 38(t) (207, in 7th and 8th Panzer) equipped three of Army Group A's seven panzer divisions. The StuG III Ausf. A made its debut with only four batteries; 36 had been built ([Panzer III](https://en.wikipedia.org/wiki/Panzer_III), [Panzer IV](https://en.wikipedia.org/wiki/Panzer_IV), [Sturmgeschütz III](https://en.wikipedia.org/wiki/Sturmgesch%C3%BCtz_III), [Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut)). The novelties were methods: DFS 230 gliders and Ju 52 transports for the airborne assault, rubber boats and pontoon bridges at the Meuse, and the 88 mm Flak used against tanks at Arras after the 37 mm Pak 36 failed against the Matilda II ([Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940))).

On the Allied side the types that belong are the Char B1 bis, SOMUA S 35, Hotchkiss H 35 and H 39, Renault R 35, FCM 36, Char D2, Renault FT, AMR 35 and the Panhard 178 armoured car, with 25 mm and 47 mm anti-tank guns; the British Matilda I, Matilda II, cruiser tanks, Fairey Battle and Bristol Blenheim bombers and Hurricanes, with Spitfires over Dunkirk; Belgian T-13 and T-15 light vehicles; and, off the map, Dutch Landsverk armoured cars. In the air the French flew the LeO 451, Breguet 693 and Amiot 143 bombers and MS 406, Bloch 152 and D.520 fighters, of which only 36 D.520s had been delivered ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)).

**Three things must not appear because they did not exist in service:** a Panzer III with the 50 mm gun (the short L/42 came with later models and the long L/60 in spring 1942), a Panzer IV with the long 7.5 cm gun (March 1942), and a long-gunned StuG III (March 1942) ([Panzer III](https://en.wikipedia.org/wiki/Panzer_III), [Panzer IV](https://en.wikipedia.org/wiki/Panzer_IV), [Sturmgeschütz III](https://en.wikipedia.org/wiki/Sturmgesch%C3%BCtz_III)). The equally important rule is proportion: of every ten German tank units, six are Panzer I and II, about one and a half Panzer III, one Panzer IV and one and a half Czech tanks, with the 38(t) in Rommel's division and the 35(t) at Monthermé; one StuG unit at most; one Matilda II unit at most. The German advantage on screen should be radios, concentration and aircraft. This matters for the existing art too: a Red Alert tank sprite reused for a 1940 panzer should read as light.

### The Luftwaffe won Sedan and lost its promise at Dunkirk

German air strength is given as 3,578, 4,020 operational or 5,638 with transports and gliders; Luftflotte 2 with Army Group B had 1,771 front-line aircraft and Luftflotte 3 with Army Group A 1,756, and the force included about 900 Bf 109, 320 Ju 87 and 1,100 twin-engined bombers. The Allies had 1,562 French aircraft, 680 in RAF Fighter Command and about 392 in Bomber Command, with 456 RAF aircraft in France ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). At Sedan on 13 May about 1,470–1,500 aircraft were allotted and attacked from 08:00 to 16:00; the Luftwaffe lost six. The article's sortie counts contradict each other, so **no sortie number should be printed**; "hundreds of bombers and dive-bombers for eight hours" is safe. On 14 May the Allies struck back at the bridges: 71 RAF Battles and Blenheims flew the main raid and 40–44 were lost, 47 of 109 RAF bombers sent that day were shot down, and 167 Allied aircraft were lost in all; the Germans called it "the day of the fighter" ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940))).

Over Dunkirk the RAF flew over 3,500 sorties, mostly out of sight of the beaches, and lost 145 aircraft against 156 German by one count; others give 106 to about 100, or 177 to 132–240. The naval side was 861 vessels, of which 243 were sunk: 693 British, including a cruiser, 39 destroyers (6 sunk, 19 damaged), 36 minesweepers, 45 personnel ships and 311 small craft, and 168 Allied. The lost destroyers were Grafton, Grenade, Wakeful, Basilisk, Havant and Keith, and the French Bourrasque, Siroco and Le Foudroyant. The little ships arrived from 28 May and numbered nearly 400 by 31 May ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation)). In proportion, about ten German aircraft to six Allied at the start, one doomed Allied bomber raid on 14 May, and RAF fighters contesting the last chapter is right; ships matter only in chapter 5, and there the mole is the main embarkation point.

## Fifty-six dated events fall into five chapters

Germany's first plan, of October 1939, was a frontal push through central Belgium to the Somme. Manstein drew up an alternative at Koblenz that month; a German aircraft carrying parts of the plan crashed at Mechelen in Belgium on 10 January 1940; Manstein presented his idea to Hitler on 17 February; and on 24 February Halder issued the final version: Army Group A through the Ardennes, across the Meuse between Namur and Sedan and on toward Amiens, with Army Group B in the north drawing the Allies into Belgium ([Manstein plan](https://en.wikipedia.org/wiki/Manstein_plan)). The Allies planned exactly that move: the Dyle plan, with a Breda variant that sent the French Seventh Army, the best of the reserve, to the Dutch border, while second-line divisions held the Ardennes front. **The plan's name in 1940 was Fall Gelb, Case Yellow; "sickle cut" is Churchill's later phrase, taken up in German memoirs.** For a one-line statement of aims: Germany wanted to knock France out quickly and avoid the trenches of 1914–18; the Allies meant to stop the attack in Belgium and win a long war (the second half is a summary of their plans, not a sourced statement of aims).

The five-chapter split is this report's proposal; the sources divide the campaign only into Fall Gelb and Fall Rot. Day numbers count from **day 0 = 10 May 1940**. The two sides' clocks differed (one Arras time is marked "German time"), and the size of the difference was not found, so every hour below is by its source's clock and should carry "about" in a caption.

| Chapter | Dates (days) | What happens |
|---|---|---|
| 1. Case Yellow: into the trap | 10–12 May (0–2) | Germany invades the Netherlands, Belgium and Luxembourg. Gliders land on Eben-Emael. The French and British move north to the Dyle as planned. Seven panzer divisions crawl through the Ardennes. French and German tanks fight at Hannut. By the evening of 12 May the Germans are on the Meuse |
| 2. The Meuse | 13–15 May (3–5) | The Germans cross at Houx and Dinant, Monthermé and Sedan. A rumour of tanks empties the Bulson ridge. Allied bombers fail to break the bridges. The Dutch surrender. At Gembloux the French stop the panzers. On 15 May the Ninth Army breaks |
| 3. Race to the sea | 16–20 May (6–10) | The panzers drive west with open flanks while their own command tries to slow them. The Allies in Belgium retreat river by river. De Gaulle attacks at Montcornet. Weygand replaces Gamelin. On 20 May German tanks reach the Channel |
| 4. The pocket | 21–26 May (11–16) | The British counter-attack at Arras. Guderian turns on Boulogne and Calais. Rundstedt, then Hitler, stop the tanks on the Canal Line. The Belgians are attacked on the Lys. Britain decides to bring its army home |
| 5. Dunkirk | 26 May evening–4 June (16–25) | Nine days of evacuation: 338,226 men landed in England. Belgium surrenders. French troops at Lille and on the perimeter hold the Germans back and are captured |
| Epilogue | 5–25 June (26–46) | Fall Rot: the Somme and Aisne, Paris on 14 June, the armistice signed on 22 June and in force on 25 June |

A workable alternative merges chapters 1 and 2 and splits chapter 5 at the Belgian surrender on 28 May.

| # | Ch. | Date (day) | Event | Source |
|---|---|---|---|---|
| 1 | 1 | 9 May (−1), 21:00 | Code word "Danzig": Fall Gelb starts. Luxembourg is occupied almost unopposed | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 2 | 1 | 10 May (0), 00:10 and 01:30 | Alarm in Brussels, then full Belgian alert; first air raids on Belgian airfields about 04:00 | [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 3 | 1 | 10 May, 05:15–05:28 | Gliders land on Fort Eben-Emael and at the Albert Canal bridges; Veldwezelt and Vroenhoven are taken intact, Canne is blown | [Battle of Fort Eben-Emael](https://en.wikipedia.org/wiki/Battle_of_Fort_Eben-Emael) |
| 4 | 1 | 10 May, morning | German airborne troops land at The Hague and on the road to Rotterdam (off the map) | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 5 | 1 | 10 May | The French 1st Army Group and the BEF move into Belgium under the Dyle plan; the Seventh Army heads for Breda, then falls back to cover Antwerp | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 6 | 1 | 10 May | Belgian Chasseurs Ardennais hold 1st Panzer at Bodange for about eight hours | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 7 | 1 | 10–12 May (0–2) | Panzergruppe Kleist crosses the Ardennes; French light cavalry delays it, then withdraws behind the Meuse. Semois crossed at Mouzaive (night 11/12) and Bouillon (12 May) | [Percée de Sedan](https://fr.wikipedia.org/wiki/Percée_de_Sedan) |
| 8 | 1 | 11 May (1), 12:30 | Eben-Emael surrenders. British 3rd Division reaches the Dyle at Louvain that night | [Battle of Fort Eben-Emael](https://en.wikipedia.org/wiki/Battle_of_Fort_Eben-Emael), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 9 | 1 | 12 May (2) | Hannut opens: Hoepner's 3rd and 4th Panzer against Prioux's 2nd and 3rd DLM, at Crehen and Thisnes. Poor visibility that evening | [Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut) |
| 10 | 1 | 12 May, 07:00; 14:45; about 16:00 | The French blow the Monthermé bridge; Belgian engineers blow the Houx rail bridge and the Dinant bridge | [Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé), [Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940)) |
| 11 | 1 | 12 May, evening | Sedan north of the river is taken without resistance; Guderian is on the Meuse 57 hours after the start | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug) |
| 12 | 1 | 12–13 May | A traffic jam about 250 km long forms on one Ardennes route (dated 13 May in the source) | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 13 | 2 | 12 May evening to night 12/13 | First German crossing of the Meuse, on foot over the weir and lock at Houx; French guns fire on it at 22:30 | [Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940)) |
| 14 | 2 | 13 May (3), from 03:30 | 7th Panzer's riflemen cross toward Bouvignes; houses in Leffe are burned for smoke; Haut-le-Wastia falls about midday | [Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940)) |
| 15 | 2 | 13 May | Hannut, second day: about 560 German tanks on a 12 km front at Merdorp, Orp and Jandrain; the French cavalry falls back, having bought time for Gembloux | [Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut) |
| 16 | 2 | 13 May, 08:00–16:00 | Eight hours of air attack on the Sedan defences: 56 French casualties, no bunker destroyed by a direct hit, telephone lines cut, morale broken | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 17 | 2 | 13 May, about 15:00 | 6th Panzer crosses at Monthermé in rubber boats and takes the peninsula by 19:00, then is held | [Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé) |
| 18 | 2 | 13 May, from about 16:00 | Sedan: 1st Panzer and Großdeutschland cross at Gaulier (Hill 247 by 20:00, last bunker 22:40); 10th Panzer at Wadelincourt (81 of 96 boats lost); 2nd Panzer at Donchery (ferrying from 22:20) | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 19 | 2 | 13 May, about 19:00 | "Panic of Bulson": a false report of tanks makes troops of the 55th Division abandon their positions | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 20 | 2 | 14 May (4), 01:00; 07:20; 08:45 | Pontoon bridge ready at Gaulier; first tanks cross; they reach Bulson ridge just before the French counter-attack by two FCM 36 battalions, which is beaten | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 21 | 2 | 14 May, 11:45 | Rundstedt confirms Kleist's order limiting the bridgehead to 8 km; Guderian ignores it and turns west over the Ardennes Canal at Malmy and Omicourt | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Percée de Sedan](https://fr.wikipedia.org/wiki/Percée_de_Sedan) |
| 22 | 2 | 14 May, afternoon | Allied bombers attack the Sedan bridges: 40–44 of 71 RAF bombers in the main raid are lost | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 23 | 2 | 14 May | Rotterdam is bombed; the Dutch army surrenders that evening (off the map) | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 24 | 2 | 14–15 May (4–5) | Gembloux: the French First Army, with the 1st Moroccan Division at Ernage, repulses 3rd and 4th Panzer along the railway; the attack is stood down on 16 May | [Battle of Gembloux (1940)](https://en.wikipedia.org/wiki/Battle_of_Gembloux_(1940)) |
| 25 | 2 | 15 May (5) | Tanks cross at Monthermé at dawn, destroy the 102nd Fortress Division and reach Montcornet that afternoon. 1st DCR is beaten at Flavion. The Ninth Army collapses | [Bataille de Monthermé](https://fr.wikipedia.org/wiki/Bataille_de_Monthermé), [Bataille de Dinant (1940)](https://fr.wikipedia.org/wiki/Bataille_de_Dinant_(1940)) |
| 26 | 3 | 15–17 May (5–7) | Stonne changes hands 17 times, from 08:00 on 15 May to about 17:45 on 17 May, when it stays German | [Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)) |
| 27 | 3 | 16 May (6) | Churchill in Paris asks where the strategic reserve is; Gamelin answers "Aucune". 2nd DCR is overrun near Saint-Quentin | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 28 | 3 | 16–19 May (6–9) | The Allies leave the Dyle in three night stages: the Senne, the Dendre, the Escaut | [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 29 | 3 | night 16/17 May | Rommel drives through Avesnes to Le Cateau | [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug) |
| 30 | 3 | 17 May (7), 04:14 to about 18:00 | De Gaulle's 4th DCR attacks at Montcornet, is hit by 88 mm guns and Stukas and withdraws. Germans enter Brussels | [Battle of Montcornet](https://en.wikipedia.org/wiki/Battle_of_Montcornet), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 31 | 3 | 18/19 May | Antwerp falls. Namur's forts fall one by one between 18 and 23 May | [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 32 | 3 | 19 May (9) | La Ferté falls with all 107 of its crew dead. De Gaulle attacks again. Weygand replaces Gamelin. Guderian breaks through the British 12th and 23rd Divisions | [Maginot Line](https://en.wikipedia.org/wiki/Maginot_Line), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 33 | 3 | 20 May (10), 20:30; 02:00 on 21 May | 2nd Panzer takes Abbeville after 90 km in a day; a battalion reaches the coast west of Noyelles. The northern armies are cut off | [Battle of Abbeville](https://en.wikipedia.org/wiki/Battle_of_Abbeville) |
| 34 | 4 | 21 May (11), about 14:00 to dusk | Arras: 74 British tanks and about 2,000 infantry in two columns, with French 3rd DLM, strike 7th Panzer and SS-Totenkopf, gain up to 16 km and are stopped by gun lines at Hill 111 and between Mercatel and Tilloy | [Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940)) |
| 35 | 4 | 21 May | Weygand flies into the pocket and meets Billotte and King Leopold | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 36 | 4 | 22 May (12) | Guderian turns north: 2nd Panzer on Boulogne, 1st on Calais, 10th toward Dunkirk. A small French attack toward Cambrai | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 37 | 4 | 23 May (13) | Gort orders the withdrawal from Arras in the early hours. Billotte is fatally injured. Germans cross the Canal Line south of St Omer. Ghent falls | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Ellis, ch. IX](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-9.html) |
| 38 | 4 | 23 May, about 18:00 | Army Group A orders the Hoth and Kleist groups to halt next day | [Ellis, ch. IX](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-9.html) |
| 39 | 4 | 24 May (14), about 11:30–12:45 | Hitler visits Rundstedt at Charleville and endorses the halt on the line Lens–Béthune–Aire–St Omer–Gravelines. Spearheads are about 15 km from Dunkirk. Directive No. 13 gives the Luftwaffe the job of preventing escape | [Ellis, ch. IX](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-9.html), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 40 | 4 | 24 May, afternoon | Battle of the Lys: the Germans attack on a 13-mile front between Wervik and Courtrai and cross at night | [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 41 | 4 | 25 May (15), 08:30 and 13:00 | Boulogne surrenders (Haute Ville, then the Gare Maritime); 4,286 men had been taken off by sea. London decides on evacuation | [Battle of Boulogne (1940)](https://en.wikipedia.org/wiki/Battle_of_Boulogne_(1940)), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 42 | 4 | 26 May (16), 16:00–16:45 | Calais falls to 10th Panzer after a four-day siege; the Belgians are forced off the Lys | [Siege of Calais (1940)](https://en.wikipedia.org/wiki/Siege_of_Calais_(1940)), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium) |
| 43 | 5 | 26 May, 15:30 and just before 19:00 | Hitler lifts the halt order; Operation Dynamo is ordered | [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation) |
| 44 | 5 | 27 May (17) | The panzers move again: 1st Panzer attacks Gravelines and two panzer divisions cross the La Bassée Canal. Dunkirk is bombed and its oil tanks burn. 7,669 men landed in England. SS-Totenkopf troops murder 97 prisoners at Le Paradis | [Siege of Lille (1940)](https://en.wikipedia.org/wiki/Siege_of_Lille_(1940)), [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 45 | 5 | 26–28 May | Brooke's II Corps holds the Ypres–Comines canal on the eastern flank | [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 46 | 5 | 28 May (18), 04:00 | Belgian cease-fire; a gap opens from Ypres to Dixmude. 17,804 landed. Weather unsuitable for dive-bombing | [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium), [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation) |
| 47 | 5 | 28–31 May (18–21) | Lille: the cut-off French IV and V Corps hold seven German divisions and surrender at midnight on 31 May | [Siege of Lille (1940)](https://en.wikipedia.org/wiki/Siege_of_Lille_(1940)) |
| 48 | 5 | 29 May (19) | 47,310 landed. Destroyers Grafton, Wakeful and Grenade lost. The Cassel garrison withdraws that night, surrounded. Germans reach Furnes and Nieuport | [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Ellis, ch. XIV](https://www.ibiblio.org/hyperwar/UN/UK/UK-NWE-Flanders/UK-NWE-Flanders-14.html) |
| 49 | 5 | 30 May (20) | 53,823 landed, for the only time more from the beaches than the harbour. Bad weather grounds the Luftwaffe | [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 50 | 5 | 31 May (21) | Peak day: 68,014 landed. Germans breach the perimeter at Bulskamp and are stopped by boggy ground | [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 51 | 5 | 1 June (22) | Clear sky: air attacks sink Keith, Basilisk, Havant and Le Foudroyant. 64,429 landed | [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation) |
| 52 | 5 | 2 June (23), before midnight | Signal "BEF evacuated"; the last 4,000 British rearguard leave in the night. French troops hold the shrinking perimeter | [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk), [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation) |
| 53 | 5 | 3 June (24) | Germans about 3 km from the town. The navy goes back that night for the French | [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk) |
| 54 | 5 | 4 June (25), 10:20 | Swastika raised over the docks. The French rearguard is captured, the last of the 12th Motorised Division on the beach at Malo-les-Bains. Total landed: 338,226 | [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk), [Bataille de Dunkerque](https://fr.wikipedia.org/wiki/Bataille_de_Dunkerque) |
| 55 | E | 5–14 June (26–35) | Fall Rot opens on the Somme (5 June) and the Aisne (9 June). Paris is declared open and Italy declares war (10 June). The 51st (Highland) Division surrenders at Saint-Valery-en-Caux (12 June). Germans enter Paris (14 June) | [Fall Rot](https://en.wikipedia.org/wiki/Fall_Rot), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France) |
| 56 | E | 16–25 June (37–46) | Pétain replaces Reynaud (16 June) and asks for an armistice (17 June); Guderian reaches the Swiss border; de Gaulle's appeal from London (18 June). Armistice signed at Compiègne in the railway carriage of 1918 at 18:36 on 22 June; cease-fire at 00:35 on 25 June | [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Fall Rot](https://en.wikipedia.org/wiki/Fall_Rot) |

Daily landings in England (beaches / harbour / total), the counter chapter 5 should show ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation)):

| Date | Beaches | Harbour | Total |
|---|---|---|---|
| 27 May | 0 | 7,669 | 7,669 |
| 28 May | 5,930 | 11,874 | 17,804 |
| 29 May | 13,752 | 33,558 | 47,310 |
| 30 May | 29,512 | 24,311 | 53,823 |
| 31 May | 22,942 | 45,072 | 68,014 |
| 1 June | 17,348 | 47,081 | 64,429 |
| 2 June | 6,695 | 19,561 | 26,256 |
| 3 June | 1,870 | 24,876 | 26,746 |
| 4 June | 622 | 25,553 | 26,175 |
| Total | 98,671 | 239,555 | 338,226 |

Several day-level points carry unresolved conflicts. **Who crossed first at Houx** is one: web pages credit Rommel's 7th Panzer, other accounts credit motorcyclists of 5th Panzer, and the French article read does not settle it, so the safe caption is "German troops cross the Meuse at Houx by an old weir". **The halt order's hours** are another: issued about 18:00 on 23 May by Army Group A and confirmed by Hitler on 24 May (Ellis), or issued at 12:45 on 24 May (German Wikipedia); lifted at 15:30 on 26 May with most units needing 16 more hours (English Wikipedia), "two days and eight hours" later (German), or on the morning of 27 May (French). Scripting the tanks as frozen from the evening of 23 May to the morning of 27 May satisfies all of them. Hitler's earlier nervousness produced a halt at Montcornet dated 15 May in one article and 17 May, lifted at 18:00 on 18 May, in another. **Who reached the sea** is given as 2nd Panzer by the English articles, citing a named book, and as 6th Panzer by one German sentence; 2nd Panzer fits the Abbeville account and should be used. Boulogne is "captured by 24 May" in one article against the surrender hours of 25 May in its own. Dynamo "began" on 26 May, but the daily table starts on 27 May, and the "28,000 on the first day" of one article were men taken off before it; use the table. The Lille surrender is 34,600 men and 350 officers in its own article and 35,000, 40,000 or about 50,000 elsewhere. The wider Stonne fighting ran on to 25 May by the French account ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug), [Bataille de Dunkerque](https://fr.wikipedia.org/wiki/Bataille_de_Dunkerque), [Siege of Lille (1940)](https://en.wikipedia.org/wiki/Siege_of_Lille_(1940)), [Bataille de Stonne](https://fr.wikipedia.org/wiki/Bataille_de_Stonne)).

The events offer ready script hooks: gliders on a fort roof (3); a 250 km traffic jam in a forest (12); a silent night crossing by a weir (13); an eight-hour air attack that does little physical damage and causes a panic (16, 19); a bridge the bombers cannot hit (22); a hilltop village changing colour 17 times (26); an order to stop that is ignored (21); a counter-attack that gains ground and runs into a gun line (34); panzers frozen on a canal for three days (38–43); a daily counter of men landed (44–54); a perimeter that shrinks while French units hold it (50–54); a flag over the docks; and a railway carriage in a forest clearing.

## Germany lost a quarter of its tanks and most of its men after Dunkirk

For the whole campaign Germany lost **27,074 killed, 111,034 wounded and 18,384 missing**, about 156,500, by the 1940 returns that Frieser and others use; a German recount of 1944 raised army dead to 46,059, which with Luftwaffe and navy losses makes about 49,000 dead ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)). **Fifty-seven per cent of German casualties fell in Fall Rot**, after Dunkirk ([Fall Rot](https://en.wikipedia.org/wiki/Fall_Rot)). France lost between 55,000 and 85,000 soldiers killed (58,829 combat deaths officially, 85,310 by an older count), 120,000–200,000 wounded and 1.5–1.9 million prisoners, of whom about 940,000 were still held in 1945. Britain lost 66,426 men (11,014 dead, 14,074 wounded, 41,338 missing or captured), Belgium 6,093 killed, 15,850 wounded and about 200,000 captured, the Netherlands 2,332 killed ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)).

| | Germany | France | Britain | Belgium |
|---|---|---|---|---|
| Killed | 27,074 (1940 returns) to about 49,000 (1944 recount) | 55,000–85,000; 58,829 official | 11,014 (or 3,500–5,000 by another count) | 6,093 |
| Wounded | 111,034 | 120,000–200,000 | 14,074–16,815 | 15,850 |
| Missing or captured | 18,384 missing | 1,540,000–1,900,000 prisoners | 41,338–47,959 | about 200,000 |
| Tanks | 714–839 written off of about 2,440–2,580 | 1,749 of 4,071 (Zaloga) | 689, almost all sent | not found |
| Aircraft | 1,236–1,428 destroyed, 323–488 damaged | 1,274 (or 800) | 931–1,020 | 112 |

The tank columns teach the most. German write-offs were 714 by the German article, 795–822 by Healy and Zaloga and 839 with command tanks by Jentz, who splits them **649 in May and 190 in June** and by type as 182 Panzer I, 240 Panzer II, 135 Panzer III, 97 Panzer IV, 62 Panzer 35(t), 54 Panzer 38(t) and 69 command tanks ([Jentz tables](https://chris-intel-corner.blogspot.com/2013/11/wwii-myths-german-tank-strength-in.html), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). Set beside the 57 per cent of men lost in June, that means **Fall Gelb was costly in machines and cheap in men, Fall Rot the reverse**, so a game that ends on 4 June should show German armour worn by about a quarter and German casualties well under 70,000; no source gives the exact Fall Gelb figure. French tank losses, 1,749 of 4,071 by Zaloga (1,669 to gunfire, 45 to mines, 35 to aircraft), are a loss rate of about 43 per cent against Germany's 34 per cent: close enough that the lesson should not show French tanks as helpless.

Local figures give the script its scale. Sedan cost XIX Corps 5,067 killed and wounded on 12–17 May and the French 5,000 or more. Stonne cost about 6,000 German and 3,000 French by the French account. At Montcornet and Crécy 4th DCR lost 80 of 155 vehicles. At Arras the British lost about 60 of 88 tanks, with both tank battalion commanders killed, and 7th Panzer lost 378 killed and wounded and 173 missing by its war diary, or 89, 116 and 173 by Rommel's diary; Rommel reported being attacked by "five divisions". At Dunkirk about 1,000 British and 16,000–18,000 French were killed during the evacuation, 35,000–40,000 French were captured at the end, and the BEF left behind about 64,000 vehicles and 2,472 guns ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940)), [Bataille de Stonne](https://fr.wikipedia.org/wiki/Bataille_de_Stonne), [Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940)), [Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk)). Of the 338,226 landed, about 198,000–199,000 were British and about 123,000–140,000 French, Polish and Belgian by the various counts; 112,000 of the French were sent straight back to France to fight on. The record also holds crimes that belong beside the speed: 97 prisoners murdered at Le Paradis on 27 May, and at least 3,000 captured Senegalese Tirailleurs killed during the campaign ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)).

A safe sentence for students is that in six weeks Germany lost about 27,000 to 49,000 dead and France 55,000 to 85,000, and almost two million French soldiers became prisoners. On significance the sources support this: France signed an armistice on 22 June in the same railway carriage in which Germany had signed in 1918; Churchill called Dunkirk a "miracle of deliverance" and warned against treating it as a victory; and the historian Ernest May, as cited, calls the German win a triumph of "methodical opportunism" helped by "outrageous good luck" against an Allied intelligence performance he calls "abysmal" ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation), [Battle of France](https://en.wikipedia.org/wiki/Battle_of_France)). Suggested wording for a 15-year-old, this report's own: "In May 1940 Germany attacked France through the Ardennes hills, where the French thought tanks would be slow. In ten days German tanks reached the sea and cut the Allied armies in two. Ships rescued more than 338,000 soldiers from Dunkirk, but they left their tanks and guns behind. France signed an armistice on 22 June. Britain kept fighting, so the war was not over."

## The familiar story fails on tanks, Stukas, the halt and the little ships

Most of what is popularly known about 1940 is a simplification that the sources contradict. The table sets each familiar statement against what was found and gives wording the lesson can use.

| Familiar statement | What the sources support | Wording to use |
|---|---|---|
| "Germany had more and better tanks" | 2,439–2,445 German tanks against 3,254–4,071 French alone; 61% of German gun tanks were Panzer I and II; the B1 bis and S 35 were better armed and armoured. French weaknesses were radios, small crews, fuel supply, no anti-aircraft cover and dispersal ([Battle of France](https://en.wikipedia.org/wiki/Battle_of_France), [Bataille de France](https://fr.wikipedia.org/wiki/Bataille_de_France)) | "The French and British did not have fewer or worse tanks. They were in the wrong place and reacted too slowly" |
| "French tanks always lost" | Frieser, as cited, says French armour "definitely emerged victorious" on Hannut's first day; at Gembloux the First Army stopped two panzer divisions ([Battle of Hannut](https://en.wikipedia.org/wiki/Battle_of_Hannut)) | Let the French win tank fights at Hannut and hold Gembloux, then lose them by retreating |
| "Blitzkrieg was a planned doctrine" | Doughty and Frieser reject a Blitzkrieg doctrine; Tooze calls the plan a "risky improvisation"; the German command tried to stop its own panzers on 14 May and again later ([Manstein plan](https://en.wikipedia.org/wiki/Manstein_plan)) | "A gamble that worked", with the stop orders shown |
| "The Sickle Cut plan" / "Manstein's plan" | The 1940 name was Fall Gelb; authorship is disputed among Manstein, Hitler and Halder ([Manstein plan](https://en.wikipedia.org/wiki/Manstein_plan)) | "Case Yellow"; "a plan several generals shaped" |
| "The Stukas smashed the Sedan defences" | 56 French casualties and no bunker destroyed by a direct hit; the effect was on nerves and telephone lines ([Battle of Sedan (1940)](https://en.wikipedia.org/wiki/Battle_of_Sedan_(1940))) | Bombing that suppresses and frightens, not one that destroys |
| "The Germans went round the Maginot Line" | Loosely true: the blow fell at Sedan, where the strong works ended, on 103 pillboxes and two reserve divisions; the forts were attacked only in mid-June. No source read states it directly | "The Germans attacked where the big forts stopped" |
| "The Ardennes were thought impassable" | Allied generals thought them "impenetrable to massed vehicular traffic" and expected "at least 15 days"; the French allowed 60 hours to the Meuse and the Germans took 57 ([Ardennes](https://en.wikipedia.org/wiki/Ardennes), [Westfeldzug](https://de.wikipedia.org/wiki/Westfeldzug)) | "The French expected the forest to slow tanks far more than it did" |
| "Hitler let the British escape as a peace gesture" | Few historians credit it. The order came first from Rundstedt; Directive No. 13 of the same day demanded the destruction of the trapped forces. Reasons given: marshy ground, worn tanks (up to 50% out of action), open flanks, Göring's promise; Frieser stresses Hitler asserting his authority ([Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk), [Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation)) | "Hitler agreed with his generals to stop the tanks for three days. Historians still argue why" |
| "Arras caused the halt order" | Disputed. Kleist and Kluge took fright and Frieser judges the pause decisive, though the Arras article reports him as saying the Arras delay itself cost little; Ellis holds that Arras eased pressure ([Battle of Arras (1940)](https://en.wikipedia.org/wiki/Battle_of_Arras_(1940))) | "The attack failed but worried the German generals" |
| "The little ships rescued the army" | 239,555 of 338,226 left from the harbour, most on destroyers and large ships; small craft mainly ferried from beach to ship, and many were crewed by the navy ([Dunkirk evacuation](https://en.wikipedia.org/wiki/Dunkirk_evacuation)) | "Seven men in ten left from the harbour wall; small boats carried the rest out to the ships" |
| "The RAF was absent" | Over 3,500 sorties, mostly out of sight of the beaches | Show fighters inland of the perimeter |
| "Dunkirk was a British affair" | About 123,000–140,000 of those lifted were French, Polish and Belgian; French troops held the perimeter and Lille to the end ([Battle of Dunkirk](https://en.wikipedia.org/wiki/Battle_of_Dunkirk)) | Keep French units on the perimeter until 4 June |
| "The French did not fight" | 55,000–85,000 French soldiers killed in six weeks; German losses were higher in June than in May ([Fall Rot](https://en.wikipedia.org/wiki/Fall_Rot)) | "Tens of thousands of French soldiers died fighting, and Germany lost more men in June than in May" |
| "Belgium betrayed the Allies" | The Belgian army fought on the Lys from 24 May and its cease-fire took effect at 04:00 on 28 May ([Battle of Belgium](https://en.wikipedia.org/wiki/Battle_of_Belgium)) | State the dates; do not judge |

Two further points of balance. Prioux, as cited, thought a counter-offensive could still have worked until 19 May, so the game should let the Allied player try one; history's Weygand plan to cut the corridor from both sides never happened. And the size of the halt order's effect is itself open: Frieser's view that Dunkirk would have fallen to 10th Panzer without the halts is second-hand here and is one historian's judgement.

## What remains unknown, and what is only a lead

The largest gap is the map. **No traced front line exists in these notes for any date**; every line above is a list of anchor places joined by inference, and the southern wall of the corridor between Péronne and Rethel (Crozat Canal, Oise, Ailette, Aisne) is sourced only as names. No period map was consulted. Coordinates are modern village centres and rest on one gazetteer; none was looked up for Raches, Denain, Saint-Amand, Bourghelles, Halluin, Robecq, Hinges, St Momelin or the villages of the Dunkirk flank guard, nor for the features listed earlier at Sedan, Calais, Boulogne and Dunkirk, including the East Mole and the armistice clearing. River and canal courses, forest outlines (the Ardennes edge, Mormal, Nieppe, Mont-Dieu, Compiègne), ridge heights, the trace of the Belgian KW line, the four Ardennes march routes, the roads and railways generally, and every airfield on both sides are blanks. Whether and where the ground round Dunkirk was flooded is not settled. **No width, depth or current of the Meuse was found**; the often-quoted 60 m at Sedan has no source here.

The second gap is strength. No per-army manpower was found for either side; no split of French tanks between armoured divisions, cavalry and infantry battalions; no type table for the BEF's tanks or for Allied aircraft; no German artillery by calibre or count of 88 mm guns with the field army; no weekly German tank returns apart from Kleist's "up to 50 per cent"; and nothing on the French forces that formed the Somme–Aisne front between 20 May and 4 June beyond the Abbeville attackers. The count of about 40 French divisions inside the frame and the two-thirds share of French tanks are readings of an unreliable order-of-battle page. No losses are split at 4 June for either side. French civilian dead (a figure of 21,000 has no visible source) and the number of refugees (one infobox says 10,000,000 displaced across all countries) are soft.

The third is timing. Not found in any page read: the hour Group Granite landed on the fort; Rommel's own crossing hours at Dinant; the routes of 6th and 8th Panzer after Montcornet; the dates the infantry armies lined the corridor; when XVI Corps moved south; the arrival dates of the French armoured divisions; the landing date and strength of the British 1st Armoured Division; the fall dates of Gravelines, Bergues and Cassel; where the La Bassée Canal was crossed on 27 May; when the panzer divisions left the Dunkirk fighting; and the line reached at the armistice. Operation Tiger against the Maginot Line is dated 14 June in some articles and 15 June in others, and the cease-fire 00:35 or 01:35, probably French against German time. **Weather for 10–27 May, sunrise, moon and tide are all unsourced.**

Finally, the researchers recorded points from memory of the standard literature with no checked source. They are leads to verify, not facts to show students. Dates and events: Saint-Quentin reached about 18 May; de Gaulle's second attack at Crécy-sur-Serre; the Weygand meeting at Ypres; Guderian's brief removal from command on 17 May; the Wormhoudt massacre on 28 May by Leibstandarte troops and the Vinkt massacre of Belgian civilians on 27 May; Reynaud's "we are beaten" on 15 May and his charge against Belgium; Churchill's speeches. Forces: most BEF tanks being Light Tank Mk VI; the 1st Armoured Division fighting only south of the Somme; Spitfires flying only from England; a StuG battery with Großdeutschland at Sedan; each armoured division having 68 B1 bis and 90 H 39 by establishment. Scenery: the Sedan castle, the Arras squares and belfry, Amiens cathedral and the Lille citadel as landmarks; the Béthune–Lens–Douai–Lille coal and factory belt; the calm sea as "unusual". And a list of later equipment that is well established but was not sourced in this research and should be confirmed before the rule is written down: Tiger, Panther, T-34, Sherman, Churchill, Crusader and Valentine tanks, the 6-pounder, the 5 cm Pak 38 and 7.5 cm Pak 40, the MG 42, Panzerfaust, Nebelwerfer, the Fw 190 and Bf 109 F or G (1940 was flown by the Bf 109 E), half-tracks in large numbers, and Marder tank destroyers, whose 1940 counterpart was the Panzerjäger I.

All of this rests on encyclopaedia articles read through a summarising tool that cut long pages, on one blog's copy of Jentz and on two chapters of Ellis. Before any hour goes into a caption it should be checked against Ellis, who is online, or Frieser.

## Conclusion

France 1940 teaches through placing, not through weapons, and the game can make that visible with the unit list alone. A map on which the Allied side has more tanks, twice the guns and the two best vehicles, wins at Hannut and Gembloux, and still loses in ten days because 34 light-tank units came out of a forest nobody watched says more than any caption about Blitzkrieg. The same honesty reverses the Dunkirk picture: the screen should show grey destroyers at a breakwater, French infantry on the canals and panzers standing idle on the Aa, with the small boats as a detail.

For the build, this battle asks more of the engine than Kursk and less of the map. The frame fits at 2 km per cell inside sizes already made, but four mechanics are new: an airborne arrival on a point target, a boat crossing that becomes a bridge, a dated no-go line for one unit class, and exit by sea with a running count. Three armies share one side and should be told apart, since the Belgian surrender on 28 May and the French rearguard are part of the lesson. The research is strong on dates, tank types and the Dunkirk numbers and weak where a map maker needs it, on traced lines, rivers, roads and weather; one sitting with the map volume of Ellis or the West Point atlas should come before any front line is drawn, and the Dutch campaign, deliberately left off this map, would need its own research if it is ever wanted.
