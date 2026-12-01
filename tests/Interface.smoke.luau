-- Exercises the real interface logic without a Studio renderer.
local function signal()
	local callbacks = {}
	return {
		Connect = function(_, callback)
			table.insert(callbacks, callback)
			return { Disconnect = function() end }
		end,
		Fire = function(_, ...)
			for _, callback in callbacks do
				callback(...)
			end
		end,
	}
end

local function vector2(x, y)
	return { X = x, Y = y }
end

local function udim(scale, offset)
	return { Scale = scale or 0, Offset = offset or 0 }
end

local function udim2(sx, ox, sy, oy)
	return { X = udim(sx, ox), Y = udim(sy, oy) }
end

local function color()
	return { Lerp = color }
end

local enum = setmetatable({}, {
	__index = function(self, key)
		local group = setmetatable({}, {
			__index = function(groupTable, name)
				local item = { Name = name }
				groupTable[name] = item
				return item
			end,
		})
		self[key] = group
		return group
	end,
})

local instances = {}
local function instance(class)
	local properties = {}
	local object = {
		Name = class,
		ClassName = class,
		Visible = true,
		Activated = signal(),
		AbsoluteSize = vector2(1280, 720),
		CanvasPosition = vector2(0, 0),
	}
	function object:IsA(target)
		return self.ClassName == target or (target == "GuiButton" and self.ClassName == "TextButton")
	end
	function object:GetPropertyChangedSignal(name)
		properties[name] = properties[name] or signal()
		return properties[name]
	end
	function object:GetChildren()
		local children = {}
		for _, candidate in instances do
			if candidate.Parent == self then
				table.insert(children, candidate)
			end
		end
		return children
	end
	function object:FindFirstChild(name, recursive)
		for _, child in self:GetChildren() do
			if child.Name == name then return child end
			if recursive then
				local nested = child:FindFirstChild(name, true)
				if nested then return nested end
			end
		end
		return nil
	end
	function object:FindFirstChildOfClass(target)
		for _, child in self:GetChildren() do
			if child.ClassName == target then return child end
		end
		return nil
	end
	function object:IsDescendantOf(target)
		local ancestor = self.Parent
		while ancestor do
			if ancestor == target then return true end
			ancestor = ancestor.Parent
		end
		return false
	end
	function object:Destroy()
		for _, child in self:GetChildren() do child:Destroy() end
		self.Parent = nil
	end
	table.insert(instances, object)
	return object
end

local sent, bindings = {}, {}
local events = { State = { OnClientEvent = signal() }, Profile = { OnClientEvent = signal() }, Notice = { OnClientEvent = signal() } }
events.Action = { FireServer = function(_, ...) table.insert(sent, { ... }) end }
events.WaitForChild = function(self, name) return assert(self[name], name) end
local modules = { WaitForChild = function(_, name) return name end }
local playerGui = instance("PlayerGui")
local guiService = {}
local input = { TouchEnabled = false, GetLastInputType = function() return enum.UserInputType.Gamepad1 end }
local startedPreview
local services = {
	Players = { LocalPlayer = { WaitForChild = function() return playerGui end } },
	ReplicatedStorage = { WaitForChild = function(_, name) return if name == "Shared" then modules else events end },
	RunService = { Heartbeat = signal() },
	Workspace = { GetServerTimeNow = function() return 120 end },
	SoundService = { FindFirstChild = function() return nil end },
	GuiService = guiService,
	UserInputService = input,
	ContextActionService = { BindAction = function(_, name, callback) bindings[name] = callback end },
	TweenService = {
		Create = function(_, object, _, props)
			return {
				Play = function()
					for key, value in props do object[key] = value end
				end,
				Cancel = function() end,
			}
		end,
	},
	MarketplaceService = {},
}
local cache = {
	Visuals = {
		start = function() return function() end end,
		preview = function(_, item)
			startedPreview = item.id
			return { Disconnect = function() end }
		end,
	},
}
local env = {
	game = { GetService = function(_, name) return assert(services[name], name) end },
	script = { Parent = modules },
	Enum = enum,
	Instance = { new = instance },
	Vector2 = { new = vector2, zero = vector2(0, 0) },
	Color3 = { new = color, fromRGB = color },
	ColorSequence = { new = function() end },
	UDim = { new = udim },
	UDim2 = {
		new = udim2,
		fromOffset = function(x, y) return udim2(0, x, 0, y) end,
		fromScale = function(x, y) return udim2(x, 0, y, 0) end,
	},
	TweenInfo = { new = function() end },
	task = { defer = function(callback) callback() end, delay = function() end },
}
env.require = function(name)
	if not cache[name] then cache[name] = assert(factories[name], name)(env) end
	return cache[name]
end
factories.Client(env)

local function find(parent, name)
	return assert(parent:FindFirstChild(name, true), "Missing " .. name)
end

local function findText(parent, label)
	for _, object in instances do
		if object.Text == label and object:IsDescendantOf(parent) then
			return object
		end
	end
	error("Missing text " .. label)
end

local function lastAction(action, id)
	local message = sent[#sent]
	assert(message[1] == action and message[2] == id, "Unexpected client action")
end

local function update(state)
	events.State.OnClientEvent:Fire(state)
end

local safe = find(playerGui, "Safe Canvas")
local plaque, dial = find(safe, "Objective Plaque"), find(safe, "Time Dial")
local rail = find(safe, "Terminal Shortcuts")
local vote = find(safe, "Memory Vote Dock")
local arrival = find(safe, "Destination Ticket")
local panel = find(safe, "Archive Panel")
lastAction("sync")
assert(rail.Visible and plaque.Size.X.Offset <= 366)
safe.AbsoluteSize = vector2(360, 740)
input.TouchEnabled = true
safe:GetPropertyChangedSignal("AbsoluteSize"):Fire()
assert(not rail.Visible and plaque.Size.X.Offset + dial.Size.X.Offset < 360)
local controls = find(safe, "Context Controls")
update({ phase = "Mission", title = "Zero-G Diner", objective = "Collect ingredients and deliver them", participating = true, floorNumber = "002", floorIndex = 4, floorCount = 4, current = 1, total = 3, deadline = 151 })
assert(arrival.Visible and findText(arrival, "Zero-G Diner") and findText(arrival, "NOW ARRIVING  /  002"))
assert(not find(controls, "Board").Visible and find(controls, "Menu").Visible)
assert(dial.Visible and not vote.Visible)
update({ phase = "Ending", title = "Collector's Vault", participating = true, floorIndex = 4, floorCount = 4 })
assert(findText(plaque, "FINAL DESTINATION"))

local voteState = {
	phase = "Vote", participating = true, deadline = 134,
	choices = {
		{ id = "rescue", label = "Rescue the creature", description = "Help it stabilize the crossing", theme = "compassion" },
		{ id = "shortcut", label = "Take the service route", description = "Skip the next crossing", theme = "risk" },
	},
}
update(voteState)
assert(not arrival.Visible)
assert(vote.Visible and not dial.Visible and not panel.Parent.Visible)
find(vote, "rescue").Activated:Fire()
lastAction("vote", "rescue")
voteState.myVote = "rescue"
update(voteState)
assert(find(find(vote, "rescue"), "Entry Arrow").Text == "✓")
find(controls, "Board").Activated:Fire()
assert(guiService.SelectedObject.Name == "rescue")
bindings.ElevatorMenuBack(nil, enum.UserInputState.Begin)
assert(guiService.SelectedObject == nil)

update({
	phase = "Results", participating = true,
	summary = {
		ending = "vault", endingSuccess = true, tokens = 188,
		floors = { { name = "The Moon Station", success = true } },
		choices = { { label = "Rescue the creature", theme = "compassion" } },
	},
})
assert(not vote.Visible and dial.Visible and panel.Parent.Visible)
assert(not panel:FindFirstChild("01  /  The Moon Station", true))
find(panel, "Route details").Activated:Fire()
assert(find(panel, "01  /  The Moon Station"))
find(panel, "Memory details").Activated:Fire()
assert(find(panel, "Rescue the creature"))
find(panel, "Board the next journey").Activated:Fire()
lastAction("ready")
assert(not panel.Parent.Visible)

events.Notice.OnClientEvent:Fire("@boutique")
lastAction("shop")
find(panel, "Spark Runner").Activated:Fire()
lastAction("preview", "sparkRunner")
assert(startedPreview == "sparkRunner")
find(panel, "Close").Activated:Fire()
find(controls, "Menu").Activated:Fire()
find(panel, "Journal").Activated:Fire()
assert(find(panel, "Routes"))
find(panel, "Discoveries").Activated:Fire()
assert(findText(panel, "Sealed journal page"))
find(panel, "Collection").Activated:Fire()
assert(find(panel, "No records yet"))
find(panel, "Close").Activated:Fire()
events.Notice.OnClientEvent:Fire("@showroom")
find(panel, "Your personal cabin").Activated:Fire()
lastAction("showroom", "enter")

print("Interface navigation, responsive geometry, vote and result smoke checks passed (mock services).")
