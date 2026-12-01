-- Test-Floors.ps1 supplies the production Luau sources. The test doubles exercise mission state transitions.
local function equal(actual, expected, label)
	assert(actual == expected, label .. " expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local Vector3 = {}
local vector = {}
function Vector3.new(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) }, vector)
end
function vector.__add(a, b)
	return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
function vector.__sub(a, b)
	return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
function vector.__mul(a, n)
	return Vector3.new(a.X * n, a.Y * n, a.Z * n)
end
function vector.__div(a, n)
	return Vector3.new(a.X / n, a.Y / n, a.Z / n)
end
vector.__index = {
	Lerp = function(a, b, t) return a + (b - a) * t end,
}

local CFrame = {}
local frame = {}
function CFrame.new(x, y, z)
	return setmetatable({ Position = if type(x) == "table" then x else Vector3.new(x or 0, y or 0, z or 0) }, frame)
end
function frame.__mul(a, b)
	return CFrame.new(a.Position + b.Position)
end
function frame.__add(a, b)
	return CFrame.new(a.Position + b)
end
frame.__index = {
	PointToWorldSpace = function(origin, point) return origin.Position + point end,
	PointToObjectSpace = function(origin, point) return point - origin.Position end,
}
function CFrame.Angles() return CFrame.new() end
function CFrame.lookAt(point) return CFrame.new(point) end

local function enumValues(words)
	local values = {}
	for word in string.gmatch(words, "%S+") do values[word] = word end
	return setmetatable(values, {
		__index = function(_, name) error("Unexpected test enum value " .. name) end,
	})
end

local function runtime()
	local instances = {}
	local function create(className)
		local instance = setmetatable({ ClassName = className, Name = className, Enabled = true }, {
			__index = function(parent, name)
				if name == "Destroy" then
					return function() parent.Parent = nil end
				end
				for _, child in instances do
					if rawget(child, "Parent") == parent and child.Name == name then return child end
				end
			end,
		})
		table.insert(instances, instance)
		return instance
	end
	local clock = 20
	local listeners = {}
	local playing = {}
	local activePlayer = { UserId = 1, DisplayName = "Carrier", Character = {} }
	local root = { Position = Vector3.new(860, 118, -25), CFrame = CFrame.new(860, 118, -25) }
	function activePlayer.Character:FindFirstChild(name)
		if name == "HumanoidRootPart" then return root end
	end
	local services = {
		Players = { GetPlayers = function() return { activePlayer } end },
		RunService = { Heartbeat = {
			Connect = function(_, callback)
				listeners[callback] = true
				return { Disconnect = function() listeners[callback] = nil end }
			end,
		} },
		TweenService = {
			Create = function(_, part, _, goal)
				assert(part.Anchored and goal.CFrame)
				local token = {}
				return {
					Play = function() playing[token] = true end,
					Cancel = function() playing[token] = nil end,
					Destroy = function() assert(not playing[token], "Tween destroyed without cancellation") end,
				}
			end,
		},
	}
	local env = {
		Instance = { new = create },
		CFrame = CFrame,
		Vector3 = Vector3,
		Color3 = { fromRGB = Vector3.new },
		UDim = { new = function(...) return { ... } end },
		UDim2 = { fromOffset = function(...) return { ... } end, fromScale = function(...) return { ... } end },
		TweenInfo = { new = function(...) return { ... } end },
		Enum = {
			Material = enumValues("Basalt CeramicTiles Cobblestone Concrete DiamondPlate Fabric ForceField Glass Grass Marble Metal Neon Rubber Slate SmoothPlastic Wood WoodPlanks"),
			PartType = enumValues("Block Ball Cylinder"),
			SurfaceType = enumValues("Smooth"),
			SurfaceGuiSizingMode = enumValues("PixelsPerStud"),
			NormalId = enumValues("Back Front Left Right"),
			Font = enumValues("GothamBold"),
			EasingStyle = enumValues("Sine"),
			EasingDirection = enumValues("InOut"),
		},
		game = { GetService = function(_, name) return assert(services[name], name) end },
		os = { clock = function() return clock end },
		script = { Parent = setmetatable({}, { __index = function(_, key) return key end }) },
	}
	local cache = {}
	function env.require(name)
		if not cache[name] then
			cache[name] = assert(factories[name], name)(env)
		end
		return cache[name]
	end
	local function advance(seconds)
		clock += seconds
		for callback in listeners do callback() end
	end
	return {
		floors = env.require("Floors"),
		instances = instances,
		create = create,
		advance = advance,
		root = root,
		player = activePlayer,
		assertClean = function()
			assert(not next(listeners), "A heartbeat callback survived cleanup")
			assert(not next(playing), "A tween survived cleanup")
		end,
	}
end

local function mission(id, flags, teamSize)
	local mock = runtime()
	local actions = {}
	local cleanups = {}
	local parent = mock.create("Folder")
	local progress, total, done = 0, 0, false
	local discoveries = {}
	local origin = Vector3.new(860, 115, 0)
	local members = { mock.player }
	for i = 2, teamSize or 1 do
		members[i] = { UserId = i, DisplayName = "Crew" .. i, Character = {}, root = { Position = Vector3.new(860, 118, -85), CFrame = CFrame.new(860, 118, -85) } }
	end
	local selectedPlayer = mock.player
	local reported
	local result = mock.floors.Build(id, {
		parent = parent,
		origin = origin,
		flags = flags or {},
		active = function(player) return not done and (player == nil or table.find(members, player) ~= nil) end,
		teamSize = function() return #members end,
		members = function() return members end,
		root = function(player) return if player == mock.player then mock.root else player.root end,
		status = function(message) assert(type(message) == "string") end,
		report = function(report) reported = report end,
		prompt = function(part, _, objectText, callback, range)
			assert(part.Anchored and part.Parent.Parent == parent, "Prompt target must be anchored on this map")
			assert(range == nil or (range > 0 and range <= 10), "Unexpected prompt range")
			assert(not actions[objectText], "Duplicate prompt label " .. objectText)
			local prompt = { Enabled = true }
			actions[objectText] = { prompt = prompt, callback = callback }
			return prompt
		end,
		progress = function(current, steps, hint)
			assert(current >= 0 and current <= steps and steps > 0 and type(hint) == "string", "Invalid progress update")
			progress, total = current, steps
		end,
		complete = function(message)
			assert(not done and progress == total and type(message) == "string", "Invalid completion")
			done = true
		end,
		discover = function(player, name, message)
			assert(player == mock.player and type(message) == "string", "Invalid discovery")
			discoveries[name] = true
		end,
		notice = function(message) assert(type(message) == "string") end,
		addCleanup = function(cleanup) table.insert(cleanups, cleanup) end,
		recover = function() error("Unexpected fallback recovery") end,
		bump = function(_, velocity) mock.lastBump = velocity end,
	})
	equal(result.model.Parent, parent, "model parent")
	equal(result.entry.Position.Y, origin.Y + 3.1, "entry height")
	assert(result.voidY < origin.Y)
	return {
		trigger = function(...)
			for _, name in { ... } do
				local action = assert(actions[name], "Missing action " .. name)
				assert(action.prompt.Enabled, "Disabled action " .. name)
				action.callback(selectedPlayer, action.prompt)
			end
		end,
		check = function(expected) equal(progress, expected, id .. " progress") end,
		select = function(index) selectedPlayer = members[index] end,
		leave = function(index) table.remove(members, index) end,
		respawn = function() mock.player.Character = {} end,
		report = function() return reported or result.report() end,
		availability = function(name, expected)
			local action = actions[name]
			equal(action and action.prompt.Enabled, expected, name .. " enabled")
		end,
		found = function(secret) assert(discoveries[secret], "Missing discovery " .. secret) end,
		advance = mock.advance,
		gravity = result.gravity,
		checkSweep = function()
			-- Run fixed small steps so the production cycle and collision checks advance together.
			for _ = 1, 160 do mock.advance(0.1) end
			for _, instance in mock.instances do
				if instance.Name == "Automated floor sweep" then
					for _ = 1, 180 do
						mock.root.Position = instance.CFrame.Position
						mock.root.CFrame = instance.CFrame
						mock.advance(0.1)
						if mock.lastBump then break end
					end
					assert(mock.lastBump and mock.lastBump.Magnitude > 0, "Sweep did not knock back player")
					return
				end
			end
			error("No sweep was built")
		end,
		close = function(expectedDone)
			equal(done, expectedDone, id .. " completed")
			for _, cleanup in cleanups do cleanup() end
			mock.assertClean()
		end,
	}
end

local market = mission("market")
market.trigger("Elevator power coupler")
market.check(0)
market.trigger("Energy cell 2", "Elevator power coupler")
market.check(0) -- Docks are locked until onboarding is complete.
market.trigger("Energy cell 1", "Elevator power coupler", "Misprinted label")
market.availability("Energy cell 1", false)
market.found("market_origin")
market.trigger("Energy cell 2", "Energy cell 3") -- Cannot carry two.
market.checkSweep() -- Collision must release the owned cargo.
market.trigger("Elevator power coupler")
market.check(1)
market.trigger("Energy cell 2", "Elevator power coupler", "Energy cell 3", "Elevator power coupler")
assert(market.report().hits > 0 and not market.report().ranked)
market.close(true)

local crew = mission("market", {}, 4)
crew.trigger("Energy cell 1", "Elevator power coupler", "Energy cell 2")
crew.select(2)
crew.trigger("Elevator power coupler")
crew.check(1) -- Another player cannot remotely install the carrier's cargo.
crew.trigger("Energy cell 3")
crew.select(3)
crew.trigger("Sweep safety brake")
crew.select(4)
crew.trigger("Stock landing switch")
crew.select(1)
crew.trigger("Stock relay dock")
crew.select(3)
crew.trigger("Energy cell 2", "Coupler relay dock")
crew.select(4)
crew.trigger("Energy cell 2", "Elevator power coupler")
crew.leave(2) -- Second carrier disconnects with the final cell.
crew.advance(0.2)
crew.select(1)
crew.trigger("Energy cell 3", "Elevator power coupler")
crew.close(true)

local respawned = mission("market", {}, 2)
respawned.trigger("Energy cell 1")
respawned.respawn()
respawned.advance(0.2)
respawned.trigger("Elevator power coupler")
respawned.check(0)
respawned.trigger("Energy cell 1", "Elevator power coupler")
assert(not respawned.report().success)
respawned.close(false)

local diner = mission("diner")
equal(diner.gravity, 78, "diner gravity target")
diner.trigger("Tomato station")
diner.check(0)
diner.trigger("Tomato", "Star toast", "Moon lime", "Malfunctioning terminal")
diner.found("diner_signal")
diner.trigger("Moon lime station", "Star toast station", "Tomato station")
diner.close(true)
local servicedDiner = mission("diner", { repair = true, artifact = true })
servicedDiner.availability("Tomato", nil)
servicedDiner.trigger("Tomato station", "Artifact socket")
servicedDiner.check(1)
servicedDiner.found("archive_cache")
servicedDiner.close(false)

local castle = mission("castle", { rescue = true })
castle.trigger("Moon")
castle.check(1)
castle.trigger("Crown")
castle.check(0)
castle.trigger("Crown shard", "Moon", "Comet", "Crown")
castle.found("castle_relic")
castle.close(true)

local arcade = mission("arcade", { repair = true, artifact = true })
arcade.check(1)
arcade.trigger("Diamond panel 2")
arcade.check(2)
arcade.advance(40)
arcade.check(1)
arcade.availability("Diamond panel 1", false)
arcade.availability("Diamond panel 2", true)
arcade.trigger("No high scores", "Artifact reader", "Diamond panel 3", "Diamond panel 2")
arcade.found("arcade_archivist")
arcade.found("archive_cache")
arcade.close(true)

local moon = mission("moon", { overclock = true })
equal(moon.gravity, 63, "moon gravity target")
moon.trigger("Selene transmitter", "Overclock valve")
moon.check(0)
moon.trigger("Fuse pack", "Signal relay", "Fuse pack socket", "Signal relay socket")
moon.check(2)
moon.trigger("Flight recorder", "Overclock valve", "Selene transmitter")
moon.found("moon_echo")
moon.trigger("Selene transmitter", "Transmission console")
moon.check(3)
moon.advance(1)
moon.trigger("Selene transmitter")
moon.advance(9)
moon.trigger("Transmission console")
moon.check(3)
moon.trigger("Gain control")
moon.advance(0.75)
moon.trigger("Selene transmitter", "Transmission console")
moon.close(true)
local servicedMoon = mission("moon", { repair = true })
servicedMoon.check(1)
servicedMoon.availability("Fuse pack", nil)
servicedMoon.trigger("Signal relay", "Signal relay socket", "Selene transmitter")
servicedMoon.advance(1)
servicedMoon.trigger("Selene transmitter", "Transmission console")
servicedMoon.close(true)

local crewMoon = mission("moon", { repair = true }, 4)
crewMoon.trigger("Signal relay", "Signal relay socket", "Selene transmitter")
crewMoon.advance(1)
crewMoon.trigger("Selene transmitter")
crewMoon.advance(4.1)
crewMoon.trigger("Transmission console")
crewMoon.check(2)
crewMoon.advance(1.9)
crewMoon.trigger("Selene transmitter", "Transmission console")
crewMoon.close(true)

local garden = mission("garden")
garden.trigger("Forgotten Garden")
garden.check(0)
garden.trigger("Garden water gate", "Forgotten Garden")
garden.close(true)
local rescuedGarden = mission("garden", { rescue = true })
rescuedGarden.availability("Garden water gate", nil)
rescuedGarden.trigger("Rescued Glimmer", "Forgotten Garden")
rescuedGarden.close(true)

local vault = mission("vault", { artifact = true })
vault.availability("The Missing Shelf", false)
vault.trigger("Catalog 1891", "Catalog 2203", "Catalog 2046")
vault.availability("The Missing Shelf", false)
vault.trigger("Catalog 1891", "Catalog 2046", "Catalog 2203", "The Missing Shelf", "Collector's Vault")
vault.found("vault_index")
vault.close(true)
local lockedVault = mission("vault")
lockedVault.availability("The Missing Shelf", nil)
lockedVault.trigger("Collector's Vault")
lockedVault.close(true)

local broken = mission("broken", { overclock = true })
broken.trigger("Core restart")
broken.check(0)
broken.trigger("Port breaker", "Starboard relay", "Overclock valve", "Core restart")
broken.close(true)
local servicedEngine = mission("broken", { repair = true })
servicedEngine.availability("Port breaker", nil)
servicedEngine.check(1)
servicedEngine.trigger("Starboard relay", "Core restart")
servicedEngine.close(true)

print("Floor smoke passed: five missions, three endings, recovery hazard, timer reset, branch modifiers, discoveries, cleanup")


