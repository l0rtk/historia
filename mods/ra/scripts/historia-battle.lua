--[[
   Historia battle engine, shared by every battle.

   A battle is a function of its calendar. The battle's own script, loaded after this one, gives the data:
   Start, Chapters, LastDay, ArmyScale, PlayStretch, Sides, SideNames, Humans, StartCamera, ShellLoop,
   Groups, Landmarks, Events, CameraTrack, Raids and RaidOwner. It may also define Setup, Weather, Ruins,
   Supply and Judge (who has won), which are called from here when they exist.
   The battle begins on the first chapter's first day, which may be before day 0.
   CatchUp, when a battle sets it, is how many cells a unit may fall behind its place in Watch before it
   breaks off the fight and drives there.
   Moments, when a battle has them, are its few key moments: Watch stops at each and shows a card. Such a
   battle has no text panel, only the date; its Events are then just for the reading book.
   Details, when a battle has them, are the places and units to read about while it is paused.
   PlanDay(group), when a battle defines it, is the day of its plan a group has reached (a bot that waits
   for something before it moves on).

   Watch: the script moves both sides along their keyframes, feeds in reinforcements and wears units
   down so that every chapter ends the way it did in history.
   Play: the player's side is theirs to command. Units arrive on their real dates and the other side
   follows the historical plan, but nothing is forced.

   Positions are cells of the battle's layout file (x east, y south).
]]

MonthDays = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }

ShownChapter = 0
ShownEvent = 0
ShownDate = ""
Ticked = 0

MonthLength = function(m, y)
	if m == 2 and y % 4 == 0 then
		return 29
	end
	return MonthDays[m]
end

-- Start = { day, month, year } is day 0 of the battle. Days before it are negative.
DateOf = function(day)
	local d, m, y = math.floor(math.min(day, LastDay)) + Start[1], Start[2], Start[3]
	while d < 1 do
		m = m - 1
		if m < 1 then
			m, y = 12, y - 1
		end
		d = d + MonthLength(m, y)
	end
	while true do
		local length = MonthLength(m, y)
		if d <= length then
			return d, m, y
		end
		d = d - length
		m = m + 1
		if m > 12 then
			m, y = 1, y + 1
		end
	end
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

	if group.Quiet ~= nil and Day < group.Quiet and not group.Awake then
		-- A sector that was quiet until a known day: its units answer fire but do not open it
		actor.Stance = "ReturnFire"
	elseif group.Player.IsBot or Watching then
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
		local slot = Slot(group, s, i)
		local dx, dy = a.Location.X - slot.X, a.Location.Y - slot.Y
		local far = dx * dx + dy * dy
		if Watching and CatchUp ~= nil and far > CatchUp * CatchUp then
			-- Watch, in a battle that sets CatchUp: a unit this many cells behind its place stops fighting
			-- its way forward and drives there, so the group is where history had it
			if not group.Hurrying[a] or a.IsIdle then
				group.Hurrying[a] = true
				a.Stop()
				a.Move(slot, 2)
			end
		elseif far > 9 and (not onlyIdle or a.IsIdle or group.Hurrying[a]) then
			group.Hurrying[a] = nil
			a.AttackMove(slot, 1)
		end
	end
end

UpdateGroup = function(group, placeAtSlots)
	local s = Sample(group, PlanDay ~= nil and PlanDay(group) or Day)
	local alive = Alive(group)
	if group.Quiet ~= nil and not group.Awake then
		-- The sector wakes on its day, or in Play as soon as one of its units is hit
		local wake = Day >= group.Quiet
		if not wake and not Watching then
			for _, a in ipairs(alive) do
				if a.Health < a.MaxHealth then
					wake = true
					break
				end
			end
		end
		if wake then
			group.Awake = true
			for _, a in ipairs(alive) do
				a.Stance = "Defend"
			end
		end
	end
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
			-- A group that history sent to another front leaves the map; any other loss is a loss in battle
			if group.Leaves ~= nil and Day >= group.Leaves then
				weakest.Stop()
				weakest.Destroy()
			else
				weakest.Kill()
			end
		end
	else
		-- Play: units arrive when history brought them, and are not replaced
		if want > group.Delivered then
			local arriving = want - group.Delivered
			for _ = 1, arriving do
				local index = #group.Actors + 1
				local cell = (placeAtSlots or group.Delivered == 0 and Day < FirstDay + 1) and Slot(group, s, index) or LandCell(group.Entry[1], group.Entry[2], s.X, s.Y)
				SpawnUnit(group, cell)
			end
			-- Say so once, when a group first appears; later top-ups come quietly
			if group.Delivered == 0 and Day >= FirstDay + 1 then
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

	-- Recalled: the battle's own rules have taken this group off its plan for now (see a battle's Judge)
	if not scripted or group.Recalled then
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
				-- Destroy waits its turn behind what the unit is doing, so drop that first
				a.Stop()
				a.Destroy()
			end
		end

		group.Actors = { }
		group.Hurrying = { }
		group.Awake = nil
		group.Recalled = nil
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
		-- Troops on the ground hold a place; an aircraft flying over it does not
		if a.HasProperty("Move") and not a.HasProperty("ReturnToBase") and not a.IsDead then
			local side = Sides[a.Owner.InternalName]
			if side == SideNames[1] then
				sov = sov + 1
			elseif side == SideNames[2] then
				axis = axis + 1
			end
		end
	end

	if sov > 0 and axis > 0 then
		return "con"
	elseif sov > 0 then
		return SideNames[1]
	elseif axis > 0 then
		return SideNames[2]
	end
	return l.Holder or OwnerAt(l, FirstDay)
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

Toggle = function(actor, tokens, condition, on)
	if on and tokens[condition] == nil then
		tokens[condition] = Grant(actor, condition)
	elseif not on and tokens[condition] ~= nil then
		actor.RevokeCondition(tokens[condition])
		tokens[condition] = nil
	end
end

Raid = function(x, y, owner)
	local proxy = Actor.Create("powerproxy.parabombs", false, { Owner = Owners[owner or RaidOwner] })
	proxy.TargetAirstrike(Map.CenterOfCell(C(x, y)), Angle.East)
	proxy.Destroy()
end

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
		if Sides[group.Owner] == SideNames[1] then
			soviet = soviet + n
		else
			axis = axis + n
		end
	end
	local held = { }
	for _, l in ipairs(Landmarks) do
		held[#held + 1] = l.Actor .. "=" .. tostring(l.Holder)
	end
	Historia.Log(what .. ": " .. DateText(Day) .. ", tick " .. Ticked .. ", " .. string.lower(SideNames[2]) .. " " .. axis .. ", " .. string.lower(SideNames[1]) .. " " .. soviet .. ", " .. table.concat(held, " "))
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
	for _, m in ipairs(Moments or { }) do
		m.Done = Day > m[1]
	end
	SetLandmarks()
	if Weather ~= nil then
		Weather()
	end
	if Ruins ~= nil then
		Ruins()
	end
	if Supply ~= nil then
		Supply()
	end
	Panel(true)
	-- Someone playing has the camera to themselves
	if Mode ~= "play" then
		MoveCamera(true)
	end
end

-- Watch stops at a battle's key moments, on a card with the place behind it
ShowMoments = function()
	for i, m in ipairs(Moments) do
		if not m.Done and Day >= m[1] then
			m.Done = true
			Historia.Log("moment " .. i .. ": " .. DateText(Day))
			Historia.Moment(i, #Moments, UserInterface.GetFluentMessage(m[2] .. "-title"), UserInterface.GetFluentMessage(m[2] .. "-text"), Map.CenterOfCell(C(m[3], m[4])))
		end
	end
end

Advance = function()
	local chapter = Chapters[ChapterOf(Day)]
	local ticks = chapter.Ticks
	if Mode == "play" then
		ticks = ticks * PlayStretch
	end
	Day = math.min(LastDay + 0.5, Day + (chapter.To - chapter.From) / ticks)
end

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
	if Moments ~= nil and Mode == "watch" then
		ShowMoments()
	end

	-- One group each tick keeps the work even
	local group = Groups[Ticked % #Groups + 1]
	if Ticked % (#Groups * 2) < #Groups then
		UpdateGroup(group, false)
	end

	for _, r in ipairs(Raids) do
		if not r.Done and Day >= r[1] then
			r.Done = true
			Raid(r[2], r[3], r[4])
		end
	end

	-- Every tick: the camera glides after a target that moves smoothly, not in steps
	if Mode == "watch" then
		MoveCamera(false)
	end

	if Mode == "shell" then
		-- Behind the menu: the city fight, over and over, with the camera drifting along the river bank
		local f = (math.sin(Ticked / 900) + 1) / 2
		local c = ShellLoop.Camera
		Camera.Position = Map.CenterOfCell(C(Lerp(c[1], c[3], f), Lerp(c[2], c[4], f)))
		if Day > ShellLoop.To then
			JumpTo(ShellLoop.From)
		end
		return
	end

	if Ticked % 25 == 0 then
		SetLandmarks()
		if Weather ~= nil then
			Weather()
		end
		if Ruins ~= nil then
			Ruins()
		end
		if Supply ~= nil then
			Supply()
		end
		Panel(false)
		if Mode == "play" then
			if Judge ~= nil then
				Judge()
			end
		end
	end

	if Day >= LastDay + 0.4 and Mode == "watch" then
		Ended = true
		Day = LastDay
		SetLandmarks()
		Panel(false)
		Report("battle ends")
		Historia.Quiz(10)
		Historia.Set("caption", UserInterface.GetFluentMessage("ending-history"))
	end
end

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
	FirstDay = Chapters[1].From
	Neutral = Player.GetPlayer("Neutral")
	Owners = { con = Neutral }
	for name, _ in pairs(Sides) do
		Owners[name] = Player.GetPlayer(name)
	end

	-- The battle's own script may keep its players under names of its own
	if Setup ~= nil then
		Setup()
	end

	-- Behind the menu there is no lobby, so the options hold their defaults
	Mode = Map.LobbyOptionOrDefault("mode", "watch")
	Difficulty = Map.LobbyOptionOrDefault("difficulty", "easy")
	if Historia.Shellmap then
		Mode = "shell"
	end
	Watching = Mode ~= "play"
	Historia.Set("mode", Mode)
	if Moments ~= nil then
		Historia.Set("moments", tostring(#Moments))
	end
	if Mode ~= "shell" then
		for _, d in ipairs(Details or { }) do
			local key = "detail-" .. d[1]
			Historia.Detail(UserInterface.GetFluentMessage(key .. "-title"), UserInterface.GetFluentMessage(key .. "-number"),
				UserInterface.GetFluentMessage(key .. "-text"), Map.CenterOfCell(C(d[2] or 0, d[3] or 0)), d.Units or "")
		end
	end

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
		Human = Owners[Humans[#Humans]]
		for _, name in ipairs(Humans) do
			if Owners[name].IsLocalPlayer then
				Human = Owners[name]
				break
			end
		end
		Objective = Human.AddPrimaryObjective(UserInterface.GetFluentMessage("objective-" .. string.lower(Human.InternalName)))
	end

	JumpTo(Mode == "shell" and ShellLoop.From or FirstDay)

	if Mode == "play" then
		local start = StartCamera[Human.InternalName]
		Camera.Position = Map.CenterOfCell(C(start[1], start[2]))
		if Difficulty == "easy" then
			Tutorial()
		end
	end
end
