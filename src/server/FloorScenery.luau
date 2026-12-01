local TweenService = game:GetService("TweenService")

local Scenery = {}
Scenery.__index = Scenery

function Scenery.new(name, context)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = context.parent
	return setmetatable({
		model = model,
		context = context,
		origin = CFrame.new(context.origin),
	}, Scenery)
end

function Scenery:frame(x, y, z, yaw)
	return self.origin * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0)
end

function Scenery:at(name, frame, size, color, material, solid, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = solid ~= false
	part.CanTouch = false
	part.CanQuery = part.CanCollide
	part.CastShadow = part.CanCollide
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = self.model
	return part
end

function Scenery:block(name, x, y, z, w, h, d, color, material, solid, yaw)
	return self:at(name, self:frame(x, y, z, yaw), Vector3.new(w, h, d), color, material, solid)
end

function Scenery:ball(name, x, y, z, w, h, d, color, material, solid)
	return self:at(name, self:frame(x, y, z), Vector3.new(w, h, d), color, material, solid, Enum.PartType.Ball)
end

function Scenery:disc(name, x, y, z, diameter, height, color, material, solid)
	local frame = self:frame(x, y, z) * CFrame.Angles(0, 0, math.pi / 2)
	return self:at(name, frame, Vector3.new(height, diameter, diameter), color, material, solid, Enum.PartType.Cylinder)
end

function Scenery:beam(name, from, to, width, color, material, solid)
	local midpoint = self.origin:PointToWorldSpace((from + to) / 2)
	local target = self.origin:PointToWorldSpace(to)
	return self:at(name, CFrame.lookAt(midpoint, target), Vector3.new(width, width, (to - from).Magnitude), color, material, solid)
end

function Scenery:caption(part, words, color, distance, offset, width)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "WorldLabel"
	billboard.Size = UDim2.fromOffset(math.clamp((width or 13) * 10, 88, 154), 24)
	billboard.MaxDistance = distance or 38
	billboard.StudsOffsetWorldSpace = Vector3.new(0, offset or (part.Size.Y / 2 + 1.3), 0)
	billboard.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
	label.BackgroundTransparency = 0.08
	label.Text = words
	label.TextScaled = true
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.045, 0)
	padding.PaddingRight = UDim.new(0.045, 0)
	padding.PaddingTop = UDim.new(0.1, 0)
	padding.PaddingBottom = UDim.new(0.1, 0)
	padding.Parent = label
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.1, 0)
	corner.Parent = label
	local rail = Instance.new("Frame")
	rail.Name = "Signal rule"
	rail.BackgroundColor3 = color
	rail.BorderSizePixel = 0
	rail.Size = UDim2.fromScale(0.22, 0.055)
	rail.Position = UDim2.fromScale(0.39, 0.92)
	rail.Parent = label
	return label
end

function Scenery:sign(part, words, color, face)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Sign"
	surface.Face = face or Enum.NormalId.Back
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 30
	surface.LightInfluence = 0.15
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.9, 0.78)
	label.Position = UDim2.fromScale(0.05, 0.11)
	label.BackgroundTransparency = 1
	label.Text = words
	label.TextColor3 = color
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBold
	label.Parent = surface
	return label
end

function Scenery:light(part, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = false
	light.Parent = part
	return light
end

function Scenery:oscillate(part, seconds, x, y, z)
	local target = part.CFrame + Vector3.new(x, y, z)
	local tween = TweenService:Create(part, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = target })
	tween:Play()
	self.context.addCleanup(function()
		tween:Cancel()
		tween:Destroy()
	end)
end

-- Imported models use a ground-centred pivot and the dimensions in art/build_props.py.
function Scenery:prop(name, x, y, z)
	local library = self.context.art
	local template = library and library:FindFirstChild(name)
	if template and template:IsA("Model") then
		local prop = template:Clone()
		for _, part in prop:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		prop:PivotTo(self:frame(x, y, z))
		prop.Parent = self.model
		return
	end
	local brass = Color3.fromRGB(203, 160, 90)
	local opal = Color3.fromRGB(244, 221, 167)
	if name == "PantryTin" then
		self:disc("Enamel tin", x,y+1.85,z,3.6,3.65,Color3.fromRGB(60,146,123),Enum.Material.Metal,false)
		for _, h in {0.13, 3.63} do self:disc("Rolled rim", x,y+h,z,3.88,0.24,brass,Enum.Material.Metal,false) end
	elseif name == "MeridianLantern" then
		self:disc("Opal lantern",x,y+1.15,z,0.94,1.7,opal,Enum.Material.Neon,false)
		for _, h in {0.2,2.05} do self:disc("Lantern collar",x,y+h,z,1.14,0.3,brass,Enum.Material.Metal,false) end
	else
		self:disc("Receiver socket",x,y+0.44,z,1.35,0.88,brass,Enum.Material.Metal,false)
		self:disc("Receiver insulator",x,y+1.25,z,0.6,0.86,opal,Enum.Material.Neon,false)
	end
end

function Scenery:portal(name, x, y, z, tint, frameColor)
	self:block(name .. " Left jamb", x - 7, y + 6, z, 1.4, 12, 2, frameColor, Enum.Material.Metal)
	self:block(name .. " Right jamb", x + 7, y + 6, z, 1.4, 12, 2, frameColor, Enum.Material.Metal)
	self:block(name .. " Lintel", x, y + 12, z, 15.4, 1.7, 2, frameColor, Enum.Material.Metal)
	local brass = Color3.fromRGB(207, 173, 114)
	for _, side in { -1, 1 } do
		self:prop("MeridianLantern", x + side * 7, y + 6.6, z + 1.65)
		self:block("Gate pilaster casing", x + side * 7, y + 6.1, z + 1.06, 1.13, 11.9, 0.25, brass, Enum.Material.Metal, false)
		self:block("Gate pilaster flute", x + side * 7, y + 6.1, z + 1.22, 0.51, 10.8, 0.14, frameColor, Enum.Material.Metal, false)
	end
	self:block("Gate first crown step", x, y + 12.75, z, 12.7, 0.53, 1.94, brass, Enum.Material.Metal, false)
	self:block("Gate second crown step", x, y + 13.13, z, 8.25, 0.35, 1.8, frameColor, Enum.Material.Metal, false)
	self:block(name .. " Signal", x, y + 11.42, z + 1.06, 11.5, 0.17, 0.15, tint, Enum.Material.Neon, false)
	for index = -1, 1 do
		self:block("Meridian signal ray", x + index * 0.44, y + 12.1, z + 1.12, 0.18, if index == 0 then 0.9 else 0.56, 0.13, brass, Enum.Material.Metal, false)
	end
	local plate = self:block(name .. " Plate", x, y + 9.5, z + 1.03, 11.4, 2, 0.16, frameColor, Enum.Material.SmoothPlastic, false)
	self:sign(plate, name, tint)
	local returnPlate = self:block("Return enamel", x, y + 9.5, z - 1.03, 11.4, 2, 0.16, frameColor, Enum.Material.Metal, false)
	self:sign(returnPlate, name, tint, Enum.NormalId.Front)
	for _, side in { -1, 1 } do
		self:block("Return opal marker", x + side * 7, y + 7.8, z - 1.04, 0.34, 5.6, 0.12, tint, Enum.Material.Neon, false)
	end
end

function Scenery:secret(part, object, id, line)
	self.context.prompt(part, "Investigate", object, function(player)
		self.context.discover(player, id, line)
	end, 7)
end

function Scenery:result(gravity, voidY)
	return {
		model = self.model,
		entry = self:frame(0, 3.1, 3),
		gravity = gravity,
		voidY = self.origin.Position.Y + (voidY or -18),
	}
end

return Scenery
