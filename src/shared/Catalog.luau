-- Public catalog. Product identifiers live in ServerScriptService.PurchasesConfig.
local Catalog = {}

Catalog.Items = {
	{ id = "rookieGlow", kind = "trail", name = "Rookie's Glow", description = "A warm amber ribbon for explorers who complete three floors.", color = Color3.fromRGB(255, 203, 118), release = true, unlock = "Complete 3 floors" },
	{ id = "forgottenStar", kind = "trail", name = "Forgotten Star", description = "Soft violet stardust brought back from a hidden destination.", color = Color3.fromRGB(195, 166, 255), release = true, unlock = "Discover a journey ending" },
	{ id = "sparkRunner", kind = "trail", name = "Spark Runner", description = "Electric sparks follow each stride.", color = Color3.fromRGB(121, 230, 255), release = true, targetRobux = 79 },
	{ id = "pixelGlitch", kind = "trail", name = "Pixel Glitch", description = "Digital fragments break away in motion.", color = Color3.fromRGB(255, 113, 196), release = true, targetRobux = 149 },
	{ id = "starlight", kind = "trail", name = "Starlight", description = "Golden constellations trace your path.", color = Color3.fromRGB(255, 234, 158), release = true, targetRobux = 249 },
	{ id = "blackHole", kind = "trail", name = "Black Hole", description = "Dark cosmic particles spiral in your wake.", color = Color3.fromRGB(155, 101, 255), release = false, targetRobux = 449 },
	{ id = "quantumRift", kind = "trail", name = "Quantum Rift", description = "A moving trail of dimensional portals.", color = Color3.fromRGB(90, 255, 223), release = false, targetRobux = 599 },

	{ id = "paperLantern", kind = "companion", name = "Paper Lantern", description = "A handmade lantern with a gentle floating light.", color = Color3.fromRGB(255, 187, 111), release = true, unlock = "Complete 5 journeys" },
	{ id = "clockwork", kind = "companion", name = "Little Clockwork", description = "A wind-up friend with a surprisingly lively gait.", color = Color3.fromRGB(226, 187, 116), release = true, unlock = "Solve a hidden puzzle" },
	{ id = "nib", kind = "companion", name = "Nib", description = "A tiny slime that bounces along behind you.", color = Color3.fromRGB(109, 245, 164), release = true, targetRobux = 249 },
	{ id = "orbit", kind = "companion", name = "Orbit", description = "A hovering robot with a rotating instrument ring.", color = Color3.fromRGB(113, 217, 255), release = true, targetRobux = 399 },
	{ id = "mothlight", kind = "companion", name = "Mothlight", description = "A luminous magical moth.", color = Color3.fromRGB(255, 211, 154), release = false, targetRobux = 499 },
	{ id = "nebula", kind = "companion", name = "Nebula", description = "A curious alien with a body full of stars.", color = Color3.fromRGB(188, 140, 255), release = false, targetRobux = 699 },
	{ id = "aurelius", kind = "companion", name = "Aurelius", description = "A celestial dragon with luminous wings and a flowing tail.", color = Color3.fromRGB(255, 199, 104), release = false, targetRobux = 999 },

	{ id = "rusted", kind = "theme", name = "Rusted Elevator", description = "A weathered industrial cabin with warm task lamps.", color = Color3.fromRGB(193, 129, 83), release = true, tokenPrice = 300 },
	{ id = "retroMotel", kind = "theme", name = "Retro Motel", description = "A vintage cabin with walnut trim and soft, warm lighting.", color = Color3.fromRGB(244, 151, 122), release = true, targetRobux = 299 },
	{ id = "neonCircuit", kind = "theme", name = "Neon Circuit", description = "A cyberpunk cabin traced in electric light.", color = Color3.fromRGB(111, 252, 242), release = false, targetRobux = 499 },
	{ id = "deepSea", kind = "theme", name = "Deep Sea", description = "A submerged cabin with deep blue lighting.", color = Color3.fromRGB(101, 173, 252), release = false, targetRobux = 799 },
	{ id = "celestialPalace", kind = "theme", name = "Celestial Palace", description = "A luminous palace cabin with gilded celestial architecture.", color = Color3.fromRGB(255, 220, 134), release = false, targetRobux = 1299 },

	{ id = "archivistTitle", kind = "title", name = "Archivist", description = "A title awarded for completing the five-floor collection.", color = Color3.fromRGB(196, 180, 255), release = true, unlock = "Discover all 5 floors" },
	{ id = "vipTitle", kind = "title", name = "VIP Explorer Title", description = "A gold title for VIP Explorers.", color = Color3.fromRGB(255, 212, 115), release = true, unlock = "VIP Explorer pass" },
	{ id = "vipExplorer", kind = "pass", name = "VIP Explorer", description = "Gold nameplate, exclusive journal design, four visual emotes, a title, and a social lounge.", color = Color3.fromRGB(255, 212, 115), release = false, targetRobux = 699 },
	{ id = "masterCurator", kind = "pass", name = "Master Curator", description = "An ornate journal, souvenir displays, lighting presets, an emote, and cabin decorations.", color = Color3.fromRGB(200, 154, 255), release = false, targetRobux = 1299 },

	{ id = "starterGlow", kind = "bundle", name = "Starter Glow", description = "Spark Runner and Nib in one permanent collection.", color = Color3.fromRGB(109, 230, 191), release = true, targetRobux = 269, contents = { "sparkRunner", "nib" } },
	{ id = "cosmicDuo", kind = "bundle", name = "Cosmic Duo", description = "Starlight and Orbit in one permanent collection.", color = Color3.fromRGB(175, 172, 255), release = true, targetRobux = 549, contents = { "starlight", "orbit" } },
	{ id = "royalCollection", kind = "bundle", name = "Royal Collection", description = "Black Hole, Aurelius, and Celestial Palace in one permanent collection.", color = Color3.fromRGB(255, 203, 115), release = false, targetRobux = 2299, contents = { "blackHole", "aurelius", "celestialPalace" } },
}

Catalog.ById = {}
for _, item in Catalog.Items do
	Catalog.ById[item.id] = item
end

return Catalog
