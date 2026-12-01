local RunService = game:GetService("RunService")
local Scenery = require(script.Parent.FloorScenery)

local ground = Color3.fromRGB(185, 182, 168)
local shadow = Color3.fromRGB(92, 94, 107)
local ridge = Color3.fromRGB(143, 145, 147)
local shell = Color3.fromRGB(221, 224, 215)
local ink = Color3.fromRGB(41, 52, 67)
local amber = Color3.fromRGB(230, 169, 91)
local steelBlue = Color3.fromRGB(86, 118, 136)
local sky = Color3.fromRGB(131, 219, 255)
local jade = Color3.fromRGB(157, 249, 192)

local Moon = {}

local function horizon(world)
	world:ball("Earthrise", 29, 26, -159, 32, 32, 1.6, Color3.fromRGB(129, 188, 217), Enum.Material.SmoothPlastic, false)
	world:ball("Earthrise night side", 35, 23, -157.95, 25, 27.4, 1.5, Color3.fromRGB(53, 79, 112), Enum.Material.SmoothPlastic, false)
	for index, data in ipairs({
		{ -57, -125, 35, 13.2 }, { -40, -139, 39, 14.1 }, { -16, -144, 38, 9.1 },
		{ 10, -146, 33, 7.2 }, { 39, -145, 29, 12 }, { 60, -136, 32, 11.4 },
	}) do
		local x, z, width, height = table.unpack(data)
		local frame = world:frame(x, -height * 0.07, z, (index * 47 % 23) - 11)
			* CFrame.Angles(0, 0, math.rad(index % 2 == 0 and -12 or 9))
		world:at("Lunar massif", frame, Vector3.new(width, height, 25), if index % 2 == 0 then shadow else steelBlue, Enum.Material.Basalt, false)
		world:ball("Massif foothill", x + width * 0.18, -2.2, z + 9, width * 0.75, height * 0.6, 18, ridge, Enum.Material.Basalt, false)
	end
end

local function lab(world, x, z, title, openSide)
	world:block(title .. " foundation", x, 0.23, z, 22, 0.46, 18, ink, Enum.Material.Metal)
	world:block(title .. " roof", x, 7.65, z, 22.5, 0.7, 18.5, shell, Enum.Material.Metal)
	world:block(title .. " back wall", x, 3.8, z - 8.6, 22, 7.2, 0.7, shell, Enum.Material.Metal)
	world:block(title .. " right wall", x + 10.7, 3.8, z, 0.7, 7.2, 17.5, shell, Enum.Material.Metal)
	if not openSide then
		world:block(title .. " left wall", x - 10.7, 3.8, z, 0.7, 7.2, 17.5, shell, Enum.Material.Metal)
	end
	for _, side in { -1, 1 } do
		world:block(title .. " front wall", x + side * 7.5, 3.8, z + 8.6, 7, 7.2, 0.7, shell, Enum.Material.Metal)
		world:block(title .. " foot band", x + side * 7.5, 1, z + 9.02, 7, 0.92, 0.14, steelBlue, Enum.Material.Metal, false)
		world:block(title .. " hazard stripe", x + side * 4.22, 1.7, z + 9.11, 0.45, 2.6, 0.11, amber, Enum.Material.SmoothPlastic, false)
		world:block(title .. " casing rib", x + side * 9.5, 4.2, z + 9.07, 0.58, 6.22, 0.15, steelBlue, Enum.Material.Metal, false)
		world:block(title .. " roof spine", x + side * 6.2, 8.22, z, 1.08, 0.46, 18.25, steelBlue, Enum.Material.Metal, false)
		for row = 1, 3 do
			world:block(title .. " air intake louver", x + side * 7.65, 3.12 + row * 0.3, z + 9.06, 2.6, 0.11, 0.12, ink, Enum.Material.Metal, false)
		end
	end
	local sign = world:block(title .. " door plate", x, 6.8, z + 9, 8, 1.7, 0.25, ink, Enum.Material.Metal)
	world:sign(sign, title, sky)
	local strip = world:block(title .. " light", x, 7.12, z, 12, 0.21, 0.48, sky, Enum.Material.Neon, false)
	world:light(strip, sky, 1.4, 20)
	for _, offset in { -6, 6 } do
		world:block("Equipment bank", x + offset, 1.5, z - 4.6, 5, 3, 4.7, ink, Enum.Material.Metal)
		world:block("Equipment bank access panel", x + offset, 1.53, z - 2.2, 4.1, 1.65, 0.1, steelBlue, Enum.Material.Metal, false)
		world:block("Equipment bank pilot light", x + offset, 2.17, z - 2.11, 0.64, 0.11, 0.12, amber, Enum.Material.Neon, false)
	end
end

function Moon.Build(ctx)
	local world = Scenery.new("005 • The Moon Station", ctx)
	world:block("Moon surface", 0, -2, -53, 130, 4, 132, ground, Enum.Material.Slate)
	horizon(world)
	for _, side in { -1, 1 } do
		world:block("Outer lunar plain", side * 79, -2.7, -53, 45, 3.2, 139, ridge, Enum.Material.Slate, false, side * 5)
	end
	world:block("Far lunar plain", 0, -2.6, -138, 154, 3, 39, ridge, Enum.Material.Slate, false)
	for index = 1, 8 do
		local x = if index % 2 == 0 then -16 - index * 1.5 else 15 + index * 1.8
		local z = 1 - index * 11.9
		world:ball("Windless ejecta fan", x, -0.19, z, 8.1 + index % 3 * 3.2, 0.45, 6.15, ridge, Enum.Material.Slate, false)
	end
	for index = 1, 22 do
		local x = if index % 2 == 0 then -57 + index % 5 else 56 - index % 4
		local z = 7 - (index * 29 % 120)
		local size = 2 + (index * 17 % 23) / 4
		world:ball("Basalt boulder", x, size * 0.19, z, size * 1.4, size * 0.63, size, if index % 3 == 0 then ridge else shadow, Enum.Material.Basalt)
	end
	for _, values in { { -25, -73, 18 }, { 35, -24, 17 }, { 38, -92, 14 }, { -35, -93, 13 } } do
		local x, z, diameter = table.unpack(values)
		world:disc("Impact rim", x, 0.018, z, diameter, 0.06, ridge, Enum.Material.Slate, false)
		world:disc("Impact shadow", x + 0.6, 0.055, z, diameter * 0.75, 0.04, shadow, Enum.Material.Slate, false)
	end
	for i = 1, 8 do
		local z = -8 - i * 10
		for _, side in { -1, 1 } do
			world:block("Traverse stake", side * 7.4, 0.51, z, 0.36, 1, 0.36, ink, Enum.Material.Metal, false)
			world:block("Traverse lamp", side * 7.4, 1.05, z, 0.32, 0.22, 0.32, amber, Enum.Material.Neon, false)
		end
	end
	world:portal("005   SELENE OUTPOST", 0, 0, -6, sky, ink)
	lab(world, -30, -34, "HABITAT  /  A", ctx.flags.rescue)
	lab(world, 30, -65, "REPAIR BAY  /  B", ctx.flags.shortcut)
	for _, x in { -27, 27 } do
		for index = 1, 3 do
			local z = -80 - index * 7
			world:block("Solar rack foot", x, 1.2, z, 1.2, 2.4, 1.2, ink, Enum.Material.Metal)
			local frame = world:frame(x, 2.75, z, math.sign(x) * 9) * CFrame.Angles(0, 0, math.rad(20))
			world:at("Solar panel", frame, Vector3.new(9, 0.46, 4.5), Color3.fromRGB(45, 66, 127), Enum.Material.Glass)
			for stripe = -3, 3, 2 do
				world:at("Solar cell divider", frame * CFrame.new(stripe, 0.24, 0), Vector3.new(0.11, 0.03, 4.3), sky, Enum.Material.Metal, false)
			end
		end
	end
	local base = world:disc("Transmitter base", 0, 0.46, -99, 16, 0.92, ink, Enum.Material.Metal)
	world:caption(base, "SELENE TRANSMITTER", sky, 43, 5, 15)
	world:disc("Transmitter service apron", 0, 0.044, -99, 23.2, 0.075, steelBlue, Enum.Material.SmoothPlastic, false)
	world:disc("Transmitter approach marker", 0, 0.092, -99, 22.6, 0.055, ground, Enum.Material.Slate, false)
	world:disc("Antenna mast", 0, 5.1, -102, 1.5, 9.6, shell, Enum.Material.Metal)
	for _, side in { -1, 1 } do
		world:beam("Mast outrigger", Vector3.new(side * 5.5, 1, -102), Vector3.new(0, 6.6, -102), 0.42, steelBlue, Enum.Material.Metal, false)
	end
	local dish = world:at("Antenna reflector", world:frame(0, 10.7, -102) * CFrame.Angles(0, 0, math.rad(61)), Vector3.new(1.45, 12, 12), shell, Enum.Material.Metal, false, Enum.PartType.Cylinder)
	local dishRest = dish.CFrame
	local rim = world:at("Reflector rim", dish.CFrame * CFrame.new(-0.7, 0, 0), Vector3.new(0.19, 12.35, 12.35), steelBlue, Enum.Material.Metal, false, Enum.PartType.Cylinder)
	local liveSignal = world:ball("Signal emitter", 3.15, 12.6, -102, 1.25, 1.25, 1.25, amber, Enum.Material.Neon, false)
	world:light(liveSignal, amber, 1.4, 16)
	local hologram = world:block("Antenna status", 0, 3.6, -98.5, 5.3, 1.7, 0.2, ink, Enum.Material.SmoothPlastic, false)
	local status = world:sign(hologram, "OFFLINE", amber)
	local dial = world:block("Signal gauge", 0, 5.1, -98.5, 8, 0.55, 0.2, ink, Enum.Material.Metal, false)
	local target = world:block("Lock band", 0, 5.1, -98.35, 1.5, 0.48, 0.12, jade, Enum.Material.Neon, false)
	local needle = world:block("Signal needle", -3.7, 5.1, -98.2, 0.17, 0.82, 0.12, sky, Enum.Material.Neon, false)
	local transmit = world:block("Transmission console", 15, 1.45, -85, 3.2, 2.9, 2.8, steelBlue, Enum.Material.Metal)
	world:prop("SeleneReceiver", 15, 2.9, -85)
	world:caption(transmit, "TRANSMIT", sky, 24, 2.5, 10)
	local stabilizer = world:block("Gain control", -15, 1.36, -89, 3, 2.72, 2.8, steelBlue, Enum.Material.Metal)
	world:caption(stabilizer, "GAIN CONTROL", sky, 24, 2.5, 11)
	local recorder = world:block("Flight recorder", -11.5, 0.68, -111, 2.9, 1.36, 1.8, amber, Enum.Material.Metal)
	world:sign(recorder, "SELENE\nLOG 00", ink)
	world:secret(recorder, "Flight recorder", "moon_echo", "Flight record: the same elevator was photographed on four worlds before this station opened.")
	if ctx.flags.artifact then
		local socket = world:block("Buried archive reader", 12, 0.68, -111, 2.9, 1.36, 1.8, shadow, Enum.Material.Metal)
		world:secret(socket, "Artifact reader", "archive_cache", "The artifact unlocks a route log. Every recorded trip begins at Floor Zero.")
	end

	local installed = if ctx.flags.repair then 1 else 0
	local purged = not ctx.flags.overclock
	local total = if purged then 3 else 4
	local aligned = false
	local sweepingSince, boostedUntil, lockUntil
	local gaugeTravel = 7.4
	local window = 0.19
	local function sweep(now)
		local cycle = ((now - sweepingSince) % 4) / 2
		return if cycle <= 1 then cycle else 2 - cycle
	end
	local parts = {
		{ name = "Fuse pack", x = -30, z = -37, console = -7, tint = amber, found = ctx.flags.repair, installed = ctx.flags.repair },
		{ name = "Signal relay", x = 30, z = -68, console = 7, tint = sky, found = false, installed = false },
	}
	local function refresh()
		local step = installed + (if total == 4 and purged then 1 else 0) + (if aligned then 1 else 0)
		if installed < 2 then
			local ready = 0
			for _, part in parts do
				if part.found and not part.installed then ready += 1 end
			end
			ctx.progress(step, total, string.format("%d parts ready to fit • recover the rest in modules A and B", ready))
		elseif not purged then
			ctx.progress(step, total, "Overclock detected • purge the hot coolant before alignment.")
		elseif not aligned then
			ctx.progress(step, total, "Start the dish sweep, lock in the green band, then send at the separate console.")
		else
			ctx.progress(step, total, "Transmission restored")
		end
	end
	for _, component in parts do
		if not component.found then
			local part
			if component.name == "Fuse pack" then
				part = world:block(component.name, component.x, 1.55, component.z, 1.6, 2.1, 1.6, component.tint, Enum.Material.Neon, false, 27)
			else
				part = world:disc(component.name, component.x, 1.55, component.z, 2.15, 0.65, component.tint, Enum.Material.Neon, false)
			end
			world:caption(part, string.upper(component.name), component.tint, if ctx.flags.scan then 49 else 17, 2.1, 10)
			ctx.prompt(part, "Recover", component.name, function(_, prompt)
				if component.found then return end
				component.found = true
				prompt.Enabled = false
				part.Transparency = 1
				part.WorldLabel.Enabled = false
				refresh()
			end, 8)
		end
		local cabinet = world:block("Equipment socket", component.console, 1.35, -94, 3.5, 2.7, 3, ink, Enum.Material.Metal)
		local glow = world:block("Socket status", component.console, 2.2, -92.46, 2.6, 0.4, 0.12, if component.installed then jade else component.tint, Enum.Material.Neon, false)
		local label = world:caption(cabinet, if component.installed then "FUSE PACK  /  FITTED" else string.upper(component.name) .. "  /  EMPTY", component.tint, 23, 2.7, 13)
		if not component.installed then
			ctx.prompt(cabinet, "Fit component", component.name .. " socket", function(player, prompt)
				if component.installed then return end
				if not component.found then
					ctx.notice("Recover the " .. string.lower(component.name) .. " in the research modules first.", player)
					return
				end
				component.installed = true
				installed += 1
				glow.Color = jade
				label.Text = string.upper(component.name) .. "  /  FITTED"
				prompt.Enabled = false
				refresh()
			end, 7)
		end
	end
	if not purged then
		local valve = world:disc("Coolant purge valve", -12, 0.88, -101, 2.3, 1.75, amber, Enum.Material.Metal)
		world:caption(valve, "OVERCLOCK PURGE", amber, 20)
		ctx.prompt(valve, "Purge coolant", "Overclock valve", function(player, prompt)
			if purged then return end
			if installed < 2 then
				ctx.notice("Fit both components to power the purge valve.", player)
				return
			end
			purged = true
			valve.Color = jade
			prompt.Enabled = false
			refresh()
		end, 8)
	end
	ctx.prompt(stabilizer, "Widen lock band", "Gain control", function(player)
		if installed < 2 or not purged or lockUntil then return end
		boostedUntil = os.clock() + 8
		ctx.notice("Gain boosted for 8 seconds. The dish operator has a wider lock band.", player)
	end, 8)
	ctx.prompt(base, "Sweep / lock", "Selene transmitter", function(player)
		if aligned then return end
		if installed < 2 or not purged then
			ctx.notice("Finish the repair checklist before aligning the transmitter.", player)
			return
		end
		local now = os.clock()
		if lockUntil and now <= lockUntil then return end
		lockUntil = nil
		if not sweepingSince then
			sweepingSince = now
			ctx.notice("Press again when the moving needle enters the green band.", player)
			return
		end
		local width = if boostedUntil and now <= boostedUntil then window * 1.9 else window
		if math.abs(sweep(now) - 0.5) > width / 2 then
			ctx.notice("Outside the green band. Watch the needle and try again.", player)
			return
		end
		local crew = if ctx.teamSize then ctx.teamSize() else 1
		local lockWindow = if crew >= 3 then 4 else 8
		lockUntil = now + lockWindow
		ctx.notice(string.format("Dish locked for %ds! Send at the transmission console.", lockWindow))
	end, 8)
	ctx.prompt(transmit, "Send signal", "Transmission console", function(player, prompt)
		if aligned then return end
		if not lockUntil or os.clock() > lockUntil then
			ctx.notice("Lock the dish first, then send while the lock is active.", player)
			return
		end
		aligned = true
		prompt.Enabled = false
		dish.CFrame = dishRest
		rim.CFrame = dish.CFrame * CFrame.new(-0.7, 0, 0)
		liveSignal.Color = jade
		liveSignal.PointLight.Color = jade
		status.TextColor3 = jade
		status.Text = "TX  /  LIVE"
		world:beam("Restored transmission", Vector3.new(3.15, 12.6, -102), Vector3.new(17, 42, -115), 0.55, jade, Enum.Material.Neon, false)
		refresh()
		ctx.complete("Selene is transmitting again. The elevator received its call.")
	end, 8)
	local nextSample = 0
	local connection = RunService.Heartbeat:Connect(function()
		if aligned or not sweepingSince then return end
		local now = os.clock()
		if now < nextSample then return end
		nextSample = now + 0.08
		local boosted = boostedUntil and now <= boostedUntil
		target.Size = Vector3.new(gaugeTravel * window * (if boosted then 1.9 else 1), 0.48, 0.12)
		if lockUntil and now <= lockUntil then
			status.Text = string.format("LOCKED / %ds", math.ceil(lockUntil - now))
		else
			lockUntil = nil
			local offset = sweep(now) - 0.5
			local width = if boosted then window * 1.9 else window
			status.Text = if math.abs(offset) <= width / 2 then "LOCK NOW" else "WAIT FOR BAND"
			needle.CFrame = dial.CFrame * CFrame.new(offset * gaugeTravel, 0, 0.3)
			dish.CFrame = dishRest * CFrame.Angles(0, math.rad(offset * 66), 0)
			rim.CFrame = dish.CFrame * CFrame.new(-0.7, 0, 0)
		end
	end)
	ctx.addCleanup(function() connection:Disconnect() end)
	refresh()
	return world:result(63)
end

return Moon
