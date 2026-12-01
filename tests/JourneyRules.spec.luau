local Config = require("../src/shared/Config")
local Rules = require("../src/server/JourneyRules")

local function check(actual, expected, description)
	assert(actual == expected, description .. " expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function noJitter()
	return 0
end

local function select(played, recent, flags, count)
	return Rules.SelectFloor(Config, played, recent, flags, count, noJitter)
end

check(select({}, {}, {}, 1), "market", "The initial difficulty favors the supermarket")
check(select({ "market" }, {}, { rescue = true }, 1), "castle", "A rescue favors a crossing")
check(select({ "market", "castle" }, {}, { artifact = true }, 1), "moon", "An artifact favors a later interaction")
check(select({ "market", "diner", "castle" }, {}, { repair = true }, 8), "moon", "Repair favors equipment")
check(select(Config.FloorOrder, {}, {}, 1), nil, "All floors exhausted")

local played = {}
for _ = 1, Config.FloorCount do
	local id = select(played, { "market", "castle" }, {}, 8)
	assert(Config.Floors[id] and not table.find(played, id), "A journey cannot repeat a floor")
	table.insert(played, id)
end

local choices = Config.Votes[1].choices
check(Rules.ResolveVote(choices, {}, { a = true }, "neutral").id, "rescue", "Abstention takes the first option")
check(Rules.ResolveVote(choices, { a = "shortcut" }, { a = true }, "neutral").id, "shortcut", "Solo votes work")
check(Rules.ResolveVote(choices, { a = "shortcut" }, { b = true }, "neutral").id, "rescue", "Disconnected votes are excluded")
check(Rules.ResolveVote(choices, { a = "rescue", b = "shortcut" }, { a = true, b = true }, "neutral").id, "rescue", "Neutral ties follow listed order")
check(Rules.ResolveVote(choices, { a = "rescue", b = "shortcut" }, { a = true, b = true }, "risk").id, "shortcut", "Ties can follow current memory")

check(Rules.Ending({ rescue = true, scan = true, repair = true }, 0), "garden", "Helpful route")
check(Rules.Ending({ shortcut = true, artifact = true, repair = true }, 0), "vault", "Artifact route")
check(Rules.Ending({ shortcut = true, scan = true, overclock = true }, 0), "broken", "Overclock route")
check(Rules.Ending({ rescue = true, artifact = true, repair = true }, 1), "vault", "A discovery can unlock the vault")
check(Rules.Ending({ rescue = true, artifact = true, repair = true }, 0), "garden", "The artifact route can require another discovery")

assert(Rules.ArrivalEffect("castle", { { id = "rescue" }, { id = "artifact" } }):find("artifact"))
assert(Rules.ArrivalEffect("market", { { id = "rescue" }, { id = "artifact" } }):find("sweep carts"))
assert(Rules.ArrivalEffect("market", { { id = "shortcut" } }) == nil)
assert(Rules.ArrivalEffect("vault", { { id = "overclock" } }) == nil)

print("Journey rules passed")
