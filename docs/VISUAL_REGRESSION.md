# Visual overhaul change log and Studio checklist

## What changed

- **Terminal and lift.** The stepped Meridian Gate, opal lighting, brass door inlays, mirrored floor registers, and animated Memory Core create one recognizable elevator. The Boutique, Showrooms, and VIP lounge have dedicated landmarks and coordinated material sets.
- **Worlds.** Zero-G Diner and the Collector’s Vault established the first destination references. The remaining maps received new landmarks, surface treatments, and local lighting. Wayfinding and interactive scenery share a smaller instrument and sign treatment. Decorative scenery uses reduced shadow and collision cost.
- **Interface.** The mission HUD separates objective and time, while navigation collapses during play. Voting uses a small dock. Journey Record surfaces the ending, tokens, and replay above expandable details. The Journal, Boutique, showroom controls, and cosmetic previews share the archive design language.
- **Build.** The same Rojo project contains the visual changes. The original place and the verified pre-overhaul backup are separate from the updated build. No external models, textures, sound files, or scripts were imported.

## Automated checks

The source is compiled with the Luau compiler and the place is built with Rojo. The build check confirms each script’s class, location, and exact source. The mocked regression tests cover the journey lifecycle, per-player destination and recall routing, all five missions and three endings, memory consequences, secret rewards, persistence and checkout guards. Additional presentation checks exercise the Terminal door endpoints and core palette, and the client layout and navigation where supported by the mocks. See the [base acceptance matrix](TESTING.md) for the original gameplay cases.

These tests do not render Roblox’s lighting or simulate the real camera, collisions, input devices, and live services. Use the steps below for those checks.

## Open the visual build

1. In Roblox Studio, use **File → Open from File** and choose **The Last Elevator - Visual Overhaul.rbxlx**.
2. Open **Output** from the Window menu. Press **F5** to Play as a client. The environment is assembled at runtime.
3. Run one normal four-floor journey before enabling test overrides. To quickly revisit a particular world in Studio, edit **ReplicatedStorage → Shared → Config → Studio**. Set `FastTransitions = true` and choose `ForceFloors`, such as `{ "diner", "market", "castle", "arcade" }` or `{ "moon", "diner", "castle", "arcade" }`. Set `ForceEnding` to `"garden"`, `"vault"`, or `"broken"` for repeatable final-destination checks. Clear the overrides for normal pacing.

## Visual acceptance

| Check | What to look for |
| --- | --- |
| **Terminal first view** | Stand at spawn and face the lift. The doorway, circular dial, and three-ray mark should read before the social bays. The path stays clear and the Boutique, Showrooms, and VIP entrances are recognizable in peripheral vision. |
| **Lift and memory** | Verify that leaf details stay attached as both doors close and reopen. Watch the interior core before voting and after each memory theme. Check that light, physical movement, and the text indicator agree. Look for clipping on the inner panels and doors. |
| **Diner reference** | From arrival, see the booths and observation window without a menu obscuring them. Verify all three ingredients and stations can still be reached and distinguished by name and shape. Check partitions, low gravity, and the service hatch route. |
| **Vault reference** | Walk through the entrance and around the displays to the ledger. Check the shelf puzzle and discovery before signing. The centerpiece should be apparent on arrival and ledger, shelves, and reward should still resolve in order. |
| **Other worlds** | Identify the giant supermarket cartons and trolley, Castle skyline and bridge edges, Arcade cabinet banks and diamond panels, Moon dish and route, Garden heartseed, and Broken Floor flywheel without opening the HUD. Walk each route and verify that newly dressed scenery never occludes a required prompt. |
| **Scene isolation** | Run **Server & Clients** with two players. Keep one client in the lobby while the other starts a mission. Check that their environments keep different lighting, and that pressing Return or automatic recall restores Terminal lighting. |
| **HUD and menus** | Compare a full desktop view, a narrow phone, and a tablet in the Studio device emulator. Read floor, objective, progress and timer from the spawn camera. Keep Roblox’s own controls clear. The ending should read **Final destination**. Open and close Journal, Boutique, Showrooms and Settings on all sizes. |
| **Voting and replay** | Vote with keyboard, touch, and controller. Check focus, countdown, choice highlight, and outcome feedback. Confirm the ending, tokens, and replay are visible before route and choice details. Expand each detail section on a short screen. |
| **Collection presentation** | Preview one companion, trail, and cabin. Test earned inventory equip and unequip. Invite a guest into a showroom, show a souvenir, then return to the Terminal. Check a VIP preview in an eligible local test profile. |
| **Effects and performance** | Compare graphics quality 1, 4, and 8, then enable Reduce cosmetic effects and Reduce visual motion. Mission objects and routes stay readable with optional effects off. Play two journeys on a physical lower-end phone and check frame time, memory, and instances between transitions. |

Use **Shift+F5** to stop each local playtest. Audio remains a documented production item. The local test and built-in cosmetic preview flow leave real purchase prompts disabled.
