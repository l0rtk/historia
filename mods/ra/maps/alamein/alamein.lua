--[[
   Second Battle of El Alamein, 23 October to 11 November 1942.

   The battle's data and its own rules; the engine is mods/ra/scripts/historia-battle.lua.
   Everything is a function of the calendar. Day 0 is 23 October 1942, day 19 is 11 November; the battle
   opens at midday on day 0. A day's number is its date and hour: day 10.05 is 2 November, 01:05.
   Each army group has keyframes: where it stands and how strong it is on a given day.

   Facts and dates: reports/El Alamein battle game accuracy.md. Spec: docs/alamein-spec.md.
   Positions are cells of tools/historia/alamein-layout.json (x east, y south). The map draws the northern
   box 2.5 times larger, so get a cell from a real position (km east and north of El Alamein station) with:
   python3 tools/historia/place.py alamein <km east> <km north>
]]

Chapters =
{
	{ From = 0.5, To = 2, Ticks = 3300 },  -- 23 - 24 Oct: Lightfoot
	{ From = 2, To = 5.9, Ticks = 2700 },  -- 25 - 28 Oct: the dogfight
	{ From = 5.9, To = 10, Ticks = 2100 }, -- night 28/29 Oct - 1 Nov: Thompson's Post
	{ From = 10, To = 13, Ticks = 3900 },  -- 2 - 4 Nov: Supercharge
	{ From = 13, To = 19, Ticks = 3000 }   -- 5 - 11 Nov: pursuit
}

LastDay = 19

-- Day 0
Start = { 23, 10, 1942 }

-- Which side each player fights for; the first side named is the one that held El Alamein
Sides = { Britain = "Britain", Germany = "Germany", Italy = "Germany" }
SideNames = { "Britain", "Germany" }

-- The players a person can take, and where their camera starts
Humans = { "Britain", "Germany" }
StartCamera = { Britain = { 177, 68 }, Germany = { 127, 54 } }

-- Not used: the menu background is the Stalingrad map
ShellLoop = { From = 10, To = 12, Camera = { 128, 50, 140, 62 } }

-- Nearly every raid was British: the Desert Air Force flew over 1,000 sorties on single days
RaidOwner = "Britain"

Setup = function()
	Britain = Owners.Britain
	Germany = Owners.Germany

	-- Whoever plays Germany commands the whole Panzerarmee, as Rommel did: the Italian divisions are theirs too.
	-- In Watch, and when the script runs the Axis, the Italians are their own player with their own colour.
	if Map.LobbyOptionOrDefault("mode", "watch") == "play" and not Historia.Shellmap and not Germany.IsBot then
		Owners.Italy = Germany
	end
end

-- Watch: a unit more than this many cells behind its place stops fighting its way there and drives.
-- On 4 and 5 November the front moved 60 km in a day.
CatchUp = 9

-- Days Germany must hold El Alamein station to win at once
AlameinHoldDays = 2

-- Play against the Axis bot: it follows history up to this day (the night before the break-out) and no further
-- until the British hold Tel el Aqqaqir. The retreat then runs from that moment, early or late.
HoldUntil = 12.2
BreakOutDay = 12.26

-- A unit that has stood on one spot this many ticks is dug in: harder to hit, and its guns are ranged in.
-- Both armies had been digging since July, so every unit starts dug in; one that moves has to dig again.
DigInTicks = 375

-- Play against a bot: enemy troops this close (cells) to the place it must not lose bring its reserves there.
-- The British bot guards El Alamein station with its armour; the Axis bot guards Tel el Aqqaqir with the
-- panzer and motorised divisions, which is where Rommel sent them all in the end.
Alarms =
{
	{
		Place = "Alamein", Side = "Britain", Range = 14, Offset = { -2, 2 },
		Reserves = { ["1arm"] = true, ["10arm"] = true, ["9arm"] = true, ["7arm"] = true, nz = true, sc = true, hld = true, sa = true }
	},
	{
		Place = "Aqqaqir", Side = "Germany", Range = 10, Offset = { -2, 0 },
		Reserves = { ["15pz"] = true, littorio = true, ["21pz"] = true, ariete = true, ["90"] = true, trieste = true }
	}
}

-- The day the tanker Proserpina was sunk. From then on Axis vehicles are short of fuel (Play only: in Watch
-- the armies are where history had them).
FuelShortFrom = 3

-- Heavy rain from midday on 6 November through 7 November: nothing on wheels or tracks moves fast off the road
RainFrom, RainTo = 14.5, 16

-- Every group's unit numbers below are multiplied by this. 1.05 puts about 395 units on the map on 23 October.
ArmyScale = 1.05
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Keyframe: { day, x, y, strength [, x2, y2] }. With x2, y2 the group stands in a line from x, y to x2, y2.
-- Entry: where reinforcements come from. Radius: how far units spread around their place.
-- Feed: { from day, to day, days per unit } of steady
-- replacements in Play (British tanks were towed back and repaired; Axis wrecks were lost with the ground).
-- Leaves: the day from which a shrinking group is leaving the map or being taken prisoner, not dying.
--
-- The lines come from the report: the front of 23 October, Oxalic, the Supercharge start line and objectives,
-- the gun line on the Rahman track, the dated moves of 21st Panzer, 90th Light, Ariete and Folgore, and the
-- pursuit to El Daba, Galal and Fuka. Between sourced dates a group moves in a straight line.
-- Strength follows the report's tank counts: German tanks 249, 81 on 28 October, about 95 on 1 November,
-- 32 on the evening of 2 November; Italian 298, 197, 155; British about four fifths throughout.
Groups =
{
	{
		Id = "aus", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["aus.rifle"] = 12, ["brit.valentine"] = 4, ["brit.25pdr"] = 3, ["brit.6pdr"] = 2 },
		Keys =
		{
			{ 0.5, 154, 38, 1, 164, 58 }, { 0.92, 154, 38, 1, 164, 58 }, { 1.3, 153, 42, 0.95, 148, 57 }, { 2.9, 153, 42, 0.95, 148, 57 },
			{ 3, 153, 41, 0.95, 147, 52 }, { 5.9, 153, 41, 0.92, 147, 52 }, { 6.2, 152, 40, 0.9, 147, 47 }, { 7.95, 152, 40, 0.88, 147, 47 },
			{ 8.2, 150, 37, 0.85, 146, 46 }, { 11, 149, 36, 0.85, 146, 48 }, { 12.5, 147, 35, 0.85, 144, 46 }, { 13, 131, 30, 0.85, 131, 33 },
			{ 19, 131, 30, 0.85, 131, 33 }
		}
	},
	{
		Id = "hld", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["hld.rifle"] = 12, ["brit.valentine"] = 4, ["brit.25pdr"] = 3, ["brit.6pdr"] = 1 },
		Keys =
		{
			{ 0.5, 166, 60, 1, 172, 72 }, { 0.92, 166, 60, 1, 172, 72 }, { 1.3, 151, 59, 0.95, 154, 72 }, { 2.9, 151, 59, 0.93, 154, 72 },
			{ 3.2, 146, 58, 0.9, 145, 72 }, { 11.7, 146, 58, 0.88, 145, 72 }, { 11.75, 135, 65, 0.86, 135, 74 }, { 12.26, 130, 57, 0.82, 130, 69 },
			{ 13, 127, 56, 0.8, 127, 71 }, { 19, 127, 56, 0.8, 127, 71 }
		}
	},
	{
		Id = "nz", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["nz.rifle"] = 12, ["brit.25pdr"] = 2, ["brit.6pdr"] = 1 },
		Keys =
		{
			{ 0.5, 173, 76, 1, 175, 85 }, { 0.92, 173, 76, 1, 175, 85 }, { 1.33, 154, 82, 0.92, 162, 87 }, { 12.2, 154, 82, 0.88, 162, 87 },
			{ 12.4, 123, 61, 0.88, 123, 74 }, { 13.5, 87, 31, 0.86, 88, 35 }, { 14.4, 31, 27, 0.85, 32, 31 }, { 19, 31, 27, 0.85, 32, 31 }
		}
	},
	{
		Id = "9arm", Owner = "Britain", Radius = 2, Entry = { 218, 87 }, Feed = { 2, 13, 0.5 },
		Units = { ["brit.sherman"] = 3, ["brit.grant"] = 3, ["brit.crusader"] = 4 },
		Keys =
		{
			{ 0.5, 180, 78, 1, 180, 85 }, { 1, 180, 78, 1, 180, 85 }, { 1.15, 166, 81, 1, 167, 86 }, { 1.4, 158, 83, 0.8, 163, 86 },
			{ 5, 158, 83, 0.8, 163, 86 }, { 6.5, 184, 71, 0.8, 185, 78 }, { 9.5, 186, 72, 1, 187, 79 }, { 9.83, 186, 72, 1, 187, 79 },
			{ 10.04, 147, 52, 0.7, 147, 62 }, { 10.2, 136, 52, 0.7, 136, 62 }, { 10.27, 130, 50, 0.7, 130, 60 }, { 10.4, 130, 50, 0.18, 130, 60 },
			{ 19, 130, 50, 0.18, 130, 60 }
		}
	},
	{
		Id = "1arm", Owner = "Britain", Radius = 3, Entry = { 218, 87 }, Feed = { 2, 13, 0.5 },
		Units = { ["brit.sherman"] = 8, ["brit.crusader"] = 6, ["brit.motor"] = 6, ["brit.priest"] = 1, ["brit.25pdr"] = 2, ["brit.6pdr"] = 3, ["brit.churchill"] = 1 },
		Keys =
		{
			{ 0.5, 213, 82, 1, 216, 88 }, { 0.8, 213, 82, 1, 216, 88 }, { 1.08, 169, 63, 1, 171, 70 }, { 1.25, 156, 62, 1, 157, 70 },
			{ 1.6, 145, 63, 0.85, 145, 72 }, { 3.9, 145, 63, 0.8, 145, 72 }, { 4.01, 136, 64, 0.8, 137, 72 }, { 4.9, 136, 64, 0.78, 137, 72 },
			{ 5.3, 143, 63, 0.78, 143, 72 }, { 9.9, 143, 63, 0.8, 143, 72 }, { 10.1, 151, 52, 0.8, 151, 62 }, { 10.38, 133, 51, 0.75, 133, 62 },
			{ 12.2, 133, 51, 0.72, 133, 62 }, { 12.35, 123, 52, 0.72, 123, 62 }, { 13.3, 91, 21, 0.72, 92, 25 }, { 14.25, 7, 61, 0.7, 7, 74 },
			{ 19, 7, 61, 0.7, 7, 74 }
		}
	},
	{
		Id = "10arm", Owner = "Britain", Radius = 3, Entry = { 218, 87 }, Feed = { 2, 13, 0.5 },
		Units = { ["brit.sherman"] = 10, ["brit.grant"] = 5, ["brit.crusader"] = 7, ["brit.motor"] = 6, ["brit.25pdr"] = 3, ["brit.6pdr"] = 3 },
		Keys =
		{
			{ 0.5, 210, 90, 1, 214, 94 }, { 0.8, 210, 90, 1, 214, 94 }, { 1.08, 176, 80, 1, 178, 86 }, { 1.3, 165, 82, 1, 169, 87 },
			{ 1.5, 161, 80, 0.9, 166, 87 }, { 1.9, 161, 80, 0.9, 166, 87 }, { 1.98, 155, 85, 0.85, 160, 88 }, { 2.3, 161, 81, 0.8, 165, 87 },
			{ 10.2, 161, 81, 0.8, 165, 87 }, { 10.45, 139, 56, 0.8, 139, 66 }, { 12.2, 139, 56, 0.78, 139, 66 }, { 12.35, 123, 68, 0.78, 123, 79 },
			{ 13.4, 55, 21, 0.76, 57, 24 }, { 14.3, 21, 16, 0.75, 20, 21 }, { 15.2, 3, 12, 0.75, 3, 15 }, { 19, 3, 12, 0.75, 3, 15 }
		}
	},
	{
		Id = "sc", Owner = "Britain", Radius = 2, Entry = { 167, 58 },
		Units = { ["brit.rifle"] = 4, ["hld.rifle"] = 4, ["brit.valentine"] = 3 },
		Keys =
		{
			{ 9.4, 161, 52, 0 }, { 9.5, 159, 50, 1, 159, 56 }, { 9.9, 159, 50, 1, 159, 56 }, { 10.04, 147, 51, 1, 147, 63 }, { 10.2, 135, 51, 0.9, 135, 63 },
			{ 12.3, 135, 51, 0.85, 135, 63 }, { 13, 132, 51, 0.85, 132, 63 }, { 19, 132, 51, 0.85, 132, 63 }
		}
	},
	{
		Id = "sa", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["sa.rifle"] = 12, ["brit.valentine"] = 4, ["brit.25pdr"] = 2, ["brit.6pdr"] = 2 },
		Keys =
		{
			{ 0.5, 175, 87, 1, 174, 91 }, { 0.92, 175, 87, 1, 174, 91 }, { 1.33, 164, 87, 0.92, 166, 91 }, { 12.5, 164, 87, 0.9, 166, 91 },
			{ 13.5, 156, 86, 0.9, 157, 93 }, { 19, 156, 86, 0.9, 157, 93 }
		}
	},
	{
		Id = "ind", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["ind.rifle"] = 8, ["brit.valentine"] = 4, ["brit.25pdr"] = 2, ["brit.6pdr"] = 1 },
		Keys =
		{
			{ 0.5, 172, 94, 1, 169, 102 }, { 12.8, 172, 94, 0.95, 169, 102 }, { 13.6, 156, 95, 0.95, 152, 103 }, { 19, 156, 95, 0.95, 152, 103 }
		}
	},
	{
		Id = "5ind", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["ind.rifle"] = 4 },
		Keys =
		{
			{ 0.5, 176, 96, 1, 175, 100 }, { 11.7, 176, 96, 1, 175, 100 }, { 12, 135, 74, 1, 135, 81 }, { 12.1, 129, 74, 1, 129, 82 },
			{ 12.3, 125, 74, 0.9, 125, 83 }, { 19, 125, 74, 0.9, 125, 83 }
		}
	},
	{
		Id = "50", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["brit.rifle"] = 9, ["grk.rifle"] = 3, ["brit.25pdr"] = 3, ["brit.6pdr"] = 2 },
		Keys =
		{
			{ 0.5, 169, 106, 1, 179, 115 }, { 12.8, 169, 106, 0.95, 179, 115 }, { 13.6, 154, 107, 0.95, 164, 116 }, { 19, 154, 107, 0.95, 164, 116 }
		}
	},
	{
		Id = "44", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["brit.rifle"] = 12, ["brit.25pdr"] = 3, ["brit.6pdr"] = 2 },
		Keys =
		{
			{ 0.5, 182, 118, 1, 183, 126 }, { 0.95, 182, 118, 1, 183, 126 }, { 1.1, 181, 121, 0.95, 182, 127 }, { 12.8, 181, 121, 0.92, 182, 127 },
			{ 13.6, 172, 121, 0.92, 174, 129 }, { 19, 172, 121, 0.92, 174, 129 }
		}
	},
	{
		Id = "7arm", Owner = "Britain", Radius = 3, Entry = { 218, 87 }, Feed = { 2, 13, 0.5 },
		Units = { ["brit.grant"] = 6, ["brit.crusader"] = 4, ["brit.stuart"] = 6, ["brit.25pdr"] = 2, ["brit.6pdr"] = 2 },
		Keys =
		{
			{ 0.5, 188, 122, 1, 188, 129 }, { 0.95, 188, 122, 1, 188, 129 }, { 1.1, 182, 123, 1, 182, 128 }, { 1.4, 182, 123, 0.8, 182, 128 },
			{ 2.3, 182, 123, 0.7, 182, 128 }, { 2.6, 186, 122, 0.75, 187, 129 }, { 8, 186, 122, 0.8, 187, 129 }, { 9.5, 184, 94, 0.8, 185, 98 },
			{ 11.5, 164, 69, 0.8, 167, 76 }, { 12.3, 124, 74, 0.8, 124, 84 }, { 12.5, 121, 71, 0.78, 121, 84 }, { 13.3, 73, 21, 0.75, 76, 24 },
			{ 13.9, 27, 19, 0.72, 28, 23 }, { 14.3, 12, 21, 0.7, 13, 25 }, { 19, 12, 21, 0.7, 13, 25 }
		}
	},
	{
		Id = "ffr", Owner = "Britain", Radius = 2, Entry = { 218, 87 },
		Units = { ["ffr.rifle"] = 6 },
		Keys =
		{
			{ 0.5, 185, 133, 1, 186, 139 }, { 0.92, 185, 133, 1, 186, 139 }, { 1.05, 180, 138, 0.9, 181, 141 }, { 1.5, 180, 139, 0.75, 181, 141 },
			{ 12, 180, 139, 0.75, 181, 141 }, { 12.5, 174, 136, 0.75, 179, 139 }, { 19, 174, 136, 0.75, 179, 139 }
		}
	},
	{
		Id = "164", Owner = "Germany", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ger.rifle"] = 8, ["ger.pak"] = 2, ["ger.gun"] = 2 },
		Keys =
		{
			{ 0.5, 146, 34, 1, 145, 55 }, { 2.9, 146, 34, 0.95, 145, 55 }, { 3, 145, 34, 0.85, 143, 47 }, { 5.9, 145, 34, 0.8, 143, 47 },
			{ 6.2, 145, 34, 0.75, 142, 42 }, { 7.95, 145, 34, 0.72, 142, 42 }, { 8.2, 148, 34, 0.65, 143, 38 }, { 10.9, 148, 34, 0.6, 143, 38 },
			{ 11.1, 132, 30, 0.5, 129, 35 }, { 12.73, 132, 30, 0.5, 129, 35 }, { 13.2, 108, 25, 0.4, 108, 28 }, { 13.8, 73, 19, 0.35, 73, 21 },
			{ 14.4, 21, 14, 0.3, 21, 17 }, { 14.9, 3, 11, 0.25, 3, 13 }, { 15.3, 3, 11, 0 }
		}
	},
	{
		Id = "trento", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ita.rifle"] = 8, ["ita.at"] = 2, ["ita.gun"] = 2 },
		Keys =
		{
			{ 0.5, 142, 60, 1, 155, 87 }, { 0.92, 142, 60, 1, 155, 87 }, { 1.33, 139, 60, 0.75, 151, 88 }, { 3.2, 138, 60, 0.65, 149, 88 },
			{ 5.9, 138, 60, 0.6, 149, 88 }, { 10.05, 138, 60, 0.55, 149, 88 }, { 10.3, 132, 68, 0.45, 149, 88 }, { 12.3, 132, 68, 0.35, 149, 88 },
			{ 12.8, 132, 74, 0.3, 147, 89 }, { 13.6, 132, 74, 0, 147, 89 }
		}
	},
	{
		Id = "bologna", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ita.rifle"] = 8, ["ita.at"] = 2, ["ita.gun"] = 2 },
		Keys =
		{
			{ 0.5, 159, 91, 1, 154, 102 }, { 11, 159, 91, 0.9, 154, 102 }, { 12.8, 159, 91, 0.9, 154, 102 }, { 13.5, 144, 93, 0.6, 141, 102 },
			{ 14.5, 141, 93, 0, 137, 102 }
		}
	},
	{
		Id = "15pz", Owner = "Germany", Radius = 3, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ger.pz3"] = 5, ["ger.pz3l"] = 4, ["ger.pz4"] = 2, ["ger.rifle"] = 2, ["ger.88"] = 2, ["ger.pak"] = 1 },
		Keys =
		{
			{ 0.5, 129, 46, 1, 131, 76 }, { 1.6, 129, 46, 1, 131, 76 }, { 1.75, 136, 62, 0.8, 137, 72 }, { 2, 133, 61, 0.45, 133, 72 },
			{ 4.5, 133, 61, 0.45, 133, 72 }, { 4.67, 134, 64, 0.42, 134, 73 }, { 5.3, 132, 61, 0.4, 132, 74 }, { 9.5, 132, 61, 0.45, 132, 74 },
			{ 10.3, 129, 51, 0.45, 129, 66 }, { 10.46, 131, 51, 0.4, 131, 62 }, { 10.8, 127, 51, 0.15, 127, 68 }, { 12.3, 124, 48, 0.12, 124, 61 },
			{ 12.73, 124, 48, 0.12, 124, 61 }, { 13.3, 87, 29, 0.12, 88, 33 }, { 14, 21, 28, 0.1, 23, 31 }, { 14.6, 3, 25, 0.1, 3, 28 }, { 15, 3, 25, 0 }
		}
	},
	{
		Id = "littorio", Owner = "Italy", Radius = 3, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ita.m13"] = 8, ["ita.semovente"] = 1, ["ita.rifle"] = 2, ["ita.gun"] = 1 },
		Keys =
		{
			{ 0.5, 124, 51, 1, 125, 83 }, { 1.6, 124, 51, 1, 125, 83 }, { 1.75, 134, 68, 0.85, 135, 77 }, { 2, 131, 68, 0.75, 131, 79 },
			{ 5.1, 131, 68, 0.72, 131, 79 }, { 5.25, 136, 63, 0.7, 136, 70 }, { 5.6, 132, 64, 0.66, 132, 78 }, { 10.3, 132, 64, 0.6, 132, 78 },
			{ 10.46, 130, 59, 0.55, 130, 69 }, { 10.8, 126, 61, 0.5, 126, 74 }, { 12.3, 126, 61, 0.4, 126, 74 }, { 12.75, 123, 61, 0.15, 123, 74 },
			{ 13.3, 89, 35, 0.1, 91, 41 }, { 14.2, 73, 33, 0 }
		}
	},
	{
		Id = "90", Owner = "Germany", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ger.rifle"] = 5, ["ger.pak"] = 2, ["ger.gun"] = 2, ["ger.88"] = 1 },
		Keys =
		{
			{ 0.5, 117, 27, 1, 122, 30 }, { 3.9, 117, 27, 1, 122, 30 }, { 4.5, 140, 44, 0.9, 141, 52 }, { 5, 139, 43, 0.85, 139, 52 },
			{ 7.9, 139, 43, 0.82, 139, 52 }, { 8.2, 141, 34, 0.8, 140, 45 }, { 10.3, 137, 35, 0.7, 134, 49 }, { 11.1, 129, 31, 0.6, 128, 44 },
			{ 12.73, 129, 31, 0.6, 128, 44 }, { 13.2, 107, 25, 0.5, 107, 29 }, { 13.8, 55, 18, 0.45, 55, 21 }, { 14.4, 20, 13, 0.4, 20, 19 },
			{ 15, 3, 10, 0.35, 3, 14 }, { 15.4, 3, 10, 0 }
		}
	},
	{
		Id = "trieste", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ita.rifle"] = 4, ["ita.m13"] = 2, ["ita.gun"] = 1 },
		Keys =
		{
			{ 0.5, 103, 25, 1, 109, 28 }, { 8.5, 103, 25, 1, 109, 28 }, { 9.5, 125, 39, 0.9, 125, 52 }, { 10.46, 125, 39, 0.7, 125, 52 },
			{ 10.8, 124, 44, 0.5, 124, 58 }, { 12.73, 124, 44, 0.3, 124, 58 }, { 13.3, 88, 25, 0.2, 89, 28 }, { 14.4, 60, 21, 0 }
		}
	},
	{
		Id = "flak", Owner = "Germany", Radius = 2, Entry = { 3, 12 }, Leaves = 12.7,
		Units = { ["ger.88"] = 2, ["ger.gun"] = 2, ["ger.pak"] = 1 },
		Keys =
		{
			{ 0.5, 128, 38, 1, 128, 61 }, { 10.27, 128, 38, 1, 128, 61 }, { 10.45, 128, 38, 0.35, 128, 61 }, { 12.73, 126, 38, 0.3, 126, 58 },
			{ 13.3, 108, 26, 0.2, 108, 28 }, { 14.4, 60, 20, 0 }
		}
	},
	{
		Id = "brescia", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 11,
		Units = { ["ita.rifle"] = 9, ["ita.at"] = 2, ["ita.gun"] = 2 },
		Keys =
		{
			{ 0.5, 153, 105, 1, 166, 117 }, { 10.95, 153, 105, 0.95, 166, 117 }, { 12, 137, 106, 0.9, 144, 117 }, { 13.5, 121, 105, 0.6, 124, 115 },
			{ 15, 119, 105, 0, 121, 115 }
		}
	},
	{
		Id = "ramcke", Owner = "Germany", Radius = 2, Entry = { 3, 12 }, Leaves = 11,
		Units = { ["ger.para"] = 4, ["ger.pak"] = 1 },
		Keys =
		{
			{ 0.5, 167, 117, 1, 172, 120 }, { 10.95, 167, 117, 0.95, 172, 120 }, { 12, 144, 117, 0.9, 147, 119 }, { 13.5, 100, 107, 0.8, 101, 110 },
			{ 15, 47, 74, 0.7, 48, 81 }, { 16.5, 4, 41, 0.6, 4, 48 }, { 17, 4, 41, 0 }
		}
	},
	{
		Id = "folgore", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 11,
		Units = { ["ita.para"] = 8, ["ita.at"] = 2 },
		Keys =
		{
			{ 0.5, 174, 122, 1, 176, 138 }, { 2.5, 174, 122, 0.9, 176, 138 }, { 10.95, 174, 122, 0.9, 176, 138 }, { 12, 154, 122, 0.8, 154, 137 },
			{ 13, 134, 121, 0.6, 134, 134 }, { 14.4, 127, 121, 0, 127, 134 }
		}
	},
	{
		Id = "pavia", Owner = "Italy", Radius = 2, Entry = { 3, 12 }, Leaves = 11,
		Units = { ["ita.rifle"] = 9, ["ita.at"] = 1, ["ita.gun"] = 2 },
		Keys =
		{
			{ 0.5, 146, 126, 1, 147, 135 }, { 10.95, 146, 126, 1, 147, 135 }, { 12, 131, 125, 0.9, 131, 134 }, { 13.5, 120, 122, 0.6, 120, 131 },
			{ 15, 117, 122, 0, 117, 131 }
		}
	},
	{
		Id = "21pz", Owner = "Germany", Radius = 3, Entry = { 3, 12 }, Leaves = 14.3,
		Units = { ["ger.pz3"] = 4, ["ger.pz3l"] = 4, ["ger.pz4"] = 1, ["ger.88"] = 2, ["ger.rifle"] = 2 },
		Keys =
		{
			{ 0.5, 134, 113, 1, 139, 123 }, { 1, 134, 113, 1, 139, 123 }, { 1.3, 161, 121, 1, 162, 127 }, { 2.6, 141, 115, 0.9, 144, 123 },
			{ 3.3, 141, 115, 0.9, 144, 123 }, { 4.4, 125, 59, 0.85, 126, 74 }, { 4.5, 125, 59, 0.85, 126, 74 }, { 4.67, 133, 70, 0.7, 133, 80 },
			{ 5.3, 129, 68, 0.45, 129, 81 }, { 6.5, 129, 68, 0.45, 129, 81 }, { 8.3, 139, 35, 0.5, 137, 44 }, { 8.6, 139, 35, 0.5, 137, 44 },
			{ 8.9, 123, 38, 0.5, 123, 49 }, { 10.3, 123, 38, 0.5, 123, 49 }, { 10.46, 129, 43, 0.45, 130, 52 }, { 10.8, 125, 39, 0.15, 125, 49 },
			{ 12.73, 125, 39, 0.15, 125, 49 }, { 13.3, 87, 35, 0.14, 88, 42 }, { 14, 24, 24, 0.12, 25, 28 }, { 14.3, 9, 21, 0.05, 9, 24 }, { 14.6, 3, 19, 0 }
		}
	},
	{
		Id = "ariete", Owner = "Italy", Radius = 3, Entry = { 3, 12 },
		Units = { ["ita.m13"] = 10, ["ita.semovente"] = 2, ["ita.gun"] = 2 },
		Keys =
		{
			{ 0.5, 127, 115, 1, 132, 127 }, { 10.8, 127, 115, 1, 132, 127 }, { 11.6, 123, 91, 1, 123, 97 }, { 12.3, 121, 71, 0.9, 121, 85 },
			{ 12.65, 121, 71, 0.1, 121, 85 }, { 13.2, 113, 68, 0.05, 113, 74 }, { 13.6, 113, 68, 0 }
		}
	}
}

-- Who holds each landmark in history. "con" is fought over. Actor names are set in tools/historia/alamein-map.json.
Landmarks =
{
	{ Actor = "Alamein", Own = { { 0, "Britain" } } },
	{ Actor = "TelEisa", Own = { { 0, "Britain" } } },
	{ Actor = "Ruweisat", Own = { { 0, "Britain" } } },
	{ Actor = "AlamHalfa", Own = { { 0, "Britain" } } },
	{ Actor = "Miteirya", Own = { { 0, "Germany" }, { 0.95, "con" }, { 1.33, "Britain" } } },
	{ Actor = "Kidney", Own = { { 0, "Germany" }, { 1.2, "con" }, { 12.26, "Britain" } } },
	{ Actor = "Point29", Own = { { 0, "Germany" }, { 3, "Britain" }, { 3.6, "con" }, { 5.5, "Britain" } } },
	{ Actor = "Thompson", Own = { { 0, "Germany" }, { 11.3, "Britain" } } },
	{ Actor = "Aqqaqir", Own = { { 0, "Germany" }, { 10.3, "con" }, { 12.26, "Britain" } } },
	{ Actor = "Munassib", Own = { { 0, "Germany" }, { 0.95, "con" }, { 2.6, "Germany" }, { 12, "Britain" } } },
	{ Actor = "Himeimat", Own = { { 0, "Germany" }, { 12, "Britain" } } },
	{ Actor = "SidiAbdRahman", Own = { { 0, "Germany" }, { 13, "Britain" } } },
	{ Actor = "Daba", Own = { { 0, "Germany" }, { 13.3, "Britain" } } },
	{ Actor = "Galal", Own = { { 0, "Germany" }, { 13.5, "Britain" } } },
	{ Actor = "Fuka", Own = { { 0, "Germany" }, { 14.3, "Britain" } } }
}

-- Dated events shown in the panel: day and text key. The first four are what came before the battle.
Events =
{
	{ -71, "event-montgomery" }, { -54, "event-alam-halfa" }, { -30, "event-rommel-leaves" }, { -2, "event-bertram" }, { 0.6, "event-good-tanks" },
	{ 0.85, "event-diversion" }, { 0.9, "event-barrage" }, { 0.92, "event-advance" }, { 1.02, "event-south" }, { 1.08, "event-lanes" },
	{ 1.17, "event-jam" }, { 1.33, "event-miteirya" }, { 1.5, "event-stumme" }, { 1.6, "event-sorties" }, { 1.75, "event-kidney" },
	{ 1.92, "event-bombed" }, { 2, "event-switch-north" }, { 2.4, "event-south-ends" }, { 2.8, "event-rommel-back" }, { 3, "event-point-29" },
	{ 3.1, "event-oxalic" }, { 3.4, "event-21pz-north" }, { 3.5, "event-proserpina" }, { 3.62, "event-counter-fails" }, { 3.8, "event-pause" },
	{ 3.96, "event-snipe-advance" }, { 4.3, "event-snipe" }, { 4.5, "event-90-fails" }, { 5.25, "event-woodcock" }, { 5.5, "event-tank-count" },
	{ 5.9, "event-australians-2" }, { 6.3, "event-plan" }, { 7.95, "event-australians-3" }, { 8.4, "event-21pz-four" }, { 9, "event-tankers" },
	{ 9.3, "event-rommel-plans" }, { 9.83, "event-9arm-march" }, { 10.05, "event-supercharge" }, { 10.26, "event-charge" }, { 10.46, "event-aqqaqir" },
	{ 10.8, "event-thoma-report" }, { 10.95, "event-folgore-back" }, { 11.3, "event-thompson" }, { 11.56, "event-hitler" },
	{ 11.6, "event-sorties-3-nov" }, { 12.1, "event-indian" }, { 12.26, "event-argylls" }, { 12.29, "event-breakout" }, { 12.5, "event-thoma" },
	{ 12.65, "event-ariete" }, { 12.73, "event-retreat" }, { 13, "event-pursuit" }, { 14.2, "event-fuka" }, { 14.3, "event-21pz-caught" },
	{ 14.35, "event-folgore-ends" }, { 14.5, "event-rain" }, { 15, "event-stranded" }, { 15.9, "event-matruh" }, { 16, "event-torch" },
	{ 17.8, "event-sidi-barrani" }, { 18, "event-churchill" }, { 19, "event-halfaya" }
}

-- Where Watch stops, with a card: day, text key and the place the card is about (x, y).
-- In order: the front at the barrage, 15th Panzer, Snipe, the gun line on the Rahman track, the gap, the station
Moments =
{
	{ 0.92, "moment-guns", 160, 62 }, { 2.8, "moment-rommel", 133, 66 }, { 4.3, "moment-snipe", 137, 71 },
	{ 10.3, "moment-charge", 134, 56 }, { 12.3, "moment-breakthrough", 125, 60 }, { 19, "moment-end", 134, 54 }
}

-- What a paused battle has dots for: text key, and a place (x, y) or the units it is about
Details =
{
	{ "station", 186, 75 }, { "mines", 153, 69 }, { "miteirya", 160, 85 }, { "point29", 147, 51 }, { "snipe", 137, 73 },
	{ "aqqaqir", 128, 56 }, { "folgore", 174, 121 }, { "himeimat", 173, 137 }, { "depression", 110, 143 }, { "dummies", 192, 118 },
	{ "road", 105, 28 }, { "sherman", Units = "brit.sherman" }, { "88", Units = "ger.88" }, { "6pdr", Units = "brit.6pdr" },
	{ "panzer", Units = "ger.pz3,ger.pz3l,ger.pz4" }
}

-- Where the camera looks in Watch: day, x, y
CameraTrack =
{
	{ 0.5, 171, 68 }, { 0.62, 171, 68 }, { 0.72, 154, 115 }, { 0.8, 154, 115 }, { 0.88, 164, 64 }, { 1.3, 156, 66 }, { 1.36, 162, 85 },
	{ 1.42, 162, 85 }, { 1.5, 181, 125 }, { 1.56, 181, 125 }, { 1.64, 147, 66 }, { 1.95, 141, 68 }, { 2, 159, 85 }, { 2.2, 159, 85 }, { 2.4, 141, 68 },
	{ 2.8, 141, 68 }, { 2.95, 147, 51 }, { 3.7, 146, 49 }, { 3.9, 137, 105 }, { 4.1, 132, 89 }, { 4.3, 136, 70 }, { 4.9, 136, 70 }, { 5.2, 136, 65 },
	{ 5.8, 136, 68 }, { 5.95, 149, 44 }, { 7.9, 149, 42 }, { 8.2, 146, 39 }, { 8.8, 142, 39 }, { 9.2, 131, 48 }, { 9.7, 181, 68 }, { 9.86, 181, 68 },
	{ 10, 147, 56 }, { 10.05, 144, 57 }, { 10.2, 137, 56 }, { 10.3, 131, 55 }, { 10.9, 129, 57 }, { 11, 161, 125 }, { 11.15, 161, 125 },
	{ 11.3, 149, 43 }, { 11.45, 149, 43 }, { 11.6, 129, 48 }, { 11.8, 131, 68 }, { 12.12, 129, 76 }, { 12.26, 128, 58 }, { 12.4, 122, 71 },
	{ 12.7, 121, 78 }, { 12.95, 117, 48 }, { 13.2, 108, 28 }, { 13.5, 88, 23 }, { 13.8, 56, 22 }, { 14.1, 31, 21 }, { 14.4, 21, 17 }, { 15.4, 16, 19 },
	{ 16.2, 21, 17 }, { 17.5, 89, 24 }, { 19, 134, 54 }
}

-- Air raids in Watch and Play: day, target cell and, when it is not Britain's, whose.
-- The one German raid is the bombing of 8th Armoured Brigade on its start line at 22:00 on 24 October.
Raids =
{
	{ 1.4, 129, 61 }, { 1.92, 165, 85, "Germany" }, { 3.6, 141, 49 }, { 5.5, 131, 66 }, { 9.98, 132, 55 }, { 11.5, 127, 38 }, { 13.15, 100, 23 }
}

-- The unit kinds that need fuel and bog down in mud
Vehicles = { }
for _, kind in ipairs({ "brit.sherman", "brit.grant", "brit.crusader", "brit.stuart", "brit.valentine", "brit.churchill", "brit.25pdr", "brit.priest",
	"ger.pz3", "ger.pz3l", "ger.pz4", "ger.88", "ger.gun", "ita.m13", "ita.semovente", "ita.gun" }) do
	Vehicles[kind] = true
end

Find = function(name)
	for _, l in ipairs(Landmarks) do
		if l.Actor == name then
			return l
		end
	end
end

Clamp = function(value)
	return math.max(0, math.min(1, value))
end

Weather = function()
	-- Night: nearly every attack of this battle began in the dark. About an hour and a half of twilight
	-- either side; hours of dusk and dawn are those of late October at this latitude, to the half hour.
	local hour = (Day % 1) * 24
	local night = 0
	if hour >= 17 then
		night = Clamp((hour - 17) / 1.5)
	elseif hour <= 6.5 then
		night = Clamp((6.5 - hour) / 1.5)
	end

	-- The moon was full on the first night (sourced). Its later phases are computed from the 29.5-day month:
	-- half on 1 November, new on 8 November. A moonlit night keeps more of its light.
	local moon = (1 + math.cos((Day - 1.2) / 29.53 * 2 * math.pi)) / 2
	night = night * (1 - 0.35 * moon)

	-- Dust over the barrage and the mine lanes on the first night and morning
	local dust = 0
	if Day > 0.9 and Day < 1.45 then
		dust = Clamp(math.min((Day - 0.9) / 0.03, (1.45 - Day) / 0.1))
	end

	local rain = 0
	if Day > RainFrom and Day < RainTo then
		-- A rainy night is not much darker than a dry one
		rain = Clamp(math.min((Day - RainFrom) / 0.1, (RainTo - Day) / 0.2)) * (1 - 0.6 * night)
	end

	Lighting.Red = 1 - 0.4 * night + 0.05 * dust - 0.2 * rain
	Lighting.Green = 1 - 0.36 * night - 0.02 * dust - 0.16 * rain
	Lighting.Blue = 1 - 0.16 * night - 0.14 * dust - 0.06 * rain
	Lighting.Ambient = 1 - 0.22 * night - 0.06 * dust - 0.12 * rain
end

-- The engine places every group afresh on a jump: remember when, so that those units count as dug in
local jumpTo = JumpTo
JumpTo = function(day)
	LastJump = Ticked
	jumpTo(day)
end

-- Digging in, fuel and mud. All three are conditions on units (see rules.yaml and the shared battle rules).
Supply = function()
	local short = Mode == "play" and Day >= FuelShortFrom
	local raining = Day >= RainFrom and Day < RainTo
	local placed = Ticked - (LastJump or 0) <= 60

	for _, group in ipairs(Groups) do
		group.Tokens = group.Tokens or { }
		local axis = Sides[group.Owner] == "Germany"
		for _, a in ipairs(group.Actors) do
			if not a.IsDead and a.IsInWorld then
				local t = group.Tokens[a]
				local at = a.Location
				if t == nil then
					t = { X = at.X, Y = at.Y, Since = placed and Ticked - DigInTicks or Ticked }
					group.Tokens[a] = t
				elseif at.X ~= t.X or at.Y ~= t.Y then
					t.X, t.Y, t.Since = at.X, at.Y, Ticked
				end

				Toggle(a, t, "entrenched", Ticked - t.Since >= DigInTicks)
				if Vehicles[a.Type] then
					Toggle(a, t, "nofuel", short and axis)
					Toggle(a, t, "mud", raining and Map.TerrainType(at) ~= "Road")
				end
			end
		end
	end
end

-- Play against the Axis bot: the day of the plan it has reached (see HoldUntil)
PlanDay = function(group)
	if Mode ~= "play" or Sides[group.Owner] ~= "Germany" then
		return Day
	end
	if BrokenThrough == nil then
		return math.min(Day, HoldUntil)
	end
	return math.max(HoldUntil, BreakOutDay + Day - BrokenThrough)
end

-- Play against a bot: a drive on the place it guards brings its reserves there (see Alarms).
-- When the place is safe again the reserves go back to the plan.
Defend = function(alarm)
	if not Owners[alarm.Side].IsBot or (alarm.Side == "Germany" and BrokenThrough ~= nil) then
		return
	end

	local place = Find(alarm.Place).Ref
	local threat = false
	for _, a in ipairs(Map.ActorsInCircle(place.CenterPosition, WDist.FromCells(alarm.Range))) do
		-- Troops on the ground are a threat; an aircraft flying over is not
		local side = Sides[a.Owner.InternalName]
		if side ~= nil and side ~= alarm.Side and a.HasProperty("Move") and not a.HasProperty("ReturnToBase") and not a.IsDead then
			threat = true
			break
		end
	end

	if threat and not alarm.On then
		Report(string.lower(alarm.Place) .. " in danger")
	end
	alarm.On = threat

	for _, group in ipairs(Groups) do
		if alarm.Reserves[group.Id] then
			group.Recalled = threat
			if threat then
				for _, a in ipairs(Alive(group)) do
					if a.IsIdle then
						a.AttackMove(place.Location + CVec.New(alarm.Offset[1], alarm.Offset[2]), 3)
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

	for _, alarm in ipairs(Alarms) do
		Defend(alarm)
	end

	if BrokenThrough == nil and Find("Aqqaqir").Holder == "Britain" then
		BrokenThrough = Day
		Report("british break through")
	end

	-- Holding El Alamein station is the road to Alexandria: what Rommel had come for in July
	if Find("Alamein").Holder == "Germany" then
		AlameinHeldSince = AlameinHeldSince or Day
	else
		AlameinHeldSince = nil
	end

	local britishWin, germanWin = false, false
	if Find("Daba").Holder == "Britain" and Find("Fuka").Holder == "Britain" then
		britishWin = true -- the supply point and the line Rommel meant to stop on are both gone
	elseif AlameinHeldSince ~= nil and Day - AlameinHeldSince >= AlameinHoldDays then
		germanWin = true
	elseif Day >= LastDay + 0.45 then
		germanWin = true -- 11 November is over and the Panzerarmee still stands in Egypt
	end

	if not britishWin and not germanWin then
		return
	end

	Decided = true
	Historia.Quiz(12)
	Report(britishWin and "britain wins" or "germany wins")
	local humanWins = (Human == Britain and britishWin) or (Human == Germany and germanWin)
	Historia.Set("caption", UserInterface.GetFluentMessage(humanWins and "ending-won" or "ending-lost") .. "\n\n" .. UserInterface.GetFluentMessage("ending-history"))
	if humanWins then
		Human.MarkCompletedObjective(Objective)
	else
		Human.MarkFailedObjective(Objective)
	end
end
