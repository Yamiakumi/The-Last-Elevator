# Release and business preparation

Roblox Creator Hub and Roblox Support checked November 10, 2026. Confirm account eligibility and dashboard settings when you decide to publish.

## Release eligibility and commerce

- For releases to ages 16+ and Trusted Friends, Creator Hub lists an account in good standing and at least two days old, an age check, and the age-restricted content question. The answer determines the additional questionnaire requirements and supported audience.
- For all ages including Roblox Kids and Select, Roblox also lists age verification by the method appropriate to your age, two-factor authentication, the full Maturity & Compliance Questionnaire with an eligible rating, and evaluation. The account needs two consecutive months of Roblox Plus or Premium or the refundable-fee path described by Roblox. Keep a private playtest while evaluating eligibility. [Release requirements](https://create.roblox.com/docs/production/publishing/publish-games-and-places#release-requirements)
- Roblox requires a published, accessible experience before you create passes. Passes are a one-time purchase. Developer Products can be bought more than once, so bundles in this project use a server-side overlap check and store permanent entitlements only when the receipt is durable. Configure actual prices in the Creator Dashboard. [Passes](https://create.roblox.com/docs/production/monetization/passes), [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products), [regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)
- Creator Rewards covers Daily Engagement and Audience Expansion. Daily Engagement currently describes a 5 Robux reward when an eligible Active Spender plays for at least ten minutes in one of their first three experiences that day. Audience Expansion has separate attribution, engagement, audience size, and eligibility conditions. Track eligibility and actual rewards in Creator Dashboard. [Creator Rewards](https://create.roblox.com/docs/creator-rewards)
- DevEx lists a minimum age of 13, a verified email, at least 30,000 eligible Earned Robux, and an account in good standing. Cash-out requires a valid DevEx portal account, payment details, and the required W-9 for US taxpayers or W-8 for non-US taxpayers. The official terms govern whether earnings qualify, payout availability, tax reporting and withholding. [DevEx overview](https://en.help.roblox.com/hc/en-us/articles/203314100-Developer-Exchange-DevEx-Overview-How-to-Submit-Requirements), [DevEx terms](https://en.help.roblox.com/hc/en-us/articles/115005718246-Developer-Exchange-Terms-of-Use)

## Measure the playtest

Set `AnalyticsEnabled = true` in Shared Config for a published test build to collect the included custom events. Studio uses the acceptance checklist. Start with new players on each input type, then compare cohorts by source, device and build.

| Question | Measure |
| --- | --- |
| Do new players return? | Creator Analytics D1 and D7 retention for new-user cohorts. Compare the share that returns with repeat play days and traffic source. |
| Can people start playing promptly? | Time the first spawn-to-floor transition in observed tests. In a live test, compare `JourneyBoarded` with stage-1 `FloorOpened` and early bounce in Acquisition. |
| Do people complete the first mission? | Successful stage-1 `FloorResolved` divided by stage-1 `FloorOpened`. Break down by floor and solo/group in observed tests. |
| Do people finish the full journey? | `JourneyResolved` divided by `JourneyBoarded`, with successful endings tracked separately. Read average session time in Engagement. |
| Do people find and use the shop? | Unique players with `BoutiqueOpened` divided by active users. Compare unique `CosmeticPreview` by item and device. |
| Do buyers convert? | After purchases are approved, use Roblox monetization data for unique payers divided by eligible users over the same window. Break out passes and bundles and distinguish buyer counts from purchase count. |
| How much does each buyer spend? | Divide realized platform revenue by unique paying users for the same window. Treat the result as observed test data and track the denominator. |

Use [Creator Analytics](https://create.roblox.com/docs/production/analytics), [event reporting](https://create.roblox.com/docs/production/analytics/event-types), and [Home recommendation signals](https://create.roblox.com/docs/discovery). Roblox describes early bounce, repeat play, play time, qualified plays and intentional co-play as recommendation signals.

## Milestones before advertising

1. Complete the solo and multiplayer acceptance matrix, including real-device input and performance. Resolve every progression blocker and save error found in the test.
2. Invite several small cohorts of first-time testers. Observe a full journey on PC and touch, compare first-floor and journey completion across builds, and review D1 and D7 return behavior as cohorts mature. Set a baseline from the measured sessions before selecting a success threshold.
3. Test accurate thumbnails and short clips of actual floors. Use opt-in invitations, Roblox community playtests, and attributable Share Links. Check that the thumbnail, elevator timing, and game shown in the clips match what people experience.
4. Only after an approved spending decision, run a capped Sponsored campaign in Roblox Ads Manager with a defined objective, stop condition, and separate acquisition cohort. Ads Manager supports audience and objective selection, reporting, and billing. Roblox lists age 13+ and a verified email for Ads Manager access. [Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager)

## Known limitations and roadmap

- **Before release.** Playtest the generated world in Roblox Studio and on mobile and gamepad. Tune route legibility, jump distances, timers, UI and camera. Verify real persistence and Marketplace behavior in a private experience. Set the actual place capacity and complete the maturity review. Commission or create original music and sound cues and route them through the existing ElevatorAudio group.
- **Catalog production.** Finish the Black Hole and Quantum Rift trails, Mothlight, Nebula, flagship Aurelius animations, and the Neon Circuit, Deep Sea and Celestial Palace interiors. Finish and test the full Master Curator package, deeper showroom decorations, and the Royal Collection. Current showroom visits stay in the same server. Some gated options are groundwork for the pass.
- **Content expansion.** Grow to 8–12 floors with additional narrative consequences, new mystery encounters, and more varied endings. Expand souvenir collections and showroom display surfaces. Evaluate optional daily challenges once the normal journey is tuned.
- **Technical scope.** The generated place uses original native geometry and simple procedural effects. Its economy and ending achievements are internal to the Journal. The movement model uses normal Roblox character replication with server checks for mission context and interaction distance. Test adversarial movement, crowded rooms, memory, and frame rates before public release.
