# The Last Elevator launch audit

Baseline is the local Terminal Polish place. Scores are engineering and design judgments. No aggregate score.

| Category | Score | Basis |
|---|---:|---|
| Core gameplay | 63 | Prior live boarding, first destination, timeout, recall and vote worked. Successful objectives and endings rely on mocks. |
| Fun and replayability | 48 | Decisions create variance, but the opening is a countdown and the first payoff comes after a floor. No retention evidence. |
| Code quality | 72 | Separate world, profile, purchase and client modules. Main owns too many responsibilities. |
| Functional completeness | 61 | A playable loop exists. Audio, telemetry activation and deployment acceptance remain open. |
| UI and UX | 65 | Live Journal and Boutique open, shortcuts leave the central view clear. Some labels and secondary text are hard to read. |
| Visual polish | 59 | Live Terminal framing and floor identities read, but broad dark surfaces and hard light edges still look unfinished. |
| Multiplayer reliability | 53 | Mocked late join and disconnect handling. Live concurrent clients remain unverified. |
| Security | 67 | Source validates actions, phase, proximity and reward context. Live movement trust and service failures remain open. |
| Performance | 55 | Geometry and cleanup checked in mocks. No eight-player or low-end frame-time measurements. |
| Monetization fairness | 84 | Cosmetic-only design and purchase gates off. No live checkout or entitlement evidence. |

## Ten worst problems

| Rank / severity | System and status | Evidence and impact | Fix and verification |
|---|---|---|---|
| 1 / P1 | Profiles and ProfileStore · implemented but untested live | Studio uses temporary records. Persistence loss would invalidate long-term rewards. | Test earning, leaving, cross-server rejoin and a failure in a separate private experience. |
| 2 / P1 | Main and Floors · multiplayer untested live | Mock lifecycle passed. Simultaneous interactions and eight-client replication lack evidence. | Run two and eight clients through success, disconnect, reset, late join and cleanup. |
| 3 / P1 | Main.board · source-confirmed defect | An empty queue clears the deadline on the server without broadcasting it. Clients can keep an expired countdown after sitting out. | Publish the zero deadline once. Add a regression assertion and check the WAIT display. |
| 4 / P1 | Config and Terminal HUD · design weakness | 24 seconds of lobby plus 4 seconds of transit, with limited immediate agency. Late arrivals may wait through a whole run. | Shorten fresh departures, state the route plainly, and test uncoached arrivals. Later add a meaningful waiting activity. |
| 5 / P2 | World and ArtDirection · live visual weakness | Baseline spawn shows dark foreground and uneven visibility as lighting settles. Some storefront details disappear. | Improve floor material separation and readable storefront signage, then compare the live spawn view. |
| 6 / P2 | Main and Journal · consequence readability | The live vote registered and Castle loaded in the previous session. The link between decision and world change is easy to miss. | Put the consequence in the arrival copy and validate that players can describe it. |
| 7 / P1 | Client UI · device acceptance missing | Desktop menu and Journal were observed, and layouts pass mocks. Touch, controller focus and TV readability remain untested. | Run real device tests of prompts, vote, Journal and replay. |
| 8 / P2 | FloorScenery and World · performance unmeasured | Active maps create many parts. Mocks show cleanup, with no GPU or memory measurements. | Profile two complete journeys on a low-end phone and check memory between floors. |
| 9 / P2 | Audio and accessibility · incomplete | An audio group and settings exist. No authored ambience or mechanical cues in the project. | Add licensed or original cues with visual equivalents, then test muted. |
| 10 / P1 if selling | Purchases and PurchasesConfig · disabled | Empty offer IDs and disabled checkout. Mock receipts passed previously. Real price, cancellations and fulfillment cannot be verified locally. | Keep checkout off until a private real-service acceptance run. |

## Inspection and limitations

Rojo maps shared configuration and catalog into ReplicatedStorage, gameplay, worlds and profiles into ServerScriptService, and the HUD, cosmetic presentation and atmosphere into StarterPlayerScripts. Main creates the State, Profile, Notice and Action events at runtime. The project generates its environments and UI from source, so StarterGui and ServerStorage do not contain separate authored gameplay trees. Source and packaged place are accessible. Published experience configuration, production data and sales are outside this local audit.

Verified working in Studio across the baseline and prior Visual Overhaul run were lobby spawn, boarding, the first floor arrival, timeout, recall, vote selection, next-floor arrival, Journal and opening the Boutique. World, floor, interface, journey and profile mocks exercise objective branches, resets, rewards, save failures and purchase idempotency. Console controls, real asset-loading failures, live service delays, simultaneous clients and full-length successful journeys need separate acceptance. No critical data-loss or security failure was confirmed.

The loop asks players to wait, solve a task, return and vote. Its best feature arrives late. Route variance and ending collection give replay a reason, but only a real tester cohort can show whether that reason holds. High-priority technical work is validation against actual Roblox services and clients, followed by splitting Main only where further feature work makes its coordination harder to test.

**Launch decision · ALPHA READY — Limited testing only.** Fix departure state and opening readability first. Then verify saves, concurrent clients and devices. Tune the first vote payoff and add sound after reliability. Expand content and checkout after testing shows players choose to replay.
