--[[
   Battle of Stalingrad, 17 July 1942 to 2 February 1943.

   The battle's data and its own rules; the engine is mods/ra/scripts/historia-battle.lua.
   Everything is a function of the calendar. Day 0 is 17 July 1942, day 200 is 2 February 1943.
   Each army group has keyframes: where it stands and how strong it is on a given day.
   Watch: the script moves both sides along their keyframes, feeds in reinforcements and
   wears units down so that every chapter ends the way it did in history.
   Play: the player's side is theirs to command. Units arrive on their real dates and the
   other side follows the historical plan, but nothing is forced: the result is the player's.

   Facts and dates: reports/Stalingrad battle game accuracy.md
   Positions are cells of tools/historia/stalingrad-layout.json (x east, y south).
]]

Chapters =
{
	{ From = 0, To = 37, Ticks = 2250 },    -- 17 Jul - 22 Aug: advance to the Volga
	{ From = 37, To = 58, Ticks = 1500 },   -- 23 Aug - 12 Sep: Germans at the Volga
	{ From = 58, To = 125, Ticks = 4500 },  -- 13 Sep - 18 Nov: fight for every house
	{ From = 125, To = 130, Ticks = 3000 }, -- 19 - 23 Nov: Operation Uranus
	{ From = 130, To = 200, Ticks = 3750 }  -- 24 Nov - 2 Feb: encirclement and surrender
}

LastDay = 200

-- Day 0
Start = { 17, 7, 1942 }

-- Which side each player fights for; the first side named is the one that held the ground at the start
Sides = { USSR = "USSR", Germany = "Germany", Romania = "Germany" }
SideNames = { "USSR", "Germany" }

-- The players a person can take, and where their camera starts
Humans = { "USSR", "Germany" }
StartCamera = { USSR = { 34, 72 }, Germany = { 22, 70 } }

-- Behind the menu: the days that loop and the line the camera drifts along
ShellLoop = { From = 62, To = 112, Camera = { 132, 60, 118, 82 } }

RaidOwner = "Germany"

Setup = function()
	USSR = Owners.USSR
	Germany = Owners.Germany
	Romania = Owners.Romania
end

-- Days Germany must hold the whole river bank to win before the counter-offensive
BankHoldDays = 7

-- Every group's unit numbers below are multiplied by this. 1.8 puts about 380 units on the map on 19 November.
ArmyScale = 1.8
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Keyframe: { day, x, y, strength [, x2, y2] }. With x2, y2 the group stands in a line from x, y to x2, y2.
-- Entry: where reinforcements come from. Radius: how far units spread around their place.
-- Entrenched: the day from which its units are dug in. Feed: { from day, to day, days per unit } of steady
-- replacements in Play.
Groups =
{
	-- Axis
	{
		Id = "6a", Owner = "Germany", Radius = 4, Entry = { 2, 72 },
		Units = { ["ger.rifle"] = 24, ["ger.pioneer"] = 3, ["ger.gun"] = 3 },
		Keys =
		{ { 0, 8, 62, 1, 8, 80 }, { 20, 40, 60, 1, 40, 76 }, { 33, 62, 58, 1, 84, 56 }, { 40, 96, 72, 1, 96, 86 }, { 50, 110, 58, 1, 104, 86 }, { 58, 127, 58, 1, 110, 86 }, { 90, 129, 54, 1, 111, 86 }, { 125, 129, 54, 0.9, 111, 86 }, { 130, 127, 56, 0.9, 110, 86 }, { 177, 125, 60, 0.6, 110, 86 }, { 193, 122, 64, 0.3, 111, 84 }, { 199, 117, 72, 0.12, 112, 82 }, { 200, 114, 80, 0 } }
	},
	{
		Id = "14pz", Owner = "Germany", Radius = 3, Entry = { 2, 60 },
		Units = { ["ger.panzer"] = 4, ["ger.halftrack"] = 3, ["ger.flak"] = 1 },
		Keys =
		{ { 0, 4, 56, 1 }, { 23, 80, 54, 1 }, { 37, 132, 40, 1 }, { 125, 132, 40, 1 }, { 130, 88, 76, 1, 88, 90 }, { 177, 90, 76, 0.6, 90, 88 }, { 190, 102, 74, 0.25 }, { 199, 112, 76, 0.1 }, { 200, 114, 78, 0 } }
	},
	{
		Id = "north", Owner = "Germany", Radius = 2, Entry = { 80, 62 },
		Units = { ["ger.rifle"] = 11, ["ger.gun"] = 3 },
		Keys =
		{
			{ 38, 100, 52, 0, 126, 46 }, { 41, 100, 50, 1, 128, 44 }, { 177, 100, 52, 0.7, 128, 46 }, { 190, 104, 62, 0.3, 124, 56 },
			{ 199, 126, 58, 0.12, 134, 56 }, { 200.4, 134, 56, 0 }
		}
	},
	{
		Id = "4pz", Owner = "Germany", Radius = 4, Entry = { 62, 174 },
		Units = { ["ger.rifle"] = 8, ["ger.panzer"] = 5, ["ger.pz38"] = 1, ["ger.gun"] = 2 },
		Keys =
		{ { 13, 62, 173, 0 }, { 15, 62, 170, 1 }, { 30, 92, 138, 1 }, { 40, 98, 118, 1 }, { 48, 100, 104, 1 }, { 58, 96, 100, 1, 103, 90 }, { 130, 96, 98, 1, 103, 90 }, { 177, 96, 96, 0.6, 103, 90 }, { 193, 104, 88, 0.25 }, { 199, 110, 84, 0.1 }, { 200, 112, 82, 0 } }
	},
	{
		Id = "r3", Owner = "Romania", Radius = 2, Entry = { 2, 40 },
		Units = { ["rom.rifle"] = 13, ["rom.r2"] = 1 },
		Keys = { { 84, 6, 34, 0, 64, 42 }, { 87, 6, 32, 1, 64, 42 }, { 125.4, 6, 32, 1, 64, 42 }, { 127.5, 10, 46, 0.15, 56, 52 }, { 129, 20, 60, 0 } }
	},
	{
		Id = "48pz", Owner = "Germany", Radius = 3, Entry = { 2, 56 },
		Units = { ["ger.pz38"] = 2, ["rom.r2"] = 3 },
		Keys = { { 100, 2, 56, 0 }, { 103, 28, 54, 1 }, { 125.5, 28, 54, 1 }, { 126.5, 30, 44, 0.8 }, { 128, 22, 70, 0.4 }, { 130, 18, 92, 0.4 }, { 200, 18, 94, 0.4 } }
	},
	{
		Id = "r4", Owner = "Romania", Radius = 2, Entry = { 96, 174 },
		Units = { ["rom.rifle"] = 8 },
		Keys = { { 104, 110, 142, 0, 116, 170 }, { 107, 110, 140, 1, 116, 170 }, { 126.3, 110, 140, 1, 116, 170 }, { 128, 104, 140, 0.12, 106, 168 }, { 129.5, 96, 150, 0 } }
	},
	{
		Id = "lvii", Owner = "Germany", Radius = 4, Entry = { 40, 174 },
		Units = { ["ger.panzer"] = 7, ["ger.halftrack"] = 2, ["ger.gun"] = 1 },
		Keys = { { 146, 40, 173, 0 }, { 148, 40, 170, 1 }, { 151, 50, 150, 1 }, { 155, 64, 130, 0.9 }, { 159, 64, 130, 0.7 }, { 168, 46, 164, 0.4 }, { 172, 40, 173, 0 } }
	},
	{
		Id = "chir", Owner = "Germany", Radius = 3, Entry = { 2, 96 },
		Units = { ["ger.rifle"] = 4, ["ger.panzer"] = 2 },
		Keys = { { 130, 2, 96, 0 }, { 133, 16, 94, 1, 22, 100 }, { 200, 16, 94, 1, 22, 100 } }
	},

	-- USSR
	{
		Id = "62", Owner = "USSR", Radius = 2, Entry = { 120, 80 }, Entrenched = 50, Feed = { 50, 125, 2.5 },
		Units = { ["sov.rifle"] = 11, ["sov.storm"] = 2, ["sov.t34"] = 2, ["sov.gun"] = 1 },
		Keys =
		{ { 0, 30, 64, 1, 30, 80 }, { 22, 52, 62, 1, 52, 76 }, { 33, 78, 78, 0.9, 78, 92 }, { 40, 104, 66, 0.8, 104, 86 }, { 50, 130, 56, 0.8, 113, 86 }, { 58, 133, 57, 0.75, 117, 83 }, { 90, 131, 62, 0.55, 118, 83 }, { 125, 130, 63, 0.5, 118, 83 }, { 177, 131, 60, 0.8, 117, 83 }, { 193, 127, 62, 1, 115, 82 }, { 200, 121, 68, 1, 113, 82 } }
	},
	{
		Id = "64", Owner = "USSR", Radius = 3, Entry = { 112, 118 }, Entrenched = 48,
		Units = { ["sov.rifle"] = 11, ["sov.t34"] = 2, ["sov.gun"] = 1 },
		Keys =
		{ { 0, 56, 106, 1, 62, 118 }, { 20, 76, 108, 1, 80, 118 }, { 35, 94, 108, 0.9, 98, 120 }, { 48, 96, 108, 0.8, 104, 116 }, { 58, 95, 107, 0.8, 104, 111 }, { 177, 95, 105, 1, 104, 108 }, { 193, 98, 98, 1, 104, 96 }, { 200, 104, 92, 1 } }
	},
	{
		Id = "art", Owner = "USSR", Radius = 1, Entry = { 158, 76 },
		Units = { ["sov.gun"] = 5, ["sov.katyusha"] = 3 },
		Keys = { { 0, 156, 56, 0.5, 137, 90 }, { 37, 156, 56, 1, 137, 90 }, { 200, 156, 56, 1, 137, 90 } }
	},
	{
		Id = "13g", Owner = "USSR", Radius = 2, Entry = { 120, 80 }, Entrenched = 58,
		Units = { ["sov.guards"] = 4 },
		Keys = { { 59, 120, 80, 0 }, { 60, 119, 78, 1, 117, 81 }, { 125, 119, 78, 0.5, 117, 81 }, { 200, 117, 79, 0.75 } }
	},
	{
		Id = "don", Owner = "USSR", Radius = 3, Entry = { 112, 4 },
		Units = { ["sov.rifle"] = 20, ["sov.t34"] = 5, ["sov.gun"] = 3 },
		Keys =
		{
			{ 0, 96, 22, 0.3, 124, 20 }, { 38, 98, 34, 0.6, 128, 30 }, { 45, 98, 41, 1, 128, 35 }, { 130, 98, 42, 1, 128, 36 },
			{ 177, 98, 44, 1, 128, 38 }, { 190, 104, 54, 1, 126, 48 }, { 200, 110, 62, 1, 128, 54 }
		}
	},
	{
		Id = "5ta", Owner = "USSR", Radius = 4, Entry = { 10, 4 },
		Units = { ["sov.rifle"] = 9, ["sov.t34"] = 10, ["sov.kv1"] = 1, ["sov.cavalry"] = 3, ["sov.katyusha"] = 3 },
		Keys =
		{ { 118, 8, 10, 0 }, { 122, 10, 14, 1, 24, 24 }, { 125, 10, 14, 1, 24, 24 }, { 126, 20, 34, 1 }, { 127.4, 40, 60, 1 }, { 128.4, 61, 74, 1 }, { 129.4, 62, 91, 1 }, { 136, 56, 92, 1, 66, 96 }, { 200, 56, 92, 1, 66, 96 } }
	},
	{
		Id = "21", Owner = "USSR", Radius = 3, Entry = { 44, 22 },
		Units = { ["sov.rifle"] = 11, ["sov.t34"] = 4, ["sov.gun"] = 1 },
		Keys =
		{ { 118, 45, 27, 0 }, { 122, 38, 31, 1, 48, 28 }, { 125, 38, 31, 1, 48, 28 }, { 127, 54, 46, 1 }, { 129, 76, 58, 1 }, { 132, 86, 74, 1, 86, 90 }, { 177, 88, 72, 1, 88, 88 }, { 190, 98, 68, 1, 98, 84 }, { 200, 106, 68, 1, 106, 84 } }
	},
	{
		Id = "51", Owner = "USSR", Radius = 3, Entry = { 150, 158 },
		Units = { ["sov.rifle"] = 11, ["sov.t34"] = 5, ["sov.t70"] = 5, ["sov.cavalry"] = 3 },
		Keys =
		{ { 118, 146, 156, 0 }, { 122, 130, 138, 1, 132, 166 }, { 126, 130, 138, 1, 132, 166 }, { 127.5, 106, 126, 1 }, { 129, 78, 94, 1 }, { 130, 73, 90, 1 }, { 148, 64, 113, 1, 92, 113 }, { 155, 58, 114, 0.8, 88, 114 }, { 160, 58, 114, 1, 88, 114 }, { 172, 44, 150, 1, 70, 150 }, { 200, 34, 160, 1, 60, 160 } }
	},
	{
		Id = "2g", Owner = "USSR", Radius = 3, Entry = { 104, 116 },
		Units = { ["sov.guards"] = 6, ["sov.t34"] = 4 },
		Keys = { { 150, 104, 116, 0 }, { 152, 98, 116, 1 }, { 157, 72, 120, 1 }, { 163, 62, 134, 1 }, { 172, 46, 160, 1 }, { 200, 40, 168, 1 } }
	}
}

-- Who holds each landmark in history. "con" is contested. Actor names are set in tools/historia/build_map.py.
Landmarks =
{
	{ Actor = "Rynok", Bank = true, Own = { { 0, "USSR" } } },
	{ Actor = "TractorFactory", Bank = true, Own = { { 0, "USSR" }, { 90, "Germany" }, { 200, "USSR" } } },
	{ Actor = "Barrikady", Bank = true, Own = { { 0, "USSR" }, { 92, "Germany" }, { 199.6, "USSR" } } },
	{ Actor = "RedOctober", Bank = true, Own = { { 0, "USSR" }, { 98, "con" }, { 199.3, "USSR" } } },
	{ Actor = "MamayevKurgan", Bank = true, Own = { { 0, "USSR" }, { 58, "con" }, { 193, "USSR" } } },
	{ Actor = "PavlovsHouse", Own = { { 0, "USSR" } } },
	{ Actor = "CityCentre", Bank = true, Own = { { 0, "USSR" }, { 71, "Germany" }, { 198, "USSR" } } },
	{ Actor = "GrainElevator", Own = { { 0, "USSR" }, { 67, "Germany" }, { 197, "USSR" } } },
	{ Actor = "Beketovka", Own = { { 0, "USSR" } } },
	{ Actor = "Pitomnik", Airfield = true, Own = { { 0, "USSR" }, { 38, "Germany" }, { 183, "USSR" } } },
	{ Actor = "Gumrak", Airfield = true, Own = { { 0, "USSR" }, { 38, "Germany" }, { 189, "USSR" } } },
	{ Actor = "Kalach", Ring = true, Own = { { 0, "USSR" }, { 30, "Germany" }, { 128, "USSR" } } },
	{ Actor = "Sovetsky", Ring = true, Own = { { 0, "USSR" }, { 32, "Germany" }, { 129, "USSR" } } }
}

-- Dated events shown in the panel: day and text key
Events =
{
	{ 0, "event-chir" }, { 11, "event-order-227" }, { 37, "event-volga-reached" }, { 48, "event-armies-join" }, { 57, "event-chuikov" },
	{ 60, "event-13th-guards" }, { 67, "event-elevator" }, { 90, "event-tractor-factory" }, { 117, "event-hubertus" }, { 120, "event-ice" },
	{ 125, "event-uranus-north" }, { 126, "event-uranus-south" }, { 128, "event-kalach-bridge" }, { 129, "event-sovetsky" },
	{ 148, "event-winter-storm" }, { 155, "event-myshkova" }, { 160, "event-tatsinskaya" }, { 177, "event-koltso" }, { 183, "event-pitomnik" },
	{ 193, "event-pocket-split" }, { 198, "event-paulus" }, { 200, "event-surrender" }
}

-- Where Watch stops, with a card: day, text key and the place the card is about (x, y)
Moments =
{
	{ 37.4, "moment-volga", 138, 50 },
	{ 60, "moment-guards", 122, 76 },
	{ 90.2, "moment-factory", 133, 56 },
	{ 125.1, "moment-uranus", 26, 24 },
	{ 129.6, "moment-ring", 73, 89 },
	{ 156, "moment-relief", 60, 121 },
	{ 198.5, "moment-paulus", 117, 81 }
}

-- What a paused battle has dots for: text key, and a place (x, y) or the units it is about
Details =
{
	{ "mamayev", 123, 71 },
	{ "pavlov", 122, 78 },
	{ "elevator", 111, 86 },
	{ "tractor", 133, 55 },
	{ "crossing", 141, 80 },
	{ "gunners", 140, 47 },
	{ "airfield", 96, 79 },
	{ "kalach", 61, 91 },
	{ "sovetsky", 74, 89 },
	{ "t34", Units = "sov.t34" },
	{ "katyusha", Units = "sov.katyusha" },
	{ "romanians", Units = "rom.rifle" }
}

-- Where the camera looks in Watch: day, x, y
CameraTrack =
{
	{ 0, 26, 74 }, { 20, 48, 76 }, { 31, 76, 70 }, { 36, 120, 50 }, { 37.5, 134, 48 }, { 40, 124, 72 }, { 48, 108, 98 }, { 58, 126, 70 },
	{ 88, 126, 70 }, { 91, 134, 58 }, { 100, 124, 72 }, { 116, 124, 72 }, { 121, 26, 20 }, { 125.8, 26, 26 }, { 126.2, 124, 150 }, { 127, 118, 140 },
	{ 127.6, 44, 62 }, { 128.5, 60, 80 }, { 129.6, 66, 89 }, { 134, 104, 76 }, { 146, 104, 76 }, { 149, 46, 162 }, { 156, 66, 126 }, { 162, 66, 126 },
	{ 166, 104, 76 }, { 190, 112, 74 }, { 194, 123, 70 }, { 198, 118, 80 }, { 200, 118, 80 }
}

-- German air raids on the city in Watch and Play: day and target cell
Raids = { { 37.1, 125, 66 }, { 37.6, 117, 79 }, { 38.2, 131, 56 }, { 39, 112, 86 }, { 70, 120, 76 }, { 90.2, 132, 54 }, { 117, 128, 60 } }

-- The pocket once the ring is closed, as a box of cells
Pocket = { 80, 40, 142, 100 }

InPocket = function(cell)
	return cell.X >= Pocket[1] and cell.X <= Pocket[3] and cell.Y >= Pocket[2] and cell.Y <= Pocket[4]
end

RingClosed = function()
	if Watching then
		return Day >= 129
	end
	local held, total = Holds("USSR", "Ring")
	return held == total and Day >= 60
end

-- Cut off from supply, German units in the pocket slowly starve; airfields that still work slow that down.
Supply = function()
	local closed = RingClosed()
	local airfields = Holds("Germany", "Airfield")
	for _, group in ipairs(Groups) do
		if group.Owner == "Germany" then
			group.Tokens = group.Tokens or { }
			for _, a in ipairs(group.Actors) do
				if not a.IsDead and a.IsInWorld then
					local t = group.Tokens[a] or { }
					group.Tokens[a] = t
					local inside = closed and InPocket(a.Location)
					Toggle(a, t, "nofuel", inside)
					Toggle(a, t, "noammo", inside and Day >= 180)
					-- With no airfield left the army loses strength half as fast again: the airlift covered
					-- about a third of the bare minimum
					Toggle(a, t, "unsupplied", inside and Mode == "play")
					Toggle(a, t, "starving", inside and Mode == "play" and airfields == 0)
				end
			end
		end
	end
end

Weather = function()
	-- Frost from 7 November (day 113), snow from 19 November (day 125)
	local cold = math.max(0, math.min(1, (Day - 110) / 12))
	Lighting.Red = 1 - 0.10 * cold
	Lighting.Green = 1 - 0.04 * cold
	Lighting.Blue = 1 + 0.16 * cold
	Lighting.Ambient = 1 + 0.2 * cold
	Historia.Winter = Day >= 125
end

-- After the August raids the city is a ruin
Ruins = function()
	local ruined = Day >= 37.3
	if ruined == CityRuined then
		return
	end
	CityRuined = ruined
	for _, a in ipairs(Map.ActorsInBox(Map.CenterOfCell(C(100, 40)), Map.CenterOfCell(C(150, 118)))) do
		if a.Owner == Neutral and a.HasProperty("Health") and not a.HasProperty("Move") and a.MaxHealth > 1 then
			a.Health = ruined and math.floor(a.MaxHealth * 0.3) or a.MaxHealth
		end
	end
end

Judge = function()
	if Decided then
		return
	end

	local bank, bankTotal = Holds("Germany", "Bank")
	local sovietBank = Holds("USSR", "Bank")
	local closed = RingClosed()

	-- The moment the ring closes, the German units inside it are trapped. From then on the battle is about them.
	if closed and Trapped == nil then
		Trapped = { }
		for _, group in ipairs(Groups) do
			if group.Owner == "Germany" then
				for _, a in ipairs(Alive(group)) do
					if InPocket(a.Location) then
						Trapped[#Trapped + 1] = a
					end
				end
			end
		end
		Report("ring closed, " .. #Trapped .. " trapped")
	end

	local inside, escaped = 0, 0
	for _, a in ipairs(Trapped or { }) do
		if not a.IsDead and a.IsInWorld then
			if a.Location.X < Pocket[1] - 8 then
				escaped = escaped + 1
			else
				inside = inside + 1
			end
		end
	end

	local breakout = Trapped ~= nil and math.max(4, math.floor(#Trapped * 0.3))
	local germanWins, sovietWins = false, false
	-- The whole river bank must stay German for a week, after the Soviet reinforcements of mid-September
	-- have landed and before the counter-offensive: taking it in a rush is not enough, it has to be held
	-- against the replacements that keep crossing the Volga
	if Day >= 62 and Day < 125 and bank == bankTotal and sovietBank == 0 then
		BankHeldSince = BankHeldSince or Day
	else
		BankHeldSince = nil
	end

	if BankHeldSince ~= nil and Day - BankHeldSince >= BankHoldDays then
		germanWins = true
	elseif Trapped ~= nil and #Trapped >= 5 and escaped >= breakout then
		germanWins = true -- the army broke out
	elseif Trapped ~= nil and #Trapped >= 5 and inside == 0 then
		sovietWins = true -- the pocket is destroyed
	elseif Day >= LastDay then
		sovietWins = closed
		germanWins = not closed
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
