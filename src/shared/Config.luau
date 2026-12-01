local Config = {
	Capacity = 8,
	FloorCount = 4,
	LobbySeconds = 16,
	TravelSeconds = 4,
	ReturnSeconds = 9,
	VoteSeconds = 18,
	ResultsSeconds = 21,
	AnalyticsEnabled = false,
	Studio = {
		ReferenceFloor = "", -- Set to "market" for the isolated cargo trial; ignored outside Studio.
		-- Use a short sequence or force a branch during a local Studio test.
		ForceFloors = {},
		ForceEnding = "",
		FastTransitions = false,
	},
}

Config.Floors = {
	market = { number = "001", name = "The Giant Supermarket", category = "transport", difficulty = 1, seconds = 165, objective = "Carry three cells to POWER. Watch CROSS / SWEEP; use the brake or open the safe aisle." },
	diner = { number = "002", name = "Zero-G Diner", category = "delivery", difficulty = 2, seconds = 115, objective = "Catch floating ingredients and take them to the matching kitchen stations." },
	castle = { number = "003", name = "The Floating Castle", category = "puzzle", difficulty = 2, seconds = 120, objective = "Read the gate inscription and activate the three mechanisms in order." },
	arcade = { number = "004", name = "The Glitched Arcade", category = "survival", difficulty = 3, seconds = 115, objective = "Find the diamond panels. Get into position before starting the sync timer." },
	moon = { number = "005", name = "The Moon Station", category = "repair", difficulty = 2, seconds = 120, objective = "Restore power to the research transmitter and send a signal." },
}

Config.FloorOrder = { "market", "diner", "castle", "arcade", "moon" }

Config.Endings = {
	garden = { number = "∞", name = "The Forgotten Garden", seconds = 45, objective = "Follow the garden path and awaken the heart of the grove." },
	vault = { number = "∞", name = "The Collector’s Vault", seconds = 65, objective = "Explore the archive and sign the collector’s ledger." },
	broken = { number = "×", name = "The Broken Floor", seconds = 75, objective = "Repair the elevator’s damaged engine before the signal fails." },
}

Config.Votes = {
	{
		title = "A signal beneath the floor",
		objective = "The elevator detects a stranded maintenance creature and an untested maintenance route.",
		choices = {
			{ id = "rescue", theme = "compassion", label = "Rescue the creature", description = "The creature will stabilize hazards and help with the next crossing." },
			{ id = "shortcut", theme = "risk", label = "Take the service route", description = "Open a shortcut and give up the creature’s help." },
		},
	},
	{
		title = "An impossible reflection",
		objective = "An artifact appears in the mirror beside a damaged archive scanner.",
		choices = {
			{ id = "artifact", theme = "discovery", label = "Recover the artifact", description = "Unlock a hidden archive interaction on a later floor." },
			{ id = "scan", theme = "compassion", label = "Stabilize the scanner", description = "Mark later points of interest with an elevator signal." },
		},
	},
	{
		title = "The failing regulator",
		objective = "The elevator can divert power to its repair system or push the core past its limits.",
		choices = {
			{ id = "repair", theme = "compassion", label = "Repair the regulator", description = "Restore equipment on the final floor and give the engine a safer power supply." },
			{ id = "overclock", theme = "risk", label = "Overclock the core", description = "Speed up the elevator and shorten the next floor’s mission timer." },
		},
	},
}

return Config
