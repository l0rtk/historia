--[[
   Battle of the Bulge, 16 December 1944 to 25 January 1945.

   The battle's data and its own rules; the engine is mods/ra/scripts/historia-battle.lua.
   Everything is a function of the calendar. Day 0 is 16 December 1944, day 40 is 25 January 1945.
   A day's number is its date: day 2.48 is 18 December, 11:30.
   Each army group has keyframes: where it stands and how strong it is on a given day.

   Facts and dates: reports/Bulge battle game accuracy.md. Spec: docs/bulge-spec.md.
   Positions are cells of tools/historia/bulge-layout.json (x east, y south). The map stretches the
   small battlefields, so get a cell from a real position with: python3 tools/historia/place.py bulge <km east> <km north>
   (Bastogne is 0, 0). Rivers turn east-west at their bridges, so look at the map before trusting a cell near one.
]]

Chapters =
{
	{ From = 0, To = 2, Ticks = 2250 },   -- 16 - 17 Dec: fog
	{ From = 2, To = 6, Ticks = 3750 },   -- 18 - 21 Dec: the roads
	{ From = 6, To = 11, Ticks = 4500 },  -- 22 - 26 Dec: the sky clears
	{ From = 11, To = 18, Ticks = 1875 }, -- 27 Dec - 2 Jan: last throws
	{ From = 18, To = 40, Ticks = 2625 }  -- 3 - 25 Jan: closing the bulge
}

LastDay = 40

-- Day 0
Start = { 16, 12, 1944 }

-- Which side each player fights for; the first side named is the one that held the ground at the start.
-- The British on the Meuse fight on the American side and are always run by the script.
Sides = { USA = "USA", Britain = "USA", Germany = "Germany" }
SideNames = { "USA", "Germany" }

-- The players a person can take, and where their camera starts
Humans = { "USA", "Germany" }
StartCamera = { USA = { 148, 62 }, Germany = { 164, 82 } }

-- Not used: the menu background is the Stalingrad map
ShellLoop = { From = 3, To = 9, Camera = { 96, 90, 110, 100 } }

RaidOwner = "Germany"

Setup = function()
	USA = Owners.USA
	Germany = Owners.Germany
	Britain = Owners.Britain

	-- Play: a landmark that an ally of the first side holds stays that ally's while Allied troops stand there.
	-- (Set here and not at the top of the file: the engine's script and this one are loaded in no fixed order.)
	local presence = Presence
	Presence = function(l)
		local who = presence(l)
		if who == SideNames[1] and l.Ally ~= nil then
			return l.Ally
		end
		return who
	end

	-- Skorzeny's disguised tanks fought once, as an ordinary unit, and lost: they are shown in Watch and never commanded
	if Map.LobbyOptionOrDefault("mode", "watch") == "play" and not Historia.Shellmap then
		for i, group in ipairs(Groups) do
			if group.Id == "skorzeny" then
				table.remove(Groups, i)
				break
			end
		end
	end
end

-- Watch: a unit more than this many cells behind its place stops fighting its way there and drives.
-- The spearheads covered 85 km in eight days; units that fight for every cell fall behind them.
CatchUp = 9

-- Days Germany must hold a Meuse crossing to win
MeuseHoldDays = 2

-- The day from which the USA can win by holding Bastogne, St. Vith and Houffalize: Bastogne was relieved on 26 December
CloseFrom = 11

-- Every group's unit numbers below are multiplied by this. 1.16 puts about 390 units on the map on 2 January.
ArmyScale = 1.16
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Keyframe: { day, x, y, strength [, x2, y2] }. With x2, y2 the group stands in a line from x, y to x2, y2.
-- Entry: where reinforcements come from. Radius: how far units spread around their place.
-- Entrenched: the day from which its units are dug in. Feed: { from day, to day, days per unit } of steady
-- replacements in Play (American armour was replaced within days; German armour was not).
-- Leaves: the day from which a shrinking group is leaving the map, not dying (the regiments that surrendered on
-- the Schnee Eifel, Peiper's men who walked out, the SS divisions sent east in January).
--
-- The lines come from the report's named places: the front of 16 December, the routes of the two spearheads,
-- the deepest advance of 23-26 December and the line of 25 January. Between sourced dates a group moves in a
-- straight line. The report has no traced front and nothing on the southern face: those positions are inferred.
Groups =
{
	{
		Id = "67k", Owner = "Germany", Radius = 2, Entry = { 183, 10 }, Entrenched = 4,
		Units = { ["ger.vg"] = 8, ["ger.gun"] = 2 },
		Keys =
		{
			{ 0, 170, 11, 1, 170, 18 }, { 0.23, 170, 11, 1, 170, 18 }, { 0.4, 168, 12, 1, 168, 17 }, { 1, 169, 12, 0.85, 169, 17 },
			{ 3.2, 168, 12, 0.85, 168, 17 }, { 3.8, 169, 12, 0.85, 169, 17 }, { 40, 169, 12, 0.8, 170, 18 }
		}
	},
	{
		Id = "1ssk", Owner = "Germany", Radius = 2, Entry = { 186, 33 }, Entrenched = 7,
		Units = { ["ger.vg"] = 12, ["ger.para"] = 3, ["ger.stug"] = 3, ["ger.gun"] = 3, ["ger.werfer"] = 1 },
		Keys =
		{
			{ 0, 178, 19, 1, 179, 46 }, { 0.23, 178, 19, 1, 179, 46 }, { 0.6, 174, 21, 1, 175, 48 }, { 1, 173, 22, 0.95, 170, 45 },
			{ 1.75, 171, 23, 0.9, 168, 45 }, { 3, 170, 23, 0.85, 166, 41 }, { 4, 167, 23, 0.8, 160, 41 }, { 6.5, 167, 23, 0.8, 160, 41 },
			{ 18, 167, 23, 0.8, 160, 41 }, { 40, 167, 23, 0.75, 161, 41 }
		}
	},
	{
		Id = "12ss", Owner = "Germany", Radius = 2, Entry = { 186, 31 }, Leaves = 36,
		Units = { ["ger.panther"] = 2, ["ger.panzer4"] = 2, ["ger.jagdpanzer"] = 2, ["ger.grenadier"] = 3 },
		Keys =
		{
			{ 0, 184, 30, 1 }, { 0.9, 184, 30, 1 }, { 1.2, 174, 30, 1 }, { 1.5, 171, 30, 0.95 }, { 2.9, 169, 31, 0.8 }, { 4, 163, 41, 0.7 },
			{ 6.5, 164, 41, 0.4 }, { 12, 165, 41, 0.35 }, { 36, 167, 45, 0.3 }, { 38.5, 183, 40, 0 }
		}
	},
	{
		Id = "peiper", Owner = "Germany", Radius = 1.5, Entry = { 187, 45 }, Leaves = 7.5,
		Units = { ["ger.tiger2"] = 1, ["ger.panther"] = 1, ["ger.panzer4"] = 2, ["ger.grenadier"] = 2 },
		Keys =
		{
			{ 0, 183, 47, 1 }, { 0.75, 183, 47, 1 }, { 0.82, 175, 47, 1 }, { 1, 173, 50, 1 }, { 1.18, 167, 45, 1 }, { 1.33, 163, 40, 1 }, { 1.45, 154, 41, 1 },
			{ 1.53, 146, 39, 1 }, { 1.6, 148, 48, 1 }, { 1.72, 131, 51, 1 }, { 2.33, 131, 51, 1 }, { 2.4, 137, 37, 1 }, { 2.48, 122, 40, 1 },
			{ 2.6, 121, 37, 1 }, { 2.9, 119, 37, 1 }, { 3.44, 115, 36, 0.9 }, { 4, 115, 36, 0.85, 121, 37 }, { 5, 116, 36, 0.7, 121, 37 },
			{ 6.5, 121, 37, 0.5 }, { 7.6, 121, 37, 0.34 }, { 8, 121, 37, 0 }
		}
	},
	{
		Id = "1ss", Owner = "Germany", Radius = 2, Entry = { 193, 50 }, Leaves = 36,
		Units = { ["ger.panther"] = 1, ["ger.panzer4"] = 1, ["ger.stug"] = 2, ["ger.grenadier"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ 0, 181, 52, 1 }, { 1.3, 181, 52, 1 }, { 1.7, 168, 45, 1 }, { 2.3, 152, 46, 1 }, { 3, 143, 52, 1 }, { 4, 128, 51, 0.9, 144, 51 },
			{ 8, 128, 51, 0.75, 144, 51 }, { 12, 130, 52, 0.7, 144, 52 }, { 13.5, 118, 103, 0.6, 118, 110 }, { 17, 119, 101, 0.45, 118, 109 },
			{ 26, 123, 93, 0.35, 125, 103 }, { 31, 135, 86, 0.3, 137, 95 }, { 36, 143, 81, 0.3, 144, 88 }, { 38, 147, 81, 0 }
		}
	},
	{
		Id = "2ss", Owner = "Germany", Radius = 2, Entry = { 178, 51 }, Leaves = 36,
		Units = { ["ger.panther"] = 1, ["ger.panzer4"] = 1, ["ger.stug"] = 1, ["ger.grenadier"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 4.9, 175, 50, 0 }, { 5.1, 169, 50, 1 }, { 6.5, 137, 65, 1 }, { 7.5, 106, 63, 1 }, { 8.5, 97, 59, 0.9, 112, 60 }, { 11.5, 97, 59, 0.8, 112, 60 },
			{ 13.5, 110, 84, 0.75, 119, 88 }, { 17, 110, 84, 0.6, 119, 88 }, { 22, 113, 80, 0.5, 119, 83 }, { 30, 117, 79, 0.4, 122, 80 },
			{ 31, 131, 73, 0.4, 133, 79 }, { 36, 143, 76, 0.3, 143, 79 }, { 38, 147, 77, 0 }
		}
	},
	{
		Id = "9ss", Owner = "Germany", Radius = 2, Entry = { 178, 51 }, Leaves = 36,
		Units = { ["ger.panther"] = 1, ["ger.panzer4"] = 1, ["ger.stug"] = 1, ["ger.grenadier"] = 2, ["ger.gun"] = 1 },
		Keys =
		{
			{ 5.4, 175, 50, 0 }, { 5.6, 169, 50, 1 }, { 7, 143, 55, 1 }, { 8, 136, 57, 1, 136, 61 }, { 9, 127, 54, 0.9, 123, 62 },
			{ 18, 119, 60, 0.8, 109, 61 }, { 22, 120, 62, 0.65, 111, 65 }, { 27, 121, 71, 0.55, 113, 71 }, { 31, 133, 71, 0.5, 127, 74 },
			{ 36, 144, 67, 0.4, 144, 71 }, { 38, 147, 67, 0 }
		}
	},
	{
		Id = "skorzeny", Owner = "Germany", Radius = 1, Entry = { 152, 44 },
		Units = { ["ger.skorzeny"] = 1 },
		Keys =
		{
			{ 4.7, 150, 43, 0 }, { 4.9, 150, 43, 1 }, { 5.25, 146, 37, 1 }, { 5.45, 145, 37, 0 }
		}
	},
	{
		Id = "18vg", Owner = "Germany", Radius = 2, Entry = { 193, 50 },
		Units = { ["ger.vg"] = 4, ["ger.stug"] = 1, ["ger.gun"] = 1 },
		Keys =
		{
			{ 0, 183, 47, 1, 181, 52 }, { 0.23, 183, 47, 1, 181, 52 }, { 0.45, 175, 50, 1, 180, 52 }, { 0.7, 168, 51, 1, 173, 51 },
			{ 1.36, 160, 53, 1, 168, 53 }, { 2, 155, 54, 1, 160, 53 }, { 5.6, 153, 58, 0.9, 156, 53 }, { 5.9, 148, 62, 0.85, 148, 57 },
			{ 7, 144, 59, 0.8, 148, 57 }, { 18, 144, 59, 0.75, 148, 57 }, { 37.5, 144, 59, 0.7, 148, 57 }, { 38.2, 154, 54, 0.7, 157, 52 },
			{ 40, 164, 52, 0.7, 169, 51 }
		}
	},
	{
		Id = "62vg", Owner = "Germany", Radius = 2, Entry = { 188, 66 },
		Units = { ["ger.vg"] = 4, ["ger.stug"] = 1, ["ger.gun"] = 1, ["ger.tiger2"] = 1 },
		Keys =
		{
			{ 0, 182, 62, 1, 181, 70 }, { 0.23, 182, 62, 1, 181, 70 }, { 0.6, 178, 62, 1, 176, 70 }, { 1.3, 170, 69, 1, 164, 66 },
			{ 1.38, 166, 65, 1, 161, 63 }, { 3.67, 170, 64, 0.95, 163, 63 }, { 4.3, 166, 53, 0.95, 160, 53 }, { 5.6, 156, 52, 0.9, 153, 56 },
			{ 5.9, 149, 66, 0.85, 146, 66 }, { 7, 142, 66, 0.8, 146, 67 }, { 9, 139, 58, 0.75, 139, 62 }, { 18, 139, 58, 0.75, 139, 62 },
			{ 33, 143, 58, 0.7, 143, 59 }, { 37.5, 146, 66, 0.7, 149, 66 }, { 38.2, 156, 52, 0.7, 153, 56 }, { 40, 164, 53, 0.7, 157, 52 }
		}
	},
	{
		Id = "58pz", Owner = "Germany", Radius = 3, Entry = { 175, 76 }, Entrenched = 36,
		Units = { ["ger.panther"] = 2, ["ger.panzer4"] = 2, ["ger.stug"] = 2, ["ger.vg"] = 6, ["ger.gun"] = 2 },
		Keys =
		{
			{ 0, 161, 73, 1, 161, 79 }, { 0.23, 161, 73, 1, 161, 79 }, { 0.4, 157, 72, 1, 159, 78 }, { 2, 157, 72, 0.95, 159, 78 },
			{ 2.6, 147, 78, 0.95, 146, 88 }, { 3.5, 119, 72, 0.95, 121, 77 }, { 4.5, 95, 64, 0.9, 95, 68 }, { 5.5, 84, 55, 0.9, 90, 62 },
			{ 11.5, 84, 55, 0.75, 90, 62 }, { 18, 84, 55, 0.7, 90, 62 }, { 22, 93, 68, 0.65, 99, 69 }, { 27, 107, 70, 0.65, 113, 72 },
			{ 31, 125, 73, 0.6, 127, 74 }, { 36, 142, 74, 0.6, 143, 78 }, { 40, 147, 75, 0.6, 147, 79 }
		}
	},
	{
		Id = "2pz", Owner = "Germany", Radius = 2, Entry = { 176, 82 },
		Units = { ["ger.panther"] = 2, ["ger.panzer4"] = 2, ["ger.stug"] = 2, ["ger.jagdpanzer"] = 1, ["ger.grenadier"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ 0, 161, 79, 1, 168, 82 }, { 0.23, 161, 79, 1, 168, 82 }, { 0.7, 157, 93, 1, 161, 95 }, { 1, 148, 89, 1, 150, 94 }, { 1.6, 141, 85, 1, 141, 91 },
			{ 2.5, 128, 88, 1, 127, 93 }, { 3, 114, 80, 1, 117, 83 }, { 4.7, 110, 80, 0.95, 110, 84 }, { 5, 79, 89, 0.95, 84, 90 },
			{ 5.4, 83, 75, 0.95, 86, 77 }, { 6.5, 62, 75, 0.9, 66, 75 }, { 7.5, 44, 62, 0.9, 50, 66 }, { 8, 29, 63, 0.85, 41, 63 },
			{ 9.33, 29, 63, 0.8, 41, 63 }, { 9.9, 31, 65, 0.4, 40, 64 }, { 10.5, 36, 66, 0.18, 42, 66 }, { 11, 55, 76, 0.18, 57, 77 },
			{ 18, 55, 76, 0.18, 57, 77 }, { 23, 74, 77, 0.18, 74, 83 }, { 31, 121, 76, 0.1, 121, 78 }, { 40, 147, 81, 0.1, 148, 85 }
		}
	},
	{
		Id = "lehr", Owner = "Germany", Radius = 2, Entry = { 180, 108 }, Entrenched = 36,
		Units = { ["ger.panther"] = 2, ["ger.panzer4"] = 2, ["ger.jagdpanzer"] = 2, ["ger.grenadier"] = 3, ["ger.gun"] = 1 },
		Keys =
		{
			{ 0, 172, 106, 1, 177, 112 }, { 0.23, 172, 106, 1, 177, 112 }, { 0.6, 158, 127, 1, 167, 125 }, { 1, 158, 110, 1, 162, 112 },
			{ 1.8, 141, 101, 1, 142, 106 }, { 3, 116, 93, 1, 116, 103 }, { 4.5, 116, 93, 0.95, 116, 103 }, { 5.45, 87, 108, 0.95, 93, 112 },
			{ 6.5, 67, 97, 0.95, 70, 102 }, { 7.6, 57, 76, 0.9, 61, 78 }, { 8, 52, 69, 0.9, 58, 76 }, { 11.5, 55, 76, 0.7, 60, 80 },
			{ 18, 55, 76, 0.6, 60, 80 }, { 23, 66, 75, 0.55, 68, 80 }, { 27, 74, 83, 0.5, 78, 87 }, { 31, 111, 79, 0.5, 115, 79 },
			{ 36, 141, 83, 0.5, 142, 91 }, { 40, 146, 83, 0.5, 146, 93 }
		}
	},
	{
		Id = "26vg", Owner = "Germany", Radius = 2, Entry = { 182, 116 }, Entrenched = 36,
		Units = { ["ger.vg"] = 8, ["ger.stug"] = 2, ["ger.gun"] = 2, ["ger.werfer"] = 1 },
		Keys =
		{
			{ 0, 173, 113, 1, 178, 118 }, { 0.23, 173, 113, 1, 178, 118 }, { 0.7, 156, 127, 1, 163, 126 }, { 1.2, 156, 108, 1, 163, 110 },
			{ 2.2, 141, 95, 1, 139, 103 }, { 3.2, 118, 88, 1, 117, 104 }, { 5.45, 92, 88, 0.95, 117, 93 }, { 10.7, 92, 88, 0.8, 117, 93 },
			{ 17, 97, 86, 0.8, 119, 90 }, { 22, 103, 80, 0.75, 121, 85 }, { 30, 109, 79, 0.7, 122, 80 }, { 31, 121, 75, 0.7, 131, 80 },
			{ 36, 142, 80, 0.65, 142, 91 }, { 40, 147, 80, 0.65, 146, 89 }
		}
	},
	{
		Id = "15pg", Owner = "Germany", Radius = 1.5, Entry = { 80, 77 },
		Units = { ["ger.panzer4"] = 1, ["ger.grenadier"] = 2 },
		Keys =
		{
			{ 8.6, 81, 77, 0 }, { 8.75, 82, 84, 1 }, { 9.15, 90, 89, 1 }, { 9.25, 92, 90, 0.34 }, { 9.45, 92, 90, 0 }
		}
	},
	{
		Id = "9pz", Owner = "Germany", Radius = 2, Entry = { 177, 82 },
		Units = { ["ger.panzer4"] = 2, ["ger.panther"] = 2, ["ger.stug"] = 1, ["ger.grenadier"] = 2 },
		Keys =
		{
			{ 6, 176, 82, 0 }, { 6.2, 168, 82, 1 }, { 7.2, 123, 85, 1 }, { 8, 80, 77, 1 }, { 9, 52, 69, 0.9, 58, 69 }, { 11.5, 57, 78, 0.7, 61, 78 },
			{ 18, 57, 78, 0.6, 61, 78 }, { 23, 69, 80, 0.55, 74, 83 }, { 31, 103, 70, 0.5, 107, 77 }, { 36, 140, 78, 0.45, 141, 80 },
			{ 40, 147, 77, 0.4, 147, 81 }
		}
	},
	{
		Id = "85k", Owner = "Germany", Radius = 1.5, Entry = { 178, 124 }, Entrenched = 36,
		Units = { ["ger.para"] = 6, ["ger.vg"] = 5, ["ger.stug"] = 2, ["ger.gun"] = 2 },
		Keys =
		{
			{ 0, 154, 125, 1, 176, 125 }, { 0.23, 154, 125, 1, 176, 125 }, { 0.6, 155, 112, 1, 166, 112 }, { 1.5, 146, 104, 1, 146, 116 },
			{ 2.5, 135, 101, 1, 138, 117 }, { 3.5, 123, 108, 1, 131, 121 }, { 5.45, 91, 107, 0.95, 124, 111 }, { 6.25, 92, 108, 0.95, 121, 113 },
			{ 10.7, 102, 108, 0.75, 127, 112 }, { 17, 113, 110, 0.7, 134, 113 }, { 26, 117, 105, 0.7, 138, 113 }, { 31, 131, 101, 0.65, 139, 113 },
			{ 36, 142, 96, 0.65, 145, 113 }, { 40, 146, 96, 0.65, 146, 113 }
		}
	},
	{
		Id = "80k", Owner = "Germany", Radius = 1.5, Entry = { 190, 124 }, Entrenched = 18,
		Units = { ["ger.vg"] = 8, ["ger.gun"] = 2 },
		Keys =
		{
			{ 0, 160, 127, 1, 188, 131 }, { 0.23, 160, 127, 1, 188, 131 }, { 1, 170, 137, 1, 186, 142 }, { 2, 165, 139, 0.95, 186, 144 },
			{ 8, 165, 139, 0.85, 186, 144 }, { 14, 170, 137, 0.85, 186, 142 }, { 18, 160, 127, 0.8, 188, 131 }, { 40, 160, 127, 0.8, 188, 131 }
		}
	},
	{
		Id = "53k", Owner = "Germany", Radius = 2, Entry = { 170, 123 },
		Units = { ["ger.vg"] = 4, ["ger.stug"] = 1, ["ger.panzer4"] = 1, ["ger.grenadier"] = 1 },
		Keys =
		{
			{ 6.5, 166, 110, 0 }, { 6.8, 158, 110, 1 }, { 8, 134, 113, 1, 140, 118 }, { 17, 138, 109, 0.85, 140, 117 }, { 31, 139, 109, 0.75, 146, 117 },
			{ 36, 144, 105, 0.75, 146, 115 }, { 40, 147, 105, 0.75, 147, 115 }
		}
	},
	{
		Id = "5k", Owner = "USA", Radius = 2, Entry = { 158, 2 }, Entrenched = 3,
		Units = { ["usa.rifle"] = 19, ["usa.atgun"] = 4, ["usa.m10"] = 1, ["usa.sherman"] = 3, ["usa.howitzer"] = 4, ["usa.howitzer155"] = 1 },
		Keys =
		{
			{ 0, 168, 13, 0.45, 173, 42 }, { 1, 168, 13, 0.55, 172, 42 }, { 1.75, 168, 13, 0.7, 167, 40 }, { 3, 168, 13, 0.85, 157, 34 },
			{ 4, 168, 13, 1, 157, 34 }, { 6.5, 168, 13, 0.95, 157, 34 }, { 18, 168, 13, 0.9, 157, 34 }, { 40, 168, 13, 0.9, 157, 34 }
		}
	},
	{
		Id = "14cav", Owner = "USA", Radius = 1, Entry = { 161, 52 },
		Units = { ["usa.cavalry"] = 3, ["usa.stuart"] = 1 },
		Keys =
		{
			{ 0, 174, 50, 1, 169, 52 }, { 0.5, 173, 50, 0.67, 166, 52 }, { 1, 161, 52, 0.34 }, { 1.4, 156, 52, 0 }
		}
	},
	{
		Id = "106s", Owner = "USA", Radius = 1.5, Entry = { 173, 62 }, Leaves = 3.5,
		Units = { ["usa.rifle"] = 5 },
		Keys =
		{
			{ 0, 173, 61, 1, 175, 66 }, { 3.6, 173, 61, 1, 175, 65 }, { 3.7, 173, 62, 0 }
		}
	},
	{
		Id = "stvith", Owner = "USA", Radius = 2, Entry = { 129, 57 }, Feed = { 8, 40, 2 },
		Units = { ["usa.sherman"] = 4, ["usa.sherman76"] = 1, ["usa.stuart"] = 1, ["usa.m36"] = 1, ["usa.m10"] = 1, ["usa.rifle"] = 5, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 0, 153, 62, 0.25, 151, 68 }, { 1, 153, 58, 0.3, 152, 66 }, { 1.5, 153, 56, 0.7, 152, 66 }, { 2, 153, 56, 1, 152, 66 },
			{ 5.6, 153, 56, 0.85, 151, 66 }, { 5.9, 139, 57, 0.8, 139, 64 }, { 7, 132, 56, 0.75, 135, 62 }, { 7.8, 118, 55, 0.75, 119, 60 },
			{ 9, 103, 52, 0.7, 107, 54 }, { 18, 103, 52, 0.8, 107, 54 }, { 33, 135, 54, 0.85, 137, 58 }, { 37, 143, 57, 0.85, 143, 59 },
			{ 38, 145, 58, 0.85, 148, 62 }, { 40, 148, 57, 0.8, 153, 63 }
		}
	},
	{
		Id = "28id", Owner = "USA", Radius = 2, Entry = { 140, 100 },
		Units = { ["usa.rifle"] = 8, ["usa.sherman"] = 1, ["usa.atgun"] = 1, ["usa.howitzer"] = 3, ["usa.stuart"] = 1 },
		Keys =
		{
			{ 0, 162, 94, 1, 164, 114 }, { 0.6, 161, 95, 0.9, 156, 112 }, { 1, 148, 92, 0.75, 150, 114 }, { 1.5, 140, 90, 0.6, 138, 109 },
			{ 2.5, 126, 85, 0.4, 132, 113 }, { 3.2, 121, 91, 0.25, 123, 108 }, { 3.8, 87, 109, 0.2 }, { 5.5, 83, 112, 0.18 }, { 40, 83, 112, 0.18 }
		}
	},
	{
		Id = "112", Owner = "USA", Radius = 1.5, Entry = { 140, 70 }, Leaves = 7,
		Units = { ["usa.rifle"] = 3, ["usa.atgun"] = 1 },
		Keys =
		{
			{ 0, 147, 73, 1, 148, 85 }, { 2, 147, 73, 1, 148, 85 }, { 2.6, 146, 67, 0.67, 147, 72 }, { 5.9, 139, 66, 0.67, 140, 70 },
			{ 7, 132, 62, 0.67, 134, 64 }, { 7.6, 128, 61, 0 }
		}
	},
	{
		Id = "4id", Owner = "USA", Radius = 2, Entry = { 160, 155 }, Entrenched = 2,
		Units = { ["usa.rifle"] = 11, ["usa.sherman"] = 3, ["usa.m10"] = 1, ["usa.howitzer"] = 3 },
		Keys =
		{
			{ 0, 153, 138, 0.5, 188, 147 }, { 2, 155, 142, 0.7, 188, 148 }, { 8, 155, 142, 1, 188, 148 }, { 14, 157, 140, 0.95, 188, 147 },
			{ 18, 153, 137, 0.9, 188, 143 }, { 40, 153, 137, 0.9, 188, 143 }
		}
	},
	{
		Id = "12k", Owner = "USA", Radius = 2, Entry = { 146, 155 },
		Units = { ["usa.rifle"] = 7, ["usa.sherman"] = 1, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 8, 146, 155, 0 }, { 8.5, 132, 141, 1, 148, 142 }, { 33, 132, 141, 0.9, 148, 142 }, { 33.4, 141, 126, 0.9, 148, 126 },
			{ 36, 140, 117, 0.85, 151, 112 }, { 40, 146, 104, 0.8, 149, 99 }
		}
	},
	{
		Id = "30id", Owner = "USA", Radius = 2, Entry = { 140, 3 },
		Units = { ["usa.rifle"] = 11, ["usa.sherman"] = 3, ["usa.m10"] = 3, ["usa.howitzer"] = 3 },
		Keys =
		{
			{ 1.3, 140, 3, 0 }, { 1.6, 136, 31, 0.4, 147, 30 }, { 2.4, 118, 28, 0.8, 145, 30 }, { 3, 112, 30, 1, 145, 30 }, { 5, 114, 31, 1, 147, 31 },
			{ 8, 113, 40, 0.9, 144, 38 }, { 18, 113, 40, 0.85, 144, 38 }, { 28, 113, 40, 0.85, 144, 38 }, { 30, 140, 53, 0.85, 151, 50 },
			{ 38, 146, 53, 0.8, 154, 52 }, { 40, 148, 53, 0.8, 156, 52 }
		}
	},
	{
		Id = "82ab", Owner = "USA", Radius = 2, Entry = { 93, 34 },
		Units = { ["usa.airborne"] = 9, ["usa.howitzer"] = 1, ["usa.atgun"] = 1 },
		Keys =
		{
			{ 3, 93, 34, 0 }, { 3.3, 97, 42, 1, 103, 47 }, { 4, 108, 50, 1, 125, 60 }, { 9, 107, 51, 0.9, 122, 62 }, { 18, 107, 51, 0.9, 122, 62 },
			{ 22, 112, 55, 0.8, 128, 61 }, { 34, 136, 57, 0.75, 137, 59 }, { 40, 139, 54, 0.7, 139, 57 }
		}
	},
	{
		Id = "bastogne", Owner = "USA", Radius = 3, Entry = { 103, 99 }, Entrenched = 3.4, Feed = { 11, 40, 2 },
		Units = { ["usa.airborne"] = 11, ["usa.sherman"] = 3, ["usa.stuart"] = 1, ["usa.m18"] = 1, ["usa.howitzer155"] = 4 },
		Keys =
		{
			{ 2.2, 103, 108, 0 }, { 2.5, 111, 94, 0.27, 111, 101 }, { 3, 109, 85, 0.4, 111, 101 }, { 3.4, 99, 90, 1, 108, 103 }, { 4.7, 99, 90, 1, 108, 103 },
			{ 10.7, 99, 90, 0.9, 108, 103 }, { 17, 100, 90, 0.85, 109, 103 }, { 22, 101, 88, 0.85, 111, 94 }, { 30, 106, 82, 0.8, 111, 86 },
			{ 40, 111, 80, 0.75, 119, 84 }
		}
	},
	{
		Id = "4ad", Owner = "USA", Radius = 2, Entry = { 116, 150 }, Feed = { 7, 40, 1.5 },
		Units = { ["usa.sherman"] = 4, ["usa.sherman76"] = 3, ["usa.stuart"] = 1, ["usa.m18"] = 1, ["usa.rifle"] = 4, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 5.6, 116, 150, 0 }, { 5.9, 97, 137, 1, 110, 137 }, { 6.25, 97, 137, 1, 110, 137 }, { 6.6, 100, 119, 1, 109, 119 },
			{ 7.5, 92, 115, 0.9, 104, 115 }, { 9.5, 94, 110, 0.8, 104, 110 }, { 10.7, 96, 105, 0.7, 99, 101 }, { 11.5, 94, 105, 0.7, 102, 108 },
			{ 17, 94, 105, 0.9, 102, 108 }, { 18, 111, 103, 0.9, 118, 109 }, { 26, 119, 101, 0.85, 127, 109 }, { 31, 127, 93, 0.85, 135, 105 },
			{ 36, 140, 89, 0.8, 143, 104 }, { 40, 144, 88, 0.8, 144, 100 }
		}
	},
	{
		Id = "3k", Owner = "USA", Radius = 2, Entry = { 141, 154 },
		Units = { ["usa.rifle"] = 12, ["usa.sherman"] = 1, ["usa.m10"] = 1, ["usa.howitzer"] = 3, ["usa.howitzer155"] = 1 },
		Keys =
		{
			{ 5.7, 141, 154, 0 }, { 5.9, 116, 137, 1, 146, 141 }, { 6.25, 116, 137, 1, 146, 141 }, { 7.5, 116, 117, 0.95, 144, 126 },
			{ 10, 116, 112, 0.85, 146, 123 }, { 17, 118, 110, 0.8, 146, 119 }, { 31, 128, 111, 0.8, 142, 120 }, { 36, 139, 109, 0.75, 142, 120 },
			{ 40, 143, 106, 0.75, 146, 117 }
		}
	},
	{
		Id = "3a2", Owner = "USA", Radius = 3, Entry = { 72, 130 }, Feed = { 14, 40, 1.5 },
		Units = { ["usa.sherman"] = 7, ["usa.sherman76"] = 3, ["usa.m36"] = 1, ["usa.stuart"] = 1, ["usa.rifle"] = 11, ["usa.airborne"] = 3, ["usa.howitzer"] = 3, ["usa.howitzer155"] = 1 },
		Keys =
		{
			{ 12.3, 72, 130, 0 }, { 12.8, 82, 109, 0.4, 93, 113 }, { 14, 82, 102, 0.6, 90, 109 }, { 16, 82, 95, 0.8, 91, 105 }, { 17, 85, 93, 1, 91, 104 },
			{ 22, 86, 85, 0.95, 95, 86 }, { 27, 87, 77, 0.9, 103, 79 }, { 30, 99, 77, 0.9, 109, 79 }, { 31, 108, 77, 0.9, 117, 79 },
			{ 36, 136, 77, 0.85, 139, 83 }, { 40, 143, 77, 0.8, 144, 83 }
		}
	},
	{
		Id = "84id", Owner = "USA", Radius = 2, Entry = { 56, 30 }, Entrenched = 5.5,
		Units = { ["usa.rifle"] = 8, ["usa.m10"] = 1, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 5, 56, 30, 0 }, { 5.3, 58, 59, 1, 73, 68 }, { 16, 58, 59, 0.9, 73, 68 }, { 17.5, 84, 51, 0.9, 89, 51 }, { 22, 83, 62, 0.85, 90, 61 },
			{ 27, 84, 66, 0.8, 91, 67 }, { 31, 99, 70, 0.8, 105, 70 }, { 40, 99, 70, 0.8, 105, 70 }
		}
	},
	{
		Id = "7k", Owner = "USA", Radius = 2, Entry = { 56, 30 },
		Units = { ["usa.rifle"] = 11, ["usa.sherman"] = 1, ["usa.howitzer"] = 3 },
		Keys =
		{
			{ 8, 56, 30, 0 }, { 9, 64, 57, 0.5, 72, 54 }, { 11, 84, 50, 1, 100, 51 }, { 18, 86, 50, 1, 102, 53 }, { 22, 90, 59, 0.9, 106, 60 },
			{ 27, 95, 64, 0.85, 113, 64 }, { 31, 107, 70, 0.8, 123, 68 }, { 36, 127, 66, 0.8, 134, 67 }, { 40, 137, 64, 0.8, 139, 65 }
		}
	},
	{
		Id = "3ad", Owner = "USA", Radius = 2, Entry = { 93, 34 }, Feed = { 8, 40, 1.5 },
		Units = { ["usa.sherman"] = 4, ["usa.sherman76"] = 1, ["usa.stuart"] = 1, ["usa.m36"] = 1, ["usa.rifle"] = 4, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 5, 93, 34, 0 }, { 5.3, 84, 51, 1, 98, 55 }, { 8, 84, 51, 0.8, 98, 55 }, { 11, 86, 54, 0.8, 98, 55 }, { 17, 90, 55, 0.9, 99, 56 },
			{ 18, 91, 56, 0.9, 102, 58 }, { 22, 95, 62, 0.85, 107, 61 }, { 28, 107, 70, 0.85, 118, 69 }, { 31, 112, 72, 0.85, 121, 72 },
			{ 36, 131, 69, 0.85, 140, 71 }, { 40, 138, 66, 0.85, 142, 69 }
		}
	},
	{
		Id = "2ad", Owner = "USA", Radius = 2, Entry = { 56, 30 }, Feed = { 10, 40, 1.5 },
		Units = { ["usa.sherman"] = 5, ["usa.sherman76"] = 3, ["usa.stuart"] = 1, ["usa.m36"] = 1, ["usa.m10"] = 1, ["usa.rifle"] = 3, ["usa.howitzer"] = 1 },
		Keys =
		{
			{ 6.5, 56, 30, 0 }, { 7, 44, 54, 1, 53, 55 }, { 9.33, 44, 54, 1, 53, 55 }, { 9.6, 35, 58, 1, 43, 60 }, { 10, 30, 61, 0.95, 39, 63 },
			{ 10.5, 29, 63, 0.95, 38, 65 }, { 11.5, 48, 65, 0.9, 56, 69 }, { 16, 48, 65, 0.9, 56, 69 }, { 17.5, 86, 48, 0.95, 94, 48 },
			{ 18, 84, 55, 0.95, 90, 58 }, { 22, 84, 63, 0.9, 84, 65 }, { 27, 92, 69, 0.85, 99, 69 }, { 31, 109, 72, 0.85, 111, 72 },
			{ 40, 115, 71, 0.85, 123, 72 }
		}
	},
	{
		Id = "29ab", Owner = "Britain", Radius = 2, Entry = { 5, 50 }, Entrenched = 5,
		Units = { ["bri.sherman"] = 4, ["bri.rifle"] = 4 },
		Keys =
		{
			{ 3.5, 5, 50, 0 }, { 5, 8, 77, 0.5, 14, 66 }, { 7, 8, 77, 1, 14, 66 }, { 8.5, 12, 72, 1, 20, 64 }, { 9.4, 16, 68, 1, 28, 63 },
			{ 10.5, 10, 72, 1, 15, 66 }, { 40, 8, 77, 0.85, 14, 66 }
		}
	},
	{
		Id = "namur", Owner = "Britain", Radius = 1, Entry = { 27, 12 }, Entrenched = 5,
		Units = { ["bri.sherman"] = 1, ["bri.rifle"] = 1 },
		Keys =
		{
			{ 3.5, 27, 12, 0 }, { 5, 18, 30, 1, 24, 30 }, { 40, 18, 30, 1, 24, 30 }
		}
	},
	{
		Id = "30k", Owner = "Britain", Radius = 2, Entry = { 16, 68 },
		Units = { ["bri.rifle"] = 8, ["bri.sherman"] = 3 },
		Keys =
		{
			{ 15.5, 16, 68, 0 }, { 16, 52, 67, 1, 66, 70 }, { 18, 52, 67, 1, 66, 70 }, { 23, 55, 73, 0.9, 70, 71 }, { 27, 66, 75, 0.85, 76, 73 },
			{ 31, 76, 73, 0.8, 84, 77 }, { 40, 76, 73, 0.8, 84, 77 }
		}
	}
}

-- Who holds each landmark in history. "con" is fought over. Actor names are set in tools/historia/bulge-map.json.
-- Hold: the three places the USA must hold together to close the bulge. Meuse: the crossings Germany wants.
-- Ally: held for the American side by this player.
Landmarks =
{
	{ Actor = "Bastogne", Hold = true, Own = { { 0, "USA" } } },
	{ Actor = "Noville", Own = { { 0, "USA" }, { 3, "con" }, { 4.75, "Germany" }, { 30, "USA" } } },
	{ Actor = "StVith", Hold = true, Own = { { 0, "USA" }, { 5.9, "Germany" }, { 38, "USA" } } },
	{ Actor = "SchneeEifel", Own = { { 0, "USA" }, { 1.38, "con" }, { 3.67, "Germany" } } },
	{ Actor = "Elsenborn", Own = { { 0, "USA" } } },
	{ Actor = "Krinkelt", Own = { { 0, "USA" }, { 1.45, "con" }, { 3.8, "Germany" } } },
	{ Actor = "Monschau", Own = { { 0, "USA" } } },
	{ Actor = "Malmedy", Own = { { 0, "USA" } } },
	{ Actor = "Stavelot", Own = { { 0, "USA" }, { 2.33, "Germany" }, { 3, "con" }, { 8, "USA" } } },
	{ Actor = "TroisPonts", Own = { { 0, "USA" } } },
	{ Actor = "LaGleize", Own = { { 0, "USA" }, { 2.6, "Germany" }, { 8, "USA" } } },
	{ Actor = "Stoumont", Own = { { 0, "USA" }, { 3.44, "Germany" }, { 8, "USA" } } },
	{ Actor = "FuelDump", Own = { { 0, "USA" } } },
	{ Actor = "Houffalize", Hold = true, Own = { { 0, "USA" }, { 5, "Germany" }, { 31.2, "USA" } } },
	{ Actor = "Hotton", Own = { { 0, "USA" } } },
	{ Actor = "Marche", Own = { { 0, "USA" } } },
	{ Actor = "Celles", Own = { { 0, "USA" }, { 8, "Germany" }, { 9.33, "con" }, { 10.5, "USA" } } },
	{ Actor = "Dinant", Meuse = true, Ally = "Britain", Own = { { 0, "Britain" } } },
	{ Actor = "Namur", Meuse = true, Ally = "Britain", Own = { { 0, "Britain" } } },
	{ Actor = "Huy", Meuse = true, Own = { { 0, "USA" } } },
	{ Actor = "Liege", Meuse = true, Own = { { 0, "USA" } } },
	{ Actor = "Arlon", Own = { { 0, "USA" } } },
	{ Actor = "Luxembourg", Own = { { 0, "USA" } } }
}

-- Dated events shown in the panel: day and text key. The first is Hitler's decision of 16 September.
Events =
{
	{ -91, "event-hitler" }, { 0.23, "event-barrage" }, { 0.4, "event-fog" }, { 0.5, "event-hofen" }, { 0.67, "event-lanzerath" },
	{ 0.8, "event-antwerp" }, { 0.9, "event-greif" }, { 1.13, "event-stosser" }, { 1.18, "event-honsfeld" }, { 1.33, "event-bullingen" },
	{ 1.38, "event-schnee-eifel" }, { 1.45, "event-krinkelt" }, { 1.53, "event-baugnez" }, { 1.6, "event-wereth" },
	{ 1.7, "event-stvith-clarke" }, { 1.75, "event-stavelot-dusk" }, { 2.33, "event-stavelot" }, { 2.4, "event-fuel-burned" },
	{ 2.48, "event-trois-ponts" }, { 2.65, "event-air-peiper" }, { 2.85, "event-lienne" }, { 2.9, "event-luftwaffe" },
	{ 3.2, "event-101st" }, { 3.44, "event-stoumont" }, { 3.5, "event-verdun" }, { 3.55, "event-noville" }, { 3.67, "event-surrender" },
	{ 3.8, "event-krinkelt-left" }, { 4.3, "event-montgomery" }, { 4.5, "event-butgenbach" }, { 4.7, "event-12ss-fuel" },
	{ 4.75, "event-noville-falls" }, { 5.3, "event-skorzeny" }, { 5.35, "event-ortheuville" }, { 5.45, "event-bastogne-cut" },
	{ 5.9, "event-stvith-falls" }, { 6.25, "event-patton" }, { 6.5, "event-nuts" }, { 6.6, "event-snow" }, { 6.7, "event-elsenborn-last" },
	{ 7.2, "event-clear" }, { 7.5, "event-airdrop" }, { 7.6, "event-salm" }, { 7.8, "event-nine-km" }, { 8.02, "event-peiper-ends" },
	{ 8.3, "event-high-water" }, { 8.5, "event-air-day" }, { 8.6, "event-bande" }, { 8.8, "event-bastogne-bombed" },
	{ 8.85, "event-manteuffel" }, { 9.17, "event-christmas" }, { 9.33, "event-celles" }, { 10.5, "event-celles-ends" },
	{ 10.7, "event-relief" }, { 11.2, "event-corridor" }, { 12.5, "event-weather-ends" }, { 14.9, "event-bastogne-raid" },
	{ 15.95, "event-nordwind" }, { 16.35, "event-bodenplatte" }, { 16.5, "event-chenogne" }, { 17.5, "event-last-attack" },
	{ 18.3, "event-counter" }, { 22.3, "event-drifts" }, { 23.3, "event-withdraw" }, { 27.3, "event-vistula" },
	{ 29.3, "event-baugnez-found" }, { 30.3, "event-noville-back" }, { 31.2, "event-houffalize" }, { 33.3, "event-diekirch" },
	{ 37.4, "event-sun" }, { 38.3, "event-stvith-back" }, { 40, "event-end" }
}

-- Where Watch stops, with a card: day, text key and the place the card is about (x, y)
Moments =
{
	{ 0.35, "moment-fog", 171, 50 },
	{ 2.5, "moment-bridges", 115, 52 },
	{ 6.5, "moment-nuts", 105, 97 },
	{ 8.35, "moment-meuse", 34, 64 },
	{ 10.7, "moment-relief", 99, 104 },
	{ 31.25, "moment-houffalize", 115, 77 },
	{ 40, "moment-end", 149, 62 }
}

-- What a paused battle has dots for: text key, and a place (x, y) or the units it is about
Details =
{
	{ "bastogne", 105, 98 },
	{ "stvith", 149, 61 },
	{ "elsenborn", 160, 28 },
	{ "lanzerath", 173, 48 },
	{ "schnee", 177, 64 },
	{ "baugnez", 146, 40 },
	{ "fuel", 134, 32 },
	{ "lagleize", 122, 37 },
	{ "meuse", 14, 68 },
	{ "sherman", Units = "usa.sherman,usa.sherman76" },
	{ "panther", Units = "ger.panther,ger.panzer4" },
	{ "tiger2", Units = "ger.tiger2" },
	{ "disguise", Units = "ger.skorzeny" },
	{ "airborne", Units = "usa.airborne" }
}

-- Where the camera looks in Watch: day, x, y
CameraTrack =
{
	{ 0, 160, 86 }, { 0.32, 160, 86 }, { 0.5, 172, 49 }, { 0.95, 172, 49 }, { 1.2, 166, 42 }, { 1.36, 163, 40 }, { 1.5, 148, 40 },
	{ 1.62, 148, 44 }, { 1.74, 133, 47 }, { 1.84, 133, 47 }, { 1.95, 166, 33 }, { 2.15, 166, 33 }, { 2.3, 134, 44 }, { 2.42, 134, 42 },
	{ 2.5, 119, 43 }, { 2.75, 119, 39 }, { 2.95, 118, 37 }, { 3.1, 104, 96 }, { 3.3, 104, 96 }, { 3.42, 116, 36 }, { 3.55, 116, 36 },
	{ 3.65, 172, 62 }, { 3.78, 172, 62 }, { 3.95, 109, 85 }, { 4.2, 109, 85 }, { 4.4, 161, 36 }, { 4.6, 161, 36 }, { 4.75, 108, 87 },
	{ 5.0, 84, 84 }, { 5.15, 84, 84 }, { 5.28, 145, 36 }, { 5.4, 145, 36 }, { 5.5, 103, 96 }, { 5.7, 103, 96 }, { 5.85, 149, 60 },
	{ 6.05, 147, 60 }, { 6.25, 105, 124 }, { 6.42, 104, 118 }, { 6.55, 103, 97 }, { 6.75, 103, 97 }, { 6.9, 160, 32 }, { 7.1, 160, 32 },
	{ 7.3, 103, 96 }, { 7.6, 103, 96 }, { 7.8, 46, 65 }, { 7.95, 46, 65 }, { 8.02, 121, 37 }, { 8.15, 121, 37 }, { 8.3, 33, 63 },
	{ 8.6, 33, 63 }, { 8.8, 103, 96 }, { 9.0, 98, 93 }, { 9.25, 96, 92 }, { 9.4, 36, 62 }, { 10.3, 36, 63 }, { 10.55, 98, 106 },
	{ 11.2, 100, 102 }, { 11.5, 56, 70 }, { 12.2, 56, 70 }, { 12.8, 100, 104 }, { 15.8, 100, 104 }, { 16.3, 60, 67 }, { 16.8, 60, 67 },
	{ 17.3, 112, 100 }, { 18, 112, 100 }, { 18.4, 94, 56 }, { 21, 92, 60 }, { 23, 98, 84 }, { 26, 104, 84 }, { 28.5, 110, 78 },
	{ 30.3, 109, 84 }, { 31, 113, 77 }, { 32.5, 114, 76 }, { 33.3, 144, 128 }, { 35, 144, 122 }, { 37, 148, 60 }, { 38.6, 148, 60 },
	{ 40, 156, 78 }
}

-- Air raids in Watch and Play: day, target cell and, when it is not Germany's, whose. Allied aircraft were
-- grounded until 23 December except for one strike on Peiper; then they flew daily until the 27th, and on 22 January.
Raids =
{
	{ 2.65, 121, 40, "USA" }, { 7.25, 148, 61, "USA" }, { 7.6, 111, 84, "USA" }, { 8.2, 40, 63, "USA" }, { 8.55, 114, 79, "USA" },
	{ 8.8, 103, 97 }, { 9.4, 36, 63, "USA" }, { 9.6, 57, 75, "USA" }, { 10.3, 110, 90, "USA" }, { 11.3, 58, 76, "USA" },
	{ 14.9, 103, 97 }, { 37.4, 152, 56, "USA" }, { 37.6, 146, 74, "USA" }
}

Find = function(name)
	for _, l in ipairs(Landmarks) do
		if l.Actor == name then
			return l
		end
	end
end

Ramp = function(from, to)
	return math.max(0, math.min(1, (Day - from) / (to - from)))
end

-- The days Allied aircraft could fly: 23-27 December and 22 January
ClearSky = function()
	return (Day >= 7 and Day < 12) or (Day >= 37 and Day < 38)
end

-- Four acts: mist and mud until 21 December, snow on the 22nd, clear frost from the 23rd to the 27th,
-- then overcast, blizzards and deep snow, with one bright day on 22 January.
Weather = function()
	-- The ground is the snow tile set throughout; until the snow of 22 December it is darkened to mud and mist
	local mud = 1 - Ramp(5.8, 6.4)
	local clear = math.min(Ramp(6.9, 7.2), 1 - Ramp(11.8, 12.3)) + math.min(Ramp(36.9, 37.1), 1 - Ramp(37.9, 38.1))
	local grey = 1 - mud - clear
	-- The attack began at 05:30, in the dark
	local night = Day < 0.5 and 1 - Ramp(0.2, 0.34) or 0

	Lighting.Red = (0.72 * mud + 1.0 * clear + 0.84 * grey) * (1 - 0.2 * night)
	Lighting.Green = (0.70 * mud + 1.0 * clear + 0.88 * grey) * (1 - 0.18 * night)
	Lighting.Blue = (0.60 * mud + 1.08 * clear + 1.0 * grey) * (1 - 0.05 * night)
	Lighting.Ambient = (0.82 * mud + 1.08 * clear + 0.9 * grey) * (1 - 0.12 * night)
	Historia.Winter = (Day >= 6 and Day < 7) or (Day >= 13 and Day < 37) or Day >= 38
end

-- How far west fuel had come by each day: day and column. It is the pace of the spearheads in history (the Our,
-- Stavelot, La Gleize, Noville, Ortheuville, Marche, Conneux), and it ends just past Foy-Notre-Dame, about
-- 6-9 km short of the Meuse. In Watch no German vehicle is ever west of it.
FuelReach = { { 0, 150 }, { 1, 126 }, { 1.7, 118 }, { 2.4, 110 }, { 3, 104 }, { 3.5, 100 }, { 4.5, 84 }, { 5, 72 }, { 5.5, 70 }, { 6.5, 54 }, { 7.5, 38 }, { 8, 26 } }
OurLine = 150 -- the Our: on a clear day aircraft slow everything west of it
OnFoot = { ["ger.vg"] = true, ["ger.para"] = true }

-- The American fuel dump north of Stavelot was emptied on 17-19 December: it can only be captured before then
DumpEmptied = 4

FuelLine = function()
	local reach = FuelReach[#FuelReach][2]
	for i = 1, #FuelReach - 1 do
		local a, b = FuelReach[i], FuelReach[i + 1]
		if Day >= a[1] and Day < b[1] then
			reach = Lerp(a[2], b[2], (Day - a[1]) / (b[1] - a[1]))
		end
	end
	return reach
end

-- Fuel decided the pace. The German armour had fuel for a part of the way and was to capture the rest: it never did,
-- and its supply lagged behind the tanks. A German vehicle that gets ahead of its fuel has empty tanks and barely
-- moves; infantry can walk on, as the advance guard at Foy-Notre-Dame was ordered to.
-- A German side that takes the American fuel dump north of Stavelot before it is emptied drives where it likes.
Supply = function()
	if not FuelCaptured and Day < DumpEmptied and Find("FuelDump").Holder == "Germany" then
		FuelCaptured = true
		Report("fuel dump captured")
	end

	local reach = FuelLine()
	local clear = ClearSky()
	-- The Bastogne garrison was down to ten shells a gun a day from the encirclement to the first supply drop
	local shells = Day >= 5.45 and Day < 7.5
	for _, group in ipairs(Groups) do
		group.Tokens = group.Tokens or { }
		for _, a in ipairs(group.Actors) do
			if not a.IsDead and a.IsInWorld then
				local t = group.Tokens[a] or { }
				group.Tokens[a] = t

				-- Play: a day's march is a day's march. At full speed a column crosses the whole map in one day of
				-- the calendar; in Watch the script keeps every group where history had it.
				Toggle(a, t, "march", Mode == "play")

				if group.Owner == "Germany" and not OnFoot[a.Type] then
					local x = a.Location.X
					local dry = not FuelCaptured and x < reach
					Toggle(a, t, "dry", dry)
					-- Aircraft slow and starve more than they kill
					Toggle(a, t, "nofuel", clear and x < OurLine and not dry)
				elseif group.Id == "bastogne" then
					Toggle(a, t, "noammo", shells)
				end
			end
		end
	end

	BlowBridge()
end

-- The bridge at Trois-Ponts (centre cell): engineers blew it in front of Peiper at 11:30 on 18 December
TroisPontsBridge = { 116, 45 }

BlowBridge = function()
	if BridgeBlown then
		return
	end

	local centre = Map.CenterOfCell(C(TroisPontsBridge[1], TroisPontsBridge[2]))
	local due = Day >= 2.48
	if not due then
		for _, a in ipairs(Map.ActorsInCircle(centre, WDist.FromCells(7))) do
			if a.Owner == Germany and a.HasProperty("Move") and not a.IsDead then
				due = true
				break
			end
		end
	end

	if not due then
		return
	end

	BridgeBlown = true
	local blown = 0
	for _, a in ipairs(Map.ActorsInWorld) do
		if (a.Type == "br1" or a.Type == "br2" or a.Type == "br3") and not a.IsDead then
			local d = a.CenterPosition - centre
			if math.abs(d.X) < 6 * 1024 and math.abs(d.Y) < 6 * 1024 then
				a.Kill()
				blown = blown + 1
			end
		end
	end
	Report("trois-ponts bridge blown, " .. blown .. " spans")
end

-- The groups an Allied commander would throw at a break-through to the Meuse, and how close is too close (cells).
-- The British on the river answer any German who comes near; the rest come when it is a real force.
MeuseGuards = { ["29ab"] = true, ["namur"] = true, ["30k"] = true }
MeuseReserves = { ["2ad"] = true, ["3ad"] = true, ["84id"] = true, ["7k"] = true, ["3a2"] = true }
MeuseAlarmRange = 14
MeuseAlarmUnits = 4

-- Play against the Allied bot: German units near a Meuse crossing bring the reserves down on them.
-- When the crossings are safe again the reserves go back to the plan.
DefendMeuse = function()
	if not USA.IsBot then
		return
	end

	local threatened, most = nil, 0
	for _, l in ipairs(Landmarks) do
		if l.Meuse then
			local count = 0
			for _, a in ipairs(Map.ActorsInCircle(l.Ref.CenterPosition, WDist.FromCells(MeuseAlarmRange))) do
				if a.Owner == Germany and a.HasProperty("Move") and not a.IsDead then
					count = count + 1
				end
			end
			if count > most then
				threatened, most = l, count
			end
		end
	end

	local alarm = most >= MeuseAlarmUnits
	if alarm and not MeuseAlarm then
		Report("meuse in danger at " .. threatened.Actor)
	end
	MeuseAlarm = alarm

	for _, group in ipairs(Groups) do
		local called = (MeuseGuards[group.Id] and threatened ~= nil) or (MeuseReserves[group.Id] and alarm)
		if MeuseGuards[group.Id] or MeuseReserves[group.Id] then
			group.Recalled = called
			if called then
				for _, a in ipairs(Alive(group)) do
					if a.IsIdle then
						a.AttackMove(threatened.Ref.Location + CVec.New(1, 3), 3)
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

	DefendMeuse()

	-- Germany's goal was the Meuse and Antwerp beyond it. A crossing taken and kept for two days is more than it
	-- ever had; it only counts with St. Vith or Bastogne behind it, the road hubs every supply column had to pass.
	local meuse = false
	for _, l in ipairs(Landmarks) do
		if l.Meuse and l.Holder == "Germany" then
			meuse = true
		end
	end
	local hub = Find("StVith").Holder == "Germany" or Find("Bastogne").Holder == "Germany"
	if meuse and hub then
		MeuseHeldSince = MeuseHeldSince or Day
	else
		MeuseHeldSince = nil
	end

	local held, total = Holds("USA", "Hold")
	local germanWins, alliedWins = false, false
	if MeuseHeldSince ~= nil and Day - MeuseHeldSince >= MeuseHoldDays then
		germanWins = true
	elseif Day >= CloseFrom and held == total and not meuse then
		alliedWins = true -- Bastogne, St. Vith and Houffalize are American: the bulge is closed
	elseif Day >= LastDay + 0.45 then
		germanWins = true -- 25 January is over and Germany still holds ground that history lost
	end

	if not germanWins and not alliedWins then
		return
	end

	Decided = true
	Historia.Quiz(12)
	Report(germanWins and "germany wins" or "usa wins")
	local humanWins = (Human == USA and alliedWins) or (Human == Germany and germanWins)
	Historia.Set("caption", UserInterface.GetFluentMessage(humanWins and "ending-won" or "ending-lost") .. "\n\n" .. UserInterface.GetFluentMessage("ending-history"))
	if humanWins then
		Human.MarkCompletedObjective(Objective)
	else
		Human.MarkFailedObjective(Objective)
	end
end
