local RunService = game:GetService("RunService")
local Rules = require(script.Parent.MarketRules)

local Mission = {}
function Mission.Build(world, ctx, colors)
	local ink, amber, jade, coral, slate = table.unpack(colors)
	local installed, hits, finished = 0, 0, false
	local cells, carriers, lastHit = {}, {}, {}
	local started, lastTick, lastHud, lastPhase
	local elapsed, brakeUntil, brakeReady = 0, 0, 0
	local bypassOpen = ctx.flags.shortcut == true
	local function count() return ctx.teamSize() end
	local initialCount = count()
	local previousCount = initialCount
	local function active(player) return not finished and ctx.active(player) end
	local reactor = world:block("Elevator power coupler", 8, 1.65, -15, 5, 3.3, 4, ink, Enum.Material.Metal)
	local station = world:caption(reactor, "POWER / 0 OF 3", jade, 28, 2.8, 9)
	local sockets = {}
	for i = 1, 3 do
		sockets[i] = world:block("Coupler socket", 6 + i, 2, -12.94, 0.6, 1.4, 0.16, slate, Enum.Material.Metal, false)
	end
	-- The covered side aisle offers a slower, permanent alternative to the sweep lane.
	world:block("Service aisle divider", 35, 5, -74, 1, 10, 24, slate, Enum.Material.Metal)
	local gate = world:block("Service aisle shutter", 43.5, 4, -74, 17, 8, 1, ink, Enum.Material.Metal)
	local gateSign = world:sign(gate, "SERVICE AISLE\nOPEN FROM STOCK LANDING", amber)
	local route = world:block("Service route switch", 29, 7, -52, 2.5, 1.5, 2, ink, Enum.Material.Metal)
	world:caption(route, "OPEN SAFE ROUTE", amber, 22, 2, 9)
	for _, z in { -57, -64, -84, -91 } do
		world:block("Service aisle guide", 49, 0.08, z, 3, 0.1, 1, jade, Enum.Material.Neon, false)
	end
	local function openRoute()
		gate.CanCollide = false
		gate.CFrame = world:frame(43.5, 19, -74)
		gateSign.Text = "SERVICE AISLE / OPEN"
	end
	if bypassOpen then openRoute() end
	local routePrompt = ctx.prompt(route, "Open route", "Stock landing switch", function(player, prompt)
		if bypassOpen then return end
		if installed == 0 then ctx.notice("Install the training cell to power the shutter.", player); return end
		bypassOpen = true
		openRoute()
		prompt.Enabled = false
		ctx.notice(player.DisplayName .. " opened the safe aisle on the right.")
	end, 6)
	routePrompt.Enabled = not bypassOpen

	local brake = world:block("Sweep safety brake", -17, 1.4, -62, 3, 2.8, 3, ink, Enum.Material.Metal)
	local brakeLabel = world:caption(brake, "BRAKE / READY", amber, 27, 2.7, 10)
	local signal = world:block("Crossing signal", 0, 7, -66, 14, 2.2, 0.4, ink, Enum.Material.Metal, false)
	local signalText = world:sign(signal, "TRAINING / INSTALL CELL 1", jade)
	local returnSignal = world:sign(signal, signalText.Text, jade, Enum.NormalId.Front)
	local sweeper = world:block("Automated floor sweep", -31, 2, -73, 10, 4, 7, coral, Enum.Material.Metal, false)
	world:sign(sweeper, "01 / SWEEP", ink)
	world:light(sweeper, amber, 1, 12)
	local bumper = world:block("Sweep bumper", -31, 1.1, -68.9, 10.4, 0.8, 0.6, ink, Enum.Material.Rubber, false)
	local stripes = {}
	for _, z in { -68, -78 } do
		stripes[#stripes + 1] = world:block("Crossing stop line", 0, 0.09, z, 68, 0.15, 0.5, jade, Enum.Material.Neon, false)
	end
	ctx.prompt(brake, "Park sweeper", "Sweep safety brake", function(player)
		local now = os.clock()
		if installed == 0 then ctx.notice("The crossing starts after the training cell is installed.", player); return end
		if now < brakeReady then ctx.notice("Brake is cooling. Wait for CROSS or use the safe aisle.", player); return end
		local pressure = Rules.Pressure(count(), ctx.flags.rescue)
		brakeUntil, brakeReady = now + pressure.brake, now + pressure.brake + pressure.cooldown
		elapsed = 0
		ctx.notice(player.DisplayName .. " parked the sweeper. CROSS now!")
	end, 6)

	local function refresh()
		local carried = {}
		for _, cell in cells do
			if cell.owner then table.insert(carried, "C" .. cell.index .. ": " .. cell.owner.DisplayName) end
		end
		local hint = if installed == 0 then (if #carried == 0 then "Pick up cell 1 beside the entrance." else "Install cell 1 at POWER to unlock the crossing.")
			else (if #carried > 0 then table.concat(carried, " | ") else "Collect cargo beyond the striped crossing.")
		station.Text = string.format("POWER / %d OF 3", installed)
		ctx.progress(installed, 3, hint)
	end
	local function checkpoint(cell, z)
		cell.safe = world:frame((cell.index - 2) * 4, 2, z)
		cell.dock = if z == -85 then "stock" else "coupler"
	end
	local function release(cell, reason)
		local owner = cell.owner
		if not owner then return end
		carriers[owner] = nil
		cell.owner = nil
		cell.character = nil
		cell.part.CFrame = cell.safe
		cell.label.Text = "CELL " .. cell.index .. " / PICK UP"
		cell.prompt.ActionText = "Carry cell"
		if reason then ctx.notice(reason .. (if cell.dock then " Collect at " .. cell.dock .. " relay." else " Collect at the original pickup.")) end
		refresh()
	end
	for _, z in { -85, -61 } do
		local dock = world:block("Relay dock", 0, 0.15, z, 10, 0.3, 5, ink, Enum.Material.Metal)
		world:caption(dock, if z < -73 then "STOCK RELAY" else "COUPLER RELAY", jade, 20, 2, 8)
		ctx.prompt(dock, "Leave cell here", if z < -73 then "Stock relay dock" else "Coupler relay dock", function(player)
			local cell = carriers[player]
			if not cell then
				ctx.notice("A carrier can leave a cell here for you to collect.", player)
				return
			end
			-- Separate the pickup positions even when both carriers arrive together.
			checkpoint(cell, z)
			release(cell, player.DisplayName .. " left cell " .. cell.index .. ".")
		end, 5)
	end
	for index, point in { Vector3.new(-12, 2, -25), Vector3.new(-24, 2, -88), Vector3.new(25, 2, -89) } do
		world:disc("Cargo dock", point.X, 0.35, point.Z, 4, 0.7, ink, Enum.Material.Metal)
		local part = world:block("Energy cell", point.X, point.Y, point.Z, 1.35, 2.2, 1.35, jade, Enum.Material.Neon, false)
		local cell = { part = part, index = index, safe = part.CFrame, installed = false }
		cells[index] = cell
		cell.label = world:caption(part, "CELL " .. index .. " / PICK UP", jade, 32, 2, 8)
		cell.prompt = ctx.prompt(part, "Carry cell", "Energy cell " .. index, function(player)
			if cell.installed then return end
			if index > 1 and installed == 0 then ctx.notice("Install cell 1 first. It powers the cargo docks.", player); return end
			if cell.owner == player then
				release(cell, player.DisplayName .. " returned cell " .. index .. " to its last safe pickup point.")
				return
			end
			if carriers[player] then ctx.notice("One cell at a time. Install or set yours down first.", player); return end
			if cell.owner then ctx.notice("Meet at a relay dock for a handoff.", player); return end
			if not ctx.root(player) then return end
			cell.owner, carriers[player] = player, cell
			cell.character = player.Character
			cell.label.Text = "CELL " .. index .. " / " .. player.DisplayName
			cell.prompt.ActionText = "Return to checkpoint"
			ctx.notice("Carry to POWER or leave at a relay dock.", player)
			refresh()
		end, 5)
	end
	ctx.prompt(reactor, "Install carried cell", "Elevator power coupler", function(player)
		local cell = carriers[player]
		if not cell or cell.installed then ctx.notice("Bring a cell here yourself, or take a teammate's dropped cell.", player); return end
		cell.installed, cell.owner = true, nil
		carriers[player] = nil
		cell.prompt.Enabled = false
		cell.part.Transparency = 1
		cell.part.WorldLabel.Enabled = false
		installed += 1
		sockets[installed].Color = jade
		sockets[installed].Material = Enum.Material.Neon
		refresh()
		if installed == 1 then ctx.notice("Cargo docks unlocked. Two carriers, a brake operator and a route scout can split up. Watch the crossing signal.") end
		if installed == 3 then
			finished = true
			local report = Rules.Report(true, hits, os.clock() - (started or os.clock()), initialCount)
			ctx.report(report)
			ctx.complete(string.format("Power restored! Clean transport %d/100; %d sweep hits. Crew recalled to the elevator.", report.clean, hits))
		end
	end, 6)
	local nextSample = 0
	local heartbeat = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now < nextSample or not active() then return end
		nextSample = now + 0.1
		started = started or now
		local dt = math.min(now - (lastTick or now), 0.25)
		lastTick = now
		local pressure = Rules.Pressure(count(), ctx.flags.rescue)
		if previousCount ~= count() then
			previousCount = count()
			elapsed = 0 -- A departing teammate never cuts short a telegraph.
		end
		if installed > 0 and now >= brakeUntil then elapsed += dt end
		local phase, remaining, alpha = Rules.Crossing(elapsed, pressure)
		if installed == 0 then phase, remaining = "TRAINING", 0
		elseif now < brakeUntil then phase, remaining, alpha = "BRAKE / CROSS", brakeUntil - now, 0 end
		local x = if phase == "SWEEP" then -31 + 62 * alpha else -31
		sweeper.CFrame = world:frame(x, 2, -73)
		bumper.CFrame = world:frame(x, 1.1, -68.9)
		local danger = phase == "SWEEP" or phase == "CLEAR THE LANE"
		for _, stripe in stripes do stripe.Color = if danger then coral else jade end
		local changed = phase ~= lastPhase
		if changed then
			lastPhase = phase
			if phase == "CLEAR THE LANE" then ctx.notice("Sweep in 3 seconds. Leave the striped lane!") end
		end
		if changed or now >= (lastHud or 0) then
			lastHud = now + 1
			signalText.Text = if installed == 0 then "TRAINING / INSTALL CELL 1" else string.format("%s / %ds", phase, math.ceil(remaining))
			signalText.TextColor3 = if danger then coral else jade
			returnSignal.Text = signalText.Text
			returnSignal.TextColor3 = signalText.TextColor3
			brakeLabel.Text = if now < brakeUntil then "BRAKE / CROSS" elseif now < brakeReady then "BRAKE / " .. math.ceil(brakeReady - now) .. "s" else "BRAKE / READY"
			ctx.status(signalText.Text)
		end
		for _, player in ctx.members() do
			local root = ctx.root(player)
			local cell = carriers[player]
			if root then
				local p = world.origin:PointToObjectSpace(root.Position)
				if phase == "SWEEP" and math.abs(p.X - x) < 6 and math.abs(p.Z + 73) < 4.5 and p.Y < 5 and p.Y > -1 and now >= (lastHit[player] or 0) then
					lastHit[player] = now + 2
					hits += 1
					if cell then release(cell, player.DisplayName .. " dropped cell " .. cell.index .. ".") end
					ctx.bump(player, Vector3.new(0, 18, if p.Z > -73 then 28 else -28))
					ctx.notice("Sweeper hit. Wait for CROSS or take the side aisle.", player)
				end
			end
		end
		for _, cell in cells do
			if cell.owner then
				local root = if active(cell.owner) then ctx.root(cell.owner) else nil
				if not root or cell.owner.Character ~= cell.character then
					release(cell, "Carrier lost. Cell " .. cell.index .. " recovered.")
				else
					local p = world.origin:PointToObjectSpace(root.Position)
					-- Cargo checkpoints are always on unobstructed ground, never on scenery or in the lane.
					if cell.index > 1 and p.Y < 5 and p.Y > 0 then
						if p.Z > -66 then checkpoint(cell, -61)
						elseif p.Z < -80 then checkpoint(cell, -85) end
					end
					cell.part.CFrame = root.CFrame * CFrame.new(0, 0, -2)
				end
			end
		end
	end)
	ctx.addCleanup(function() heartbeat:Disconnect(); table.clear(carriers) end)
	refresh()
	local result = world:result()
	result.failureMessage = "Power recall: not all three cells reached the coupler. Dropped cells return to a safe apron; use the brake or service aisle."
	result.report = function() return Rules.Report(finished, hits, os.clock() - (started or os.clock()), initialCount) end
	return result
end
return Mission

