local Market = require(script.Parent.FloorMarket)
local Diner = require(script.Parent.FloorDiner)
local Castle = require(script.Parent.FloorCastle)
local Arcade = require(script.Parent.FloorArcade)
local Moon = require(script.Parent.FloorMoon)
local Endings = require(script.Parent.FloorEndings)

local builders = {
	market = Market.Build,
	diner = Diner.Build,
	castle = Castle.Build,
	arcade = Arcade.Build,
	moon = Moon.Build,
	garden = Endings.garden,
	vault = Endings.vault,
	broken = Endings.broken,
}

local Floors = {}

function Floors.Build(id, context)
	local build = assert(builders[id], "Unknown floor: " .. tostring(id))
	return build(context)
end

return Floors
