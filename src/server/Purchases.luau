local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Purchases = {}
local PROMPT_SECONDS = 180
local RESERVATION_SECONDS = 900
local WAITING = Enum.ProductPurchaseDecision.NotProcessedYet
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted

local function validId(id)
	return type(id) == "number" and id >= 1 and id <= 9007199254740991 and id % 1 == 0
end

local function registerOffers(source, catalog, bundles)
	local counts = {}
	for key, id in source do
		local item = catalog.ById[key]
		if item and item.targetRobux and (item.kind == "bundle") == bundles and validId(id) then
			counts[id] = (counts[id] or 0) + 1
		end
	end
	local byItem, byId = {}, {}
	for key, id in source do
		local item = catalog.ById[key]
		if item and item.targetRobux and (item.kind == "bundle") == bundles and validId(id) then
			if counts[id] == 1 then
				byItem[key] = id
				byId[id] = item
			else
				warn("[Last Elevator] Duplicate marketplace ID is disabled:", id)
			end
		end
	end
	return byItem, byId
end

function Purchases.new(config, catalog, callbacks)
	local passIds, passById = registerOffers(config.PassIds, catalog, false)
	local bundleIds, bundleById = registerOffers(config.BundleIds, catalog, true)
	local activeOffers = {}
	local receiptProducts = {}

	for id, item in bundleById do
		receiptProducts[id] = { name = item.name, id = item.id, contents = item.contents }
	end
	for id, contents in config.RetiredBundleContents do
		if validId(id) and type(contents) == "table" and #contents > 0 then
			if receiptProducts[id] then
				warn("[Last Elevator] Use distinct IDs for active and retired bundle products:", id)
			else
				local valid = true
				for _, key in contents do
					local item = catalog.ById[key]
					if not item or item.kind == "bundle" then
						valid = false
						break
					end
				end
				if valid then
					receiptProducts[id] = { name = "Archive Bundle", contents = table.clone(contents) }
				end
			end
		end
	end
	for _, item in catalog.Items do
		if item.release and passIds[item.id] then
			activeOffers[item.id] = passIds[item.id]
		elseif item.release and config.EnableBundles and bundleIds[item.id] and not config.RetiredBundleContents[bundleIds[item.id]] then
			local fullyConfigured = true
			for _, key in item.contents do
				if not passIds[key] or not catalog.ById[key].release then
					fullyConfigured = false
					break
				end
			end
			if fullyConfigured then
				activeOffers[item.id] = bundleIds[item.id]
			end
		end
	end

	local function activeReservation(profile)
		local reservation = profile.data.pendingBundle
		return reservation and not profile.data.owned[reservation.id] and os.time() - reservation.at < RESERVATION_SECONDS
	end

	local function activePrompt(profile)
		local prompt = profile.pendingPrompt
		if prompt and os.clock() - prompt.at < PROMPT_SECONDS then
			return prompt
		end
		return nil
	end

	local function ownershipReason(profile, item)
		if callbacks.owns(profile, item.id) then
			return "Already owned."
		end
		if item.contents then
			for _, key in item.contents do
				if callbacks.owns(profile, key) then
					return "Includes an item you already own."
				end
			end
		end
		return nil
	end

	local function blockedReason(profile, item)
		local overlap = ownershipReason(profile, item)
		if overlap then
			return overlap
		end
		if activeReservation(profile) then
			return "An earlier bundle purchase is still settling."
		end
		if activePrompt(profile) or profile.purchaseChecking then
			return "A purchase prompt is already open."
		end
		return nil
	end

	local function offers(profile)
		if not config.Enabled or RunService:IsStudio() or profile.status ~= "ready" or profile.closing then
			return {}, {}
		end
		local blocked = {}
		for id in activeOffers do
			blocked[id] = blockedReason(profile, catalog.ById[id])
		end
		return table.clone(activeOffers), blocked
	end

	local function verifyPass(profile, itemId)
		if profile.closing or profile.player.Parent ~= Players or profile.player.UserId <= 0 then
			return nil
		end
		local ok, owned = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, profile.player.UserId, passIds[itemId])
		if not ok or profile.closing then
			return nil
		end
		-- A verification that was already in flight cannot undo a completed purchase.
		profile.passOwned[itemId] = profile.passOwned[itemId] == true or owned == true
		return profile.passOwned[itemId]
	end

	local function refresh(profile)
		for id in passIds do
			task.spawn(function()
				local owned
				for attempt = 1, 3 do
					owned = verifyPass(profile, id)
					if owned ~= nil or profile.closing then
						break
					end
					task.wait(attempt)
				end
				if owned then
					callbacks.publish(profile)
				end
			end)
		end
	end

	local function reserveBundle(profile, itemId, productId)
		local reservation = { id = itemId, productId = productId, at = os.time() }
		return callbacks.persist(profile, false, function(snapshot)
			snapshot.pendingBundle = reservation
			return function(data)
				data.pendingBundle = reservation
			end
		end)
	end

	local function clearReservation(profile, productId)
		return callbacks.persist(profile, false, function(snapshot)
			local pending = snapshot.pendingBundle
			if not pending or pending.productId ~= productId then
				return nil
			end
			snapshot.pendingBundle = nil
			return function(data)
				data.pendingBundle = nil
			end
		end)
	end

	local function prompt(profile, item)
		local configured = offers(profile)
		local robloxId = configured[item.id]
		if not robloxId then
			return false, "Robux purchases for this item are unavailable."
		end
		local blocked = blockedReason(profile, item)
		if blocked then
			return false, blocked
		end
		profile.purchaseChecking = true
		local isBundle = item.kind == "bundle"
		for _, id in (item.contents or { item.id }) do
			local owned = verifyPass(profile, id)
			if owned == nil or owned or callbacks.owns(profile, id) then
				profile.purchaseChecking = false
				callbacks.publish(profile)
				if owned or callbacks.owns(profile, id) then
					return false, "This offer includes a cosmetic you already own."
				end
				return false, "Roblox could not verify ownership. Try again in a moment."
			end
		end
		if profile.closing or profile.status ~= "ready" then
			profile.purchaseChecking = false
			return false, "The archive must be able to save purchases."
		end
		blocked = ownershipReason(profile, item)
		if blocked then
			profile.purchaseChecking = false
			callbacks.publish(profile)
			return false, blocked
		end
		if isBundle and not reserveBundle(profile, item.id, robloxId) then
			profile.purchaseChecking = false
			callbacks.publish(profile)
			return false, "The bundle could not be reserved safely."
		end
		blocked = ownershipReason(profile, item)
		if profile.closing or blocked then
			if blocked and isBundle and not profile.closing then
				clearReservation(profile, robloxId)
			end
			profile.purchaseChecking = false
			callbacks.publish(profile)
			return false, blocked or "The player session closed."
		end
		profile.pendingPrompt = { id = robloxId, bundle = isBundle, at = os.clock() }
		profile.purchaseChecking = false
		local call = if isBundle then MarketplaceService.PromptProductPurchase else MarketplaceService.PromptGamePassPurchase
		local ok, reason = pcall(call, MarketplaceService, profile.player, robloxId)
		if not ok then
			if isBundle then
				clearReservation(profile, robloxId)
			end
			profile.pendingPrompt = nil
			callbacks.publish(profile)
			warn("[Last Elevator] Marketplace prompt could not open:", reason)
			return false, "Roblox could not open this purchase prompt."
		end
		callbacks.publish(profile)
		return true, "Roblox purchase prompt opened."
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
		local profile = callbacks.sessions[player]
		local item = passById[passId]
		if not profile or not item then
			return
		end
		local current = profile.pendingPrompt
		if wasPurchased then
			local owned
			for attempt = 1, 3 do
				owned = verifyPass(profile, item.id)
				if owned or profile.closing then
					break
				end
				task.wait(attempt)
			end
			if owned then
				callbacks.notice(profile, item.name .. " added to your inventory.")
			else
				callbacks.notice(profile, "Roblox is still verifying this pass. Rejoin to refresh ownership.")
			end
		end
		if current and not current.bundle and current.id == passId and profile.pendingPrompt == current then
			profile.pendingPrompt = nil
		end
		callbacks.publish(profile)
	end)

	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, promptReportedPurchase)
		local player = Players:GetPlayerByUserId(userId)
		local profile = if player then callbacks.sessions[player] else nil
		local current = if profile then profile.pendingPrompt else nil
		if current and current.bundle and current.id == productId and not promptReportedPurchase then
			-- This event only closes a canceled prompt. Entitlements come from receipts.
			clearReservation(profile, productId)
			if profile.pendingPrompt == current then
				profile.pendingPrompt = nil
			end
			callbacks.publish(profile)
		end
	end)

	MarketplaceService.ProcessReceipt = function(receipt)
		local product = receiptProducts[receipt.ProductId]
		local purchaseId = receipt.PurchaseId
		if not product or type(purchaseId) ~= "string" or #purchaseId > 100 then
			return WAITING
		end
		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return WAITING
		end
		local deadline = os.clock() + 18
		local profile = callbacks.sessions[player]
		while player.Parent == Players and (not profile or profile.status == "loading") and os.clock() < deadline do
			task.wait(0.25)
			profile = callbacks.sessions[player]
		end
		if not profile or not profile.lease or profile.closing then
			return WAITING
		end
		if profile.data.receipts[purchaseId] then
			return GRANTED
		end
		local newlyRecorded = false
		local saved = callbacks.persist(profile, false, function(snapshot)
			newlyRecorded = not snapshot.receipts[purchaseId]
			snapshot.receipts[purchaseId] = true
			for _, key in product.contents do
				snapshot.owned[key] = true
			end
			if product.id then
				snapshot.owned[product.id] = true
			end
			if snapshot.pendingBundle and snapshot.pendingBundle.productId == receipt.ProductId then
				snapshot.pendingBundle = nil
			end
			return function(data)
				data.pendingBundle = snapshot.pendingBundle
			end
		end)
		if not saved then
			return WAITING
		end
		local current = profile.pendingPrompt
		if current and current.bundle and current.id == receipt.ProductId then
			profile.pendingPrompt = nil
		end
		if newlyRecorded then
			callbacks.notice(profile, product.name .. " added to your inventory.")
		end
		callbacks.publish(profile)
		return GRANTED
	end

	return { Offers = offers, Prompt = prompt, Refresh = refresh }
end

return Purchases
