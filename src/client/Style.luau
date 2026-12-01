local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ArtDirection = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArtDirection"))
local palette = ArtDirection.Palette
local Style = {}

Style.color = {
	background = palette.midnight,
	panel = palette.midnight,
	surface = palette.raised,
	line = Color3.fromRGB(128, 109, 82),
	brass = palette.brass,
	text = palette.ivory,
	muted = palette.muted,
	accent = ArtDirection.Memory.neutral,
	light = Color3.fromRGB(143, 222, 212),
	patina = palette.patina,
	oxblood = palette.oxblood,
	success = Color3.fromRGB(155, 220, 185),
	warning = ArtDirection.Memory.risk,
}

Style.memory = ArtDirection.Memory

Style.font = {
	body = Enum.Font.Gotham,
	label = Enum.Font.GothamMedium,
	heading = Enum.Font.GothamBold,
	digits = Enum.Font.RobotoMono,
	display = Enum.Font.Bodoni,
}

function Style.make(class, parent, properties)
	local object = Instance.new(class)
	for name, value in properties or {} do
		object[name] = value
	end
	object.Parent = parent
	return object
end

function Style.round(object, radius)
	return Style.make("UICorner", object, { CornerRadius = UDim.new(0, radius or 5) })
end

function Style.stroke(object, color, transparency)
	return Style.make("UIStroke", object, {
		Color = color or Style.color.line,
		Transparency = transparency or 0,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function Style.line(parent, position, size, tint)
	return Style.make("Frame", parent, {
		Position = position,
		Size = size,
		BackgroundColor3 = tint or Style.color.line,
		BorderSizePixel = 0,
	})
end

function Style.corners(parent, tint)
	for _, right in { false, true } do
		local x = if right then 1 else 0
		local sign = if right then -1 else 1
		for _, bottom in { false, true } do
			local y = if bottom then 1 else 0
			local step = if bottom then -1 else 1
			local corner = Style.make("Frame", parent, {
				Size = UDim2.fromOffset(11, 11),
				Position = UDim2.new(x, sign * 4, y, step * 4),
				AnchorPoint = Vector2.new(x, y),
				BackgroundTransparency = 1,
			})
			local vertical = Style.line(corner, UDim2.fromScale(x, y), UDim2.fromOffset(1, 8), tint)
			vertical.AnchorPoint = Vector2.new(x, y)
			local horizontal = Style.line(corner, UDim2.fromScale(x, y), UDim2.fromOffset(8, 1), tint)
			horizontal.AnchorPoint = Vector2.new(x, y)
			local inset = Style.line(corner, UDim2.new(x, sign * 3, y, step * 3), UDim2.fromOffset(5, 1), tint)
			inset.AnchorPoint = Vector2.new(x, y)
		end
	end
end

function Style.emblem(parent, position, tint)
	local mark = Style.make("Frame", parent, {
		Position = position,
		Size = UDim2.fromOffset(24, 23),
		BackgroundTransparency = 1,
	})
	local dial = Style.make("Frame", mark, {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(7, 2),
		Size = UDim2.fromOffset(10, 10),
	})
	Style.round(dial, 8)
	Style.stroke(dial, tint, 0)
	local needle = Style.line(dial, UDim2.fromOffset(4, 2), UDim2.fromOffset(1, 4), tint)
	needle.Rotation = 35
	for ray = -1, 1 do
		local rib = Style.line(mark, UDim2.fromOffset(11 + ray * 5, 14), UDim2.fromOffset(1, 6), tint)
		rib.Rotation = ray * -25
	end
	return mark
end

function Style.gradient(parent, top, bottom, rotation)
	return Style.make("UIGradient", parent, {
		Color = ColorSequence.new(top, bottom),
		Rotation = rotation or 90,
	})
end

function Style.padding(parent, horizontal, vertical)
	return Style.make("UIPadding", parent, {
		PaddingLeft = UDim.new(0, horizontal),
		PaddingRight = UDim.new(0, horizontal),
		PaddingTop = UDim.new(0, vertical),
		PaddingBottom = UDim.new(0, vertical),
	})
end

function Style.list(parent, spacing, horizontal)
	return Style.make("UIListLayout", parent, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, spacing or 8),
	})
end

function Style.label(parent, value, textSize, properties)
	local object = Style.make("TextLabel", nil, {
		BackgroundTransparency = 1,
		Font = Style.font.body,
		Size = UDim2.new(1, 0, 0, textSize + 5),
		Text = value,
		TextSize = textSize,
		TextColor3 = Style.color.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	for name, setting in properties or {} do
		object[name] = setting
	end
	object.Parent = parent
	return object
end

function Style.wrap(parent, value, textSize, properties)
	local object = Style.label(parent, value, textSize, properties)
	object.AutomaticSize = Enum.AutomaticSize.Y
	object.TextWrapped = true
	object.TextYAlignment = Enum.TextYAlignment.Top
	return object
end

function Style.button(parent, value, callback, properties)
	local object = Style.make("TextButton", nil, {
		Name = value,
		Active = callback ~= nil,
		AutoButtonColor = callback ~= nil,
		Selectable = callback ~= nil,
		BorderSizePixel = 0,
		BackgroundColor3 = Style.color.surface,
		Font = Style.font.heading,
		Size = UDim2.new(1, 0, 0, 44),
		Text = value,
		TextSize = 13,
		TextColor3 = callback and Style.color.text or Style.color.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	for name, setting in properties or {} do
		object[name] = setting
	end
	Style.round(object)
	Style.stroke(object, Style.color.line, 0.28)
	if callback then
		object.Activated:Connect(callback)
	end
	object.Parent = parent
	return object
end

function Style.panel(parent, properties)
	local object = Style.make("Frame", nil, {
		BackgroundColor3 = Style.color.panel,
		BorderSizePixel = 0,
	})
	for name, setting in properties or {} do
		object[name] = setting
	end
	Style.round(object)
	Style.stroke(object, Style.color.line, 0.24)
	object.Parent = parent
	return object
end

function Style.card(parent, title, description, color)
	local card = Style.panel(parent, {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -2, 0, 0),
		BackgroundColor3 = Style.color.surface,
	})
	Style.padding(card, 12, 9)
	Style.list(card, 4)
	Style.wrap(card, title, 15, { Font = Style.font.heading, TextColor3 = color or Style.color.text })
	if description then
		Style.wrap(card, description, 13, { TextColor3 = Style.color.muted })
	end
	return card
end

function Style.entry(parent, title, description, tint, callback, properties)
	local entry
	if callback then
		entry = Style.button(parent, "", callback, { Name = title })
	else
		entry = Style.panel(parent, { Name = title })
	end
	entry.Size = UDim2.new(1, -2, 0, if description then 53 else 44)
	for name, value in properties or {} do
		entry[name] = value
	end
	local accent = Style.line(entry, UDim2.fromOffset(0, 8), UDim2.new(0, 2, 1, -16), tint or Style.color.brass)
	accent.BackgroundTransparency = 0.15
	local reserve = if callback then 37 else 22
	Style.label(entry, title, 14, {
		Font = Style.font.heading,
		TextColor3 = tint or Style.color.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(11, if description then 5 else 0),
		Size = if description then UDim2.new(1, -reserve, 0, 20) else UDim2.new(1, -reserve, 1, 0),
	})
	if description then
		Style.label(entry, description, 12, {
			Position = UDim2.fromOffset(11, 25),
			Size = UDim2.new(1, -reserve, 1, -28),
			TextColor3 = Style.color.muted,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
	end
	if callback then
		Style.label(entry, "›", 20, {
			Name = "Entry Arrow",
			Position = UDim2.new(1, -19, 0, 0),
			Size = UDim2.new(0, 15, 1, 0),
			TextColor3 = Style.color.brass,
		})
	end
	return entry
end

function Style.scroller(parent, properties)
	local object = Style.make("ScrollingFrame", nil, {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Style.color.line,
		Selectable = false,
	})
	for name, setting in properties or {} do
		object[name] = setting
	end
	object.Parent = parent
	return object
end

return Style
