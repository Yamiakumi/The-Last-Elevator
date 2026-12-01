local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ElevatorRemotes")
local shared = ReplicatedStorage:WaitForChild("Shared")
local catalog = require(shared:WaitForChild("Catalog"))
local config = require(shared:WaitForChild("Config"))
local style = require(script.Parent:WaitForChild("Style"))
local visuals = require(script.Parent:WaitForChild("Visuals"))
local stateEvent = remotes:WaitForChild("State")
local profileEvent = remotes:WaitForChild("Profile")
local noticeEvent = remotes:WaitForChild("Notice")
local action = remotes:WaitForChild("Action")
local color = style.color
local font = style.font

local state = { phase = "Lobby", floorCount = config.FloorCount }
local profile = {
	status = "loading",
	owned = {},
	equipped = {},
	settings = { reduceEffects = false, reduceFlashing = false, audioVolume = 0.7 },
	offers = {},
}
local reduceCosmetics = visuals.start()

local screen = style.make("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "TheLastElevator",
	ResetOnSpawn = false,
	DisplayOrder = 4,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local safe = style.make("Frame", screen, {
	Name = "Safe Canvas",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
})
local arrival = style.panel(safe, {
	Name = "Destination Ticket",
	AnchorPoint = Vector2.new(0.5, 1),
	Size = UDim2.new(1, -36, 0, 66),
	Position = UDim2.new(0.5, 0, 1, -90),
	Visible = false,
})
style.make("UISizeConstraint", arrival, { MaxSize = Vector2.new(366, 66) })
style.corners(arrival, color.brass)
style.emblem(arrival, UDim2.fromOffset(13, 22), color.brass)
local arrivalRoute = style.label(arrival, "", 11, {
	Position = UDim2.fromOffset(47, 8),
	Size = UDim2.new(1, -60, 0, 16),
	Font = font.digits,
	TextColor3 = color.accent,
})
local arrivalName = style.label(arrival, "", 21, {
	Position = UDim2.fromOffset(47, 24),
	Size = UDim2.new(1, -60, 0, 31),
	Font = font.display,
	TextScaled = true,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
style.make("UITextSizeConstraint", arrivalName, { MinTextSize = 14, MaxTextSize = 23 })
local arrivalGeneration = 0
local hud = style.panel(safe, {
	Name = "Objective Plaque",
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.fromOffset(340, 0),
})
local hullStroke = hud:FindFirstChildOfClass("UIStroke")
local banner = style.make("Frame", hud, {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
})
style.padding(banner, 10, 7)
style.list(banner, 2)
local phaseLabel = style.label(banner, "THE LAST ELEVATOR", 11, {
	TextColor3 = color.accent,
	Font = font.digits,
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 14),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local title = style.label(banner, "The Last Elevator", 18, {
	Font = font.heading,
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 22),
	TextScaled = true,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
style.make("UITextSizeConstraint", title, { MinTextSize = 14, MaxTextSize = 18 })
local objective = style.wrap(banner, "Connecting to the elevator…", 13, {
	LayoutOrder = 3,
	Size = UDim2.new(1, 0, 0, 16),
})
local detail = style.wrap(banner, "", 14, {
	LayoutOrder = 4,
	Size = UDim2.new(1, 0, 0, 17),
	TextColor3 = color.muted,
})
local danger = style.wrap(banner, "", 14, {
	Name = "Floor safety signal",
	LayoutOrder = 6,
	Size = UDim2.new(1, 0, 0, 16),
	TextColor3 = color.warning,
	Visible = false,
})
local progress = style.make("Frame", banner, {
	LayoutOrder = 5,
	BackgroundColor3 = color.surface,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 4),
	ClipsDescendants = true,
	Visible = false,
})
local fill = style.make("Frame", progress, {
	BackgroundColor3 = color.accent,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(0, 1),
})

local timerDock = style.panel(safe, {
	Name = "Time Dial",
	AnchorPoint = Vector2.new(1, 0),
	Size = UDim2.fromOffset(116, 50),
})
style.corners(timerDock, color.line)
local timerCaption = style.label(timerDock, "DEPARTS IN", 10, {
	Font = font.digits,
	Position = UDim2.fromOffset(0, 4),
	Size = UDim2.new(1, 0, 0, 14),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextColor3 = color.muted,
})
local timer = style.label(timerDock, "––:––", 21, {
	Font = font.digits,
	TextXAlignment = Enum.TextXAlignment.Center,
	Position = UDim2.fromOffset(0, 18),
	Size = UDim2.new(1, 0, 0, 25),
	TextColor3 = color.accent,
})
local nav = style.make("Frame", safe, {
	Name = "Context Controls",
	AnchorPoint = Vector2.new(1, 0),
	Size = UDim2.fromOffset(116, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
})
style.list(nav, 5)
local quickLinks = style.make("Frame", safe, {
	Name = "Terminal Shortcuts",
	Size = UDim2.fromOffset(360, 44),
	BackgroundTransparency = 1,
	Visible = false,
})
style.make("UIGridLayout", quickLinks, {
	CellSize = UDim2.new(0.25, -5, 1, 0),
	CellPadding = UDim2.fromOffset(6, 0),
	SortOrder = Enum.SortOrder.LayoutOrder,
})

local voteDock = style.panel(safe, {
	Name = "Memory Vote Dock",
	AnchorPoint = Vector2.new(0.5, 1),
	Size = UDim2.fromOffset(420, 202),
	Visible = false,
	ZIndex = 3,
})
style.corners(voteDock, color.brass)
local voteLabel = style.label(voteDock, "ELEVATOR MEMORY", 11, {
	Position = UDim2.fromOffset(12, 6),
	Font = font.digits,
	TextColor3 = color.accent,
	Size = UDim2.new(1, -87, 0, 14),
})
local voteTimer = style.label(voteDock, "", 13, {
	Position = UDim2.new(1, -72, 0, 6),
	Size = UDim2.fromOffset(60, 17),
	Font = font.digits,
	TextColor3 = color.accent,
	TextXAlignment = Enum.TextXAlignment.Right,
})
local voteTitle = style.label(voteDock, "", 16, {
	Position = UDim2.fromOffset(12, 22),
	Font = font.heading,
	Size = UDim2.new(1, -24, 0, 22),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local voteChoices = style.make("Frame", voteDock, {
	Position = UDim2.fromOffset(12, 48),
	Size = UDim2.new(1, -24, 1, -60),
	BackgroundTransparency = 1,
})
local voteLayout = style.make("UIGridLayout", voteChoices, {
	CellSize = UDim2.new(1, 0, 0, 70),
	CellPadding = UDim2.fromOffset(6, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
})

local toast = style.panel(safe, {
	Name = "Field Dispatch",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.new(0.92, 0, 0, 43),
	Visible = false,
	ZIndex = 5,
})
style.make("UISizeConstraint", toast, { MaxSize = Vector2.new(420, 43) })
local toastText = style.label(toast, "", 13, {
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.new(1, -20, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextWrapped = true,
	TextColor3 = color.light,
})
local noticeCount = 0
local function showNotice(message)
	noticeCount += 1
	local index = noticeCount
	toastText.Text = message
	toast.Visible = true
	task.delay(4.4, function()
		if index == noticeCount then
			toast.Visible = false
		end
	end)
end

local shade = style.make("Frame", safe, {
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.48,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1),
	Active = true,
	Visible = false,
	ZIndex = 4,
})
local panel = style.panel(shade, {
	Name = "Archive Panel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.48),
	Size = UDim2.fromScale(0.95, 0.80),
	ClipsDescendants = true,
	SelectionGroup = true,
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
})
local panelBounds = style.make("UISizeConstraint", panel, { MaxSize = Vector2.new(620, 650) })
local panelStroke = panel:FindFirstChildOfClass("UIStroke")
style.corners(panel, color.brass)
style.emblem(panel, UDim2.fromOffset(15, 15), color.brass)
style.line(panel, UDim2.fromOffset(16, 66), UDim2.new(1, -32, 0, 1), color.line)
local panelHeadline = style.label(panel, "", 23, {
	Position = UDim2.fromOffset(46, 12),
	Size = UDim2.new(1, -128, 0, 29),
	TextScaled = true,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Font = font.heading,
})
style.make("UITextSizeConstraint", panelHeadline, { MinTextSize = 14, MaxTextSize = 23 })
local panelSub = style.label(panel, "", 11, {
	Position = UDim2.fromOffset(16, 43),
	Size = UDim2.new(1, -27, 0, 17),
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextColor3 = color.accent,
	Font = font.digits,
})
local modalTab
local shopCategory = "Featured"
local shopItem
local previewConnection
local panelMotion
local body
local firstControl
local renderModal
local firstVote
local voteKey
local routeOpen = false
local choicesOpen = false
local layout

local function isGamepad()
	return string.find(UserInputService:GetLastInputType().Name, "Gamepad", 1, true) ~= nil
end

local function closeModal()
	modalTab = nil
	shade.Visible = false
	if panelMotion then
		panelMotion:Cancel()
		panelMotion = nil
	end
	panel.Position = UDim2.fromScale(0.5, 0.48)
	if previewConnection then
		previewConnection:Disconnect()
		previewConnection = nil
	end
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(shade) then
		GuiService.SelectedObject = nil
	end
	if body then
		body:Destroy()
		body = nil
	end
	layout()
end

local closeButton = style.button(panel, "Close", closeModal, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -13, 0, 12),
	Size = UDim2.fromOffset(62, 44),
})

local function openModal(tab)
	arrival.Visible = false
	if tab == "Vote" then
		closeModal()
		if isGamepad() then
			GuiService.SelectedObject = firstVote
		end
		return
	end
	if tab == "Boutique" and modalTab ~= "Boutique" then
		action:FireServer("shop")
	end
	local opening = not shade.Visible
	modalTab = tab
	shade.Visible = true
	renderModal(false)
	if opening and not profile.settings.reduceFlashing then
		panel.Position = UDim2.new(0.5, 0, 0.48, 7)
		panelMotion = TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.48) })
		panelMotion:Play()
	end
	if isGamepad() then
		GuiService.SelectedObject = firstControl or closeButton
	end
end

local function row(titleText, description, tint, buttonText, onPressed)
	local card = style.card(body, titleText, description, tint)
	if buttonText then
		local control = style.button(card, buttonText, onPressed, { Name = titleText })
		if onPressed and not firstControl then
			firstControl = control
		end
	end
	return card
end

local function section(value)
	return style.label(body, value, 11, { Font = font.digits, TextColor3 = color.accent })
end

local function button(value, onPressed)
	local control = style.button(body, value, onPressed)
	if onPressed and not firstControl then
		firstControl = control
	end
	return control
end

local function entry(titleText, description, tint, callback, properties)
	local control = style.entry(body, titleText, description, tint, callback, properties)
	if callback and not firstControl then
		firstControl = control
	end
	return control
end

local function tabStrip(labels, selected, columns, choose)
	local spacing = 6
	local rows = math.ceil(#labels / columns)
	local tray = style.make("Frame", body, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -2, 0, rows * 44 + (rows - 1) * spacing),
	})
	style.make("UIGridLayout", tray, {
		CellSize = UDim2.new(1 / columns, -math.ceil(spacing * (columns - 1) / columns), 0, 44),
		CellPadding = UDim2.fromOffset(spacing, spacing),
		FillDirectionMaxCells = columns,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for index, label in labels do
		local control = style.button(tray, label, function()
			choose(label)
			renderModal(false)
		end, {
			LayoutOrder = index,
			TextColor3 = if label == selected then color.accent else color.text,
			BackgroundColor3 = if label == selected then color.oxblood else color.surface,
			TextSize = 12,
		})
		firstControl = firstControl or control
	end
end

local function count(map)
	local total = 0
	for _, value in map or {} do
		if value then
			total += 1
		end
	end
	return total
end

local function tokenLabel()
	return tostring(profile.tokens or 0) .. "  ELEVATOR TOKENS"
end

local function dataMessage()
	if profile.status == "loading" then
		return "Opening your archive…"
	elseif profile.status == "offline" then
		return "Saved progress is unavailable. Session rewards may be temporary."
	elseif profile.status == "unsaved" then
		return "Saving is delayed. Your session is still active."
	elseif profile.status == "studio" then
		return "Studio playtest data"
	end
	return nil
end

local secretEntries = {
	{ "market_origin", "The Misprinted Label", "Someone shipped crates to an address between worlds." },
	{ "diner_signal", "Kitchen Transmission", "A broken signal repeats the word 'return' between orders." },
	{ "castle_relic", "The Crown Shard", "The stone was cut to fit a missing piece of the elevator core." },
	{ "arcade_archivist", "A Note from the Archivist", "The high-score table remembers names from worlds that have disappeared." },
	{ "moon_echo", "The Elevator Echo", "Every relay logged the same elevator at a different time." },
	{ "vault_index", "The Missing Shelf", "One volume is missing from every copy of the archive." },
	{ "archive_cache", "The Hidden Archive", "The last cabinet had been waiting for somebody to follow the signals." },
}
local endingEntries = {
	{ "garden", config.Endings.garden.name },
	{ "vault", config.Endings.vault.name },
	{ "broken", config.Endings.broken.name },
}
local achievements = {
	three_floors = "Rookie Explorer",
	five_journeys = "Regular Traveler",
	all_floors = "The Archivist",
	all_floor_secrets = "Between the Lines",
	all_endings = "All Roads Home",
	clockwork_puzzle = "Clockwork Whisperer",
	ending_garden = config.Endings.garden.name,
	ending_vault = config.Endings.vault.name,
	ending_broken = config.Endings.broken.name,
}
local function names(entries)
	local mapped = {}
	for _, entry in entries do
		mapped[entry[1]] = entry[2]
	end
	return mapped
end
local souvenirNames = names(secretEntries)
for id, name in names(endingEntries) do
	souvenirNames[id] = name
end

local function simpleName(id)
	local value = string.gsub(id, "_", " ")
	return string.upper(string.sub(value, 1, 1)) .. string.sub(value, 2)
end

local journalTab = "Routes"
local function renderJournal()
	panelHeadline.Text = "Explorer's Journal"
	local vip = profile.owned.vipExplorer
	local curator = profile.owned.masterCurator
	panelSub.Text = if curator then "THE ORNATE EDITION" elseif vip then "THE GILDED EDITION" else "NOTES FROM THE OTHER SIDE OF THE DOORS"
	panelHeadline.Font = font.display
	panelHeadline.TextColor3 = if curator then style.memory.discovery elseif vip then color.accent else color.text
	panel.BackgroundColor3 = if curator then Color3.fromRGB(38, 28, 53) elseif vip then Color3.fromRGB(43, 33, 30) else color.panel
	panelStroke.Color = if curator then style.memory.discovery elseif vip then color.accent else color.line
	if dataMessage() then
		row(dataMessage(), nil, color.muted)
	end
	entry(tokenLabel(), string.format("%d floors cleared  ·  %d journeys completed", profile.counts and profile.counts.floors or 0, profile.counts and profile.counts.journeys or 0), color.accent)
	tabStrip({ "Routes", "Discoveries", "Collection" }, journalTab, 3, function(nextTab)
		journalTab = nextTab
	end)
	if journalTab == "Routes" then
		section(string.format("FLOORS DISCOVERED  /  %d OF %d", count(profile.floors), #config.FloorOrder))
		for _, id in config.FloorOrder do
			local destination = config.Floors[id]
			local found = profile.floors and profile.floors[id]
			local complete = profile.missions and profile.missions[id]
			local text = if found then destination.name else "Uncharted floor"
			entry(destination.number .. "  /  " .. text, if complete then "Mission cleared" elseif found then "Visited" else "Sealed route", complete and color.success or nil)
		end
		section(string.format("ENDING RECORDS  /  %d OF %d", count(profile.endings), #endingEntries))
		for _, ending in endingEntries do
			local found = profile.endings and profile.endings[ending[1]]
			entry(found and ending[2] or "Unrecorded destination", found and "Recorded in the archive" or nil, found and color.light or color.muted)
		end
		return
	end
	if journalTab == "Discoveries" then
		section(string.format("SECRET DISCOVERIES  /  %d OF %d", count(profile.secrets), #secretEntries))
		for _, secret in secretEntries do
			local found = profile.secrets and profile.secrets[secret[1]]
			row(found and secret[2] or "Sealed journal page", found and secret[3] or "An undiscovered clue.", found and style.memory.discovery or color.muted)
		end
	end
	local collections = if journalTab == "Discoveries"
		then { { "ENCOUNTERS", profile.encounters } }
		else { { "SOUVENIRS", profile.souvenirs }, { "ACHIEVEMENTS", profile.achievements } }
	for _, collection in collections do
		section(string.format("%s  /  %d", collection[1], count(collection[2])))
		local ids = {}
		for id, found in collection[2] or {} do
			if found then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for _, id in ids do
			local item = catalog.ById[id]
			entry(souvenirNames[id] or achievements[id] or (item and item.name) or simpleName(id))
		end
		if #ids == 0 then
			entry("No records yet", nil, color.muted)
		end
	end
end

local categories = {
	"Featured", "Trails", "Companions", "Elevator Themes",
	"Premium Passes", "Bundles", "Earnable Cosmetics", "Owned Inventory",
}
local featured = { sparkRunner = true, orbit = true, retroMotel = true, rookieGlow = true, vipExplorer = true }
local kindLabels = { trail = "Trails", companion = "Companions", theme = "Elevator Themes", pass = "Premium Passes", bundle = "Bundles", title = "Earnable Cosmetics" }
local priceCache = {}
local pendingPrices = {}
local shopPreviewReady

local function getPrice(item)
	local id = profile.offers[item.id]
	if not id then
		return nil, true
	end
	local key = item.kind .. tostring(id)
	if priceCache[key] and (priceCache[key].value or os.clock() < priceCache[key].retryAt) then
		return priceCache[key].value, true
	end
	if not pendingPrices[key] then
		pendingPrices[key] = true
		task.spawn(function()
			local infoType = item.kind == "bundle" and Enum.InfoType.Product or Enum.InfoType.GamePass
			local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, infoType)
			local price = ok and type(info) == "table" and info.IsForSale ~= false and info.PriceInRobux or nil
			priceCache[key] = { value = type(price) == "number" and price > 0 and price or nil, retryAt = os.clock() + 15 }
			pendingPrices[key] = nil
			if shopPreviewReady and modalTab == "Boutique" and shopItem then
				shopPreviewReady()
			end
		end)
	end
	return nil, false
end

local function priceControls(card, item, bundlePriceNote)
	local price, fetched = getPrice(item)
	local owned = profile.owned[item.id]
	local blocked = profile.blockedOffers and profile.blockedOffers[item.id]
	if owned then
		style.wrap(card, "Permanently owned", 13, { TextColor3 = color.success })
	elseif blocked then
		style.wrap(card, blocked, 13, { TextColor3 = color.warning })
	elseif profile.offers[item.id] and profile.canBuy then
		if bundlePriceNote then
			style.wrap(card, bundlePriceNote, 13, { TextColor3 = color.muted })
			return
		end
		local caption = if price then string.format("Buy for %d Robux", price) elseif fetched then "Price unavailable" else "Checking your Roblox price…"
		local control = style.button(card, caption, price and function()
			action:FireServer("buy", item.id)
		end or nil)
		if price and not firstControl then
			firstControl = control
		end
	elseif not item.tokenPrice and item.targetRobux then
		style.wrap(card, item.release and "Purchases are closed" or "In development", 13, { TextColor3 = color.muted })
	end
end

local function renderItem(item)
	panelSub.Text = tokenLabel() .. "  /  " .. string.upper(kindLabels[item.kind] or "COLLECTION")
	button("Back to " .. shopCategory, function()
		shopItem = nil
		renderModal(false)
	end)
	local card = row(item.name, item.description, item.color)
	local stage = style.panel(card, {
		Size = UDim2.new(1, 0, 0, if safe.AbsoluteSize.Y < 480 then 132 else 184),
		BackgroundColor3 = Color3.new(1, 1, 1),
	})
	style.gradient(stage, color.surface:Lerp(item.color, 0.22), color.background)
	style.corners(stage, color.brass)
	local viewport = style.make("ViewportFrame", stage, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	style.label(stage, "ARCHIVE DISPLAY", 10, {
		Font = font.digits,
		TextColor3 = color.text,
		Position = UDim2.fromOffset(11, 7),
		Size = UDim2.new(1, -22, 0, 14),
	})
	previewConnection = visuals.preview(viewport, item, profile.settings.reduceEffects or profile.settings.reduceFlashing)
	local bundlePriceNote
	if item.contents then
		local labels = {}
		local fullPrice = 0
		local known = true
		local pending = false
		for _, id in item.contents do
			local included = catalog.ById[id]
			if included then
				table.insert(labels, included.name)
				local includedPrice, fetched = getPrice(included)
				known = known and includedPrice ~= nil
				pending = pending or not fetched
				fullPrice += includedPrice or 0
			end
		end
		style.wrap(card, "Includes " .. table.concat(labels, ", "), 13, { TextColor3 = color.muted })
		local bundlePrice, fetched = getPrice(item)
		if known and bundlePrice then
			local diff = fullPrice - bundlePrice
			if diff > 0 then
				style.wrap(card, string.format("Save %d Robux versus %d Robux individually.", diff, fullPrice), 13, { TextColor3 = color.success })
			else
				bundlePriceNote = "A bundle discount is unavailable for your current Roblox prices."
			end
		elseif pending or not fetched then
			bundlePriceNote = "Checking your Roblox prices…"
		else
			bundlePriceNote = "Bundle pricing is unavailable."
		end
	end
	priceControls(card, item, bundlePriceNote)
	if profile.owned[item.id] and item.kind ~= "pass" and item.kind ~= "bundle" then
		local equipped = profile.equipped[item.kind] == item.id
		button(equipped and "Unequip" or "Equip", function()
			action:FireServer("equip", item.id)
		end)
	elseif not profile.owned[item.id] and item.tokenPrice then
		local saveReady = profile.status == "ready" or profile.status == "studio"
		local available = (profile.tokens or 0) >= item.tokenPrice and saveReady
		local label = if not saveReady then "Saving is unavailable"
			elseif available then string.format("Unlock for %d Elevator Tokens", item.tokenPrice)
			else string.format("Requires %d Elevator Tokens", item.tokenPrice)
		button(label, available and function()
			action:FireServer("tokenBuy", item.id)
		end or nil)
	elseif item.unlock and not profile.owned[item.id] then
		row("How to earn it", item.unlock)
	end
	if profile.studioTest and item.targetRobux and item.kind ~= "bundle" then
		button(profile.owned[item.id] and "Studio test · remove grant" or "Studio test · grant preview", function()
			action:FireServer("devGrant", item.id)
		end)
	end
end

local function renderBoutique()
	panelHeadline.Text = "The Archive Boutique"
	panelSub.Text = "EVERY EXPLORER HAS A STYLE  /  " .. tokenLabel()
	if shopItem and catalog.ById[shopItem] then
		renderItem(catalog.ById[shopItem])
		return
	end
	tabStrip(categories, shopCategory, if safe.AbsoluteSize.X >= 640 then 4 else 2, function(category)
		shopCategory = category
	end)
	section(string.upper(shopCategory))
	local found = 0
	for _, item in catalog.Items do
		local show = if shopCategory == "Featured" then featured[item.id]
			elseif shopCategory == "Earnable Cosmetics" then item.unlock ~= nil or item.tokenPrice ~= nil
			elseif shopCategory == "Owned Inventory" then profile.owned[item.id]
			else kindLabels[item.kind] == shopCategory
		if show then
			found += 1
			local text = if profile.owned[item.id] then (profile.equipped[item.kind] == item.id and "Equipped" or "Owned")
				elseif item.tokenPrice then string.format("%d Elevator Tokens", item.tokenPrice)
				elseif item.unlock then "Earn by exploring"
				elseif not item.release then "In development"
				elseif profile.offers[item.id] and profile.canBuy then "View your Roblox price"
				else "Preview available"
			entry(item.name, text, item.color, function()
				shopItem = item.id
				action:FireServer("preview", item.id)
				renderModal(false)
			end)
		end
	end
	if found == 0 then
		row("Your inventory is empty", "Explore floors and finish journeys to earn cosmetics.")
	end
end

local function renderShowroom()
	panelHeadline.Text = "Cabin Showroom"
	panelSub.Text = "PERSONAL ELEVATOR CABINS"
	if state.showroom then
		row(state.showroomOwner and (state.showroomOwner .. "'s cabin") or "Your personal cabin", "Your cabin theme comes from the theme equipped in the Boutique.")
		button("Return to the lobby", function()
			action:FireServer("showroom", "exit")
		end)
	else
		local eligible = not state.participating or state.phase == "Lobby" or state.phase == "Results"
		row("Your personal cabin", eligible and "Step inside to display souvenirs and show friends your collection." or "Finish this journey to visit a personal cabin.", nil, "Enter showroom", eligible and function()
			action:FireServer("showroom", "enter")
		end or nil)
	end
	if state.showroom and not state.showroomOwner then
		section("DISPLAY")
		button("Cycle displayed souvenir", function()
			action:FireServer("showroom", "display", "cycle")
		end)
		if profile.owned.masterCurator then
			for _, mode in { { "warm", "Warm light" }, { "ocean", "Ocean light" }, { "stars", "Starlight" } } do
				local selected = profile.showroom and profile.showroom.light == mode[1]
				button(mode[2] .. (selected and "  /  Selected" or ""), function()
					action:FireServer("showroom", "light", mode[1])
				end)
			end
			button("Cycle decoration style", function()
				action:FireServer("showroom", "decor", "cycle")
			end)
		end
	end
	if state.invites and #state.invites > 0 then
		section("INVITATIONS")
		for _, invite in state.invites do
			button("Visit " .. invite.name, function()
				action:FireServer("showroom", "visit", invite.userId)
			end)
		end
	end
	if state.showroom and not state.showroomOwner then
		section("INVITE AN EXPLORER")
		for _, peer in state.lobbyPeers or {} do
			button("Invite " .. peer.name, function()
				action:FireServer("showroom", "invite", peer.userId)
			end)
		end
		if not state.lobbyPeers or #state.lobbyPeers == 0 then
			row("No explorers available", "Invitations work with explorers in this server between journeys.")
		end
	end
end

local function renderSettings()
	panelHeadline.Text = "Settings"
	panelSub.Text = "COMFORT AND ACCESSIBILITY"
	local settings = profile.settings
	row("Reduce cosmetic effects", "Use simpler local effects and hide cosmetic trails and companions on other explorers.", nil, settings.reduceEffects and "Reduced" or "Full effects", function()
		action:FireServer("settings", "reduceEffects", not settings.reduceEffects)
	end)
	row("Reduce visual motion", "Limit moving visual effects and cosmetic animation.", nil, settings.reduceFlashing and "Reduced" or "Standard", function()
		action:FireServer("settings", "reduceFlashing", not settings.reduceFlashing)
	end)
	local volume = settings.audioVolume or 0.7
	row("Elevator audio", string.format("%d%% volume", math.floor(volume * 100 + 0.5)), nil, volume > 0 and "Lower volume" or "Muted", volume > 0 and function()
		action:FireServer("settings", "audioVolume", math.max(0, volume - 0.1))
	end or nil)
	button("Raise volume", volume < 1 and function()
		action:FireServer("settings", "audioVolume", math.min(1, volume + 0.1))
	end or nil)
	if profile.owned.vipExplorer then
		section("VIP EXPLORER EMOTES")
		for _, emote in { { "salute", "Golden salute" }, { "spark", "Spark burst" }, { "compass", "Explorer's compass" }, { "bow", "Star bow" } } do
			button(emote[2], function()
				closeModal()
				action:FireServer("emote", emote[1])
			end)
		end
	end
end

local function updateVote()
	local active = state.phase == "Vote" and state.participating and state.choices and #state.choices > 0
	local key = if active then tostring(state.deadline) .. (state.myVote or "") else nil
	if voteKey == key then
		return
	end
	voteKey = key
	local selected = GuiService.SelectedObject
	local focusedChoice = selected and selected:IsDescendantOf(voteDock) and selected.Name
	for _, child in voteChoices:GetChildren() do
		if child:IsA("GuiButton") then
			child:Destroy()
		end
	end
	firstVote = nil
	if active then
		voteTitle.Text = state.title or "A choice awaits"
		voteLabel.Text = if state.myVote then "VOTE FILED  ·  YOU MAY CHANGE IT" else "ELEVATOR MEMORY  ·  CHOOSE TOGETHER"
		for index, choice in state.choices do
			local isSelected = choice.id == state.myVote
			local tint = style.memory[choice.theme] or color.text
			local control = style.entry(voteChoices, choice.label, choice.description, tint, function()
				action:FireServer("vote", choice.id)
			end, {
				Name = choice.id,
				LayoutOrder = index,
				BackgroundColor3 = if isSelected then color.surface:Lerp(tint, 0.19) else color.surface,
			})
			if isSelected then
				local mark = control:FindFirstChild("Entry Arrow")
				mark.Text = "✓"
				mark.TextSize = 13
				mark.TextColor3 = tint
			end
			firstVote = firstVote or control
		end
	end
	if focusedChoice then
		GuiService.SelectedObject = if active then voteChoices:FindFirstChild(focusedChoice) or firstVote else nil
	end
end

local function renderResults()
	panelHeadline.Text = "Journey Record"
	panelSub.Text = "EXPEDITION RECEIPT  /  ARCHIVE COPY"
	local summary = state.summary
	if summary then
		local ending = summary.ending
		local endingName = if type(ending) == "table" then ending.name elseif ending then souvenirNames[ending] or tostring(ending) else "Journey complete"
		local result = style.panel(body, {
			Size = UDim2.new(1, -2, 0, 92),
			BackgroundColor3 = color.surface,
		})
		style.corners(result, color.brass)
		style.label(result, if summary.endingSuccess then "ENDING DISCOVERED" elseif ending then "ENDING REACHED" else "JOURNEY LOGGED", 10, {
			Position = UDim2.fromOffset(13, 8),
			Font = font.digits,
			Size = UDim2.new(1, -26, 0, 14),
			TextColor3 = style.memory[state.theme] or color.accent,
		})
		style.label(result, endingName, 17, {
			Position = UDim2.fromOffset(13, 25),
			Font = font.heading,
			Size = UDim2.new(1, -26, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		style.line(result, UDim2.fromOffset(13, 55), UDim2.new(1, -26, 0, 1))
		style.label(result, string.format("+%d ELEVATOR TOKENS", summary.tokens or 0), 14, {
			Position = UDim2.fromOffset(13, 62),
			Font = font.digits,
			TextColor3 = color.accent,
			Size = UDim2.new(1, -26, 0, 21),
		})
	else
		entry("The last crew has returned", "Another departure is ahead.")
	end
	local replay = button("Board the next journey", function()
		action:FireServer("ready")
		closeModal()
	end)
	replay.BackgroundColor3 = color.accent
	replay.TextColor3 = color.background
	if summary then
		local floors = summary.floors or {}
		local choices = summary.choices or {}
		local cleared = 0
		for _, floor in floors do
			cleared += if floor.success then 1 else 0
		end
		entry(string.format("Route  ·  %d/%d cleared", cleared, #floors), if routeOpen then "Hide floor outcomes" else "Show floor outcomes", nil, function()
			routeOpen = not routeOpen
			renderModal(true)
		end, { Name = "Route details" })
		if routeOpen then
			for index, floor in floors do
				entry(string.format("%02d  /  %s", index, floor.name), if floor.success then "Mission cleared" else "Mission incomplete", if floor.success then color.success else color.warning)
				local performance = floor.performance
				if performance then
					entry("Transport / unranked", string.format("%s | Clean %d/100 | %d hits | %.1fs. Completion first; time is secondary.", performance.bracket, performance.clean, performance.hits, performance.seconds), color.muted)
				end
			end
		end
		if #choices > 0 then
			entry(string.format("Memory  ·  %d choices", #choices), if choicesOpen then "Hide remembered decisions" else "Show remembered decisions", nil, function()
				choicesOpen = not choicesOpen
				renderModal(true)
			end, { Name = "Memory details" })
			if choicesOpen then
				for _, choice in choices do
					entry(choice.label, nil, style.memory[choice.theme])
				end
			end
		end
	end
end

renderModal = function(restoreScroll)
	if not modalTab then
		return
	end
	local lastPosition = body and body.CanvasPosition or Vector2.zero
	local selected = GuiService.SelectedObject
	local hadFocus = selected and selected:IsDescendantOf(shade)
	local focusName = hadFocus and selected.Name
	if previewConnection then
		previewConnection:Disconnect()
		previewConnection = nil
	end
	if body then
		body:Destroy()
	end
	body = style.scroller(panel, {
		Position = UDim2.fromOffset(15, 73),
		Size = UDim2.new(1, -30, 1, -84),
	})
	style.list(body, 6)
	style.padding(body, 2, 3)
	firstControl = nil
	panelBounds.MaxSize = if modalTab == "Results" then Vector2.new(510, 408) elseif modalTab == "Hub" then Vector2.new(460, 420) else Vector2.new(620, 650)
	panelHeadline.TextColor3 = color.text
	panelHeadline.Font = font.heading
	panel.BackgroundColor3 = color.panel
	panelStroke.Color = color.line
	if modalTab == "Hub" then
		panelHeadline.Text = "The Last Elevator"
		panelSub.Text = "EVERY FLOOR IS A NEW WORLD"
		for _, tab in { "Journal", "Boutique", "Showroom", "Settings" } do
			button(tab, function()
				openModal(tab)
			end)
		end
		if state.phase == "Vote" and state.participating then
			button("Open journey vote", function()
				openModal("Vote")
			end)
		elseif state.phase == "Results" then
			button("Read journey results", function()
				openModal("Results")
			end)
		elseif state.phase == "Return" and state.participating and not state.returned then
			button("Return to the elevator", function()
				action:FireServer("return")
				closeModal()
			end)
		elseif not state.participating and not state.showroom then
			button(state.ready and "Sit out the next departure" or "Queue for the next departure", function()
				action:FireServer("ready")
				closeModal()
			end)
		elseif state.phase == "Mission" or state.phase == "Ending" then
			row(state.title or "Current objective", state.hint or state.objective, color.accent)
		end
	elseif modalTab == "Journal" then
		renderJournal()
	elseif modalTab == "Boutique" then
		renderBoutique()
	elseif modalTab == "Showroom" then
		renderShowroom()
	elseif modalTab == "Settings" then
		renderSettings()
	elseif modalTab == "Results" then
		renderResults()
	end
	if restoreScroll then
		local scroller = body
		task.defer(function()
			if body == scroller then
				scroller.CanvasPosition = lastPosition
			end
		end)
	end
	if hadFocus and isGamepad() then
		local matching = focusName and panel:FindFirstChild(focusName, true)
		GuiService.SelectedObject = if matching and matching:IsA("GuiButton") and matching.Selectable then matching else firstControl or closeButton
	end
	layout()
end

local priceRefreshQueued = false
shopPreviewReady = function()
	if priceRefreshQueued then
		return
	end
	priceRefreshQueued = true
	task.delay(0.1, function()
		priceRefreshQueued = false
		if modalTab == "Boutique" and shopItem then
			renderModal(true)
		end
	end)
end

local primary = style.button(nav, "Board", function()
	if state.phase == "Vote" and state.participating then
		openModal("Vote")
	elseif state.phase == "Results" then
		openModal("Results")
	elseif state.showroom then
		openModal("Showroom")
	elseif state.phase == "Return" and state.participating and not state.returned then
		action:FireServer("return")
	elseif state.phase == "Lobby" or not state.participating then
		action:FireServer("ready")
	else
		showNotice(state.returned and "You're safely back in the elevator." or "Follow the current floor objective.")
	end
end, { LayoutOrder = 1, TextColor3 = color.accent, TextSize = 12 })
style.button(nav, "Menu", function()
	openModal("Hub")
end, { LayoutOrder = 2, TextSize = 12 })
local pingButton = style.button(nav, "Need help", function()
	action:FireServer("ping")
end, { LayoutOrder = 3, TextSize = 12, Size = UDim2.new(1, 0, 0, 44), Visible = false })
for index, key in { "Journal", "Boutique", "Showroom", "Settings" } do
	style.button(quickLinks, key, function()
		openModal(key)
	end, { LayoutOrder = index, TextSize = 12 })
end

local phaseNames = {
	Lobby = "DEPARTURE",
	Travel = "IN TRANSIT",
	Mission = "FLOOR",
	Return = "RETURN",
	Vote = "VOTE OPEN",
	Ending = "FINAL DESTINATION",
	Results = "JOURNEY COMPLETE",
}
local timerNames = { Lobby = "DEPARTS IN", Travel = "TRANSIT", Vote = "VOTE ENDS", Return = "RETURN IN", Results = "CLOSES IN" }

layout = function()
	local width, height = safe.AbsoluteSize.X, safe.AbsoluteSize.Y
	local compact = width < 650
	local margin = if compact then 9 else 16
	local dialWidth = if compact then 88 else 112
	local plaqueWidth = math.max(144, math.min(width - margin * 2 - dialWidth - 9, if compact then 320 else 366))
	hud.Position = UDim2.fromOffset(margin, margin)
	hud.Size = UDim2.fromOffset(plaqueWidth, 0)
	timerDock.Position = UDim2.new(1, -margin, 0, margin)
	timerDock.Size = UDim2.fromOffset(dialWidth, 50)
	nav.Size = UDim2.fromOffset(dialWidth, 0)
	local touch = UserInputService.TouchEnabled
	quickLinks.AnchorPoint = Vector2.new(0, 1)
	quickLinks.Position = UDim2.new(0, margin, 1, -margin)
	quickLinks.Visible = not compact and not touch and state.phase == "Lobby"
	local portrait = height > width
	local wideVote = width >= 680 or (width >= 480 and height < 480)
	local choiceHeight = if wideVote then 83 else 70
	local columns = if wideVote then 2 else 1
	local rows = math.ceil(#(state.choices or {}) / columns)
	local voteHeight = 60 + rows * choiceHeight + math.max(0, rows - 1) * 6
	local bottom = if touch and portrait then 103 else 12
	voteDock.Position = UDim2.new(0.5, 0, 1, -bottom)
	voteDock.Size = UDim2.fromOffset(math.max(140, math.min(width - margin * 2, if wideVote then 500 else 374)), voteHeight)
	voteDock.Visible = firstVote ~= nil and not shade.Visible
	timerDock.Visible = not voteDock.Visible
	nav.Position = UDim2.new(1, -margin, 0, margin + (timerDock.Visible and 55 or 0))
	voteLayout.FillDirectionMaxCells = columns
	voteLayout.CellSize = UDim2.new(1 / columns, if wideVote then -3 else 0, 0, choiceHeight)
	local noticeBottom = if shade.Visible then 8 elseif voteDock.Visible then bottom + voteHeight + 7 else bottom
	toast.Position = UDim2.new(0.5, 0, 1, -noticeBottom)
end

local function updateHud()
	local tint = style.memory[state.theme] or color.accent
	hullStroke.Color = tint
	hullStroke.Transparency = 0.48
	phaseLabel.TextColor3 = tint
	fill.BackgroundColor3 = tint
	title.Text = if state.phase == "Vote" and state.participating then "The Elevator Remembers" else state.title or "The Last Elevator"
	objective.Text = state.objective or "Every floor is a new world."
	local phase = state.phase
	if not state.participating and phase ~= "Lobby" and phase ~= "Results" then
		phaseLabel.Text = "NEXT DEPARTURE"
	elseif phase == "Mission" and state.floorIndex and state.floorIndex > 0 then
		phaseLabel.Text = string.format("FLOOR %02d / %02d", state.floorIndex, state.floorCount or 4)
	elseif state.phase == "Lobby" and state.playerCount then
		phaseLabel.Text = string.format("DEPARTURE  ·  %d / %d", state.playerCount, state.capacity or 8)
	else
		phaseLabel.Text = phaseNames[phase] or "THE LAST ELEVATOR"
	end
	timerCaption.Text = if not state.participating and phase ~= "Lobby" and phase ~= "Results" then "CREW TIMER" else timerNames[phase] or "TIME LEFT"
	local current, total = state.current or 0, state.total or 0
	if total > 0 then
		local hint = state.hint and state.hint ~= state.objective and state.hint or ""
		detail.Text = string.format("%d / %d   %s", current, total, hint)
	elseif state.returned and state.phase == "Return" then
		detail.Text = "You're safely back in the elevator."
	elseif state.outcome and state.outcome ~= "" then
		detail.Text = state.outcome
	elseif state.hint and state.hint ~= "" then
		detail.Text = state.hint
	elseif state.phase == "Lobby" then
		detail.Text = state.showroom and "In showroom" or state.ready and "Boarding automatically · Sit out to stay here" or "Sitting out · Board to join"
	elseif not state.participating then
		detail.Text = "Waiting for the next departure"
	else
		detail.Text = ""
	end
	detail.Visible = detail.Text ~= ""
	danger.Text = state.danger or ""
	if danger.Text:match("^CROSS") or danger.Text:match("^BRAKE / CROSS") then
		danger.TextColor3 = color.success
	elseif danger.Text:match("^TRAINING") then
		danger.TextColor3 = color.light
	else
		danger.TextColor3 = color.warning
	end
	danger.Visible = state.participating and state.phase == "Mission" and danger.Text ~= ""
	pingButton.Visible = state.participating and state.phase == "Mission"
	progress.Visible = total > 0
	if total > 0 then
		fill.Size = UDim2.fromScale(math.clamp(current / total, 0, 1), 1)
	end
	primary.Visible = phase == "Lobby" or phase == "Results" or state.showroom == true or not state.participating
		or phase == "Vote" or (phase == "Return" and not state.returned)
	primary.Text = if state.phase == "Vote" and state.participating then "Vote"
		elseif state.phase == "Results" then "Results"
		elseif state.showroom then "Cabin"
		elseif state.phase == "Return" and state.participating then state.returned and "Aboard" or "Return"
		elseif state.phase == "Lobby" then state.ready and "Sit out" or "Board"
		elseif not state.participating then state.ready and "Queued" or "Board next"
		else "Journey"
end

local function updateTimer()
	local remaining = if state.deadline and state.deadline > 0 then math.max(0, math.ceil(state.deadline - Workspace:GetServerTimeNow())) else nil
	timer.Text = if remaining then string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60) elseif state.phase == "Lobby" then "WAIT" else "––:––"
	timer.TextColor3 = if remaining and remaining <= 10 and (state.phase == "Mission" or state.phase == "Ending") then color.warning else style.memory[state.theme] or color.accent
	if voteDock.Visible then
		voteTimer.Text = if remaining then string.format("%02ds", remaining) else "···"
	end
end

stateEvent.OnClientEvent:Connect(function(newState)
	if type(newState) ~= "table" then
		return
	end
	local previousPhase = state.phase
	local previousRoom = state.showroom
	state = newState
	updateVote()
	updateHud()
	if state.outcome and toastText.Text == state.outcome then
		toast.Visible = false
	end
	layout()
	updateTimer()
	if previousPhase ~= state.phase then
		arrivalGeneration += 1
		arrival.Visible = false
		if state.participating and (state.phase == "Mission" or state.phase == "Ending") and not modalTab then
			arrivalRoute.Text = if state.phase == "Ending" then "FINAL DESTINATION" else "NOW ARRIVING  /  " .. (state.floorNumber or "")
			arrivalName.Text = state.title or ""
			arrival.Visible = true
			local generation = arrivalGeneration
			task.delay(2.8, function()
				if generation == arrivalGeneration then
					arrival.Visible = false
				end
			end)
		end
		if modalTab == "Results" and state.phase ~= "Results" then
			closeModal()
		end
		if state.phase == "Vote" and state.participating then
			if modalTab then
				closeModal()
			end
		elseif state.phase == "Results" and state.summary then
			routeOpen, choicesOpen = false, false
			openModal("Results")
		end
	elseif modalTab == "Results" or modalTab == "Showroom" or modalTab == "Hub" then
		renderModal(true)
	end
	if state.showroom ~= previousRoom and state.showroom then
		openModal("Showroom")
	end
end)

profileEvent.OnClientEvent:Connect(function(newProfile)
	if type(newProfile) ~= "table" then
		return
	end
	profile = newProfile
	profile.owned = profile.owned or {}
	profile.equipped = profile.equipped or {}
	profile.offers = profile.offers or {}
	profile.settings = profile.settings or {}
	reduceCosmetics(profile.settings.reduceEffects == true, profile.settings.reduceFlashing == true)
	local group = SoundService:FindFirstChild("ElevatorAudio")
	if group and group:IsA("SoundGroup") then
		group.Volume = profile.settings.audioVolume or 0.7
	end
	if modalTab and modalTab ~= "Results" then
		renderModal(true)
	end
end)

noticeEvent.OnClientEvent:Connect(function(message)
	if type(message) ~= "string" then
		return
	end
	if message == "@boutique" then
		openModal("Boutique")
	elseif message == "@showroom" then
		openModal("Showroom")
	else
		if message ~= state.outcome then
			showNotice(message)
		end
	end
end)

ContextActionService:BindAction("ElevatorMenu", function(_, inputState)
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if modalTab then
		closeModal()
	else
		openModal("Hub")
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.ButtonY, Enum.KeyCode.J)

ContextActionService:BindAction("ElevatorMenuBack", function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		if modalTab then
			closeModal()
			return Enum.ContextActionResult.Sink
		end
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(voteDock) then
			GuiService.SelectedObject = nil
			return Enum.ContextActionResult.Sink
		end
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonB)

local nextTick = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now >= nextTick then
		nextTick = now + 0.12
		updateTimer()
	end
end)

local previousWideShop, previousTallPreview
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	local wideShop, tallPreview = safe.AbsoluteSize.X >= 640, safe.AbsoluteSize.Y >= 480
	local changed = wideShop ~= previousWideShop or tallPreview ~= previousTallPreview
	previousWideShop, previousTallPreview = wideShop, tallPreview
	if changed and modalTab == "Boutique" then
		renderModal(true)
	else
		layout()
	end
end)
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
updateHud()
layout()
action:FireServer("sync")
