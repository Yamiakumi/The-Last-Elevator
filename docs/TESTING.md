# Roblox Studio acceptance checklist

## Verified in the development environment

- Rojo 7.7.1 built the place, Luau 0.746 compiled the source files, and `python tests/verify_place.py` verified their exact source and Roblox script types inside the place file.
- The standalone rules test passed floor selection, duplicate avoidance, voting ties and abstentions, and all three ending branches.
- The journey smoke test exercised the production round controller with mock services, including invalid interactions, late joins, disconnections, timeouts, memory flags, rewards, and replay.
- The floor smoke test exercised all five missions and three endings through their production interaction callbacks, including secrets, timer resets, alternate branches, and cleanup. The profile smoke test covered reward deduplication, equipment and settings persistence, a token purchase, bundle overlap checks, receipt retries, and save-lease loss with mock services.

The executable Luau tests ran in a local Luau Web runtime. To rerun with the [standalone Luau CLI](https://github.com/luau-lang/luau/releases), from this project run `luau tests/JourneyRules.spec.luau`. For each smoke script, run `tests/Test-Journey.ps1`, `tests/Test-Floors.ps1`, and `tests/Test-Profiles.ps1` from PowerShell with `-Luau` followed by the path to your Luau CLI executable.

The steps below are open acceptance tests. The command-line compiler cannot check game physics, how Roblox renders the world, service responses, or actual purchase behavior. The [visual regression checklist](VISUAL_REGRESSION.md) covers the redesigned Terminal, world presentation, and interface.

## First run and input

- [ ] Open the supplied place in Studio and use **Play**. Spawn in the Terminal with an unobstructed view of the elevator and a legible departure timer. Automatic boarding should take an eligible first player to the floor about 28 seconds after arrival in a fresh server.
- [ ] Confirm both door leaves animate, the display shows the next floor number, and the HUD switches from boarding to a mission objective, deadline, and progress.
- [ ] Pause boarding, check that you remain in the lobby, then use the boarding button or the physical call panel. A fresh countdown should start when the first eligible explorer queues.
- [ ] In the device emulator, use a narrow phone and a tablet in supported orientations. Check shop scrolling, vote taps, journey HUD, prompts, and menus. With a controller, navigate menus, select a vote, close panels, and trigger a floor prompt.
- [ ] Adjust **Reduce cosmetic effects**, **Reduce visual motion**, and the audio setting. Observe less cosmetic activity and no intense flashing in the Arcade.

## Floors, consequences, and endings

Set `Studio.FastTransitions = true` to shorten the lobby and votes. Set `Studio.ForceFloors` to a list such as `{ "market", "diner", "castle", "arcade" }` or `{ "moon", "arcade", "castle", "diner" }`. Use normal timers to measure a release candidate.

- [ ] Supermarket. Recover and install all three cells. Cross the giant packaging, find the origin clue, and recover safely after a fall or cart encounter.
- [ ] Diner. Confirm gravity feels different, collect each floating ingredient, deliver to the matching station, and discover the terminal transmission.
- [ ] Castle. Use the inscription to solve the mechanism order. Try a wrong step, verify reset feedback, find the secret room, and check recovery after missing a jump.
- [ ] Arcade. Find the three switches. Let a timed interaction expire, retry it, observe the static hazards, and discover the Archivist message.
- [ ] Moon. Check low-gravity controls, repair the station, restore the transmitter, and find the hidden recording. Compare the standard component route with the route after voting to repair the regulator.
- [ ] Vote after floors 1, 2, and 3. Check a changed vote, an abstention, a tie, and solo voting. A tie prefers the current memory theme when represented among the tied options, then listed order. With no votes, the first choice wins.
- [ ] Try **Rescue → Stabilize → Repair** for the Garden. Confirm the creature affects a later hazard or crossing and appears at the Garden. Resolve the garden heart.
- [ ] Try **Service route → Recover artifact → Repair** for the Vault. Sign the collector’s ledger and test the optional shelf interaction before finishing. With Arcade or Moon after the artifact vote, try the additional archive interaction.
- [ ] Try **Service route → Stabilize → Overclock** for the Broken Floor. Compare the final mission timer, then repair the engine. Repeat and time out to confirm the ending is not added to the Journal on failure.
- [ ] Press Return after a floor succeeds. On another floor, let the timer expire and allow automatic recall. Confirm the next mission starts in both cases.
- [ ] Confirm four floor outcomes, three decisions, the destination and success state, and earned tokens in the report. Replay through the next departure.

## Multiplayer and load

- [ ] Use **Test → Server & Clients** with two clients first, then with a larger group up to the configured capacity. Confirm each client gets the same mission, shared progress, and synchronized countdowns.
- [ ] Join a server mid-mission. The late player stays at the terminal, cannot activate mission controls, and can board the next departure. Leave during a vote and while carrying an objective item. The remaining team can proceed or time out and return.
- [ ] Walk away from the keyboard, reset a character, and leave all clients during separate rounds. Check that an inactive player cannot block the timer, respawns are routed to the appropriate place, and the server returns to an empty lobby.
- [ ] Run several complete journeys and inspect the server’s Explorer and memory. **Workspace → The Last Elevator → Active Destination** should be emptied between destinations. Check for rising instance count, avoidable frame spikes and accumulating effects. Profile on a real lower-end phone.
- [ ] Invite a second player from your showroom, accept their invitation, then change the displayed souvenir. Test an expired invitation, host departure, and re-entry. Equipped themes should affect the personal cabin.

## Progression and commerce

- [ ] Confirm first discoveries and mission successes award the expected tokens once, Journal entries hide unknown content, achievements unlock at the right thresholds, and equip toggles replace or clear the item in a category. Check that an explorer who stays idle at the entry gets the first-visit discovery without receiving team mission or journey credit.
- [ ] Run the private DataStore test from the README. Rejoin after a normal exit and after a server restart. Compare balance, journal, equipment, and showroom settings. Test two sessions for a single account and temporarily disable API access to exercise the failure state.
- [ ] Enable ephemeral Studio ownership and test the three premium trails, Nib, Orbit, Retro Motel, and the VIP features. Test previews without ownership. Switch effects off on one client while another keeps them visible.
- [ ] Confirm the shipped build has no purchase prompt and refuses purchase actions. Attempt unowned equips, invalid item and vote IDs, stale prompts, out-of-range interactions, and repeated reward attempts. A locally forged request must never grant ownership or currency.
- [ ] After the owner approves a controlled platform test, verify an actual pass purchase, a canceled prompt, rejoining with ownership, and the localized price displayed beside the button. Real purchases are blocked during Studio Play.
- [ ] For every candidate bundle, verify both zero-ownership and overlap cases. Deliver the same receipt twice, retry after a simulated save failure, and rejoin while a receipt is pending. Acknowledge only after every entitlement is stored. Compare the actual regional bundle price against the sum of its items before promoting it.

For reference, see [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes), [client-server security](https://create.roblox.com/docs/scripting/security/client-server-boundary), and [player data and purchases](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).
