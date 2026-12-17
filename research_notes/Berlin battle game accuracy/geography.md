# Geography of the Battle of Berlin (16 April to 2 May 1945)

Method note for the report writer. Coordinates are modern positions read from the Wikipedia article of each place (English = "en", German = "de") through the Wikipedia coordinates API, or from OpenStreetMap Nominatim ("osm"). **East and north offsets are calculated by me, not sourced**: reference point the Reichstag at 52.5186 N, 13.3762 E ([Reichstag building](https://en.wikipedia.org/wiki/Reichstag_building)); north km = Δlat × 111.2; east km = Δlon × 111.32 × cos(mean latitude). West and south are negative. Town coordinates are often rounded to the arc-minute (about 1 km of error); Berlin district coordinates are district centres, not the 1945 fighting points. Article URLs follow the pattern `https://en.wikipedia.org/wiki/<name>` or `https://de.wikipedia.org/wiki/<name>` with the name shown in the table.

Names are given as in 1945. Modern differences: Küstrin = Kostrzyn nad Odrą (Poland; the west-bank suburb Küstrin-Kietz is still German); Stettin = Szczecin; Zehden = Cedynia; Göritz (Oder) = Górzyca; Triebel = Trzebiel; Muskau = Bad Muskau; Belzig = Bad Belzig; Fürstenberg (Oder) = part of Eisenhüttenstadt; Königsplatz = Platz der Republik; Belle-Alliance-Platz = Mehringplatz; Prinz-Albrecht-Strasse = Niederkirchnerstrasse; Lehrter Bahnhof = site of Berlin Hauptbahnhof; Stettiner Bahnhof = Nordbahnhof; Schlesischer Bahnhof = Ostbahnhof; Reichssportfeld = Olympiagelände; Hohenzollernkanal = Berlin-Spandauer Schifffahrtskanal; Reichsstrasse 1 = B1; Reichsautobahn Berlin–Dresden = A13; Charlottenburger Chaussee = Strasse des 17. Juni; Neisse = Lausitzer Neisse / Nysa Łużycka (the border river today).

## 1. Latitude, longitude and offsets from the Reichstag of every place that mattered

### Takeaway
Every requested place has a usable coordinate. The whole operation spans about 230 km east–west (Elbe at Tangermünde to the Neisse at Görlitz) and 250 km north–south (Stettin to Bautzen), but everything decisive for Berlin itself lies within 100 km west, 92 km east, 40 km north and 110 km south of the Reichstag. The city-centre objectives (Reichstag, Brandenburg Gate, Chancellery, Moltke bridge, Potsdamer Platz) all sit inside a box about 1.5 km wide and 2.5 km tall.

### Cited Findings

**A. The requested places**

| Place (1945 name) | Lat N | Lon E | East km | North km | Role | Source |
|---|---|---|---|---|---|---|
| Reichstag | 52.5186 | 13.3762 | 0 | 0 | Soviet objective no. 1; stormed 30 Apr–2 May | [en](https://en.wikipedia.org/wiki/Reichstag_building) |
| Küstrin (modern town centre, east of the Oder) | 52.5883 | 14.6667 | +87.3 | +7.8 | Fortress at the Oder–Warthe confluence; Soviet bridgehead west of it was the launch pad | [en](https://en.wikipedia.org/wiki/Kostrzyn_nad_Odr%C4%85) |
| Küstrin-Kietz (west bank) | 52.5692 | 14.6111 | +83.6 | +5.6 | West-bank suburb, where Reichsstrasse 1 and the Ostbahn cross the Oder | [en](https://en.wikipedia.org/wiki/K%C3%BCstrin-Kietz) |
| Seelow (town) | 52.5167 | 14.3831 | +68.2 | −0.2 | Town on the Heights where Reichsstrasse 1 climbs out of the Oderbruch | [en](https://en.wikipedia.org/wiki/Seelow) |
| Seelow Heights (article point) | 52.5347 | 14.3958 | +69.1 | +1.8 | Escarpment, about 48 m above the Oderbruch | [en](https://en.wikipedia.org/wiki/Seelow_Heights) |
| Oder at Küstrin (river) | ~52.58 | ~14.63 | ~+85 | ~+7 | Start line; estimate from the two Küstrin points above | estimate |
| Neisse mouth into the Oder (Ratzdorf) | 52.0696 | 14.7556 | +93.9 | −49.9 | Where the Oder line becomes the Neisse line | [de Lausitzer Neisse](https://de.wikipedia.org/wiki/Lausitzer_Nei%C3%9Fe) |
| Frankfurt an der Oder | 52.3419 | 14.5517 | +79.8 | −19.6 | "Festung Frankfurt", German-held on 16 Apr | [en](https://en.wikipedia.org/wiki/Frankfurt_(Oder)) |
| Cottbus | 51.7606 | 14.3342 | +65.4 | −84.3 | On the Spree; taken by 13:00 on 22 Apr | [en](https://en.wikipedia.org/wiki/Cottbus) |
| Zossen (town) | 52.2158 | 13.4492 | +5.0 | −33.7 | Army headquarters town; reached evening 21 Apr | [de](https://de.wikipedia.org/wiki/Zossen) |
| Wünsdorf (the OKH/OKW bunker complex "Maybach", 6 km south of Zossen) | 52.1631 | 13.4744 | +6.7 | −39.5 | The actual headquarters site | [de](https://de.wikipedia.org/wiki/W%C3%BCnsdorf) |
| Halbe | 52.1078 | 13.6940 | +21.6 | −45.7 | Village on the 9th Army's only breakout route, 25 Apr–1 May | [de](https://de.wikipedia.org/wiki/Halbe) |
| Potsdam | 52.4006 | 13.0592 | −21.5 | −13.1 | Encircled 25 Apr; garrison group liquidated by 27 Apr | [en](https://en.wikipedia.org/wiki/Potsdam) |
| Spandau (district centre, rounded) | 52.5500 | 13.2000 | −11.9 | +3.5 | Havel crossing west of Berlin | [en](https://en.wikipedia.org/wiki/Spandau) |
| Spandau Citadel | 52.5411 | 13.2128 | −11.1 | +2.5 | Surrendered just after 15:00 on 1 May | [de](https://de.wikipedia.org/wiki/Zitadelle_Spandau) |
| Charlottenbrücke (Spandau, over the Havel) | 52.5351 | 13.2062 | −11.5 | +1.8 | Breakout bridge, night 1/2 May | [en](https://en.wikipedia.org/wiki/Charlotten_Bridge) |
| Tempelhof airfield | 52.4736 | 13.4017 | +1.7 | −5.0 | Just inside the S-Bahn ring; reached 25 Apr, taken 26 Apr | [en](https://en.wikipedia.org/wiki/Berlin_Tempelhof_Airport) |
| Zoo flak tower | 52.5100 | 13.3358 | −2.7 | −1.0 | 39 m concrete gun tower; held to 2 May | [en](https://en.wikipedia.org/wiki/Zoo_Tower) |
| Tiergarten (park, centre point) | 52.5139 | 13.3569 | −1.3 | −0.5 | Last German-held ground with the government quarter | [en](https://en.wikipedia.org/wiki/Tiergarten_(park)) |
| Brandenburg Gate | 52.5163 | 13.3777 | +0.1 | −0.3 | East end of the Tiergarten axis | [en](https://en.wikipedia.org/wiki/Brandenburg_Gate) |
| Reich Chancellery | 52.5117 | 13.3819 | +0.4 | −0.8 | Stormed morning 2 May | [en](https://en.wikipedia.org/wiki/Reich_Chancellery) |
| Führerbunker | 52.5125 | 13.3815 | +0.4 | −0.7 | In the Chancellery garden | [en](https://en.wikipedia.org/wiki/F%C3%BChrerbunker) |
| Moltke bridge | 52.5219 | 13.3689 | −0.5 | +0.4 | Spree bridge from Moabit to the Reichstag quarter; crossed night 28/29 Apr | [de](https://de.wikipedia.org/wiki/Moltkebr%C3%BCcke) (52°31′19″N 13°22′8″E), osm agrees |
| Landwehr canal (article midpoint, at Hallesches Tor) | 52.4978 | 13.3925 | +1.1 | −2.3 | Southern moat of the centre | [en](https://en.wikipedia.org/wiki/Landwehr_Canal) |
| Teltow canal (article midpoint, near Britz) | 52.4464 | 13.4706 | +6.4 | −8.0 | Southern moat of the city | [en](https://en.wikipedia.org/wiki/Teltow_Canal) |
| Ketzin | 52.4697 | 12.8450 | −36.0 | −5.4 | Where the ring closed west of Berlin, 12:00 on 25 Apr | [en](https://en.wikipedia.org/wiki/Ketzin) |
| Torgau on the Elbe | 51.5603 | 13.0056 | −25.4 | −106.6 | Soviet–American meeting, 25 Apr | [en](https://en.wikipedia.org/wiki/Torgau) |

**B. The Oder front and the Seelow battlefield** (coordinates: de.wikipedia article of the same name unless marked)

| Place | Lat N | Lon E | East km | North km | Role |
|---|---|---|---|---|---|
| Kienitz | 52.6742 | 14.4411 | +72.0 | +17.3 | First Soviet Oder crossing; northern end of the bridgehead |
| Letschin | 52.6331 | 14.3667 | +67.0 | +12.7 | 3rd Shock Army reached the Altlewin–Letschin line 16 Apr |
| Altlewin | 52.7014 | 14.2656 | +60.1 | +20.3 | same |
| Neulewin | 52.7247 | 14.2781 | +60.9 | +22.9 | 1st Polish Army sector lay north of here |
| Gorgast | 52.5683 | 14.5486 | +79.4 | +5.5 | In the bridgehead, on Reichsstrasse 1 |
| Manschnow | 52.5522 | 14.5494 | +79.4 | +3.7 | In the bridgehead, on Reichsstrasse 1 |
| Golzow | 52.5667 | 14.5000 | +76.1 | +5.3 | Bridgehead front area (en) |
| Alt Tucheband | 52.5371 | 14.5117 | +76.9 | +2.1 | Bridgehead front area |
| Sachsendorf | 52.5069 | 14.4778 | +74.6 | −1.3 | Oderbruch village below the Heights |
| Reitwein | 52.5000 | 14.5831 | +81.8 | −2.1 | Oderbruch village (en) |
| Reitwein Spur (Reitweiner Sporn) | 52.4846 | 14.5581 | +80.1 | −3.8 | Wooded ridge jutting into the Oderbruch |
| Podelzig | 52.4717 | 14.5344 | +78.5 | −5.2 | On the Lebus plateau edge |
| Mallnow | 52.4567 | 14.4878 | +75.3 | −6.9 | Southern end of the Heights |
| Lebus | 52.4269 | 14.5383 | +78.8 | −10.2 | Southern end of the Oderbruch |
| Göritz (Górzyca), east bank | 52.4833 | 14.6500 | +86.3 | −3.9 | East-bank village opposite Reitwein |
| Werbig | 52.5614 | 14.3842 | +68.2 | +4.8 | Rail junction below the Heights; Platkow-Gusow–Werbig line contested 18 Apr |
| Gusow | 52.5667 | 14.3497 | +65.9 | +5.3 | 5th Shock Army reached the Alte Oder here 16 Apr (en Gusow-Platkow) |
| Platkow | 52.5844 | 14.3227 | +64.1 | +7.3 | same |
| Friedersdorf | 52.5106 | 14.3947 | +69.0 | −0.9 | Attacked 16 Apr with Dolgelin |
| Dolgelin | 52.4952 | 14.4071 | +69.9 | −2.6 | Attacked 16 Apr by 28th and 29th Guards Rifle Corps |
| Lietzen | 52.4708 | 14.3419 | +65.5 | −5.3 | Behind the southern Heights (en) |
| Diedersdorf | 52.5111 | 14.3289 | +64.5 | −0.8 | On Reichsstrasse 1 west of Seelow |
| Görlsdorf | 52.5317 | 14.3047 | +62.9 | +1.5 | West of Seelow |
| Marxdorf | 52.4858 | 14.2775 | +61.1 | −3.6 | Dolgelin–Marxdorf line abandoned 19 Apr |
| Neuhardenberg | 52.6000 | 14.2500 | +59.1 | +9.1 | Paratroop remnants pushed toward it 19 Apr (en) |
| Jahnsfelde | 52.5108 | 14.2281 | +57.7 | −0.9 | On Reichsstrasse 1 |
| Müncheberg | 52.5036 | 14.1397 | +51.7 | −1.7 | Taken 19 Apr; road now open to Berlin (en) |
| Buckow (Märkische Schweiz) | 52.5675 | 14.0733 | +47.2 | +5.4 | 1st Guards Tank Army north of it 18 Apr |
| Wriezen | 52.7167 | 14.1331 | +51.2 | +22.0 | On the Alte Oder; occupied by 47th Army 19 Apr (en) |
| Bad Freienwalde | 52.7856 | 14.0325 | +44.3 | +29.7 | North-west corner of the Oderbruch (en) |
| Oderberg | 52.8667 | 14.0500 | +45.5 | +38.7 | North end of Oderbruch; front boundary; naval landing 27 Apr |
| Hohensaaten | 52.8744 | 14.1418 | +51.7 | +39.6 | Where the Finow canal system meets the Oder |
| Prötzel | 52.6372 | 13.9897 | +41.5 | +13.2 | 18th Panzergrenadier Division here about 18 Apr |
| Strausberg | 52.5833 | 13.8833 | +34.3 | +7.2 | 5th Shock Army before it 20 Apr (en) |
| Fürstenwalde | 52.3667 | 14.0667 | +46.9 | −16.9 | On the Spree; the 9th Army pocket lay south-east of it (en) |
| Fürstenberg (Oder) | 52.1455 | 14.6729 | +88.2 | −41.5 | South end of the German 9th Army's right wing |

**C. Approaches to Berlin, north and east**

| Place | Lat N | Lon E | East km | North km | Role | Src |
|---|---|---|---|---|---|---|
| Bernau | 52.6792 | 13.5875 | +14.3 | +17.9 | Taken morning 20 Apr | en |
| Werneuchen | 52.6331 | 13.7331 | +24.1 | +12.7 | 2nd Guards Tank Army attacked south-west of it 21 Apr | de |
| Altlandsberg | 52.5653 | 13.7261 | +23.7 | +5.2 | Occupied night 20/21 Apr | de |
| Hönow | 52.5483 | 13.6378 | +17.7 | +3.3 | Autobahn ring crossed here morning 21 Apr | de |
| Marzahn | 52.5500 | 13.5500 | +11.8 | +3.5 | First crossing of the city boundary, 21 Apr | en |
| Weissensee | 52.5500 | 13.4667 | +6.1 | +3.5 | Reached by 3rd Shock Army 21 Apr | en |
| Hohenschönhausen | 52.5663 | 13.5125 | +9.2 | +5.3 | 21 Apr | osm |
| Biesdorf | 52.5092 | 13.5553 | +12.1 | −1.0 | Gun positions that shelled the centre, 22 Apr | de |
| Lichtenberg | 52.5194 | 13.4861 | +7.4 | +0.1 | Held by 22–23 Apr | de |
| Karlshorst | 52.5211 | 13.4800 | +7.0 | +0.3 | Taken 23 Apr by 9th Rifle Corps | en |
| Köpenick | 52.4458 | 13.5772 | +13.6 | −8.1 | Spree–Dahme confluence; taken by 23 Apr | en |
| Erkner | 52.4167 | 13.7500 | +25.4 | −11.3 | 8th Guards / 1st Guards Tank axis 21 Apr | en |
| Friedrichshagen | 52.4494 | 13.6263 | +17.0 | −7.7 | Taken late 22 Apr | osm |
| Pankow | 52.5667 | 13.4000 | +1.6 | +5.3 | Fighting 23 Apr | en |
| Reinickendorf | 52.5667 | 13.3333 | −2.9 | +5.3 | 23 Apr; reported lost 26 Apr | en |
| Tegel | 52.5833 | 13.2833 | −6.3 | +7.2 | Three days' fighting from 23 Apr | en |
| Hennigsdorf | 52.6378 | 13.2036 | −11.7 | +13.3 | 47th Army crossed the Havel here, night 22/23 Apr | en |
| Oranienburg | 52.7544 | 13.2369 | −9.4 | +26.2 | Steiner's group was bypassed here | en |
| Eberswalde | 52.8333 | 13.8333 | +30.9 | +35.0 | On the Finow canal; objective of the northern auxiliary blow | en |
| Nauen | 52.6000 | 12.8831 | −33.4 | +9.1 | 47th Army reached its edge evening 23 Apr | en |
| Staaken | 52.5325 | 13.1414 | −15.9 | +1.5 | Airfield; breakout armour headed here 2 May | de |
| Döberitz (Dallgow-Döberitz) | 52.5356 | 13.0825 | −19.9 | +1.9 | A breakout group of 300 surrendered here | de |
| Gatow airfield | 52.4719 | 13.1387 | −16.1 | −5.2 | Last airfield; lost 27 Apr | osm |

**D. Konev's axis, Halbe and Wenck (south and south-west)**

| Place | Lat N | Lon E | East km | North km | Role | Src |
|---|---|---|---|---|---|---|
| Guben | 51.9533 | 14.7167 | +91.4 | −62.9 | North end of Konev's Neisse front | en |
| Forst | 51.7333 | 14.6333 | +85.9 | −87.3 | Neisse crossing town; attacked 16 Apr, taken about 18 Apr | en |
| Triebel | 51.6348 | 14.8175 | +98.6 | −98.3 | Start area of Konev's main blow (east bank) | de Trzebiel |
| Muskau | 51.5500 | 14.7167 | +91.8 | −107.7 | South end of the breakthrough sector | en |
| Spremberg | 51.5717 | 14.3794 | +68.7 | −105.3 | Spree crossed on both sides of it 18 Apr; pocket later | en |
| Calau | 51.7458 | 13.9508 | +39.3 | −85.9 | Taken by 19:00 on 19 Apr | en |
| Lübbenau | 51.8667 | 13.9667 | +40.3 | −72.5 | Taken by 19:00 on 19 Apr | en |
| Lübben | 51.9500 | 13.9000 | +35.7 | −63.2 | End point of the inter-front boundary | en |
| Luckau | 51.8500 | 13.7167 | +23.2 | −74.3 | On the tank armies' route | en |
| Golssen | 51.9667 | 13.6000 | +15.3 | −61.4 | Blocking line west of the pocket | en |
| Baruth | 52.0500 | 13.5000 | +8.4 | −52.1 | Baruth–Zossen line breached by 14:00 on 21 Apr; first breakout target 25–26 Apr | en |
| Kummersdorf Gut | 52.0999 | 13.3741 | −0.1 | −46.6 | Army proving ground; 68th Guards Tank Brigade | de |
| Luckenwalde | 52.0833 | 13.1667 | −14.3 | −48.4 | Bypassed 21 Apr; 9th Army remnants trapped west of it | en |
| Jüterbog | 51.9933 | 13.0728 | −20.7 | −58.4 | Artillery school; Konev's armies turned north here | en |
| Treuenbrietzen | 52.0972 | 12.8711 | −34.4 | −46.9 | On Reichsstrasse 2; 12th Army front | en |
| Beelitz | 52.2378 | 12.9686 | −27.7 | −31.2 | 12th Army reached it 26 Apr; Halbe survivors came in here | en |
| Ferch | 52.3108 | 12.9297 | −30.3 | −23.1 | Southern tip of the Schwielowsee; furthest point of Wenck's attack, 28 Apr | de |
| Schwielowsee (lake) | 52.3378 | 12.9549 | −28.6 | −20.1 | | en |
| Teltow (town) | 52.4022 | 13.2706 | −7.2 | −12.9 | On the canal; taken 22 Apr | en |
| Stahnsdorf | 52.3922 | 13.2167 | −10.8 | −14.1 | 10th Guards Tank Corps reached the canal here 23 Apr | en |
| Kleinmachnow lock | 52.3950 | 13.2092 | −11.3 | −13.7 | The canal's one lock | de |
| Schönefeld airfield | 52.3883 | 13.5200 | +9.8 | −14.5 | 8th Guards met 3rd Guards Tank Army, 06:00 on 24 Apr | de |
| Bohnsdorf | 52.4000 | 13.5667 | +12.9 | −13.2 | Objective of the southern auxiliary blow | de |
| Königs Wusterhausen | 52.2917 | 13.6250 | +16.9 | −25.2 | Ring round the 9th Army closed here, evening 21 Apr (de.wiki) | en |
| Mittenwalde | 52.2667 | 13.5333 | +10.7 | −28.0 | 28th Army blocking position | en |
| Teupitz | 52.1361 | 13.6106 | +15.9 | −42.5 | Start of the lake chain north-east of Halbe | en |
| Märkisch Buchholz | 52.1000 | 13.7500 | +25.4 | −46.5 | East of Halbe, inside the pocket | en |
| Teurow | 52.0895 | 13.7128 | +22.9 | −47.7 | Soviet artillery line Teurow–Briesen from 25 Apr | de |
| Massow | 52.0663 | 13.6401 | +18.0 | −50.3 | Forest hamlet on the breakout route | de |
| Storkow | 52.2528 | 13.9289 | +37.5 | −29.6 | Rearguard of the pocket | de |
| Wittenberg | 51.8671 | 12.6484 | −49.7 | −72.4 | Elbe; Konev's planned line Beelitz–Wittenberg | en |
| Brandenburg an der Havel | 52.4167 | 12.5333 | −57.2 | −11.3 | West of the ring | en |
| Rathenow | 52.6000 | 12.3333 | −70.6 | +9.1 | Havel; westward advance | en |
| Schönhausen (Elbe) | 52.5786 | 12.0397 | −90.5 | +6.7 | 12th Army's last bridgehead, 8 × 2 km by 6 May | de |
| Tangermünde | 52.5408 | 11.9689 | −95.3 | +2.5 | Broken Elbe bridge; crossing 4–7 May | en |
| Strehla | 51.3525 | 13.2258 | −10.3 | −129.7 | Elbe, first US–Soviet patrol contact area | en |

**E. Inside Berlin** (district points are centres; landmarks are exact)

| Place | Lat N | Lon E | East km | North km | Role | Src |
|---|---|---|---|---|---|---|
| Königsplatz | 52.5186 | 13.3725 | −0.3 | 0.0 | 400 m of open ground west of the Reichstag | en |
| Kroll Opera | 52.5186 | 13.3706 | −0.4 | 0.0 | West side of Königsplatz; German until about midday 30 Apr | en |
| Swiss legation (stands for the Interior Ministry block beside it) | 52.5211 | 13.3711 | −0.3 | +0.3 | "Himmler's house" | de |
| Kronprinzenbrücke | 52.5218 | 13.3758 | 0.0 | +0.4 | Next Spree bridge east of the Moltke bridge | de |
| Lehrter Bahnhof | 52.5250 | 13.3694 | −0.5 | +0.7 | North of the Moltke bridge | en |
| Humboldthafen | 52.5250 | 13.3722 | −0.3 | +0.7 | Harbour basin beside it | osm |
| Weidendammer bridge | 52.5222 | 13.3881 | +0.8 | +0.4 | Friedrichstrasse over the Spree; breakout 1/2 May | en |
| Friedrichstrasse station | 52.5203 | 13.3869 | +0.7 | +0.2 | | de |
| Potsdamer Platz | 52.5089 | 13.3763 | 0.0 | −1.1 | Reached evening 28 Apr | en |
| Air Ministry | 52.5087 | 13.3840 | +0.5 | −1.1 | Reinforced-concrete strongpoint | en |
| Prinz-Albrecht-Strasse (Gestapo HQ) | 52.5072 | 13.3825 | +0.4 | −1.3 | Taken and lost 29 Apr | en |
| Anhalter Bahnhof | 52.5031 | 13.3819 | +0.4 | −1.7 | Station and shelter bunker | en |
| Potsdamer Brücke | 52.5061 | 13.3684 | −0.5 | −1.4 | Landwehr canal; truce envoys 2 May | de |
| Bendlerblock | 52.5069 | 13.3614 | −1.0 | −1.3 | Weidling's headquarters | en |
| Möckernbrücke | 52.4989 | 13.3803 | +0.3 | −2.2 | Canal crossed over the station ruins, 29 Apr | de |
| Hallesches Tor | 52.4978 | 13.3911 | +1.0 | −2.3 | Pontoon bridge for tanks | en |
| Belle-Alliance-Platz | 52.4989 | 13.3917 | +1.1 | −2.2 | Defended by French SS, 27 Apr | en |
| Viktoriapark (the Kreuzberg hill) | 52.4889 | 13.3806 | +0.3 | −3.3 | 66 m hill, occupied 26 Apr | de |
| Schulenburgring 2 | 52.4836 | 13.3819 | +0.4 | −3.9 | Chuikov's command post; the surrender, 2 May | osm |
| Hermannplatz | 52.4871 | 13.4248 | +3.3 | −3.5 | Fallback position 26–27 Apr | en |
| Görlitzer Bahnhof | 52.4990 | 13.4310 | +3.7 | −2.2 | Held by Nordland | en |
| Moritzplatz | 52.5036 | 13.4108 | +2.3 | −1.7 | Reached 27 Apr | de |
| Spittelmarkt | 52.5119 | 13.4014 | +1.7 | −0.7 | Occupied 28 Apr | de |
| Treptower Park | 52.4883 | 13.4697 | +6.3 | −3.4 | Spree crossed here, night 23/24 Apr | en |
| Schlesischer Bahnhof | 52.5100 | 13.4347 | +4.0 | −1.0 | | en |
| Frankfurter Allee station | 52.5150 | 13.4747 | +6.7 | −0.4 | 5th Shock Army's axis; east side of the S-Bahn ring | de |
| Friedrichshain flak tower (park centre) | 52.5267 | 13.4339 | +3.9 | +0.9 | Bypassed | de Volkspark Friedrichshain |
| Alexanderplatz | 52.5217 | 13.4136 | +2.5 | +0.3 | East end of the pocket 28 Apr | en |
| Rotes Rathaus | 52.5186 | 13.4083 | +2.2 | 0.0 | Stormed 29 Apr | de |
| Stadtschloss | 52.5175 | 13.4028 | +1.8 | −0.1 | | en |
| Stettiner Bahnhof | 52.5319 | 13.3878 | +0.8 | +1.5 | Held out 29 Apr | en |
| Humboldthain flak tower | 52.5473 | 13.3847 | +0.6 | +3.2 | Bypassed and sealed off 24 Apr | osm |
| Wedding | 52.5500 | 13.3425 | −2.3 | +3.5 | Entered 24 Apr | en |
| Moabit | 52.5333 | 13.3333 | −2.9 | +1.6 | Mostly Soviet by evening 26 Apr | en |
| Plötzensee / Westhafen canal | 52.5439 | 13.3303 | −3.1 | +2.8 | Canal crossed 26 Apr | de |
| Jungfernheide | 52.5439 | 13.2908 | −5.8 | +2.8 | Reached 24 Apr; station defence broken 29 Apr | de |
| Siemensstadt | 52.5406 | 13.2631 | −7.7 | +2.4 | 2nd Guards Tank Army stalled south of it 27 Apr | en |
| Schloss Charlottenburg | 52.5209 | 13.2957 | −5.5 | +0.3 | Ruins occupied 29 Apr | en |
| Victory Column | 52.5144 | 13.3500 | −1.8 | −0.5 | Centre of the Tiergarten axis | en |
| Tiergarten station | 52.5144 | 13.3365 | −2.7 | −0.5 | Taken 1 May | de |
| Zoo station | 52.5072 | 13.3325 | −3.0 | −1.3 | Taken 1 May | en |
| Kaiser Wilhelm Memorial Church | 52.5047 | 13.3353 | −2.8 | −1.5 | Taken 1 May | de |
| Savignyplatz | 52.5058 | 13.3224 | −3.6 | −1.4 | The two tank armies met here 08:30 on 2 May | de |
| Halensee | 52.4981 | 13.2963 | −5.4 | −2.3 | Bridge held about 48 hours | de |
| Westkreuz | 52.5011 | 13.2839 | −6.3 | −1.9 | West side of the S-Bahn ring | de |
| Heerstrasse station | 52.5086 | 13.2586 | −8.0 | −1.1 | Reached 26 Apr | de |
| Reichssportfeld (Olympic stadium) | 52.5147 | 13.2394 | −9.3 | −0.4 | West end of the pocket 28 Apr | en |
| Ruhleben | 52.5257 | 13.2414 | −9.1 | +0.8 | On the breakout route | osm |
| Pichelsdorf | 52.5167 | 13.2000 | −11.9 | −0.2 | Havel bridges of the Heerstrasse | de |
| Freybrücke (Heerstrasse over the Havel) | 52.5118 | 13.2031 | −11.7 | −0.8 | | de |
| Wannsee | 52.4167 | 13.1500 | −15.3 | −11.3 | "Island" the south-west defenders withdrew to 24 Apr | en |
| Glienicke bridge | 52.4134 | 13.0901 | −19.4 | −11.7 | Havel between Wannsee and Potsdam | en |
| Zehlendorf | 52.4333 | 13.2000 | −11.9 | −9.5 | South part Soviet by evening 24 Apr | en |
| Dahlem | 52.4581 | 13.2875 | −6.0 | −6.7 | 25–28 Apr | en |
| Lichterfelde | 52.4333 | 13.3167 | −4.0 | −9.5 | Reached evening 22 Apr | en |
| Marienfelde | 52.4167 | 13.3667 | −0.6 | −11.3 | Reached evening 22 Apr | en |
| Neukölln | 52.4833 | 13.4500 | +5.0 | −3.9 | Deeply penetrated by 26 Apr | en |

**F. Edge and off-frame reference points**

| Place | Lat N | Lon E | East km | North km | Role | Src |
|---|---|---|---|---|---|---|
| Stettin | 53.4325 | 14.5481 | +78.6 | +101.6 | 2nd Belorussian Front; stormed 26 Apr | en |
| Schwedt | 53.0500 | 14.2667 | +60.0 | +59.1 | 2nd Belorussian attack sector Stettin–Schwedt, 20 Apr | en |
| Gartz (Oder) | 53.2000 | 14.3833 | +67.7 | +75.8 | In that sector | en |
| Gramzow | 53.2117 | 14.0052 | +42.3 | +77.1 | Randow swamp crossed here 25 Apr | de |
| Bautzen | 51.1814 | 14.4242 | +72.1 | −148.7 | Southern flank battle | en |
| Görlitz | 51.1528 | 14.9872 | +110.8 | −151.9 | South end of Konev's Neisse front | en |
| Dresden | 51.0493 | 13.7384 | +24.9 | −163.4 | | de |
| Magdeburg | 52.1317 | 11.6392 | −118.2 | −43.0 | US line on the Elbe | en |
| Dessau | 51.8333 | 12.2500 | −76.9 | −76.2 | Elbe–Mulde corner | en |
| Wittstock | 53.1636 | 12.4856 | −59.9 | +71.7 | | en |

- The Moltke bridge is "around 600 m" from the Reichstag — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin). My offsets give 0.64 km, so the method checks out at small scale.
- The Zoo flak tower fired on the Reichstag approaches from "about 2 km" away — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin). The coordinates give 2.9 km. Trust the coordinates.
- Seelow "lies about 18 km west of where the road crosses the Oder at Küstrin" and "about 70 km east of Berlin" — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen). Coordinates give 15–19 km and 68 km: consistent.
- The Seelow Heights are "about 17 km west of the Oder and 90 km east of Berlin" — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin); 90 km is also in [ru.wiki](https://ru.wikipedia.org/wiki/Зееловско-Берлинская_операция). **This conflicts with the coordinates (68 km to the Reichstag) and with de.wiki's 70 km. Use 68–70 km.**
- The Küstrin bridgehead was "60 km from Berlin, the shortest distance to the city" — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). By coordinates the bridgehead's western edge (about +72 km) is 60 km from the 1945 eastern city boundary near Marzahn/Mahlsdorf (+12 to +16), not from the centre.
- Wenck's attack stopped at the tip of the Schwielowsee "about 32 km" from Berlin — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin). Ferch is 38 km from the Reichstag by coordinates, about 20 km from the city's south-west boundary.

### Inferences
- All east/north figures are my calculations from the cited coordinates.
- The "Küstrin" coordinate is the modern Polish town (the former Neustadt). The old fortress town (Altstadt) stood on the tongue of land between Oder and Warthe, roughly 52.58 N, 14.64 E (about +85.5, +7): **estimate, not sourced**.
- Flak tower points: Zoo is exact (article coordinate); Humboldthain is exact (OSM); Friedrichshain uses the park centre, so up to 300 m off.
- Berlin district points (Spandau, Marzahn, Pankow, Wedding and others) are rounded district centres and can be 1–2 km from where the fighting was.

### Gaps
- No sourced coordinate for the Interior Ministry building, the Königsplatz "moat", the Reitwein command post, or the exact Soviet crossing points on the Neisse, the Teltow canal and the Havel near Ketzin.
- Name traps met during lookup: "Göritz" returns a village in the Uckermark (wrong; the Oder one is Górzyca); "Triebel" returns a Saxon village (wrong; use Trzebiel); "Wünsdorf" on en.wiki redirects to Zossen; "Buckow", "Friedersdorf", "Diedersdorf", "Schönefeld", "Hermsdorf", "Kummersdorf" all exist more than once in Brandenburg (the table uses the right ones: Märkische Schweiz, Vierlinden, Vierlinden, the airfield, Münchehofe, Kummersdorf-Gut).

## 2. Rivers, canals, ridges, roads, railways, and the crossings fought over

### Takeaway
The battle is a sequence of water lines: Oder/Neisse, the flooded Oderbruch below a 48 m escarpment, the Spree (twice: at Spremberg/Cottbus and inside Berlin), the Teltow canal (40–50 m wide) and Havel on the city's edge, and finally the Landwehr canal (22 m) and the Spree bend that ring the government quarter. Named bridges that decided things: Moltke bridge, Potsdamer Brücke, Möckernbrücke/Hallesches Tor, Weidendammer Brücke, Charlottenbrücke (Spandau), and the wrecked Elbe bridge at Tangermünde.

### Cited Findings

**Oder, Oderbruch and the Heights**
- The Oderbruch is about 60 km long and 12–20 km wide, about 920 km², running from Oderberg and Bad Freienwalde in the north to Lebus in the south; it slopes from 14 m above sea level in the south-east to about 1 m in the north-west; the main Oder channel runs along its eastern edge and old arms survive as the "Alte Oder" and "Stille Oder"; drained 1747–1762; linear colonist villages from 1753; farmland — [Oderbruch](https://en.wikipedia.org/wiki/Oderbruch).
- The Red Army crossed the Oder at Kienitz and built a bridgehead of about 300 km² — [Oderbruch](https://en.wikipedia.org/wiki/Oderbruch). First bridgeheads on the west bank on both sides of Küstrin were made between 26 January and 3 February 1945 — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- The Seelow Heights rise about 48 m above the Oder lowland and form the western edge of the Oderbruch; the Oderbruch is described as treeless — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- The floodplain was already soaked by the spring thaw, and German engineers released water from an upstream reservoir to turn it into a swamp — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights). The reservoir is not named in any source fetched.
- The Oder was up to 600 m wide in the 2nd Belorussian Front's sector; 1st Belorussian Front engineers built 25 road bridges over the Oder (15,017 running metres) and 40 ferry crossings before the attack; railways were re-gauged almost up to the Oder — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- Alte Oder: 5th Shock Army reached it at Platkow–Gusow on 16 April; the German 5th Jäger Division fell back to it at Wriezen on 18 April; 1st Polish Army crossed it at Ranft on 19 April — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- Reichsstrasse 1 (Küstrin–Seelow–Müncheberg–Berlin) was the expected main axis; 5th Shock and 8th Guards Armies faced the strongest defences where it crossed the Heights — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights).
- Three German lines lay behind the front. The second was the "Stein-Stellung" (broken by nightfall 17 April); the last was the "Wotan-Stellung", 16–24 km behind the front per en.wiki, 15–20 km per de.wiki and ru.wiki; each was anti-tank ditches, anti-tank gun pits, trenches and bunkers — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- The whole Oder–Neisse position had three zones 20–40 km deep; the first had up to five continuous trench lines with its forward edge on the west bank of the Oder and Neisse; the second lay 10–20 km back (the Seelow Heights were in it); the third 20–40 km back — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).

**Neisse and Spree (Konev's sector)**
- Reconnaissance companies crossed the Neisse in the dark on the night of 15/16 April; the barrage began at 06:15 on 16 April and the smoke screen at 06:55; the first echelon was over in about an hour; pontoon bridges were ready about 50 minutes after the crossing began, 30-ton bridges in about 2 hours, 60-ton bridges in 4–5 hours — [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- Engineers laid 133 crossings over the Neisse in the first hours; the front had prepared 2,440 wooden assault boats, about 750 m of assault footbridges and over 1,000 m of wooden bridging for 16- and 60-ton loads — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- 3rd Guards Army's breakthrough sector ran from Forst to a road/autobahn junction about 1 km south-east of Klein Bademeusel — [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- The Spree was crossed on 18 April north of Spremberg by 7th Guards Tank Corps, and that evening 4th Guards Tank Army crossed on both sides of Spremberg — [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- The Notte canal (at Zossen) was forced by 6th Guards Tank Corps on 22 April — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- The Reichsautobahn Berlin–Dresden and Reichsstrasse 96 (Zossen–Baruth) were the two north–south roads the 9th Army had to cross to escape: the vanguard crossed the Autobahn and Reichsstrasse 96 "south of Zossen and north of Baruth" on 27 April; Reichsstrasse 2 through Beelitz was the line where survivors reached the 12th Army — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe).

**Teltow canal, Dahme, Spree, Havel (the city's edge)**
- Teltow canal: 37.83 km long, from the Havel near Potsdam (through the Griebnitzsee) to the Dahme near Köpenick; one lock, at Kleinmachnow; built 1900–1906 — [Teltow Canal](https://en.wikipedia.org/wiki/Teltow_Canal).
- In April 1945 it was water-filled, about 40–50 m wide with high concrete banks; Soviet troops reached its south bank by the end of 22 April; the assault on 24 April followed an artillery concentration of up to 650 guns per km of front and gained a bridgehead on the north bank that day — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). The bombardment began at 06:20 and the first battalions were across by 07:00 — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin). The first assault was repulsed and later ones gained ground — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Spree and Dahme were crossed south of Köpenick by 23 April; 5th Shock Army's 9th Rifle Corps crossed the Spree at Treptower Park in the early hours of 24 April, with the Dnieper Flotilla ferrying 16,000 men — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Havel: 47th Army crossed at Hennigsdorf on the night of 22/23 April — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin). 6th Guards Mechanised Corps forced the Havel on 25 April and met 47th Army at 12:00 — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). By 27 April the Soviets held the entire west bank of the Havel — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Hohenzollern canal: reached on 24 April at Jungfernheide; Westhafen canal crossed 26 April; the undamaged Fennbrücke into Moabit was taken by surprise — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Berlin had 226 bridges, of which 128 were blown — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- The S-Bahn ring was the inner defence ring; it was breached on 24 April and penetrated generally on 25 April; Tempelhof airfield lies just inside it — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).

**Landwehr canal and the Spree bend (the centre)**
- Landwehr canal: 10.7 km long, 22 m wide after the 1936–1941 enlargement, 2 m deep; leaves the Spree at the Osthafen in Friedrichshain, runs south-west then north-west through Kreuzberg, passes between the Tiergarten and the Zoo, and rejoins the Spree in Charlottenburg — [Landwehr Canal](https://en.wikipedia.org/wiki/Landwehr_Canal).
- 8th Guards Army's right wing reached it on the night of 26/27 April; its bridges had been blown shortly before; the line reached ran as far as the Potsdamer Brücke by 27 April; on 29 April the Soviets crossed over the ruins of Möckernbrücke station and brought tanks over a pontoon bridge at Hallesches Tor; the Potsdamer Brücke was contested on 29 April — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Germans blew the wall between the canal and the railway tunnel beneath it, flooding the tunnels under Anhalter station; water rose about 1 m: dated 27 April by [Landwehr Canal](https://en.wikipedia.org/wiki/Landwehr_Canal) and 28 April by [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin); [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin) gives no date. **Date disputed.**
- Moltke bridge: 78 m long, 26.7 m wide, steel on stone piers, faced in red sandstone, crossing the Spree between Alt-Moabit and the Spreebogen; its southern arch was blown and its parapets and sculptures badly damaged — [Moltkebrücke](https://de.wikipedia.org/wiki/Moltkebr%C3%BCcke). It was damaged by German demolition but passable by infantry — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Crossing time differs: "crossed at dusk on 28 April, bridgehead secure by midnight" in one passage of [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin); "early hours of 29 April" in [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin); "night of 29 April" in [ru.wiki](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция); "overnight into 29 April" in [de.wiki](https://de.wikipedia.org/wiki/Schlacht_um_Berlin). All agree on the night of 28/29 April.
- Königsplatz was 400 m of open ground cut by a collapsed tunnel full of Spree water that acted as a moat; the Kroll Opera on its west side fired into the attackers' flank — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Kreuzberg hill is 66 m, the highest point of the low ridge south of the centre — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Elbe: the 12th Army and refugees crossed on a partly destroyed bridge at Tangermünde, 4–7 May — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe).

### Inferences
- For drawing: the Oder runs roughly north–north-west from the Neisse mouth (+94, −50) past Frankfurt (+80, −20), Lebus (+79, −10), Küstrin (+85, +7), Kienitz (+72, +17) to Hohensaaten (+52, +40). The Neisse runs almost due south from its mouth through Guben (+91, −63), Forst (+86, −87) and Muskau (+92, −108). The Seelow escarpment runs from about Mallnow (+75, −7) through Dolgelin (+70, −3), Seelow (+68, 0) and Werbig (+68, +5) toward Wriezen (+51, +22) and Bad Freienwalde (+44, +30). These traces join cited town points; the line between them is my drawing and can be a few km off.
- The Spree enters the frame near Spremberg (+69, −105), passes Cottbus (+65, −84), fans into the Spreewald around Lübbenau/Lübben (+36 to +40, −63 to −73), passes Fürstenwalde (+47, −17) and Köpenick (+14, −8), then crosses central Berlin past the Reichstag to join the Havel at Spandau (−11, +2). Sourced as town positions only.
- The Havel runs south from Oranienburg (−9, +26) past Hennigsdorf, Spandau, Pichelsdorf, Wannsee and Potsdam, then west past Ketzin (−36, −5) and Brandenburg (−57, −11): a continuous water barrier down the whole west side of Berlin.
- In the centre the Spree (north) and the Landwehr canal (south) enclose a lens about 8 km east–west and at most 3.5 km north–south (from the Osthafen at about +5, −2 to the Charlottenburg junction at about −5, 0). That lens is the "Zitadelle".

### Gaps
- No source fetched gives the width or depth of the Oder at Küstrin, the Neisse, the Spree or the Havel in April 1945 (only "Oder up to 600 m" for the northern sector).
- The Hauptgraben (main drainage ditch across the Oderbruch at the foot of the Heights), the Ostbahn railway, the Oder–Spree canal trace and the Finow/Hohenzollern canal line held by the German northern flank are known to the literature but were **not confirmed in any page I could read**; treat them as leads.
- The name and location of the reservoir used to flood the Oderbruch were not found.
- Named line traces ("Hardenberg-Stellung" as the forward line, the course of the Stein and Wotan lines village by village) were not found.

## 3. The front line at the start, at the turning point and at the end

### Takeaway
No source gives a traced line; what is sourced is a set of dated places. Start (16 April): the Oder and Neisse, with one large Soviet bridgehead west of Küstrin. Turning point (25 April): Berlin ringed at Ketzin, the 9th Army ringed around Halbe, Soviets and Americans meeting at Torgau, and fighting on the S-Bahn ring. End (2 May): Berlin surrendered; Soviet armies on or near the Elbe; the German 12th Army squeezed into a bridgehead at Schönhausen/Tangermünde.

### Cited Findings

**Start, 16 April 1945**
- 2nd Belorussian Front: from Oderberg north to the Baltic at Stettin (five armies); it attacked only on 20 April — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen), [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin).
- 1st Belorussian Front, north to south: 61st Army and 1st Polish Army on the Oder from Schwedt to the Finow canal; 47th, 3rd Shock, 5th Shock and 8th Guards Armies packed into the Küstrin bridgehead; 69th and 33rd Armies on the river line south to Guben — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights). (Note the overlap: de.wiki puts the 2nd Belorussian boundary at Oderberg, en.wiki starts 61st Army at Schwedt.)
- 1st Ukrainian Front: along the Neisse from Guben through Forst to the Görlitz area (eight armies); main blow from the Triebel area toward Spremberg — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- German side: 9th Army from about the Finow canal to Guben including the Heights and "Festung Frankfurt", which still held ground on the east bank; left wing anchored between Oderberg and Letschin, right wing between Frankfurt and Fürstenberg; 4th Panzer Army south of Guben; 3rd Panzer Army between Stettin and Schwedt — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- Frontages: 1st Belorussian 175 km (23 German divisions opposite, 14 of them facing the bridgehead); 2nd Belorussian 120 km; 1st Ukrainian 390 km; whole operation 300 km wide and 100–220 km deep; 1st Belorussian attack sector 27 km on 16 April — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- The boundary between Zhukov and Konev ended about 50 km south-east of Berlin, near Lübben — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).

**The breakthrough, 16–22 April (for keyframes)**
- 16 April: 1st Belorussian Front gained 4–6 km (3rd Shock's 7th Rifle Corps 8 km); 3rd Shock reached Altlewin–Letschin; 5th Shock reached the Alte Oder at Platkow–Gusow; Dolgelin and Friedersdorf were attacked with heavy loss — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- 16 April, Konev: main line broken on a 26 km front to 13 km depth; by army 13th 13 km, 3rd Guards Tank 9 km, 5th Guards 8 km, 3rd Guards 4–6 km — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция), [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- Seelow town: taken 17 April by 4th Guards Rifle Corps with part of 11th Guards Tank Corps per [Зееловско-Берлинская операция](https://ru.wikipedia.org/wiki/Зееловско-Берлинская_операция); the Heights "taken on the morning of 18 April" per [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). **One day apart.**
- 18 April: third line reached; Forst taken; Spree crossed at Spremberg. 19 April: Müncheberg (82nd Guards Rifle Division) and Wriezen (47th Army) taken, last line broken; Vetschau, Lübbenau, Calau taken by Konev's tanks, which were making 35–50 km a day; one brigade covered 70 km — [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen), [Battle of the Oder–Neisse](https://en.wikipedia.org/wiki/Battle_of_the_Oder%E2%80%93Neisse), [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- 20 April: Bernau taken in the morning; shelling of the city centre begins. 21 April: Marzahn, Weissensee, Hohenschönhausen and Hönow reached; Baruth–Zossen line breached by 14:00; Zossen reached that evening (ru.wiki: taken 22 April); ring round the 9th Army closed at Königs Wusterhausen that evening per de.wiki. 22 April: Cottbus taken by 13:00; Teltow canal reached; Lichterfelde, Marienfelde, Lankwitz reached — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).

**Turning point, 24–25 April**
- Around Berlin: 8th Guards Army met 3rd Guards Tank Army at Schönefeld airfield at 06:00 on 24 April (cutting the 9th Army from the city); 6th Guards Mechanised Corps (4th Guards Tank Army) met 328th Rifle Division (47th Army) at 12:00 on 25 April at Ketzin, closing the outer ring — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- **Conflict on the date and place.** [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights) says Berlin was "fully encircled" on 23 April; [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin) says the encirclement was completed on 24 April and the fronts met west of Berlin on 25 April; de.wiki and ru.wiki give 25 April at Ketzin; [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция) places the Havel crossing "south-east of Potsdam", which cannot be Ketzin (Ketzin is 15 km north-west of Potsdam). Best reading: 24 April = inner link at Schönefeld; 25 April 12:00 = outer link at Ketzin.
- Inside Berlin on 24–25 April: north side on the Hohenzollern canal (Jungfernheide) and in Wedding and Prenzlauer Berg; Humboldthain tower sealed off; east side on the Frankfurter Allee near the Friedrichshain tower; Spree crossed at Treptower Park; south side across the Teltow canal, with tanks at Tempelhof airfield at dusk on 25 April; south-west in southern Zehlendorf, defenders withdrawn to the Wannsee "island"; east suburbs of Potsdam reached — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- 9th Army pocket ("Frankfurt–Guben group", about 80,000 men) in the forest and lake country south-east of Fürstenwalde, rearguard at Storkow. Soviet blocking line on its west: 28th Army at Mittenwalde and Motzen; Tornow–Radeland–Baruth–Golssen; 3rd Guards Army south of Halbe and along the Autobahn west of Lübben; 13th Army near Luckenwalde and Jüterbog; artillery from Teurow to Briesen — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- 12th Army (Wenck): began its relief attack 24 April; reached Beelitz 26 April; about 10 km from Potsdam 27 April; stopped at the southern tip of the Schwielowsee (Ferch) on 28 April after about 24 km — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin).
- Elbe: 58th Guards Rifle Division (5th Guards Army) met the US 69th Infantry Division at Torgau on 25 April, about an hour and a half after the Ketzin link-up — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- North: 2nd Belorussian Front attacked 20 April between Stettin and Schwedt; 65th Army's first bridgehead was 6 km wide and 1.5 km deep that evening; by 25 April it was 35 km wide and 15 km deep; breakthrough south of Stettin and across the Randow swamp at Gramzow on 25 April; Stettin stormed 26 April — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция), [Battle of the Oder–Neisse](https://en.wikipedia.org/wiki/Battle_of_the_Oder%E2%80%93Neisse).

**The shrinking pocket in Berlin, 26 April–1 May**
- 26 April: Tempelhof airfield taken; Viktoriapark occupied; Kleistpark and Kurfürstenstrasse reached; Landwehr canal reached that night; Westhafen canal crossed and most of Moabit taken; Heerstrasse reached in the west — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- 27 April: pocket about 25 km east–west and about 3 km wide at its narrowest, just west of the old centre; Gatow airfield lost; Moritzplatz reached — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- 28 April: pocket under 5 km wide and 15 km long, from Alexanderplatz to Charlottenburg and the Reichssportfeld; Potsdamer Platz reached by evening; 79th Rifle Corps at the Moltke bridge — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- 29 April evening (Mohnke's report): Soviets at the Weidendammer bridge (north), the Lustgarten (east), Potsdamer Platz and the Air Ministry (south) and 300–400 m from the Chancellery (west); Rotes Rathaus stormed; Schloss Charlottenburg ruins occupied; fronts of Zhukov and Konev met at Hallesches Tor — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Interior Ministry: taken "in the early hours of 29 April" per one passage of [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), but still not cleared at 06:00 on 30 April per another; about 04:00 on 30 April per [de.wiki](https://de.wikipedia.org/wiki/Schlacht_um_Berlin); dawn 30 April per [ru.wiki](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). **Use 29–30 April.**
- Reichstag, 30 April: attacks from 06:00 failed; soldiers at the moat by 10:00; main assault 14:00 (de.wiki) or 18:00 (en.wiki); building entered in the evening. Flag: 14:25 improvised banner on the facade and 21:30 storming (ru.wiki); 22:00 (de.wiki); 22:50 Moscow's claim, which Beevor doubts (en.wiki). Defenders in the cellar gave up in the night of 1/2 May (ru.wiki) or held until 13:00 on 2 May (de.wiki) — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- 1 May: only the Tiergarten and the government quarter were still German — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция). Spandau Citadel surrendered just after 15:00; Zoo station, Tiergarten station, the Technical University and the Memorial Church were taken — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).

**End, 2 May 1945**
- Breakouts on the night of 1/2 May: from the Zoo via Kantstrasse, the Reichssportfeld and Ruhleben over the Charlottenbrücke into Spandau and on toward Staaken and Döberitz (the only one that got through); north over the Weidendammer bridge (third attempt about 01:00) ending at the Lehrter Bahnhof and Schönhauser Allee; from Alexanderplatz via Humboldthain, caught about 15 km north-west of Berlin — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Chancellery stormed in the morning via Wilhelmplatz; Weidling surrendered at 06:00 and met Chuikov at 08:23 at Schulenburgring 2, Tempelhof; fighting due to stop at 13:00, quiet by about 17:00; Zoo tower's 350-man garrison walked out; the two tank armies met near Savignyplatz at 08:30 — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Outside the city on 2 May: 2nd Belorussian Front on the line Wittenberge–Parchim–Bad Doberan; British at Lübeck and Wismar; US troops at Ludwigslust and Schwerin — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Halbe: about 25,000 soldiers and several thousand civilians reached the 12th Army east of Reichsstrasse 2 at Beelitz by about 1 May — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe).
- After the end date: 12th Army's Elbe bridgehead at Schönhausen shrank to 8 × 2 km by 6 May; crossing at Tangermünde 4–7 May; Red Army on the Elbe and Mulde by 8 May — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), [Battle of the Oder–Neisse](https://en.wikipedia.org/wiki/Battle_of_the_Oder%E2%80%93Neisse).

### Inferences
- **Start line as offsets (estimate).** German-held west bank of the Oder from Hohensaaten (+52, +40) to Kienitz (+72, +17); then the bridgehead bulging west: about Kienitz – just east of Letschin (+69, +13) – Golzow (+76, +5) – Alt Tucheband (+77, +2) – east of Sachsendorf (+76, −1) – Podelzig (+78, −5) – the Oder at Lebus (+79, −10); then the Oder past Frankfurt (+80, −20) to the Neisse mouth (+94, −50); then the Neisse through Guben, Forst and Muskau to the frame edge. The bridgehead trace is reconstructed from two sourced facts (first-day gains of 4–8 km, and the first-day line Altlewin–Letschin–Platkow–Gusow–Dolgelin) plus the 300 km² area; individual villages can be wrong by 2–3 km.
- **Turning-point line (25 April) as offsets.** Outer ring west of Berlin: Hennigsdorf (−12, +13) – Nauen (−33, +9) – Ketzin (−36, −5) – Potsdam outskirts (−20, −13) – Beelitz (−28, −31) – Treuenbrietzen (−34, −47) – Jüterbog area – Wittenberg (−50, −72) – Elbe to Torgau (−25, −107). Inner ring: roughly the S-Bahn ring (Westkreuz −6, Frankfurter Allee +7, Gesundbrunnen +3 north, Tempelhof −5 south) with the west side still open to Spandau and the Havel.
- The Halbe pocket on 25 April spans roughly from Storkow (+38, −30) and Märkisch Buchholz (+25, −47) west to the Autobahn near Teupitz and Halbe (+16 to +22, −43 to −46): about 30 km across. Its true outline is not sourced.
- The decisive "moment" for a game is 25 April noon: two rings closed and the Torgau handshake within two hours of each other.

### Gaps
- No traced front line for any date. The Küstrin bridgehead's edge village by village, and the 33rd Army bridgehead south of Frankfurt, were not found in the pages read.
- Dates not confirmed in fetched sources: fall of Küstrin fortress (literature: end of March 1945), Frankfurt an der Oder, Fürstenwalde, Oranienburg, Spremberg, Jüterbog, Brandenburg, Rathenow; the exact day Potsdam fell (only "group liquidated by 27 April").
- Steiner's position (Oranienburg / Finow canal / Ruppin canal) is only mentioned as "bypassed"; no line was found.

## 4. Terrain, what the towns looked like, and what a game could show

### Takeaway
Four terrain types make the map: the flat, treeless, waterlogged Oderbruch under a 48 m bluff; the pine forest and lake country of Brandenburg (the Halbe pocket, the Spreewald); a ring of canals and rivers around a very large city; and the stone-and-concrete government quarter with three flak towers, big railway stations and a 2.5 km park in the middle.

### Cited Findings
- Oderbruch: flat farmland with dikes and drainage ditches, linear villages, elevation 1–14 m; "treeless"; a swamp in April 1945 after the thaw and deliberate flooding; villages were reduced to rubble — [Oderbruch](https://en.wikipedia.org/wiki/Oderbruch), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- The opening barrage on 16 April used about 9,000 guns and Katyushas, over 500,000 shells in the first 30 minutes; 143 searchlights (8th Guards Army) were switched on, and morning fog, smoke and dust threw the light back on the attackers — [Battle of the Seelow Heights](https://en.wikipedia.org/wiki/Battle_of_the_Seelow_Heights), [Schlacht um die Seelower Höhen](https://de.wikipedia.org/wiki/Schlacht_um_die_Seelower_H%C3%B6hen).
- Konev's crossing went in under a smoke screen laid at 06:55 on 16 April — [Котбус-Потсдамская операция](https://ru.wikipedia.org/wiki/Котбус-Потсдамская_наступательная_операция).
- Halbe: "a region of lakes and forest" in the Spree Forest south-east of Fürstenwalde; a chain of lakes runs north-east from Teupitz, forcing any breakout through Halbe village and across the Autobahn; about 24,000–30,000 German dead lie in the Halbe forest cemetery and about 20,000 Soviet dead beside the Baruth–Zossen road — [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe), [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin).
- Zossen/Wünsdorf housed the army high command (OKH), dissolved there on 21 April; Jüterbog was the Wehrmacht's main artillery school; Kummersdorf Gut a proving ground — [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Battle of Halbe](https://en.wikipedia.org/wiki/Battle_of_Halbe).
- Berlin's defence: eight sectors A to H plus the central sector Z (de.wiki counts nine), each under a colonel or general; outer ring not continuous, held only at bridges and road junctions; inner ring on the S-Bahn ring; 20th Infantry Division west, 9th Parachute north, Müncheberg north-east, Nordland south-east (east of Tempelhof), 18th Panzergrenadier in reserve in the centre; about 45,000 soldiers under Weidling (Soviet estimate of the garrison: 200,000 men, 3,000 guns, 250 tanks) — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin), [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).
- Zoo flak tower: gun tower about 70 × 70 m and 39 m high, walls 2.4 m and roof 1.5 m thick; four twin 12.8 cm FlaK 40 mounts on the roof and 20 mm/37 mm guns on lower platforms; a smaller radar tower linked by tunnel; shelter for 15,000; 350-man garrison; shrugged off 203 mm howitzer shells; fired on armour at the Moltke bridge and across Königsplatz — [Zoo Tower](https://en.wikipedia.org/wiki/Zoo_Tower), [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- The Humboldthain and Friedrichshain towers were bypassed and never stormed — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Tiergarten: an improvised airstrip near the Brandenburg Gate (von Greim landed there about 26 April); the last Tiger tanks stood in its east end on 30 April — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Reichstag: about 1,000 defenders; some 90 guns fired at it point-blank on 30 April — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin).
- Other strongpoints a game can show: the reinforced-concrete Air Ministry; the Anhalter bunker (about 10,000 civilians evacuated through tunnels on 1 May, 60 °C at the top); Stadtmitte U-Bahn station as Nordland's headquarters in a railway carriage; U- and S-Bahn tunnels barricaded and partly flooded; a barricade on Pestalozzistrasse taken by the Polish 1st Regiment 30 April–1 May — [Battle in Berlin](https://en.wikipedia.org/wiki/Battle_in_Berlin), [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- Flags: Soviet banner on the Reichstag (30 April/1 May); Polish flag on the Victory Column on 2 May per [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin), on the Brandenburg Gate at 06:55 Moscow time per [Schlacht um Berlin](https://de.wikipedia.org/wiki/Schlacht_um_Berlin).
- The last RAF Mosquito raid was on the night of 20/21 April; Soviet guns then shelled the city without pause from 20 April to the surrender — [Battle of Berlin](https://en.wikipedia.org/wiki/Battle_of_Berlin).

### Inferences
- Terrain palette: (1) Oderbruch = flat, wet, slow ground with ditches and scattered burnt villages; (2) a clear cliff line for the Heights, passable only on a few roads (Reichsstrasse 1 at Seelow being the main one); (3) dark pine forest with lakes for the belt Fürstenwalde–Halbe–Baruth–Beelitz, with the Autobahn as a pale straight strip; (4) the Spreewald as marsh; (5) suburbs as low houses and gardens; (6) inside the S-Bahn ring, dense ruined five-storey blocks; (7) the Tiergarten as a shell-torn park.
- Unique buildings worth their own art: Reichstag, Brandenburg Gate, Chancellery, Zoo flak tower (and the two others), Moltke bridge, Tempelhof airfield, Spandau Citadel, Victory Column, Anhalter station, Küstrin fortress, Seelow church/station.
- Effects with a sourced date: pre-dawn barrage with searchlights and fog (16 April, Seelow); smoke screen on the Neisse (16 April); continuous shellfire on the centre (from 20 April); flooded tunnels (27 or 28 April). No daily weather record was found, so do not script rain.

### Gaps
- No source fetched describes what Küstrin, Seelow, Cottbus, Potsdam or Frankfurt looked like in April 1945 (degree of destruction, buildings).
- Geometry of the three Berlin rings (distance of the outer ring from the centre, sector boundaries, who commanded which lettered sector) was not found; the en.wiki "Berlin Defence Area" page does not exist under that name.
- No weather log beyond the fog of 16 April; no data on forest cover percentages or road surfaces.

## 5. Recommended map frame, a tighter option, magnified areas, and uncertain coordinates

### Takeaway
A frame of 195 × 157 km (100 km west to 95 km east of the Reichstag, 45 km north to 112 km south) holds every requested place including Torgau, Cottbus, the Neisse and the Elbe at Tangermünde, and at 1 km per cell is 195 × 157 cells. A tighter 137 × 94 km frame (Küstrin to Ketzin, Oranienburg to Lübben) keeps Seelow, Berlin, Halbe and Wenck but loses Cottbus, the Neisse and Torgau. Central Berlin must be magnified whichever is chosen.

### Cited Findings
- The Kursk report records map sizes already shipped by this project as 192 × 192, 204 × 161 and 218 × 146 cells — /home/luka/historia/reports/Kursk battle game accuracy.md (local file, not a web source).
- Extremes of the requested set (from the tables in section 1): west Ketzin −36, Tangermünde −95; east Küstrin +87, Guben +91, Muskau +92; north Oranienburg +26, Oderberg +39; south Torgau −107, Muskau −108, Spremberg −105.
- The operation as a whole was 300 km wide and 100–220 km deep — [Берлинская наступательная операция](https://ru.wikipedia.org/wiki/Берлинская_наступательная_операция).

### Inferences (all of this section's recommendations are design inferences)
- **Frame A, recommended: east −100 to +95, north +45 to −112 → 195 × 157 km.** At 1 km per cell, 195 × 157 cells: cell x = 100 + east, cell y = 45 − north. Holds: Oder from Hohensaaten to the Neisse mouth, Neisse to Muskau, Küstrin, Seelow, Frankfurt, Cottbus, Spremberg, Zossen, Halbe, Potsdam, Ketzin, Beelitz/Ferch, Wittenberg, Torgau, and the Elbe at Schönhausen/Tangermünde. Off the frame, as edge markers: Stettin and the 2nd Belorussian Front (north-east edge, Schwedt at +60, +59), Bautzen/Görlitz/Dresden (south edge), Magdeburg (18 km off the west edge), Strehla/Riesa (the first Elbe contact, 18–23 km off the south edge).
- If the west third feels empty (nothing happens between −60 and −100 until May), trim the west edge to −60 (Brandenburg at −57) and mark the Elbe as an exit arrow: **155 × 157 km**.
- **Frame B, tighter: east −45 to +92, north +32 to −62 → 137 × 94 km.** At 0.7 km per cell about 196 × 134 cells. Holds Küstrin, Seelow, Frankfurt, Fürstenwalde, Zossen, Halbe, Baruth, Jüterbog (−58), Beelitz, Ferch, Potsdam, Ketzin, Nauen, Oranienburg, Bad Freienwalde. Loses Cottbus (−84), Forst, Spremberg, the Neisse south of Guben, Wittenberg and Torgau: Konev's tank armies would enter from the south edge on about 19–20 April and Torgau becomes a caption.
- **Areas that need magnifying.**
  1. *Central Berlin.* Reichstag, Kroll Opera, Moltke bridge, Brandenburg Gate, Chancellery, Potsdamer Platz, Air Ministry, Anhalter station and Weidendammer bridge all fall inside 1.5 × 2.5 km: two or three cells at 1 km. The whole "Zitadelle" between Spree and Landwehr canal is about 8 × 3.5 km, and the S-Bahn ring about 13 km east–west by 9 km north–south (from the station coordinates above). Suggest giving the area inside the S-Bahn ring about 5 times scale (roughly 60 × 45 cells) and the built-up city out to Spandau, Tegel, Marzahn, Köpenick and the Teltow canal (about 32 × 22 km) about 2 times, keeping the order of places exact.
  2. *Küstrin–Seelow.* Küstrin-Kietz to Seelow is 15 km and Seelow, Friedersdorf, Dolgelin and Werbig sit within 7 km of each other; the Oderbruch, the bluff and the three German lines back to Müncheberg (35 km in all) need about 2 times scale to show four days of fighting.
  3. *Halbe.* Halbe, Teupitz, Märkisch Buchholz, Teurow and Massow lie within 10 × 8 km; a mild 1.5–2 times helps but is optional.
- Magnifying Berlin in the middle of the frame pushes Potsdam, Zossen and Bernau outward; the least harmful compression is the empty country between Müncheberg and the city edge (+17 to +50) and between the Teltow canal and Zossen.
- **Uncertain or estimated coordinates.** Old Küstrin fortress town (estimate); the Oder and Neisse river points (interpolated); Friedrichshain flak tower (park centre); Interior Ministry (taken as the Swiss legation next door); all Berlin district centres (±1–2 km); the bridgehead trace and the Halbe pocket outline (reconstructed); river and canal courses between cited points (drawn by inference). Exact from article or OSM coordinates: Reichstag, Brandenburg Gate, Chancellery, Führerbunker, Moltke bridge, Zoo tower, Humboldthain tower, Tempelhof, Schulenburgring 2, Potsdamer Brücke, Weidendammer bridge, Charlottenbrücke, Spandau Citadel.
- Distances in sources that disagree with coordinates and should not be used for placement: "Seelow Heights 90 km east of Berlin" (68 km), "Zoo tower about 2 km from the Reichstag" (2.9 km), "Küstrin bridgehead 60 km from Berlin" (true only to the city boundary).

### Gaps
- Whether the engine handles non-uniform scale across one map, and its maximum size, was not checked (outside this task).
- The 1945 Berlin city boundary was not sourced; the "about 60 km to the city edge" reading and the 32 × 22 km built-up figure are from district coordinates.
- **Source limits.** Everything here comes from Wikipedia in English, German and Russian plus OpenStreetMap; the standard books (Beevor, Le Tissier, Ziemke, Erickson, Isaev) and the Soviet staff study were not read directly and are only reflected through those articles. Long articles were read in 100,000-character slices by a summarising tool and the last slice of four of them (en Battle of Berlin, en Battle in Berlin, ru Berlin operation, de Seelower Höhen) was not read, so some details present on those pages may be missing here. Polish-language sources were not consulted.
- Leads from general knowledge that I could **not** confirm in a fetched page and that should be checked before use: Küstrin bridgehead about 44 km wide and up to 10 km deep after the two halves were joined on 22 March; Küstrin fortress fell 29–30 March; Zhukov watched the attack from 8th Guards Army's post on the Reitwein Spur; the Hauptgraben ditch at the foot of the Heights stopped tanks on 16 April; Frankfurt an der Oder given up about 22–23 April; Oranienburg taken about 22–23 April; Potsdam fell 27 April; Brandenburg an der Havel taken 1 May; Steiner's group stood on the Finow and Ruppin canals north of Oranienburg; the first US–Soviet patrol contact was at Strehla/Leckwitz hours before Torgau.
