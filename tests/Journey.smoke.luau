local time = 100
local members, instances, payloads = {}, {}, {}
local floorPrompts, floorBuilds, missionRewards, journeyRewards, cleanup = {}, {}, {}, {}, {}

local function signal()
	local listener
	return {
		Connect = function(_, callback)
			listener = callback
			return { Disconnect = function() listener = nil end }
		end,
		Fire = function(_, ...)
			if listener then listener(...) end
		end,
	}
end

local function vector(x, y, z)
	return { X = x, Y = y, Z = z }
end

local function frame(x, y, z)
	local mt
	mt = {
		__mul = function(a, b)
			local first, second = a.Position, b.Position
			return frame(first.X + second.X, first.Y + second.Y, first.Z + second.Z)
		end,
	}
	return setmetatable({ Position = vector(x, y, z), typeName = "CFrame" }, mt)
end

local vec = {}
function vec.__sub(a, b)
	local x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z
	return { Magnitude = math.sqrt(x * x + y * y + z * z) }
end
local function position(x, y, z)
	return setmetatable(vector(x, y, z), vec)
end

local workspace = { Gravity = 196.2, GetServerTimeNow = function() return time end }
local players = {
	PlayerAdded = signal(), PlayerRemoving = signal(),
	GetPlayers = function() return table.clone(members) end,
}
local function object(class)
	local result = { ClassName = class, Enabled = true, Triggered = signal(), OnServerEvent = signal() }
	function result:IsA(name) return self.ClassName == name end
	function result:GetDescendants()
		local found = {}
		for _, item in instances do if item:IsDescendantOf(self) then table.insert(found, item) end end
		return found
	end
	function result:FireClient(player, message)
		if self.Name == "State" then payloads[player] = message end
	end
	function result:IsDescendantOf(parent)
		local ancestor = self.Parent
		while ancestor do
			if ancestor == parent then return true end
			ancestor = ancestor.Parent
		end
		return false
	end
	function result:ClearAllChildren()
		for _, item in instances do
			if item.Parent == self then item.Parent = nil end
		end
	end
	table.insert(instances, result)
	return result
end

local function newPlayer(id)
	local root = { Position = position(0, 0, 0), IsA = function() return true end, FindFirstChild = function() return nil end }
	local humanoid = { Health = 100 }
	local character = {
		scale = 1,
		GetAttribute = function(self, key) return self[key] end,
		SetAttribute = function(self, key, value) self[key] = value end,
		GetScale = function(self) return self.scale end,
		ScaleTo = function(self, scale) self.scale = scale end,
		FindFirstChild = function() return root end,
		FindFirstChildOfClass = function() return humanoid end,
		WaitForChild = function() return root end,
		PivotTo = function(_, target)
			local p = target.Position
			root.Position = position(p.X, p.Y, p.Z)
		end,
	}
	return {
		UserId = id, Parent = players, Character = character, CharacterAdded = signal(), root = root,
		SetAttribute = function(self, key, value) self[key] = value end,
	}
end

local a, b = newPlayer(10), newPlayer(20)
members[1] = a
Config.LobbySeconds, Config.TravelSeconds, Config.VoteSeconds, Config.ReturnSeconds, Config.ResultsSeconds = 2, 1.2, 1.2, 1.2, 2
Config.Studio.ForceFloors = { "market", "diner", "castle", "moon" }
Config.Floors.diner.seconds = 2.5
local modules = {
	Config = Config,
	JourneyRules = Rules,
	Catalog = { ById = {} },
	Profiles = {
		Init = function() end,
		Snapshot = function() return {} end,
		DiscoverFloor = function() return 4 end,
		CompleteFloor = function(player, id)
			table.insert(missionRewards, { player, id })
			return 22
		end,
		FinishJourney = function(player, id)
			table.insert(journeyRewards, { player, id })
			return 30
		end,
	},
	World = {
		Create = function(parent)
			local station = { spawn = frame(0, 3, 20), cabin = frame(0, 3, -20) }
			for _, id in { "boutique", "showroom", "vip", "call" } do
				station[id] = object("Part")
				station[id].Parent = parent
			end
			station.display, station.doors, station.memory = function() end, function() end, function() end
			return station
		end,
	},
	Social = {
		Create = function()
			return {
				Available = function() return true end, State = function() return false, nil, {}, {} end,
				Respawn = function() return false end, Remove = function() end,
			}
		end,
	},
	Floors = {
		Build = function(id, ctx)
			floorBuilds[id] = ctx.flags
			local model = object("Model")
			model.Parent = ctx.parent
			local target = object("Part")
			target.Parent = model
			target.Position = position(860, 118, -30)
			ctx.addCleanup(function() cleanup[id] = true end)
			ctx.progress(0, 1, "Find the switch")
			floorPrompts[id] = ctx.prompt(target, "Finish", id, function()
				ctx.progress(1, 1, "Completed")
				ctx.complete("Done")
			end)
			return { model = model, entry = frame(860, 118, 3), voidY = 100 }
		end,
	},
}
local services = {
	ServerStorage = { FindFirstChild = function() return nil end },
	Players = players,
	ReplicatedStorage = { WaitForChild = function() return { Config = "Config", Catalog = "Catalog" } end },
	RunService = { IsStudio = function() return true end },
	HttpService = { GenerateGUID = function() return "run-" .. tostring(time) end },
	AnalyticsService = {},
}
local env = {
	game = { GetService = function(_, name) return services[name] end },
	workspace = workspace,
	script = { Parent = setmetatable({}, { __index = function(_, key) return key end }) },
	require = function(name) return assert(modules[name], name) end,
	Enum = { AnalyticsCustomFieldKeys = { CustomField01 = { Name = "1" }, CustomField02 = { Name = "2" }, CustomField03 = { Name = "3" } } },
	warn = function(...) error(table.concat({ ... }, " ")) end,
	task = { wait = coroutine.yield, defer = function(fn, ...) fn(...) end },
	Instance = { new = object },
	Random = { new = function() return { NextNumber = function() return 0 end } end },
	Vector3 = { new = position, zero = position(0, 0, 0) },
	CFrame = { new = frame },
	typeof = function(value) return if type(value) == "table" then value.typeName or "table" else type(value) end,
	os = { clock = function() return time end },
}

local thread = coroutine.create(runMain)
local ok, message = coroutine.resume(thread, env)
assert(ok, message)
local action
for _, item in instances do
	if item.Name == "Action" then action = item.OnServerEvent end
end
assert(action and payloads[a].phase == "Lobby")

local function untilState(phase, id)
	for _ = 1, 3000 do
		local data = payloads[a]
		if data.phase == phase and (not id or data.floorId == id) then return data end
		time += 0.2
		local running, problem = coroutine.resume(thread)
		assert(running, problem)
	end
	error("Timed out waiting for " .. phase .. " " .. tostring(id))
end

local function finish(id)
	a.root.Position = position(860, 118, -30)
	floorPrompts[id].Triggered:Fire(a)
	assert(untilState("Return").success)
	action:Fire(a, "return")
end

untilState("Travel", "market")
table.insert(members, b)
players.PlayerAdded:Fire(b)
assert(not payloads[b].participating and payloads[b].ready)
untilState("Mission", "market")
assert(a.ElevatorVisualScene == "market" and b.ElevatorVisualScene == "terminal", "Scene follows the player, not the server-wide phase")
b.root.Position = position(860, 118, -30)
floorPrompts.market.Triggered:Fire(b)
floorPrompts.market.Triggered:Fire(a)
assert(payloads[a].current == 0, "Late and distant players cannot complete a mission")
finish("market")
assert(a.ElevatorVisualScene == "terminal", "Early recall restores the terminal scene")
untilState("Vote")
action:Fire(a, "vote", "invalid")
assert(payloads[a].myVote == nil)
time += 0.3
action:Fire(a, "vote", "shortcut")
assert(payloads[a].myVote == "shortcut")
untilState("Mission", "diner")
assert(floorBuilds.diner.shortcut and cleanup.market)
assert(not untilState("Return").success, "A timed-out floor returns the team")
untilState("Vote")
action:Fire(a, "vote", "artifact")
untilState("Mission", "castle")
assert(floorBuilds.castle.artifact)
finish("castle")
untilState("Vote")
action:Fire(a, "vote", "repair")
untilState("Mission", "moon")
assert(floorBuilds.moon.repair)
finish("moon")
untilState("Ending", "vault")
finish("vault")
local report = untilState("Results").summary
assert(report.endingSuccess and #report.floors == 4 and #report.choices == 3 and report.tokens == 112)
assert(#missionRewards == 3 and #journeyRewards == 1 and journeyRewards[1][2] == "vault")
assert(payloads[b].summary == nil and cleanup.vault)

untilState("Lobby")
untilState("Mission", "market")
assert(payloads[b].participating, "A late player can board the next journey")
table.remove(members, 2)
b.Parent = nil
players.PlayerRemoving:Fire(b)
assert(payloads[a].playerCount == 1)
finish("market")
untilState("Vote")
table.remove(members, 1)
a.Parent = nil
players.PlayerRemoving:Fire(a)
for _ = 1, 20 do
	time += 0.2
	local running, problem = coroutine.resume(thread)
	assert(running, problem)
end
a.Parent = players
members[1] = a
players.PlayerAdded:Fire(a)
assert(payloads[a].phase == "Lobby" and not payloads[a].participating, "An abandoned journey resets")

print("Journey lifecycle passed (mock services).")
