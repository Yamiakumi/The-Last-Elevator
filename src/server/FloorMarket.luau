


local Scenery = require(script.Parent.FloorScenery)

local ink = Color3.fromRGB(42, 48, 49)
local slate = Color3.fromRGB(105, 128, 127)
local cream = Color3.fromRGB(241, 222, 178)
local coral = Color3.fromRGB(212, 90, 66)
local amber = Color3.fromRGB(248, 190, 96)
local jade = Color3.fromRGB(127, 242, 188)
local chrome = Color3.fromRGB(174, 188, 180)
local paper = Color3.fromRGB(252, 239, 205)
local mint = Color3.fromRGB(101, 177, 149)

local Market = {}

function Market.Build(ctx)
	local world = Scenery.new("001 • The Giant Supermarket", ctx)
	world:block("Market slab", 0, -1, -43, 106, 2, 112, cream, Enum.Material.Concrete)
	world:block("Retail ceiling", 0, 26, -43, 108, 1, 114, paper, Enum.Material.SmoothPlastic)
	world:block("Checkout back wall", 0, 13, 12.5, 106, 26, 1, cream, Enum.Material.Concrete)
	world:block("Checkout enamel band", 0, 16, 11.96, 105, 2, 0.07, coral, Enum.Material.SmoothPlastic, false)
	for row = 0, 7 do
		for column = 0, 7 do
			if (row + column) % 2 == 0 then
				world:block("Green terrazzo tile", -46.375 + column * 13.25, 0.016, 6 - row * 14, 13.16, 0.03, 13.88, Color3.fromRGB(181, 188, 157), Enum.Material.Marble, false)
			end
		end
	end
	world:block("Freezer wall", 0, 13, -99, 106, 26, 2, mint, Enum.Material.Concrete)
	world:block("Freezer tile apron", 0, 3.7, -97.9, 103, 7.4, 0.16, slate, Enum.Material.CeramicTiles, false)
	world:block("Market crown band", 0, 22.2, -97.8, 103, 2.2, 0.18, coral, Enum.Material.SmoothPlastic, false)
	for _, side in { -1, 1 } do
		world:block("Aisle wall", side * 53, 13, -43, 2, 26, 112, cream, Enum.Material.Concrete)
		world:block("Painted wall stripe", side * 51.94, 18.6, -43, 0.14, 2.1, 111, coral, nil, false)
		world:block("Wall kick plate", side * 51.91, 2.4, -43, 0.2, 4.8, 111, mint, Enum.Material.CeramicTiles, false)
		world:block("Checkout guide", side * 6.4, 0.09, -16, 0.34, 0.09, 20, coral, Enum.Material.SmoothPlastic, false)
		for _, z in { -17, -48, -79 } do
			world:block("Roof girder leg", side * 51.4, 12.5, z, 0.9, 24.9, 1.35, slate, Enum.Material.Metal, false)
		end
	end
	world:portal("001   PANTRY PLANET", 0, 0, -6, amber, ink)
	local mastheadCollision = world:block("Market masthead collision", 0, 20, -97.8, 53, 6, 0.6, ink)
	mastheadCollision.Transparency = 1
	mastheadCollision.CastShadow = false
	world:block("Grocery logo surround", 0, 18.9, -97.35, 55, 7.3, 0.9, coral, Enum.Material.SmoothPlastic, false)
	local board = world:block("Market masthead", 0, 19, -96.78, 51, 6, 0.6, paper, Enum.Material.SmoothPlastic, false)
	world:sign(board, "PANTRY PLANET  /  EVERYTHING IN GIANT SIZE", ink)
	for index, x in { -38, -20, 20, 38 } do
		world:block("Cooler panel", x, 7, -97.4, 13, 14, 1, Color3.fromRGB(57, 104, 105), Enum.Material.Glass)
		world:block("Cooler mullion", x, 7, -96.84, 0.34, 12.5, 0.15, chrome, Enum.Material.Metal, false)
		world:block("Cooler light", x, 13, -96.82, 11, 0.29, 0.16, jade, Enum.Material.Neon, false)
		local placard = world:block("Freezer aisle plaque", x, 14.68, -96.78, 12.6, 1.9, 0.24, cream, Enum.Material.SmoothPlastic, false)
		world:sign(placard, if index % 2 == 0 then "FROZEN GOODS" else "COLD DRINKS", ink)
	end
	for _, z in { -17, -48, -79 } do
		world:block("Roof girder", 0, 24.9, z, 105, 1.6, 1.7, slate, Enum.Material.Metal, false)
		local diffuser = world:block("Retail light diffuser", 0, 23.98, z, 42, 0.25, 0.64, paper, Enum.Material.Neon, false)
		world:light(diffuser, paper, 1.65, 36)
	end
	for _, x in { -41, 41 } do
		for _, z in { -26, -58 } do
			for _, y in { 0.6, 7, 13.4 } do
				world:block("Pantry shelf", x, y, z, 12, 1.1, 23, slate, Enum.Material.Metal)
				world:block("Shelf edge", x - math.sign(x) * 5.9, y + 0.05, z, 0.24, 0.32, 23, amber, Enum.Material.Metal, false)
			end
			for _, offset in { -10.8, 10.8 } do
				world:block("Shelf upright", x, 8, z + offset, 11, 16, 0.48, ink, Enum.Material.Metal)
			end
			for _, offset in { -6, 0, 6 } do
				world:prop("PantryTin", x, 13.95, z + offset)
			end
			local ticket = world:block("Oversize shelf ticket", x - math.sign(x) * 6.16, 6.65, z + 6, 0.12, 1.75, 4.8, paper, Enum.Material.SmoothPlastic, false)
			world:sign(ticket, if z > -30 then "2 / 99¢" else "FAMILY PACK", ink, if x < 0 then Enum.NormalId.Right else Enum.NormalId.Left)
			local placard = world:block("Shelf directory", x, 16.85, z + 10.7, 10.7, 2.45, 0.2, coral, Enum.Material.SmoothPlastic, false)
			world:sign(placard, if z > -30 then "01   PANTRY" else "02   FAMILY SIZE", paper)
		end
	end
	for i, package in {
		{ -41, 4, -27, "MOON\nOATS", coral }, { -40, 10.4, -55, "COMET\nCHIPS", amber },
		{ 41, 4, -27, "MEGA\nMINTS", Color3.fromRGB(76, 196, 164) }, { 42, 10.4, -60, "ORBIT\nFLAKES", Color3.fromRGB(142, 115, 221) },
		{ -18, 4.2, -45, "TITAN\nTONIC", Color3.fromRGB(93, 147, 216) }, { 17, 4.2, -84, "GUMDROP\nGALAXY", coral },
	} do
		local x, y, z, words, color = table.unpack(package)
		local carton = world:block("Giant " .. words:gsub("\n", " "), x, y, z, 7.6, 7, 5.5, color, nil, true, if i % 2 == 0 then -12 else 12)
		world:sign(carton, words, ink)
		world:sign(carton, words, ink, Enum.NormalId.Front)
		world:sign(carton, "PANTRY PLANET\nFAMILY SIZE", paper, Enum.NormalId.Right)
		world:at("Printed carton foot", carton.CFrame * CFrame.new(0, -2.8, 2.79), Vector3.new(7.45, 0.87, 0.09), paper, Enum.Material.SmoothPlastic, false)
		world:at("Folded package seam", carton.CFrame * CFrame.new(0, 3.54, 0), Vector3.new(7.6, 0.08, 0.33), paper, Enum.Material.SmoothPlastic, false)
		for bar = 0, 3 do
			world:at("Giant barcode", carton.CFrame * CFrame.new(2.08 + bar * 0.22, -2.8, 2.85), Vector3.new(0.08 + (bar % 2) * 0.035, 0.42, 0.04), ink, nil, false)
		end
	end
	for _, data in { { -17, -23, -18 }, { 19, -65, 16 } } do
		local x, z, yaw = table.unpack(data)
		local base = world:block("Oversized trolley basket", x, 3.5, z, 12, 1, 15, slate, Enum.Material.Metal, true, yaw)
		for _, offset in { -5.5, 5.5 } do
			local side = base.CFrame * CFrame.new(offset, 2.4, 0)
			local rail = world:at("Trolley side rail", side, Vector3.new(0.42, 4.1, 15), slate, Enum.Material.Metal)
			rail.Transparency = 1
			for horizontal = -1, 1 do
				world:at("Basket wire", side * CFrame.new(0, horizontal * 1.74, 0), Vector3.new(0.25, 0.23, 15), chrome, Enum.Material.Metal, false)
			end
			for vertical = -6, 6, 2 do
				world:at("Basket rib", side * CFrame.new(0, 0, vertical), Vector3.new(0.18, 3.55, 0.18), chrome, Enum.Material.Metal, false)
			end
			for _, wheel in { -5, 5 } do
				world:at("Trolley wheel", base.CFrame * CFrame.new(offset, -2, wheel), Vector3.new(2.7, 2.7, 2.7), ink, Enum.Material.Rubber, false, Enum.PartType.Ball)
			end
		end
		world:at("Trolley handle", base.CFrame * CFrame.new(0, 3.5, 8), Vector3.new(12, 0.65, 0.65), coral, Enum.Material.Metal)
	end
	for step = 1, 4 do
		local rise = step * 1.55
		local box = world:block("Biscuit carton stair", 27, rise / 2, -30 - step * 4.1, 10.5, rise, 4.3, Color3.fromRGB(181 + step * 10, 89 + step * 10, 61), nil)
		world:at("Carton top edge", box.CFrame * CFrame.new(0, rise / 2 - 0.1, 2.18), Vector3.new(10.52, 0.19, 0.04), paper, nil, false)
	end
	world:block("Stock shelf landing", 29, 5.7, -52, 13, 1, 8, slate, Enum.Material.Metal)
	world:block("Platform arrow", 27, 0.08, -31, 8, 0.12, 2, amber, Enum.Material.Neon, false)
	for _, z in { -69, -76 } do
		world:block("Hazard crossing", 0, 0.1, z, 70, 0.15, 0.4, coral, Enum.Material.Neon, false)
		for x = -30, 30, 6 do
			world:block("Sweep stripe", x, 0.1, z + 0.9, 2.8, 0.12, 1.2, amber, nil, false, 25)
		end
	end
	local crate = world:block("Misprinted crate", -35, 1.5, -87, 4.7, 3, 4.7, Color3.fromRGB(164, 130, 213), Enum.Material.WoodPlanks)
	world:sign(crate, "LIFT & CO.\nRETURN TO FLOOR 0", cream)
	world:secret(crate, "Misprinted label", "market_origin", "Manufacturer: Lift & Co. The address is Floor 0. The date has been scratched out.")

	return require(script.Parent.MarketMission).Build(world, ctx, { ink, amber, jade, coral, slate })
end

return Market

