local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ArtDirection = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArtDirection"))

local World = {}
local V = Vector3.new
local C = Color3.fromRGB
local F = CFrame.new
local palette = ArtDirection.Palette
local brass, ivory = palette.brass, palette.ivory
local midnight, navy = palette.midnight, palette.raised
local stone, oxblood = C(66, 78, 98), C(110, 61, 72)
local bronze, patina = C(107, 79, 49), palette.patina
local warmGlass, coolGlass = C(255, 225, 174), C(145, 189, 215)
local cabin = V(0, 0, -28)
local materials = Enum.Material
local memoryColors = ArtDirection.Memory

function World.Part(parent, name, size, position, color, material, decoration)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = if typeof(position) == "CFrame" then position else F(position)
	part.Anchored = true
	part.Color = color
	part.Material = material or materials.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanTouch = false
	if decoration then
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
	end
	part.Parent = parent
	return part
end

local part = World.Part

local function detail(parent, name, size, position, color, material)
	return part(parent, name, size, position, color, material, true)
end

local function group(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function surfaceGui(adornee, face, width, height, distance)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(width, height)
	gui.LightInfluence = 0
	gui.MaxDistance = distance
	gui.Parent = adornee
	return gui
end

function World.Sign(adornee, text, color, face, font)
	local width = math.clamp(math.round(120 * adornee.Size.X / adornee.Size.Y), 110, 760)
	local gui = surfaceGui(adornee, face, width, 120, 95)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0.04, 0.08)
	label.Size = UDim2.fromScale(0.92, 0.84)
	label.Font = font or Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = gui
	return label
end

local function plaque(parent, name, position, width, height, text, tint, font)
	local back = detail(parent, name .. " brass edge", V(width + 0.25, height + 0.22, 0.11), position, brass, materials.Metal)
	local plate = detail(parent, name, V(width, height, 0.14), back.Position + V(0, 0, 0.07), midnight, materials.SmoothPlastic)
	return World.Sign(plate, text, tint or ivory, nil, font)
end

local function disc(parent, name, position, diameter, depth, color, material, upright)
	local rotation = if upright then CFrame.Angles(0, math.pi / 2, 0) else CFrame.Angles(0, 0, math.pi / 2)
	local shape = detail(parent, name, V(depth, diameter, diameter), F(position) * rotation, color, material)
	shape.Shape = Enum.PartType.Cylinder
	return shape
end

local function beam(parent, name, a, b, thickness, color, material)
	local middle = (a + b) / 2
	return detail(parent, name, V(thickness, thickness, (a - b).Magnitude), CFrame.lookAt(middle, b, Vector3.zAxis), color, material)
end

local function light(partWithLight, color, range, brightness, face, shadows)
	local source = Instance.new(if face then "SpotLight" else "PointLight")
	if face then
		source.Face = face
		source.Angle = 100
	end
	source.Color = color
	source.Range = range
	source.Brightness = brightness
	source.Shadows = shadows == true
	source.Parent = partWithLight
	return source
end

local function room(parent, title, origin, width, depth, height, wall)
	local model = group(parent, title)
	part(model, "Stone slab", V(width, 1, depth), origin + V(0, -0.5, 0), stone, materials.Marble)
	part(model, "Coffered roof", V(width, 1, depth), origin + V(0, height, 0), midnight, materials.Slate)
	for _, side in ipairs({ -1, 1 }) do
		part(model, "Side wall", V(1, height, depth), origin + V(side * width / 2, height / 2, 0), wall, materials.Slate)
		part(model, "End wall", V(width, height, 1), origin + V(0, height / 2, side * depth / 2), wall, materials.Slate)
		detail(model, "Side baseboard", V(0.45, 2.65, depth - 1.1), origin + V(side * (width / 2 - 0.65), 1.33, 0), midnight, materials.Marble)
		detail(model, "Satin brass skirting", V(0.15, 0.15, depth - 1.1), origin + V(side * (width / 2 - 0.91), 2.69, 0), brass, materials.Metal)
	end
	return model
end

local function meridian(parent, position, scale, color)
	disc(parent, "Meridian dial rim", position, 4.8 * scale, 0.24 * scale, brass, materials.Metal, true)
	disc(parent, "Meridian black dial", position + V(0, 0, 0.17 * scale), 4.26 * scale, 0.18 * scale, midnight, materials.SmoothPlastic, true)
	for column = -1, 1 do
		local height = if column == 0 then 2.45 else 1.68
		detail(parent, "Meridian ray", V(0.19 * scale, height * scale, 0.12 * scale), position + V(column * 0.6 * scale, (height - 2.15) * 0.5 * scale, 0.31 * scale), color, materials.Metal)
	end
end

local function sofa(parent, position, depth, side, fabric)
	part(parent, "Sofa plinth", V(3.75, 0.6, depth), position + V(0, 0.3, 0), bronze, materials.Metal)
	part(parent, "Velvet bench", V(4.15, 0.9, depth), position + V(0, 1.02, 0), fabric, materials.Fabric)
	part(parent, "Upholstered backrest", V(0.75, 2.0, depth), position + V(side * 1.7, 2.26, 0), fabric, materials.Fabric)
	for _, endSign in ipairs({ -1, 1 }) do
		detail(parent, "Soft armrest", V(3.35, 0.48, 0.54), position + V(0, 1.78, endSign * (depth / 2 - 0.36)), fabric, materials.Fabric)
		detail(parent, "Seat piping", V(0.1, 0.11, depth - 0.5), position + V(-side * 2.08, 1.39, 0), brass, materials.Metal)
	end
end

local function pendant(parent, position, diameter, color, range, brightness, shadows)
	disc(parent, "Pendant canopy", position + V(0, 1.52, 0), diameter * 0.35, 0.42, bronze, materials.Metal)
	detail(parent, "Pendant stem", V(0.11, 1.56, 0.11), position + V(0, 0.74, 0), brass, materials.Metal)
	disc(parent, "Satin shade", position, diameter, 0.4, bronze, materials.Metal)
	local glass = disc(parent, "Opal shade", position - V(0, 0.25, 0), diameter * 0.89, 0.28, color, materials.Neon)
	light(glass, color, range, brightness, Enum.NormalId.Left, shadows)
end

local function floorInlays(lobby)
	local floor = group(lobby, "Terrazzo and boarding path")
	for _, side in ipairs({ -1, 1 }) do
		for lane = 1, 3 do
			local x = side * (12 + (lane - 1) * 12.7)
			for row = 0, 5 do
				detail(floor, "Large aggregate slab", V(12.5, 0.06, 13.5), V(x, 0.032, -35 + row * 13.7), if (lane + row) % 2 == 0 then stone else navy, materials.Marble)
			end
		end
		detail(floor, "Brass line", V(0.14, 0.05, 48), V(side * 5.32, 0.084, 4), brass, materials.Metal)
		detail(floor, "Outer floor trim", V(0.1, 0.05, 47), V(side * 7.6, 0.075, 3.5), bronze, materials.Metal)
		detail(floor, "Terminal pilaster base line", V(0.2, 0.05, 81), V(side * 45.75, 0.06, 0), bronze, materials.Metal)
	end
	detail(floor, "Oxblood boarding runner", V(10.5, 0.065, 48), V(0, 0.067, 4), oxblood, materials.Fabric)
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ 12, -1, -13 }) do
			local step = F(side * 5.88, 0.10, z) * CFrame.Angles(0, math.rad(side * 24), 0)
			detail(floor, "Boarding route brass inlay", V(0.18, 0.03, 1.3), step, brass, materials.Metal)
		end
	end
	disc(floor, "Arrival medallion rim", V(0, 0.11, 21), 8.1, 0.06, brass, materials.Metal)
	disc(floor, "Arrival medallion stone", V(0, 0.15, 21), 7.55, 0.06, midnight, materials.Marble)
	for i = -1, 1 do
		detail(floor, "Arrival medallion ray", V(0.19, 0.05, if i == 0 then 4.2 else 2.8), V(i * 0.66, 0.19, 21.3), brass, materials.Metal)
	end
end

local function sideGalleries(lobby)
	local galleries = group(lobby, "Terminal galleries")
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 47.75
		for _, z in ipairs({ -27, 0, 27 }) do
			detail(galleries, "Recessed lacquer bay", V(1.8, 18, 21.6), V(x, 12.15, z), navy, materials.Slate)
			detail(galleries, "Recessed blind transom", V(0.2, 3.3, 17.5), V(x - side * 0.95, 18, z), midnight, materials.Glass)
			for _, wing in ipairs({ -1, 1 }) do
				detail(galleries, "Splayed bay pier", V(2.4, 20.8, 1.9), V(x - side * 0.65, 12.3, z + wing * 10.25), midnight, materials.Marble)
				detail(galleries, "Brass pier pinstripe", V(0.16, 17.9, 0.25), V(x - side * 1.93, 12.5, z + wing * 10.25), brass, materials.Metal)
			end
			detail(galleries, "Stepped bay crown", V(2.65, 0.8, 24), V(x - side * 0.25, 22, z), bronze, materials.Metal)
		end
		for _, z in ipairs({ -23, 22 }) do
			sofa(galleries, V(side * 39, 0, z), 11.5, side, oxblood)
			local tableTop = part(galleries, "Agate table", V(3.8, 2.15, 3.8), V(side * 39, 1.08, z + 8), midnight, materials.Marble)
			detail(galleries, "Satin table rim", V(4.15, 0.16, 4.15), tableTop.Position + V(0, 1.05, 0), brass, materials.Metal)
		end
	end

	local ceiling = group(lobby, "Ceiling coffer")
	for _, x in ipairs({ -19, 19 }) do
		detail(ceiling, "Coffer rim", V(0.75, 0.4, 80), V(x, 23.9, 1), bronze, materials.Metal)
		detail(ceiling, "Indirect opal light strip", V(0.38, 0.18, 76), V(x, 23.61, 1), warmGlass, materials.Neon)
	end
	for _, z in ipairs({ -24, -1, 20, 39 }) do
		detail(ceiling, "Long ceiling lintel", V(87, 0.65, 0.95), V(0, 23.8, z), navy, materials.Slate)
	end
	for _, z in ipairs({ 1, 25 }) do
		pendant(ceiling, V(0, 22.55, z), 8.6, warmGlass, 38, 3.0, z == 1)
	end
end

local function terminalWindows(lobby)
	local horizon = group(lobby, "Midnight clerestory")
	local towerHeights = { 4.6, 3.7, 5.8, 2.6, 4.4 }
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 29.3
		detail(horizon, "Marble window case", V(21.1, 16.5, 0.9), V(x, 13.1, -42.98), navy, materials.Marble)
		detail(horizon, "Window brass inner frame", V(19.45, 15.05, 0.28), V(x, 13.1, -42.43), bronze, materials.Metal)
		detail(horizon, "Midnight glass", V(18.95, 14.61, 0.17), V(x, 13.1, -42.27), C(30, 47, 77), materials.Glass)
		disc(horizon, "Distant moon", V(x - side * 3.68, 16.22, -42.12), 3.65, 0.055, C(142, 156, 183), materials.SmoothPlastic, true)
		for i, height in ipairs(towerHeights) do
			local offset = -6.3 + i * 2.8
			local tower = V(x + side * offset, 5.95 + height / 2, -42.13)
			detail(horizon, "Distant terminal silhouette", V(2.8, height, 0.055), tower, midnight, materials.SmoothPlastic)
			detail(horizon, "Distant terminal crown", V(1.7, 0.39, 0.056), tower + V(0, height / 2 + 0.18, 0), midnight, materials.SmoothPlastic)
			detail(horizon, "Night glimmer", V(0.16, 0.16, 0.06), V(x + side * (offset + 0.8), 14 + (i * 17 % 7) * 0.69, -42.12), coolGlass, materials.SmoothPlastic)
		end
		for _, column in ipairs({ -1, 0, 1 }) do
			detail(horizon, "Brass window mullion", V(0.2, 14.7, 0.17), V(x + column * 4.82, 13.1, -42.07), bronze, materials.Metal)
		end
		detail(horizon, "Brass window crossbar", V(19.0, 0.23, 0.18), V(x, 17.8, -42.07), bronze, materials.Metal)
	end
end

local function deskBay(parent, title, subhead, position, color, stock)
	local bay = group(parent, title)
	local x, z = position.X, position.Z
	local desk = part(bay, title .. " interaction", V(15, 3.4, 4), V(x, 1.7, z), navy, materials.Marble)
	detail(bay, "Counter top", V(15.25, 0.22, 4.35), V(x, 3.5, z), stone, materials.Marble)
	detail(bay, "Toe kick", V(13.75, 0.18, 0.07), V(x, 0.32, z + 2.04), bronze, materials.Metal)
	detail(bay, "Satin counter rail", V(14.9, 0.12, 0.13), V(x, 3.29, z + 2.06), brass, materials.Metal)
	for _, side in ipairs({ -1, 1 }) do
		detail(bay, "Reeded outer upright", V(1.45, 8.35, 0.85), V(x + side * 7.9, 4.2, z - 2.66), midnight, materials.Marble)
		detail(bay, "Counter transom edge", V(0.16, 7.3, 0.13), V(x + side * 7.9, 4.45, z - 2.16), brass, materials.Metal)
	end
	detail(bay, "Lacquered shop back", V(15.5, 7.5, 0.55), V(x, 3.78, z - 2.75), if stock then oxblood else navy, materials.SmoothPlastic)
	plaque(bay, "Shop transom", V(x, 7.4, z - 2.25), 14.7, 1.45, title, ivory)
	plaque(bay, "Catalog subhead", V(x, 6.12, z - 2.3), 11.2, 0.82, subhead, color)
	local practical = detail(bay, "Counter hood", V(12.8, 0.23, 0.48), V(x, 5.56, z - 1.82), warmGlass, materials.Neon)
	light(practical, if color == patina then C(161, 228, 213) else warmGlass, 23, 3.1)
	if stock then
		for index, offset in ipairs({ -4.2, 0, 4.2 }) do
			local center = V(x + offset, 3.73, z + 0.03)
			detail(bay, "Display block", V(2.65, 0.28, 2.1), center, bronze, materials.Metal)
			local sample = detail(bay, "Archive specimen " .. index, V(0.82, 0.98 + index * 0.25, 0.83), F(center + V(0, 0.87, 0)) * CFrame.Angles(0.32, 0.42, -0.19), if index == 2 then patina else brass, materials.Metal)
			sample.Reflectance = 0.09
			local glazing = detail(bay, "Display case glazing", V(2.58, 1.9, 2.05), center + V(0, 1.05, 0), coolGlass, materials.Glass)
			glazing.Transparency = 0.82
		end
	end
	return desk
end

local function doorEngraving(door, side, reverse)
	local face = if reverse then Enum.NormalId.Front else Enum.NormalId.Back
	local gui = surfaceGui(door, face, 220, 400, 85)
	gui.LightInfluence = 0.46
	local seam = if (side < 0) ~= reverse then 201 else 19
	local outward = if seam == 201 then -1 else 1

	local function line(name, x1, y1, x2, y2, width, color)
		local dx, dy = x2 - x1, y2 - y1
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = color
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
		frame.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), width)
		frame.Rotation = math.deg(math.atan2(dy, dx))
		frame.Parent = gui
	end

	line("Drawn brass edge", seam, 27, seam, 376, 2, brass)
	for i = 1, 3 do
		local edge = seam + outward * (32 + i * 40)
		local base = 312 + i * 17
		local crest = 85 + i * 23
		line("Fluted engraving", edge, base, edge, crest, 3, if i == 1 then brass else bronze)
		line("Meridian chevron", edge, crest, seam, 35 + i * 21, 3, brass)
	end
	line("Lower guard", seam, 364, seam + outward * 160, 364, 2, bronze)
end

local function heroElevator(lobby)
	local lift = group(lobby, "Meridian lift")
	local interior = group(lift, "Lacquered cabin")
	local facade = group(lift, "Stepped proscenium")
	local doors, shut = {}, {}
	for _, side in ipairs({ -1, 1 }) do
		part(interior, "Car wall", V(1, 14, 23), cabin + V(side * 11, 7, 0), navy, materials.SmoothPlastic)
		part(facade, "Car fascia", V(5, 14, 1), cabin + V(side * 10.1, 7, 11.4), midnight, materials.Metal)
		detail(facade, "Outer marble tower", V(4.5, 19.5, 2.7), cabin + V(side * 12.28, 9.75, 11.6), navy, materials.Marble)
		detail(facade, "Middle satin surround", V(1.6, 17.3, 2.1), cabin + V(side * 9.4, 8.65, 11.73), bronze, materials.Metal)
		detail(facade, "Inner brass surround", V(0.87, 15.1, 1.9), cabin + V(side * 8.1, 7.55, 11.76), brass, materials.Metal)
		for flute = 1, 3 do
			detail(facade, "Cannelure", V(0.22, 14.7, 0.18), cabin + V(side * (10.61 + flute * 0.74), 8.9, 13.05), if flute == 1 then brass else bronze, materials.Metal)
		end
		local opal = detail(facade, "Opal jamb lamp", V(0.24, 10.2, 0.15), cabin + V(side * 8.57, 8.1, 12.78), warmGlass, materials.Neon)
		for step = 0, 2 do
			local x = side * (11.2 + step * 0.85)
			detail(facade, "Crown opal fin", V(0.36, 3.6 - step * 0.82, 0.32), cabin + V(x, 18.2 - step * 0.41, 13.22), warmGlass, materials.Neon)
		end
		light(opal, warmGlass, 27, 2.0)
		shut[side] = F(cabin + V(side * 3.8, 6.9, 11.4))
		local door = part(facade, "Elevator door", V(7.6, 13.8, 0.7), shut[side], C(101, 83, 64), materials.Metal)
		doors[side] = door
		doorEngraving(door, side, false)
		doorEngraving(door, side, true)

		detail(interior, "Car skirting", V(0.31, 2.15, 22), cabin + V(side * 10.38, 1.08, 0), midnight, materials.Marble)
		detail(interior, "Car handrail", V(0.19, 0.21, 19), cabin + V(side * 10.22, 3.45, -0.8), brass, materials.Metal)
		for _, z in ipairs({ -8.3, -2.75, 2.8, 8.35 }) do
			detail(interior, "Lacquer panel", V(0.19, 8.2, 5.18), cabin + V(side * 10.34, 7.25, z), oxblood, materials.Wood)
			detail(interior, "Opal reading lens", V(0.2, 0.52, 2.7), cabin + V(side * 10.18, 10.44, z), warmGlass, materials.Neon)
			detail(interior, "Reading lens sill", V(0.28, 0.14, 3.1), cabin + V(side * 10.16, 10.12, z), brass, materials.Metal)
			detail(interior, "Satin panel divider", V(0.22, 8.6, 0.1), cabin + V(side * 10.22, 7.15, z + 2.55), bronze, materials.Metal)
		end
	end

	for tier, width in ipairs({ 27, 24.2, 21.4 }) do
		detail(facade, "Stepped cornice", V(width, 0.78, 2.9), cabin + V(0, 17.9 + tier * 0.79, 11.7), if tier % 2 == 0 then bronze else navy, materials.Marble)
	end
	detail(facade, "Black display plinth", V(17, 2.9, 1.9), cabin + V(0, 15.92, 11.65), midnight, materials.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 12.4
		detail(facade, "Pilaster brass foot", V(4.6, 0.55, 2.85), cabin + V(x, 0.28, 11.64), bronze, materials.Metal)
		detail(facade, "Pilaster capital", V(4.8, 0.44, 2.85), cabin + V(x, 17.25, 11.64), brass, materials.Metal)
		detail(facade, "Opal capital inset", V(2.25, 0.14, 0.11), cabin + V(x, 17.25, 13.1), warmGlass, materials.Neon)
	end
	local display = plaque(facade, "Departure board", cabin + V(0, 15.85, 12.67), 15.6, 1.52, "DEPARTURES", ivory)
	meridian(facade, cabin + V(0, 20.06, 13.25), 0.93, brass)
	for _, side in ipairs({ -1, 1 }) do
		for i = 1, 4 do
			local base = cabin + V(side * (2.5 + i * 0.55), 19.02 + i * 0.23, 13.3)
			beam(facade, "Gilded sunrise wing", base, base + V(side * (1.8 + i * 0.57), 0.45 + i * 0.22, 0), 0.13, brass, materials.Metal)
		end
	end
	plaque(facade, "Terminal wordmark", cabin + V(0, 23.12, 12.55), 26.3, 1.38, "THE LAST ELEVATOR", ivory, Enum.Font.Bodoni)

	part(interior, "Car back", V(22, 14, 1), cabin + V(0, 7, -11), navy, materials.Marble)
	part(interior, "Car ceiling", V(22, 1, 23), cabin + V(0, 14, 0), midnight, materials.Slate)
	part(interior, "Car platform", V(22, 0.15, 23), cabin + V(0, 0.1, 0), oxblood, materials.Marble)
	detail(interior, "Flush metal threshold", V(15.5, 0.045, 2.1), cabin + V(0, 0.21, 11.35), bronze, materials.DiamondPlate)
	for _, side in ipairs({ -1, 1 }) do
		detail(interior, "Car floor inlay", V(0.18, 0.045, 20), cabin + V(side * 7.78, 0.202, -0.2), brass, materials.Metal)
		detail(interior, "Ceiling relief", V(1.4, 0.3, 18.8), cabin + V(side * 6.8, 13.35, 0), bronze, materials.Metal)
	end
	pendant(interior, cabin + V(0, 12.05, 1.8), 6.2, warmGlass, 21, 1.65, false)
	local inner = plaque(interior, "Cabin register", cabin + V(0, 11.83, -10.24), 13.75, 1.24, "TERMINAL", ivory)

	local call = part(facade, "Elevator Call", V(1.4, 2.1, 0.8), V(11, 3.7, -14), midnight, materials.Metal)
	disc(facade, "Boarding call lens", V(11, 3.84, -13.54), 0.44, 0.14, patina, materials.Neon, true)
	plaque(facade, "Boarding call instruction", V(11, 5.3, -13.51), 1.42, 0.63, "CALL", ivory)
	return interior, doors, shut, display, inner, call
end

local function memoryCore(interior)
	local memory = group(interior, "Memory Core")
	local center = cabin + V(0, 6.7, -8.95)
	disc(memory, "Black stone instrument mount", center - V(0, 0, 1.32), 8.0, 0.23, midnight, materials.Marble, true)
	disc(memory, "Brass stabilizer flange", center - V(0, 0, 1.15), 6.66, 0.14, bronze, materials.Metal, true)
	disc(memory, "Recessed instrument face", center - V(0, 0, 1.02), 6.16, 0.16, navy, materials.SmoothPlastic, true)
	for index = 1, 12 do
		local angle = index * math.pi / 6
		local axis = V(math.cos(angle), math.sin(angle), 0)
		beam(memory, "Gauge index", center + axis * 2.58 - V(0, 0, 0.88), center + axis * 2.92 - V(0, 0, 0.88), 0.12, brass, materials.Metal)
	end
	for _, side in ipairs({ -1, 1 }) do
		local a = center + V(side * 2.92, -0.8, 0.1)
		local b = center + V(side * 1.1, 2.58, 0.3)
		local c = center + V(side * 0.42, 3.18, -0.32)
		beam(memory, "Core suspension yoke", a, b, 0.22, bronze, materials.Metal)
		beam(memory, "Core suspension tip", b, c, 0.18, brass, materials.Metal)
	end
	local baseFrame = F(center) * CFrame.Angles(math.rad(28), math.rad(20), math.rad(45))
	local prism = detail(memory, "Suspended memory crystal", V(1.62, 1.62, 1.62), baseFrame, memoryColors.neutral, materials.Neon)
	local source = light(prism, memoryColors.neutral, 13, 1.13)
	local dial = detail(memory, "Memory signal", V(5.8, 0.77, 0.2), center + V(0, -3.9, -1), midnight, materials.SmoothPlastic)
	local readout = World.Sign(dial, "MEMORY CORE / STANDING BY", ivory)
	local previous = "neutral"
	local turns = { neutral = 0, compassion = -17, discovery = 16, risk = 34 }
	return function(theme)
		local hue = memoryColors[theme]
		if not hue or previous == theme then
			return
		end
		previous = theme
		local text = if theme == "neutral" then "STANDING BY" else string.upper(theme)
		readout.Text = "MEMORY CORE / " .. text
		readout.TextColor3 = hue
		local pose = baseFrame * CFrame.Angles(0, math.rad(turns[theme]), math.rad(turns[theme] * 0.55))
		TweenService:Create(prism, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = pose, Color = hue }):Play()
		TweenService:Create(source, TweenInfo.new(0.55, Enum.EasingStyle.Sine), { Color = hue }):Play()
		TweenService:Create(source, TweenInfo.new(0.48, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), { Brightness = 1.7 }):Play()
	end
end

function World.Create(parent)
	local terminal = ArtDirection.Scenes.terminal
	Lighting.ClockTime = terminal.clock
	Lighting.Ambient = terminal.lighting.Ambient
	Lighting.OutdoorAmbient = terminal.lighting.OutdoorAmbient
	Lighting.Brightness = terminal.lighting.Brightness
	Lighting.ExposureCompensation = terminal.lighting.ExposureCompensation
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.55
	local audio = Instance.new("SoundGroup")
	audio.Name = "ElevatorAudio"
	audio.Parent = SoundService

	local lobby = room(parent, "The Terminal", V(0, 0, 0), 100, 88, 25, midnight)
	floorInlays(lobby)
	sideGalleries(lobby)
	terminalWindows(lobby)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Terminal Arrival"
	spawn.Size = V(8, 1, 8)
	spawn.Position = V(0, -0.5, 22)
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.CastShadow = false
	spawn.Parent = lobby

	local interior, doors, shut, display, inner, call = heroElevator(lobby)
	local memory = memoryCore(interior)
	local boutique = deskBay(lobby, "THE ARCHIVE BOUTIQUE", "RELICS AND ATTIRE", V(-26, 0, -4), brass, true)
	local showroom = deskBay(lobby, "PERSONAL SHOWROOMS", "PRIVATE COLLECTIONS", V(26, 0, -4), patina)
	local vip = deskBay(lobby, "EXPLORERS’ LOUNGE", "VIP ADMISSION", V(26, 0, 15), brass)

	local tweens = {}
	local function moveDoors(open, duration)
		for side, door in pairs(doors) do
			if tweens[side] then
				tweens[side]:Cancel()
				tweens[side] = nil
			end
			local target = shut[side] + V(if open then side * 7.2 else 0, 0, 0)
			if duration == 0 then
				door.CFrame = target
			else
				local tween = TweenService:Create(door, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), { CFrame = target })
				tweens[side] = tween
				tween:Play()
			end
		end
	end
	moveDoors(true, 0)
	return {
		spawn = F(0, 3.5, 22),
		cabin = CFrame.lookAt(cabin + V(0, 3.5, 4), cabin + V(0, 3.5, 12)),
		doors = moveDoors,
		display = function(value)
			display.Text = value
			inner.Text = value
		end,
		memory = memory,
		call = call,
		boutique = boutique,
		showroom = showroom,
		vip = vip,
	}
end

local function returnFixture(model, position, name)
	local control = part(model, name, V(3.2, 3.5, 1.15), position, midnight, materials.Metal)
	detail(model, "Return fixture left", V(0.13, 3.55, 0.16), position + V(-1.55, 0, -0.61), bronze, materials.Metal)
	detail(model, "Return fixture right", V(0.13, 3.55, 0.16), position + V(1.55, 0, -0.61), bronze, materials.Metal)
	local face = detail(model, "Return indicator", V(2.6, 0.8, 0.12), position + V(0, 0.95, -0.64), navy, materials.SmoothPlastic)
	World.Sign(face, "TERMINAL", ivory, Enum.NormalId.Front)
	return control
end

function World.VIP(parent)
	local origin = V(-420, 40, 40)
	local model = room(parent, "VIP Explorers’ Lounge", origin, 42, 37, 14, oxblood)
	detail(model, "Lounge carpet", V(17, 0.07, 24), origin + V(0, 0.07, -2.7), oxblood, materials.Fabric)
	for _, side in ipairs({ -1, 1 }) do
		sofa(model, origin + V(side * 15, 0, -1), 12.8, side, C(116, 59, 72))
		detail(model, "Lounge carpet binding", V(0.14, 0.055, 24), origin + V(side * 8.46, 0.13, -2.7), brass, materials.Metal)
		for x = 5.6, 16, 2.6 do
			detail(model, "Lounge fluting", V(0.42, 11, 0.24), origin + V(side * x, 6.3, -17.85), bronze, materials.Metal)
		end
	end
	disc(model, "Lounge medallion", origin + V(0, 0.16, -3), 7.0, 0.08, bronze, materials.Metal)
	disc(model, "Lounge medallion face", origin + V(0, 0.21, -3), 6.38, 0.05, midnight, materials.Marble)
	detail(model, "Lounge showcase backing", V(15.4, 10.4, 0.45), origin + V(0, 6.4, -17.7), midnight, materials.SmoothPlastic)
	meridian(model, origin + V(0, 7.1, -17.39), 1.0, brass)
	plaque(model, "Lounge title", origin + V(0, 10.65, -17.35), 14.6, 1.1, "EXPLORERS’ LOUNGE", ivory, Enum.Font.Bodoni)
	for _, z in ipairs({ -8, 4 }) do
		pendant(model, origin + V(0, 11.9, z), 5.6, warmGlass, 24, 1.65, false)
	end
	local exit = returnFixture(model, origin + V(0, 1.75, 14), "Lounge exit")
	return F(origin + V(0, 3.5, 7)), exit
end

local showroomFinishes = {
	retroMotel = { wall = C(92, 52, 62), fabric = C(159, 83, 88), inset = C(82, 55, 46), finish = materials.Wood, trim = C(215, 149, 115) },
	rusted = { wall = C(67, 53, 42), fabric = C(103, 71, 54), inset = C(88, 60, 42), finish = materials.CorrodedMetal, trim = C(183, 127, 77) },
}
local terminalFinish = { wall = navy, fabric = oxblood, inset = midnight, finish = materials.SmoothPlastic, trim = brass }
local lightOptions = { warm = warmGlass, ocean = C(142, 211, 224), stars = C(202, 169, 236) }

function World.Showroom(parent, slot, ownerName, theme, settings, souvenir)
	local origin = V(-260 - slot * 72, 40, -75)
	local finish = showroomFinishes[theme] or terminalFinish
	local tint = lightOptions[settings.light] or warmGlass
	local model = room(parent, "Showroom " .. slot, origin, 29, 28, 12, finish.wall)
	detail(model, "Personal cabin runner", V(8.8, 0.075, 20.2), origin + V(0, 0.06, -0.8), finish.fabric, materials.Fabric)
	for _, side in ipairs({ -1, 1 }) do
		sofa(model, origin + V(side * 10.18, 0, -0.2), 8.8, side, finish.fabric)
		detail(model, "Wall display inset", V(0.23, 6.4, 12), origin + V(side * 13.82, 6.27, -0.2), finish.inset, finish.finish)
		for z = -5, 5, 2.5 do
			detail(model, "Cabin wall reed", V(0.11, 5.92, 0.12), origin + V(side * 13.65, 6.3, z), finish.trim, materials.Metal)
		end
		detail(model, "Rug edge", V(0.13, 0.06, 20.2), origin + V(side * 4.33, 0.12, -0.8), finish.trim, materials.Metal)
		if theme == "retroMotel" then
			for index = 1, 3 do
				detail(model, "Motel enamel ribbon", V(0.13, 0.2, 8.6 - index * 0.45), origin + V(side * 13.48, 4.5 + index * 0.62, -0.2), C(216 + index * 8, 113 + index * 14, 105 + index * 8), materials.SmoothPlastic)
			end
		elseif theme == "rusted" then
			local frame = F(origin + V(side * 13.46, 5.35, -0.2)) * CFrame.Angles(0, side * math.pi / 2, 0)
			detail(model, "Rusted service hatch", V(3.5, 2.7, 0.14), frame, bronze, materials.CorrodedMetal)
			for notch = -1, 1 do
				local slotFrame = frame * F(notch * 0.76, 0, -0.09) * CFrame.Angles(0, 0, 0.28)
				detail(model, "Service hatch vent", V(0.18, 1.43, 0.09), slotFrame, midnight, materials.Metal)
			end
		end
	end
	local backdrop = origin + V(0, 6.0, -13.22)
	detail(model, "Souvenir cabinet surround", V(16, 9.6, 0.47), backdrop, finish.trim, materials.Metal)
	detail(model, "Souvenir cabinet lining", V(15.45, 9.0, 0.25), backdrop + V(0, 0, 0.25), finish.inset, finish.finish)
	plaque(model, "Personal cabin name", origin + V(0, 9.64, -12.73), 14.2, 1.23, ownerName .. "’s Showroom", ivory, Enum.Font.Bodoni)
	meridian(model, origin + V(0, 7.42, -12.64), 0.58, finish.trim)
	pendant(model, origin + V(0, 9.85, 0.3), 5.1, tint, 23, 1.95, false)

	local plinthMaterial = if settings.decor == 3 then materials.Marble elseif settings.decor == 2 then materials.Granite else materials.Metal
	local plinth = part(model, "Souvenir plinth", V(5, 2.6, 5), origin + V(0, 1.3, -7), finish.inset, plinthMaterial)
	detail(model, "Souvenir plinth rim", V(5.23, 0.19, 5.23), plinth.Position + V(0, 1.38, 0), finish.trim, materials.Metal)
	plaque(model, "Souvenir caption", plinth.Position + V(0, 0.41, 2.56), 5.8, 0.83, souvenir or "NO SOUVENIR DISPLAYED", ivory)
	if souvenir then
		local relic = detail(model, "Souvenir", V(1.6, 1.6, 1.6), F(plinth.Position + V(0, 2.27, 0)) * CFrame.Angles(0.4, 0.65, 0.3), tint, materials.Neon)
		light(relic, tint, 7, 0.87)
		local glazing = detail(model, "Souvenir display glazing", V(3.6, 2.8, 3.6), plinth.Position + V(0, 2.87, 0), coolGlass, materials.Glass)
		glazing.Transparency = 0.86
	end
	local exit = returnFixture(model, origin + V(0, 1.8, 11.5), "Return to terminal")
	return model, F(origin + V(0, 3.5, 7)), exit
end

return World
