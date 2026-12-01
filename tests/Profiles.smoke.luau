-- Executed by Test-Profiles.ps1. Services here are test doubles, with synthetic IDs.
local function equal(actual, expected, label)
	assert(actual == expected, label .. " expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function signal()
	local listeners = {}
	return {
		Connect = function(_, callback)
			table.insert(listeners, callback)
		end,
		Fire = function(_, ...)
			for _, callback in listeners do
				callback(...)
			end
		end,
	}
end

local function drive(callback)
	local thread = coroutine.create(callback)
	for _ = 1, 100 do
		local ok, result = coroutine.resume(thread)
		assert(ok, debug.traceback(thread, tostring(result)))
		if coroutine.status(thread) == "dead" then
			return result
		end
	end
	error("Mock coroutine did not complete")
end

local sequence = 0

local function newServer(options)
	local players = { PlayerAdded = signal(), PlayerRemoving = signal(), list = {} }
	function players:GetPlayers()
		return self.list
	end
	function players:GetPlayerByUserId(id)
		for _, player in self.list do
			if player.UserId == id then
				return player
			end
		end
	end
	local store = options.store or { values = {}, metadata = {}, writes = 0 }
	function store:UpdateAsync(key, transform)
		if self.fail and not self.ambiguous then
			error("Mock store is down")
		end
		local keyInfo = {
			GetMetadata = function()
				return self.metadata[key] or {}
			end,
		}
		local newValue, _, metadata = transform(self.values[key], keyInfo)
		if newValue then
			self.writes += 1
			self.values[key] = newValue
			self.metadata[key] = metadata
		end
		if self.fail then
			error("Mock write committed, but acknowledgement was lost")
		end
		return newValue
	end
	local platform = {
		PromptGamePassPurchaseFinished = signal(),
		PromptProductPurchaseFinished = signal(),
		passes = {},
		prompts = {},
	}
	function platform:UserOwnsGamePassAsync(userId, passId)
		assert(userId == 100)
		return self.passes[passId] == true
	end
	function platform:PromptGamePassPurchase(player, passId)
		table.insert(self.prompts, { player, passId, "pass" })
	end
	function platform:PromptProductPurchase(player, productId)
		table.insert(self.prompts, { player, productId, "bundle" })
	end
	local shared = { WaitForChild = function(_, name) return name end }
	local services = {
		Players = players,
		MarketplaceService = platform,
		RunService = { IsStudio = function() return options.studio == true end },
		ReplicatedStorage = { WaitForChild = function() return shared end },
		DataStoreService = {
			GetDataStore = function()
				if options.offline then error("Mock data store open failed") end
				return store
			end,
		},
		HttpService = {
			GenerateGUID = function()
				sequence += 1
				return "mock-session-" .. tostring(sequence)
			end,
		},
	}
	local gameMock = {
		CreatorId = 100,
		CreatorType = "User",
		PlaceId = 500,
		GetService = function(_, name) return assert(services[name], name) end,
		BindToClose = function() end,
	}
	local modules = {}
	local warnings, notices = {}, {}
	local environment = {
		game = gameMock,
		workspace = { GetServerTimeNow = function() return 100 end },
		script = { Parent = { ProfileStore = "ProfileStore", Purchases = "Purchases", PurchasesConfig = "PurchasesConfig" } },
		require = function(name) return assert(modules[name], name) end,
		Enum = { CreatorType = { User = "User" }, ProductPurchaseDecision = { PurchaseGranted = "Granted", NotProcessedYet = "Waiting" } },
		Color3 = { fromRGB = function(r, g, b) return { r, g, b } end },
		warn = function(...) table.insert(warnings, { ... }) end,
		task = {
			wait = coroutine.yield,
			spawn = function(callback, ...)
				local thread = coroutine.create(callback)
				local ok, message = coroutine.resume(thread, ...)
				assert(ok, debug.traceback(thread, tostring(message)))
				-- Periodic jobs remain suspended in this deterministic mock.
			end,
		},
	}
	for _, name in { "Config", "Catalog", "ProfileStore", "PurchasesConfig", "Purchases", "Profiles" } do
		modules[name] = factories[name](environment)
		if name == "PurchasesConfig" and options.configure then
			options.configure(modules[name])
		end
	end
	local profiles = modules.Profiles
	profiles.Init(function() end, function(_, message) table.insert(notices, message) end)
	local player = { UserId = 100, attributes = {}, SetAttribute = function(self, key, value) self.attributes[key] = value end }
	local function join()
		player.Parent = players
		table.insert(players.list, player)
		drive(function() players.PlayerAdded:Fire(player) end)
	end
	local function leave()
		drive(function() players.PlayerRemoving:Fire(player) end)
		player.Parent = nil
		table.clear(players.list)
	end
	return profiles, player, join, leave, store, platform
end

local function economy()
	local profiles, player, join, _, store = newServer({ studio = true })
	join()
	equal(profiles.Snapshot(player).status, "studio", "Studio data status")
	equal(profiles.Snapshot(player).canBuy, false, "Studio prompt gate")
	equal(profiles.Handle(player, "buy", "sparkRunner"), false, "Studio prompt rejection")
	equal(profiles.DiscoverFloor(player, "market"), 4, "first floor discovery")
	equal(profiles.DiscoverFloor(player, "market"), 0, "floor discovery dedupe")
	equal(profiles.CompleteFloor(player, "market", "one"), 22, "mission reward")
	equal(profiles.CompleteFloor(player, "market", "one"), 0, "mission reward dedupe")
	profiles.CompleteFloor(player, "diner", "one")
	profiles.CompleteFloor(player, "castle", "one")
	equal(profiles.Owns(player, "rookieGlow"), true, "three-floor cosmetic")
	equal(profiles.Handle(player, "equip", "rookieGlow"), true, "equip owned trail")
	equal(player.attributes.EquippedTrail, "rookieGlow", "trail replication")
	equal(profiles.Handle(player, "equip", "rookieGlow"), true, "unequip owned trail")
	equal(player.attributes.EquippedTrail, "", "unequip replication")
	equal(profiles.Handle(player, "equip", "nib"), false, "cannot equip unowned cosmetic")
	equal(profiles.Handle(player, "tokenBuy", "rusted"), false, "insufficient tokens")
	equal(profiles.Discover(player, "vault_index"), 12, "hidden puzzle reward")
	equal(profiles.Discover(player, "vault_index"), 0, "secret reward dedupe")
	equal(profiles.Owns(player, "clockwork"), true, "clockwork puzzle unlock")
	equal(profiles.FinishJourney(player, "garden", "one"), 48, "journey and first ending")
	equal(profiles.FinishJourney(player, "garden", "one"), 0, "journey reward dedupe")
	equal(profiles.CompleteFloor(player, "moon", "one"), 0, "finished journey immutable")
	equal(profiles.Owns(player, "forgottenStar"), true, "ending cosmetic")
	for index = 2, 8 do
		equal(profiles.FinishJourney(player, "garden", "run-" .. index), 30, "repeat ending has no bonus")
	end
	equal(profiles.Owns(player, "paperLantern"), true, "five-journey cosmetic")
	local tokens = profiles.Snapshot(player).tokens
	equal(profiles.Handle(player, "tokenBuy", "rusted"), true, "buy token cosmetic")
	equal(profiles.Snapshot(player).tokens, tokens - 300, "exact token debit")
	equal(profiles.Handle(player, "tokenBuy", "rusted"), false, "duplicate token purchase rejected")
	equal(profiles.Handle(player, "settings", "audioVolume", 0 / 0), false, "non-finite setting rejected")
	equal(profiles.Handle(player, "settings", "reduceEffects", true), true, "accessibility setting")
	equal(profiles.Handle(player, "showroom", "display", "garden"), true, "owned souvenir display")
	equal(profiles.Handle(player, "showroom", "display", "moon_echo"), false, "unowned souvenir rejected")
	equal(profiles.Handle(player, "showroom", "light", "stars"), false, "unowned pass feature rejected")
	equal(profiles.Handle(player, "devGrant", "vipExplorer"), true, "Studio owner VIP preview")
	equal(profiles.Owns(player, "vipTitle"), true, "VIP title entitlement")
	equal(profiles.Handle(player, "emote", "salute"), true, "VIP emote")
	equal(profiles.Handle(player, "emote", "salute"), false, "VIP emote throttle")
	equal(store.writes, 0, "Studio test preview writes nothing")
end

local function liveConfig(config)
	config.Enabled = true
	config.EnableBundles = true
	config.PassIds.sparkRunner = 101
	config.PassIds.nib = 102
	config.BundleIds.starterGlow = 201
	config.BundleIds.cosmicDuo = 202
end

local function transactions()
	local profiles, player, join, leave, store, platform = newServer({ configure = liveConfig })
	join()
	equal(profiles.Snapshot(player).status, "ready", "live profile loaded")
	equal(profiles.Handle(player, "devGrant", "vipExplorer"), false, "live server denies developer grant")
	equal(profiles.Snapshot(player).offers.starterGlow, 201, "bundle offer available")
	equal(profiles.Handle(player, "buy", "starterGlow"), true, "bundle prompt opened")
	equal(platform.prompts[1][3], "bundle", "bundle prompt type")
	equal(profiles.Handle(player, "buy", "nib"), false, "reserved bundle blocks competing prompt")
	platform.PromptProductPurchaseFinished:Fire(100, 201, false)
	equal(profiles.Owns(player, "nib"), false, "closing prompt grants no entitlement")
	platform.passes[101] = true
	equal(profiles.Handle(player, "buy", "starterGlow"), false, "verified overlapping pass blocks bundle")
	drive(function() platform.PromptGamePassPurchaseFinished:Fire(player, 102, true) end)
	equal(profiles.Owns(player, "nib"), false, "Game Pass event without ownership grants nothing")
	local receipt = { ProductId = 201, PlayerId = 100, PurchaseId = "mock-receipt-1" }
	equal(platform.ProcessReceipt(receipt), "Granted", "receipt acknowledgement")
	equal(profiles.Owns(player, "nib"), true, "receipt grants companion")
	equal(profiles.Owns(player, "starterGlow"), true, "receipt grants bundle ownership")
	equal(store.values.u_100.receipts[receipt.PurchaseId], true, "durable receipt record")
	equal(store.values.u_100.owned.sparkRunner, true, "durable trail grant")
	local writes = store.writes
	equal(platform.ProcessReceipt(receipt), "Granted", "duplicate receipt acknowledgement")
	equal(store.writes, writes, "duplicate receipt does not write")
	equal(platform.ProcessReceipt({ ProductId = 500, PlayerId = 100, PurchaseId = "unknown" }), "Waiting", "unknown receipt deferred")
	profiles.DiscoverFloor(player, "market")
	profiles.Handle(player, "equip", "nib")
	profiles.Handle(player, "settings", "reduceEffects", true)
	local otherProfiles, otherPlayer, otherJoin, otherLeave = newServer({ store = store, configure = liveConfig })
	otherJoin()
	equal(otherProfiles.Snapshot(otherPlayer).status, "offline", "active lease fences simultaneous server")
	otherProfiles.DiscoverFloor(otherPlayer, "moon")
	otherLeave()
	leave()
	local reloaded, newPlayer, rejoin, endSession, _, newPlatform = newServer({
		store = store,
		configure = function(config)
			liveConfig(config)
			config.Enabled = false
		end,
	})
	rejoin()
	equal(reloaded.Snapshot(newPlayer).status, "ready", "lease released and can be acquired")
	equal(reloaded.Snapshot(newPlayer).tokens, 4, "progress reloaded")
	equal(reloaded.Snapshot(newPlayer).floors.moon, nil, "offline fallback cannot overwrite live profile")
	equal(reloaded.Owns(newPlayer, "nib"), true, "bundle entitlement reloaded")
	equal(newPlayer.attributes.EquippedCompanion, "nib", "equipment reloaded")
	equal(reloaded.Snapshot(newPlayer).settings.reduceEffects, true, "settings reloaded")
	equal(reloaded.Snapshot(newPlayer).canBuy, false, "disabled live prompting")
	local pending = { ProductId = 202, PlayerId = 100, PurchaseId = "mock-ambiguous-receipt" }
	store.fail, store.ambiguous = true, true
	equal(drive(function() return newPlatform.ProcessReceipt(pending) end), "Waiting", "unconfirmed write defers receipt")
	equal(reloaded.Snapshot(newPlayer).status, "unsaved", "save failure surfaced")
	equal(reloaded.Owns(newPlayer, "orbit"), false, "unconfirmed grant is not advertised")
	store.fail = false
	endSession()
	equal(store.values.u_100.receipts[pending.PurchaseId], true, "confirmed receipt survives stale session save")
	equal(store.values.u_100.owned.orbit, true, "confirmed entitlement survives stale session save")
end

economy()
transactions()
print("Profile smoke checks passed (mock services).")
