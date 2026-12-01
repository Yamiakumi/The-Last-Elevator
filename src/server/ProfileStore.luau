local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local ProfileStore = {}
local LOCK_SECONDS = 210
local LOCK_ID = "ElevatorSession"
local LOCK_UNTIL = "ElevatorSessionUntil"

function ProfileStore.open(name)
	return DataStoreService:GetDataStore(name)
end

local function metadataFor(keyInfo)
	return if keyInfo then table.clone(keyInfo:GetMetadata()) else {}
end

local function retry(attempts, callback)
	local lastError
	for attempt = 1, attempts do
		local ok, result, reason = pcall(callback)
		if ok and result ~= nil then
			return result, nil
		end
		lastError = if ok then reason else tostring(result)
		if lastError == "lock-lost" or lastError == "incompatible" then
			break
		end
		if attempt < attempts then
			task.wait(math.min(4, 0.5 * 2 ^ (attempt - 1)) + math.random() * 0.2)
		end
	end
	return nil, lastError
end

function ProfileStore.acquire(store, userId, normalize)
	local key = "u_" .. tostring(userId)
	local sessionId = HttpService:GenerateGUID(false)
	local result, err = retry(6, function()
		local reason
		local value = store:UpdateAsync(key, function(previous, keyInfo)
			local metadata = metadataFor(keyInfo)
			local now = os.time()
			if metadata[LOCK_ID] and metadata[LOCK_ID] ~= sessionId and (tonumber(metadata[LOCK_UNTIL]) or 0) > now then
				reason = "locked"
				return nil
			end
			local normalized = normalize(previous)
			if not normalized then
				reason = "incompatible"
				return nil
			end
			metadata[LOCK_ID] = sessionId
			metadata[LOCK_UNTIL] = now + LOCK_SECONDS
			return normalized, { userId }, metadata
		end)
		return value, reason
	end)
	if not result then
		return nil, err
	end
	return {
		store = store,
		key = key,
		userId = userId,
		sessionId = sessionId,
		data = result,
	}, nil
end

function ProfileStore.write(lease, snapshot, release, attempts)
	return retry(attempts or 3, function()
		local reason
		local value = lease.store:UpdateAsync(lease.key, function(previous, keyInfo)
			local metadata = metadataFor(keyInfo)
			if metadata[LOCK_ID] ~= lease.sessionId then
				reason = "lock-lost"
				return nil
			end
			metadata[LOCK_ID] = if release then nil else lease.sessionId
			metadata[LOCK_UNTIL] = if release then nil else os.time() + LOCK_SECONDS
			local output = table.clone(snapshot)
			-- A receipt write can reach Roblox even if the local call times out.
			-- Later writes must preserve any permanent grants already in the store.
			for _, field in { "receipts", "owned" } do
				local flags = table.clone(snapshot[field])
				if type(previous) == "table" and type(previous[field]) == "table" then
					for id, granted in previous[field] do
						if type(id) == "string" and #id <= 100 and granted == true then
							flags[id] = true
						end
					end
				end
				output[field] = flags
			end
			return output, { lease.userId }, metadata
		end)
		return value, reason
	end)
end

return ProfileStore
