--[[
   Battle of Stalingrad, 17 July 1942 to 2 February 1943.

   Everything is a function of the calendar. Day 0 is 17 July 1942, day 200 is 2 February 1943.
   Each army group has keyframes: where it stands and how strong it is on a given day.
   Watch: the script moves both sides along their keyframes, feeds in reinforcements and
   wears units down so that every chapter ends the way it did in history.
   Play: the player's side is theirs to command. Units arrive on their real dates and the
   other side follows the historical plan, but nothing is forced: the result is the player's.

   Facts and dates: reports/Stalingrad battle game accuracy.md
   Positions are cells of tools/historia/stalingrad-layout.json (x east, y south).
]]

-- ---------------------------------------------------------------- calendar

Chapters =
{
	{ From = 0, To = 37, Ticks = 2250 },    -- 17 Jul - 22 Aug: advance to the Volga
	{ From = 37, To = 58, Ticks = 1500 },   -- 23 Aug - 12 Sep: Germans at the Volga
	{ From = 58, To = 125, Ticks = 4500 },  -- 13 Sep - 18 Nov: fight for every house
	{ From = 125, To = 130, Ticks = 3000 }, -- 19 - 23 Nov: Operation Uranus
	{ From = 130, To = 200, Ticks = 3750 }  -- 24 Nov - 2 Feb: encirclement and surrender
}

LastDay = 200

-- Days Germany must hold the whole river bank to win before the counter-offensive
BankHoldDays = 21

-- Every group's unit numbers below are multiplied by this. 1.8 puts about 380 units on the map on 19 November.
ArmyScale = 1.8
PlayStretch = 2.3 -- Play runs this many times slower than Watch

-- Days in each month from July 1942, to turn a day number into a date
Months = { { 7, 31, 1942 }, { 8, 31, 1942 }, { 9, 30, 1942 }, { 10, 31, 1942 }, { 11, 30, 1942 }, { 12, 31, 1942 }, { 1, 31, 1943 }, { 2, 28, 1943 } }

DateOf = function(day)
	local d = math.floor(day) + 17
	for _, m in ipairs(Months) do
		if d <= m[2] then
			return d, m[1], m[3]
		end
		d = d - m[2]
	end
	return 2, 2, 1943
end

DateText = function(day, short)
	local d, m, y = DateOf(day)
	local month = UserInterface.GetFluentMessage("month-" .. m)
	if short then
		return d .. " " .. month
	end
	return d .. " " .. month .. " " .. y
end

ChapterOf = function(day)
	for i, c in ipairs(Chapters) do
		if day < c.To then
			return i
		end
	end
	return #Chapters
end

-- ---------------------------------------------------------------- data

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

-- ---------------------------------------------------------------- helpers

C = function(x, y)
	return CPos.New(math.floor(x + 0.5) + 1, math.floor(y + 0.5) + 1)
end

Lerp = function(a, b, f)
	return a + (b - a) * f
end

Blocked = { Water = true, River = true, Rock = true, Tree = true, Wall = true }

-- The cell itself if units can stand there, else the nearest such cell on the way to the fallback
LandCell = function(x, y, fx, fy)
	for step = 0, 12 do
		local f = step / 12
		local cell = C(Lerp(x, fx, f), Lerp(y, fy, f))
		if not Blocked[Map.TerrainType(cell)] then
			return cell
		end
	end
	return C(fx, fy)
end

-- Where a group is on a day: line ends and strength, or nil before it exists
Sample = function(group, day)
	local keys = group.Keys
	if day < keys[1][1] then
		return nil
	end

	local a = keys[#keys]
	local b = a
	for i = 1, #keys - 1 do
		if day >= keys[i][1] and day < keys[i + 1][1] then
			a = keys[i]
			b = keys[i + 1]
			break
		end
	end

	local f = 0
	if b[1] > a[1] then
		f = (day - a[1]) / (b[1] - a[1])
	end

	local ax2, ay2 = a[5] or a[2], a[6] or a[3]
	local bx2, by2 = b[5] or b[2], b[6] or b[3]
	return
	{
		X = Lerp(a[2], b[2], f), Y = Lerp(a[3], b[3], f),
		X2 = Lerp(ax2, bx2, f), Y2 = Lerp(ay2, by2, f),
		Strength = Lerp(a[4], b[4], f)
	}
end

-- The place of unit number i (from 1) of a group
Slot = function(group, s, i)
	local f = (i - 0.5) / group.Count
	-- Spread along the line in an order that keeps a thinned-out group spread over its whole front
	f = (f * 0.618034 * group.Count) % 1
	local angle = i * 2.399963
	local r = group.Radius * math.sqrt(((i * 7) % group.Count + 0.5) / group.Count)
	local x = Lerp(s.X, s.X2, f) + math.cos(angle) * r
	local y = Lerp(s.Y, s.Y2, f) + math.sin(angle) * r
	return LandCell(x, y, (s.X + s.X2) / 2, (s.Y + s.Y2) / 2)
end

OwnerAt = function(landmark, day)
	local owner = landmark.Own[1][2]
	for _, o in ipairs(landmark.Own) do
		if day >= o[1] then
			owner = o[2]
		end
	end
	return owner
end

InPocket = function(cell)
	return cell.X >= Pocket[1] and cell.X <= Pocket[3] and cell.Y >= Pocket[2] and cell.Y <= Pocket[4]
end

-- ---------------------------------------------------------------- armies

Grant = function(actor, condition)
	if actor.AcceptsCondition(condition) then
		return actor.GrantCondition(condition)
	end
end

SpawnUnit = function(group, cell)
	local kind = group.Roster[group.Next % #group.Roster + 1]
	group.Next = group.Next + 1
	local actor = Actor.Create(kind, true, { Owner = group.Player, Location = cell })
	group.Actors[#group.Actors + 1] = actor

	if group.Player.IsBot or Watching then
		actor.Stance = "Defend"
	end
	if group.Player.IsBot and Mode == "play" and Difficulty == "easy" then
		Grant(actor, "weakened")
	end

	return actor
end

-- A unit made this tick joins the world at the end of the tick, so "in the world" is no test of being alive
Alive = function(group)
	local alive = { }
	for _, a in ipairs(group.Actors) do
		if not a.IsDead then
			alive[#alive + 1] = a
		end
	end
	group.Actors = alive
	return alive
end

-- Scripted: this group is moved by the script (always in Watch, the bot's side in Play)
Scripted = function(group)
	return Watching or group.Player.IsBot
end

SendToSlots = function(group, s, onlyIdle)
	for i, a in ipairs(group.Actors) do
		if not onlyIdle or a.IsIdle then
			local slot = Slot(group, s, i)
			local dx, dy = a.Location.X - slot.X, a.Location.Y - slot.Y
			if dx * dx + dy * dy > 9 then
				a.AttackMove(slot, 1)
			end
		end
	end
end

UpdateGroup = function(group, placeAtSlots)
	local s = Sample(group, Day)
	local alive = Alive(group)
	if s == nil then
		return
	end

	local want = math.floor(group.Count * s.Strength + 0.5)
	local scripted = Scripted(group)

	if Watching then
		-- Track history: bring losses back up, and wear a group down when history says it shrank
		if #alive < want then
			local add = math.min(want - #alive, placeAtSlots and 99 or 2)
			for _ = 1, add do
				local index = #group.Actors + 1
				local cell = placeAtSlots and Slot(group, s, index) or LandCell(group.Entry[1], group.Entry[2], s.X, s.Y)
				SpawnUnit(group, cell)
			end
		elseif #alive > want then
			local weakest = alive[1]
			for _, a in ipairs(alive) do
				if a.Health < weakest.Health then
					weakest = a
				end
			end
			weakest.Kill()
		end
	else
		-- Play: units arrive when history brought them, and are not replaced
		if want > group.Delivered then
			local arriving = want - group.Delivered
			for _ = 1, arriving do
				local index = #group.Actors + 1
				local cell = (placeAtSlots or group.Delivered == 0 and Day < 1) and Slot(group, s, index) or LandCell(group.Entry[1], group.Entry[2], s.X, s.Y)
				SpawnUnit(group, cell)
			end
			-- Say so once, when a group first appears; later top-ups come quietly
			if group.Delivered == 0 and Day >= 1 then
				Arrived(group)
			end
			group.Delivered = want
		end

		-- The 62nd Army was kept alive by men ferried across the Volga every night: one unit every few days,
		-- up to its strength in history, for as long as that lasted
		local feed = group.Feed
		if feed ~= nil and Day >= feed[1] and Day < feed[2] and #alive < want and Day - (group.Fed or -99) >= feed[3] then
			group.Fed = Day
			SpawnUnit(group, LandCell(group.Entry[1], group.Entry[2], s.X, s.Y))
		end
	end

	if not scripted then
		return
	end

	-- Units dug in on the river bank are hard to shift, as they were
	if group.Entrenched and Day >= group.Entrenched then
		for _, a in ipairs(group.Actors) do
			if not group.Dug[a] then
				group.Dug[a] = Grant(a, "entrenched") or true
			end
		end
	end

	-- Walk to today's place when it has moved, and bring back units that wandered or just arrived
	local moved = group.OrderedX == nil or (s.X - group.OrderedX) ^ 2 + (s.Y - group.OrderedY) ^ 2 + (s.X2 - group.OrderedX2) ^ 2 + (s.Y2 - group.OrderedY2) ^ 2 >= 8
	if moved then
		group.OrderedX, group.OrderedY, group.OrderedX2, group.OrderedY2 = s.X, s.Y, s.X2, s.Y2
	end
	SendToSlots(group, s, not moved)
end

ResetGroups = function()
	for _, group in ipairs(Groups) do
		for _, a in ipairs(group.Actors or { }) do
			if not a.IsDead then
				a.Destroy()
			end
		end

		group.Actors = { }
		group.Dug = { }
		group.Next = 0
		group.Delivered = 0
		group.Fed = nil
		group.OrderedX = nil
	end
end

Arrived = function(group)
	if not group.Player.IsLocalPlayer then
		return
	end
	local name = UserInterface.GetFluentMessage("group-" .. group.Id)
	Media.DisplayMessage(UserInterface.GetFluentMessage("reinforcements-arrived", { ["group"] = name }), DateText(Day, true))
	Media.PlaySpeechNotification(group.Player, "ReinforcementsArrived")
end

-- ---------------------------------------------------------------- landmarks, supply, weather

SetLandmarks = function()
	for _, l in ipairs(Landmarks) do
		local owner
		if Watching then
			owner = OwnerAt(l, Day)
		else
			owner = Presence(l)
		end

		if owner ~= nil and owner ~= l.Holder then
			l.Holder = owner
			l.Ref.Owner = Owners[owner]
		end
	end
end

-- Play: whoever alone has units next to a landmark holds it. Nobody there: it stays as it was.
Presence = function(l)
	local sov, axis = 0, 0
	for _, a in ipairs(Map.ActorsInCircle(l.Ref.CenterPosition, WDist.FromCells(4))) do
		if a.HasProperty("Move") and not a.IsDead then
			if a.Owner == USSR then
				sov = sov + 1
			elseif a.Owner == Germany or a.Owner == Romania then
				axis = axis + 1
			end
		end
	end

	if sov > 0 and axis > 0 then
		return "con"
	elseif sov > 0 then
		return "USSR"
	elseif axis > 0 then
		return "Germany"
	end
	return l.Holder or OwnerAt(l, 0)
end

Holds = function(side, flag)
	local held, total = 0, 0
	for _, l in ipairs(Landmarks) do
		if l[flag] then
			total = total + 1
			if l.Holder == side then
				held = held + 1
			end
		end
	end
	return held, total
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

Toggle = function(actor, tokens, condition, on)
	if on and tokens[condition] == nil then
		tokens[condition] = Grant(actor, condition)
	elseif not on and tokens[condition] ~= nil then
		actor.RevokeCondition(tokens[condition])
		tokens[condition] = nil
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

Raid = function(x, y)
	local proxy = Actor.Create("powerproxy.parabombs", false, { Owner = Germany })
	proxy.TargetAirstrike(Map.CenterOfCell(C(x, y)), Angle.East)
	proxy.Destroy()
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

-- ---------------------------------------------------------------- panel and camera

ShownChapter = 0
ShownEvent = 0
ShownDate = ""

Panel = function(force)
	if Mode == "shell" then
		return
	end

	local date = DateText(Day)
	if date ~= ShownDate or force then
		ShownDate = date
		Historia.Set("date", date)
	end

	local chapter = ChapterOf(Day)
	if chapter ~= ShownChapter or force then
		if chapter ~= ReportedChapter or force then
			ReportedChapter = chapter
			Report("chapter " .. chapter .. " begins")
		end
		ShownChapter = chapter
		Historia.Set("chapter", tostring(chapter))
		Historia.Set("title", chapter .. " / " .. #Chapters .. "  " .. UserInterface.GetFluentMessage("chapter-" .. chapter .. "-title"))
		Historia.Set("caption", UserInterface.GetFluentMessage("chapter-" .. chapter .. "-text"))
		if Mode == "play" and Difficulty == "easy" then
			Historia.Set("hint", UserInterface.GetFluentMessage("hint-" .. string.lower(Human.InternalName) .. "-" .. chapter))
		end
	end

	local latest = 0
	for i, e in ipairs(Events) do
		if Day >= e[1] then
			latest = i
		end
	end
	if latest ~= ShownEvent or force then
		ShownEvent = latest
		for line = 1, 4 do
			local e = Events[latest - line + 1]
			local text = ""
			if e ~= nil then
				text = DateText(e[1], true) .. ":  " .. UserInterface.GetFluentMessage(e[2])
			end
			Historia.Set("event" .. line, text)
		end
	end
end

-- One line in the log for each chapter: the date, the tick, how many units each side has and who holds what.
-- The test runs read these lines to compare a battle with history.
Report = function(what)
	local axis, soviet = 0, 0
	for _, group in ipairs(Groups) do
		local n = #Alive(group)
		if group.Owner == "USSR" then
			soviet = soviet + n
		else
			axis = axis + n
		end
	end
	local held = { }
	for _, l in ipairs(Landmarks) do
		held[#held + 1] = l.Actor .. "=" .. tostring(l.Holder)
	end
	Historia.Log(what .. ": " .. DateText(Day) .. ", tick " .. Ticked .. ", axis " .. axis .. ", ussr " .. soviet .. ", " .. table.concat(held, " "))
end

MoveCamera = function(jump)
	local a = CameraTrack[#CameraTrack]
	local b = a
	for i = 1, #CameraTrack - 1 do
		if Day >= CameraTrack[i][1] and Day < CameraTrack[i + 1][1] then
			a = CameraTrack[i]
			b = CameraTrack[i + 1]
			break
		end
	end
	local f = 0
	if b[1] > a[1] then
		f = (Day - a[1]) / (b[1] - a[1])
	end
	Historia.PanCamera(Map.CenterOfCell(C(Lerp(a[2], b[2], f), Lerp(a[3], b[3], f))), jump)
end

-- ---------------------------------------------------------------- the clock

-- Jump to a day: every group is put where it stood that day (Watch only)
JumpTo = function(day)
	Day = day
	Ended = false
	ResetGroups()
	for _, group in ipairs(Groups) do
		UpdateGroup(group, true)
	end
	for _, r in ipairs(Raids) do
		r.Done = Day > r[1]
	end
	SetLandmarks()
	Weather()
	Ruins()
	Supply()
	Panel(true)
	MoveCamera(true)
end

Advance = function()
	local chapter = Chapters[ChapterOf(Day)]
	local ticks = chapter.Ticks
	if Mode == "play" then
		ticks = ticks * PlayStretch
	end
	Day = math.min(LastDay + 0.5, Day + (chapter.To - chapter.From) / ticks)
end

Ticked = 0
Tick = function()
	Ticked = Ticked + 1

	if Mode == "watch" then
		local command = Historia.PollCommand()
		while command ~= nil do
			local chapter = tonumber(string.match(command, "^chapter (%d)$"))
			if chapter ~= nil and Chapters[chapter] ~= nil then
				JumpTo(Chapters[chapter].From)
			end
			command = Historia.PollCommand()
		end
	end

	if Ended then
		return
	end

	Advance()

	-- One group each tick keeps the work even
	local group = Groups[Ticked % #Groups + 1]
	if Ticked % (#Groups * 2) < #Groups then
		UpdateGroup(group, false)
	end

	for _, r in ipairs(Raids) do
		if not r.Done and Day >= r[1] then
			r.Done = true
			Raid(r[2], r[3])
		end
	end

	if Ticked % 5 == 0 and Mode == "watch" then
		MoveCamera(false)
	end

	if Mode == "shell" then
		-- Behind the menu: the city fight, over and over, with the camera drifting along the river bank
		local f = (math.sin(Ticked / 900) + 1) / 2
		Camera.Position = Map.CenterOfCell(C(Lerp(132, 118, f), Lerp(60, 82, f)))
		if Day > 112 then
			JumpTo(62)
		end
		return
	end

	if Ticked % 25 == 0 then
		SetLandmarks()
		Weather()
		Ruins()
		Supply()
		Panel(false)
		if Mode == "play" then
			Judge()
		end
	end

	if Day >= LastDay + 0.4 and Mode == "watch" then
		Ended = true
		Day = LastDay
		SetLandmarks()
		Panel(false)
		Report("battle ends")
		Historia.Set("caption", UserInterface.GetFluentMessage("ending-history"))
	end
end

-- ---------------------------------------------------------------- Play: winning and losing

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
	-- The whole river bank must stay German for three weeks, after the Soviet reinforcements of mid-September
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
	Report(germanWins and "germany wins" or "ussr wins")
	local humanWins = (Human == USSR and sovietWins) or (Human == Germany and germanWins)
	Historia.Set("caption", UserInterface.GetFluentMessage(humanWins and "ending-won" or "ending-lost") .. "\n\n" .. UserInterface.GetFluentMessage("ending-history"))
	if humanWins then
		Human.MarkCompletedObjective(Objective)
	else
		Human.MarkFailedObjective(Objective)
	end
end

-- ---------------------------------------------------------------- start

-- The first minute of Play on Easy: how to give orders
Tutorial = function()
	for i = 1, 4 do
		Trigger.AfterDelay(DateTime.Seconds(4 + (i - 1) * 14), function()
			Historia.Set("hint", UserInterface.GetFluentMessage("tutorial-" .. i))
		end)
	end
	Trigger.AfterDelay(DateTime.Seconds(62), function()
		ShownChapter = 0
	end)
end

WorldLoaded = function()
	USSR = Player.GetPlayer("USSR")
	Germany = Player.GetPlayer("Germany")
	Romania = Player.GetPlayer("Romania")
	Neutral = Player.GetPlayer("Neutral")
	Owners = { USSR = USSR, Germany = Germany, Romania = Romania, con = Neutral }

	-- Behind the menu there is no lobby, so the options hold their defaults
	Mode = Map.LobbyOptionOrDefault("mode", "watch")
	Difficulty = Map.LobbyOptionOrDefault("difficulty", "easy")
	if Historia.Shellmap then
		Mode = "shell"
	end
	Watching = Mode ~= "play"
	Historia.Set("mode", Mode)

	for _, group in ipairs(Groups) do
		group.Player = Owners[group.Owner]
		group.Roster = { }
		group.Count = 0
		-- Mix the unit kinds evenly, so a half-strength group still has some of each
		local kinds = { }
		for kind, count in pairs(group.Units) do
			count = math.floor(count * ArmyScale + 0.5)
			kinds[#kinds + 1] = { Kind = kind, Count = count, Given = 0 }
			group.Count = group.Count + count
		end
		table.sort(kinds, function(a, b) return a.Kind < b.Kind end)
		for i = 1, group.Count do
			local best
			for _, k in ipairs(kinds) do
				local behind = k.Count * i / group.Count - k.Given
				if best == nil or behind > best.Behind then
					best = { Behind = behind, K = k }
				end
			end
			best.K.Given = best.K.Given + 1
			group.Roster[i] = best.K.Kind
		end
	end

	for _, l in ipairs(Landmarks) do
		l.Ref = Map.NamedActor(l.Actor)
	end

	if Mode == "play" then
		Human = USSR.IsLocalPlayer and USSR or Germany
		Objective = Human.AddPrimaryObjective(UserInterface.GetFluentMessage("objective-" .. string.lower(Human.InternalName)))
	end

	JumpTo(Mode == "shell" and 62 or 0)

	if Mode == "play" then
		Camera.Position = Map.CenterOfCell(Human == USSR and C(34, 72) or C(22, 70))
		if Difficulty == "easy" then
			Tutorial()
		end
	end
end
