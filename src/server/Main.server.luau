local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local AnalyticsService = game:GetService("AnalyticsService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local Floors = require(script.Parent.Floors)
local Profiles = require(script.Parent.Profiles)
local Rules = require(script.Parent.JourneyRules)
local World = require(script.Parent.World)
local Social = require(script.Parent.Social)

local function container(class, name, parent)
	local object = Instance.new(class)
	object.Name = name
	object.Parent = parent
	return object
end

local remotes = container("Folder", "ElevatorRemotes", ReplicatedStorage)
local stateEvent = container("RemoteEvent", "State", remotes)
local profileEvent = container("RemoteEvent", "Profile", remotes)
local noticeEvent = container("RemoteEvent", "Notice", remotes)
local actionEvent = container("RemoteEvent", "Action", remotes)

local spaces = container("Folder", "The Last Elevator", workspace)
local world = World.Create(spaces)
local rooms = container("Folder", "Social Spaces", spaces)
local floorContainer = container("Folder", "Active Destination", spaces)
local random = Random.new()
local floorCount = math.clamp(Config.FloorCount, 1, #Config.FloorOrder)
local now = function()
	return workspace:GetServerTimeNow()
end

local state = { phase = "Lobby", title = "The Terminal", objective = "The elevator boards automatically. Explore the terminal or wait for departure.", deadline = 0 }
local run, session, social
local recent, ready, actionLimits, promptLimits, characterConnections = {}, {}, {}, {}, {}
local analyticsLimits = {}
local FIELD_ID = Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local FIELD_RESULT = Enum.AnalyticsCustomFieldKeys.CustomField02.Name
local FIELD_STAGE = Enum.AnalyticsCustomFieldKeys.CustomField03.Name
local studio = RunService:IsStudio()
local referenceFloor = studio and Config.Floors[Config.Studio.ReferenceFloor] and Config.Studio.ReferenceFloor
if referenceFloor then floorCount = 1 end
local secretNames = {
	market_origin = "The Misprinted Label",
	diner_signal = "Kitchen Transmission",
	castle_relic = "The Crown Shard",
	arcade_archivist = "A Note from the Archivist",
	moon_echo = "The Elevator Echo",
	vault_index = "The Missing Shelf",
	archive_cache = "The Hidden Archive",
}

local function announce(player, message)
	if player.Parent == Players then
		noticeEvent:FireClient(player, message)
	end
end

local function analytics(player, name, fields)
	if studio or not Config.AnalyticsEnabled then
		return
	end
	task.defer(function()
		pcall(function()
			AnalyticsService:LogCustomEvent(player, name, 1, fields)
		end)
	end)
end

local function isMember(player)
	return run ~= nil and run.members[player] == true and player.Parent == Players
end

local function playerCount()
	local count = 0
	if run then
		for player in pairs(run.members) do
			if player.Parent == Players then
				count += 1
			end
		end
	end
	return count
end

local function queueCount()
	local count = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if ready[player] and social.Available(player) then
			count += 1
		end
	end
	return math.min(count, Config.Capacity)
end

local function sendState(player)
	local message = table.clone(state)
	message.floorIndex = if run then #run.played else 0
	message.floorCount = floorCount
	message.playerCount = if state.phase == "Lobby" then queueCount() else playerCount()
	message.capacity = Config.Capacity
	message.participating = isMember(player)
	message.ready = ready[player] == true
	message.theme = if run then run.theme else "neutral"
	message.myVote = if run and run.ballots then run.ballots[player] else nil
	message.summary = if run and run.summaries then run.summaries[player] else nil
	message.returned = run ~= nil and run.returned[player] == true
	message.showroom, message.showroomOwner, message.invites, message.lobbyPeers = social.State(player)
	if not message.participating and state.phase ~= "Lobby" and state.phase ~= "Results" then
		message.title = "The Terminal"
		message.objective = "A crew is exploring. Wait for the next departure or visit the Journal and Boutique."
		message.current, message.total, message.hint, message.outcome, message.choices = nil, nil, nil, nil, nil
		message.danger = nil
	end
	stateEvent:FireClient(player, message)
end

local function broadcast()
	for _, player in ipairs(Players:GetPlayers()) do
		sendState(player)
	end
end

local callPrompt
local function phase(name, title, objective, duration, extra)
	if callPrompt then
		callPrompt.Enabled = name == "Lobby" or name == "Results"
	end
	state = extra or {}
	state.phase, state.title, state.objective = name, title, objective
	state.deadline = now() + duration
	broadcast()
end

local function rootOf(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return root, character
	end
	return nil, nil
end

local function setGravity(root, gravity)
	local existing = root:FindFirstChild("ElevatorGravity")
	if existing then
		existing:Destroy()
	end
	local oldAttachment = root:FindFirstChild("ElevatorGravityMount")
	if oldAttachment then
		oldAttachment:Destroy()
	end
	if gravity and gravity < workspace.Gravity then
		local attachment = container("Attachment", "ElevatorGravityMount", root)
		local force = Instance.new("VectorForce")
		force.Name = "ElevatorGravity"
		force.Attachment0 = attachment
		force.RelativeTo = Enum.ActuatorRelativeTo.World
		force.ApplyAtCenterOfMass = true
		force.Force = Vector3.new(0, (workspace.Gravity - gravity) * root.AssemblyMass, 0)
		force.Parent = root
	end
end

local function move(player, destination, gravity, scene)
	local root, character = rootOf(player)
	if root then
		local normalScale = character:GetAttribute("ElevatorNormalScale")
		if normalScale == nil then
			normalScale = character:GetScale()
			character:SetAttribute("ElevatorNormalScale", normalScale)
		end
		local scale = if scene == "market" then normalScale * 0.63 else normalScale
		if math.abs(character:GetScale() - scale) > 0.001 then
			character:ScaleTo(scale)
		end
		character:PivotTo(destination)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		setGravity(root, gravity)
		player:SetAttribute("ElevatorVisualScene", scene or "terminal")
	end
end

local function positioned(destination, player)
	local index = run and run.slots[player] or 1
	return destination * CFrame.new(((index - 1) % 4 - 1.5) * 2.9, 0, math.floor((index - 1) / 4) * 3.15)
end

local function moveToStage(player)
	if not isMember(player) or state.phase == "Results" then
		if not social.Respawn(player) then
			move(player, world.spawn)
		end
	elseif run.onFloor and session and session.map and not run.returned[player] then
		move(player, positioned(session.map.entry, player), session.map.gravity, session.id)
	else
		move(player, positioned(world.cabin, player))
	end
end

local function prompt(target, actionText, objectText, allowed, callback, range)
	local interaction = Instance.new("ProximityPrompt")
	interaction.Name = "ElevatorInteraction"
	interaction.ActionText = actionText
	interaction.ObjectText = objectText
	interaction.MaxActivationDistance = range or 10
	interaction.RequiresLineOfSight = false
	interaction.HoldDuration = 0.18
	interaction.Parent = target
	interaction.Triggered:Connect(function(player)
		if not interaction.Enabled or player.Parent ~= Players or not target:IsDescendantOf(workspace) or not allowed(player) then
			return
		end
		local root = rootOf(player)
		if not root or (root.Position - target.Position).Magnitude > interaction.MaxActivationDistance + 2 then
			return
		end
		local stamp = os.clock()
		if (promptLimits[player] or 0) > stamp then
			return
		end
		promptLimits[player] = stamp + 0.18
		callback(player, interaction)
	end)
	return interaction
end

social = Social.Create(Config, World, Profiles, rooms, {
	isTraveling = function(player)
		return isMember(player) and state.phase ~= "Results"
	end,
	move = move,
	terminal = world.spawn,
	prompt = prompt,
	changed = broadcast,
	notice = announce,
	souvenirName = function(id)
		return secretNames[id] or (Config.Endings[id] and Config.Endings[id].name)
	end,
})

local function sendProfile(player, snapshot)
	if player.Parent == Players and snapshot then
		profileEvent:FireClient(player, snapshot)
	end
end

Profiles.Init(function(player, snapshot)
	sendProfile(player, snapshot)
	social.Refresh(player)
end, announce)

prompt(world.boutique, "Browse", "The Archive Boutique", function()
	return true
end, function(player)
	announce(player, "@boutique")
end)
prompt(world.showroom, "Visit", "Your Showroom", function()
	return true
end, function(player)
	local ok, message = social.Handle(player, "enter")
	announce(player, if ok then "@showroom" else message)
end)
prompt(world.vip, "Enter", "VIP Explorers’ Lounge", function()
	return true
end, function(player)
	local _, message = social.OpenVIP(player)
	if message then
		announce(player, message)
	end
end)
callPrompt = prompt(world.call, "Board", "The Last Elevator", function(player)
	return social.Available(player) and (state.phase == "Lobby" or state.phase == "Results" or not isMember(player))
end, function(player)
	ready[player] = true
	if state.phase == "Lobby" then
		move(player, world.cabin)
		announce(player, "You’re aboard. The doors will close at departure.")
	else
		announce(player, "You are on the next departure list.")
	end
	broadcast()
end)

local function returnPlayer(player)
	if state.phase == "Return" and isMember(player) and not run.returned[player] then
		run.returned[player] = true
		move(player, positioned(world.cabin, player))
		sendState(player)
	end
end

local profileActions = { equip = true, tokenBuy = true, buy = true, devGrant = true, settings = true, emote = true }
actionEvent.OnServerEvent:Connect(function(player, action, id, value)
	if type(action) ~= "string" or #action > 20 or (id ~= nil and (type(id) ~= "string" or #id > 60)) then
		return
	end
	local valueType = type(value)
	if value ~= nil and valueType ~= "boolean" and valueType ~= "number" and (valueType ~= "string" or #value > 80) then
		return
	end
	if valueType == "number" and (value ~= value or math.abs(value) == math.huge) then
		return
	end
	local stamp = os.clock()
	local limit = actionLimits[player] or { budget = 10, stamp = stamp, byAction = {} }
	actionLimits[player] = limit
	limit.budget = math.min(10, limit.budget + (stamp - limit.stamp) * 5)
	limit.stamp = stamp
	if limit.budget < 1 or (limit.byAction[action] or 0) > stamp then
		return
	end
	limit.budget -= 1

	if action == "sync" then
		limit.byAction[action] = stamp + 0.5
		sendState(player)
		sendProfile(player, Profiles.Snapshot(player))
	elseif action == "ready" then
		limit.byAction[action] = stamp + 0.35
		if state.phase == "Lobby" or state.phase == "Results" or not isMember(player) then
			ready[player] = if state.phase == "Results" then true else not ready[player]
			if ready[player] and not social.Available(player) then
				social.Handle(player, "exit")
			end
			broadcast()
		end
	elseif action == "vote" then
		limit.byAction[action] = stamp + 0.25
		if state.phase == "Vote" and isMember(player) and now() < state.deadline then
			for _, choice in ipairs(state.choices) do
				if choice.id == id then
					run.ballots[player] = id
					sendState(player)
					break
				end
			end
		end
	elseif action == "return" then
		limit.byAction[action] = stamp + 0.4
		returnPlayer(player)
	elseif action == "ping" then
		limit.byAction[action] = stamp + 5
		if state.phase == "Mission" and isMember(player) and session and session.map then
			local root = rootOf(player)
			if root then
				local point = root.Position - Vector3.new(860, 115, 0)
				local location = if point.Z > -35 then "entrance" elseif point.Z < -79 then "far side" elseif point.X > 20 then "right aisle" elseif point.X < -20 then "left aisle" else "crossing"
				for member in pairs(run.members) do announce(member, player.DisplayName .. " needs help: " .. location .. ".") end
			end
		end
	elseif action == "showroom" then
		limit.byAction[action] = stamp + (if id == "invite" then 3 else 0.35)
		local _, message = social.Handle(player, id, value)
		if message then
			announce(player, message)
		end
	elseif profileActions[action] then
		limit.byAction[action] = stamp + (if action == "buy" then 2 else 0.35)
		local _, message = Profiles.Handle(player, action, id, value)
		if message then
			announce(player, message)
		end
	elseif action == "shop" or (action == "preview" and Catalog.ById[id]) then
		limit.byAction[action] = stamp + 1
		local events = analyticsLimits[player] or {}
		analyticsLimits[player] = events
		local eventKey = if action == "shop" then action else id
		if not events[eventKey] then
			events[eventKey] = true
			analytics(player, if action == "shop" then "BoutiqueOpened" else "CosmeticPreview", if id then { [FIELD_ID] = id } else nil)
		end
	end
end)

local function joined(player)
	if characterConnections[player] then
		return
	end
	ready[player] = true
	local function spawned(character)
		local root = character:WaitForChild("HumanoidRootPart", 8)
		if root and player.Parent == Players and player.Character == character then
			moveToStage(player)
		end
	end
	characterConnections[player] = player.CharacterAdded:Connect(spawned)
	if player.Character then
		task.defer(spawned, player.Character)
	end
	broadcast()
end

Players.PlayerAdded:Connect(joined)
Players.PlayerRemoving:Connect(function(player)
	if characterConnections[player] then
		characterConnections[player]:Disconnect()
		characterConnections[player] = nil
	end
	if run then
		run.members[player] = nil
		run.returned[player] = nil
		run.tokens[player] = nil
		run.slots[player] = nil
		run.engaged[player] = nil
		if session then
			session.engaged[player] = nil
		end
		if run.ballots then
			run.ballots[player] = nil
		end
		if run.summaries then
			run.summaries[player] = nil
		end
	end
	social.Remove(player)
	ready[player], actionLimits[player], promptLimits[player], analyticsLimits[player] = nil, nil, nil, nil
	task.defer(broadcast)
end)
for _, player in ipairs(Players:GetPlayers()) do
	joined(player)
end

local function remember(id)
	local previous = table.find(recent, id)
	if previous then
		table.remove(recent, previous)
	end
	table.insert(recent, 1, id)
	if #recent > 5 then
		table.remove(recent)
	end
end

local function activeWait(stop)
	repeat
		if playerCount() == 0 or (stop and stop()) then
			break
		end
		if run and run.onFloor and session and session.map then
			for player in pairs(run.members) do
				if not run.returned[player] then
					local root = rootOf(player)
					local map = session.map
					if root then
						local distance = (root.Position - map.entry.Position).Magnitude
						if root.Position.Y < (map.voidY or map.entry.Position.Y - 35) or distance > 320 then
							moveToStage(player)
						elseif (state.phase == "Mission" or state.phase == "Ending") and distance > 12 then
							session.engaged[player], run.engaged[player] = true, true
						end
					end
				end
			end
		end
		task.wait(0.15)
	until now() >= state.deadline
end

local function cleanFloor()
	local old = session
	session = nil
	if old then
		for _, cleanup in ipairs(old.cleanup) do
			local ok, err = pcall(cleanup)
			if not ok then
				warn("Destination cleanup:", err)
			end
		end
	end
	floorContainer:ClearAllChildren()
end

local function addTokens(player, amount)
	run.tokens[player] = (run.tokens[player] or 0) + (amount or 0)
end

local function activeDestination(id, definition, isEnding)
	local floor = { id = id, cleanup = {}, current = 0, total = 1, discoveries = {}, engaged = {} }
	session = floor
	local missionPhase = if isEnding then "Ending" else "Mission"
	local function active(player)
		return session == floor and state.phase == missionPhase and run.onFloor and not floor.done and now() < state.deadline and (player == nil or isMember(player))
	end
	local context = {
		parent = floorContainer,
		art = game:GetService("ServerStorage"):FindFirstChild("ElevatorArt"),
		origin = Vector3.new(860, 115, 0),
		flags = table.clone(run.flags),
		active = active,
		teamSize = playerCount,
		root = rootOf,
		members = function()
			local list = {}
			for player in pairs(run.members) do if isMember(player) then table.insert(list, player) end end
			return list
		end,
		status = function(message)
			if active() then state.danger = message; broadcast() end
		end,
		report = function(report)
			if active() then floor.report = report end
		end,
		prompt = function(target, actionText, objectText, callback, range)
			return prompt(target, actionText, objectText, active, function(player, interaction)
				floor.engaged[player], run.engaged[player] = true, true
				callback(player, interaction)
			end, range)
		end,
		progress = function(current, total, hint)
			floor.current, floor.total, floor.hint = current, total, hint or floor.hint
			if active() then
				state.current, state.total, state.hint = current, total, floor.hint
				broadcast()
			end
		end,
		complete = function(message)
			if active() then
				floor.done = true
				floor.message = message
			end
		end,
		discover = function(player, secret, message)
			if active(player) and secretNames[secret] then
				local discoveries = floor.discoveries[player] or {}
				floor.discoveries[player] = discoveries
				if not discoveries[secret] then
					discoveries[secret] = true
					run.discoveries += 1
					addTokens(player, Profiles.Discover(player, secret))
					announce(player, message or ("Journal discovery · " .. secretNames[secret]))
				end
			end
		end,
		notice = function(message, player)
			if not active(player) then
				return
			end
			if player then
				announce(player, message)
			else
				for member in pairs(run.members) do
					announce(member, message)
				end
			end
		end,
		addCleanup = function(callback)
			table.insert(floor.cleanup, callback)
		end,
		recover = function(player)
			if active(player) then
				moveToStage(player)
			end
		end,
		bump = function(player, velocity)
			local root = if active(player) then rootOf(player) else nil
			if root then
				root.AssemblyLinearVelocity = velocity
			end
		end,
	}

	local travelSeconds = if studio and Config.Studio.FastTransitions then 2.4 elseif run.flags.overclock then 3 else Config.TravelSeconds
	run.onFloor = false
	run.returned = {}
	for player in pairs(run.members) do
		moveToStage(player)
	end
	world.doors(false, 0.75)
	world.display("FLOOR  " .. definition.number)
	phase("Travel", "In transit", "The next destination is " .. definition.name .. ".", travelSeconds, { floorId = id, floorNumber = definition.number })
	local ok, map = pcall(Floors.Build, id, context)
	if not ok or type(map) ~= "table" or typeof(map.entry) ~= "CFrame" then
		warn("Destination failed to build:", id, map)
		activeWait()
		cleanFloor()
		return false, "The elevator lost its connection to this floor."
	end
	floor.map = map
	local openAt = state.deadline - 0.75
	activeWait(function()
		return now() >= openAt
	end)
	if playerCount() == 0 then
		cleanFloor()
		return false
	end
	world.doors(true, 0.7)
	activeWait()
	if playerCount() == 0 then
		cleanFloor()
		return false
	end

	run.onFloor = true
	for player in pairs(run.members) do
		moveToStage(player)
		if not isEnding then
			addTokens(player, Profiles.DiscoverFloor(player, id))
			analytics(player, "FloorOpened", { [FIELD_ID] = id, [FIELD_STAGE] = tostring(#run.played) })
		end
	end
	local seconds = definition.seconds
	if not isEnding and run.flags.overclock then
		seconds = math.max(25, seconds - 16)
	end
	phase(missionPhase, definition.name, definition.objective, seconds, {
		floorId = id,
		floorNumber = definition.number,
		hint = floor.hint,
		current = floor.current,
		total = floor.total,
	})
	local effect = Rules.ArrivalEffect(id, run.decisions)
	if effect then
		for player in pairs(run.members) do
			announce(player, effect)
		end
	end
	world.doors(false, 0.75)
	activeWait(function()
		return floor.done
	end)

	local success = floor.done == true
	local outcome = floor.message or (if success then "Mission complete." else map.failureMessage or "The signal expired. The elevator is recalling the team.")
	if map.report then floor.report = map.report() end
	if not isEnding then
		for player in pairs(run.members) do
			if success and floor.engaged[player] then
				addTokens(player, Profiles.CompleteFloor(player, id, run.id))
			end
			analytics(player, "FloorResolved", { [FIELD_ID] = id, [FIELD_RESULT] = if success then "success" else "timeout", [FIELD_STAGE] = tostring(#run.played) })
		end
	end
	return success, outcome
end

local function recall(outcome, success)
	if session and session.map then
		for _, object in session.map.model:GetDescendants() do
			if object:IsA("ProximityPrompt") then object.Enabled = false end
		end
	end
	local duration = if studio and Config.Studio.FastTransitions then 3 else Config.ReturnSeconds
	phase("Return", "Elevator recall", "Return now or wait for the elevator to bring you back.", duration, {
		outcome = outcome,
		success = success,
	})
	activeWait(function()
		for player in pairs(run.members) do
			if not run.returned[player] then
				return false
			end
		end
		return true
	end)
	run.onFloor = false
	for player in pairs(run.members) do
		moveToStage(player)
	end
	cleanFloor()
end

local function vote(voteConfig)
	run.ballots = {}
	local duration = if studio and Config.Studio.FastTransitions then 8 else Config.VoteSeconds
	phase("Vote", voteConfig.title, voteConfig.objective, duration, { choices = voteConfig.choices })
	activeWait()
	if playerCount() == 0 then
		return
	end
	local winner, tally = Rules.ResolveVote(voteConfig.choices, run.ballots, run.members, run.theme)
	run.flags[winner.id] = true
	run.theme = winner.theme
	table.insert(run.decisions, { id = winner.id, label = winner.label, theme = winner.theme })
	world.memory(winner.theme)
	local votes = tally[winner.id] or 0
	local result = winner.label .. " · " .. (if votes == 0 then "elevator default" else tostring(votes) .. (if votes == 1 then " vote" else " votes"))
	for player in pairs(run.members) do
		announce(player, result)
	end
	phase("Travel", "Memory recorded", winner.description, 2.5, { outcome = result })
	activeWait()
end

local function board()
	run = nil
	world.memory("neutral")
	world.doors(true, 0.75)
	local duration = if studio and Config.Studio.FastTransitions then 8 else Config.LobbySeconds
	phase("Lobby", "The Terminal", "Use the call panel to enter the car early.", duration)
	local lastSecond
	while true do
		local count = queueCount()
		if count == 0 then
			if lastSecond ~= -1 then
				lastSecond = -1
				world.display("AWAITING EXPLORERS")
			end
			if state.deadline ~= 0 then
				state.deadline = 0
				broadcast()
			end
		elseif state.deadline == 0 then
			state.deadline = now() + duration
			broadcast()
		else
			local seconds = math.ceil(state.deadline - now())
			if seconds ~= lastSecond then
				lastSecond = seconds
				world.display(string.format("DEPARTURE  ·  %02d", math.max(0, seconds)))
			end
			if seconds <= 0 then
				break
			end
		end
		task.wait(0.2)
	end
	run = {
		id = HttpService:GenerateGUID(false),
		members = {}, slots = {}, flags = {}, played = {}, results = {}, decisions = {}, tokens = {}, returned = {}, engaged = {},
		discoveries = 0,
		theme = "neutral",
	}
	local roster = Players:GetPlayers()
	table.sort(roster, function(a, b)
		return a.UserId < b.UserId
	end)
	local count = 0
	for _, player in ipairs(roster) do
		if ready[player] and social.Available(player) and count < Config.Capacity then
			count += 1
			run.members[player], run.slots[player] = true, count
			analytics(player, "JourneyBoarded")
		else
			local root = rootOf(player)
			if root and (root.Position - world.cabin.Position).Magnitude < 14 then
				move(player, world.spawn)
			end
		end
	end
end

local function journey()
	board()
	for index = 1, floorCount do
		if playerCount() == 0 then
			return
		end
		local id = referenceFloor or (studio and Config.Studio.ForceFloors[index])
		if not id or not Config.Floors[id] or table.find(run.played, id) then
			id = Rules.SelectFloor(Config, run.played, recent, run.flags, playerCount(), function()
				return random:NextNumber(0, 1.1)
			end)
		end
		local definition = Config.Floors[id]
		table.insert(run.played, id)
		remember(id)
		local success, outcome = activeDestination(id, definition, false)
		table.insert(run.results, { id = id, name = definition.name, success = success, performance = session and session.report })
		if playerCount() == 0 then
			return
		end
		recall(outcome, success)
		local ballot = Config.Votes[index]
		if ballot and index < floorCount and playerCount() > 0 then
			vote(ballot)
		end
	end
	if playerCount() == 0 then
		return
	end

	if referenceFloor then
		run.summaries = {}
		for player in pairs(run.members) do
			run.summaries[player] = { floors = run.results, choices = {}, ending = "Supermarket trial / unranked", endingSuccess = run.results[1].success, tokens = run.tokens[player] or 0 }
			move(player, positioned(world.cabin, player))
		end
		world.doors(true, 0.75)
		phase("Results", "Cargo trial report", "Review the crossing, then try another departure.", Config.ResultsSeconds)
		activeWait()
		return
	end

	local endingId = if studio and Config.Endings[Config.Studio.ForceEnding] then Config.Studio.ForceEnding else Rules.Ending(run.flags, run.discoveries)
	local ending = Config.Endings[endingId]
	local completed, outcome = activeDestination(endingId, ending, true)
	if playerCount() == 0 then
		return
	end
	recall(outcome, completed)
	run.summaries = {}
	for player in pairs(run.members) do
		if run.engaged[player] then
			addTokens(player, Profiles.FinishJourney(player, if completed then endingId else nil, run.id))
		end
		run.summaries[player] = {
			floors = run.results,
			choices = run.decisions,
			ending = ending.name,
			endingSuccess = completed,
			tokens = run.tokens[player] or 0,
		}
		move(player, world.spawn)
		analytics(player, "JourneyResolved", { [FIELD_ID] = endingId, [FIELD_RESULT] = if completed then "success" else "timeout" })
	end
	world.display("RETURNED TO TERMINAL")
	world.doors(true, 0.75)
	phase("Results", "Journey report", "Your journal keeps what you uncovered. The next departure is ahead.", Config.ResultsSeconds, { outcome = outcome })
	activeWait()
end

while true do
	local ok, err = xpcall(journey, debug.traceback)
	cleanFloor()
	if not ok then
		warn("Journey recovered after an error:", err)
		for _, player in ipairs(Players:GetPlayers()) do
			if isMember(player) then
				move(player, world.spawn)
				announce(player, "The elevator reset after a connection error. A new departure will begin shortly.")
			end
		end
		task.wait(2)
	end
end
