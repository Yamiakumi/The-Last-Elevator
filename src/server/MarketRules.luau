-- Curated cargo course v1. These are tuning hypotheses, not measured difficulty.
local Rules = { Version = 1 }

function Rules.Pressure(players, rescued)
	local count = math.clamp(players, 1, 8)
	return {
		clear = (if count <= 2 then 8 else 5) + (if rescued then 2 else 0),
		warning = 3,
		sweep = if count <= 2 then 4 else 3,
		brake = if count <= 2 then 12 else 7,
		cooldown = 18,
	}
end

function Rules.Crossing(elapsed, pressure)
	local cycle = pressure.clear + pressure.warning + pressure.sweep
	local t = elapsed % cycle
	if t < pressure.clear then return "CROSS", pressure.clear - t, 0 end
	if t < pressure.clear + pressure.warning then
		return "CLEAR THE LANE", pressure.clear + pressure.warning - t, 0
	end
	local alpha = (t - pressure.clear - pressure.warning) / pressure.sweep
	return "SWEEP", pressure.sweep * (1 - alpha), alpha
end

function Rules.Report(success, hits, elapsed, players)
	-- Never award points for repeatable actions, assists, drops or revives.
	return {
		version = Rules.Version,
		challenge = "pantry-cargo-v1",
		ranked = false, -- Adventure vote modifiers and changing rosters are not comparable.
		bracket = if players == 1 then "Solo" elseif players == 2 then "Duo" else "Team",
		success = success,
		clean = math.max(0, 100 - math.min(hits, 10) * 10),
		hits = hits,
		seconds = math.max(0, math.floor(elapsed * 10) / 10),
	}
end

return Rules
