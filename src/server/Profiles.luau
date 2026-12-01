local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared:WaitForChild("Catalog"))
local Config = require(Shared:WaitForChild("Config"))
local ProfileStore = require(script.Parent.ProfileStore)
local PurchaseConfig = require(script.Parent.PurchasesConfig)
local Purchases = require(script.Parent.Purchases)

local Profiles = {}
local sessions = {}
local changed
local notify
local store
local purchases
local shuttingDown = false

local AUTOSAVE_SECONDS = 65
local VERSION = 1
local MAX_COUNT = 2147483647
local REWARDS = {
	floorDiscovery = 4,
	mission = 22,
	secret = 12,
	journey = 30,
	ending = 18,
	allFloors = 20,
	allFloorSecrets = 30,
	allEndings = 30,
}
local SECRETS = {
	market_origin = true,
	diner_signal = true,
	castle_relic = true,
	arcade_archivist = true,
	moon_echo = true,
	vault_index = true,
	archive_cache = true,
}
local EMOTES = { salute = true, spark = true, compass = true, bow = true }
local LIGHT_PRESETS = { warm = true, ocean = true, stars = true }
local EQUIP_ATTRIBUTES = {
	trail = "EquippedTrail",
	companion = "EquippedCompanion",
	theme = "EquippedTheme",
	title = "EquippedTitle",
}
local FLAG_FIELDS = { "floors", "missions", "secrets", "endings", "souvenirs", "achievements", "encounters", "owned", "receipts" }

local function isFinite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function count(value)
	return if isFinite(value) then math.clamp(math.floor(value), 0, MAX_COUNT) else 0
end

local function validString(value, maximum)
	return type(value) == "string" and #value <= maximum
end

local function settingsFor(value)
	value = if type(value) == "table" then value else {}
	return {
		reduceEffects = value.reduceEffects == true,
		reduceFlashing = value.reduceFlashing == true,
		audioVolume = if isFinite(value.audioVolume) then math.clamp(value.audioVolume, 0, 1) else 0.7,
	}
end

local function normalize(value)
	if value ~= nil and type(value) ~= "table" then
		return nil
	end
	value = value or {}
	if value.version ~= nil and value.version ~= VERSION then
		return nil
	end
	local counts = if type(value.counts) == "table" then value.counts else {}
	local showroom = if type(value.showroom) == "table" then value.showroom else {}
	local data = {
		version = VERSION,
		tokens = count(value.tokens),
		counts = { floors = count(counts.floors), journeys = count(counts.journeys) },
		equipped = {},
		settings = settingsFor(value.settings),
		showroom = {
			light = if validString(showroom.light, 16) and LIGHT_PRESETS[showroom.light] then showroom.light else "warm",
			display = if validString(showroom.display, 80) then showroom.display else "",
			decor = math.clamp(count(showroom.decor), 1, 3),
		},
	}
	for _, key in FLAG_FIELDS do
		local flags = {}
		if type(value[key]) == "table" then
			for id, enabled in value[key] do
				if enabled == true and validString(id, 100) then
					flags[id] = true
				end
			end
		end
		data[key] = flags
	end
	if type(value.equipped) == "table" then
		for kind in EQUIP_ATTRIBUTES do
			local id = value.equipped[kind]
			local item = if validString(id, 64) then Catalog.ById[id] else nil
			if item and item.kind == kind then
				data.equipped[kind] = id
			end
		end
	end
	local pending = value.pendingBundle
	if type(pending) == "table" and validString(pending.id, 64) and isFinite(pending.productId)
		and pending.productId > 0 and pending.productId % 1 == 0 and isFinite(pending.at)
	then
		data.pendingBundle = { id = pending.id, productId = pending.productId, at = pending.at }
	end
	return data
end

local function owns(profile, id)
	if not profile then
		return false
	end
	if id == "vipTitle" then
		return owns(profile, "vipExplorer")
	end
	return profile.data.owned[id] == true or profile.passOwned[id] == true or profile.testOwned[id] == true
end

function Profiles.Owns(player, id)
	return type(id) == "string" and owns(sessions[player], id)
end

local function visibleEquipped(profile)
	local equipped = {}
	if profile then
		for kind, id in profile.data.equipped do
			if owns(profile, id) then
				equipped[kind] = id
			end
		end
	end
	return equipped
end

function Profiles.Snapshot(player)
	local profile = sessions[player]
	local data = if profile then profile.data else normalize(nil)
	local owned = {}
	if profile then
		for _, item in Catalog.Items do
			if owns(profile, item.id) then
				owned[item.id] = true
			end
		end
	end
	local offers, blockedOffers = {}, {}
	if profile and purchases then
		offers, blockedOffers = purchases.Offers(profile)
	end
	local showroom = table.clone(data.showroom)
	if not owns(profile, "masterCurator") then
		showroom.light = "warm"
		showroom.decor = 1
	end
	return {
		status = if profile then profile.status else "loading",
		tokens = data.tokens,
		floors = table.clone(data.floors),
		missions = table.clone(data.missions),
		secrets = table.clone(data.secrets),
		endings = table.clone(data.endings),
		souvenirs = table.clone(data.souvenirs),
		achievements = table.clone(data.achievements),
		encounters = table.clone(data.encounters),
		counts = table.clone(data.counts),
		owned = owned,
		equipped = visibleEquipped(profile),
		settings = table.clone(data.settings),
		showroom = showroom,
		studioTest = profile ~= nil and profile.studioTest and profile.status == "studio",
		canBuy = next(offers) ~= nil,
		offers = offers,
		blockedOffers = blockedOffers,
	}
end

local function publish(profile)
	local player = profile.player
	if profile.closing or player.Parent ~= Players then
		return
	end
	local equipped = visibleEquipped(profile)
	for kind, attribute in EQUIP_ATTRIBUTES do
		player:SetAttribute(attribute, equipped[kind] or "")
	end
	player:SetAttribute("VIPExplorer", owns(profile, "vipExplorer"))
	if changed then
		changed(player, Profiles.Snapshot(player))
	end
end

local function giveNotice(profile, message)
	if notify and not profile.closing and profile.player.Parent == Players then
		notify(profile.player, message)
	end
end

local function grantAchievement(data, id, cosmetic, bonus)
	if not data.achievements[id] then
		data.achievements[id] = true
		data.tokens = math.min(MAX_COUNT, data.tokens + (bonus or 0))
	end
	if cosmetic then
		data.owned[cosmetic] = true
	end
end

local function unlock(data)
	if data.counts.floors >= 3 then
		grantAchievement(data, "three_floors", "rookieGlow")
	end
	if data.counts.journeys >= 5 then
		grantAchievement(data, "five_journeys", "paperLantern")
	end
	local allFloors = true
	for id in Config.Floors do
		if not data.floors[id] then
			allFloors = false
			break
		end
	end
	if allFloors then
		grantAchievement(data, "all_floors", "archivistTitle", REWARDS.allFloors)
	end
	local secrets = data.secrets
	if secrets.market_origin and secrets.diner_signal and secrets.castle_relic and secrets.arcade_archivist and secrets.moon_echo then
		grantAchievement(data, "all_floor_secrets", nil, REWARDS.allFloorSecrets)
	end
	if data.secrets.vault_index then
		grantAchievement(data, "clockwork_puzzle", "clockwork")
	end
	if data.endings.garden and data.endings.vault and data.endings.broken then
		grantAchievement(data, "all_endings", nil, REWARDS.allEndings)
	end
end

local function rewardProgress(profile, amount)
	local data = profile.data
	local previous = data.tokens
	data.tokens = math.min(MAX_COUNT, data.tokens + amount)
	unlock(data)
	publish(profile)
	return data.tokens - previous
end

local function gameplayProfile(player)
	local profile = sessions[player]
	if profile and profile.status ~= "loading" and not profile.closing then
		return profile
	end
	return nil
end

local function rewardRun(profile, runId)
	if not isFinite(runId) and not validString(runId, 100) then
		return nil
	end
	local run = profile.runs[runId]
	if not run then
		run = { missions = {}, finished = false }
		profile.runs[runId] = run
		table.insert(profile.runOrder, runId)
		if #profile.runOrder > 8 then
			profile.runs[table.remove(profile.runOrder, 1)] = nil
		end
	end
	return run
end

function Profiles.DiscoverFloor(player, id)
	local profile = gameplayProfile(player)
	if not profile or not Config.Floors[id] or profile.data.floors[id] then
		return 0
	end
	profile.data.floors[id] = true
	return rewardProgress(profile, REWARDS.floorDiscovery)
end

function Profiles.CompleteFloor(player, id, runId)
	local profile = gameplayProfile(player)
	if not profile or not Config.Floors[id] then
		return 0
	end
	local run = rewardRun(profile, runId)
	if not run or run.finished or run.missions[id] then
		return 0
	end
	run.missions[id] = true
	profile.data.floors[id] = true
	profile.data.missions[id] = true
	profile.data.counts.floors = math.min(MAX_COUNT, profile.data.counts.floors + 1)
	return rewardProgress(profile, REWARDS.mission)
end

function Profiles.Discover(player, id)
	local profile = gameplayProfile(player)
	if not profile or not SECRETS[id] or profile.data.secrets[id] then
		return 0
	end
	profile.data.secrets[id] = true
	profile.data.souvenirs[id] = true
	profile.data.encounters[id] = true
	return rewardProgress(profile, REWARDS.secret)
end

function Profiles.FinishJourney(player, endingId, runId)
	local profile = gameplayProfile(player)
	if not profile then
		return 0
	end
	local run = rewardRun(profile, runId)
	if not run or run.finished then
		return 0
	end
	run.finished = true
	local data = profile.data
	data.counts.journeys = math.min(MAX_COUNT, data.counts.journeys + 1)
	local amount = REWARDS.journey
	if endingId and Config.Endings[endingId] and not data.endings[endingId] then
		data.endings[endingId] = true
		data.souvenirs[endingId] = true
		data.encounters[endingId] = true
		grantAchievement(data, "ending_" .. endingId, "forgottenStar")
		amount += REWARDS.ending
	end
	return rewardProgress(profile, amount)
end

-- Acquire the single writer before staging any transaction. Ordinary gameplay may continue
-- during an I/O yield, so a commit merges only the fields changed by that transaction.
local function persist(profile, release, transaction, attempts)
	while profile.saving do
		task.wait()
	end
	if not profile.lease or (profile.closing and not release) then
		return false
	end
	profile.saving = true
	local snapshot = normalize(profile.data)
	local onCommit
	if transaction then
		onCommit = transaction(snapshot)
		if not onCommit then
			profile.saving = false
			return false
		end
	end
	local saved, reason = ProfileStore.write(profile.lease, snapshot, release, attempts)
	local foundGrant = false
	if saved then
		for id in saved.receipts do
			profile.data.receipts[id] = true
		end
		for id in saved.owned do
			if not profile.data.owned[id] then
				profile.data.owned[id] = true
				foundGrant = true
			end
		end
		if onCommit then
			onCommit(profile.data)
		end
	end
	local previousStatus = profile.status
	if release or reason == "lock-lost" then
		profile.lease = nil
	end
	if not release then
		profile.status = if saved then "ready" elseif profile.lease then "unsaved" else "offline"
	end
	profile.saving = false
	if previousStatus ~= profile.status or foundGrant then
		publish(profile)
	end
	if previousStatus ~= profile.status then
		if profile.status == "unsaved" then
			giveNotice(profile, "The archive is having trouble saving. Retrying automatically.")
		elseif profile.status == "offline" then
			giveNotice(profile, "This session lost its archive connection. New progress is temporary.")
		end
	end
	if not saved and release then
		warn("[Last Elevator] Profile close could not confirm a save:", profile.player.UserId, reason)
	end
	return saved ~= nil
end

local function close(profile)
	if profile.closeStarted then
		return
	end
	profile.closing = true
	profile.closeStarted = true
	if profile.status == "loading" then
		-- The loading coroutine releases any lease it receives after the player leaves.
		return
	end
	if profile.lease then
		persist(profile, true, nil, 3)
	end
	sessions[profile.player] = nil
end

local function studioTestAllowed(player)
	if not RunService:IsStudio() or not PurchaseConfig.StudioTestOwnership then
		return false
	end
	local explicit = table.find(PurchaseConfig.StudioTestUserIds, player.UserId) ~= nil
	local creator = game.CreatorType == Enum.CreatorType.User and game.CreatorId > 0 and game.CreatorId == player.UserId
	local localSolo = game.PlaceId == 0 and #Players:GetPlayers() == 1 and player.UserId > 0
	return explicit or creator or localSolo
end

local function load(player)
	if sessions[player] or shuttingDown or player.Parent ~= Players then
		return
	end
	local profile = {
		player = player,
		status = "loading",
		data = normalize(nil),
		passOwned = {},
		testOwned = {},
		runs = {},
		runOrder = {},
		studioTest = studioTestAllowed(player),
	}
	sessions[player] = profile
	if store and player.UserId > 0 then
		local lease, reason = ProfileStore.acquire(store, player.UserId, normalize)
		if lease then
			profile.lease = lease
			profile.data = lease.data
			profile.status = "ready"
		else
			profile.status = "offline"
			if not profile.closing then
				warn("[Last Elevator] Profile load failed:", player.UserId, reason)
			end
		end
	elseif RunService:IsStudio() then
		profile.status = "studio"
	else
		profile.status = "offline"
	end
	if profile.closing or player.Parent ~= Players then
		profile.closing = true
		if profile.lease then
			persist(profile, true)
		end
		sessions[player] = nil
		return
	end
	unlock(profile.data)
	publish(profile)
	if profile.status == "offline" then
		giveNotice(profile, "The archive is unavailable. You can play and your progress is temporary this session.")
	end
	task.spawn(purchases.Refresh, profile)
end

local function handleSettings(profile, id, value)
	if id == "audioVolume" and isFinite(value) and value >= 0 and value <= 1 then
		profile.data.settings[id] = value
	elseif (id == "reduceEffects" or id == "reduceFlashing") and type(value) == "boolean" then
		profile.data.settings[id] = value
	else
		return false, "That setting is unavailable."
	end
	publish(profile)
	return true, "Setting saved."
end

local function handleShowroom(profile, id, value)
	local showroom = profile.data.showroom
	if id == "display" and validString(value, 80) and (value == "" or profile.data.souvenirs[value]) then
		showroom.display = value
	elseif id == "light" and owns(profile, "masterCurator") and validString(value, 16) and LIGHT_PRESETS[value] then
		showroom.light = value
	elseif id == "decor" and owns(profile, "masterCurator") and isFinite(value) and value % 1 == 0 and value >= 1 and value <= 3 then
		showroom.decor = value
	else
		return false, "That decoration is unavailable."
	end
	publish(profile)
	return true, "Showroom updated."
end

local function handleEmote(profile, id)
	if not EMOTES[id] or not owns(profile, "vipExplorer") then
		return false, "This emote is available to VIP Explorers."
	end
	local now = workspace:GetServerTimeNow()
	if now < (profile.lastEmote or 0) + 2 then
		return false, "Give the emote a moment to finish."
	end
	profile.lastEmote = now
	profile.player:SetAttribute("ElevatorEmote", id .. ":" .. tostring(now))
	return true
end

function Profiles.Handle(player, action, id, value)
	local profile = gameplayProfile(player)
	if not profile then
		return false, "The archive is still opening."
	end
	if not validString(action, 24) or not validString(id, 80) then
		return false, "That request is unavailable."
	end
	if action == "settings" then
		return handleSettings(profile, id, value)
	elseif action == "showroom" then
		return handleShowroom(profile, id, value)
	elseif action == "emote" then
		return handleEmote(profile, id)
	end
	local item = Catalog.ById[id]
	if not item then
		return false, "That item is unavailable."
	end
	if action == "buy" then
		return purchases.Prompt(profile, item)
	elseif action == "devGrant" and profile.studioTest and profile.status == "studio" and item.targetRobux and item.kind ~= "bundle" then
		profile.testOwned[id] = if profile.testOwned[id] then nil else true
		-- This session has no persistent store.
		if not owns(profile, id) and profile.data.equipped[item.kind] == id then
			profile.data.equipped[item.kind] = nil
		end
		publish(profile)
		return true, "Studio preview ownership updated."
	elseif action == "tokenBuy" and item.tokenPrice and item.release then
		if profile.status ~= "ready" and profile.status ~= "studio" then
			return false, "The archive must be able to save this purchase."
		end
		if owns(profile, id) then
			return false, "You already own this cosmetic."
		end
		if profile.data.tokens < item.tokenPrice then
			return false, "You need more Elevator Tokens."
		end
		profile.data.tokens -= item.tokenPrice
		profile.data.owned[id] = true
		publish(profile)
		return true, item.name .. " added to your inventory."
	elseif action == "equip" and EQUIP_ATTRIBUTES[item.kind] and owns(profile, id) then
		local equipped = profile.data.equipped
		equipped[item.kind] = if equipped[item.kind] == id then nil else id
		publish(profile)
		return true, if equipped[item.kind] then item.name .. " equipped." else item.name .. " unequipped."
	end
	return false, "That action is unavailable."
end

function Profiles.Init(onChanged, onNotice)
	assert(not purchases, "Profiles.Init may only be called once")
	changed, notify = onChanged, onNotice
	if not RunService:IsStudio() or PurchaseConfig.StudioData then
		local ok, result = pcall(ProfileStore.open, PurchaseConfig.StoreName)
		if ok then
			store = result
		else
			warn("[Last Elevator] Profile store could not open:", result)
		end
	end
	purchases = Purchases.new(PurchaseConfig, Catalog, {
		sessions = sessions,
		owns = owns,
		publish = publish,
		persist = persist,
		notice = giveNotice,
	})
	Players.PlayerAdded:Connect(load)
	Players.PlayerRemoving:Connect(function(player)
		if sessions[player] then
			close(sessions[player])
		end
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	task.spawn(function()
		while not shuttingDown do
			task.wait(AUTOSAVE_SECONDS)
			if shuttingDown then
				break
			end
			for _, profile in sessions do
				if profile.lease and not profile.closing then
					task.spawn(persist, profile, false)
				end
			end
		end
	end)
	game:BindToClose(function()
		shuttingDown = true
		for _, profile in sessions do
			task.spawn(close, profile)
		end
		local deadline = os.clock() + 25
		while next(sessions) and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return Profiles
