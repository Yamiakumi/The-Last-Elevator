local RunService = game:GetService("RunService")

local Scenery = require(script.Parent.FloorScenery)

local ink = Color3.fromRGB(24, 23, 42)
local violet = Color3.fromRGB(76, 65, 107)
local coral = Color3.fromRGB(217, 81, 130)
local aqua = Color3.fromRGB(84, 199, 207)
local jade = Color3.fromRGB(151, 244, 188)
local lemon = Color3.fromRGB(241, 190, 109)
local carpet = Color3.fromRGB(46, 38, 66)

local Arcade = {}

local function cabinet(world, title, x, z, yaw, color)
	local frame = world:frame(x, 3, z, yaw)
	local body = world:at(title, frame, Vector3.new(4.2, 6, 3.25), violet, Enum.Material.Metal)
	local screen = world:at("Cabinet display", frame * CFrame.new(0, 0.78, 1.72), Vector3.new(3.34, 2.1, 0.18), ink, Enum.Material.SmoothPlastic, false)
	world:sign(screen, title, color)
	world:at("Cabinet plinth", frame * CFrame.new(0, -2.67, 0.02), Vector3.new(4.26, 0.52, 3.29), ink, Enum.Material.Metal, false)
	for _, side in { -1, 1 } do
		world:at("Cabinet casing seam", frame * CFrame.new(side * 1.87, 0.39, 1.71), Vector3.new(0.18, 4.36, 0.18), color, Enum.Material.SmoothPlastic, false)
	end
	world:at("Cabinet marquee", frame * CFrame.new(0, 2.15, 1.66), Vector3.new(3.48, 0.3, 0.2), color, Enum.Material.Neon, false)
	world:at("Cabinet buttons", frame * CFrame.new(0, -0.65, 1.86), Vector3.new(3.5, 0.45, 0.65), ink, Enum.Material.Metal)
	for button = -1, 1 do
		world:at("Cabinet control", frame * CFrame.new(button * 0.6, -0.35, 1.96), Vector3.new(0.32, 0.15, 0.32), color, Enum.Material.Neon, false)
	end
	return body
end

local function theatre(world)
	world:block("Arcade wool carpet", 0, 0.012, -39, 97.8, 0.02, 101.8, ink, Enum.Material.Fabric, false)
	world:block("Woven lane", 0, 0.025, -39, 21, 0.045, 92, carpet, Enum.Material.Fabric, false)
	for _, side in { -1, 1 } do
		world:block("Woven lane selvage", side * 10.4, 0.052, -39, 0.36, 0.025, 92, coral, Enum.Material.Fabric, false)
		world:block("High wall fascia", side * 48, 8.45, -39, 0.3, 2.3, 97, ink, Enum.Material.Metal, false)
		world:block("Fascia silkline", side * 47.83, 7.32, -39, 0.13, 0.11, 97, aqua, Enum.Material.SmoothPlastic, false)
	end
	local board = world:block("Broadcast scoreboard", 0, 7.45, -89.05, 30.8, 8.55, 0.44, ink, Enum.Material.Metal, false)
	world:block("Scoreboard top housing", 0, 12, -88.86, 32, 0.4, 0.56, violet, Enum.Material.Metal, false)
	world:block("Scoreboard bottom housing", 0, 3.05, -88.86, 32, 0.4, 0.56, violet, Enum.Material.Metal, false)
	for _, side in { -1, 1 } do
		for row = 0, 3 do
			world:block("Fixed signal offset", side * (16.6 + row * 1.65), 5.1 + row * 1.19, -88.62 - row * 0.03, 2.25, 0.16, 0.12, if row % 2 == 0 then coral else aqua, Enum.Material.Neon, false)
		end
	end
	return world:sign(board, "ARCADE  /  NETWORK\nSIGNAL LOST", aqua)
end

function Arcade.Build(ctx)
	local world = Scenery.new("004 • The Glitched Arcade", ctx)
	world:block("Arcade floor", 0, -1, -39, 98, 2, 102, ink, Enum.Material.SmoothPlastic)
	world:block("Arcade ceiling", 0, 13, -39, 98, 0.7, 102, violet, Enum.Material.SmoothPlastic)
	world:block("Arcade back wall", 0, 6.5, -90, 98, 13, 1.4, ink, Enum.Material.Metal)
	for _, side in { -1, 1 } do
		world:block("Arcade wall", side * 49, 6.5, -39, 1.4, 13, 102, violet, Enum.Material.Metal)
		for i = 1, 8 do
			local z = 5 - i * 10.7
			world:block("Wall grid segment", side * 48.27, 5.3, z, 0.15, 3.25, 9.5, if i % 2 == 0 then carpet else ink, Enum.Material.SmoothPlastic, false)
			world:block("Carpet motif", side * (14 + i % 3 * 9), 0.045, z, 2.6, 0.08, 1.1, violet, Enum.Material.Fabric, false, i * 19)
		end
	end
	world:portal("004   THE GLITCHED ARCADE", 0, 0, -6, coral, ink)
	local networkDisplay = theatre(world)
	for index, z in ipairs({ -17, -38, -60, -81 }) do
		local tint = if index % 2 == 0 then coral else aqua
		local lightbar = world:block("Arcade luminaire", 0, 12.55, z, 38, 0.2, 0.48, tint, Enum.Material.Neon, false)
		world:light(lightbar, tint, 1.02, 22)
	end
	for row = 1, 3 do
		for column = 1, 6 do
			if (row == 2 and column == 3) or (row == 3 and column == 4) then continue end
			local x = -38.5 + (column - 1) * 15.4
			local z = -18 - row * 15
			local title = if (row + column) % 3 == 0 then "METEOR TAXI" elseif column % 2 == 0 then "PIXEL PILOT" else "VOID BOWLING"
			cabinet(world, title, x, z, if row % 2 == 0 then 180 else 0, if column % 2 == 0 then aqua else coral)
		end
	end
	local instruction = world:block("Arcade audit board", 0, 3.05, -18, 12, 6.1, 1.2, violet, Enum.Material.Metal)
	world:sign(instruction, "NETWORK DOWN\nFIND THE 3 DIAMOND PANELS\nFIRST PANEL STARTS THE CLOCK", jade)
	if not ctx.flags.shortcut then
		local wall = world:block("Side path splitter", 0, 3, -49, 34, 6, 1.1, violet, Enum.Material.Metal)
		world:sign(wall, "NETWORK DISCONNECT  /  USE SIDE AISLES", coral)
	else
		local path = world:block("Bypass carpet arrow", 0, 0.04, -49, 14, 0.08, 2, jade, Enum.Material.Neon, false)
		world:caption(path, "SERVICE BYPASS OPEN", jade, 22, 4, 13)
	end
	for index, data in { { -30, -38, 60 }, { 30, -75, -60 } } do
		local x, z, travel = table.unpack(data)
		local ghost = world:block("Drifting static block", x, 2.05, z, 6, 4.1, 1.35, violet, Enum.Material.ForceField)
		world:sign(ghost, "STATIC", if index == 1 then coral else aqua)
		world:block("Static transit stripe", 0, 0.04, z, 68, 0.08, 0.4, coral, Enum.Material.Neon, false)
		world:oscillate(ghost, if ctx.flags.rescue then 6.8 else 4.4, travel, 0, 0)
	end
	local loreCabinet = cabinet(world, "NO HIGH SCORES", 37, -83, 0, lemon)
	world:secret(loreCabinet, "No high scores", "arcade_archivist", "The Archivist writes: 'Every changed route leaves a trace. Stop calling it random.'")
	if ctx.flags.artifact then
		local door = world:block("Archive frame", -38, 3, -82, 9, 6, 1.3, violet, Enum.Material.Metal)
		world:sign(door, "AUTHORIZED  /  ROUTE ARCHIVE", lemon)
		local socket = world:block("Arcade artifact reader", -35, 1.35, -84, 2.4, 2.7, 1.9, ink, Enum.Material.Metal)
		world:secret(socket, "Artifact reader", "archive_cache", "The artifact unlocks a route log. Every recorded trip begins at Floor Zero.")
	end

	local windowSeconds = if ctx.flags.overclock then 25 else 39
	local preLocked = if ctx.flags.repair then 1 else 0
	local locked = preLocked
	local closeAt = nil
	local lastSeconds = nil
	local panels = {}
	local function refresh(now)
		local seconds = closeAt and math.max(0, math.ceil(closeAt - now))
		lastSeconds = seconds
		if seconds then
			networkDisplay.Text = string.format("SYNC / %ds\n%d OF 3 STABLE", seconds, locked)
			ctx.progress(locked, 3, "Sync window: " .. seconds .. "s remaining")
		else
			networkDisplay.Text = "NETWORK READY\nACTIVATE A DIAMOND"
			ctx.progress(locked, 3, "Find the diamond panels. First activation opens a " .. windowSeconds .. "s sync window.")
		end
	end
	local function expire(now)
		if closeAt and now >= closeAt then
			closeAt = nil
			locked = preLocked
			for index, state in panels do
				state.active = index <= preLocked
				state.part.Color = if state.active then jade else violet
				state.prompt.Enabled = not state.active
				state.label.Text = if state.active then "◆  STABLE" else "◆"
			end
			ctx.notice("Sync window expired. The network is ready to try again.")
			refresh(now)
		end
	end
	for index, position in {
		Vector3.new(-36, 1.1, -23), Vector3.new(32, 1.1, -59), Vector3.new(-26, 1.1, -81),
	} do
		local box = world:block("Diamond switch", position.X, position.Y, position.Z, 2.1, 2.2, 1.45, if index <= preLocked then jade else violet, Enum.Material.Metal)
		local label = world:sign(box, if index <= preLocked then "◆  STABLE" else "◆", lemon)
		if ctx.flags.scan then world:caption(box, "SCANNED SWITCH  " .. index, jade, 46, 2.3, 14) end
		local state = { active = index <= preLocked, part = box, label = label }
		panels[index] = state
		state.prompt = ctx.prompt(box, "Stabilize", "Diamond panel " .. index, function(_, prompt)
			local now = os.clock()
			expire(now)
			if state.active then return end
			closeAt = closeAt or now + windowSeconds
			state.active = true
			prompt.Enabled = false
			state.part.Color = jade
			state.label.Text = "◆  STABLE"
			locked += 1
			if locked == 3 then
				closeAt = nil
				networkDisplay.Text = "ARCADE  /  NETWORK\nSIGNAL STABLE"
				networkDisplay.TextColor3 = jade
				ctx.progress(3, 3, "Network stabilized")
				ctx.complete("The machines agree on one reality again.")
			else
				refresh(now)
			end
		end, 7)
		state.prompt.Enabled = not state.active
	end
	local timer = RunService.Heartbeat:Connect(function()
		if not closeAt then return end
		local now = os.clock()
		expire(now)
		if closeAt and math.ceil(closeAt - now) ~= lastSeconds then refresh(now) end
	end)
	ctx.addCleanup(function() timer:Disconnect() end)
	refresh(os.clock())
	return world:result()
end

return Arcade
