--[[
   Battle of Kursk, 5 July to 23 August 1943.

   The battle's data and its own rules; the engine is mods/ra/scripts/historia-battle.lua.
   Everything is a function of the calendar. Day 0 is 5 July 1943, day 49 is 23 August; the battle
   opens on day -1, the afternoon before the attack. A day's number is its date: day 7.35 is 12 July, 08:30.
   Each army group has keyframes: where it stands and how strong it is on a given day.

   Facts and dates: reports/Kursk battle game accuracy.md. Spec: docs/kursk-spec.md.
   Positions are cells of tools/historia/kursk-layout.json (x east, y south). The map stretches the
   battlefields, so get a cell from a real position with: python3 tools/historia/place.py kursk <km east> <km north>
]]

Chapters =
{
	{ From = -1, To = 0, Ticks = 1500 },  -- 4 Jul: the bulge
	{ From = 0, To = 7, Ticks = 4500 },   -- 5 - 11 Jul: Citadel
	{ From = 7, To = 13, Ticks = 3750 },  -- 12 - 17 Jul: the twelfth of July
	{ From = 13, To = 29, Ticks = 2250 }, -- 18 Jul - 2 Aug: Kutuzov, the Orel bulge
	{ From = 29, To = 49, Ticks = 3000 }  -- 3 - 23 Aug: Rumyantsev, Belgorod and Kharkov
}

LastDay = 49

-- Day 0
Start = { 5, 7, 1943 }

-- Which side each player fights for; the first side named is the one that held Kursk
Sides = { USSR = "USSR", Germany = "Germany" }
SideNames = { "USSR", "Germany" }

-- The players a person can take, and where their camera starts
Humans = { "USSR", "Germany" }
StartCamera = { USSR = { 56, 60 }, Germany = { 62, 158 } }

-- Not used: the menu background is the Stalingrad map
ShellLoop = { From = 5, To = 9, Camera = { 80, 130, 92, 138 } }

RaidOwner = "Germany"

Setup = function()
	USSR = Owners.USSR
	Germany = Owners.Germany
end

-- Watch: a unit more than this many cells behind its place stops fighting its way there and drives.
-- The front moved up to 35 km in a week and 60 km in three days; units that fight for every cell fall behind it.
CatchUp = 9

-- Days Germany must hold Kursk to win
KurskHoldDays = 2

-- Every group's unit numbers below are multiplied by this. 1.12 puts about 400 units on the map at the two
-- peaks, 12 July and 3 August, before losses.
ArmyScale = 1.12
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Keyframe: { day, x, y, strength [, x2, y2] }. With x2, y2 the group stands in a line from x, y to x2, y2.
-- Entry: where reinforcements come from. Radius: how far units spread around their place.
-- Entrenched: the day from which its units are dug in (the Soviet belts from the start; the Germans around Orel,
-- on the Donets and in the cities from the start, the attacking corps once they are back on their start lines).
-- Feed: { from day, to day, days per unit } of steady replacements in Play (Soviet tank losses were made good;
-- German ones were not).
-- Leaves: the day from which a shrinking group is leaving the map, not dying.
-- Quiet: the day its sector woke up. Until then its units answer fire but do not open it: on 4 July only the
-- south-west saw fighting, the Orel bulge was quiet until 12 July and the far south-west until 3 August.
--
-- The lines come from the report: the 5 July front, the deepest German advance (8-12 km in the north by
-- 10 July, 35 km in the south by 12 July), the return to the start line (18 July north, 23 July south) and
-- the dated towns of the two counter-offensives. Between sourced dates a group moves in a straight line.
Groups =
{
	{
		Id = "47pz", Owner = "Germany", Radius = 3, Entry = { 46, 32 }, Quiet = 0.09, Entrenched = 13,
		Units = { ["ger.rifle"] = 7, ["ger.panzer"] = 7, ["ger.tiger"] = 1, ["ger.stug"] = 2, ["ger.gun"] = 2 },
		Keys =
		{
			{ -1, 44, 38, 1, 54, 40 }, { -0.1, 44, 38, 1, 54, 40 }, { 0.23, 44, 42, 1, 54, 43 }, { 1, 44, 50, 1, 54, 51 }, { 5, 44, 54, 0.95, 54, 56 },
			{ 7, 44, 54, 0.85, 54, 56 }, { 8, 44, 53, 0.6, 54, 55 }, { 13, 44, 42, 0.55, 54, 43 }, { 21, 39, 34, 0.5, 48, 34 }, { 29, 34, 26, 0.45, 40, 27 },
			{ 31.3, 32, 20, 0.4, 38, 20 }, { 41, 6, 10, 0.35, 6, 15 }, { 44, 5, 10, 0.3, 5, 16 }, { 49, 5, 10, 0.3, 5, 16 }
		}
	},
	{
		Id = "41pz", Owner = "Germany", Radius = 3, Entry = { 61, 32 }, Quiet = 0.09, Entrenched = 13,
		Units = { ["ger.rifle"] = 7, ["ger.panzer"] = 4, ["ger.ferdinand"] = 2, ["ger.stug"] = 2, ["ger.gun"] = 2 },
		Keys =
		{
			{ -1, 56, 38, 1, 63, 38 }, { -0.1, 56, 38, 1, 63, 38 }, { 0.23, 56, 43, 1, 63, 42 }, { 0.8, 56, 50, 1, 62, 49 }, { 2, 56, 52, 0.95, 62, 52 },
			{ 3, 56, 50, 0.9, 62, 50 }, { 5, 56, 52, 0.9, 62, 52 }, { 7, 56, 52, 0.8, 62, 52 }, { 13, 56, 43, 0.6, 63, 42 }, { 21, 56, 34, 0.5, 64, 32 },
			{ 29, 54, 22, 0.45, 64, 20 }, { 31.3, 38, 14, 0.4, 39, 18 }, { 41, 6, 5, 0.3, 7, 8 }, { 44, 5, 5, 0.3, 5, 8 }, { 49, 5, 5, 0.3, 5, 8 }
		}
	},
	{
		Id = "46pz", Owner = "Germany", Radius = 2, Entry = { 35, 32 }, Quiet = 0.09, Entrenched = 13,
		Units = { ["ger.rifle"] = 7, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 35, 38, 1, 42, 39 }, { -0.1, 35, 38, 1, 42, 39 }, { 0.23, 35, 42, 1, 42, 42 }, { 1, 36, 43, 1, 42, 46 }, { 7, 36, 43, 0.9, 42, 46 },
			{ 13, 35, 42, 0.8, 42, 42 }, { 21, 30, 35, 0.7, 37, 34 }, { 29, 28, 28, 0.6, 34, 26 }, { 35, 18, 19, 0.5, 22, 24 }, { 41, 5, 16, 0.4, 6, 20 },
			{ 49, 5, 16, 0.4, 5, 20 }
		}
	},
	{
		Id = "23k", Owner = "Germany", Radius = 2, Entry = { 73, 32 }, Quiet = 0.09, Entrenched = 13,
		Units = { ["ger.rifle"] = 7, ["ger.stug"] = 1, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 66, 38, 1, 79, 36 }, { -0.1, 66, 38, 1, 79, 36 }, { 0.23, 66, 41, 1, 79, 39 }, { 1, 66, 42, 1, 78, 40 }, { 7, 66, 42, 0.9, 78, 40 },
			{ 13, 66, 41, 0.8, 79, 39 }, { 21, 67, 32, 0.7, 79, 30 }, { 29, 60, 18, 0.6, 70, 18 }, { 31.3, 38, 8, 0.5, 39, 12 }, { 41, 6, 5, 0.4, 7, 6 }, { 49, 5, 5, 0.4, 5, 6 }
		}
	},
	{
		Id = "2pze", Owner = "Germany", Radius = 2, Entry = { 54, 12 }, Quiet = 7.3, Entrenched = -1,
		Units = { ["ger.rifle"] = 7, ["ger.stug"] = 1, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 97, 4, 1, 96, 32 }, { 7.3, 97, 4, 1, 96, 32 }, { 8, 92, 5, 0.9, 86, 30 }, { 11, 79, 5, 0.8, 74, 28 }, { 21, 64, 8, 0.7, 64, 24 }, { 29, 56, 10, 0.6, 58, 18 },
			{ 31.3, 36, 6, 0.5, 36, 19 }, { 41, 6, 5, 0.4, 7, 12 }, { 49, 5, 5, 0.4, 4, 11 }
		}
	},
	{
		Id = "2pzn", Owner = "Germany", Radius = 2, Entry = { 20, 12 }, Quiet = 7.3, Entrenched = -1,
		Units = { ["ger.rifle"] = 7, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 15, 5, 1, 44, 5 }, { 7.3, 15, 5, 1, 44, 5 }, { 8, 15, 5, 0.9, 42, 6 }, { 14, 14, 8, 0.8, 36, 10 }, { 21, 10, 8, 0.7, 25, 12 }, { 29, 10, 10, 0.6, 28, 12 },
			{ 41, 5, 6, 0.4, 6, 12 }, { 49, 5, 6, 0.4, 4, 11 }
		}
	},
	{
		Id = "res", Owner = "Germany", Radius = 3, Entry = { 40, 12 }, Entrenched = -1,
		Units = { ["ger.panzer"] = 3, ["ger.rifle"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 50, 19, 1, 57, 23 }, { 29, 50, 19, 0.8, 57, 23 }, { 31.2, 50, 19, 0.6, 57, 23 }, { 31.3, 38, 8, 0.5, 38, 18 }, { 41, 6, 8, 0.4, 7, 14 },
			{ 49, 5, 8, 0.4, 5, 14 }
		}
	},
	{
		Id = "42k", Owner = "Germany", Radius = 3, Entry = { 50, 208 }, Entrenched = -1,
		Units = { ["ger.rifle"] = 5, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 51, 201, 1, 61, 205 }, { 40, 51, 201, 1, 61, 205 }, { 48.4, 51, 202, 0.7, 61, 205 }, { 49.3, 46, 204, 0.5, 52, 206 }
		}
	},
	{
		Id = "52k", Owner = "Germany", Radius = 2, Entry = { 30, 167 }, Quiet = 29, Entrenched = -1,
		Units = { ["ger.rifle"] = 6 },
		Keys =
		{
			{ -1, 28, 155, 1, 46, 160 }, { 29, 28, 155, 0.85, 46, 160 }, { 32, 25, 163, 0.7, 35, 166 }, { 33, 14, 170, 0.6, 26, 168 }, { 44, 5, 187, 0.5, 10, 191 },
			{ 49, 5, 188, 0.5, 10, 192 }
		}
	},
	{
		Id = "48pz", Owner = "Germany", Radius = 3, Entry = { 52, 167 }, Quiet = -0.6, Entrenched = 18,
		Units = { ["ger.rifle"] = 8, ["ger.panzer"] = 7, ["ger.tiger"] = 1, ["ger.stug"] = 3, ["ger.marder"] = 1, ["ger.gun"] = 2 },
		Keys =
		{
			{ -1, 48, 161, 1, 58, 161 }, { -0.6, 48, 161, 1, 58, 161 }, { -0.33, 48, 158, 1, 58, 158 }, { 0.2, 48, 158, 1, 58, 158 }, { 1, 48, 152, 1, 60, 151 },
			{ 3, 50, 147, 0.95, 61, 146 }, { 7, 54, 144, 0.85, 65, 135 }, { 11.8, 54, 144, 0.8, 65, 135 }, { 18, 48, 158, 0.7, 58, 158 }, { 29, 48, 159, 0.5, 58, 160 },
			{ 32, 40, 167, 0.45, 49, 167 }, { 33, 16, 184, 0.45, 24, 190 }, { 44, 8, 187, 0.45, 16, 191 }, { 46, 10, 183, 0.45, 19, 186 }, { 49, 8, 187, 0.4, 16, 191 }
		}
	},
	{
		Id = "pz10", Owner = "Germany", Radius = 2, Entry = { 52, 167 }, Quiet = -0.6,
		Units = { ["ger.panther"] = 4 },
		Keys =
		{
			{ -1, 49, 161, 1, 55, 161 }, { -0.1, 49, 159, 1, 55, 159 }, { 0.3, 49, 157, 0.8, 55, 157 }, { 1, 49, 152, 0.5, 56, 151 }, { 2, 50, 149, 0.25, 58, 148 },
			{ 7, 55, 143, 0.25, 62, 137 }, { 11.8, 55, 143, 0.25, 62, 137 }, { 18, 49, 159, 0.25, 55, 159 }, { 29, 49, 159, 0.25, 55, 160 }, { 32, 48, 172, 0.25, 53, 173 },
			{ 33, 18, 186, 0.25, 22, 189 }, { 49, 10, 189, 0.25, 14, 191 }
		}
	},
	{
		Id = "ss", Owner = "Germany", Radius = 3, Entry = { 66, 167 }, Leaves = 12, Quiet = -0.06,
		Units = { ["ger.grenadier"] = 4, ["ger.rifle"] = 4, ["ger.panzer"] = 9, ["ger.tiger"] = 1, ["ger.stug"] = 3, ["ger.marder"] = 2, ["ger.gun"] = 2 },
		Keys =
		{
			{ -1, 61, 161, 1, 72, 162 }, { -0.1, 61, 161, 1, 72, 162 }, { 0.17, 62, 159, 1, 73, 160 }, { 0.67, 61, 154, 1, 72, 155 }, { 1, 62, 151, 1, 74, 152 },
			{ 3.8, 64, 139, 0.85, 76, 141 }, { 4.5, 66, 135, 0.75, 76, 137 }, { 5.5, 70, 134, 0.68, 80, 139 }, { 6.5, 74, 134, 0.6, 84, 136 }, { 8, 74, 134, 0.52, 84, 136 },
			{ 9.3, 75, 134, 0.55, 82, 141 }, { 11.8, 75, 134, 0.6, 82, 141 }, { 13, 67, 149, 0.6, 79, 151 }, { 14.5, 62, 160, 0.55, 72, 161 }, { 16, 64, 165, 0, 70, 166 }
		}
	},
	{
		Id = "kempf", Owner = "Germany", Radius = 3, Entry = { 76, 156 }, Quiet = 0.15, Entrenched = 18,
		Units = { ["ger.rifle"] = 4, ["ger.panzer"] = 6, ["ger.tiger"] = 1, ["ger.stug"] = 2, ["ger.marder"] = 1, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 73, 160, 1, 86, 160 }, { 0.2, 73, 160, 1, 86, 160 }, { 0.6, 80, 171, 1, 92, 171 }, { 1.3, 84, 172, 0.95, 96, 169 }, { 3, 98, 163, 0.9, 106, 161 },
			{ 6.8, 96, 154, 0.8, 105, 153 }, { 7.1, 98, 143, 0.75, 106, 141 }, { 9.3, 94, 142, 0.7, 102, 140 }, { 11.8, 94, 142, 0.7, 102, 140 },
			{ 13, 96, 154, 0.7, 105, 153 }, { 15, 98, 163, 0.7, 106, 161 }, { 17, 84, 172, 0.7, 96, 169 }, { 18.5, 73, 160, 0.7, 86, 160 }, { 31.5, 73, 160, 0.6, 86, 160 },
			{ 32.2, 60, 170, 0.5, 68, 172 }, { 38, 50, 195, 0.5, 62, 195 }, { 40, 50, 198, 0.45, 62, 198 }, { 48.4, 52, 202, 0.4, 60, 202 }, { 49.3, 44, 203, 0.35, 50, 205 }
		}
	},
	{
		Id = "raus", Owner = "Germany", Radius = 2, Entry = { 66, 180 }, Quiet = 0.15, Entrenched = -1,
		Units = { ["ger.rifle"] = 6, ["ger.gun"] = 1 },
		Keys =
		{
			{ -1, 70, 178, 1, 88, 189 }, { 31.5, 70, 178, 0.8, 88, 189 }, { 33, 66, 182, 0.7, 80, 192 }, { 38, 63, 196, 0.6, 72, 200 }, { 48.4, 62, 203, 0.5, 68, 207 },
			{ 49.3, 48, 206, 0.45, 56, 207 }
		}
	},
	{
		Id = "ss2", Owner = "Germany", Radius = 3, Entry = { 30, 206 },
		Units = { ["ger.panzer"] = 6, ["ger.grenadier"] = 5, ["ger.tiger"] = 1, ["ger.stug"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 36, 29, 206, 0 }, { 37, 22, 199, 1, 32, 201 }, { 39, 22, 195, 1, 32, 196 }, { 43, 22, 195, 0.9, 32, 196 }, { 45, 13, 190, 0.9, 25, 195 },
			{ 49, 15, 192, 0.8, 30, 199 }
		}
	},
	{
		Id = "13a", Owner = "USSR", Radius = 2, Entry = { 54, 61 }, Entrenched = -1, Quiet = 0.09,
		Units = { ["sov.rifle"] = 14, ["sov.atgun"] = 6, ["sov.gun"] = 3 },
		Keys =
		{
			{ -1, 44, 44, 1, 64, 44 }, { 0.25, 44, 44, 1, 64, 44 }, { 1, 44, 53, 0.7, 64, 52 }, { 2, 44, 56, 0.6, 62, 54 }, { 10, 44, 56, 0.6, 62, 54 },
			{ 13, 44, 44, 0.7, 64, 44 }, { 21, 39, 36, 0.8, 56, 35 }, { 29, 35, 31, 0.8, 48, 40 }, { 31.5, 32, 24, 0.75, 38, 22 }, { 41, 14, 18, 0.6, 20, 25 },
			{ 44, 6, 10, 0.6, 6, 15 }, { 49, 6, 10, 0.6, 6, 15 }
		}
	},
	{
		Id = "13b", Owner = "USSR", Radius = 2, Entry = { 54, 68 }, Entrenched = -1, Quiet = 0.09,
		Units = { ["sov.rifle"] = 12, ["sov.atgun"] = 6, ["sov.gun"] = 4, ["sov.katyusha"] = 2 },
		Keys =
		{
			{ -1, 43, 58, 1, 61, 55 }, { 10, 43, 58, 0.85, 61, 55 }, { 13, 44, 48, 0.85, 62, 47 }, { 21, 40, 38, 0.85, 55, 36 }, { 29, 35, 32, 0.8, 48, 28 },
			{ 31.5, 34, 26, 0.75, 44, 22 }, { 41, 12, 14, 0.6, 15, 20 }, { 44, 8, 10, 0.6, 9, 16 }, { 49, 8, 10, 0.6, 9, 16 }
		}
	},
	{
		Id = "2ta", Owner = "USSR", Radius = 3, Entry = { 54, 74 }, Feed = { 7, 49, 2 }, Quiet = 0.09,
		Units = { ["sov.t34"] = 12, ["sov.t70"] = 4, ["sov.kv1"] = 1 },
		Keys =
		{
			{ -1, 48, 68, 1, 60, 68 }, { 0.5, 48, 68, 1, 60, 68 }, { 1, 47, 54, 1, 56, 54 }, { 1.5, 47, 58, 0.8, 56, 57 }, { 10, 47, 58, 0.75, 56, 57 },
			{ 13, 48, 47, 0.8, 58, 46 }, { 21, 40, 35, 0.85, 54, 36 }, { 29, 36, 30, 0.8, 46, 28 }, { 31.5, 35, 26, 0.75, 43, 22 }, { 41, 11, 14, 0.6, 14, 18 },
			{ 49, 7, 11, 0.6, 9, 14 }
		}
	},
	{
		Id = "48a", Owner = "USSR", Radius = 2, Entry = { 79, 61 }, Entrenched = -1, Quiet = 0.09,
		Units = { ["sov.rifle"] = 8, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ -1, 65, 43, 1, 80, 41 }, { 13, 65, 43, 0.9, 80, 41 }, { 21, 61, 34, 0.9, 76, 33 }, { 29, 56, 21, 0.85, 68, 20 }, { 31.3, 52, 16, 0.8, 62, 16 },
			{ 35, 37, 8, 0.7, 39, 14 }, { 41, 10, 5, 0.6, 12, 8 }, { 49, 7, 5, 0.6, 8, 8 }
		}
	},
	{
		Id = "70a", Owner = "USSR", Radius = 2, Entry = { 35, 61 }, Entrenched = -1, Quiet = 0.09,
		Units = { ["sov.rifle"] = 8, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ -1, 35, 44, 1, 43, 47 }, { 0.25, 35, 44, 1, 43, 47 }, { 1, 35, 46, 0.9, 43, 50 }, { 13, 35, 44, 0.9, 43, 45 }, { 21, 29, 36, 0.9, 36, 36 },
			{ 29, 26, 30, 0.85, 33, 28 }, { 35, 19, 22, 0.75, 23, 26 }, { 41, 9, 16, 0.6, 10, 22 }, { 49, 6, 16, 0.6, 7, 20 }
		}
	},
	{
		Id = "kur", Owner = "USSR", Radius = 3, Entry = { 54, 90 }, Entrenched = -1,
		Units = { ["sov.rifle"] = 6, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ -1, 49, 93, 1, 59, 97 }, { 49, 49, 93, 1, 59, 97 }
		}
	},
	{
		Id = "11g", Owner = "USSR", Radius = 3, Entry = { 28, 5 }, Feed = { 8, 49, 2 },
		Units = { ["sov.guards"] = 12, ["sov.t34"] = 8, ["sov.gun"] = 3, ["sov.katyusha"] = 2 },
		Keys =
		{
			{ 6.9, 28, 5, 0 }, { 7.3, 17, 5, 1, 40, 5 }, { 8, 16, 5, 1, 41, 5 }, { 14, 15, 5, 0.9, 36, 6 }, { 21, 11, 6, 0.85, 27, 9 }, { 29, 11, 6, 0.8, 29, 10 },
			{ 41, 10, 5, 0.7, 11, 10 }, { 44, 6, 5, 0.6, 7, 10 }, { 49, 6, 5, 0.6, 7, 10 }
		}
	},
	{
		Id = "bry", Owner = "USSR", Radius = 3, Entry = { 129, 12 }, Feed = { 8, 49, 2 }, Quiet = 7.3,
		Units = { ["sov.rifle"] = 16, ["sov.t34"] = 8, ["sov.gun"] = 4, ["sov.katyusha"] = 2 },
		Keys =
		{
			{ -1, 104, 5, 0.35, 102, 30 }, { 6.9, 104, 5, 0.35, 102, 30 }, { 7.3, 104, 5, 1, 102, 30 }, { 8, 100, 5, 1, 98, 30 }, { 11, 92, 5, 0.9, 86, 28 },
			{ 21, 72, 8, 0.85, 70, 24 }, { 29, 62, 10, 0.8, 62, 18 }, { 30.9, 60, 14, 0.8, 60, 24 }, { 31.24, 50, 17, 0.8, 56, 23 }, { 35, 36, 5, 0.7, 36, 14 },
			{ 41, 12, 5, 0.6, 14, 10 }, { 44, 9, 5, 0.6, 10, 13 }, { 49, 9, 5, 0.6, 10, 13 }
		}
	},
	{
		Id = "6g", Owner = "USSR", Radius = 2, Entry = { 60, 136 }, Entrenched = -1, Quiet = -0.6,
		Units = { ["sov.guards"] = 14, ["sov.atgun"] = 6, ["sov.gun"] = 3 },
		Keys =
		{
			{ -1, 46, 155, 1, 74, 157 }, { 0.17, 46, 155, 1, 74, 157 }, { 1, 48, 149, 0.75, 72, 150 }, { 3.8, 49, 143, 0.55, 61, 138 }, { 7, 50, 142, 0.5, 63, 133 },
			{ 11.8, 50, 142, 0.5, 63, 133 }, { 18, 46, 155, 0.65, 61, 156 }, { 29, 46, 157, 1, 60, 158 }, { 29.9, 48, 160, 1, 60, 161 }, { 32, 43, 165, 0.95, 56, 165 },
			{ 33, 35, 178, 0.9, 43, 179 }, { 38, 30, 187, 0.85, 40, 188 }, { 49, 33, 192, 0.8, 41, 198 }
		}
	},
	{
		Id = "1ta", Owner = "USSR", Radius = 3, Entry = { 60, 128 }, Feed = { 7, 49, 1.5 }, Quiet = -0.06,
		Units = { ["sov.t34"] = 14, ["sov.t70"] = 4, ["sov.kv1"] = 1, ["sov.su152"] = 1, ["sov.rifle"] = 3 },
		Keys =
		{
			{ -1, 54, 139, 1, 68, 140 }, { 0.6, 54, 139, 1, 68, 140 }, { 1.2, 52, 147, 1, 70, 148 }, { 3.4, 52, 142, 0.75, 68, 139 }, { 5, 54, 139, 0.65, 67, 133 },
			{ 11.8, 54, 139, 0.6, 67, 133 }, { 18, 50, 151, 0.6, 67, 152 }, { 29, 54, 155, 1, 66, 157 }, { 31, 44, 173, 0.9, 56, 174 }, { 33, 25, 189, 0.8, 31, 188 },
			{ 37, 24, 192, 0.7, 32, 192 }, { 43, 24, 192, 0.55, 32, 192 }, { 49, 24, 192, 0.55, 32, 192 }
		}
	},
	{
		Id = "7g", Owner = "USSR", Radius = 2, Entry = { 112, 176 }, Entrenched = -1, Quiet = 0.15,
		Units = { ["sov.guards"] = 8, ["sov.atgun"] = 3, ["sov.gun"] = 2 },
		Keys =
		{
			{ -1, 83, 172, 1, 100, 180 }, { 0.4, 83, 172, 1, 100, 180 }, { 1.3, 90, 176, 0.85, 104, 183 }, { 3, 101, 168, 0.8, 110, 170 }, { 7, 104, 158, 0.8, 112, 160 },
			{ 13, 104, 158, 0.8, 112, 160 }, { 17, 90, 176, 0.85, 104, 183 }, { 18.5, 83, 172, 0.9, 100, 180 }, { 29, 83, 172, 1, 100, 180 }, { 31.6, 80, 171, 1, 92, 171 },
			{ 31.75, 74, 160, 1, 84, 160 }, { 33, 62, 174, 0.95, 69, 176 }, { 38, 63, 190, 0.9, 72, 193 }, { 40, 62, 195, 0.85, 70, 198 }, { 48.5, 60, 201, 0.8, 66, 205 },
			{ 49.3, 58, 202, 0.8, 64, 205 }
		}
	},
	{
		Id = "69a", Owner = "USSR", Radius = 2, Entry = { 100, 130 }, Quiet = 0.15,
		Units = { ["sov.rifle"] = 9, ["sov.atgun"] = 2, ["sov.gun"] = 1 },
		Keys =
		{
			{ -1, 78, 150, 1, 86, 151 }, { 3, 79, 150, 1, 86, 152 }, { 7, 80, 146, 0.8, 86, 148 }, { 9.3, 93, 137, 0.65, 100, 139 }, { 13, 90, 138, 0.65, 98, 140 },
			{ 18.5, 76, 153, 0.75, 88, 154 }, { 29, 74, 156, 1, 88, 156 }, { 31.75, 73, 158, 1, 84, 158 }, { 33, 60, 177, 0.95, 68, 179 }, { 38, 50, 191, 0.9, 62, 192 },
			{ 40, 50, 194, 0.85, 62, 195 }, { 48.5, 52, 199, 0.8, 60, 200 }, { 49.3, 52, 201, 0.8, 60, 202 }
		}
	},
	{
		Id = "40a", Owner = "USSR", Radius = 2, Entry = { 35, 128 }, Entrenched = -1, Quiet = 29,
		Units = { ["sov.rifle"] = 8, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ -1, 28, 151, 1, 44, 155 }, { 29, 28, 151, 1, 44, 155 }, { 32, 24, 160, 0.95, 34, 163 }, { 33, 11, 168, 0.9, 22, 166 }, { 38, 5, 172, 0.85, 14, 171 },
			{ 44, 5, 172, 0.85, 14, 171 }, { 46, 8, 166, 0.7, 18, 165 }, { 49, 5, 172, 0.75, 14, 171 }
		}
	},
	{
		Id = "5gta", Owner = "USSR", Radius = 3, Entry = { 129, 124 }, Feed = { 7.5, 49, 1.5 },
		Units = { ["sov.t34"] = 16, ["sov.t70"] = 8, ["sov.churchill"] = 1, ["sov.rifle"] = 3 },
		Keys =
		{
			{ 1.9, 129, 124, 0 }, { 2.1, 129, 122, 1, 129, 128 }, { 4.9, 95, 128, 1, 98, 136 }, { 7.33, 92, 130, 1, 96, 136 }, { 7.45, 87, 132, 1, 90, 137 },
			{ 8, 88, 132, 0.58, 91, 137 }, { 11.8, 88, 132, 0.6, 91, 137 }, { 13, 84, 136, 0.65, 92, 143 }, { 18, 74, 150, 0.7, 84, 153 }, { 29, 64, 158, 1, 74, 159 },
			{ 31, 54, 179, 0.85, 62, 180 }, { 33, 39, 184, 0.75, 48, 185 }, { 37, 32, 191, 0.65, 38, 192 }, { 43, 32, 191, 0.5, 38, 192 }, { 47, 44, 202, 0.5, 49, 206 },
			{ 49, 44, 202, 0.5, 49, 206 }
		}
	},
	{
		Id = "5ga", Owner = "USSR", Radius = 2, Entry = { 129, 128 },
		Units = { ["sov.guards"] = 14, ["sov.atgun"] = 4, ["sov.gun"] = 3 },
		Keys =
		{
			{ 4.4, 129, 128, 0 }, { 4.6, 129, 126, 1, 129, 131 }, { 5.9, 69, 128, 1, 89, 130 }, { 11.8, 69, 128, 0.8, 89, 130 }, { 18, 61, 152, 0.8, 76, 155 },
			{ 29, 61, 157, 1, 72, 158 }, { 31, 50, 172, 0.95, 61, 173 }, { 33, 33, 182, 0.9, 40, 183 }, { 38, 27, 188, 0.85, 35, 188 }, { 49, 26, 190, 0.8, 34, 190 }
		}
	},
	{
		Id = "stp", Owner = "USSR", Radius = 3, Entry = { 129, 151 },
		Units = { ["sov.rifle"] = 14, ["sov.t34"] = 5, ["sov.gun"] = 4, ["sov.katyusha"] = 2 },
		Keys =
		{
			{ 13.4, 129, 151, 0 }, { 13.6, 129, 147, 1, 129, 154 }, { 18, 84, 144, 1, 88, 146 }, { 23, 78, 151, 1, 88, 152 }, { 29, 72, 155, 1, 86, 156 },
			{ 31.75, 70, 158, 1, 80, 158 }, { 33, 58, 173, 0.95, 66, 174 }, { 38, 52, 188, 0.9, 64, 189 }, { 40, 52, 192, 0.85, 64, 193 }, { 48.5, 50, 200, 0.8, 62, 201 },
			{ 49.3, 53, 203, 0.8, 59, 204 }
		}
	}
}

-- Who holds each landmark in history. "con" is fought over. Actor names are set in tools/historia/kursk-map.json.
-- City: the three cities the USSR must free to win in Play.
Landmarks =
{
	{ Actor = "Orel", City = true, Own = { { -1, "Germany" }, { 31.24, "USSR" } } },
	{ Actor = "Karachev", Own = { { -1, "Germany" }, { 41, "USSR" } } },
	{ Actor = "Maloarkhangelsk", Own = { { -1, "USSR" } } },
	{ Actor = "Ponyri", Own = { { -1, "USSR" }, { 2, "con" }, { 3, "USSR" }, { 4, "con" }, { 13, "USSR" } } },
	{ Actor = "Olkhovatka", Own = { { -1, "USSR" } } },
	{ Actor = "Teploye", Own = { { -1, "USSR" }, { 5, "con" }, { 8, "USSR" } } },
	{ Actor = "Kursk", Own = { { -1, "USSR" } } },
	{ Actor = "Oboyan", Own = { { -1, "USSR" } } },
	{ Actor = "Prokhorovka", Own = { { -1, "USSR" } } },
	{ Actor = "Hill252", Own = { { -1, "USSR" }, { 6, "Germany" }, { 13, "USSR" } } },
	{ Actor = "Cherkasskoye", Own = { { -1, "USSR" }, { 1, "Germany" }, { 18, "USSR" } } },
	{ Actor = "Belgorod", City = true, Own = { { -1, "Germany" }, { 31.75, "USSR" } } },
	{ Actor = "Tomarovka", Own = { { -1, "Germany" }, { 32.3, "USSR" } } },
	{ Actor = "Bogodukhov", Own = { { -1, "Germany" }, { 33, "USSR" } } },
	{ Actor = "Akhtyrka", Own = { { -1, "Germany" }, { 33, "con" } } },
	{ Actor = "Kharkov", City = true, Own = { { -1, "Germany" }, { 49, "USSR" } } }
}

-- Dated events shown in the panel: day and text key. The first two are the decisions of April.
Events =
{
	{ -88, "event-zhukov" }, { -81, "event-order-6" }, { -0.33, "event-butovo" }, { -0.06, "event-vatutin-guns" },
	{ 0.09, "event-barrage" }, { 0.23, "event-9th-army" }, { 0.3, "event-panthers" }, { 0.67, "event-bykovka" }, { 0.7, "event-ferdinands" },
	{ 0.8, "event-kempf" }, { 1, "event-16tc" }, { 1.3, "event-cherkasskoye" }, { 1.6, "event-reserves" }, { 2, "event-ponyri-half" },
	{ 3, "event-ponyri-back" }, { 3.4, "event-gostishchevo" }, { 4, "event-9th-stalled" }, { 4.5, "event-psel" }, { 5.1, "event-sicily" },
	{ 5.4, "event-north-ends" }, { 5.7, "event-psel-bridgehead" }, { 6, "event-hill-252" }, { 6.95, "event-rzhavets" },
	{ 7.35, "event-prokhorovka" }, { 7.4, "event-kutuzov" }, { 7.8, "event-prokhorovka-evening" }, { 8, "event-hitler" }, { 9.17, "event-roland" },
	{ 10, "event-central" }, { 11.8, "event-withdraw" }, { 12, "event-ss-leaves" }, { 13, "event-9th-back" }, { 14, "event-kromy" },
	{ 18, "event-south-back" }, { 21, "event-hagen" }, { 24, "event-bolkhov" }, { 29, "event-rumyantsev" }, { 31.24, "event-orel" },
	{ 31.75, "event-belgorod" }, { 31.99, "event-salute" }, { 32.3, "event-tomarovka" }, { 33, "event-bogodukhov" }, { 37, "event-counter" },
	{ 40, "event-kempf-dismissed" }, { 41, "event-karachev" }, { 44, "event-kutuzov-ends" }, { 44.2, "event-akhtyrka" }, { 47, "event-manstein" },
	{ 49, "event-kharkov" }
}

-- Where Watch stops, with a card: day, text key and the place the card is about (x, y)
Moments =
{
	{ 0.1, "moment-guns", 56, 155 },
	{ 2, "moment-ponyri", 60, 54 },
	{ 7.36, "moment-prokhorovka", 88, 135 },
	{ 14.5, "moment-orel", 74, 20 },
	{ 31.8, "moment-salute", 78, 160 },
	{ 49, "moment-end", 56, 204 }
}

-- What a paused battle has dots for: text key, and a place (x, y) or the units it is about
Details =
{
	{ "kursk", 53, 95 },
	{ "mines", 53, 150 },
	{ "ponyri", 60, 55 },
	{ "prokhorovka", 90, 133 },
	{ "ditch", 86, 139 },
	{ "psel", 72, 134 },
	{ "orel", 54, 20 },
	{ "belgorod", 78, 160 },
	{ "kharkov", 56, 204 },
	{ "tiger", Units = "ger.tiger" },
	{ "panther", Units = "ger.panther" },
	{ "ferdinand", Units = "ger.ferdinand" },
	{ "t34", Units = "sov.t34" }
}

-- Where the camera looks in Watch: day, x, y
CameraTrack =
{
	{ -1, 54, 92 }, { -0.8, 56, 50 }, { -0.62, 56, 50 }, { -0.4, 56, 156 }, { 0.12, 58, 156 }, { 0.3, 56, 48 }, { 0.62, 56, 48 }, { 0.72, 64, 153 },
	{ 1, 76, 164 }, { 1.2, 52, 56 }, { 2.3, 59, 55 }, { 2.7, 64, 148 }, { 3.3, 80, 152 }, { 3.6, 66, 142 }, { 4.1, 112, 124 }, { 4.6, 96, 130 },
	{ 5, 72, 134 }, { 5.2, 48, 59 }, { 5.6, 48, 59 }, { 5.8, 74, 132 }, { 6.2, 84, 135 }, { 6.9, 96, 148 }, { 7.2, 87, 134 }, { 8.1, 87, 134 },
	{ 8.4, 92, 16 }, { 8.9, 30, 6 }, { 9.2, 84, 142 }, { 9.8, 84, 142 }, { 10.2, 56, 52 }, { 11.2, 56, 50 }, { 11.7, 78, 140 }, { 12.6, 72, 154 },
	{ 13, 56, 46 }, { 15, 78, 18 }, { 17, 62, 30 }, { 18.5, 64, 156 }, { 21, 58, 22 }, { 25, 24, 10 }, { 28, 58, 20 },
	{ 29, 66, 157 }, { 30.4, 66, 160 }, { 30.9, 55, 19 }, { 31.4, 53, 19 }, { 31.6, 77, 160 }, { 32.4, 72, 162 }, { 33, 30, 190 }, { 36, 30, 190 },
	{ 37, 28, 196 }, { 39.5, 28, 196 }, { 40, 58, 195 }, { 40.8, 58, 195 }, { 41, 10, 8 }, { 41.8, 10, 8 }, { 42.5, 58, 196 }, { 44, 10, 184 },
	{ 46.4, 10, 184 }, { 47, 54, 202 }, { 49, 56, 203 }
}

-- Air raids in Watch and Play: day, target cell and, when it is not Germany's, whose. German air power was
-- strong over the south until about 10 July; during Kutuzov the Soviet air armies flew the larger share.
Raids =
{
	{ 0.2, 53, 154 }, { 0.5, 60, 47 }, { 3.35, 83, 155 }, { 5.6, 74, 127 },
	{ 8.3, 90, 20, "USSR" }, { 21.5, 40, 26, "USSR" }, { 29.05, 66, 160, "USSR" }, { 37.5, 26, 200, "USSR" }
}

Find = function(name)
	for _, l in ipairs(Landmarks) do
		if l.Actor == name then
			return l
		end
	end
end

Weather = function()
	-- Summer heat and dust. Two moments are sourced: the dark hours before the attack of 5 July,
	-- and low cloud turning to thunderstorms on the afternoon of 12 July.
	local hour = (Day % 1) * 24
	local night = 0
	if Day > -0.2 and Day < 0.2 then
		night = hour > 12 and (hour - 19.2) / 4.8 or 1 - hour / 4.8
		night = math.max(0, math.min(1, night))
	end
	local storm = 0
	if Day > 7.25 and Day < 7.95 then
		storm = math.max(0, math.min(1, (Day - 7.25) / 0.2, (7.95 - Day) / 0.1))
	end
	Lighting.Red = 1 - 0.45 * night - 0.18 * storm
	Lighting.Green = 1 - 0.4 * night - 0.14 * storm
	Lighting.Blue = 1 - 0.2 * night - 0.06 * storm
	Lighting.Ambient = 1 - 0.25 * night - 0.12 * storm
end

-- The groups a Soviet commander would throw at a break-in toward Kursk, and how close is too close (cells)
KurskReserves = { kur = true, ["13b"] = true, ["2ta"] = true, ["1ta"] = true, ["5gta"] = true, ["5ga"] = true, ["69a"] = true }
KurskAlarmRange = 14

-- Play against the Soviet bot: German units near Kursk bring the reserves of both fronts down on them.
-- When the town is safe again the reserves go back to the plan.
DefendKursk = function()
	if not USSR.IsBot then
		return
	end

	local kursk = Find("Kursk").Ref
	local threat = false
	for _, a in ipairs(Map.ActorsInCircle(kursk.CenterPosition, WDist.FromCells(KurskAlarmRange))) do
		if a.Owner == Germany and a.HasProperty("Move") and not a.IsDead then
			threat = true
			break
		end
	end

	if threat and not KurskAlarm then
		Report("kursk in danger")
	end
	KurskAlarm = threat

	for _, group in ipairs(Groups) do
		if KurskReserves[group.Id] then
			group.Recalled = threat
			if threat then
				for _, a in ipairs(Alive(group)) do
					if a.IsIdle then
						a.AttackMove(kursk.Location + CVec.New(0, 3), 3)
					end
				end
			end
		end
	end
end

Judge = function()
	if Decided then
		return
	end

	DefendKursk()

	-- Germany's goal was Kursk: taking it and keeping it for two days is Citadel succeeding
	local kursk = Find("Kursk")
	if kursk.Holder == "Germany" then
		KurskHeldSince = KurskHeldSince or Day
	else
		KurskHeldSince = nil
	end

	local cities, total = Holds("USSR", "City")
	local germanWins, sovietWins = false, false
	if KurskHeldSince ~= nil and Day - KurskHeldSince >= KurskHoldDays then
		germanWins = true
	elseif cities == total and kursk.Holder ~= "Germany" then
		sovietWins = true -- Orel, Belgorod and Kharkov are free
	elseif Day >= LastDay + 0.45 then
		germanWins = true -- 23 August is over and a city is still German
	end

	if not germanWins and not sovietWins then
		return
	end

	Decided = true
	Historia.Quiz(12)
	Report(germanWins and "germany wins" or "ussr wins")
	local humanWins = (Human == USSR and sovietWins) or (Human == Germany and germanWins)
	Historia.Set("caption", UserInterface.GetFluentMessage(humanWins and "ending-won" or "ending-lost") .. "\n\n" .. UserInterface.GetFluentMessage("ending-history"))
	if humanWins then
		Human.MarkCompletedObjective(Objective)
	else
		Human.MarkFailedObjective(Objective)
	end
end
