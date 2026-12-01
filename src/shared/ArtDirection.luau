local C = Color3.fromRGB

local Art = {
	Palette = {
		midnight = C(16, 22, 38),
		raised = C(25, 36, 58),
		brass = C(207, 173, 114),
		ivory = C(246, 233, 207),
		oxblood = C(82, 40, 51),
		patina = C(85, 169, 158),
		muted = C(173, 184, 199),
	},
	Memory = {
		neutral = C(230, 188, 125),
		compassion = C(119, 201, 239),
		discovery = C(199, 162, 235),
		risk = C(255, 147, 124),
	},
}

-- Each scheme controls local ambient fill, sky time, and a restrained finishing grade.
local function scene(time, ambient, outdoors, intensity, exposure, tint, saturation, bloom)
	return {
		clock = time,
		lighting = {
			Ambient = ambient,
			OutdoorAmbient = outdoors,
			Brightness = intensity,
			ExposureCompensation = exposure,
		},
		grade = { TintColor = tint, Contrast = 0.035, Saturation = saturation },
		bloom = bloom,
	}
end

Art.Scenes = {
	terminal = scene(20.2, C(153, 148, 166), C(146, 151, 174), 2.15, 0.32, C(255, 249, 241), -0.02, 0.10),
	market = scene(13.8, C(146, 137, 125), C(181, 175, 155), 2.25, 0.12, C(255, 249, 235), 0.04, 0.08),
	diner = scene(19.1, C(146, 137, 142), C(142, 166, 183), 2.35, 0.16, C(255, 250, 245), 0.06, 0.14),
	castle = scene(15.2, C(140, 146, 172), C(167, 194, 213), 2.35, 0.13, C(244, 250, 255), 0.02, 0.07),
	arcade = scene(20.7, C(132, 116, 148), C(137, 131, 163), 1.9, 0.11, C(253, 245, 255), 0.06, 0.13),
	moon = scene(19.5, C(138, 145, 158), C(158, 177, 191), 2.2, 0.14, C(243, 250, 255), -0.08, 0.08),
	garden = scene(7.8, C(154, 154, 154), C(168, 193, 180), 2.3, 0.17, C(251, 255, 244), 0.06, 0.12),
	vault = scene(20.4, C(144, 124, 147), C(153, 139, 166), 2.15, 0.16, C(255, 245, 248), 0.02, 0.15),
	broken = scene(20.7, C(135, 123, 136), C(145, 140, 152), 2.05, 0.12, C(255, 241, 235), -0.02, 0.15),
}

return Art
