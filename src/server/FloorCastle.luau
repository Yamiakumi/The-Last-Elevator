local Scenery = require(script.Parent.FloorScenery)

local rock = Color3.fromRGB(87, 91, 126)
local stone = Color3.fromRGB(184, 204, 225)
local moss = Color3.fromRGB(113, 158, 148)
local sky = Color3.fromRGB(141, 205, 247)
local gold = Color3.fromRGB(230, 197, 139)
local lilac = Color3.fromRGB(179, 156, 226)
local ink = Color3.fromRGB(61, 56, 89)
local jade = Color3.fromRGB(150, 255, 203)
local dusk = Color3.fromRGB(101, 88, 136)

local Castle = {}

local function bridge(world, from, to, sections, gap, width)
	local start = world.origin:PointToWorldSpace(from)
	local finish = world.origin:PointToWorldSpace(to)
	local length = (finish - start).Magnitude
	local sectionLength = length / sections
	for section = 1, sections do
		local middle = start:Lerp(finish, (section - 0.5) / sections)
		local frame = CFrame.lookAt(middle, finish)
		world:at("Bridge slab", frame, Vector3.new(width, 0.7, sectionLength - gap), stone, Enum.Material.Cobblestone)
		for _, side in { -1, 1 } do
			world:at("Bridge guide", frame * CFrame.new(side * (width / 2 - 0.23), 0.39, 0), Vector3.new(0.32, 0.12, sectionLength - gap), sky, Enum.Material.Neon, false)
		end
	end
end

local function island(world, x, z, width, depth)
	world:block("Island terrace", x, -1.25, z, width, 2.5, depth, moss, Enum.Material.Grass)
	world:block("Exposed bedrock", x, -4.5, z, width - 2, 5.4, depth - 2, rock, Enum.Material.Slate)
	for index, data in ipairs({
		{ 0, -2.5, 0, 1.01, 1.42, 0.94, dusk, -3 },
		{ 2.5, -5.7, -1, 0.85, 2.8, 0.79, rock, 7 },
		{ -1.4, -8.1, -2.5, 0.62, 3.4, 0.55, dusk, 15 },
		{ -2, -10.8, 2, 0.35, 3.8, 0.32, ink, -12 },
	}) do
		local offsetX, y, offsetZ, w, h, d, tint, yaw = table.unpack(data)
		local frame = world:frame(x + offsetX, y, z + offsetZ, yaw) * CFrame.Angles(0, 0, math.rad(index * 3 - 7))
		world:at("Suspended rock strata", frame, Vector3.new(width * w, h, depth * d), tint, Enum.Material.Slate, false)
	end
	world:block("Courtyard stone inlay", x, 0.026, z, math.min(9, width * 0.32), 0.048, depth - 2.5, dusk, Enum.Material.Slate, false)
end

local function tower(world, x, z, height)
	world:disc("Tower foundation", x, 0.55, z, 10, 1.1, rock, Enum.Material.Cobblestone)
	world:disc("Tower stonework", x, height / 2, z, 8.4, height, stone, Enum.Material.Cobblestone)
	world:disc("Tower ring", x, height - 1.1, z, 9.8, 0.7, dusk, Enum.Material.Slate)
	world:disc("Tower crown", x, height + 0.1, z, 9.2, 0.8, dusk, Enum.Material.Slate)
	for merlon = 0, 5 do
		local angle = merlon * math.pi / 3
		local ringX, ringZ = math.cos(angle), math.sin(angle)
		world:block("Merlon", x + ringX * 3.8, height + 1.1, z + ringZ * 3.8, 1.4, 2.1, 1.5, stone, Enum.Material.Cobblestone)
		world:block("Tower vertical buttress", x + ringX * 4.21, height * 0.43, z + ringZ * 4.21, 0.73, height * 0.76, 0.95, dusk, Enum.Material.Slate, false, 90 - math.deg(angle))
	end
	for _, side in { -1, 1 } do
		world:block("Sapphire lancet slit", x + side * 1.07, height * 0.68, z + 4.21, 0.39, 3.1, 0.16, sky, Enum.Material.Neon, false)
	end
	world:block("Tower sigil", x, height * 0.63, z + 4.25, 0.8, 3.9, 0.19, dusk, Enum.Material.Fabric, false)
	world:disc("Spire socket", x, height + 0.74, z, 5.65, 1.25, rock, Enum.Material.Slate, false)
	world:disc("Spire shoulder", x, height + 1.68, z, 4.28, 1.35, dusk, Enum.Material.Slate, false)
	world:disc("Spire lantern", x, height + 2.6, z, 2.35, 1.28, stone, Enum.Material.Slate, false)
	world:disc("Spire needle", x, height + 4.15, z, 0.36, 2.25, gold, Enum.Material.Metal, false)
end

local function skyLandmark(world)
	world:ball("Remote blue moon", -17, 28, -133, 31, 31, 1.5, Color3.fromRGB(197, 225, 245), Enum.Material.SmoothPlastic, false)
	world:ball("Moon shadow", -11.8, 30, -131.85, 26, 28, 1.5, dusk, Enum.Material.SmoothPlastic, false)
	for _, side in { -1, 1 } do
		for index = 0, 3 do
			world:block("Floating crown foundation", side * (9 + 1.37 * index), 1.3 + index * 0.43, -98, 3.1, 2.6 + index * 0.86, 4.4, dusk, Enum.Material.Cobblestone, false)
		end
		world:block("Crown pier", side * 9.2, 8.2, -98, 2.7, 15.3, 3.15, stone, Enum.Material.Cobblestone, false)
		world:beam("Crown pointed arch", Vector3.new(side * 9.2, 14.4, -98), Vector3.new(0, 22, -98), 1.55, stone, Enum.Material.Cobblestone, false)
		world:beam("Crown archivolt", Vector3.new(side * 10.3, 15.1, -97.4), Vector3.new(0, 23.4, -97.4), 0.31, gold, Enum.Material.Metal, false)
	end
	local jewel = world:frame(0, 17.4, -97.3) * CFrame.Angles(0, 0, math.rad(45))
	world:at("Crown suspended jewel", jewel, Vector3.new(1.8, 1.8, 0.66), sky, Enum.Material.Neon, false)
end

function Castle.Build(ctx)
	local world = Scenery.new("003 • The Floating Castle", ctx)
	island(world, 0, -6, 44, 40)
	island(world, -30, -51, 25, 25)
	island(world, 30, -51, 25, 25)
	island(world, 0, -82, 44, 28)
	skyLandmark(world)
	world:portal("003   THE FLOATING CASTLE", 0, 0, -5, sky, ink)
	local safe = ctx.flags.rescue or ctx.flags.repair
	for _, side in { -1, 1 } do
		bridge(world, Vector3.new(side * 13, -0.35, -23), Vector3.new(side * 24, -0.35, -42), 3, if safe then 0.2 else 2.6, 8.5)
		bridge(world, Vector3.new(side * 25, -0.35, -61), Vector3.new(side * 14, -0.35, -72), 2, if safe then 0.2 else 2.5, 8)
		tower(world, side * 33, -56, 13.5)
		tower(world, side * 16, -84, 18)
	end
	if ctx.flags.shortcut or ctx.flags.overclock then
		bridge(world, Vector3.new(0, -0.35, -22), Vector3.new(0, -0.35, -70), 6, 3.4, 6)
		local marker = world:block("Discovered path marker", 0, 0.6, -23, 5, 1.2, 0.6, lilac, Enum.Material.Neon, false)
		world:caption(marker, "RIFT BRIDGE  /  JUMP THE GAPS", lilac, 25, 2.6, 17)
	end
	for index = 1, 14 do
		local x = -67 + (index * 37 % 135)
		local z = -6 - (index * 31 % 127)
		local tint = if index % 2 == 0 then Color3.fromRGB(174, 195, 218) else Color3.fromRGB(214, 223, 240)
		world:ball("Drift cloud", x, -16 - index % 3, z, 21 + index % 8, 3.3, 12 + index % 7, tint, Enum.Material.SmoothPlastic, false)
		if index % 2 == 0 then
			world:ball("Cloud shoulder", x + 5.5, -15.8 - index % 3, z - 1.8, 10, 3.6, 8, tint, Enum.Material.SmoothPlastic, false)
		end
	end
	local clue = world:block("Clue lectern", 0, 1.55, -16, 8, 3.1, 1.2, ink, Enum.Material.Slate)
	world:sign(clue, if ctx.flags.scan then "SCANNED ORDER\nMOON > COMET > CROWN" else "THE NIGHT WAKES.\nA LIGHT CROSSES.\nTHEN A KING RISES.", gold)
	ctx.prompt(clue, "Read inscription", "Order of ascension", function(player)
		ctx.notice(if ctx.flags.scan then "Scan result: Moon, Comet, Crown." else "The night wakes. A light crosses. Then a king rises.")
	end, 8)
	if ctx.flags.rescue then
		local guide = world:ball("Rescued Glimmer", -8, 1.4, -16, 1.9, 2.7, 1.9, sky, Enum.Material.Neon, false)
		world:caption(guide, "GLIMMER  /  BRIDGEKEEPER", sky, 26, 2.3, 14)
		world:oscillate(guide, 2.4, 0, 0.65, 0)
		ctx.prompt(guide, "Greet", "Glimmer", function(player)
			ctx.notice("Glimmer fitted the missing bridge stones. The side crossings are safe.", player)
		end, 7)
	end
	for _, x in { -9, 9 } do
		world:block("Chapel side wall", x, 3, -90, 1, 6, 10, rock, Enum.Material.Cobblestone)
	end
	world:block("Chapel altar wall", -2, 3, -93.5, 14, 6, 1, rock, Enum.Material.Cobblestone)
	world:block("Chapel roof", 0, 6.5, -90, 19, 1, 10, stone, Enum.Material.Slate)
	world:block("Fallen chapel screen", -2, 2.1, -86.8, 12, 4.2, 0.75, stone, Enum.Material.Cobblestone)
	local relic = world:block("Crown shard", -3, 1.5, -91, 1.5, 2.5, 1, lilac, Enum.Material.Neon, false, 38)
	world:light(relic, lilac, 1, 8)
	world:secret(relic, "Crown shard", "castle_relic", "The shard fits a socket shaped like the elevator core. Someone has carried it between worlds before.")
	if ctx.flags.artifact then
		local socket = world:block("Chapel artifact socket", 5.7, 1.5, -92, 2.4, 2.6, 1.2, ink, Enum.Material.Slate)
		world:secret(socket, "Artifact socket", "archive_cache", "The artifact unlocks a route log. Every recorded trip begins at Floor Zero.")
	end

	local activated = 0
	local mechanisms = {}
	local mechanismData = {
		{ "Moon", -30, -45, sky }, { "Comet", 30, -45, lilac }, { "Crown", 0, -79, gold },
	}
	for index, data in mechanismData do
		local title, x, z, color = table.unpack(data)
		local stand = world:disc(title .. " plinth", x, 0.6, z, 4.2, 1.2, ink, Enum.Material.Slate)
		local sigil
		if index == 1 then
			sigil = world:ball("Moon sigil", x, 1.95, z, 1.54, 1.54, 0.79, color, Enum.Material.Neon, false)
		elseif index == 2 then
			local frame = world:frame(x, 1.95, z) * CFrame.Angles(0, 0, math.rad(37))
			sigil = world:at("Comet sigil", frame, Vector3.new(2.09, 0.48, 0.62), color, Enum.Material.Neon, false)
		else
			sigil = world:block("Crown sigil", x, 1.95, z, 2.05, 0.58, 0.87, color, Enum.Material.Neon, false)
			for tine = -1, 1 do
				local height = if tine == 0 then 0.78 else 0.56
				world:block("Crown tine", x + tine * 0.72, 2.18 + height / 2, z, 0.32, height, 0.53, gold, Enum.Material.Metal, false)
			end
		end
		local caption = world:caption(sigil, string.upper(title), color, 47, 2.05, 10)
		mechanisms[index] = { sigil = sigil, caption = caption }
		ctx.prompt(stand, "Turn mechanism", title, function(player)
			if index <= activated then
				ctx.notice(title .. " is already aligned.", player)
				return
			end
			if index ~= activated + 1 then
				activated = 0
				for key, mechanism in mechanisms do
					mechanism.sigil.Color = mechanismData[key][4]
					mechanism.caption.Text = string.upper(mechanismData[key][1])
				end
				ctx.progress(0, 3, "Order reset. Check the inscription near the entrance.")
				ctx.notice("The mechanisms reset. The inscription gives their order.")
				return
			end
			activated += 1
			sigil.Color = jade
			caption.Text = string.upper(title) .. "  ✓"
			ctx.progress(activated, 3, title .. " aligned")
			if activated == 3 then ctx.complete("The crown answers. The castle has unlocked the elevator.") end
		end, 8)
	end
	ctx.progress(0, 3, "Read the inscription and turn the three mechanisms in order.")
	return world:result(nil, -11.5)
end

return Castle
