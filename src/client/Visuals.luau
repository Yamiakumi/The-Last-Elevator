local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local style = require(script.Parent:WaitForChild("Style"))
local Visuals = {}

local colors = {
	white = style.color.text,
	ink = style.color.background,
	gold = style.color.brass,
	teal = style.color.light,
	cyan = style.memory.compassion,
	pink = Color3.fromRGB(255, 119, 200),
	violet = style.memory.discovery,
	green = Color3.fromRGB(119, 249, 155),
	red = style.memory.risk,
}

local trails = {
	rookieGlow = { style.memory.neutral, colors.white, "ribbon", 11 },
	forgottenStar = { colors.violet, colors.pink, "star", 15 },
	sparkRunner = { colors.cyan, colors.white, "spark", 16 },
	pixelGlitch = { colors.pink, colors.teal, "voxel", 18 },
	starlight = { style.memory.neutral, colors.white, "star", 24 },
	blackHole = { colors.violet, colors.ink, "vortex", 19 },
	quantumRift = { colors.teal, colors.violet, "rift", 24 },
}

local function part(parent, size, color, shape, material)
	local object = Instance.new("Part")
	object.Name = "Cosmetic detail"
	object.Size = size
	object.Shape = shape or Enum.PartType.Block
	object.Color = color
	object.Material = material or Enum.Material.SmoothPlastic
	object.Anchored = true
	object.CanCollide = false
	object.CanTouch = false
	object.CanQuery = false
	object.CastShadow = false
	object.Parent = parent
	return object
end

local function trailModel(parent, id, reduced)
	local style = trails[id]
	if not style then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = id
	folder.Parent = parent
	local pieces = {}
	local count = reduced and math.min(style[4], 7) or style[4]
	for index = 1, count do
		local shape = if style[3] == "vortex" then Enum.PartType.Ball else Enum.PartType.Block
		local piece = part(folder, Vector3.one * 0.1, style[index % 2 + 1], shape, Enum.Material.Neon)
		piece.Transparency = 1
		pieces[index] = piece
	end
	return { container = folder, pieces = pieces, style = style[3], points = {}, sampleAt = 0 }
end

local function segment(piece, from, to, thickness, alpha)
	local delta = to - from
	if delta.Magnitude < 0.01 then
		piece.Transparency = 1
		return
	end
	piece.Size = Vector3.new(thickness, thickness, delta.Magnitude)
	piece.CFrame = CFrame.lookAt((from + to) * 0.5, to)
	piece.Transparency = alpha
end

local function animateTrail(trail, position, now, moving, reduced)
	local points = trail.points
	if points[1] and (position - points[1].position).Magnitude > 15 then
		table.clear(points)
	end
	if moving and now >= trail.sampleAt then
		trail.sampleAt = now + (reduced and 0.10 or 0.055)
		if not points[1] or (position - points[1].position).Magnitude > 0.14 then
			table.insert(points, 1, { position = position, time = now })
			if #points > 12 then
				table.remove(points)
			end
		end
	end

	for index, piece in trail.pieces do
		local style = trail.style
		local slot = if style == "ribbon" then index elseif style == "star" then math.ceil(index / 3) elseif style == "rift" then math.ceil(index / 6) else math.ceil(index / 2)
		local point = points[slot]
		local older = points[slot + 1]
		local fade = if point then (now - point.time) / 0.64 else 1
		if fade >= 1 then
			piece.Transparency = 1
			continue
		end
		local alpha = math.clamp(fade * fade + 0.12, 0, 1)
		local sway = index % 2 == 0 and 1 or -1
		local center = point.position + Vector3.new(0, fade * 0.6, 0)
		if style == "ribbon" and older then
			segment(piece, point.position, older.position, 0.13 * (1 - fade) + 0.035, alpha)
		elseif style == "spark" and older then
			local offset = Vector3.new(math.sin(slot * 3.2) * 0.26 * sway, 0.11 * sway, math.cos(slot * 2.3) * 0.23)
			local bend = (point.position + older.position) * 0.5 + offset
			local from = if sway == 1 then point.position else bend
			local to = if sway == 1 then bend else older.position
			segment(piece, from, to, 0.085 * (1 - fade) + 0.025, alpha)
		elseif style == "voxel" then
			local step = 0.34
			local grid = Vector3.new(math.round(center.X / step), math.round(center.Y / step), math.round(center.Z / step)) * step
			piece.Size = Vector3.new(0.23, 0.22 + 0.20 * (index % 3), 0.23) * (1 - fade * 0.6)
			piece.CFrame = CFrame.new(grid + Vector3.new(sway * 0.22, (index % 3) * 0.18, 0))
				* CFrame.Angles(0, index % 2 * math.pi / 4, 0)
			piece.Transparency = alpha
		elseif style == "star" then
			local offset = Vector3.new(math.sin(slot * 2.1) * 0.38, math.cos(slot * 3.2) * 0.24, math.sin(slot * 3.4) * 0.26)
			if index % 3 == 0 and older then
				local nextOffset = Vector3.new(math.sin((slot + 1) * 2.1) * 0.38, math.cos((slot + 1) * 3.2) * 0.24, math.sin((slot + 1) * 3.4) * 0.26)
				segment(piece, center + offset, older.position + nextOffset, 0.036, math.clamp(alpha + 0.31, 0, 1))
			else
				piece.Size = Vector3.new(0.37 * (1 - fade) + 0.06, 0.055, 0.06)
				piece.CFrame = CFrame.new(center + offset) * CFrame.Angles(0.2, slot + (reduced and 0 or now), math.pi / 4 * sway)
				piece.Transparency = alpha
			end
		elseif style == "vortex" then
			local angle = now * 4 + slot * 1.3 + (sway == 1 and math.pi or 0)
			local radius = 0.16 + fade * 0.45
			local offset = Vector3.new(math.sin(angle) * radius, math.cos(angle) * radius, 0)
			piece.Size = Vector3.one * (0.22 - 0.12 * fade)
			piece.CFrame = CFrame.new(center + offset) * CFrame.Angles(0, fade * 3, -angle)
			piece.Transparency = alpha
		elseif style == "rift" then
			local angle = index % 6 * math.pi / 3 + (reduced and 0 or now * 2)
			local radius = 0.23 + 0.39 * fade
			piece.Size = Vector3.new(0.055, radius * 0.74, 0.055)
			piece.CFrame = CFrame.new(center) * CFrame.Angles(0, slot * 0.4, angle) * CFrame.new(radius, 0, 0)
			piece.Transparency = alpha
		else
			piece.Transparency = 1
		end
	end
end

local function companionModel(parent, id)
	local model = Instance.new("Model")
	model.Name = id
	local details = {}
	local function add(size, offset, color, shape, spin, angle, glow)
		local object = part(model, size, color, shape, glow and Enum.Material.Neon or nil)
		table.insert(details, { object, CFrame.new(offset) * (angle or CFrame.identity), spin })
		return object
	end
	local sphere = Enum.PartType.Ball
	if id == "nib" then
		add(Vector3.new(1.3, 0.88, 1.03), Vector3.zero, colors.green, sphere, "squash")
		add(Vector3.new(0.48, 0.24, 0.46), Vector3.new(-0.28, 0.36, 0.17), colors.teal, sphere, "squash")
		for _, side in { -1, 1 } do
			add(Vector3.new(0.15, 0.24, 0.09), Vector3.new(side * 0.23, 0.06, -0.48), colors.ink, sphere)
			add(Vector3.one * 0.065, Vector3.new(side * 0.23 + 0.03, 0.11, -0.522), colors.white, sphere, nil, nil, true)
			add(Vector3.new(0.14, 0.09, 0.06), Vector3.new(side * 0.36, -0.09, -0.44), colors.pink, sphere)
		end
	elseif id == "orbit" or id == "clockwork" or id == "nebula" then
		local base = if id == "orbit" then colors.ink elseif id == "clockwork" then colors.gold else colors.violet
		local signal = if id == "nebula" then colors.pink else colors.cyan
		add(Vector3.new(1.05, 0.96, 1.05), Vector3.zero, base, sphere)
		add(Vector3.new(0.69, 0.43, 0.28), Vector3.new(0, 0.03, -0.43), colors.ink, sphere)
		add(Vector3.new(0.39, 0.37, 0.055), Vector3.new(0, 0.06, -0.555), colors.gold, sphere)
		add(Vector3.new(0.24, 0.23, 0.05), Vector3.new(0, 0.06, -0.583), signal, sphere, nil, nil, true)
		add(Vector3.new(0.022, 0.115, 0.015), Vector3.new(0.025, 0.08, -0.62), colors.ink, nil, nil, CFrame.Angles(0, 0, -0.48))
		for index = 1, 9 do
			local angle = index * math.pi * 2 / 9
			local offset = Vector3.new(math.cos(angle) * 0.63, math.sin(angle) * 0.63, 0)
			add(Vector3.new(0.095, 0.34, 0.08), offset, index % 3 == 0 and signal or colors.gold, nil, "gyro", CFrame.Angles(0, 0, angle), index % 3 == 0)
		end
		for _, side in { -1, 1 } do
			add(Vector3.one * 0.2, Vector3.new(side * 0.79, 0, 0), signal, sphere, "satellite", nil, true)
		end
	elseif id == "paperLantern" then
		add(Vector3.new(0.68, 0.94, 0.68), Vector3.zero, style.memory.neutral, nil, nil, CFrame.Angles(0, math.pi / 4, 0)).Material = Enum.Material.Fabric
		for _, height in { -0.51, -0.43, 0.43, 0.51 } do
			local width = if math.abs(height) > 0.45 then 0.53 else 0.91
			add(Vector3.new(width, 0.07, width), Vector3.new(0, height, 0), colors.gold, nil, nil, CFrame.Angles(0, math.pi / 4, 0)).Material = Enum.Material.Metal
		end
		for index = 0, 3 do
			local angle = index * math.pi / 2
			add(Vector3.new(0.07, 0.72, 0.07), Vector3.new(math.sin(angle) * 0.46, 0, math.cos(angle) * 0.46), style.color.oxblood)
		end
		add(Vector3.new(0.08, 0.30, 0.08), Vector3.new(0, -0.64, 0), colors.gold, nil, "tail")
		add(Vector3.one * 0.12, Vector3.new(0, -0.84, 0), colors.red, sphere, "tail")
	elseif id == "mothlight" or id == "aurelius" then
		local dragon = id == "aurelius"
		local base = if dragon then colors.gold else colors.pink
		add(Vector3.new(0.53, 0.5, 0.85), Vector3.zero, base, sphere)
		add(Vector3.new(0.51, 0.48, 0.55), Vector3.new(0, 0.16, -0.48), colors.white, sphere)
		for _, side in { -1, 1 } do
			local tag = if side == 1 then "wingRight" else "wingLeft"
			add(Vector3.new(0.89, 0.075, 0.52), Vector3.new(side * 0.58, 0.06, 0.04), base, sphere, tag)
			add(Vector3.new(0.76, 0.07, 0.36), Vector3.new(side * 0.64, 0.08, 0.28), colors.violet, sphere, tag, nil, true)
			add(Vector3.one * 0.10, Vector3.new(side * 0.17, 0.18, -0.719), colors.ink, sphere)
			add(Vector3.new(0.065, 0.33, 0.07), Vector3.new(side * 0.18, 0.44, -0.48), base, nil, nil, CFrame.Angles(0, 0, -side * 0.24))
		end
		if dragon then
			for index = 1, 5 do
				add(Vector3.one * (0.42 - index * 0.05), Vector3.new(0, -0.025 * index, 0.32 + index * 0.18), colors.gold, sphere, "tail")
			end
			add(Vector3.one * 0.14, Vector3.new(0, 0.29, -0.743), colors.cyan, sphere, nil, nil, true)
		end
	else
		model:Destroy()
		return nil
	end
	model.Parent = parent
	return { container = model, details = details, id = id }
end

local function animateCompanion(companion, cf, now, moving, airborne)
	local speed = moving and 1.6 or 1
	local frequency = now * speed
	local bounce = if companion.id == "nib" then math.abs(math.sin(frequency * 3)) * 0.35 else math.sin(frequency * 2.6) * 0.16
	local lift = airborne and 0.32 or 0
	local frame = cf * CFrame.new(0, bounce + lift, 0) * CFrame.Angles(moving and -0.08 or 0, math.sin(now * 0.9) * 0.2, 0)
	for _, detail in companion.details do
		local object, offset, animation = detail[1], detail[2], detail[3]
		if animation == "wingRight" or animation == "wingLeft" then
			local side = animation == "wingRight" and 1 or -1
			object.CFrame = frame * CFrame.Angles(0, 0, math.sin(frequency * 11) * side * 0.54) * offset
		elseif animation == "satellite" then
			object.CFrame = frame * CFrame.Angles(0.25, frequency * 1.8, math.sin(frequency) * 0.4) * offset
		elseif animation == "gyro" then
			object.CFrame = frame * CFrame.Angles(math.pi / 4, math.sin(frequency) * 0.26, frequency * 1.25) * offset
		elseif animation == "tail" then
			object.CFrame = frame * CFrame.Angles(0.09, math.sin(frequency * 3 + offset.Z * 4) * 0.26, 0.06) * offset
		elseif animation == "squash" then
			object.CFrame = frame * offset * CFrame.Angles(0, 0, math.sin(frequency * 5) * 0.19)
		else
			object.CFrame = frame * offset
		end
	end
end

local function cabinModel(parent, id, color)
	local model = Instance.new("Model")
	model.Name = id
	local function block(size, position, tint, material, shape)
		local object = part(model, size, tint, shape, material)
		object.CFrame = CFrame.new(position)
		return object
	end
	local retro, rust = id == "retroMotel", id == "rusted"
	local wall = if retro then Color3.fromRGB(92, 52, 62) elseif rust then Color3.fromRGB(67, 53, 42) else color:Lerp(colors.ink, 0.38)
	block(Vector3.new(4.3, 0.18, 3.7), Vector3.new(0, -1.4, 0), colors.ink)
	block(Vector3.new(4.3, 3.2, 0.2), Vector3.new(0, 0.2, 1.75), wall)
	block(Vector3.new(0.18, 3.2, 3.5), Vector3.new(-2.05, 0.2, 0), wall:Lerp(colors.ink, 0.18))
	block(Vector3.new(4.0, 0.09, 0.05), Vector3.new(0, 1.6, 1.62), color, Enum.Material.Neon)
	if retro or rust then
		local wood = if retro then Color3.fromRGB(82, 55, 46) else Color3.fromRGB(88, 60, 42)
		local seat = if retro then Color3.fromRGB(159, 83, 88) else Color3.fromRGB(103, 71, 54)
		local trim = if retro then Color3.fromRGB(215, 149, 115) else Color3.fromRGB(183, 127, 77)
		for x = -1, 1 do
			block(Vector3.new(0.66, 2.3, 0.11), Vector3.new(x * 1.3, 0, 1.59), wood, if retro then Enum.Material.Wood else Enum.Material.Metal)
			block(Vector3.new(0.08, 2.15, 0.03), Vector3.new(x * 1.3, 0, 1.53), trim)
		end
		for side = -1, 1, 2 do
			block(Vector3.new(0.55, 0.27, 1.64), Vector3.new(side * 1.36, -1.11, 0.13), seat, Enum.Material.Fabric)
			block(Vector3.new(0.2, 0.56, 1.64), Vector3.new(side * 1.65, -0.89, 0.13), seat, Enum.Material.Fabric)
		end
		block(Vector3.new(1.22, 0.04, 2.36), Vector3.new(0, -1.28, 0.11), seat, Enum.Material.Fabric)
		block(Vector3.new(0.64, 0.65, 0.54), Vector3.new(0, -0.97, 1.02), wood)
		block(Vector3.new(0.72, 0.07, 0.60), Vector3.new(0, -0.61, 1.02), trim, Enum.Material.Metal)
		block(Vector3.one * 0.23, Vector3.new(0, -0.41, 1.02), colors.teal, Enum.Material.Neon, Enum.PartType.Ball)
		local dial = block(Vector3.new(0.055, 0.52, 0.52), Vector3.new(0, 0.99, 1.47), trim, Enum.Material.Metal, Enum.PartType.Cylinder)
		dial.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
	elseif id == "celestialPalace" then
		for _, x in { -1.6, -0.8, 0.8, 1.6 } do
			block(Vector3.new(0.21, 2.75, 0.21), Vector3.new(x, 0.05, 1.44), colors.gold, Enum.Material.Marble)
			block(Vector3.new(0.34, 0.12, 0.32), Vector3.new(x, 1.44, 1.44), colors.white)
		end
		block(Vector3.one * 0.71, Vector3.new(0, 0.72, 1.23), colors.white, Enum.Material.Neon, Enum.PartType.Ball)
		block(Vector3.new(0.88, 0.055, 2.74), Vector3.new(0, -1.26, -0.15), colors.violet)
	elseif id == "deepSea" then
		block(Vector3.new(1.95, 1.68, 0.2), Vector3.new(0, 0.42, 1.55), colors.teal, Enum.Material.Glass, Enum.PartType.Ball)
		for index = 1, 6 do
			block(Vector3.one * (index % 3 * 0.11 + 0.12), Vector3.new(math.sin(index * 3.2) * 0.81, index * 0.21 - 0.3, 1.36), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball)
		end
	else
		for index = -2, 2 do
			local rail = block(Vector3.new(0.055, 1.5, 0.07), Vector3.new(index * 0.70, 0.26, 1.59), index % 2 == 0 and color or colors.teal, Enum.Material.Neon)
			rail.CFrame *= CFrame.Angles(0, 0, index * 0.16)
		end
	end
	model.Parent = parent
	return model
end

local function makeBadge(character, name, title, tint)
	local head = character:FindFirstChild("Head")
	if not head then
		return nil
	end
	local badge = Instance.new("BillboardGui")
	badge.Name = "ElevatorTitle"
	badge.AlwaysOnTop = false
	badge.MaxDistance = 42
	badge.Size = UDim2.fromOffset(152, title and 35 or 23)
	badge.StudsOffsetWorldSpace = Vector3.new(0, 1.87, 0)
	badge.Adornee = head
	badge.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = colors.ink
	label.BackgroundTransparency = 0.25
	label.TextColor3 = tint
	label.Text = title and (name .. "\n" .. title) or name
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Font = Enum.Font.GothamBold
	label.Parent = badge
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = label
	style.stroke(label, tint, 0.45)
	return badge, label
end

local emoteStyles = {
	salute = { colors.gold, 9, "points" },
	spark = { colors.pink, 12, "burst" },
	compass = { colors.teal, 8, "compass" },
	bow = { colors.violet, 10, "arc" },
}

local function poseJoint(character, name, alternate)
	local joint = character:FindFirstChild(name, true)
	if not joint and alternate then
		joint = character:FindFirstChild(alternate, true)
	end
	if joint and joint:IsA("Motor6D") then
		return { joint = joint, original = joint.C0 }
	end
	return nil
end

local function resetPose(entry)
	if entry.pose then
		for _, pose in entry.pose do
			if pose.joint.Parent then
				pose.joint.C0 = pose.original
			end
		end
		entry.pose = nil
	end
end

local function applyPose(pose, pitch, roll, weight)
	if pose and pose.joint.Parent then
		pose.joint.C0 = pose.original * CFrame.Angles(pitch * weight, 0, roll * weight)
	end
end

local function animatePose(entry, id, elapsed)
	local poses = entry.pose
	local weight = math.clamp(elapsed * 5, 0, 1) * math.clamp((1.9 - elapsed) * 4, 0, 1)
	if id == "salute" then
		applyPose(poses.right, -1.08, -0.42 + math.sin(elapsed * 6) * 0.14, weight)
	elseif id == "spark" then
		applyPose(poses.right, -1.55, 0.55, weight)
		applyPose(poses.left, -1.55, -0.55, weight)
	elseif id == "compass" then
		applyPose(poses.right, -1.15, math.sin(elapsed * 3) * 0.44, weight)
	else
		applyPose(poses.waist, 0.52, 0, weight * math.sin(math.clamp(elapsed / 1.9, 0, 1) * math.pi))
		applyPose(poses.right, -0.27, 0.3, weight)
		applyPose(poses.left, -0.27, -0.3, weight)
	end
end

local function renderEmote(entry, parent, root, attribute, now, reduced)
	if entry.emoteValue ~= attribute then
		entry.emoteValue = attribute
		resetPose(entry)
		if entry.emote then
			entry.emote:Destroy()
			entry.emote = nil
		end
		if type(attribute) == "string" then
			local id, start = attribute:match("^(%a+):([%d%.]+)$")
			local style = emoteStyles[id]
			if style and now - (tonumber(start) or 0) < 1.9 then
				local effect = Instance.new("Folder")
				effect.Parent = parent
				entry.emote = effect
				entry.emoteStart = tonumber(start)
				entry.emoteStyle = style[3]
				entry.emoteId = id
				if not reduced then
					entry.pose = {
						left = poseJoint(entry.character, "LeftShoulder", "Left Shoulder"),
						right = poseJoint(entry.character, "RightShoulder", "Right Shoulder"),
						waist = poseJoint(entry.character, "Waist"),
					}
				end
				for _ = 1, (reduced and 4 or style[2]) do
					part(effect, Vector3.new(0.09, 0.34, 0.09), style[1], nil, Enum.Material.Neon)
				end
			end
		end
	end
	if not entry.emote then
		return
	end
	local elapsed = now - entry.emoteStart
	if elapsed >= 1.9 then
		resetPose(entry)
		entry.emote:Destroy()
		entry.emote = nil
		return
	end
	if reduced then
		resetPose(entry)
	elseif entry.pose then
		animatePose(entry, entry.emoteId, elapsed)
	end
	local children = entry.emote:GetChildren()
	local style = entry.emoteStyle
	for index, piece in children do
		local turn = (index - 1) / #children
		local angle = turn * math.pi * 2 + (reduced and 0 or elapsed)
		local radius = if style == "burst" then 0.55 + elapsed * 1.7 else 1.35
		local height = if style == "points" then 2.25 + math.sin(turn * math.pi) * 0.45 elseif style == "arc" then 1.85 + math.sin(angle) * 0.75 else 0.25
		local position = root.Position + Vector3.new(math.sin(angle) * radius, height, math.cos(angle) * radius)
		piece.CFrame = CFrame.new(position) * CFrame.Angles(0, angle, style == "compass" and math.pi / 2 or turn * math.pi)
		piece.Transparency = math.clamp((elapsed - 0.42) / 1.48, 0.03, 1)
	end
end

local function removeEntry(entry)
	resetPose(entry)
	for _, object in { entry.trail and entry.trail.container, entry.companion and entry.companion.container, entry.badge, entry.emote } do
		object:Destroy()
	end
end

function Visuals.start()
	local parent = Instance.new("Folder")
	parent.Name = "Local Elevator Cosmetics"
	parent.Parent = Workspace
	local entries = {}
	local reduced = false
	local lowMotion = false
	local nextUpdate = 0
	local player = Players.LocalPlayer
	Players.PlayerRemoving:Connect(function(other)
		local entry = entries[other]
		if entry then
			removeEntry(entry)
			entries[other] = nil
		end
	end)
	RunService.Heartbeat:Connect(function()
		local now = Workspace:GetServerTimeNow()
		if now < nextUpdate then
			return
		end
		nextUpdate = now + (reduced and 0.07 or 0.035)
		local camera = Workspace.CurrentCamera
		for _, other in Players:GetPlayers() do
			local character = other.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local visible = root and root:IsA("BasePart") and (not camera or (root.Position - camera.CFrame.Position).Magnitude < 112)
			local entry = entries[other]
			if not visible or (entry and entry.character ~= character) then
				if entry then
					removeEntry(entry)
					entries[other] = nil
					entry = nil
				end
			end
			if not visible then
				continue
			end
			if not entry then
				entry = { character = character, lastUpdate = now }
				entries[other] = entry
			end
			local showEffects = not reduced or other == player
			local trailId = showEffects and other:GetAttribute("EquippedTrail") or nil
			if entry.trailId ~= trailId then
				if entry.trail then
					entry.trail.container:Destroy()
				end
				entry.trailId = trailId
				entry.trail = trailModel(parent, trailId, reduced)
			end
			local companionId = showEffects and other:GetAttribute("EquippedCompanion") or nil
			if entry.companionId ~= companionId then
				if entry.companion then
					entry.companion.container:Destroy()
				end
				entry.companionId = companionId
				entry.companion = companionId and companionModel(parent, companionId) or nil
				entry.companionFrame = nil
			end
			local equippedTitle = other:GetAttribute("EquippedTitle")
			local vip = other:GetAttribute("VIPExplorer") == true
			local titleText = if equippedTitle == "archivistTitle" then "ARCHIVIST" elseif equippedTitle == "vipTitle" then "VIP EXPLORER" else nil
			local needsBadge = vip or titleText ~= nil
			if titleText ~= entry.title or vip ~= entry.vip or (needsBadge and not entry.badge) then
				if entry.badge then
					entry.badge:Destroy()
					entry.badge, entry.badgeLabel = nil, nil
				end
				if needsBadge then
					entry.badge, entry.badgeLabel = makeBadge(character, vip and other.DisplayName or titleText, vip and titleText or nil, vip and colors.gold or colors.violet)
				end
				if entry.badge or not needsBadge then
					entry.title, entry.vip = titleText, vip
				end
			end
			if entry.badgeLabel and vip then
				entry.badgeLabel.TextColor3 = if lowMotion then colors.gold else colors.gold:Lerp(colors.white, (math.sin(now * 1.8) + 1) * 0.18)
			end
			local velocity = root.AssemblyLinearVelocity
			local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1.8
			if entry.trail then
				local position = (root.CFrame * CFrame.new(0, -0.76, 0.7)).Position
				animateTrail(entry.trail, position, now, moving, reduced or lowMotion)
			end
			if entry.companion then
				local target = root.CFrame * CFrame.new(2.25, 0.25, 2.1)
				if not entry.companionFrame or (target.Position - entry.companionFrame.Position).Magnitude > 16 then
					entry.companionFrame = target
				end
				entry.companionFrame = entry.companionFrame:Lerp(target, 1 - math.exp(-7 * (now - entry.lastUpdate)))
				animateCompanion(entry.companion, entry.companionFrame, lowMotion and 0.12 or now, moving, math.abs(velocity.Y) > 3.5)
			end
			renderEmote(entry, parent, root, showEffects and other:GetAttribute("ElevatorEmote") or nil, now, reduced or lowMotion)
			entry.lastUpdate = now
		end
	end)

	return function(reduceEffects, reduceFlashing)
		if reduced ~= reduceEffects then
			reduced = reduceEffects
			for other, entry in entries do
				removeEntry(entry)
				entries[other] = nil
			end
		end
		lowMotion = reduceFlashing
	end
end

function Visuals.preview(viewport, item, reduced)
	local camera = Instance.new("Camera")
	camera.Parent = viewport
	camera.FieldOfView = 32
	camera.CFrame = CFrame.lookAt(Vector3.new(5.6, 3.1, -8.5), Vector3.new(0, 0, 0.16))
	viewport.CurrentCamera = camera
	viewport.Ambient = Color3.fromRGB(156, 157, 171)
	viewport.LightColor = colors.white
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	local model = Instance.new("WorldModel")
	model.Parent = viewport
	local trail = item.kind == "trail" and trailModel(model, item.id, reduced) or nil
	local companion = item.kind == "companion" and companionModel(model, item.id) or nil
	local cabin = item.kind == "theme" and cabinModel(model, item.id, item.color) or nil
	if not cabin then
		local lift = if companion then -1.02 else -1.29
		for index, trim in { { 3.9, 0.16, colors.ink }, { 3.54, 0.08, colors.gold }, { 3.26, 0.11, style.color.surface } } do
			local disk = part(model, Vector3.new(trim[2], trim[1], trim[1]), trim[3], Enum.PartType.Cylinder, Enum.Material.Metal)
			disk.CFrame = CFrame.new(0, lift + (index - 1) * 0.09, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end
	local marker
	if not companion and not cabin then
		marker = part(model, if trail then Vector3.one * 0.43 else Vector3.one * 0.68, item.color, nil, if trail then Enum.Material.Neon else Enum.Material.Metal)
		if not trail then
			for index = 1, 8 do
				local angle = index * math.pi / 4
				local detail = part(model, Vector3.new(0.10, 0.4, 0.1), item.color, nil, Enum.Material.Neon)
				detail.CFrame = CFrame.Angles(0, 0, angle) * CFrame.new(0, 0.76, 0)
			end
		end
	end
	if reduced then
		if trail then
			for index = 1, 8 do
				local angle = index * math.pi / 12
				local point = Vector3.new(math.cos(angle) * 1.4, math.sin(angle * 2) * 0.47, math.sin(angle) * 0.76)
				trail.points[index] = { position = point, time = -(index - 1) * 0.045 }
			end
			animateTrail(trail, trail.points[1].position, 0, false, true)
			marker.CFrame = CFrame.new(trail.points[1].position) * CFrame.Angles(0.52, 0.52, math.pi / 4)
		elseif companion then
			animateCompanion(companion, CFrame.Angles(0, 0.52, 0), 0.12, false)
		elseif marker then
			marker.CFrame = CFrame.Angles(0.52, 0.52, math.pi / 4)
		end
		return nil
	end
	local nextPreview = 0
	return RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now < nextPreview then
			return
		end
		nextPreview = now + 0.035
		local spin = now * 0.9
		if trail then
			local path = Vector3.new(math.cos(now * 2.7) * 1.4, math.sin(now * 5.4) * 0.47, math.sin(now * 2.7) * 0.76)
			animateTrail(trail, path, now, true, false)
			marker.CFrame = CFrame.new(path) * CFrame.Angles(spin, spin, math.pi / 4)
		elseif companion then
			animateCompanion(companion, CFrame.Angles(0, spin, 0), now, false)
		elseif cabin then
			camera.CFrame = CFrame.lookAt(Vector3.new(4.8 + math.sin(spin) * 1.4, 3.1, -8.5), Vector3.new(0, 0, 0.16))
		else
			marker.CFrame = CFrame.Angles(spin, spin, math.pi / 4)
		end
	end)
end

return Visuals
