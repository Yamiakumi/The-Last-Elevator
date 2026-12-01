local Rules = {}

local arrivalEffects = {
	artifact = {
		diner = "The artifact unlocked a hidden archive socket.",
		castle = "The artifact unlocked a hidden archive socket.",
		arcade = "The artifact unlocked a hidden archive socket.",
		moon = "The artifact unlocked a hidden archive socket.",
		vault = "The artifact unlocked an unlisted record in the vault.",
	},
	rescue = {
		market = "Glimmer slowed the sweep carts.",
		diner = "Glimmer steadied the drifting ingredients.",
		castle = "Glimmer repaired the side bridges.",
		arcade = "Glimmer slowed the drifting obstacles.",
		moon = "Glimmer opened the Habitat A shortcut.",
		garden = "Glimmer is waiting for you in the garden.",
	},
	shortcut = {
		diner = "The service hatch is open through the kitchen.",
		castle = "The service route revealed a bridge across the middle.",
		arcade = "The service route opened the central passage.",
		moon = "The service route opened Repair Bay B.",
	},
	scan = {
		castle = "The scanner decoded the inscription by the gate.",
		arcade = "The scanner marked the three switches.",
		moon = "The scanner made repair components easier to spot.",
	},
	repair = {
		diner = "The regulator recovered the first ingredient.",
		castle = "The regulator restored the side bridges.",
		arcade = "The regulator locked the first switch in place.",
		moon = "The regulator installed the first fuse for you.",
	},
}

function Rules.ArrivalEffect(id, decisions)
	for index = #decisions, 1, -1 do
		local choice = decisions[index].id
		if choice == "overclock" and id ~= "garden" and id ~= "vault" and id ~= "broken" then
			return "Overclocking cut this floor’s timer by 16 seconds."
		end
		local effects = arrivalEffects[choice]
		if effects and effects[id] then
			return effects[id]
		end
	end
	return nil
end

function Rules.SelectFloor(config, played, recent, flags, count, jitter)
	local selected, bestScore
	local last = played[#played]
	for _, id in ipairs(config.FloorOrder) do
		if table.find(played, id) then
			continue
		end
		local floor = config.Floors[id]
		local score = jitter()
		local lastSeen = table.find(recent, id)
		if lastSeen then
			score -= (5 - lastSeen) * 0.35
		end
		if last and config.Floors[last].category ~= floor.category then
			score += 0.5
		end
		local target = if #played == 0 then 1 elseif count == 1 then 2 else math.min(3, #played + 1)
		score -= math.abs(floor.difficulty - target) * 0.9
		if #played == 1 and flags.rescue and (id == "castle" or id == "market") then
			score += 2
		elseif #played == 2 and flags.artifact and (id == "arcade" or id == "moon") then
			score += 2
		elseif #played == 3 and flags.repair and id == "moon" then
			score += 3
		end
		if not bestScore or score > bestScore then
			selected, bestScore = id, score
		end
	end
	return selected
end

function Rules.ResolveVote(choices, ballots, eligible, previousTheme)
	local counts = {}
	for player, id in pairs(ballots) do
		if eligible[player] then
			counts[id] = (counts[id] or 0) + 1
		end
	end
	local winner = choices[1]
	for index = 2, #choices do
		local choice = choices[index]
		local score = counts[choice.id] or 0
		local winningScore = counts[winner.id] or 0
		if score > winningScore or (score > 0 and score == winningScore and choice.theme == previousTheme) then
			winner = choice
		end
	end
	return winner, counts
end

function Rules.Ending(flags, discoveries)
	if flags.overclock and (flags.shortcut or not flags.artifact) then
		return "broken"
	end
	if flags.artifact and (flags.shortcut or flags.overclock or discoveries > 0) then
		return "vault"
	end
	return "garden"
end

return Rules
