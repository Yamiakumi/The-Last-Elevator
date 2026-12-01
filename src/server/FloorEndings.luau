local Scenery = require(script.Parent.FloorScenery)

local ink = Color3.fromRGB(29, 27, 48)
local jade = Color3.fromRGB(159, 253, 197)
local sky = Color3.fromRGB(135, 226, 249)
local gold = Color3.fromRGB(246, 199, 120)
local violet = Color3.fromRGB(191, 150, 249)
local coral = Color3.fromRGB(240, 104, 130)
local stone = Color3.fromRGB(108, 102, 139)
local alloy = Color3.fromRGB(75, 79, 99)

local Endings = {}
local opal = Color3.fromRGB(227, 179, 196)
local lagoon = Color3.fromRGB(56, 119, 123)
local sage = Color3.fromRGB(153, 182, 148)

local function flower(world, x, z, height, color)
	world:disc("Flower stem", x, height / 2, z, 0.18, height, Color3.fromRGB(63, 124, 107), Enum.Material.SmoothPlastic, false)
	for petal = 0, 2 do
		local angle = petal * math.pi * 2 / 3
		world:ball("Flower petal", x + math.cos(angle) * 0.39, height, z + math.sin(angle) * 0.39, 0.68, 0.36, 0.65, color, Enum.Material.SmoothPlastic, false)
	end
	world:ball("Flower heart", x, height + 0.07, z, 0.4, 0.34, 0.4, gold, Enum.Material.Neon, false)
end

local function conservatory(world)
	for _, z in { -21, -42, -64 } do
		for _, side in { -1, 1 } do
			world:disc("Conservatory column base", side * 14, 0.45, z, 2.35, 0.9, stone, Enum.Material.Slate, false)
			world:disc("Conservatory verdigris rib", side * 14, 4.1, z, 0.78, 8.2, lagoon, Enum.Material.Metal, false)
		end
		local function roofPoint(index)
			local angle = index * math.pi / 10
			return Vector3.new(math.cos(angle) * 14, 8 + math.sin(angle) * 9.2, z)
		end
		for segment = 0, 9 do
			world:beam("Conservatory vault rib", roofPoint(segment), roofPoint(segment + 1), 0.52, sage, Enum.Material.Metal, false)
		end
		local lamp = world:disc("Floating opal lantern", 0, 16.15, z, 1.7, 0.42, opal, Enum.Material.Neon, false)
		world:light(lamp, opal, 0.7, 23)
	end
	for _, side in { -1, 1 } do
		world:block("Verdigris eave", side * 13.92, 8.04, -42.5, 0.3, 0.4, 44, lagoon, Enum.Material.Metal, false)
		world:block("Path inset", side * 3.67, 0.075, -29, 0.24, 0.035, 64, sage, Enum.Material.Marble, false)
	end
	world:block("Vault crest", 0, 17.38, -42.5, 0.42, 0.42, 44, sage, Enum.Material.Metal, false)
end

function Endings.garden(ctx)
	local world = Scenery.new("Ending • The Forgotten Garden", ctx)
	world:block("Garden terrace", 0, -1, -29, 66, 2, 86, Color3.fromRGB(67, 111, 96), Enum.Material.Grass)
	world:block("Garden pathway", 0, 0.04, -24, 7.5, 0.08, 58, Color3.fromRGB(183, 178, 174), Enum.Material.Cobblestone, false)
	world:portal("THE FORGOTTEN GARDEN", 0, 0, -6, opal, ink)
	conservatory(world)
	for _, side in { -1, 1 } do
		for index = 1, 5 do
			local x = side * (14 + index % 3 * 4)
			local z = -10 - index * 9
			local height = 6 + index % 3 * 1.5
			world:disc("Silverwood trunk", x, height / 2, z, 1.1, height, stone, Enum.Material.Wood)
			local foliage = if index % 2 == 0 then sage else Color3.fromRGB(104, 151, 137)
			world:ball("Silverwood canopy", x, height + 1, z, 8, 4.5, 7.5, foliage, Enum.Material.SmoothPlastic, false)
			world:ball("Silverwood secondary canopy", x - side * 2.5, height + 0.25, z + 0.9, 5, 3.6, 5, foliage, Enum.Material.SmoothPlastic, false)
			for i = 1, 2 do
				flower(world, side * (5 + i * 1.52), z + i * 0.85, 0.8 + i * 0.28, if i == 1 then opal else sage)
			end
		end
	end
	world:disc("Pool border", 0, 0.18, -51, 19, 0.36, stone, Enum.Material.Slate)
	world:disc("Pool brass liner", 0, 0.382, -51, 17.6, 0.075, gold, Enum.Material.Metal, false)
	local pool = world:disc("Still water", 0, 0.42, -51, 16.6, 0.14, lagoon, Enum.Material.Glass, false)
	world:disc("Fountain plinth", 0, 1.17, -51, 4.8, 1.6, ink, Enum.Material.Slate)
	world:disc("Heartseed dish", 0, 1.98, -51, 5.4, 0.31, sage, Enum.Material.Marble, false)
	local bud = world:ball("Dormant heartseed", 0, 3.1, -51, 2.3, 2.9, 2.3, opal, Enum.Material.Neon, false)
	local petalLight = world:light(bud, opal, 1.3, 12)
	world:oscillate(bud, 3.5, 0, 0.57, 0)
	local label = world:caption(bud, "THE LAST HEARTSEED", jade, 40, 2.5, 16)
	local glimmer = world:ball(if ctx.flags.rescue then "Rescued Glimmer" else "Garden Warden", -5.5, 2.3, -39, 1.8, 2.6, 1.8, sky, Enum.Material.Neon, false)
	world:caption(glimmer, if ctx.flags.rescue then "GLIMMER  /  HOME AGAIN" else "GARDEN WARDEN", sky, 32, 2.3, 16)
	world:oscillate(glimmer, 2.4, 0, 0.7, 0)
	ctx.prompt(glimmer, "Greet", glimmer.Name, function(player)
		ctx.notice(if ctx.flags.rescue then "Glimmer: 'You came back for me. The garden remembered.'" else "The Warden: 'This garden holds the things the worlds forgot.'", player)
	end, 7)
	local waterReady = ctx.flags.repair or ctx.flags.rescue
	local total = if waterReady then 1 else 2
	local function progress(grown)
		ctx.progress(if grown then total elseif total == 2 and waterReady then 1 else 0, total,
			if grown then "The heartseed bloomed" elseif waterReady then "Wake the heartseed in the fountain" else "Open the water gate, then wake the heartseed")
	end
	if not waterReady then
		local gate = world:disc("Garden water gate", 8, 0.85, -43, 2.7, 1.7, sky, Enum.Material.Metal)
		local gateLabel = world:caption(gate, "RELEASE WATER", sky, 24, 2, 9)
		ctx.prompt(gate, "Release water", "Garden water gate", function(_, prompt)
			if waterReady then return end
			waterReady = true
			gateLabel.Text = "WATER FLOWING"
			prompt.Enabled = false
			pool.Color = sky
			progress(false)
		end, 7)
	end
	local grown = false
	ctx.prompt(bud, "Wake heartseed", "Forgotten Garden", function(player, prompt)
		if grown then return end
		if not waterReady then
			ctx.notice("Open the water gate beside the pool first.", player)
			return
		end
		grown = true
		prompt.Enabled = false
		pool.Color = sky
		bud.Color = jade
		petalLight.Color = jade
		petalLight.Brightness = 2.5
		label.Text = "HEARTSEED  /  BLOOMED"
		for index = 1, 8 do
			local angle = index * math.pi / 4
			flower(world, math.cos(angle) * 6.4, -51 + math.sin(angle) * 6.4, 1.65, jade)
		end
		progress(true)
		ctx.complete("The garden kept a place for you. The heartseed blooms again.")
	end, 9)
	progress(false)
	return world:result()
end

local vaultInk = Color3.fromRGB(33, 23, 45)
local amethyst = Color3.fromRGB(122, 90, 152)
local oldGold = Color3.fromRGB(207, 173, 114)
local ivory = Color3.fromRGB(246, 233, 207)

local function vaultShelf(world, side, index)
	local x = side * 19
	local z = -13 - index * 9.8
	world:block("Vault shelf", x, 3.4, z, 2.4, 6.8, 7, vaultInk, Enum.Material.Slate)
	world:block("Gilded case sill", x, 0.45, z, 2.55, 0.28, 7.1, oldGold, Enum.Material.Metal, false)
	world:block("Inset case backing", x - side * 1.23, 3.96, z, 0.14, 3.75, 5.95, amethyst, Enum.Material.Fabric, false)
	world:block("Vault shelf gilding", x - side * 1.35, 2.65, z, 0.58, 0.16, 6.5, oldGold, Enum.Material.Metal, false)
	world:block("Display cornice", x, 6.88, z, 2.62, 0.25, 7.25, oldGold, Enum.Material.Metal, false)
	for object = -1, 1 do
		local tint = if (object + index) % 2 == 0 then violet else ivory
		if (index + object) % 3 == 0 then
			world:ball("Sealed memory pearl", x - side * 1.67, 3.37, z + object * 1.85, 0.72, 0.9, 0.85, tint, Enum.Material.SmoothPlastic, false)
		else
			world:block("Recorded fragment", x - side * 1.64, 3.4, z + object * 1.85, 0.78, 1.24, 0.9, tint, Enum.Material.Metal, false, object * 16 + 22)
		end
	end
	if index == 2 or index == 4 then
		local glass = world:block("Smoked display glazing", x - side * 2.08, 3.97, z, 0.12, 3.62, 6.1, amethyst, Enum.Material.Glass, false)
		glass.Transparency = 0.76
	end
end

local function vaultArchitecture(world)
	local darkMarble = Color3.fromRGB(47, 32, 60)
	world:block("Polished gallery spine", 0, 0.024, -33, 17, 0.045, 77, darkMarble, Enum.Material.Marble, false)
	world:block("Arrival gallery foundation", 0, -1.64, 12.6, 57, 1.06, 10, vaultInk, Enum.Material.Marble, false)
	world:block("Arrival gallery canopy", 0, 13.62, 9.6, 55, 0.68, 14.3, darkMarble, Enum.Material.Marble, false)
	for _, side in { -1, 1 } do
		world:block("Aisle edge brass", side * 8.15, 0.055, -33, 0.15, 0.026, 76, oldGold, Enum.Material.Metal, false)
		world:block("Aisle edge black marble", side * 9.05, 0.035, -33, 0.9, 0.06, 76, vaultInk, Enum.Material.Marble, false)
		world:block("Archive dado", side * 27.32, 2.4, -30, 0.28, 4.4, 84, amethyst, Enum.Material.Marble, false)
		world:block("Archive dado fillet", side * 27.1, 4.65, -30, 0.16, 0.22, 84, oldGold, Enum.Material.Metal, false)
		world:block("Arrival wing", side * 27.8, 6.9, 13.8, 0.92, 13.8, 5.1, vaultInk, Enum.Material.Slate, false)
	end
	for _, z in { -17, -32, -47, -62 } do
		for _, side in { -1, 1 } do
			world:block("Gallery pylon foot", side * 24, 0.67, z, 2.7, 1.34, 3, vaultInk, Enum.Material.Marble, false)
			world:block("Ribbed gallery pylon", side * 24, 5.62, z, 2.18, 10.4, 2.2, darkMarble, Enum.Material.Marble, false)
			world:block("Pylon gold seam", side * 24, 6.3, z + 1.13, 0.22, 7.55, 0.12, oldGold, Enum.Material.Metal, false)
			world:block("First soffit step", side * 22.4, 11, z, 5.25, 0.8, 2, amethyst, Enum.Material.Marble, false)
			world:block("Second soffit step", side * 19, 12.05, z, 5.25, 0.8, 1.8, amethyst, Enum.Material.Marble, false)
		end
		world:block("Vault crossbeam", 0, 13.05, z, 39, 0.85, 1.85, vaultInk, Enum.Material.Marble, false)
		local lamp = world:block("Vault opal light", 0, 12.52, z, 13.8, 0.17, 0.56, ivory, Enum.Material.Neon, false)
		world:light(lamp, oldGold, 1.3, 24)
	end
	world:block("Ledger apse", 0, 6.7, -71.12, 22, 13.4, 0.6, darkMarble, Enum.Material.Marble, false)
	local plaque = world:block("Route archive title", 0, 9.5, -70.75, 16.8, 2.1, 0.15, vaultInk, Enum.Material.Metal, false)
	world:block("Gilt stepped crown", 0, 12.25, -70.78, 16, 0.32, 0.17, oldGold, Enum.Material.Metal, false)
	world:block("Gilt inner crown", 0, 11.6, -70.72, 12, 0.23, 0.15, oldGold, Enum.Material.Metal, false)
	world:sign(plaque, "THE  ROUTE  ARCHIVE", ivory)
	local ledgerGlow = world:block("Ledger reading light", 0, 7.2, -69.9, 6, 0.18, 0.36, ivory, Enum.Material.Neon, false)
	world:light(ledgerGlow, ivory, 1.4, 17)
	world:disc("Ledger medallion", 0, 0.06, -62, 13, 0.055, oldGold, Enum.Material.Metal, false)
	world:disc("Ledger medallion center", 0, 0.096, -62, 12.4, 0.05, amethyst, Enum.Material.Marble, false)
end

function Endings.vault(ctx)
	local world = Scenery.new("Ending • The Collector's Vault", ctx)
	world:block("Vault marble", 0, -1, -30, 56, 2, 85, Color3.fromRGB(77, 58, 89), Enum.Material.Marble)
	world:block("Vault ceiling", 0, 14, -30, 56, 0.6, 85, vaultInk, Enum.Material.Slate)
	world:block("Vault back wall", 0, 7, -72, 56, 14, 1.3, vaultInk, Enum.Material.Slate)
	for _, side in { -1, 1 } do
		world:block("Vault wall", side * 28, 7, -30, 1.1, 14, 85, vaultInk, Enum.Material.Slate)
		for i = 1, 5 do vaultShelf(world, side, i) end
	end
	vaultArchitecture(world)
	world:portal("THE COLLECTOR'S VAULT", 0, 0, -6, ivory, vaultInk)
	local ledger = world:block("Collector's ledger", 0, 1.55, -62, 5.4, 3.1, 3.4, vaultInk, Enum.Material.Marble)
	world:block("Ledger cover", 0, 3.3, -62, 3.5, 0.4, 2.5, amethyst, Enum.Material.Metal)
	for _, side in { -1, 1 } do
		world:block("Ivory ledger leaf", side * 0.98, 3.55, -62, 1.87, 0.14, 2.35, ivory, Enum.Material.SmoothPlastic, false)
		for index = -1, 1 do
			world:block("Ledger inscription", side * 0.98, 3.63, -62 + index * 0.47, 1.32, 0.017, 0.042, oldGold, Enum.Material.Metal, false)
		end
	end
	world:caption(ledger, "THE COLLECTOR'S LEDGER", ivory, 38, 3.2, 20)
	if ctx.flags.artifact then
		local order = 0
		local prompts = {}
		local indicators = {}
		local indexUnlocked = false
		local console = world:block("Unlisted record", 0, 1.35, -47, 5.2, 2.7, 2.5, ink, Enum.Material.Marble)
		local consoleText = world:sign(console, "THREE SHELVES. OLDEST FIRST.", gold)
		local indexPrompt = ctx.prompt(console, "Read hidden index", "The Missing Shelf", function(player)
			if not indexUnlocked then return end
			ctx.discover(player, "vault_index", "The missing shelf catalogs objects from futures that never happened. A little clockwork curator steps out of the index.")
		end, 7)
		indexPrompt.Enabled = false
		for index, data in { { 10, -31, "1891" }, { -10, -36, "2046" }, { 10, -42, "2203" } } do
			local x, z, year = table.unpack(data)
			local tab = world:block("Index tab " .. year, x, 1.3, z, 2.3, 2.6, 1.2, stone, Enum.Material.Marble)
			world:sign(tab, year, gold)
			indicators[index] = world:block("Index light", x, 2.72, z, 1.7, 0.21, 0.4, violet, Enum.Material.Neon, false)
			prompts[index] = ctx.prompt(tab, "Index shelf", "Catalog " .. year, function(player)
				if indexUnlocked then return end
				if index <= order then return end
				if index ~= order + 1 then
					order = 0
					for _, indicator in indicators do indicator.Color = violet end
					ctx.notice("Index sequence reset. Start with the oldest shelf.", player)
					return
				end
				order += 1
				indicators[index].Color = jade
				if order == 3 then
					indexUnlocked = true
					for _, prompt in prompts do prompt.Enabled = false end
					indexPrompt.Enabled = true
					consoleText.Text = "THE MISSING SHELF  /  OPEN"
					ctx.notice("The artifact opens an unlisted record. Read the Missing Shelf before signing the ledger.")
				end
			end, 6)
		end
	end
	local sealed = false
	ctx.prompt(ledger, "Sign ledger", "Collector's Vault", function(_, prompt)
		if sealed then return end
		sealed = true
		prompt.Enabled = false
		ledger.Color = violet
		ctx.progress(1, 1, "The vault recognizes your journey")
		ctx.complete("The vault adds your route to its impossible collection.")
	end, 8)
	ctx.progress(0, 1, if ctx.flags.artifact then "Optional: index shelves oldest first. Sign the ledger to finish." else "Sign the collector's ledger.")
	return world:result()
end

local function engineArchitecture(world)
	local iron = Color3.fromRGB(64, 56, 68)
	local oxide = Color3.fromRGB(165, 82, 70)
	local ember = Color3.fromRGB(242, 161, 110)
	world:block("Engine bridge plating", 0, 0.034, -37, 14.5, 0.065, 77, iron, Enum.Material.DiamondPlate, false)
	for _, side in { -1, 1 } do
		world:block("Recessed conduit bed", side * 15.2, 0.047, -35, 2.3, 0.073, 69, ink, Enum.Material.Metal, false)
		for _, z in { -20, -42, -64 } do
			world:block("Engine wall buttress", side * 39, 6.6, z, 2.6, 13.2, 2.55, iron, Enum.Material.Metal, false)
			world:block("Engine box girder", side * 23, 13.1, z, 30, 1.1, 1.8, iron, Enum.Material.Metal, false)
			world:block("Emergency fixture", side * 14, 12.45, z, 6.3, 0.18, 0.43, ember, Enum.Material.Neon, false)
		end
		world:beam("Engine cable feed", Vector3.new(side * 36, 10, -72), Vector3.new(side * 11.5, 11.9, -58), 0.58, oxide, Enum.Material.Metal, false)
	end
	local function ringPoint(index, radius)
		local angle = index * math.pi / 10
		return Vector3.new(math.cos(angle) * radius, 12 + math.sin(angle) * radius, -56.4)
	end
	for segment = 0, 19 do
		if segment ~= 3 and segment ~= 4 and segment ~= 5 then
			world:beam("Split flywheel casing", ringPoint(segment, 9.85), ringPoint(segment + 1, 9.85), 0.82, oxide, Enum.Material.Metal, false)
			if segment % 3 == 0 then
				world:beam("Flywheel induction strip", ringPoint(segment, 9.08), ringPoint(segment + 1, 9.08), 0.18, ember, Enum.Material.Neon, false)
			end
		end
	end
end

function Endings.broken(ctx)
	local world = Scenery.new("Ending • The Broken Floor", ctx)
	world:block("Engine deck", 0, -1, -34, 82, 2, 94, alloy, Enum.Material.DiamondPlate)
	world:block("Engine bulkhead", 0, 7, -81, 82, 14, 1.3, ink, Enum.Material.Metal)
	world:portal("THE BROKEN FLOOR", 0, 0, -6, coral, ink)
	engineArchitecture(world)
	for _, side in { -1, 1 } do
		world:block("Engine casing", side * 40.5, 7, -34, 1, 14, 94, ink, Enum.Material.Metal)
		world:block("Cable channel", side * 9.2, 0.065, -30, 0.55, 0.13, 56, coral, Enum.Material.Neon, false)
		for z = -70, -15, 12 do
			world:block("Safety paint", side * 31, 0.07, z, 6, 0.1, 1.7, gold, Enum.Material.SmoothPlastic, false, side * 27)
		end
	end
	local turbine = world:disc("Unstable engine spindle", 0, 4.2, -49, 13, 8.4, ink, Enum.Material.Metal)
	world:disc("Engine rim", 0, 8.65, -49, 14, 0.65, alloy, Enum.Material.Metal)
	local core = world:ball("Unstable engine heart", 0, 10, -49, 3.1, 3.1, 3.1, coral, Enum.Material.Neon, false)
	local pulse = world:light(core, coral, 2, 22)
	world:oscillate(core, 2.5, 0, 1, 0)
	local status = world:caption(core, "ENGINE  /  UNSTABLE", coral, 57, 2.7, 18)
	local trunk = world:block("Engine divider", 0, 2.6, -49, 34, 5.2, 0.9, alloy, Enum.Material.Metal)
	world:sign(trunk, "TWO CIRCUITS  /  THEN RESTART", coral)
	if not ctx.flags.rescue then
		for _, side in { -1, 1 } do
			local barrier = world:block("Unstable actuator", side * 18, 1.5, -56, 5.5, 3, 1.4, coral, Enum.Material.ForceField)
			world:oscillate(barrier, 3.9, side * 15, 0, 0)
		end
	end
	local lastCircuit = if ctx.flags.repair then "Starboard relay" else nil
	local sideCount = if ctx.flags.repair then 1 else 0
	local cool = not ctx.flags.overclock
	local total = if cool then 3 else 4
	local restarted = false
	local function progress()
		local done = sideCount + (if total == 4 and cool then 1 else 0) + (if restarted then 1 else 0)
		ctx.progress(done, total, if restarted then "Engine stable" elseif sideCount == 1 then "Repair the " .. lastCircuit elseif sideCount < 2 then "Repair the port and starboard circuits" elseif not cool then "Bleed the overclocked pressure" else "Restart the engine at the rear console")
	end
	for index, data in { { -27, -34, "Port breaker" }, { 27, -61, "Starboard relay" } } do
		local x, z, title = table.unpack(data)
		local panel = world:block(title, x, 1.6, z, 4.5, 3.2, 3, ink, Enum.Material.Metal)
		local done = ctx.flags.repair and index == 1
		local label = world:caption(panel, string.upper(title) .. (if done then "  /  READY" else "  /  OFFLINE"), if done then jade else sky, 42, 2.9, 18)
		if not done then
			ctx.prompt(panel, "Repair circuit", title, function(_, prompt)
				if done then return end
				done = true
				sideCount += 1
				lastCircuit = if index == 1 then "Starboard relay" else "Port breaker"
				label.Text = string.upper(title) .. "  /  READY"
				label.TextColor3 = jade
				prompt.Enabled = false
				progress()
			end, 8)
		end
	end
	if not cool then
		local purge = world:disc("Pressure valve", -21, 0.88, -69, 2.7, 1.75, gold, Enum.Material.Metal)
		world:caption(purge, "OVERCLOCK PRESSURE", gold, 24, 2.2, 14)
		ctx.prompt(purge, "Bleed pressure", "Overclock valve", function(player, prompt)
			if cool then return end
			if sideCount < 2 then
				ctx.notice("Repair both circuits before bleeding pressure.", player)
				return
			end
			cool = true
			purge.Color = jade
			prompt.Enabled = false
			progress()
		end, 7)
	end
	local restart = world:block("Restart console", 0, 1.5, -72, 6, 3, 3.7, ink, Enum.Material.Metal)
	world:caption(restart, "ENGINE RESTART", coral, 34, 2.8, 15)
	ctx.prompt(restart, "Restart engine", "Core restart", function(player, prompt)
		if restarted then return end
		if sideCount < 2 or not cool then
			ctx.notice("Finish the engine's repair checklist first.", player)
			return
		end
		restarted = true
		prompt.Enabled = false
		core.Color = jade
		pulse.Color = jade
		turbine.Color = alloy
		status.Text = "ENGINE  /  STABLE"
		status.TextColor3 = jade
		progress()
		ctx.complete("You stabilized the engine. Its memory is intact.")
	end, 8)
	progress()
	return world:result()
end

return Endings
