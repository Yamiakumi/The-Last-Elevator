-- Enable Studio data only against a separate, private published test experience.
return {
	StoreName = "LastElevatorProfiles_v1",
	StudioData = false,

	-- All prompt gates ship off. Fill the maps with real IDs from Creator Hub.
	Enabled = false,
	EnableBundles = false,
	PassIds = {},
	BundleIds = {},

	-- Add retired product IDs here if a bundle is ever replaced or removed.
	-- Keep its original list of item IDs so outstanding receipts can settle.
	RetiredBundleContents = {},

	-- Ephemeral ownership preview for the owner or explicitly listed Studio testers.
	StudioTestOwnership = true,
	StudioTestUserIds = {},
}
