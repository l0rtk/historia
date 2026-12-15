# What the Historia (OpenRA "ra" mod) codebase can represent for a Battle of Stalingrad scenario

Scope: codebase survey of `/home/luka/historia` (branch state as of commit `5c96f0e850`). No web sources were used. Every "Source" is a file path inside the repo (line numbers will drift). Where a claim comes from my general knowledge of Red Alert art rather than a file, it is marked **(not verified in repo)**. Where a claim is my reasoning from code I read but did not run, it is in *Inferences*.

Method notes for the writer:
- Unit / structure tables were produced by parsing `mods/ra/rules/*.yaml` and `mods/ra/weapons/*.yaml`.
- Civilian building looks were verified by extracting the sprites with `./utility.sh ra --extract` + `--png` into the scratchpad and viewing a contact sheet (the repo was not modified).
- Font coverage was verified by parsing the `cmap` tables of the three shipped TTF files.
- Nothing was run in-game. No in-game or browser test was done.

Units of measure used below: speed = `Mobile.Speed` / `Aircraft.Speed` raw value (infantry default 54); HP raw (`Health.HP`); range `NcM` = N cells + M/1024; 25 ticks = 1 second at default speed.

---

## 1. Units: what exists, and what should stand in for 1942 things

### Takeaway
The mod has 13 usable combat infantry/support types, about 10 period-plausible vehicles, exactly one propeller fighter sprite (YAK), one bomber/transport sprite (BADR), and two usable river craft (PT gunboat, LST landing craft). There is no towed gun, no half-track, no machine-gun infantry, no sniper in the base mod (a sniper with its own sprite exists only inside the `fort-lonestar` map folder), and no German-looking art of any kind: both sides must share the same sprites and differ only by player colour and tooltip name.

### Cited Findings

**Infantry** — all in `mods/ra/rules/infantry.yaml`; base template `^Infantry` in `mods/ra/rules/defaults.yaml:320` (HP 2500 default, Armor None, Speed 54, Locomotor foot); `^Soldier` at `defaults.yaml:445` adds `TakeCover` (go prone under fire).

| Id (line) | In-game name | Weapon (file `mods/ra/weapons/`) | HP / speed | Notes |
|---|---|---|---|---|
| `E1` (71) | Rifle Infantry | `M1Carbine` (smallcaliber.yaml; range 5c0, reload 20, dmg 1000, 150% vs None armour) | 5000 / 54 | Has `Armament@GARRISONED` using `Vulcan` when inside a pillbox |
| `E1R1` (110) | veteran E1 variant (same sprite `E1`) | same | same | used for paratroopers |
| `E2` (124) | Grenadier | `Grenade` (ballistics.yaml; range 4c0, dmg 6000, 100% vs Wood) | 5000 / 68 | explodes on death (`UnitExplodeSmall`) |
| `E3` (171) | Rocket Soldier | `RedEye` (anti-air) + `Dragon` (anti-ground missile, 100% vs Heavy) | 4500 / 54 | targets air and ground |
| `E3R1` (221) | veteran E3 | same | same | |
| `E4` (235) | Flamethrower | `Flamer` (other.yaml; range 5c0, burst 15) | 4000 / 54 | |
| `E6` (279) | Engineer | none; `Captures`, `RepairsBridges` (infantry.yaml:304) | default / 54 | captures buildings, repairs bridges via bridge huts |
| `MEDI` (460) | Medic | `Heal` | 6000 / 49 | |
| `MECH` (503) | Mechanic | `Repair`; `Captures: Husk` | 8000 / 49 | can recover tank husks |
| `DOG` (1) | Attack Dog | `DogJaw` (infantry only) | 1800 / 100 | |
| `SPY`, `SPY.England` (326, 386) | Spy | `SilencedPPK` | — | disguise mechanics |
| `E7` (399) | Tanya | `Colt45` (range 7c0, dmg 10000 vs infantry), `Demolition` (C4) | 10000 / 68 | hero unit |
| `THF` (620) | Thief | none; cloak | 8000 / 72 | |
| `SHOK` (676) | Shock Trooper | `PortaTesla` | 5000 | tesla |
| `Zombie`, `Ant`, `FireAnt`, `ScoutAnt`, `WarriorAnt` (730–839) | monsters | melee / fireball | — | |
| `GNRL` (586) | General (civilian body, armed) | pistol via `^ArmedCivilian` | — | officer figure |
| `EINSTEIN`, `DELPHI`, `CHAN` (559–577) | named civilians | none | — | |
| `C1`–`C11`, `TECN`, `TECN2` (`mods/ra/rules/civilian.yaml:1–112`) | Civilians / Technician | some armed via `^ArmedCivilian` | — | sprites `C1`, `C2`, `c11` |
| `SNIPER`, `SNIPER.soviets` — **map-local only** (`mods/ra/maps/fort-lonestar/rules.yaml:276, 331`; sprite `mods/ra/maps/fort-lonestar/sniper.shp`, sequences in that folder's `sequences.yaml`, weapon `Sniper` in that folder's `weapons.yaml`) | Sniper | `Sniper` | 20000 / 54 | cloaks when still; targets infantry only; real, existing art that could be copied into a new map folder |

**Vehicles** — all in `mods/ra/rules/vehicles.yaml`.

| Id (line) | In-game name | Faction gate | Weapon | HP / armour / speed | Notes |
|---|---|---|---|---|---|
| `1TNK` (54) | Light Tank | Allies | `25mm` (reload 21, dmg 2500) | 23000 / Heavy / 113 | |
| `2TNK` (99) | Medium Tank | Allies | `90mm` (reload 50, dmg 4000, 115% vs Heavy) | 46000 / Heavy / 72 | husk `2TNK.Husk` |
| `3TNK` (148) | Heavy Tank | Soviet | `105mm` (burst 2, reload 70) — twin barrels | 60000 / Heavy / 64 | husk `3TNK.Husk` |
| `4TNK` (197) | Mammoth Tank | Soviet | `120mm` ×2 + `MammothTusk` missiles | 90000 / Heavy / 43 | self-repairs |
| `ARTY` (259) | Artillery | Allies | `155mm` (range 12c0, min 4c0, dmg 23000, inaccurate) | 10000 / Light / 72 | self-propelled gun sprite |
| `V2RL` (1) | V2 Rocket Launcher | Soviet | `SCUD` (missiles.yaml; range 10c0, min 4c0, reload 215, one rocket) | 20000 / Light / 72 | truck with single large rocket |
| `JEEP` (410) | Ranger | Allies | `M60mg` (burst 5) | 15000 / Light / 164 | `Cargo` 1 infantry |
| `APC` (460) | APC | Soviet | `M60mg` | 35000 / Heavy / 128 | tracked; `Cargo` 5 infantry |
| `FTRK` (698) | Mobile Flak | Soviet | `FLAK-23-AA` (range 8c0 vs air) + `FLAK-23-AG` (range 6c0 vs ground) | 15000 / Light / 113 | truck with AA gun; sprite `mods/ra/bits/ftrk.shp` |
| `TRUK` (558) | Supply Truck | both | none; `DeliversCash` 500; spawns `moneycrate` on death | 11000 / Light / 113 | sprite `mods/ra/bits/truk.shp` |
| `MNLY` (506) | Minelayer | both | lays `MINV` AT mines | 30000 / Heavy / 113 | |
| `HARV` (307), `MCV` (371) | Ore Truck, MCV | both | — | 60000 | economy units |
| `MGG` (584), `MRJ` (618) | Mobile Gap Generator, Radar Jammer | Allies | — | 22000 | |
| `TTNK` (655) | Tesla Tank | Russia | `TTankZap` | 40000 | |
| `DTRK` (750) | Demolition Truck | Ukraine | `MiniNuke` | 2800 | |
| `CTNK` (789) | Chrono Tank | Germany | `APTusk` | 40000 | |
| `QTNK` (834) | MAD Tank | Soviet | seismic (`MadTank` trait) | 90000 | |
| `STNK` (874) | Phase Transport | France | `APTusk.stnk`; cloak | 35000 | |

**Aircraft** — `mods/ra/rules/aircraft.yaml`.

| Id (line) | In-game name | Weapon | HP / speed | Notes |
|---|---|---|---|---|
| `YAK` (142) | Yak Attack Plane | `ChainGun.Yak` (strafing MG, ammo 18) | 6000 / 178 | propeller fighter; lands/rearms at `AFLD`; sprite `mods/ra/bits/yak.shp` |
| `MIG` (64) | MiG Attack Plane | `Maverick` missiles | 8000 / 223 | jet |
| `BADR` (1) | Badger (paratroop carrier) | none; `ParaDrop` (DropRange 4c0), `Cargo` MaxWeight 10, `RejectsOrders` | 40000 / 180 | `^NeutralPlane`; cannot land; used by paratrooper power and crate drops |
| `BADR.Bomber` (50) | Badger bomber (Image `badr`) | `ParaBomb` (superweapons.yaml; dmg 30000 gravity bombs) via `AttackBomber` | same | used by `AirstrikePower` |
| `U2` (435) | Spy Plane | none (`AttackBomber` camera run) | 200000 / 373 | jet |
| `TRAN` (219) | Chinook | — ; Cargo 8 | 14000 / 128 | helicopter |
| `HELI` (273), `HIND` (355), `MH60` (473) | Longbow, Hind, Black Hawk | missiles / chainguns | — | helicopters |
| `DRON` (552) | kamikaze drone (fork addition; commits `5004a9847c`…`383450a5eb`) | `DroneStrike` | 3000 / 180 | quadcopter |

**Ships** — `mods/ra/rules/ships.yaml`. Naval locomotor moves on `Water` only; landing craft on `Water` + `Beach` (`mods/ra/rules/world.yaml`, `Locomotor@NAVAL`, `Locomotor@LANDINGCRAFT`).

| Id (line) | In-game name | Weapon | HP / speed | Notes |
|---|---|---|---|---|
| `PT` (259) | Gunboat | `2Inch` cannon (range 5c512) + `DepthCharge` | 20000 / 142 | small armed boat |
| `LST` (220) | Transport | none | 40000 / 115 | `Cargo` Types Infantry, Vehicle; MaxWeight 5; locomotor `lcraft` |
| `DD` (105) | Destroyer | `Stinger` missiles (+AA) | 40000 / 92 | missile armament |
| `CA` (157) | Cruiser | `8Inch` ×2 (range 20c0) | 80000 / 44 | |
| `SS` (1), `MSUB` (50) | Submarine, Missile Sub | torpedoes / missiles | — | |

**Static defences usable as "units"** — `mods/ra/rules/structures.yaml`.

| Id (line) | Name | Weapon | Notes |
|---|---|---|---|
| `PBOX` (710) | Pillbox | fires garrisoned infantry's `garrisoned` armament through 6 ports (`AttackGarrisoned`); `Cargo` MaxWeight 1, `InitialUnits: e1` | holds one infantryman; an E3 inside gives rockets |
| `HBOX` (772) | Camo Pillbox | same, plus `Cloak` | |
| `GUN` (834) | Turret | `TurretGun` (range 6c512, dmg 6000) | fixed anti-tank gun turret |
| `AGUN` (609) | AA Gun | `ZSU-23` (range 10c0 vs air only) | needs power (`^DisableOnLowPowerOrPowerDown`) unless that is removed in map rules |
| `FTUR` (883) | Flame Tower | `FireballLauncher` | |
| `SAM` (928) | SAM Site | `Nike` missiles | |
| `TSLA` (565) | Tesla Coil | `TeslaZap` | |

**Mines**: `MINV` (anti-tank, `ATMine` dmg 40000) and `MINP` (anti-personnel) in `mods/ra/rules/misc.yaml:1, 13`.

**Support-power proxies already used by scripts** (`mods/ra/rules/misc.yaml:344–400`): `powerproxy.parabombs` (`AirstrikePower`, `UnitType: badr.bomber`), `powerproxy.paratroopers` (`ParatroopersPower`, `DropItems: E1,E1,E1,E3,E3`), `powerproxy.sonarpulse`. `AFLD` itself carries spy-plane, paratrooper and parabomb powers (`structures.yaml:1560–1625`).

### Recommended mapping (existing art only)

These are recommendations, i.e. inferences, not facts in the files. Renaming is done per map with a `Tooltip: Name:` override plus a map `.ftl` (pattern: `mods/ra/maps/fort-lonestar/map.yaml:472` `FluentMessages: ra|fluent/lua.ftl, map.ftl`).

| 1942 thing | Best stand-in | Why / caveat |
|---|---|---|
| Rifle infantry (German, Soviet, Romanian) | `E1` | only rifleman; sides differ by colour only |
| Machine gunners | no dedicated unit. Options: `E1` inside `PBOX` (fires `Vulcan`), or a map-rules clone of `E1` with weapon `M60mg`/`Vulcan` and the same sprite | clone needs YAML only, no art |
| Assault pioneers / sappers | `E4` (flamethrower) and `E2` (grenadier); `E6` for bridge repair / building capture | |
| Snipers (Zaitsev etc.) | `SNIPER` from `mods/ra/maps/fort-lonestar/` (copy `sniper.shp`, `snipericon.shp`, rules, sequence, weapon into the new map folder) | existing art, but map-local, not in the base mod |
| Anti-tank rifle / AT infantry | `E3` with `RedEye` (AA) armament removed in map rules | sprite is a bazooka man; anachronistic look |
| Anti-tank guns (Pak 38, ZiS-3) | `GUN` turret (static) | no towed/mobile AT gun art exists |
| T-34 | `2TNK` or `3TNK` | spec proposes heavy tank = T-34 (`docs/stalingrad-spec.md` §5); `3TNK` has two barrels, `2TNK` one **(sprite detail not verified in repo)** |
| KV-1 | `3TNK` if T-34 is `2TNK`; otherwise no separate sprite | only three conventional tank sprites exist (`1TNK`, `2TNK`, `3TNK`) and they must be shared by both sides |
| T-60 / T-70 | `1TNK` | |
| Panzer III | `1TNK` (spec proposal) | |
| Panzer IV | `2TNK` (spec proposal) | conflicts with using `2TNK` for T-34 unless both sides share it |
| StuG III | no turretless sprite. Closest: `ARTY` body or a `2TNK` clone | representational only |
| Field artillery | `ARTY` | self-propelled look; no towed gun art |
| Katyusha | `V2RL` | single big rocket, not a salvo; a map-rules weapon with `Burst` could imitate a salvo using existing projectile art |
| Nebelwerfer | `V2RL` (recoloured by owner) or `ARTY` | no distinct art |
| 88 mm Flak | `AGUN` (static AA only) + `GUN` for its anti-tank role; mobile: `FTRK` | `AGUN` cannot hit ground targets (`ZSU-23` ValidTargets AirborneActor) |
| Soviet AA | `AGUN`, `FTRK` | |
| Trucks / supply columns | `TRUK` | `DeliversCash`/money-crate behaviour should be stripped in map rules |
| Half-tracks / motorised infantry | `APC` (tracked, carries 5) or `JEEP` (carries 1) | |
| Ju 87 Stuka | `YAK` owned by Germany (strafing), or `BADR.Bomber` airstrike for the bombing effect | no dive-bomber art or behaviour |
| He 111 (23 Aug raid) | `BADR.Bomber` via `AirstrikePower` (`SquadSize` can be raised) | sprite is a post-war Tu-16 "Badger" **(not verified in repo)** |
| Ju 52 air supply | `BADR` flying over and paradropping crates (crates are `Parachutable`, `defaults.yaml:1228`; `CrateSpawner` already uses `DeliveryAircraft: badr`, `world.yaml`) | cannot land at an airfield |
| Il-2 | `YAK` | |
| Yak-1 | `YAK` | weapon cannot target aircraft (`ChainGun.Yak` ValidTargets are ground/water) — no air-to-air combat exists in the mod |
| Volga gunboats | `PT` | |
| Volga ferries / barges | `LST` (5 infantry or vehicles) | |
| Officers / commanders | `GNRL` | |
| Civilians / workers' militia | `C1`–`C10`, `TECN` | |

### Units to exclude as non-1942
`SHOK`, `TTNK`, `TSLA` (tesla); `CTNK`, `PDOX`, `STNK` (chrono/phase); `IRON` (iron curtain); `MSLO`, `DTRK` (nuclear); `TRAN`, `HELI`, `HIND`, `MH60` (helicopters) and `HPAD`; `MIG`, `U2` (jets); `DRON` (drone); `4TNK` (mammoth), `QTNK` (MAD tank); `MGG`, `MRJ`, `GAP` (gap/jammer); `SAM`, `E3`'s `RedEye` (guided missiles); `DD`, `MSUB`, `SS`, `CA` (missile destroyer, subs, cruiser — not river craft); `E7` (Tanya), `SPY`, `THF`; `Zombie`, all ants; `MCV`, `HARV`, `PROC`, `SILO`, `FACT` and all production (spec §2: no base building); `DOME`, `ATEK`, `STEK`, `FIX` (radar/tech/GPS); all `fakes.yaml` structures; `MEDI`/`MECH` are period-neutral and may stay. Sources: ids and names from the rule files listed above; exclusion list matches `docs/stalingrad-spec.md` §5.

### Inferences
- Because only three conventional tank sprites exist, a four-way distinction (T-34, KV-1, Pz III, Pz IV) is impossible without sharing sprites across sides; distinction must come from colour, name and stats.
- Disabling the exclusions needs only map `rules.yaml` (pattern `Buildable: Prerequisites: ~disabled`, used in `mods/ra/maps/soviet-01/rules.yaml`), and since the spec has no production at all, simply never spawning them is enough.
- Stat changes (e.g. a weaker Romanian rifleman, a T-34 with different HP) are map-rules YAML only: every unit is a list of traits and numbers (`docs/how-historia-works.md`, "One tank, start to finish").

### Gaps
- I did not render vehicle, aircraft or ship sprites, so statements about how they look (twin barrels, swept wings) are from general Red Alert knowledge, not from the repo.
- Exact HP/speed of units that inherit defaults without overriding (e.g. `E6`) were not expanded; `./utility.sh ra --resolved-rules` would give them.

---

## 2. Buildings, civilian structures, fortifications, ruins

### Takeaway
There is enough existing art for a schematic city: a grey multi-storey block (`RUSHOUSE`) that is a near-ideal Pavlov's House / apartment block, a church, about ten houses and barns, industrial-looking base buildings for the three factories, oil structures, an airfield, pillboxes, sandbags, barbed wire, tank traps, destroyable and engineer-repairable bridges, craters and scorch marks. There is no railway art, no grain-elevator-like tower, no trenches, no rubble tiles, and no building garrisoning except the one-man pillbox.

### Cited Findings

**Civilian buildings** (`mods/ra/rules/civilian.yaml`; template `^CivBuilding` at `mods/ra/rules/defaults.yaml:913` → `^TechBuilding` at 846: HP 40000, Armor Wood, tooltip "Civilian Building", `FrozenUnderFog`, player-palette remap). Sprites in `mods/ra/sequences/decorations.yaml:410+`; each has `idle` and `damaged-idle` frames. Looks below were checked on a rendered contact sheet.

| Id (line) | Footprint | What the sprite shows (verified by rendering) | Tileset art |
|---|---|---|---|
| `V01` (215) | 2×2 | white church with steeple; damaged = roofless ruin. Tooltip "Church" | `.tem` + `.sno` |
| `V02` (233) | 2×2 | two long low houses; damaged = burnt shells | tem + sno |
| `V03` (247) | 2×2 | large two-storey house plus annex; damaged = heavy ruin with rubble | tem + sno |
| `V04` (261) | 2×2 | one white house; damaged = on fire | tem + sno |
| `V05` (275) | 2×1 | small red house + shed | tem + sno |
| `V06` (284) | 2×1 | red barn with fence; damaged = collapsed | tem + sno |
| `V07` (293) | 2×1 | house with fence | tem + sno |
| `V08`–`V11` (302–317) | 1×1 | small hut / yellow house / red-roofed house / shack; damaged versions are ruins | tem + sno |
| `V12`, `V13` (322, 325) | 1×1 | haystacks (tooltip switches to igloo name on SNOW via `GrantConditionOnTileSet`, `defaults.yaml:941`) | |
| `V14`–`V18` (328–348) | 1×1 | crop fields (wheat, etc.), non-targetable (`^CivField`) | |
| `V19` (353), `V19.Husk` (364) | 1×1 | oil pump; leaves a burning husk | `v19.shp` |
| `V20`–`V37` (784–904) | various | desert-style buildings (`^DesertCivBuilding`, `defaults.yaml:1202`); `V25` is a desert church | DESERT art only |
| `RUSHOUSE` (921) | 1×2 | **grey multi-storey apartment block**; damaged = gutted block | `mods/ra/bits/rushouse.shp` (tileset-independent) |
| `ASIANHUT` (931) | 1×1 | small red-roofed hut | `bits/asianhut.shp` |
| `SNOWHUT` (936) | 1×2 | snow-roofed wooden cabin with smoking chimney | `bits/snowhut.shp` |
| `WINDMILL` (958) | 1×1 | animated windmill | `bits/windmill.shp` |
| `LHUS` (946) | 1×1 | animated lighthouse | `bits/lhus.shp` |
| `RICE` (916) | field | rice paddy | `bits/rice.tem` |

`RequireTilesets`/`ExcludeTilesets` under `MapEditorData` are read only by the map editor's actor palette (`OpenRA.Mods.Common/Widgets/Logic/Editor/ActorSelectorLogic.cs:94–97`); the only other reader found was palette code.

**Tech / neutral structures** (`civilian.yaml`):

| Id (line) | Name | Footprint | Look (verified by rendering where noted) |
|---|---|---|---|
| `FCOM` (127) | Forward Command | 2×3 | brown/yellow bunker-like HQ (rendered); `Capturable` |
| `HOSP` (176) | Hospital | 2×2 | grey block with a cross on the roof (rendered); `Capturable`; heals infantry of owner (`ChangesHealth@HOSPITAL`, `defaults.yaml:384`) |
| `MISS` (436) | Communications Center | 3×3 | three silver domes (rendered) — modern look; `Capturable` |
| `BIO` (484) | Biological Lab | 2×2 | lab with tanks and chimneys (rendered); `Capturable` |
| `OILB` (518) | Oil Derrick | 2×2 | derrick + two yellow storage tanks (rendered); `Capturable`, `CashTrickler`, explodes |
| `BARL`, `BRL3` (383, 405) | Explosive Barrel(s) | 1×1 | fuel drums; `BarrelExplode` |
| `AMMOBOX1–3` (427–433) | Ammo Box | 1×1 | |
| `CTFLAG` (`misc.yaml:447`) | Flag | 1×1 | flag on a pole (`bits/ctflag.shp`) |
| `RAILMINE` (`misc.yaml:287`) | Abandoned Mine | 2×1 | mine entrance (`bits/railmine.tem/.sno`) — the only thing with "rail" in its name; it is a mine adit, not railway track |

**Base structures usable as scenery/landmarks** (`mods/ra/rules/structures.yaml`; all `Capturable` by engineers through `^Building`, `defaults.yaml:729–771`):

| Id (line) | Name | Footprint | Suggested use |
|---|---|---|---|
| `WEAP` (1039) | War Factory | 3×3 | Tractor Factory (it literally built tanks; STZ produced T-34s) |
| `FACT` (1152) | Construction Yard | 3×4 | Barrikady (largest industrial sprite; has crane) |
| `PROC` (1266) | Ore Refinery | 3×4 | Red October steelworks (furnace/chimney look **not verified in repo**) |
| `POWR` (1650), `APWR` (1690) | Power Plant, Advanced Power Plant | 2×3, 3×3 | power station (StalGRES), factory outbuildings; have chimney stacks **(not verified in repo)** |
| `SILO` (1351) | Silo | 1×1 | small storage; the nearest thing to a grain store, but tiny |
| `BARR` (1767), `TENT` (1935) | Soviet / Allied Barracks | 2×3 | barracks, HQs |
| `KENN` (1856) | Kennel | 1×1 | small hut |
| `AFLD` (1490) | Airfield | 3×2 | Pitomnik / Gumrak; `Reservable`, YAK lands and rearms here |
| `SYRD` (269), `SPEN` (124) | Naval Yard, Sub Pen | 3×3 on water | Volga landing stage / ferry pier |
| `DOME` (659) | Radar Dome | 2×3 | exclude (radar dish) |
| `FIX` (2030) | Service Depot | 3×3 | repair area |
| `HOSP` | Hospital | 2×2 | field hospital |

Death art: `FACT`, `PROC`, `POWR`, `APWR` have a `dead` sequence shown by `WithDeathAnimation` (`structures.yaml:1250, 1322, 1686, 1726`; `mods/ra/sequences/structures.yaml:87, 119, 171, 197`). It is an animation, not a persistent ruin.

**Walls and obstacles** (`structures.yaml:2081–2197`, template `^Wall` at `defaults.yaml:796`): `SBAG` Sandbag Wall (HP 15000), `FENC` Wire Fence, `BRIK` Concrete Wall (HP 40000), `CYCL` Chain-Link Barrier, `BARB` Barbed-Wire Fence, `WOOD` Wooden Fence. Decorations (`mods/ra/rules/decoration.yaml`): `TANKTRAP1`, `TANKTRAP2` (362, 374; steel hedgehog, rendered), `UTILPOL1/2` utility poles (344, 353), `ROCK1–7` (302–338), `BOXES01–09` (216–240, interior art), trees `T01–T17`, `TC01–TC05` (burn into `*.Husk` tree stumps, `husks.yaml:289+`), `ICE01–05` ice floes (243–292, `.sno` art).

**Bridges** (`civilian.yaml:565–780`; templates `^Bridge`, `^ExplosiveBridge` at `defaults.yaml:1144, 1168`; layer `LegacyBridgeLayer` in `world.yaml`):

| Actor | Tile template | Tilesets that contain the template |
|---|---|---|
| `BR1`, `BR2`, `BR3` (long bridge ends and repeatable middle) | 235, 238, 241 | TEMPERAT, SNOW, DESERT |
| `BRIDGE1`, `BRIDGE2` (short, diagonal) | 131, 133 | TEMPERAT, SNOW |
| `SBRIDGE1–4` (small) | 520, 531, 523, 527 | TEMPERAT only (`bits/sbridge*.tem`) |
| `BRIDGE3`, `BRIDGE4` | 620, 624 | DESERT only |

Bridges have 100000 HP, Concrete armour, need force-fire to target, and explode in stages. `BRIDGEHUT` / `BRIDGEHUT.small` (762, 773) carry `LegacyBridgeHut`; `E6` has `RepairsBridges` (`infantry.yaml:304`), so an engineer walking into the hut repairs a destroyed bridge. `mods/ra/maps/desert-shellmap/rules.yaml` shows making bridges indestructible (`^Bridge: DamageMultiplier: Modifier: 0`).

**Garrisoning**: the only garrison in the mod is `PBOX`/`HBOX` = `Cargo` (MaxWeight 1) + `AttackGarrisoned` with six fire ports (`structures.yaml:710–775`); infantry carry matching `Armament@GARRISONED` entries named `garrisoned` (`infantry.yaml`, E1/E2/E3/E4/E7/SHOK). The trait itself is generic: "Cargo can fire their weapons out of fire ports" (`OpenRA.Mods.Common/Traits/Attack/AttackGarrisoned.cs`). No civilian building has it.

**Husks, craters, fire**:
- Vehicle wrecks: `2TNK.Husk`, `3TNK.Husk`, `4TNK.Husk`, `HARV.*Husk`, `MCV.Husk`, `MGG.Husk`, `TRAN.Husk1/2` (`mods/ra/rules/husks.yaml:1–125`); placeable as map actors; decay via `ChangesHealth` (`defaults.yaml:1079`).
- Smudges: `SmudgeLayer@SCORCH` (sequence `scorches`, with flames) and `SmudgeLayer@CRATER` (sequence `craters`, with smoke) in `mods/ra/rules/world.yaml`; `SmudgeLayerInfo.InitialSmudges` lets a map pre-place them per cell (`OpenRA.Mods.Common/Traits/World/SmudgeLayer.cs:59–75, 140`). Explosions add more at runtime.
- Fire/smoke overlays: `WithDamageOverlay` on damaged vehicles/buildings, burning trees (`defaults.yaml:984–1004`), `FLARE` smoke actor (`misc.yaml:219`), fire image used as `WithIdleOverlay` in `mods/ra/maps/desert-shellmap/rules.yaml` (`TRAN.Husk2`).
- Pre-damaged buildings: map actors accept a `Health:` percentage (e.g. `Health: 12` in shipped `map.yaml` files), which selects the `damaged-idle` ruin frame.
- Debris terrain tiles exist (category "Debris": 42 templates in TEMPERAT, 24 in SNOW; TEMPERAT has extra `deca–dech`, `hill01`, `sh57–64` that SNOW lacks).

### Recommended mapping (inference)

| Landmark / feature | Suggested build |
|---|---|
| Tractor Factory, Barrikady, Red October | `WEAP`, `FACT`, `PROC` (+ `POWR`/`APWR`/`SILO` around them), production traits and power stripped in map rules, named by tooltip |
| Grain elevator | no good match. Options: `APWR`, or `RUSHOUSE` cluster, or `SILO` group; flag as a compromise |
| Central railway station | no railway art. `FCOM` or `TENT` with a label; tracks cannot be drawn (road tiles are the only linear feature) |
| Univermag department store (Paulus HQ) | `HOSP` or `FCOM` |
| Pavlov's House, apartment blocks | `RUSHOUSE` (1×2 grey block, damaged frame = gutted) |
| Churches | `V01` |
| Workers' settlements / villages on the steppe | `V02`–`V11`, `SNOWHUT`, `WINDMILL`, fields `V14–V18`, haystacks |
| Oil tanks on the Volga bank | `OILB` (has two tanks), `BARL`/`BRL3`, `V19` |
| Airfields (Pitomnik, Gumrak) | `AFLD` |
| Kalach bridge, Don bridges | `BR1/BR2/BR3` long bridge or `BRIDGE1/2` (both exist in SNOW and TEMPERAT) + `BRIDGEHUT` |
| Volga crossings / ferry points | no pontoon art. Use beach tiles + `LST`; optional `SYRD`/`SPEN` as a pier |
| Bunkers, pillboxes | `PBOX`, `HBOX`, `GUN` |
| Trenches | none. Substitute `SBAG` lines |
| Barbed wire, obstacles | `BARB`, `FENC`, `TANKTRAP1/2`, `MINV`/`MINP` |
| AA positions | `AGUN` |
| Ruined city after 23 Aug | swap or damage buildings to their `damaged-idle` frame from Lua (`actor.Health = …`), pre-placed `InitialSmudges`, tank husks, burning trees, Debris tiles |
| Mamayev Kurgan | cliff templates forming a plateau (no height in RA terrain; see §3) plus label actor |

### Inferences
- Civilian buildings could be made garrisonable by adding `Cargo` + `AttackGarrisoned` in map rules, since both traits are generic and infantry already have `garrisoned` armaments. This is YAML only but untested; port offsets would have to be set per building.
- A destroyed civilian building simply disappears (only `V19` spawns a husk). A lasting ruin can be had by making landmark buildings unkillable below a threshold (`DamageMultiplier` with a condition from `GrantConditionOnDamageState`) so they stay in their `damaged-idle` frame; this is YAML only, untested.
- `RUSHOUSE`, `WINDMILL`, `LHUS`, `ASIANHUT` are marked `RequireTilesets: TEMPERAT` but use `.shp` art, so they should render on SNOW when placed by a script or a generated `map.yaml`; only the editor hides them.
- `V01–V11` have separate `.sno` art (snow on roofs) selected automatically by tileset (`TilesetFilenames` in `sequences/decorations.yaml`).

### Gaps
- Not rendered: `WEAP`, `FACT`, `PROC`, `POWR`, `APWR`, `SILO`, `AFLD`, `SYRD`, wall pieces, bridges, husks, desert `V20–V37`. Their described looks are from general knowledge.
- Whether a civilian building owned by a combatant player counts for `MustBeDestroyed`/victory was not traced (`soviet-01/rules.yaml` adds `MustBeDestroyed` to `^CivBuilding`, implying it is absent by default).

---

## 3. Terrain, tilesets, winter and visual effects

### Takeaway
Four tilesets exist; SNOW and TEMPERAT both have complete water, shore, river, cliff, road and long-bridge sets, so either can carry the whole map. The tileset is fixed when the map loads and cannot change mid-game. Winter can be approximated at runtime with a Lua-controlled screen tint (works today), while turning falling snow on at a chosen date needs a very small C# addition because the snow overlay is toggled by a condition on the world actor that Lua cannot grant.

### Cited Findings
- Tilesets: `mods/ra/tilesets/temperat.yaml` (Id TEMPERAT, 308 templates), `snow.yaml` (SNOW, 264), `desert.yaml` (DESERT, 271), `interior.yaml` (INTERIOR, 142).
- Terrain types in TEMPERAT, SNOW and DESERT (identical lists): `Beach, Bridge, Clear, Gems, Ore, River, Road, Rock, Rough, Tree, Wall, Water` (`snow.yaml:8–62`). INTERIOR has only `Clear, ClearNoSmudges, Gems, Ore, Tree, Wall`.
- Template categories, count per tileset:

| Category | TEMPERAT | SNOW | DESERT |
|---|---|---|---|
| Beach (shore) | 54 | 54 | 43 |
| Water Cliffs | 52 | 44 | 52 |
| Cliffs | 42 | 42 | 42 |
| Road | 45 | 45 | 45 |
| River | 21 | 21 | 28 |
| Bridge | 48 | 30 | 30 |
| Debris | 42 | 24 | 26 |
| Terrain (clear, water) | 4 | 4 | 5 |

- SNOW lacks only the small bridges (templates 520–531) and some debris/decoration tiles relative to TEMPERAT; it has the long bridge (235/238/241) and `bridge1/2` (131/133).
- Passability (`mods/ra/rules/world.yaml`, `Locomotor@*`): foot, wheeled and tracked list `Clear, Rough, Road, Bridge, Ore, Gems, Beach`; naval lists `Water` only; `lcraft` lists `Water` and `Beach`. `River`, `Rock`, `Tree`, `Wall` appear in no locomotor, so they block all ground and naval movement. Speeds: wheeled 50% on Rough/Beach and 125% on Road; tracked 88% on Rough/Beach and 125% on Road; infantry 89% Rough, 111% Road.
- River templates (SNOW `rv01–rv15`, `rc01–04`, `falls1/2`, ids 112–127, 229–234) are made of `River`, `Rock`, `Rough` and a few `Clear` cells (counted from `snow.yaml`).
- Open water is template 1 (`w1`, 1×1) and 2 (`w2`, 2×2), terrain `Water`; clear ground is template 255 (`clear1`, `PickAny: True`, multiple variants) (`snow.yaml:69–139`).
- The grid is flat: `MapGrid: Type: Rectangular` (`mods/ra/mod.yaml:264`); height data is only written when `Grid.MaximumTerrainHeight > 0` (`OpenRA.Game/Map/Map.cs:722`).
- Tileset is a map field read once at load: `Rules = Ruleset.Load(modData, this, Tileset, …)` and `Sequences = new SequenceSet(this, modData, Tileset, …)` (`OpenRA.Game/Map/Map.cs:461–473`). No Lua global exposes it.
- `WeatherOverlay` ("Adds a particle-based overlay") is a `ConditionalTrait` on the world actor with `FadeInTicks`/`FadeOutTicks` (default 1000) "once the trait becomes enabled/disabled", `ParticleDensityFactor`, wind, colours (`OpenRA.Mods.Common/Traits/World/WeatherOverlay.cs:22–86`). Snow configuration example: `mods/ra/maps/snow-town/rules.yaml` (white particle colours, `TintPostProcessEffect` Red 0.9, Green 0.9, Blue 1.0, Ambient 1.2). Rain + lightning example: `mods/ra/maps/fort-lonestar/rules.yaml:9–28`. Also used in `a-nuclear-winter`, `shattered-mountain`.
- Lua `Lighting` global: `Lighting.Red/Green/Blue/Ambient` get/set the world's `TintPostProcessEffect` (no-ops if the trait is absent), and `Lighting.Flash(type, ticks)` triggers a named `FlashPostProcessEffect` (`OpenRA.Mods.Common/Scripting/Global/LightingGlobal.cs:19–66`). Used at `mods/ra/maps/fort-lonestar/fort-lonestar.lua:193`.
- Other post-process/palette traits present: `FlashPostProcessEffect@NUKE` and `MenuPostProcessEffect` in `mods/ra/rules/palettes.yaml:77, 94`; `TintPostProcessEffect` in several maps (`chernobyl`, `desert-rats`, `infiltration`); `TerrainLighting` / `TerrainLightSource` (localised lights) exist in `OpenRA.Mods.Common/Traits/World/TerrainLighting.cs` and `Traits/TerrainLightSource.cs` but no ra map was found using them; `ScreenShaker` in `world.yaml`.
- Conditions on the world actor: Lua can grant conditions only to ordinary actors (`ConditionProperties.cs:34`) and player actors (`PlayerConditionProperties.cs:33`) that list an `ExternalCondition`. The world actor is created with an empty init dictionary (`OpenRA.Game/World.cs:203`) and no script global hands it out; among world-level traits only `WeatherOverlay` and `ActorSpawnManager` are conditional and none grants a condition.
- `GrantConditionOnTerrain` (condition while standing on listed terrain types), `DamagedByTerrain` and `GrantConditionOnTileSet` exist (`OpenRA.Mods.Common/Traits/Conditions/`, `Traits/DamagedByTerrain.cs`).

### Inferences
- The Volga must be painted as `Water` (sea) tiles with Beach shore templates if gunboats and ferries are to sail on it; the narrow `River` templates are impassable scenery and suit the Don, crossed only at bridges. Beach cells are the natural ferry landing points because `LST` can enter Beach.
- Mamayev Kurgan and the high west bank can only be drawn with Cliff / Water Cliff templates as impassable edges; there is no elevation, so "holding the hill" has no line-of-sight or range bonus unless a condition-based bonus is added (e.g. `GrantConditionOnTerrain` + `RangeMultiplier`, YAML only, untested).
- A summer-to-winter change cannot swap ground art. The practical choices are (a) SNOW tileset for the whole battle with a warm tint (raise Red/Green) until November, then neutral/blue tint, or (b) TEMPERAT with a cold white-blue tint from November. Both are doable from Lua today via `Lighting.*`, provided the map rules add `TintPostProcessEffect`.
- Snowfall starting in November: `WeatherOverlay: RequiresCondition: winter` is expressible in YAML, but nothing can grant `winter` on the world actor from Lua. A few lines of C# (a Lua binding or a world trait that grants a condition) would close this. Without code, snow particles are all-or-nothing for the whole game.
- "Frozen Volga becomes crossable" is not supported: terrain passability is static, and Lua has no binding to repair or raise a bridge. `ICE01–05` floes are visual only.

### Gaps
- I did not check whether `WeatherOverlay` and `TintPostProcessEffect` are implemented in the browser renderer (`OpenRA.Web/WebGraphics.cs`); post-process passes may behave differently there.
- `RUSHOUSE` etc. on SNOW was not test-loaded.

---

## 4. Map limits, map format, programmatic map generation

### Takeaway
A 160×120 map is well inside what ships today (largest maps are 192×192, 204×161 and 218×146). A map is a folder with a text `map.yaml` and a small binary `map.bin` whose layout is fully visible in `Map.cs`, so a script can write both directly; there is no command-line "create map" command, but the repo does contain a C# procedural generator and a `--map refresh` utility that re-saves a map and regenerates its preview.

### Cited Findings
- Largest shipped maps (parsed from every `map.yaml`): `shuriken-island` 192×192 (TEMPERAT), `europe.oramap` 204×161 (TEMPERAT), `countercross.oramap` 218×146 (SNOW), `outdoor-trails` 162×162, `intervention` 160×160. Tileset use across 141 maps: TEMPERAT 71, SNOW 53, DESERT 12, INTERIOR 5.
- Map folder contents: `map.yaml`, `map.bin`, `map.png`, plus optional `rules.yaml`, `weapons.yaml`, `sequences.yaml`, `*.lua`, `map.ftl`, sounds, sprites (e.g. `mods/ra/maps/fort-lonestar/`).
- `map.yaml` field order (`OpenRA.Game/Map/Map.cs:160–181`): `MapFormat` (current 12, minimum supported 11), `RequiresMod`, `Title`, `Author`, `Tileset`, `MapSize`, `Bounds`, `Visibility`, `Categories`, optional `LockPreview`, `Players`, `Actors`, then optional `Rules`, `FluentMessages`, `Sequences`, `Weapons`, `Voices`, `Music`, `Notifications`. Example header: `mods/ra/maps/soviet-01/map.yaml:1–20` (`Visibility: MissionSelector`, `Categories: Campaign`); shellmap uses `Visibility: Shellmap` (`desert-shellmap/map.yaml`).
- Actor entries: `ActorN: <type>` with `Location: x,y`, `Owner: <player>`, optional `Facing`, `Health` (percent), `SubCell`, stance etc. (`mods/ra/maps/fort-lonestar/map.yaml:69+`). Named actors (e.g. `Paradrop1: waypoint`) become Lua globals (used throughout `desert-shellmap.lua`).
- `map.bin` layout (`OpenRA.Game/Map/Map.cs:28–58` reader, `708–765` writer): byte format = 2; uint16 width; uint16 height; uint32 tiles offset (= 17); uint32 heights offset (0 for RA, no height); uint32 resources offset (= 3·W·H + 17); then tiles as **column-major** (`for i in width { for j in height }`) records of uint16 template id + uint8 tile index within the template; then resources as uint8 type + uint8 density per cell in the same order. All little-endian (`BinaryWriter`).
- Utility commands (names collected from `OpenRA.Mods.Common/UtilityCommands/`, `OpenRA.Mods.Cnc/UtilityCommands/`): `--map (refresh|unpack|repack) [regex]` — refresh "reformat map.yaml and regenerate the preview" (`MapCommand.cs`); `--resize-map <map> <width> <height>` (`ResizeMapCommand.cs`); `--update-map`; `--map-hash`; `--map-rules`; `--check-yaml`; `--check-missing-sprites`; `--fuzz-map-generator` (`FuzzMapGeneratorCommand.cs`); `--import-ra-map`, `--import-td-map`, `--import-ts-map`, `--import-d2k-map` (legacy map importers); `--lua-docs`, `--emmy-lua-api` (generate Lua API docs); `--docs` (trait docs); `--resolved-rules`, `--resolved-weapons`, `--resolved-sequences`; `--extract`, `--png`, `--shp`, `--remap`, `--dump-sheets`.
- Invocation: `./utility.sh ra <command>` runs `bin/OpenRA.Utility.dll` (`utility.sh`); it worked in this checkout for `--extract` and `--png` (needs `export PATH=$HOME/.dotnet:$PATH`, per `AGENTS.md`).
- Procedural generators: `ClassicMapGenerator@classic` (Tilesets DESERT, SNOW, TEMPERAT; parameters for water, mountains, forests, roads, civilian buildings, symmetry) and `ClearMapGenerator@clear` in `mods/ra/rules/map-generators.yaml:1, 484`; code in `OpenRA.Mods.Common/Traits/World/ClassicMapGenerator.cs`, `ClearMapGenerator.cs`, `MapGeneratorBase.cs`, helpers in `OpenRA.Mods.Common/MapGenerator/` (`Terraformer.cs`, `TilingPath.cs`, `MultiBrush.cs`, …). UI entry points: `Widgets/Logic/MapGeneratorLogic.cs` and the editor's `Widgets/Logic/Editor/MapGeneratorToolLogic.cs`.
- In-game map editor exists (`EditorWorld` in `world.yaml`, with `TilingPathTool`, `MarkerLayerOverlay`, `EditorActorLayer`); new maps are created as `new Map(modData, terrain, new Size(width + 2, height + 2))` (`Widgets/Logic/Editor/NewMapLogic.cs:60–67`), i.e. a one-cell border outside `Bounds`.
- `Bounds: x,y,w,h` restricts the playable/visible area inside `MapSize` (e.g. soviet-01: MapSize 128,128, Bounds 32,47,32,38).

### Inferences
- No hard maximum size was found in the code read; width/height are stored as uint16 in `map.bin`. "Practical" maximum is a performance question; 218×146 ships, so 160×120 (19,200 cells) is modest.
- A Python script can emit a valid map: write `map.yaml` by hand, write `map.bin` with template 255 (clear) / 1 (water) for a first pass, then place multi-cell templates (shore, cliffs, roads, rivers, bridges) by writing each cell's template id and its index within the template. Then run `./utility.sh ra --map refresh <regex>` to normalise the YAML and create `map.png`, and `--check-yaml` to lint.
- Hand-writing coherent shorelines and cliffs tile by tile is the hard part: the templates must be combined correctly. The repo's own `Terraformer`/`TilingPath` code solves this in C#, and the editor's `TilingPathTool` does it interactively. A realistic route is: generate the skeleton (water/land, actors, waypoints) by script, then finish coasts and cliffs in the built-in editor, or write a small C# utility command that calls the existing tiling code.
- The schematic scale in the spec (about 200 km across) on 160 cells means roughly 1.25 km per cell, so the city strip is only a few dozen cells long.

### Gaps
- Whether `map.png` is mandatory for a map to load was not checked (every shipped map has one; `--map refresh` generates it).
- The exact per-template tile index layout for multi-cell templates was not documented here beyond "index within template"; the tileset YAML `Tiles:` lists give it.
- `--fuzz-map-generator` arguments were not read in detail; it is a test harness, not a map writer, as far as its name and exception-reporting code show.
- Editor size limits in chrome were not found.

---

## 5. Lua scripting API for a calendar-driven battle

### Takeaway
The Lua API covers almost everything the spec needs: timers, reinforcements by ground/sea/air/paradrop, actor creation with arbitrary init values, attack-move/hunt/patrol/stance orders, ownership change, area queries and footprint triggers, objectives with win/lose, lobby-option dropdowns, top-of-screen text, chat-style messages, floating text, radar pings, camera position, screen tint and scripted airstrikes/paradrops. It does not offer pause or game-speed control, smooth camera pans, zoom, per-actor text labels, bridge repair, or world-actor conditions.

### Cited Findings
Globals (`OpenRA.Mods.Common/Scripting/Global/*.cs`; `--lua-docs` can regenerate the full reference):
- `Trigger` (`TriggerGlobal.cs`): `AfterDelay`, `OnIdle`, `OnDamaged`, `OnKilled`, `OnAllKilled`, `OnAnyKilled`, `OnProduction`, `OnPlayerWon`, `OnPlayerLost`, `OnObjectiveAdded/Completed/Failed`, `OnAddedToWorld`, `OnRemovedFromWorld`, `OnAllRemovedFromWorld`, `OnCapture(actor, fn(self, captor, oldOwner, newOwner))`, `OnKilledOrCaptured`, `OnAllKilledOrCaptured`, `OnEnteredFootprint`, `OnExitedFootprint`, `RemoveFootprintTrigger`, `OnEnteredProximityTrigger`, `OnExitedProximityTrigger`, `RemoveProximityTrigger`, `OnPassengerEntered/Exited`, `OnDiscovered`, `OnPlayerDiscovered`, `OnInfiltrated`, `OnSold`, `OnSupportPowerActivated`, `OnTimerExpired`, `Clear`, `ClearAll`.
- Script entry points: global functions `WorldLoaded` and `Tick` (called every game tick) (`OpenRA.Game/Scripting/ScriptContext.cs:228, 279`).
- `DateTime` (`DateTimeGlobal.cs`): `GameTime` (world tick), `Seconds(n)`, `Minutes(n)`, real-clock `CurrentYear/Month/Day/Hour/Minute/Second`, `IsHalloween`, `TimeLimit` (get/set, in ticks), `TimeLimitNotification`.
- `Reinforcements` (`ReinforcementsGlobal.cs:75–127`): `Reinforce(owner, actorTypes, entryPath, interval=25, actionFunc)` — "Supports ground-based, naval and air units"; `ReinforceWithTransport(owner, transportType, cargoTypes, entryPath, exitPath, actionFunc, exitFunc, dropRange)` — "transport can be a ground unit (APC etc.), ships and aircraft"; returns transport and cargo.
- `Actor` (`ActorGlobal.cs:96–180`): `Create(type, addToWorld, initTable)` (init keys are any `*Init`, e.g. `Owner`, `Location`, `Facing`; `desert-shellmap.lua` uses `{ Owner = Allies, Facing = Angle.North }`), `BuildTime`, `CruiseAltitude`, `Cost`.
- `Map` (`MapGlobal.cs:39–164`): `ActorsInCircle(pos, radius, filter)`, `ActorsInBox(topLeft, bottomRight, filter)`, `ActorsInWorld`, `ActorsWithTag(tag)`, `NamedActors`, `NamedActor(name)`, `IsNamedActor`, `TopLeft`, `BottomRight`, `RandomCell`, `RandomEdgeCell`, `ClosestEdgeCell`, `ClosestMatchingEdgeCell`, `CenterOfCell`, `TerrainType(cell)`, `IsSinglePlayer`, `IsPausedShellmap`, `LobbyOption(id)`, `LobbyOptionOrDefault(id, fallback)`.
- `Camera.Position` get/set = viewport centre (`CameraGlobal.cs:22–27`; setter calls `Viewport.Center`). It is the only camera member.
- `UserInterface.SetMissionText(text, color)` — "Displays a text message at the top center of the screen"; writes to label `MISSION_TEXT` under `INGAME_ROOT` (`UserInterfaceGlobal.cs:26–34`; widget at `mods/common/chrome/ingame.yaml:33`). `UserInterface.GetFluentMessage(key, args)` resolves `.ftl` keys.
- `Media` (`MediaGlobal.cs`): `DisplayMessage(text, prefix="Mission", color)`, `DisplayMessageToPlayer`, `DisplaySystemMessage`, `FloatingText(text, position, duration=30, color)` — "Display a text message at the specified location", `PlaySpeechNotification`, `PlaySoundNotification`, `PlaySound(file)`, `PlayMusic`, `SetBackgroundMusic`, `StopMusic`, `PlayMovieFullscreen`, `PlayMovieInRadar`, `Debug`.
- `Radar.Ping(player, position, color, duration=750)`; `Beacon.New(owner, position, duration=750, showRadarPings=true)`.
- `Lighting.Red/Green/Blue/Ambient`, `Lighting.Flash` (see §3).
- `Player.GetPlayer(name)`, `Player.GetPlayers(filter)`; `Utils` (`Do`, `Any`, `All`, `Where`, `Take`, `Skip`, `Concat`, `Random`, `Shuffle`, `ExpandFootprint`, `RandomInteger`, `FormatTime`); `HSLColor`, `CPos`, `CVec`, `WPos`, `WVec`, `WDist`, `Angle`.

Actor properties (`OpenRA.Mods.Common/Scripting/Properties/*.cs`):
- General (`GeneralProperties.cs`): `Owner` (get/**set** → `Self.ChangeOwner`, lines 54–66), `Type`, `IsInWorld`, `IsDead`, `IsIdle`, `Location`, `CenterPosition`, `Facing`, `Stance` (get/set: parsed into `UnitStance`, line 148), `TooltipName`, `Flash`, `Teleport`, `CallFunc`, `Wait`, `Destroy`, `Stop`, `AddTag/RemoveTag/HasTag`, `HasProperty`, `EffectiveOwner`.
- Combat: `Hunt()`, `AttackMove(cell)`, `Patrol(waypoints, loop, wait)`, `PatrolUntil`, `Attack(target)`, `CanTarget`, `Guard(actor)`, `Demolish`.
- Movement: `Move`, `ScriptedMove`, `MoveIntoWorld`, `Scatter`, `EnterTransport`; aircraft `Move`, `ReturnToBase`, `Land`, `Resupply`.
- Transports: `LoadPassenger`, `UnloadPassenger`, `UnloadPassengers`, `Passengers`, `PassengerCount`, `Paradrop(cell)` (`ParadropProperties.cs`).
- Health: `Health` (get/set), `MaxHealth`, `Kill()`. Conditions: `GrantCondition(condition, duration=0)`, `RevokeCondition(token)`, `AcceptsCondition` (needs an `ExternalCondition` on the actor). Experience: `GiveLevels`, `GiveExperience`. Capture: `Capture(target)`, `CanCapture`. Others: `Sell`, `Deploy`, `StartBuildingRepairs`, `InstantlyRepair`, `AmmoCount/Reload`, `Produce`, `Build`.
- Support powers on a proxy actor: `TargetAirstrike(pos, facing)` (`AirstrikeProperties.cs:31`), `TargetParatroopers(pos, facing)` (`ParatroopersProperties.cs:31`) — both return the aircraft; usage `PowerProxy = Actor.Create("powerproxy.paratroopers", false, { Owner = Soviets }); PowerProxy.TargetParatroopers(lz.CenterPosition)` in `mods/ra/maps/desert-shellmap/desert-shellmap.lua`. Also `ActivateNukePower`, `Chronoshift`.

Player properties:
- `Cash`, `Resources`, `ResourceCapacity` (`ResourceProperties.cs`); `GrantCondition/RevokeCondition/AcceptsCondition` on the player actor (`PlayerConditionProperties.cs`); `GetActors()`, `GetGroundAttackers()`, `GetActorsByType(s)`, `HasPrerequisites`, `InternalName`, `Name`, `Color`, `Faction`, `Team`, `IsBot`, `IsLocalPlayer`, `IsNonCombatant`, `HomeLocation` (`PlayerProperties.cs`); `IsAlliedWith`; stats `UnitsKilled`, `UnitsLost`, `BuildingsKilled`, `BuildingsLost`, `KillsCost`, `DeathsCost`; `Experience`.
- Objectives (`MissionObjectiveProperties.cs`): `AddObjective`, `AddPrimaryObjective`, `AddSecondaryObjective`, `MarkCompletedObjective`, `MarkFailedObjective`, `IsObjectiveCompleted/Failed`, `GetObjectiveDescription`, `GetObjectiveType`, `HasNoRequiredUnits`. Mission rules enable `MissionObjectives: EarlyGameOver: true` and remove `ConquestVictoryConditions` (`mods/ra/rules/campaign-rules.yaml:1–6`).

Map-defined lobby options:
- `ScriptLobbyDropdown` world trait: `ID`, `Label`, `Description`, `Values` (id → label key), `Default`, `Locked`, `Visible`, `DisplayOrder` (`OpenRA.Mods.Common/Traits/World/ScriptLobbyDropdown.cs`); example with six difficulty values at `mods/ra/maps/fort-lonestar/rules.yaml:43–56`; read in Lua with `Map.LobbyOption("difficulty")`.
- Built-in option ids: `fog`, `explored` (`OpenRA.Game/Traits/Player/Shroud.cs:63–65`), `shortgame`, `techlevel`, `gamespeed` (`MapOptions.cs:88–104`), `startingcash` (`PlayerResources.cs:73`).

Shared helper scripts: `mods/ra/scripts/campaign.lua`, `mods/common/scripts/`; short mission example `mods/ra/maps/soviet-01/soviet01.lua` (105 lines per `docs/how-historia-works.md`).

Pause and speed:
- No script global or property references pause or timestep (searched `OpenRA.Mods.Common/Scripting`). `World.Timestep` is `readonly`, set from the lobby game speed (`OpenRA.Game/World.cs:44, 197`); `World.ReplayTimestep` is mutable but used only by `ReplayControlBarLogic` when `world.IsReplay` (`Widgets/Logic/Ingame/ReplayControlBarLogic.cs:34–97`); pausing is `World.SetPauseState(bool)` → `PauseGame` order (`World.cs:399–410`). Game speeds: slowest 80 ms, slower 50, default 40, fast 35, faster 30, fastest 20 (`mods/ra/mod.yaml:286–312`).

### Inferences
- Calendar: keep a Lua table of `{ tick, date, fn }` and drive it from `Tick` or chained `Trigger.AfterDelay`; show the date with `UserInterface.SetMissionText`. 200 days in 10 minutes = 15,000 ticks at default speed, i.e. 75 ticks (3 s) per day.
- Area control ("who holds Mamayev Kurgan") = periodic `Map.ActorsInBox/Circle` with an owner filter, or a neutral flag actor with `ProximityCapturable` (see §7) plus `Trigger.OnCapture`.
- Encirclement test ("the ring is closed at Kalach") must be scripted as landmark ownership or unit presence in boxes; there is no connectivity/pathfinding query in the Lua API.
- Camera: jumps are free; a smooth pan can be faked by moving `Camera.Position` a little every `Tick` (25 steps/s, so it will look stepped compared with the 60 fps `CameraOvalMover`). `Camera.Position` moves the local viewport and would fight a student who has "taken over" the camera, so the script needs its own "auto camera on/off" flag fed from UI — which Lua cannot read (no input API), so that switch needs widget code.
- Speed and pause controls for Watch mode have to be C# widget logic (reuse of `ReplayControlBarLogic`'s approach: set `world.ReplayTimestep`; whether that field is honoured outside replays was not verified) — not Lua.
- Scripted bots: give each side `Bot: campaign`-style empty `ModularBot` (`campaign-rules.yaml:35`) and drive units with `AttackMove`/`Hunt`/`Patrol` and `Trigger.OnIdle`, exactly as `desert-shellmap.lua` does.
- Surrender can be shown by `actor.Owner = Soviets` (prisoners) or `Destroy()`; ending the game = `MarkCompletedObjective`/`MarkFailedObjective`.

### Gaps
- The browser build replaces native Lua with MoonSharp via `OpenRA.Web/Lua/Eluant.cs`; AGENTS.md warns mismatches surface only at runtime as `Method not found`. Which Lua features are exercised and working in the browser was not tested.
- Full parameter lists were read only for the calls quoted; others are from member names.
- Whether `SetMissionText` renders for a spectator client was inferred from the label living in the shared `INGAME_ROOT`, not tested.

---

## 6. Spectating and starting a battle from custom menu code

### Takeaway
A local game can be started on any map with any slot/option setup by one call, `Game.CreateAndStartLocalServer(mapUid, orders)`, fed with the same text lobby commands the lobby UI sends (`option …`, `slot_bot …`, `spectate`, `state Ready`). A client with no slot is a spectator and gets the observer UI with a shroud selector that includes "disable shroud" and per-player views. The existing shellmap is a fully scripted bot-vs-bot battle and is the pattern to copy for Watch mode.

### Cited Findings
- `Game.CreateAndStartLocalServer(string mapUID, IEnumerable<Order> setupOrders)` creates an in-process server, joins it, and issues the setup orders once the lobby is ready (`OpenRA.Game/Game.cs:303–316`).
- Mission browser start: builds `Order.Command($"option {key} {value}")` for each mission option, then `Order.Command($"state {Session.ClientState.Ready}")`, then calls `Game.CreateAndStartLocalServer(selectedMap.Uid, orders)` (`OpenRA.Mods.Common/Widgets/Logic/MissionBrowserLogic.cs:606–637`). It can play a `MissionData.StartVideo` first.
- Command-line start: `Launch.Map=<uid or filename>` → `Game.LoadMap`, which sends `option gamespeed default` and `state Ready` (`OpenRA.Game/Support/LaunchArguments.cs`, `Game.cs:1048–1061`). Other launch args: `Launch.Replay`, `Launch.Connect`, `Launch.URI`, `Launch.Benchmark`. AGENTS.md: in the browser "Settings go in the URL, e.g. `?Debug.PerfText=True`".
- Lobby commands accepted by the server (`OpenRA.Mods.Common/ServerTraits/LobbyCommands.cs:166–189`): `state`, `startgame`, `slot`, `allow_spectators`, `spectate`, `slot_close`, `slot_open`, `slot_bot <slot> <controllerClientIndex> <botType>` (lines 483–509), `map`, `option`, `reset_options`, `assignteams`, `kick`, `make_spectator`, `name`, `faction`, `team`, `handicap`, `spawn`, `clear_spawn`, `color`, `sync_lobby`.
- `spectate` sets the client's slot to null (allowed when spectators are allowed or the client is admin) (`LobbyCommands.cs:403–421`).
- Start conditions (`LobbyCommands.cs:249–270, 326–347`): all non-bot players and the admin ready; `Required` slots filled; **at least one slot must hold a client** ("Don't start without any players" — bots count as clients in slots); enough spawn points.
- Map players: `PlayerReference` fields `Playable`, `AllowBots`, `Required`, `OwnsWorld`, `Spectating`, `NonCombatant`, `LockFaction`, `Faction`, `LockColor`, `Color`, `LockSpawn`, `LockTeam`, `Team`, `Allies`, `Enemies`, `Bot` (`OpenRA.Game/Map/PlayerReference.cs`). Non-playable scripted players are declared with `Bot: campaign` (`mods/ra/maps/soviet-01/map.yaml:24, 31`).
- Observer UI: `mods/ra/chrome/ingame-observer.yaml` (`Container@OBSERVER_WIDGETS`) with `GameTimerLogic`, radar, `ObserverShroudSelectorLogic`, `ReplayControlBarLogic`, `ObserverStatsLogic`; chosen by `LoadIngamePlayerOrObserverUILogic`.
- Shroud selector options: "disable shroud" (`options-shroud-selector.disable-shroud`, sets `World.RenderPlayer = null`), combined view, and each player/team (`OpenRA.Mods.Common/Widgets/Logic/Ingame/ObserverShroudSelectorLogic.cs:30, 56–110`). Fog checks are `RenderPlayer != null && …` (`OpenRA.Game/World.cs:106–109`), so a null render player sees everything.
- Shroud lobby options per map: `Shroud: FogCheckboxEnabled`, `ExploredMapCheckboxEnabled` and their `Locked`/`Visible` flags (`mods/ra/rules/campaign-rules.yaml:7–13`); `RevealsMap` trait "Reveals shroud and fog across the whole map while active" (conditional) (`OpenRA.Mods.Common/Traits/RevealsMap.cs`).
- Shellmap: `mods/ra/maps/desert-shellmap/` — `map.yaml` (`Visibility: Shellmap`, players `Allies`, `Soviets`, no playable slot), `rules.yaml` (removes `ConquestVictoryConditions`, crates, starting units; adds `LuaScript`, `CameraOvalMover`, `ExternalCondition@UNKILLABLE` + `DamageMultiplier` 0, indestructible bridges and walls, music settings), `desert-shellmap.lua` (endless reinforcements by road, LST, Chinook, paradrop via power proxy, MiG fly-bys, scripted production, `Trigger.OnIdle` → `Hunt`/`AttackMove`).
- Shellmap camera: `CameraOvalMover` world trait sets `Viewport.ViewportCenterProvider` to orbit an oval (`StartAngle`, `DegreesPerSecond`, `OvalRadius`) (`OpenRA.Mods.Common/Traits/World/CameraOvalMover.cs`). The shellmap is started with `Game.LoadShellMap()` → `StartGame(shellmap, WorldType.Shellmap)` (`Game.cs:552–557`).
- Viewport API available to C#: `Center`, `Zoom`, `MinZoom`, `MaxZoom`, `AdjustZoom`, `ViewportCenterProvider` (`OpenRA.Game/Graphics/Viewport.cs:76–127`).
- Menus are mod content: `mods/common/chrome/mainmenu.yaml` (layout) driven by C# `ChromeLogic` classes in `OpenRA.Mods.Common/Widgets/Logic/` (`docs/how-historia-works.md`, "Where to change what"); missions are listed in `mods/ra/missions.yaml`.
- Browser constraint: "Solo games use an in-process server through `LoopbackLink`. Online multiplayer does not work in the browser." and blocking waits freeze the page (`AGENTS.md`). Commit `28c3492d9b` "Fix starting local games in the browser".

### Inferences
- Watch mode: map with two (or three, with Romania) playable-or-bot slots; menu code sends `slot_bot` for each side with a do-nothing bot type, `spectate` for the local client, `option fog False`/`option explored True` (or just rely on the spectator's "disable shroud" default), `option gamespeed …`, then `state Ready`. Because a spectator starts with `RenderPlayer == null`, the whole map should be visible without touching the selector.
- Play mode: same map; local client takes the chosen slot, the other gets `slot_bot`. The side choice and mode can be passed to Lua either as which slot the human occupies (`player.IsBot`, `IsLocalPlayer`) or through a `ScriptLobbyDropdown` set by an `option <id> <value>` order.
- Alternatively, sides can be fixed non-playable `Bot:` players as in campaign maps, with one extra `Playable` human slot per mode; this is the campaign pattern and avoids `slot_bot` orders. For pure Watch with zero playable slots the "at least one slot must hold a client" rule may block a normal start; the shellmap avoids the lobby entirely via `StartGame(..., WorldType.Shellmap)`. Which path works for a spectator-only local game was not tested.
- The observer UI already contains a replay-style control bar; reusing it for Watch speed control needs C# because it activates only for replays.
- An alternative Watch implementation is a recorded replay (`Launch.Replay`), which gives pause/speed for free and a deterministic outcome, but the spec wants each run to differ.

### Gaps
- `MainMenuLogic` and the exact way the fork's menu is wired were not read.
- Not tested: starting a local game where the only human is a spectator; `ReplayTimestep` outside replays; browser behaviour of any of the above.

---

## 7. Traits useful for the design (supply, landmarks, labels, colours, fog, garrison)

### Takeaway
Supply attrition, cold, landmark capture and side-wide buffs/debuffs can all be built from existing conditional traits in YAML and switched from Lua by granting conditions to actors or players. King-of-the-hill victory traits exist too. Text labels over actors exist but show fixed YAML text or the owner's name, and faction flags are fixed regions of one sprite sheet, so period flags need new art.

### Cited Findings
Conditions and modifiers (`OpenRA.Mods.Common/Traits/`):
- `ExternalCondition` — "Allows a condition to be granted from an external source (Lua, warheads, etc)" (`Conditions/ExternalCondition.cs`). Pattern in `desert-shellmap/rules.yaml`: `^ExistsInWorld: ExternalCondition@UNKILLABLE: Condition: unkillable` + `DamageMultiplier@UNKILLABLE: RequiresCondition: unkillable, Modifier: 0`, then `a.GrantCondition("unkillable")` in Lua.
- `ChangesHealth` (conditional): `Step`, `PercentageStep`, `Delay`, `StartIfBelow`, `DamageCooldown` — negative step = damage over time (`ChangesHealth.cs`; used for elite self-heal at `defaults.yaml:108`, hospital heal at 384, husk decay at 1079).
- `DamagedByTerrain` (conditional): `Damage`, `DamageInterval`, `Terrain`.
- `GrantConditionOnTerrain`: `Condition`, `TerrainTypes`.
- `ProximityExternalCondition` (conditional) — "Applies a condition to actors within a specified range": `Condition`, `Range`, `ValidRelationships` (used in `soviet-01/rules.yaml` on JEEP as a jammer).
- `GrantConditionOnPrerequisite` + player `GrantConditionOnPrerequisiteManager` (`player.yaml`); `ProvidesPrerequisite` on buildings; `GrantConditionOnDamageState`, `GrantConditionOnHealth`, `GrantConditionOnMovement`, `GrantConditionOnBotOwner`, `GrantConditionOnFaction`, `GrantConditionOnTileSet`, `SpreadsCondition`, `GrantRandomCondition`.
- Multipliers, all conditional (`Traits/Multipliers/`): `SpeedMultiplier`, `FirepowerMultiplier`, `DamageMultiplier` ("Use 0 to make actor invulnerable"), `ReloadDelayMultiplier`, `RangeMultiplier`, `InaccuracyMultiplier`, `RevealsShroudMultiplier`.
- `KillsSelf` (conditional, `Delay`, `RemoveInstead`); `RejectsOrders` (conditional — "make a unit partly uncontrollable by the player"); `Wanders`; `ScaredyCat`; `TakeCover`; `OwnerLostAction`.
- `TimedConditionBar` (shows remaining time of a timed condition); `WithDecoration` (sprite icon over an actor, conditional).

Capture and strategic points:
- `Capturable` / `Captures` / `CaptureManager` (engineer capture; all `^Building` descendants at `defaults.yaml:745–751`; `FCOM`, `HOSP`, `MISS`, `BIO`, `OILB` in `civilian.yaml`), `CapturableProgressBar`, `GivesCashOnCapture`, `TransformOnCapture`.
- `ProximityCapturable` — "Actor can be captured by units within a certain range" (`Range`), `RegionProximityCapturable` — "captured by units entering a certain set of cells" (`Region`), `ProximityCaptor` — "Actor can capture ProximityCapturable actors" (`Types`) (`ProximityCapturable.cs`, `RegionProximityCapturable.cs`, `ProximityCaptor.cs`). `^BasicBuilding` already has `ProximityCaptor: Types: Building` (`defaults.yaml`). No ra rule file currently uses `ProximityCapturable`.
- `StrategicVictoryConditions` (player trait) — "Allows King of the Hill (KotH) style gameplay": `HoldDuration`, `ResetOnHoldLost`, `RatioRequired`, `NotificationDelay`, `Objective` (`Traits/Player/StrategicVictoryConditions.cs`). A separate `StrategicPoint.cs` file was not found by name (it may be defined inside that file). No ra map uses it.
- `CTFLAG` flag actor (`misc.yaml:447`) is a ready-made landmark marker.
- `ConquestVictoryConditions` is the default (`player.yaml`) and is removed in missions.
- `TemporaryOwnerManager` (temporary owner change with a bar).

Labels and names:
- `Tooltip: Name:` (hover name, a Fluent key; per-actor-type) — every actor.
- `WithTextDecoration` — "Displays a text overlay relative to the selection box": `Text`, `Font`, `Color`, `UsePlayerColor` (`Traits/Render/WithTextDecoration.cs`).
- `WithNameTagDecoration` — "Displays the player name above the unit": `MaxLength`, `Font`, `Color`, `UsePlayerColor`.
- `Media.FloatingText` (temporary text at a world position) from Lua.
- `ScriptTags` — tag actors with strings for `Map.ActorsWithTag`.

Colours and flags:
- Player colour: `Color: RRGGBB` and `LockColor: True` on a `PlayerReference` (`soviet-01/map.yaml:44–45`; shellmap `Color: ABB7E4`/`FE1100`); sprites are remapped through the `player` palette (`RenderSprites: Palette: player` in `^CivBuilding`).
- Factions: `allies`, `england`, `france`, `germany`, `soviet`, `russia`, `ukraine` (+ random groups) in `mods/ra/rules/world.yaml` (`Faction@*`). Flag images: chrome collection `flags` with 30×15 regions `england, germany, france, spain, turkey, greece, ukraine, russia, allies, soviet, RandomSoviet, RandomAllies` on the glyph sheet (`mods/ra/chrome.yaml:386–400`; image files `mods/ra/uibits/glyphs.png`, `glyphs-2x.png`, `glyphs-3x.png`).

Fog / shroud: `Shroud` player trait with lobby options `fog`, `explored`; units `HiddenUnderFog`, buildings `FrozenUnderFog` (`defaults.yaml:269, 720`); `RevealsShroud` per unit; `RevealsMap`; `CAMERA` actor "(reveals area to owner)" (`misc.yaml:181`) for scripted reveals; `RevealOnFire`.

Garrison: see §2 (`Cargo` + `AttackGarrisoned`, pillboxes only).

Other possibly useful: `ActorSpawnManager`/`ActorSpawner` (timed random spawns at spawner actors); `CashTrickler`; `SpawnActorOnDeath`; `EjectOnDeath`; `Parachutable`; `ProductionParadrop`, `ProductionAirdrop`, `ProductionFromMapEdge` (reinforcement-style production); `Minelayer`/`Mine`; `BlocksProjectiles` (walls); `LeavesTrails`, `FloatingSpriteEmitter`, `Contrail` (effects); `Crushable`; `GivesExperience`/`GainsExperience` (veterancy: ranks give damage, firepower and speed multipliers, `defaults.yaml:47–147`); `HandicapDamageMultiplier`/`HandicapFirepowerMultiplier` + lobby `handicap` command (ready-made difficulty lever).

### Inferences
- Pocket attrition (spec §6): add to German units `ExternalCondition: Condition: encircled` and `ChangesHealth@SUPPLY: RequiresCondition: encircled, PercentageStep: -1, Delay: N` (plus optional `FirepowerMultiplier`/`SpeedMultiplier` on the same condition). Lua grants `encircled` to each unit inside the ring box after 23 Nov and can stack/unstack a second condition per airfield held to slow the loss. All YAML + Lua, untested.
- Cold (General Winter): same pattern with a `winter` condition granted to all units of a side from the November event.
- Romanian weakness: separate unit definitions inheriting `E1` with lower HP/firepower, or a permanent condition-based multiplier keyed on owner.
- Order No. 227 ("Not a step back"): representable as text plus a stat change (e.g. firepower bonus) via a player- or unit-level condition; no morale system exists.
- Landmarks: a neutral, indestructible building or `CTFLAG` with `ProximityCapturable` gives automatic ownership flips when troops stand next to it, and Lua reads `landmark.Owner` or hooks `Trigger.OnCapture`. Whether `ProximityCapturable` requires the captor types to match `ProximityCaptor.Types` beyond `Building` was not checked; infantry/vehicles may need a `ProximityCaptor` added in map rules.
- Labels: a per-landmark name needs one actor type per landmark (text is in YAML, per type), e.g. `LANDMARK.pavlov: Inherits: RUSHOUSE, WithTextDecoration: Text: …`. That is YAML only. Whether `WithTextDecoration.Text` is a raw string or a Fluent key was not checked — this matters for Georgian/English switching.
- Period flags (USSR, German Reich, Kingdom of Romania) are not in the glyph sheet; showing them needs new chrome art (new image regions) — small PNG work, no code. Unit sprites carry no flags.
- Three sides: Romania can be a third player allied to Germany through `Allies:`/`Enemies:` lists in `map.yaml`, with its own colour.

### Gaps
- None of these combinations was run. In particular `ProximityCapturable` on neutral buildings, garrison ports on civilian buildings and negative `ChangesHealth` gated by an external condition are untested here.
- `StrategicPoint` trait location not confirmed.

---

## 8. Performance in the browser build

### Takeaway
The repo contains no measured numbers for unit counts or frame rates in the browser. The only figures are targets written in the spec, and AGENTS.md explicitly lists big battles as untested in the browser.

### Cited Findings
- "Big battles, sound and saved games are untested in the browser." (`AGENTS.md`, "Not done yet").
- Frame rate can be displayed with the URL setting `?Debug.PerfText=True` (`AGENTS.md`); settings `PerfText`, `PerfGraph` exist (`OpenRA.Game/Settings.cs:191, 194`); `Launch.Benchmark` dumps `cpu.csv`/`render.csv` (`LaunchArguments.cs`).
- Build modes: `-p:Aot=true` is "the fast build (about 2.5 minutes, 70 MB program)"; `AOT=false` is "a quicker build that runs slower" (`AGENTS.md`).
- "Browsers have one thread and no sockets. A blocking wait … freezes the page without an error." (`AGENTS.md`).
- Spec targets (not measurements): "under about 300 units alive at once, so weak school laptops stay smooth" and "the browser holds 25 FPS or more during the largest fight on the test machine" (`docs/stalingrad-spec.md` §4, §11).
- Engine timing: 25 ticks/s at default speed; "If the computer falls more than 250 ms behind, the loop drops the backlog and carries on" (`docs/how-historia-works.md`, "The loop").
- Lua runs on MoonSharp (a C# interpreter) in the browser instead of native Lua (`AGENTS.md`, `OpenRA.Web/Lua/Eluant.cs`).

### Inferences
- Per-tick Lua work (area scans with `Map.ActorsInBox` + Lua filters, per-tick camera stepping, per-unit `OnIdle` callbacks) will cost more in the browser than on desktop because of MoonSharp and the single thread; scans should run every second or so, not every tick.
- Pathfinding for many simultaneous long `AttackMove` orders on a 160×120 map, particle weather, and post-process tint are the other likely costs. None is quantified.
- Faster game speeds raise CPU load per real second (20 ms ticks = 50 ticks/s), which matters if Watch mode's "fast" uses a shorter timestep.

### Gaps
- No benchmark data exists in `docs/`, `reports/` (empty) or `AGENTS.md`. The 300-unit / 25 FPS target is unvalidated.

---

## 9. Localization (Georgian) and fonts

### Takeaway
There is no language selection anywhere in this codebase: the Fluent culture is a single manifest value defaulting to `en`, the list of supported languages is an empty array, and the mod loads one fixed list of `.ftl` files. Shipping Georgian and switching at runtime therefore needs a small engine change (or keeping both languages inside Lua/own widgets). The two main UI fonts already contain all 33 modern Georgian letters; the big title font does not.

### Cited Findings
- `Manifest.FluentCulture = "en"` (readonly field, `OpenRA.Game/Manifest.cs:77`); `FluentMessages` is one list of files from `mod.yaml` (`Manifest.cs:134`). `mods/ra/mod.yaml:171–180` lists `common|fluent/common.ftl, chrome.ftl, ingame-debug.ftl, hotkeys.ftl, rules.ftl` and `ra|fluent/ra.ftl, chrome.ftl, hotkeys.ftl, rules.ftl`. No `FluentCulture` line is set in `mods/ra/mod.yaml`.
- `ModData.Languages` is initialised to an empty array and never filled (`OpenRA.Game/ModData.cs:58, 174`). No `Language`/`Locale` setting was found in `OpenRA.Game/Settings.cs`.
- `FluentProvider.Initialize(manifest, fileSystem)` builds the mod bundle from `manifest.FluentCulture` + `manifest.FluentMessages`, and a per-map bundle from the map's `FluentMessages` (`OpenRA.Game/FluentProvider.cs:27–53`); it is called when mod data loads and again for each map (`ModData.cs:94, 169`). The culture is used only for `new CultureInfo(culture)` in the Linguini bundle (plural rules etc.) (`OpenRA.Game/FluentBundle.cs:103–110`).
- Lookup order: mod bundle first, then map bundle — "we prevent maps from overwriting string keys" (`FluentProvider.cs:58–68`). So a map cannot override an existing mod string.
- Maps ship their own strings: `FluentMessages: ra|fluent/lua.ftl, map.ftl` (`mods/ra/maps/fort-lonestar/map.yaml:472`); existing text files: `mods/ra/fluent/{ra,chrome,hotkeys,rules,lua,campaign}.ftl`, `mods/common/fluent/{common,chrome,hotkeys,ingame-debug,rules}.ftl`.
- Lua text calls take raw strings (`SetMissionText(string text)`, `DisplayMessage(string text)`, `FloatingText(string text)`), and `UserInterface.GetFluentMessage(key, args)` resolves keys (`UserInterfaceGlobal.cs`, `MediaGlobal.cs`).
- Fonts (`mods/ra/mod.yaml:227–259`): `Tiny`, `Small`, `Regular` = `common|FreeSans.ttf` (10/12/14); `TinyBold`, `Bold`, `MediumBold`, `BigBold` = `common|FreeSansBold.ttf` (10/14/18/24); `Title` = `ra|ZoodRangmah.ttf` (48).
- Glyph coverage (parsed from each file's `cmap`):

| Font | Georgian Mkhedruli U+10D0–10FA | Georgian Asomtavruli U+10A0–10C5 | Mtavruli U+1C90–1CBF | Cyrillic U+0410–044F | German ß/ä | Romanian ș ț ă |
|---|---|---|---|---|---|---|
| `mods/common/FreeSans.ttf` | 39 of 43 (missing only U+10F7–10FA, archaic/rare) | 33 | 0 | 64 of 64 | yes | yes |
| `mods/common/FreeSansBold.ttf` | 39 of 43 (same) | 33 | 0 | 64 of 64 | yes | yes |
| `mods/ra/ZoodRangmah.ttf` | 0 | 0 | 0 | 0 | yes | no |

- Browser text rendering: `WebFont.CreateGlyph(char c, …)` draws one `char` at a time through JS (`OpenRA.Web/WebPlatform.cs:45–54`, `Js.DrawGlyph`), with the font found by `Js.FindFont(data.Length)`.
- Spec statement consistent with this: "The main game fonts already contain Georgian letters. The large title font does not; titles in Georgian use the main font." (`docs/stalingrad-spec.md` §8).

### Inferences
- A runtime Georgian/English switch needs C#: e.g. a setting that selects an extra `.ftl` list (or a suffix such as `rules.ka.ftl`) and a re-run of `FluentProvider.Initialize`, which already happens at every map load — so a language chosen on the menu could take effect when the battle starts without restarting the game. Menu widgets already on screen would need rebuilding. This is a modest change in `Manifest`/`FluentProvider`/`Settings`, not a Lua or YAML one.
- Without engine changes, bilingual text is still possible for everything the scenario itself prints: keep both languages in Lua tables (or two key sets in `map.ftl`, e.g. `chapter1-title-ka` / `chapter1-title-en`) and pick by a `ScriptLobbyDropdown` value. That covers captions, objectives, hints and end-screen text, but not actor tooltips (`Tooltip.Name` is one key per actor type) or engine chrome.
- Georgian has no letter case and no complex shaping, so per-`char` glyph rendering is adequate; Mtavruli capitals (U+1C90+) are absent and must not be used. All text must stay in the Basic Multilingual Plane because glyphs are created per UTF-16 `char`.
- Uppercasing in chrome (if any widget upper-cases labels) is harmless for Georgian Mkhedruli under invariant rules, but was not checked.
- The `Title` font (ZoodRangmah) also lacks Cyrillic and Romanian letters, so Russian or Romanian proper names in native script must use the FreeSans fonts too.

### Gaps
- Not tested: actual on-screen rendering of Georgian in desktop (FreeType) or browser (`platform.js` glyph drawing; if the browser falls back to a system font for missing glyphs is unknown).
- Whether any chrome YAML hard-codes English text outside `.ftl` was not audited.
- `CultureInfo("ka")` availability under the browser's .NET globalization mode (invariant globalization would matter) was not checked.

---

## 10. What cannot be represented without new art or new C# code

### Takeaway
New art is needed for anything that must look German, for towed guns, railways, trenches, period flags and distinct aircraft. New C# is needed for runtime snowfall toggling, pause/speed controls outside replays, language switching, the battle-list menu and any on-screen calendar/caption overlay beyond the single mission-text label. Everything else in the spec can be approximated with YAML and Lua.

### Cited Findings (each item rests on the absence or presence shown in the sections above)

**Needs new art (no existing sprite)**
- German- or Romanian-specific infantry, tanks, guns: all sides share the same sprites (§1).
- Distinct sprites for T-34 vs KV-1 vs Pz III vs Pz IV vs StuG: only `1TNK`, `2TNK`, `3TNK` conventional tank sprites exist (`mods/ra/rules/vehicles.yaml`).
- Towed anti-tank guns, towed field artillery, 88 mm Flak with ground role, mortars, machine-gun teams: no such actors (§1).
- Multi-rail Katyusha and Nebelwerfer: only `V2RL` (§1).
- Ju 87, He 111, Ju 52, Il-2 as distinct aircraft: only `YAK` and `BADR` propeller-era stand-ins (`aircraft.yaml`).
- Railway tracks, station, trains: no rail tiles or actors; `RAILMINE` is a mine entrance (`misc.yaml:287`).
- Grain elevator, department store, tall factory chimneys as landmarks: no specific sprites (§2).
- Trenches, dugouts, rubble fields as terrain: none; only walls, sandbags, Debris tiles (§2, §3).
- Pontoon bridges, river barges/tugs, piers: only `LST`, `PT`, stone/steel bridges (§1, §2).
- Period flags (USSR, Germany 1942, Romania 1942): flag regions are a fixed list on `mods/ra/uibits/glyphs*.png` (`mods/ra/chrome.yaml:386–400`).
- Georgian-capable title font: `ZoodRangmah.ttf` has no Georgian glyphs (§9).
- Persistent building ruins as separate sprites: only `damaged-idle` frames and four `dead` animations exist (§2).

**Needs new C# (no existing trait, Lua binding or UI)**
- Turning snowfall on mid-game: `WeatherOverlay` is conditional on the world actor and nothing can grant that condition (§3).
- Changing tileset mid-game (summer → snow ground): tileset is fixed at map load (`OpenRA.Game/Map/Map.cs:461–473`).
- Pause, speed change, "jump to chapter", "replay" controls in a live (non-replay) game: no Lua API; `World.Timestep` is readonly; replay bar only acts when `world.IsReplay` (§5).
- Smooth scripted camera pans/zoom and detecting that the student took over the camera: Lua has only `Camera.Position` (§5).
- Language selection and Georgian `.ftl` loading: `FluentCulture` fixed, `Languages` empty (§9).
- Battle list / battle page menu, calendar and caption overlay, end screen: new chrome YAML plus a `ChromeLogic` class (spec §9 already plans "one new widget logic class"); Lua can only set the single `MISSION_TEXT` label and chat-style messages (§5).
- Frozen-river crossing, dynamic passability, scripted bridge repair/demolition from Lua: no bindings (§3, §5).
- Encirclement/connectivity detection as a query: not in the Lua API; must be approximated by landmark ownership (§5).
- Air-to-air combat: no aircraft weapon targets `AirborneActor` except helicopter/ship/infantry missiles (`mods/ra/weapons/*.yaml`); fighters cannot intercept bombers without new weapon definitions (YAML could add a weapon with `ValidTargets: AirborneActor` to `YAK` — whether `^Plane` attack logic supports air targets was not checked).
- Transport aircraft landing at airfields to unload supplies: `BADR` is a fly-over-only `^NeutralPlane` with `RejectsOrders` (`aircraft.yaml:1–50`).

**Possible with YAML + Lua only (no new art, no C#)** — summarised from §§1–7: renamed and re-statted units per side; three-sided alliance and colours; no-production battle with scripted reinforcements by road, river (`LST`) and air drop; mass air raid via `AirstrikePower` proxies; city turned to ruins by setting building health; scorch/crater pre-placement; supply attrition and winter penalties via conditions; landmark capture and ownership checks; objectives and win/lose; difficulty and mode dropdowns; date and chapter text; screen tint for seasons; spectator view with shroud off; scripted bots.

### Inferences
- The largest fidelity gap is visual identity of the two armies; the spec already defers "New, accurate German and Soviet art" to a later step (`docs/stalingrad-spec.md` §5, §12), so the first version must lean on colour, names, labels and captions to tell the sides apart.
- The C# list is short and mostly UI; the simulation itself needs none, which matches the spec's aim to keep engine changes small.

### Gaps
- "Possible with YAML + Lua only" items are judged from reading trait and API definitions; none was prototyped. The riskiest untested assumptions are: spectator-only local start, garrisonable civilian buildings, `ProximityCapturable` landmarks, `.shp` civilian sprites on SNOW, post-process effects and MoonSharp Lua behaviour in the browser, and 300-unit performance.
