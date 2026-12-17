--[[
   Battle of Moscow, 30 September 1941 to 7 January 1942.

   The battle's data and its own rules; the engine is mods/ra/scripts/historia-battle.lua.
   Everything is a function of the calendar. Day 0 is 30 September 1941, day 99 is 7 January 1942.
   A day's number is its date: day 38.33 is 7 November, 08:00.
   Each army group has keyframes: where it stands and how strong it is on a given day.

   Facts and dates: reports/Moscow battle game accuracy.md. Spec: docs/moscow-spec.md.
   Positions are cells of tools/historia/moscow-layout.json (x east, y south). The map stretches the
   north-west approaches, so get a cell from a real position with: python3 tools/historia/place.py moscow <km east> <km north>

   The report found no traced front line for any date and no German tank table. The lines below are put
   together from its dated places and its reconstructed lines for 5 December and 7 January, and the unit mix
   from its force table: both are estimates.
]]

Chapters =
{
	{ From = 0, To = 10, Ticks = 2400 },  -- 30 Sep - 9 Oct: Typhoon
	{ From = 10, To = 38, Ticks = 3600 }, -- 10 Oct - 6 Nov: mud and the Mozhaisk line
	{ From = 38, To = 66, Ticks = 3750 }, -- 7 Nov - 4 Dec: the parade and the last push
	{ From = 66, To = 77, Ticks = 3000 }, -- 5 - 15 Dec: the counter-blow
	{ From = 77, To = 99, Ticks = 2250 }  -- 16 Dec - 7 Jan: stand fast
}

LastDay = 99

-- Day 0
Start = { 30, 9, 1941 }

-- Which side each player fights for; the first side named is the one that held the ground at the start
Sides = { USSR = "USSR", Germany = "Germany" }
SideNames = { "USSR", "Germany" }

-- The players a person can take, and where their camera starts
Humans = { "USSR", "Germany" }
StartCamera = { USSR = { 137, 94 }, Germany = { 12, 122 } }

-- Not used: the menu background is the Stalingrad map
ShellLoop = { From = 58, To = 62, Camera = { 120, 70, 130, 80 } }

RaidOwner = "Germany"

Setup = function()
	USSR = Owners.USSR
	Germany = Owners.Germany
end

-- Watch: a unit more than this many cells behind its place stops fighting its way there and drives.
-- In October the front moved 250 km in two weeks; units that fight for every cell fall behind it.
CatchUp = 9

-- Days Germany must hold the Kremlin to win
MoscowHoldDays = 2

-- The day the counter-offensive began. From then on the USSR wins by holding the four towns below at once.
CounterDay = 66

-- Every group's unit numbers below are multiplied by this. 1.1 puts about 390 units on the map on 5 December.
ArmyScale = 1.1
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Keyframe: { day, x, y, strength [, x2, y2] }. With x2, y2 the group stands in a line from x, y to x2, y2.
-- Entry: where reinforcements come from. Radius: how far units spread around their place.
-- Entrenched: the day from which its units are dug in (the Mozhaisk line, the Nara, Tula; the Germans once
-- they stop for the winter).
-- Leaves: the day from which a shrinking group is leaving the map, not dying (the 2nd Panzer Army goes back
-- off the south edge, toward Orel).
-- Pocket: one of the four armies surrounded west of Vyazma. See Supply below.
--
-- The German armies enter from the west edge on 2 to 6 October (the 30 September line is 30 to 80 km west of
-- the map) and Guderian's from the south edge at the end of October (Orel and Bryansk are south of it).
Groups =
{
	{
		Id = "9a", Owner = "Germany", Radius = 2, Entry = { 2, 73 }, Entrenched = 77,
		Units = { ["ger.rifle"] = 18, ["ger.gun"] = 3, ["ger.pak"] = 2 },
		Keys =
		{
			{ 2.5, 2, 73, 0 }, { 4, 2, 51, 1, 2, 92 }, { 7, 6, 62, 1, 10, 108 }, { 13, 7, 66, 1, 11, 110 }, { 15, 18, 45, 1, 29, 50 },
			{ 19, 5, 20, 1, 62, 13 }, { 66, 5, 20, 0.9, 62, 13 }, { 77, 5, 24, 0.85, 58, 20 }, { 86, 5, 28, 0.8, 40, 30 }, { 93, 8, 32, 0.75, 35, 41 },
			{ 99, 17, 40, 0.7, 33, 48 }
		}
	},
	{
		Id = "27k", Owner = "Germany", Radius = 2, Entry = { 2, 62 }, Entrenched = 77,
		Units = { ["ger.rifle"] = 6, ["ger.gun"] = 1 },
		Keys =
		{
			{ 3, 2, 62, 0 }, { 5, 3, 58, 1, 2, 70 }, { 13, 12, 54, 1, 18, 66 }, { 17, 75, 24, 1, 92, 30 }, { 46, 75, 24, 1, 92, 30 },
			{ 50, 80, 24, 0.95, 101, 30 }, { 66, 80, 24, 0.9, 101, 30 }, { 70, 77, 24, 0.85, 90, 31 }, { 77, 66, 27, 0.8, 77, 34 }, { 86, 58, 42, 0.75, 63, 54 },
			{ 99, 58, 42, 0.7, 63, 54 }
		}
	},
	{
		Id = "41k", Owner = "Germany", Radius = 3, Entry = { 2, 86 }, Entrenched = 86,
		Units = { ["ger.pz3"] = 3, ["ger.pz4"] = 1, ["ger.pz38"] = 1, ["ger.motor"] = 3, ["ger.rifle"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 2, 2, 86, 0 }, { 3.5, 4, 77, 1, 4, 92 }, { 7, 14, 81, 1, 16, 100 }, { 10, 27, 79, 1, 30, 94 }, { 12, 37, 51, 1, 42, 42 },
			{ 14, 69, 22, 0.95, 76, 23 }, { 17, 69, 13, 0.9, 76, 21 }, { 45, 69, 13, 0.85, 76, 21 }, { 47, 78, 25, 0.85, 85, 31 }, { 54, 96, 44, 0.8, 102, 48 },
			{ 57, 113, 41, 0.75, 120, 45 }, { 61, 124, 58, 0.7, 129, 66 }, { 66, 124, 58, 0.6, 129, 66 }, { 69, 113, 51, 0.55, 116, 61 }, { 73, 96, 46, 0.5, 101, 54 },
			{ 76, 87, 49, 0.5, 90, 58 }, { 81, 75, 58, 0.45, 76, 67 }, { 86, 65, 58, 0.45, 67, 67 }, { 99, 65, 58, 0.45, 67, 67 }
		}
	},
	{
		Id = "56k", Owner = "Germany", Radius = 3, Entry = { 2, 97 }, Entrenched = 86,
		Units = { ["ger.pz3"] = 2, ["ger.pz4"] = 1, ["ger.pz38"] = 3, ["ger.motor"] = 2, ["ger.rifle"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 2, 2, 97, 0 }, { 3.5, 4, 94, 1, 4, 104 }, { 7, 18, 116, 1, 22, 122 }, { 14, 18, 116, 1, 22, 122 }, { 18, 30, 73, 0.95, 32, 88 },
			{ 26, 67, 27, 0.9, 75, 29 }, { 45, 70, 27, 0.85, 79, 30 }, { 50, 85, 34, 0.85, 92, 38 }, { 54, 95, 44, 0.8, 101, 49 }, { 57, 114, 43, 0.75, 120, 47 },
			{ 58.5, 127, 58, 0.75, 137, 44 }, { 60.5, 124, 58, 0.7, 129, 62 }, { 66, 124, 58, 0.6, 129, 62 }, { 69, 116, 45, 0.55, 118, 52 }, { 73, 101, 42, 0.5, 102, 47 },
			{ 76, 88, 43, 0.5, 89, 49 }, { 81, 74, 49, 0.45, 75, 57 }, { 86, 63, 49, 0.45, 65, 57 }, { 99, 63, 49, 0.45, 65, 57 }
		}
	},
	{
		Id = "5k", Owner = "Germany", Radius = 2, Entry = { 2, 94 }, Entrenched = 86,
		Units = { ["ger.rifle"] = 9, ["ger.gun"] = 2, ["ger.stug"] = 1 },
		Keys =
		{
			{ 3, 2, 94, 0 }, { 5, 4, 87, 1, 4, 100 }, { 7, 8, 90, 1, 13, 106 }, { 14, 8, 92, 1, 13, 106 }, { 20, 40, 88, 1, 42, 98 },
			{ 27, 69, 61, 0.95, 70, 69 }, { 46, 69, 61, 0.95, 70, 69 }, { 51, 85, 60, 0.9, 86, 69 }, { 55, 106, 57, 0.85, 108, 64 }, { 58, 118, 73, 0.8, 128, 71 },
			{ 61, 118, 75, 0.75, 130, 72 }, { 66, 118, 75, 0.7, 130, 72 }, { 69, 112, 66, 0.65, 120, 72 }, { 73, 98, 61, 0.6, 103, 70 }, { 76, 89, 63, 0.55, 90, 72 },
			{ 81, 69, 64, 0.5, 70, 73 }, { 86, 66, 69, 0.5, 67, 78 }, { 99, 66, 69, 0.5, 67, 78 }
		}
	},
	{
		Id = "46k", Owner = "Germany", Radius = 3, Entry = { 2, 170 }, Entrenched = 86,
		Units = { ["ger.pz3"] = 4, ["ger.pz4"] = 1, ["ger.motor"] = 1, ["ger.rifle"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ 2, 2, 170, 0 }, { 4, 8, 164, 1, 12, 170 }, { 7, 17, 130, 1, 21, 126 }, { 14, 17, 130, 1, 21, 126 }, { 19, 41, 102, 0.95, 43, 108 },
			{ 27, 70, 70, 0.9, 72, 79 }, { 38, 75, 73, 0.85, 76, 82 }, { 46.5, 75, 73, 0.85, 76, 82 }, { 51, 85, 73, 0.8, 86, 82 }, { 55, 95, 70, 0.75, 98, 81 },
			{ 58, 112, 73, 0.7, 114, 79 }, { 61, 116, 76, 0.65, 117, 82 }, { 66, 116, 76, 0.55, 117, 82 }, { 70, 107, 73, 0.5, 108, 81 }, { 76, 93, 75, 0.5, 94, 84 },
			{ 81, 73, 78, 0.45, 74, 87 }, { 86, 69, 79, 0.45, 71, 91 }, { 99, 69, 79, 0.45, 71, 91 }
		}
	},
	{
		Id = "40k", Owner = "Germany", Radius = 3, Entry = { 2, 164 }, Entrenched = 86,
		Units = { ["ger.pz3"] = 4, ["ger.pz4"] = 1, ["ger.motor"] = 1, ["ger.rifle"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ 2, 2, 164, 0 }, { 4, 5, 160, 1, 9, 158 }, { 7, 23, 128, 1, 25, 132 }, { 9, 42, 104, 1, 44, 108 }, { 14, 64, 106, 0.95, 65, 112 },
			{ 18, 73, 106, 0.9, 74, 110 }, { 23, 79, 98, 0.9, 83, 106 }, { 38, 78, 85, 0.85, 80, 94 }, { 46.5, 78, 85, 0.85, 80, 94 }, { 51, 87, 84, 0.8, 87, 92 },
			{ 57, 102, 79, 0.75, 104, 88 }, { 61, 112, 82, 0.65, 114, 90 }, { 66, 112, 82, 0.55, 114, 90 }, { 70, 106, 81, 0.5, 107, 90 }, { 76, 95, 84, 0.5, 95, 92 },
			{ 81, 80, 87, 0.45, 82, 94 }, { 86, 79, 88, 0.45, 80, 96 }, { 99, 79, 88, 0.45, 80, 96 }
		}
	},
	{
		Id = "4an", Owner = "Germany", Radius = 2, Entry = { 2, 124 }, Entrenched = 28,
		Units = { ["ger.rifle"] = 12, ["ger.gun"] = 2, ["ger.pak"] = 1 },
		Keys =
		{
			{ 3, 2, 124, 0 }, { 4.5, 2, 113, 1, 2, 134 }, { 7, 2, 112, 1, 5, 140 }, { 13.5, 4, 114, 1, 6, 136 }, { 18, 34, 104, 0.95, 37, 116 },
			{ 22, 74, 106, 0.95, 78, 118 }, { 27, 89, 98, 0.9, 91, 108 }, { 62, 89, 98, 0.85, 91, 108 }, { 63.2, 96, 96, 0.85, 98, 106 }, { 65, 89, 98, 0.8, 91, 108 },
			{ 72, 89, 98, 0.8, 91, 108 }, { 81, 86, 98, 0.7, 88, 108 }, { 86, 81, 100, 0.65, 84, 108 }, { 99, 81, 100, 0.6, 84, 108 }
		}
	},
	{
		Id = "4ac", Owner = "Germany", Radius = 2, Entry = { 2, 144 }, Entrenched = 28,
		Units = { ["ger.rifle"] = 8, ["ger.gun"] = 2, ["ger.pak"] = 1 },
		Keys =
		{
			{ 3, 2, 144, 0 }, { 4.5, 2, 142, 1, 2, 154 }, { 7, 6, 142, 1, 14, 136 }, { 13.5, 7, 140, 1, 14, 136 }, { 18, 64, 124, 0.95, 67, 136 },
			{ 23, 88, 111, 0.95, 101, 123 }, { 61.9, 88, 111, 0.85, 101, 123 }, { 63, 96, 103, 0.85, 108, 106 }, { 65, 88, 111, 0.8, 101, 123 }, { 79, 88, 111, 0.8, 101, 123 },
			{ 87, 89, 114, 0.7, 92, 122 }, { 96, 83, 120, 0.6, 84, 128 }, { 99, 83, 120, 0.6, 84, 128 }
		}
	},
	{
		Id = "57k", Owner = "Germany", Radius = 3, Entry = { 2, 178 }, Entrenched = 28,
		Units = { ["ger.pz3"] = 3, ["ger.pz4"] = 1, ["ger.motor"] = 3, ["ger.rifle"] = 2, ["ger.gun"] = 1, ["ger.stug"] = 1 },
		Keys =
		{
			{ 2, 2, 178, 0 }, { 4, 7, 174, 1, 11, 170 }, { 5, 46, 148, 1, 49, 154 }, { 10, 59, 142, 1, 62, 146 }, { 12, 68, 136, 1, 70, 140 },
			{ 17, 76, 136, 0.95, 77, 140 }, { 18, 86, 134, 0.9, 88, 138 }, { 24, 100, 124, 0.9, 107, 132 }, { 66, 100, 124, 0.7, 107, 132 }, { 79, 100, 124, 0.7, 107, 132 },
			{ 87, 93, 126, 0.6, 95, 134 }, { 94, 83, 132, 0.55, 84, 140 }, { 99, 72, 134, 0.5, 73, 142 }
		}
	},
	{
		Id = "4as", Owner = "Germany", Radius = 2, Entry = { 2, 160 }, Entrenched = 28,
		Units = { ["ger.rifle"] = 12, ["ger.gun"] = 2, ["ger.pak"] = 1 },
		Keys =
		{
			{ 3, 2, 160, 0 }, { 4.5, 2, 156, 1, 2, 168 }, { 7, 23, 156, 1, 26, 162 }, { 12, 74, 156, 1, 76, 160 }, { 14, 79, 154, 0.95, 82, 158 },
			{ 24, 113, 141, 0.95, 114, 154 }, { 66, 113, 141, 0.8, 114, 154 }, { 76, 113, 141, 0.8, 114, 154 }, { 80, 101, 144, 0.75, 102, 156 }, { 87, 89, 148, 0.7, 90, 158 },
			{ 91, 76, 150, 0.65, 75, 158 }, { 99, 74, 150, 0.6, 73, 158 }
		}
	},
	{
		Id = "43k", Owner = "Germany", Radius = 2, Entry = { 2, 184 },
		Units = { ["ger.rifle"] = 5, ["ger.gun"] = 1 },
		Keys =
		{
			{ 4, 2, 184, 0 }, { 5.5, 5, 182, 1, 5, 188 }, { 10, 54, 184, 1, 64, 188 }, { 20, 77, 180, 1, 79, 188 }, { 31, 107, 170, 0.95, 113, 178 },
			{ 62, 107, 170, 0.9, 113, 178 }, { 64, 122, 168, 0.9, 125, 174 }, { 66, 112, 170, 0.8, 114, 176 }, { 76, 94, 170, 0.75, 95, 178 }, { 82, 83, 170, 0.7, 82, 182 },
			{ 87, 71, 170, 0.65, 70, 182 }, { 90, 62, 170, 0.6, 61, 182 }, { 99, 51, 184, 0.5, 54, 189 }
		}
	},
	{
		Id = "24k", Owner = "Germany", Radius = 3, Entry = { 129, 197 }, Leaves = 77,
		Units = { ["ger.pz3"] = 4, ["ger.pz4"] = 1, ["ger.motor"] = 2, ["ger.rifle"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 24, 129, 197, 0 }, { 26.5, 125, 197, 1, 134, 197 }, { 29, 134, 186, 1, 143, 186 }, { 48.5, 134, 186, 0.9, 143, 186 }, { 50, 146, 190, 0.9, 152, 192 },
			{ 53, 150, 182, 0.85, 155, 184 }, { 58, 145, 176, 0.8, 151, 172 }, { 63.5, 142, 174, 0.75, 146, 170 }, { 65.2, 146, 176, 0.7, 151, 172 }, { 70, 147, 184, 0.65, 153, 188 },
			{ 76, 141, 192, 0.6, 147, 194 }, { 79, 131, 197, 0.45, 142, 197 }, { 84, 129, 197, 0 }
		}
	},
	{
		Id = "47k", Owner = "Germany", Radius = 3, Entry = { 152, 197 }, Leaves = 71,
		Units = { ["ger.pz3"] = 3, ["ger.pz4"] = 1, ["ger.motor"] = 3, ["ger.rifle"] = 1, ["ger.gun"] = 1 },
		Keys =
		{
			{ 44, 152, 197, 0 }, { 47, 149, 197, 1, 156, 197 }, { 49.5, 151, 194, 1, 158, 193 }, { 54, 160, 180, 0.95, 183, 178 }, { 56.5, 158, 150, 0.9, 184, 178 },
			{ 61, 159, 162, 0.85, 184, 178 }, { 66, 159, 162, 0.75, 184, 178 }, { 68, 159, 166, 0.7, 174, 180 }, { 70, 158, 178, 0.65, 170, 188 }, { 72, 155, 192, 0.6, 166, 194 },
			{ 75, 150, 197, 0.45, 160, 197 }, { 79, 152, 197, 0 }
		}
	},
	{
		Id = "53k", Owner = "Germany", Radius = 2, Entry = { 121, 197 }, Leaves = 77,
		Units = { ["ger.rifle"] = 8, ["ger.gun"] = 2 },
		Keys =
		{
			{ 27, 121, 197, 0 }, { 31, 116, 188, 1, 131, 190 }, { 66, 116, 188, 0.8, 131, 190 }, { 74, 116, 188, 0.75, 131, 190 }, { 78, 119, 196, 0.7, 138, 197 },
			{ 82, 116, 197, 0.45, 132, 197 }, { 86, 121, 197, 0 }
		}
	},
	{
		Id = "p19", Owner = "USSR", Radius = 3, Entry = { 5, 110 }, Pocket = true,
		Units = { ["sov.rifle"] = 14, ["sov.t26"] = 2, ["sov.gun"] = 3, ["sov.atgun"] = 1 },
		Keys =
		{
			{ 0, 2, 104, 1, 6, 114 }, { 4, 5, 106, 1, 9, 116 }, { 7, 7, 112, 0.9, 11, 120 }, { 10, 7, 114, 0.55, 12, 120 }, { 12.5, 9, 116, 0.2, 12, 122 },
			{ 14, 10, 118, 0 }
		}
	},
	{
		Id = "p20", Owner = "USSR", Radius = 3, Entry = { 5, 124 }, Pocket = true,
		Units = { ["sov.rifle"] = 13, ["sov.t26"] = 1, ["sov.gun"] = 2, ["sov.atgun"] = 1 },
		Keys =
		{
			{ 0, 2, 118, 1, 5, 128 }, { 7, 7, 122, 0.9, 11, 128 }, { 10, 8, 122, 0.55, 11, 126 }, { 12.5, 9, 122, 0.2, 11, 126 }, { 14, 10, 124, 0 }
		}
	},
	{
		Id = "p24", Owner = "USSR", Radius = 3, Entry = { 5, 137 }, Pocket = true,
		Units = { ["sov.rifle"] = 10, ["sov.militia"] = 4, ["sov.t26"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ 0, 2, 134, 1, 5, 144 }, { 4, 4, 132, 0.95, 7, 140 }, { 7, 6, 128, 0.85, 11, 132 }, { 10, 8, 126, 0.5, 11, 130 }, { 12.5, 9, 126, 0.15, 11, 128 },
			{ 14, 10, 126, 0 }
		}
	},
	{
		Id = "p32", Owner = "USSR", Radius = 3, Entry = { 14, 124 }, Pocket = true,
		Units = { ["sov.rifle"] = 6, ["sov.militia"] = 6, ["sov.gun"] = 2, ["sov.atgun"] = 1 },
		Keys =
		{
			{ 0, 14, 114, 1, 16, 132 }, { 6, 14, 114, 1, 16, 132 }, { 7, 12, 118, 0.9, 14, 130 }, { 10, 11, 120, 0.5, 12, 128 }, { 12.5, 10, 122, 0.2, 12, 126 },
			{ 14, 11, 124, 0 }
		}
	},
	{
		Id = "31a", Owner = "USSR", Radius = 2, Entry = { 49, 10 },
		Units = { ["sov.rifle"] = 9, ["sov.gun"] = 2, ["sov.atgun"] = 1, ["sov.ski"] = 2 },
		Keys =
		{
			{ 0, 18, 42, 0.8, 20, 79 }, { 10, 18, 42, 0.8, 20, 79 }, { 13.5, 22, 38, 0.7, 25, 47 }, { 17, 46, 25, 0.6, 54, 17 }, { 21, 75, 8, 0.6, 91, 16 },
			{ 60, 75, 8, 0.7, 91, 16 }, { 66, 75, 8, 1, 91, 16 }, { 68, 77, 24, 1, 86, 28 }, { 77, 69, 25, 0.95, 76, 31 }, { 86, 53, 34, 0.9, 59, 42 },
			{ 93, 45, 42, 0.85, 49, 49 }, { 99, 39, 45, 0.75, 42, 57 }
		}
	},
	{
		Id = "29a", Owner = "USSR", Radius = 2, Entry = { 2, 13 },
		Units = { ["sov.rifle"] = 10, ["sov.gun"] = 2, ["sov.atgun"] = 1, ["sov.cavalry"] = 1 },
		Keys =
		{
			{ 8, 2, 13, 0 }, { 10, 6, 28, 0.8, 16, 36 }, { 14, 6, 25, 0.8, 17, 32 }, { 19, 6, 10, 0.8, 61, 5 }, { 60, 6, 10, 0.8, 61, 5 },
			{ 66, 6, 11, 1, 60, 6 }, { 68, 45, 13, 1, 64, 11 }, { 77, 43, 22, 0.95, 60, 17 }, { 86, 27, 24, 0.9, 43, 28 }, { 93, 19, 28, 0.85, 39, 33 },
			{ 99, 15, 34, 0.75, 35, 42 }
		}
	},
	{
		Id = "30a", Owner = "USSR", Radius = 2, Entry = { 125, 38 },
		Units = { ["sov.rifle"] = 8, ["sov.t26"] = 1, ["sov.t60"] = 1, ["sov.cavalry"] = 2, ["sov.gun"] = 2, ["sov.katyusha"] = 1, ["sov.atgun"] = 1 },
		Keys =
		{
			{ 12, 125, 38, 0 }, { 17, 96, 29, 0.5, 90, 43 }, { 46, 96, 29, 0.6, 90, 43 }, { 50, 106, 30, 0.5, 95, 43 }, { 54, 112, 34, 0.45, 107, 45 },
			{ 57, 123, 32, 0.45, 125, 40 }, { 62, 123, 32, 0.6, 125, 40 }, { 66, 123, 32, 1, 125, 40 }, { 68, 106, 39, 1, 106, 45 }, { 76, 93, 40, 0.95, 95, 46 },
			{ 81, 77, 44, 0.9, 79, 51 }, { 86, 69, 45, 0.85, 70, 52 }, { 99, 63, 42, 0.8, 68, 52 }
		}
	},
	{
		Id = "16a", Owner = "USSR", Radius = 2, Entry = { 110, 84 }, Entrenched = 13,
		Units = { ["sov.rifle"] = 9, ["sov.cadets"] = 1, ["sov.cavalry"] = 3, ["sov.t34"] = 2, ["sov.t26"] = 1, ["sov.kv1"] = 1, ["sov.atgun"] = 3, ["sov.gun"] = 3, ["sov.katyusha"] = 1 },
		Keys =
		{
			{ 11, 110, 84, 0 }, { 13, 73, 61, 0.7, 75, 84 }, { 26.5, 73, 61, 0.7, 75, 84 }, { 28, 78, 61, 0.65, 80, 84 }, { 38, 78, 61, 0.9, 80, 84 },
			{ 46.5, 78, 61, 0.9, 80, 84 }, { 51, 89, 63, 0.8, 91, 87 }, { 55, 108, 67, 0.75, 104, 85 }, { 57.5, 114, 69, 0.7, 112, 90 }, { 61, 123, 76, 0.7, 120, 90 },
			{ 66, 123, 76, 1, 120, 90 }, { 69, 114, 75, 1, 113, 88 }, { 73, 106, 75, 0.95, 106, 88 }, { 76, 98, 76, 0.9, 101, 87 }, { 81, 77, 73, 0.85, 78, 87 },
			{ 86, 73, 76, 0.8, 75, 91 }, { 99, 73, 76, 0.8, 75, 91 }
		}
	},
	{
		Id = "par", Owner = "USSR", Radius = 2, Entry = { 140, 98 },
		Units = { ["sov.rifle"] = 3, ["sov.t34"] = 1, ["sov.t60"] = 2, ["sov.gun"] = 1 },
		Keys =
		{
			{ 38.3, 137, 96, 1, 144, 96 }, { 38.8, 137, 96, 1, 144, 96 }, { 41, 118, 82, 1, 119, 88 }, { 46, 94, 79, 1, 94, 87 }, { 55, 114, 81, 0.9, 114, 87 },
			{ 61, 125, 84, 0.9, 125, 90 }, { 66, 125, 84, 1, 125, 90 }, { 76, 104, 82, 0.9, 106, 88 }, { 86, 78, 84, 0.8, 79, 90 }, { 99, 78, 84, 0.8, 79, 90 }
		}
	},
	{
		Id = "5a", Owner = "USSR", Radius = 2, Entry = { 97, 104 }, Entrenched = 27,
		Units = { ["sov.rifle"] = 8, ["sov.t34"] = 1, ["sov.t26"] = 2, ["sov.atgun"] = 3, ["sov.gun"] = 3, ["sov.katyusha"] = 1 },
		Keys =
		{
			{ 11, 97, 104, 0 }, { 14, 67, 104, 0.6, 68, 112 }, { 18, 71, 104, 0.55, 72, 112 }, { 20, 77, 104, 0.55, 78, 112 }, { 23, 85, 100, 0.55, 86, 110 },
			{ 27, 93, 98, 0.6, 94, 108 }, { 38, 93, 98, 0.9, 94, 108 }, { 66, 93, 98, 1, 94, 108 }, { 72, 93, 98, 1, 94, 108 }, { 81, 89, 96, 0.9, 92, 108 },
			{ 86, 85, 98, 0.85, 88, 108 }, { 99, 85, 98, 0.8, 88, 108 }
		}
	},
	{
		Id = "33a", Owner = "USSR", Radius = 2, Entry = { 118, 108 }, Entrenched = 23,
		Units = { ["sov.rifle"] = 8, ["sov.militia"] = 2, ["sov.t26"] = 1, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ 16, 118, 108, 0 }, { 19, 89, 114, 0.6, 92, 122 }, { 23, 100, 106, 0.6, 112, 116 }, { 38, 100, 106, 0.9, 112, 116 }, { 66, 100, 106, 1, 112, 116 },
			{ 79, 100, 106, 1, 112, 116 }, { 87, 97, 111, 0.9, 98, 122 }, { 96, 87, 120, 0.8, 88, 128 }, { 99, 87, 120, 0.75, 88, 128 }
		}
	},
	{
		Id = "43a", Owner = "USSR", Radius = 2, Entry = { 118, 124 }, Entrenched = 23,
		Units = { ["sov.cadets"] = 2, ["sov.rifle"] = 8, ["sov.t26"] = 1, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ 8, 118, 124, 0 }, { 10, 78, 134, 0.5, 80, 140 }, { 17, 78, 134, 0.45, 80, 140 }, { 18.5, 91, 132, 0.45, 92, 138 }, { 23, 116, 121, 0.6, 124, 131 },
			{ 38, 116, 121, 0.9, 124, 131 }, { 66, 116, 121, 1, 124, 131 }, { 79, 116, 121, 1, 124, 131 }, { 87, 98, 128, 0.9, 101, 136 }, { 94, 87, 134, 0.8, 88, 140 },
			{ 99, 76, 134, 0.75, 77, 142 }
		}
	},
	{
		Id = "49a", Owner = "USSR", Radius = 2, Entry = { 126, 145 }, Entrenched = 24,
		Units = { ["sov.rifle"] = 10, ["sov.atgun"] = 2, ["sov.gun"] = 2, ["sov.cavalry"] = 1 },
		Keys =
		{
			{ 6, 126, 145, 0 }, { 9, 79, 156, 0.6, 81, 160 }, { 12.5, 79, 156, 0.55, 81, 160 }, { 17, 95, 152, 0.55, 96, 158 }, { 24, 118, 127, 0.6, 120, 140 },
			{ 38, 118, 127, 0.9, 120, 140 }, { 66, 118, 127, 1, 120, 140 }, { 75, 118, 127, 1, 120, 140 }, { 80, 107, 144, 0.95, 108, 154 }, { 87, 93, 146, 0.9, 93, 156 },
			{ 91, 81, 148, 0.8, 80, 156 }, { 99, 78, 148, 0.75, 77, 156 }
		}
	},
	{
		Id = "mzo", Owner = "USSR", Radius = 3, Entry = { 140, 96 }, Entrenched = 21,
		Units = { ["sov.militia"] = 6, ["sov.rifle"] = 2, ["sov.atgun"] = 2, ["sov.gun"] = 2 },
		Keys =
		{
			{ 0, 124, 88, 0.5, 124, 100 }, { 15, 124, 88, 0.5, 124, 100 }, { 21, 124, 88, 1, 124, 100 }, { 99, 124, 88, 1, 124, 100 }
		}
	},
	{
		Id = "tula", Owner = "USSR", Radius = 2, Entry = { 140, 180 }, Entrenched = 27,
		Units = { ["sov.militia"] = 2, ["sov.rifle"] = 3, ["sov.atgun"] = 3, ["sov.gun"] = 1 },
		Keys =
		{
			{ 0, 136, 183, 0.45, 142, 183 }, { 25, 136, 183, 0.55, 142, 183 }, { 29, 136, 184, 1, 142, 184 }, { 99, 136, 184, 0.9, 142, 184 }
		}
	},
	{
		Id = "50a", Owner = "USSR", Radius = 2, Entry = { 114, 197 }, Entrenched = 28,
		Units = { ["sov.rifle"] = 10, ["sov.t26"] = 1, ["sov.t34"] = 1, ["sov.gun"] = 2, ["sov.atgun"] = 1 },
		Keys =
		{
			{ 21, 114, 197, 0 }, { 25, 122, 192, 0.5, 134, 194 }, { 28, 131, 180, 0.7, 146, 180 }, { 31, 131, 180, 1, 146, 180 }, { 49, 131, 180, 1, 146, 180 },
			{ 53, 132, 178, 0.95, 152, 176 }, { 63.5, 132, 178, 0.9, 145, 178 }, { 66, 132, 178, 1, 148, 176 }, { 70, 131, 182, 1, 150, 182 }, { 78, 128, 190, 0.95, 142, 192 },
			{ 82, 90, 166, 0.9, 107, 170 }, { 87, 83, 166, 0.85, 90, 170 }, { 91, 80, 156, 0.8, 83, 159 }, { 99, 76, 152, 0.8, 77, 160 }
		}
	},
	{
		Id = "bel", Owner = "USSR", Radius = 3, Entry = { 156, 140 },
		Units = { ["sov.cavalry"] = 9, ["sov.t26"] = 2, ["sov.t34"] = 1, ["sov.katyusha"] = 1, ["sov.rifle"] = 2 },
		Keys =
		{
			{ 55, 156, 140, 0 }, { 57.5, 155, 148, 1, 160, 148 }, { 61, 157, 158, 1, 161, 158 }, { 66, 157, 158, 1, 161, 158 }, { 70, 158, 170, 0.95, 163, 170 },
			{ 72, 158, 186, 0.9, 163, 186 }, { 78, 124, 194, 0.9, 131, 196 }, { 85, 83, 184, 0.85, 85, 190 }, { 89, 67, 188, 0.8, 68, 192 }, { 99, 57, 170, 0.7, 59, 176 }
		}
	},
	{
		Id = "10a", Owner = "USSR", Radius = 2, Entry = { 187, 174 },
		Units = { ["sov.rifle"] = 13, ["sov.cavalry"] = 2, ["sov.gun"] = 1 },
		Keys =
		{
			{ 63, 187, 174, 0 }, { 66, 187, 170, 1, 187, 182 }, { 68, 183, 174, 1, 184, 182 }, { 72, 166, 184, 0.95, 165, 192 }, { 78, 146, 194, 0.9, 144, 197 },
			{ 84, 102, 194, 0.85, 104, 197 }, { 89, 70, 192, 0.8, 71, 197 }, { 94, 56, 184, 0.75, 56, 190 }, { 99, 56, 183, 0.7, 56, 190 }
		}
	},
	{
		Id = "1sh", Owner = "USSR", Radius = 2, Entry = { 155, 48 },
		Units = { ["sov.rifle"] = 9, ["sov.ski"] = 4, ["sov.gun"] = 1, ["sov.katyusha"] = 1 },
		Keys =
		{
			{ 56, 155, 48, 0 }, { 58.5, 138, 40, 0.8, 146, 50 }, { 62, 138, 40, 0.9, 146, 50 }, { 66, 138, 40, 1, 146, 50 }, { 67.5, 122, 52, 1, 126, 62 },
			{ 69, 120, 48, 1, 122, 57 }, { 73, 106, 49, 0.95, 107, 57 }, { 76, 94, 49, 0.9, 96, 57 }, { 79, 80, 55, 0.9, 81, 63 }, { 86, 70, 58, 0.85, 72, 66 },
			{ 99, 70, 58, 0.8, 72, 66 }
		}
	},
	{
		Id = "20a", Owner = "USSR", Radius = 2, Entry = { 138, 82 },
		Units = { ["sov.rifle"] = 6, ["sov.matilda"] = 2, ["sov.t60"] = 1, ["sov.gun"] = 1, ["sov.katyusha"] = 1 },
		Keys =
		{
			{ 60, 138, 82, 0 }, { 62, 134, 70, 1, 134, 78 }, { 66, 134, 70, 1, 134, 78 }, { 69, 125, 67, 1, 126, 75 }, { 73, 108, 61, 0.95, 112, 69 },
			{ 76, 94, 64, 0.9, 95, 72 }, { 81, 73, 66, 0.85, 74, 73 }, { 86, 70, 67, 0.8, 71, 75 }, { 99, 70, 67, 0.8, 71, 75 }
		}
	}
}

-- Who holds each landmark in history. "con" is fought over: where the sources give two dates for a town,
-- it is fought over between them. Actor names are set in tools/historia/moscow-map.json.
-- Goal: the four towns the USSR must hold at once, from 5 December, to win in Play.
Landmarks =
{
	{ Actor = "Moscow", Own = { { 0, "USSR" } } },
	{ Actor = "Kalinin", Goal = true, Own = { { 0, "USSR" }, { 14, "con" }, { 17, "Germany" }, { 77, "USSR" } } },
	{ Actor = "Klin", Goal = true, Own = { { 0, "USSR" }, { 54, "Germany" }, { 76, "USSR" } } },
	{ Actor = "Solnechnogorsk", Own = { { 0, "USSR" }, { 55, "Germany" }, { 73, "USSR" } } },
	{ Actor = "Istra", Own = { { 0, "USSR" }, { 55.5, "con" }, { 57, "Germany" }, { 76, "USSR" } } },
	{ Actor = "Volokolamsk", Own = { { 0, "USSR" }, { 27, "Germany" }, { 81, "USSR" } } },
	{ Actor = "Dmitrov", Own = { { 0, "USSR" } } },
	{ Actor = "Yakhroma", Own = { { 0, "USSR" }, { 59, "Germany" }, { 69, "USSR" } } },
	{ Actor = "KrasnayaPolyana", Own = { { 0, "USSR" }, { 61, "Germany" }, { 69, "USSR" } } },
	{ Actor = "Rzhev", Own = { { 0, "USSR" }, { 14, "Germany" } } },
	{ Actor = "Vyazma", Own = { { 0, "USSR" }, { 7, "Germany" } } },
	{ Actor = "Gzhatsk", Own = { { 0, "USSR" }, { 9, "Germany" } } },
	{ Actor = "Mozhaisk", Own = { { 0, "USSR" }, { 18, "Germany" } } },
	{ Actor = "NaroFominsk", Own = { { 0, "USSR" }, { 22, "con" }, { 87, "USSR" } } },
	{ Actor = "Maloyaroslavets", Own = { { 0, "USSR" }, { 18, "Germany" }, { 94, "USSR" } } },
	{ Actor = "Kaluga", Goal = true, Own = { { 0, "USSR" }, { 12, "con" }, { 14, "Germany" }, { 82, "con" }, { 91, "USSR" } } },
	{ Actor = "Yukhnov", Own = { { 0, "USSR" }, { 5, "Germany" } } },
	{ Actor = "Serpukhov", Own = { { 0, "USSR" } } },
	{ Actor = "Tula", Goal = true, Own = { { 0, "USSR" } } },
	{ Actor = "Kashira", Own = { { 0, "USSR" } } },
	{ Actor = "Stalinogorsk", Own = { { 0, "USSR" }, { 53, "con" }, { 56, "Germany" }, { 72, "USSR" } } },
	{ Actor = "Mikhailov", Own = { { 0, "USSR" }, { 54, "Germany" }, { 68, "USSR" } } }
}

-- Dated events shown in the panel: day and text key
Events =
{
	{ 0, "event-guderian" }, { 2, "event-typhoon" }, { 3, "event-orel" }, { 4, "event-spas-demensk" }, { 5, "event-yukhnov" },
	{ 6, "event-bryansk" }, { 6.4, "event-mtsensk" }, { 6.9, "event-first-snow" }, { 7, "event-vyazma" }, { 9, "event-gzhatsk" },
	{ 10, "event-zhukov" }, { 10.4, "event-cadets" }, { 12, "event-breakout" }, { 14, "event-kalinin" }, { 14.3, "event-borodino" },
	{ 14.6, "event-pockets" }, { 15, "event-evacuation" }, { 16, "event-panic" }, { 17, "event-kalinin-front" }, { 18, "event-mozhaisk" },
	{ 18.5, "event-rain" }, { 20, "event-siege" }, { 23, "event-nara" }, { 26, "event-guderian-again" }, { 27, "event-volokolamsk" },
	{ 29, "event-tula" }, { 31, "event-halt" }, { 31.5, "event-413" }, { 35, "event-frost" }, { 37, "event-metro" }, { 38.33, "event-parade" }, { 38.6, "event-parade-leaves" },
	{ 42, "event-volga-freezes" }, { 46, "event-second-attack" }, { 47, "event-panfilov" }, { 49, "event-dedilovo" }, { 51, "event-british" },
	{ 54, "event-klin" }, { 55, "event-spillways" }, { 56, "event-stalinogorsk" }, { 56.5, "event-kashira" }, { 57, "event-istra" },
	{ 58, "event-end-of-resources" }, { 58.4, "event-belov" }, { 59, "event-yakhroma" }, { 59.3, "event-flood" }, { 60.5, "event-bridgehead" }, { 61, "event-polyana" },
	{ 62, "event-naro" }, { 63, "event-yushkovo" }, { 64, "event-revyakino" }, { 66, "event-counter" }, { 67, "event-western-front" },
	{ 68, "event-klin-outskirts" }, { 69, "event-directive-39" }, { 70, "event-venev" }, { 72, "event-stalinogorsk-free" }, { 73, "event-solnechnogorsk-free" },
	{ 76, "event-klin-free" }, { 77, "event-kalinin-free" }, { 80, "event-brauchitsch" }, { 81, "event-volokolamsk-free" }, { 82, "event-kaluga-entered" },
	{ 86, "event-lama" }, { 87, "event-naro-free" }, { 89, "event-kozelsk" }, { 91, "event-kaluga-free" }, { 93, "event-staritsa" },
	{ 94, "event-maloyaroslavets" }, { 96, "event-borovsk" }, { 97, "event-general-offensive" }, { 99, "event-end" }
}

-- Where the camera looks in Watch: day, x, y
CameraTrack =
{
	{ 0, 140, 94 }, { 1.3, 140, 94 }, { 2.2, 11, 117 }, { 4, 9, 114 }, { 5, 45, 150 }, { 5.6, 45, 150 }, { 6.4, 16, 122 }, { 7.8, 17, 124 },
	{ 9, 40, 107 }, { 9.6, 40, 107 }, { 10.3, 78, 138 }, { 11.5, 78, 138 }, { 12.5, 11, 122 }, { 13.5, 11, 122 }, { 14.2, 72, 20 }, { 15, 72, 20 },
	{ 15.5, 69, 108 }, { 16.5, 69, 108 }, { 17, 134, 94 }, { 18, 134, 94 }, { 18.6, 75, 108 }, { 20, 81, 106 }, { 22, 95, 114 }, { 24, 98, 116 },
	{ 26.5, 74, 72 }, { 28, 74, 72 }, { 29, 140, 184 }, { 31.5, 140, 184 }, { 33, 94, 102 }, { 35.5, 94, 102 }, { 36.5, 140, 94 }, { 38, 141, 96 },
	{ 39, 141, 96 }, { 40.5, 120, 87 }, { 42, 75, 22 }, { 46.3, 81, 27 }, { 47, 77, 72 }, { 48.4, 77, 72 }, { 49, 148, 190 }, { 50, 148, 190 },
	{ 51, 87, 73 }, { 53, 96, 47 }, { 54.5, 98, 47 }, { 55.3, 106, 69 }, { 56.2, 158, 150 }, { 57.8, 158, 150 }, { 58.2, 118, 76 }, { 58.8, 132, 52 },
	{ 60.6, 132, 52 }, { 61, 130, 73 }, { 61.8, 120, 79 }, { 62.4, 102, 112 }, { 63.3, 108, 107 }, { 63.8, 142, 172 }, { 64.8, 142, 172 }, { 65.3, 125, 78 },
	{ 66, 76, 19 }, { 66.8, 76, 19 }, { 67.2, 131, 52 }, { 68, 102, 46 }, { 68.4, 181, 178 }, { 69, 181, 178 }, { 69.4, 129, 72 }, { 70.2, 160, 174 },
	{ 71, 160, 174 }, { 71.6, 161, 188 }, { 72.4, 161, 188 }, { 73, 110, 60 }, { 74.5, 105, 81 }, { 75.5, 98, 48 }, { 76.6, 98, 48 }, { 77, 73, 19 },
	{ 78.5, 73, 19 }, { 79.5, 80, 60 }, { 80.5, 113, 150 }, { 81.2, 74, 72 }, { 82.5, 74, 72 }, { 83.5, 83, 162 }, { 85, 83, 162 }, { 86, 69, 64 },
	{ 87, 101, 114 }, { 88.5, 101, 114 }, { 89.3, 66, 190 }, { 90.5, 66, 190 }, { 91.2, 82, 162 }, { 92.5, 82, 162 }, { 93.2, 42, 38 }, { 94, 88, 136 },
	{ 95.5, 88, 136 }, { 96.2, 89, 124 }, { 97.5, 73, 75 }, { 98.3, 73, 75 }, { 99, 136, 94 }
}

-- Air raids in Watch and Play: day, target cell and, when it is not Germany's, whose. The Luftwaffe controlled
-- the air in October and lost an air corps to Italy in mid-November; at the counter-offensive the Soviet air
-- force was the larger.
Raids =
{
	{ 3.5, 6, 120 }, { 6, 9, 124 }, { 10.5, 78, 138 }, { 15, 68, 108 }, { 29.2, 140, 183 }, { 47.2, 79, 70 },
	{ 57.3, 158, 152, "USSR" }, { 66.5, 75, 24, "USSR" }, { 68.2, 98, 46, "USSR" }, { 72.5, 102, 66, "USSR" }, { 80, 70, 69, "USSR" }, { 90, 78, 154, "USSR" }
}

Find = function(name)
	for _, l in ipairs(Landmarks) do
		if l.Actor == name then
			return l
		end
	end
end

-- The weather by date, from the report's track (a Soviet staff log from 21 October; earlier days from the
-- battle articles). The numbers are the game's, the dates are sourced.
MudFrom, MudTo = 7, 35         -- rain and mud from 7 October; on 4 November frost hardens the ground
DeepMudFrom, DeepMudTo = 18, 28 -- the worst of it: torrential rain on 18-19 October, roads hardly passable to the 27th
SnowFrom = 38                  -- snowfall over the parade of 7 November, and snow cover from then on
HardFrost = 65                 -- 4 December: -16 to -27 C, and many German soldiers still without winter clothing
DeepSnow = 77                  -- snow 30 to 50 cm deep in the second half of December

Weather = function()
	local mud = Day >= MudFrom and Day < MudTo
	local deep = Day >= DeepMudFrom and Day < DeepMudTo
	local wet = mud and (deep and 1 or 0.5) or 0
	local cold = math.max(0, math.min(1, (Day - 33) / 5))
	Lighting.Red = 1 - 0.07 * wet - 0.10 * cold
	Lighting.Green = 1 - 0.06 * wet - 0.04 * cold
	Lighting.Blue = 1 - 0.03 * wet + 0.16 * cold
	Lighting.Ambient = 1 - 0.14 * wet + 0.2 * cold
	-- The first snow fell in the night of 6 to 7 October and melted
	Historia.Winter = Day >= SnowFrom or (Day >= 6.8 and Day < 7.3)

	for _, group in ipairs(Groups) do
		local german = group.Owner == "Germany"
		local tokens = { }
		for _, a in ipairs(group.Actors) do
			if not a.IsDead and a.IsInWorld then
				local t = group.Tokens and group.Tokens[a] or { }
				tokens[a] = t
				Toggle(a, t, "mud", mud)
				Toggle(a, t, "deepmud", deep)
				-- Supply to the attacking divisions fell from about 900 tonnes a day to about 20
				Toggle(a, t, "shortsupply", german and deep)
				Toggle(a, t, "frost", german and Day >= HardFrost)
				Toggle(a, t, "deepsnow", Day >= DeepSnow)
			end
		end
		group.Tokens = tokens
	end
end

-- The armies surrounded west of Vyazma.
-- Watch: they are gone by 14 October. The engine wears a group down one unit at a time, which is too slow for
-- seventy units in a week, so this takes two more from each on every look.
-- Play: once the Germans hold Vyazma, the units of those armies still west of it are cut off and waste away.
Supply = function()
	-- The parade: the troops are on Red Square at 08:00 on 7 November, all at once
	if Day < 38.33 then
		Paraded = false
	elseif not Paraded then
		Paraded = true
		for _, group in ipairs(Groups) do
			if group.Id == "par" then
				UpdateGroup(group, true)
			end
		end
	end

	local vyazma = Find("Vyazma")
	local ring = vyazma.Holder == "Germany"
	for _, group in ipairs(Groups) do
		if group.Pocket then
			local alive = Alive(group)
			if Watching then
				local s = Sample(group, Day)
				local want = s and math.floor(group.Count * s.Strength + 0.5) or #alive
				for i = 1, math.min(2, #alive - want) do
					alive[i].Kill()
				end
			else
				group.Cut = group.Cut or { }
				for _, a in ipairs(alive) do
					if a.IsInWorld then
						local t = group.Cut[a] or { }
						group.Cut[a] = t
						local inside = ring and a.Location.X <= vyazma.Ref.Location.X + 2
						Toggle(a, t, "unsupplied", inside)
						Toggle(a, t, "starving", inside)
					end
				end
			end
		end
	end
end

-- The groups a Soviet commander would throw at a break-in toward Moscow, and how close is too close (cells)
MoscowReserves = { mzo = true, par = true, ["16a"] = true, ["5a"] = true, ["33a"] = true, ["43a"] = true, ["20a"] = true, ["1sh"] = true }
MoscowAlarmRange = 16

-- Play against the Soviet bot: German units near the Kremlin bring every army around the city down on them.
-- When the city is safe again they go back to the plan.
DefendMoscow = function()
	if not USSR.IsBot then
		return
	end

	local kremlin = Find("Moscow").Ref
	local threat = false
	for _, a in ipairs(Map.ActorsInCircle(kremlin.CenterPosition, WDist.FromCells(MoscowAlarmRange))) do
		if a.Owner == Germany and a.HasProperty("Move") and not a.IsDead then
			threat = true
			break
		end
	end

	if threat and not MoscowAlarm then
		Report("moscow in danger")
	end
	MoscowAlarm = threat

	for _, group in ipairs(Groups) do
		if MoscowReserves[group.Id] then
			group.Recalled = threat
			if threat then
				for _, a in ipairs(Alive(group)) do
					if a.IsIdle then
						a.AttackMove(kremlin.Location + CVec.New(0, 4), 3)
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

	DefendMoscow()

	-- Germany's goal was Moscow: taking the Kremlin and keeping it for two days is Typhoon succeeding
	local moscow = Find("Moscow")
	if moscow.Holder == "Germany" then
		MoscowHeldSince = MoscowHeldSince or Day
	else
		MoscowHeldSince = nil
	end

	local towns, total = Holds("USSR", "Goal")
	local germanWins, sovietWins = false, false
	if MoscowHeldSince ~= nil and Day - MoscowHeldSince >= MoscowHoldDays then
		germanWins = true
	elseif Day >= CounterDay and towns == total and moscow.Holder ~= "Germany" then
		sovietWins = true -- Kalinin, Klin, Kaluga and Tula are Soviet: the Germans are back from Moscow's gates
	elseif Day >= LastDay + 0.45 then
		germanWins = true -- 7 January is over and the front still stands where history broke it
	end

	if not germanWins and not sovietWins then
		return
	end

	Decided = true
	Report(germanWins and "germany wins" or "ussr wins")
	local humanWins = (Human == USSR and sovietWins) or (Human == Germany and germanWins)
	Historia.Set("caption", UserInterface.GetFluentMessage(humanWins and "ending-won" or "ending-lost") .. "\n\n" .. UserInterface.GetFluentMessage("ending-history"))
	if humanWins then
		Human.MarkCompletedObjective(Objective)
	else
		Human.MarkFailedObjective(Objective)
	end
end
