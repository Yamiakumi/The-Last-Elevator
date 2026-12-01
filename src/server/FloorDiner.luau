local Scenery = require(script.Parent.FloorScenery)

local navy = Color3.fromRGB(36, 58, 85)
local alloy = Color3.fromRGB(112, 139, 153)
local ice = Color3.fromRGB(101, 197, 180)
local blush = Color3.fromRGB(215, 103, 103)
local gold = Color3.fromRGB(255, 201, 115)
local lime = Color3.fromRGB(168, 238, 141)
local cream = Color3.fromRGB(235, 220, 192)
local space = Color3.fromRGB(22, 32, 56)

local Diner = {}

local function observatory(world)
	world:block("Continuous observation glass", 0, 9.1, -89, 98, 14, 0.38, space, Enum.Material.SmoothPlastic, false)
	for index = 1, 31 do
		local x = -46 + (index * 319 % 919) / 10
		local y = 3.3 + (index * 59 % 119) / 10
		local size = if index % 5 == 0 then 0.26 else 0.12
		world:ball("Distant star", x, y, -88.76, size, size, size, cream, Enum.Material.Neon, false)
	end

	-- The image reads through the observation ribs even when seen from the lift.
	local centerX, centerY, centerZ = 6, 9.5, -87.85
	world:ball("Planet umbra", centerX, centerY, centerZ - 0.15, 33, 13.2, 1.8, Color3.fromRGB(122, 68, 84), Enum.Material.SmoothPlastic, false)
	world:ball("Sunlit planetary atmosphere", centerX - 2.4, centerY + 0.55, centerZ + 0.15, 27.8, 11.75, 1.75, Color3.fromRGB(228, 147, 114), Enum.Material.SmoothPlastic, false)
	for index, data in ipairs({
		{ 1.8, 21.4, 0.84, Color3.fromRGB(240, 187, 141) },
		{ 0.35, 25, 0.48, cream },
		{ -1.02, 24.5, 0.7, Color3.fromRGB(193, 108, 99) },
		{ -2.2, 23.6, 0.4, Color3.fromRGB(241, 171, 131) },
	}) do
		local y, width, height, tint = table.unpack(data)
		world:ball("Atmospheric belt " .. index, centerX - 2, centerY + y, centerZ + 0.94, width, height, 0.18, tint, Enum.Material.SmoothPlastic, false)
	end
	local function ringPoint(index, front)
		local angle = index * math.pi / 14
		local x, y = math.cos(angle) * 25, math.sin(angle) * 2.2
		return Vector3.new(centerX + x, centerY + x * 0.098 + y, if front then centerZ + 1.15 else centerZ - 0.86)
	end
	for segment = 0, 27 do
		local front = segment >= 14
		world:beam("Orbital ring", ringPoint(segment, front), ringPoint(segment + 1, front), if front then 0.22 else 0.15, if front then cream else alloy, Enum.Material.SmoothPlastic, false)
	end

	for _, x in { -48, -30, -13, 29, 48 } do
		world:block("Panoramic glazing rib", x, 9.05, -86.15, 0.85, 14, 0.38, alloy, Enum.Material.Metal, false)
		world:block("Chrome mullion highlight", x, 9.05, -85.94, 0.18, 13.8, 0.06, cream, Enum.Material.Metal, false)
	end
	for _, y in { 2.15, 15.95 } do
		world:block("Panoramic window sill", 0, y, -86.06, 97, 0.5, 0.7, alloy, Enum.Material.Metal, false)
	end
	for column = -2, 2 do
		local pane = world:block("Original glazing collision", column * 18, 10.2, -88.98, 15.5, 8, 0.32, space, Enum.Material.Glass)
		pane.Transparency = 1
		pane.CastShadow = false
	end
	local header = world:block("Observatory fascia", 0, 16.25, -84.6, 38, 1.22, 0.55, navy, Enum.Material.Metal, false)
	world:sign(header, "ORBITAL  BISTRO     /     OBSERVATION DECK", cream)
end

local function dinerDetails(world)
	world:block("Cream tiled dining spine", 0, 0.028, -41, 18, 0.05, 88, cream, Enum.Material.SmoothPlastic, false)
	for _, side in { -1, 1 } do
		world:block("Seafoam aisle edging", side * 8.75, 0.057, -40, 0.33, 0.035, 87, ice, Enum.Material.SmoothPlastic, false)
		world:block("Walnut booth lane", side * 40.5, 0.033, -43, 15.4, 0.055, 79, navy, Enum.Material.WoodPlanks, false)
		world:block("Diner wainscot", side * 50.13, 2.1, -39, 0.3, 4.2, 100, blush, Enum.Material.SmoothPlastic, false)
		world:block("Chrome wall trim", side * 49.95, 4.2, -39, 0.35, 0.17, 100, cream, Enum.Material.Metal, false)
	end
	for _, z in { -13, -30, -58, -78 } do
		local housing = world:block("Recessed canopy", 0, 16.15, z, 31, 0.32, 5, cream, Enum.Material.Metal, false)
		world:light(housing, cream, 1.05, 24)
		for _, side in { -1, 1 } do
			world:block("Canopy opal tube", side * 12.9, 15.93, z, 0.32, 0.15, 4, ice, Enum.Material.Neon, false)
		end
	end
	for _, x in { -18, 18 } do
		world:disc("Service pendant cable", x, 12.1, -20, 0.16, 7.9, alloy, Enum.Material.Metal, false)
		local lamp = world:disc("Service pendant lens", x, 8.13, -20, 2.75, 0.44, cream, Enum.Material.Neon, false)
		world:light(lamp, cream, 1.5, 17)
	end
	local plaque = world:block("Service legend", -20, 7.65, -22.4, 18.4, 2.15, 0.45, navy, Enum.Material.Metal, false)
	world:sign(plaque, "COUNTER SERVICE     /     01   02   03", cream)
	world:block("Fascia pinstripe", -20, 6.64, -22.12, 16.5, 0.11, 0.12, blush, Enum.Material.Neon, false)
end

local function buildKitchen(world, shortcut)
	for _, x in { -24, 24 } do
		world:block("Kitchen partition", x, 3, -43, 32, 6, 1.5, alloy, Enum.Material.Metal)
		world:block("Partition light", x, 4.8, -42.18, 31, 0.3, 0.16, ice, Enum.Material.Neon, false)
	end
	if shortcut then
		local label = world:block("Service hatch indicator", 0, 6, -42.3, 14, 1.9, 0.25, navy)
		world:sign(label, "SERVICE HATCH  /  OPEN", lime)
		world:block("Hatch guide", 0, 0.1, -43, 14, 0.14, 1.3, lime, Enum.Material.Neon, false)
	else
		local shutter = world:block("Sealed service hatch", 0, 3, -43, 16, 6, 1.5, navy, Enum.Material.Metal)
		world:sign(shutter, "KITCHEN ACCESS\n↙   USE SIDE AISLES   ↘", ice)
	end
end

function Diner.Build(ctx)
	local world = Scenery.new("002 • Zero-G Diner", ctx)
	world:block("Diner deck", 0, -1, -39, 102, 2, 102, alloy, Enum.Material.Metal)
	world:block("Diner ceiling", 0, 17, -39, 102, 1.1, 102, navy, Enum.Material.Metal)
	world:block("Observatory bulkhead", 0, 8.2, -90, 102, 17, 1.6, navy, Enum.Material.Metal)
	observatory(world)
	dinerDetails(world)
	for _, side in { -1, 1 } do
		world:block("Outer bulkhead", side * 51, 8, -39, 1.6, 16, 102, navy, Enum.Material.Metal)
		for _, z in { -15, -28, -59, -72 } do
			local x = side * 43
			world:disc("Diner tabletop", x, 2.7, z, 6.4, 0.4, cream, Enum.Material.SmoothPlastic)
			world:disc("Chrome tabletop rim", x, 2.62, z, 6.47, 0.15, alloy, Enum.Material.Metal, false)
			world:disc("Diner table foot", x, 1.35, z, 0.85, 2.7, navy, Enum.Material.Metal)
			world:block("Booth seat", side * 47, 0.8, z, 3, 1.6, 6, blush, Enum.Material.Fabric)
			world:block("Booth backrest", side * 48, 2.25, z, 0.8, 1.6, 6, blush, Enum.Material.Fabric)
			for pleat = -2, 2 do
				world:block("Booth upholstery piping", side * 47.58, 2.26, z + pleat, 0.08, 1.48, 0.07, cream, Enum.Material.Fabric, false)
			end
			world:disc("Opal pendant shade", x, 9.1, z, 2.6, 0.5, cream, Enum.Material.SmoothPlastic, false)
			world:disc("Pendant stem", x, 12.65, z, 0.13, 7, alloy, Enum.Material.Metal, false)
		end
	end
	world:portal("002   ZERO-G DINER", 0, 0, -6, ice, navy)
	buildKitchen(world, ctx.flags.shortcut)
	local terminal = world:block("Broken host terminal", -31, 1.7, -76, 3.6, 3.4, 2, navy, Enum.Material.Metal)
	local terminalScreen = world:block("Broken host screen", -31, 2.15, -74.93, 2.8, 1.6, 0.1, alloy, Enum.Material.Metal, false)
	world:sign(terminalScreen, "RX / ... 000 ...", blush)
	world:secret(terminal, "Malfunctioning terminal", "diner_signal", "Unknown transmission: 'Lift 00, you were never meant to remember.'")
	if ctx.flags.artifact then
		local archive = world:block("Dormant recipe archive", 37, 1.5, -79, 3.2, 3, 2.6, navy, Enum.Material.Metal)
		world:caption(archive, "ARTIFACT SOCKET", blush, 23)
		world:secret(archive, "Artifact socket", "archive_cache", "The artifact unlocks a route log. Every recorded trip begins at Floor Zero.")
	end

	local delivered = 0
	local ready = 0
	local function refresh()
		ctx.progress(delivered, 3, string.format("%d ingredient%s ready for matching stations", ready, if ready == 1 then "" else "s"))
	end
	local recipes = {
		{ name = "Tomato", color = blush, x = -27, z = -23, station = -18, step = false },
		{ name = "Star toast", color = gold, x = 26, z = -62, station = 0, step = true },
		{ name = "Moon lime", color = lime, x = -22, z = -73, station = 18, step = true },
	}
	for index, recipe in recipes do
		local lift = if recipe.step then 3 else 0
		if recipe.step then
			world:block("Ingredient step", recipe.x - 7, 0.6, recipe.z, 4.5, 1.2, 6, alloy, Enum.Material.Metal)
			world:block("Ingredient riser", recipe.x, 1.5, recipe.z, 10, 3, 9, alloy, Enum.Material.Metal)
			world:block("Ingredient platform trim", recipe.x, 2.75, recipe.z + 4.54, 9.5, 0.18, 0.15, recipe.color, Enum.Material.Neon, false)
		end
		local y = 2.4 + lift
		local ingredient
		if index == 1 then
			ingredient = world:ball("Floating " .. recipe.name, recipe.x, y, recipe.z, 2.55, 1.74, 2.38, recipe.color, Enum.Material.SmoothPlastic, false)
		elseif index == 2 then
			ingredient = world:block("Floating star toast", recipe.x, y, recipe.z, 2.65, 0.6, 2.2, recipe.color, Enum.Material.Wood, false, 30)
		else
			ingredient = world:ball("Floating " .. recipe.name, recipe.x, y, recipe.z, 1.42, 2.42, 1.74, recipe.color, Enum.Material.SmoothPlastic, false)
		end
		world:caption(ingredient, string.upper(recipe.name), recipe.color, 39, 2.3, 10)
		local collected = ctx.flags.repair and index == 1
		local plated = false
		local stationLabel
		if collected then
			ready += 1
			ingredient:Destroy()
		else
			local cycle = if ctx.flags.overclock then 1.9 else 3.4
			local drift = if ctx.flags.rescue then 2 else 3.7
			world:oscillate(ingredient, cycle + index * 0.24, drift, if ctx.flags.rescue then 0.5 else 1.3, 0)
			ctx.prompt(ingredient, "Catch", recipe.name, function(_, prompt)
				if collected then return end
				collected = true
				ready += 1
				prompt.Enabled = false
				ingredient.Transparency = 1
				ingredient.WorldLabel.Enabled = false
				stationLabel.Text = "SERVE " .. string.upper(recipe.name)
				refresh()
			end, 7.5)
		end
		local counter = world:block("Cooking station", recipe.station, 1.42, -20, 7, 2.84, 4.4, navy, Enum.Material.Metal)
		world:block("Cooking station cabinet front", recipe.station, 1.42, -17.77, 6.35, 1.92, 0.12, blush, Enum.Material.SmoothPlastic, false)
		world:block("Cooking station countertop", recipe.station, 2.85, -20, 7.08, 0.1, 4.45, cream, Enum.Material.SmoothPlastic, false)
		world:block("Cooking station marker", recipe.station, 2.26, -17.68, 4.4, 0.1, 0.08, recipe.color, Enum.Material.Neon, false)
		local plate = world:disc("Serving plate", recipe.station, 2.88, -20, 3.2, 0.14, recipe.color, Enum.Material.SmoothPlastic, false)
		stationLabel = world:caption(counter, (if collected then "SERVE " else "CATCH ") .. string.upper(recipe.name), recipe.color, 43, 2.55, 13)
		ctx.prompt(counter, "Serve", recipe.name .. " station", function(player, prompt)
			if plated then return end
			if not collected then
				ctx.notice("Catch " .. string.lower(recipe.name) .. " for this station.", player)
				return
			end
			plated = true
			ready -= 1
			delivered += 1
			prompt.Enabled = false
			stationLabel.Text = string.upper(recipe.name) .. " / SERVED"
			plate.Material = Enum.Material.Neon
			world:ball("Plated " .. recipe.name, recipe.station, 3.4, -20, 1.4, 0.9, 1.4, recipe.color, Enum.Material.Neon, false)
			refresh()
			if delivered == 3 then ctx.complete("Order complete. Gravity services are back online.") end
		end, 8)
	end
	refresh()
	return world:result(78)
end

return Diner
