local Players = game:GetService("Players")

local Social = {}

function Social.Create(config, world, profiles, spaces, hooks)
	local rooms, locations, invites, reservations = {}, {}, {}, {}
	local loungeSpawn, loungeExit = world.VIP(spaces)
	local service = {}

	local function canSocialize(player)
		return player.Parent == Players and not hooks.isTraveling(player)
	end

	local function sendToTerminal(player)
		locations[player] = nil
		hooks.move(player, hooks.terminal)
	end

	local function ownedSouvenirs(snapshot)
		local result = {}
		for id, owned in pairs(snapshot.souvenirs or {}) do
			if owned then
				table.insert(result, id)
			end
		end
		table.sort(result)
		return result
	end

	local function build(owner)
		local record = rooms[owner]
		if not record then
			local slot
			for i = 1, config.Capacity do
				if not reservations[i] then
					slot = i
					break
				end
			end
			if not slot then
				return nil
			end
			reservations[slot] = owner
			record = { slot = slot }
			rooms[owner] = record
		end

		local snapshot = profiles.Snapshot(owner) or {}
		local settings = snapshot.showroom or {}
		local theme = owner:GetAttribute("EquippedTheme")
		local display = settings.display
		local key = table.concat({ theme or "", settings.light or "", display or "", tostring(settings.decor or 0) }, "|")
		if record.key == key and record.model then
			return record
		end
		if record.model then
			record.model:Destroy()
		end
		local souvenir = hooks.souvenirName(display)
		local model, spawn, exit = world.Showroom(spaces, record.slot, owner.DisplayName, theme, settings, souvenir)
		record.key, record.model, record.spawn = key, model, spawn
		hooks.prompt(exit, "Return", "The Terminal", function(player)
			local location = locations[player]
			return location and location.owner == owner
		end, function(player)
			sendToTerminal(player)
			hooks.changed()
		end)
		return record
	end

	local function moveInto(player, owner)
		local record = build(owner)
		if not record then
			return false, "All showroom spaces are in use."
		end
		locations[player] = { kind = "showroom", owner = owner }
		hooks.move(player, record.spawn)
		hooks.changed()
		return true
	end

	hooks.prompt(loungeExit, "Return", "The Terminal", function(player)
		return locations[player] and locations[player].kind == "vip"
	end, function(player)
		sendToTerminal(player)
		hooks.changed()
	end)

	function service.OpenVIP(player)
		if not canSocialize(player) then
			return false, "The elevator is preparing your next stop."
		end
		if not profiles.Owns(player, "vipExplorer") then
			return false, "This lounge is for VIP Explorers."
		end
		locations[player] = { kind = "vip" }
		hooks.move(player, loungeSpawn)
		hooks.changed()
		return true
	end

	function service.Handle(player, id, value)
		if not canSocialize(player) then
			return false, "Finish your journey to visit a showroom."
		end
		if id == "enter" then
			return moveInto(player, player)
		elseif id == "exit" then
			if locations[player] then
				sendToTerminal(player)
				hooks.changed()
			end
			return true
		elseif (id == "invite" or id == "visit") and type(value) == "number" and math.abs(value) < 1e15 and value % 1 == 0 then
			local other = Players:GetPlayerByUserId(value)
			if not other or other == player or not canSocialize(other) then
				return false, "That explorer is unavailable."
			end
			if id == "invite" then
				local current = locations[player]
				if not current or current.owner ~= player then
					return false, "Enter your own showroom to invite an explorer."
				end
				local incoming = invites[other] or {}
				if (incoming[player] or 0) > os.clock() then
					return false, "That explorer already has your invitation."
				end
				incoming[player] = os.clock() + 75
				invites[other] = incoming
				hooks.notice(other, player.DisplayName .. " invited you to their showroom. Open Showroom to accept.")
				hooks.changed()
				return true, "Showroom invitation sent."
			end
			local incoming = invites[player]
			if not incoming or (incoming[other] or 0) <= os.clock() then
				return false, "That invitation has expired."
			end
			local host = locations[other]
			if not host or host.owner ~= other then
				return false, "The host has left their showroom."
			end
			local ok, message = moveInto(player, other)
			if ok then
				incoming[other] = nil
				hooks.changed()
			end
			return ok, message
		elseif id == "light" or id == "display" or id == "decor" then
			local location = locations[player]
			if not location or location.owner ~= player then
				return false, "Enter your own showroom to decorate."
			end
			local snapshot = profiles.Snapshot(player) or {}
			local settings = snapshot.showroom or {}
			if id == "display" and value == "cycle" then
				local choices = ownedSouvenirs(snapshot)
				if #choices == 0 then
					return false, "Discover a secret or ending to earn a souvenir."
				end
				local index = table.find(choices, settings.display) or 0
				value = choices[index + 1] or choices[1]
			elseif id == "decor" and value == "cycle" then
				value = (settings.decor or 1) % 3 + 1
			end
			local ok, message = profiles.Handle(player, "showroom", id, value)
			if ok then
				build(player)
				hooks.changed()
			end
			return ok, message
		end
		return false, "Unknown showroom action."
	end

	function service.Respawn(player)
		local location = locations[player]
		if not location then
			return false
		end
		local record = rooms[location.owner]
		hooks.move(player, if location.kind == "vip" then loungeSpawn elseif record then record.spawn else hooks.terminal)
		return true
	end

	function service.Available(player)
		return locations[player] == nil
	end

	function service.State(player)
		local location = locations[player]
		local inShowroom = location and location.kind == "showroom"
		local pending, peers = {}, {}
		for other, deadline in pairs(invites[player] or {}) do
			if deadline > os.clock() and canSocialize(other) then
				table.insert(pending, { userId = other.UserId, name = other.DisplayName })
			end
		end
		if inShowroom and location.owner == player then
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and canSocialize(other) then
					table.insert(peers, { userId = other.UserId, name = other.DisplayName })
				end
			end
		end
		return inShowroom == true, if inShowroom and location.owner ~= player then location.owner.DisplayName else nil, pending, peers
	end

	function service.Refresh(player)
		if rooms[player] then
			build(player)
		end
	end

	function service.Remove(player)
		for guest, location in pairs(locations) do
			if guest ~= player and location.owner == player then
				sendToTerminal(guest)
				hooks.notice(guest, "The showroom host has left the terminal.")
			end
		end
		local record = rooms[player]
		if record then
			record.model:Destroy()
			reservations[record.slot] = nil
			rooms[player] = nil
		end
		locations[player] = nil
		invites[player] = nil
		for _, incoming in pairs(invites) do
			incoming[player] = nil
		end
	end

	return service
end

return Social
