-- The bundle supplies the production World and ArtDirection modules. These doubles only
-- model the translations and property changes needed for the spatial and contract checks.
local vector, frame = {}, {}
local function vectorAt(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) }, vector)
end
function vector.__add(a, b)
	return vectorAt(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
function vector.__sub(a, b)
	return vectorAt(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
function vector.__mul(a, scale)
	return vectorAt(a.X * scale, a.Y * scale, a.Z * scale)
end
function vector.__div(a, scale)
	return a * (1 / scale)
end
local function frameAt(x, y, z)
	local position = if type(x) == "table" then x else vectorAt(x or 0, y or 0, z or 0)
	return setmetatable({ Position = position }, frame)
end
function frame.__mul(a, b)
	return frameAt(a.Position + b.Position)
end
function frame.__add(a, offset)
	return frameAt(a.Position + offset)
end

local instances = {}
local function new(class)
	local initial = { ClassName = class }
	if class == "Part" or class == "SpawnLocation" then
		initial.CanCollide, initial.CanTouch, initial.CanQuery, initial.CastShadow = true, true, true, true
	end
	local object = setmetatable(initial, {
		__index = function(self, name)
			if name == "Position" and rawget(self, "CFrame") then
				return self.CFrame.Position
			end
		end,
	})
	table.insert(instances, object)
	return object
end

local function enumValues(words)
	local values = {}
	for word in string.gmatch(words, "%S+") do
		values[word] = word
	end
	return setmetatable(values, { __index = function(_, key) error("Unexpected mock enum value " .. key) end })
end

local cancelled = 0
local shared = { WaitForChild = function(_, name) return name end }
local services = {
	Lighting = {}, SoundService = {},
	ReplicatedStorage = { WaitForChild = function() return shared end },
	TweenService = {
		Create = function(_, object, _, goal)
			return {
				Play = function()
					for key, value in goal do object[key] = value end
				end,
				Cancel = function() cancelled += 1 end,
			}
		end,
	},
}
local game = { GetService = function(_, name) return assert(services[name], name) end }
local Color3 = { fromRGB = vectorAt }
local Vector3 = { new = vectorAt, zAxis = vectorAt(0, 0, 1) }
local CFrame = { new = frameAt, lookAt = frameAt, Angles = function() return frameAt() end }
local function values(...) return { ... } end
local Enum = {
	Material = enumValues("Slate Marble Metal Glass Fabric Wood Neon SmoothPlastic DiamondPlate CorrodedMetal Granite"),
	SurfaceType = enumValues("Smooth"), PartType = enumValues("Cylinder"),
	NormalId = enumValues("Left Front Back Bottom"), SurfaceGuiSizingMode = enumValues("FixedSize"),
	Font = enumValues("GothamBold Bodoni"), EasingStyle = enumValues("Sine Quart"), EasingDirection = enumValues("InOut"),
}
local art = createArtDirection(Color3)
local function mockRequire(name)
	assert(name == "ArtDirection", name)
	return art
end
local function mockTypeof(value)
	return if getmetatable(value) == frame then "CFrame" else type(value)
end
local world = loadWorld(game, mockRequire, { new = new }, { new = values }, Vector3, CFrame,
	{ fromScale = values, fromOffset = values }, Enum, { new = values }, Color3, mockTypeof)

local function assertPosition(v, x, y, z, label)
	assert(v.X == x and v.Y == y and v.Z == z, label .. " moved")
end

local function crosses(center, width, low, high)
	return center + width / 2 > low and center - width / 2 < high
end

local parent = new("Folder")
local terminal = world.Create(parent)
assertPosition(terminal.spawn.Position, 0, 3.5, 22, "Terminal spawn")
assertPosition(terminal.cabin.Position, 0, 3.5, -24, "Cabin spawn")
assertPosition(terminal.boutique.Position, -26, 1.7, -4, "Boutique prompt")
assertPosition(terminal.showroom.Position, 26, 1.7, -4, "Showroom prompt")
assertPosition(terminal.vip.Position, 26, 1.7, 15, "VIP terminal prompt")
assertPosition(terminal.call.Position, 11, 3.7, -14, "Boarding call")
terminal.display("FLOOR  002")

local doors, crystal = {}
local registers, practicals, shadows = 0, 0, 0
for _, item in instances do
	if item.Name == "Elevator door" then
		table.insert(doors, item)
	elseif item.Name == "Suspended memory crystal" then
		crystal = item
	end
	if item.Text == "FLOOR  002" then
		registers += 1
	end
	if item.ClassName == "SpotLight" or item.ClassName == "PointLight" then
		practicals += 1
		if item.Shadows then shadows += 1 end
	end
end
assert(registers == 2, "The cabin and concourse registers should match")
assert(practicals == 9 and shadows == 1, "The Terminal exceeded its practical-light budget")
assert(#doors == 2 and crystal, "Missing lift components")

terminal.doors(false, 0.75)
for _, door in doors do
	assert(math.abs(door.Position.X) == 3.8 and door.CanCollide, "A closed leaf must meet the seam")
end
terminal.doors(true, 0.7)
for _, door in doors do
	assert(math.abs(door.Position.X) == 11, "An open leaf must retract to its jamb")
end
assert(cancelled == 2, "New door movement should cancel prior tweens")
for _, item in instances do
	if item.ClassName ~= "Part" then
		continue
	end
	if not item.CanCollide then
		assert(not item.CanTouch and not item.CanQuery and not item.CastShadow, "Decor has gameplay or shadow cost: " .. item.Name)
	else
		local p, s = item.Position, item.Size
		local obstructs = crosses(p.X, s.X, -7.1, 7.1) and crosses(p.Y, s.Y, 0.23, 13.1) and crosses(p.Z, s.Z, -19, -12.9)
		assert(not obstructs, "The open gate aperture is obstructed by " .. item.Name)
	end
end

for _, theme in { "compassion", "discovery", "risk", "neutral" } do
	terminal.memory(theme)
	assert(crystal.Color == art.Memory[theme], "Memory palette was not applied")
end

local vip, exit = world.VIP(parent)
assertPosition(vip.Position, -420, 43.5, 47, "VIP spawn")
assertPosition(exit.Position, -420, 41.75, 54, "VIP exit")
for slot, theme in { "", "rusted", "retroMotel" } do
	local room, spawn, control = world.Showroom(parent, slot, "Test", theme, { light = "warm", decor = slot }, "Test souvenir")
	assert(room.Parent == parent, "Showroom model parent")
	assertPosition(spawn.Position, -260 - slot * 72, 43.5, -68, "Showroom spawn")
	assertPosition(control.Position, -260 - slot * 72, 41.8, -63.5, "Showroom exit")
end
print("World smoke passed: gate clearance, door motion, registers, memory colors, room anchors, decor flags, and practical-light budget")
