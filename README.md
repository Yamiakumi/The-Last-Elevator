# THE LAST ELEVATOR

*Every Floor Is a New World. Every Choice Changes Your Journey.*

Board a strange elevator, visit four of five possible floors, and decide what the elevator remembers. Play alone or as a group of up to eight. Mission failures change the journey report and the team continues.

## Open the game on Windows

1. Extract the project ZIP if you downloaded it. Install and sign in to [Roblox Studio](https://create.roblox.com/docs/studio/setup).
2. In Studio, select **File → Open from File** and open **Last-Elevator-Relay-Recovery.rbxlx**.
3. Select **Play** on the Test tab to start a solo session with a character. The lobby and environments generate when the server starts, so Edit mode initially shows the project hierarchy and an empty viewport.
4. Wait for automatic boarding or use the call panel. The normal departure and transit timers total 20 seconds. Use Roblox’s normal movement controls and the on-screen prompts. Press **J** or gamepad **Y** to open the menu.
5. Open **Output** from Studio’s View tab. In a multiplayer test, check both the server and each client for errors.

The file is a Rojo-generated Roblox XML place. The included scripts have passed the Luau compiler. The [Visual Design Bible](docs/VISUAL_DESIGN_BIBLE.md) defines the locked Midnight Art Deco × Impossible Worlds identity. Use the [visual regression checklist](docs/VISUAL_REGRESSION.md) and [base acceptance checklist](docs/TESTING.md) for Studio and device verification.

## What’s in the build

- A terminal with animated elevator doors, countdown boards, a memory core, an Archive Boutique counter, and showroom and VIP lounge entrances.
- Five original missions. Recover supermarket power cells, deliver floating diner ingredients, solve the castle sequence, stabilize arcade switches, and repair the lunar transmitter.
- Three votes per standard journey. The rescue, artifact, and regulator decisions can affect crossings, a hidden archive interaction, equipment repair, mission pressure, and the destination.
- The Forgotten Garden, the Collector’s Vault, and the Broken Floor. Resolve each destination’s interaction to record it permanently.
- Explorer’s Journal, souvenirs, achievements, tokens, cosmetic equipment, and a personal cabin with in-server guest invitations.
- Three premium trail previews, two premium companion previews, a Retro Motel cabin, VIP Explorer features for local testing, and earnable equipment. The rest of the premium catalog is staged for later production. The shipped place has purchase prompts disabled.

## Edit and rebuild

`src/shared` holds journey configuration and the public catalog. `src/server` holds the authority for missions, rounds, player records, social spaces, and entitlements. `src/client` holds the interface and client-rendered effects. The generated geometry uses native Studio instances and original procedural artwork.

Install [Rojo 7](https://rojo.space/docs/v7/getting-started/installation/) or open a PowerShell window where the downloaded Rojo executable is available. From this project folder, run:

```powershell
rojo build default.project.json --output "Last-Elevator-Relay-Recovery.rbxlx"
```

For live source editing, install the matching Rojo Studio plugin, run `rojo serve`, then connect from the plugin while editing the place. Rebuild the file after source changes before sharing it. [Roblox external tools guide](https://create.roblox.com/docs/projects/external-tools)

`ReplicatedStorage → Shared → Config` contains timers, floor count, floor order and the Studio overrides `ForceFloors`, `ForceEnding`, and `FastTransitions`. The 8–12 minute target needs playtest timing. Teams that finish missions quickly can finish earlier. A late join waits in the terminal until the next journey.

## Save and account configuration

Local Studio Play defaults to a temporary profile. To test real saves, create a separate private test experience when you are ready, enable **File → Experience Settings → Security → Enable Studio Access to API Services**, and set `StudioData = true` in `ServerScriptService → Elevator → PurchasesConfig`. Use a test store name. Roblox Studio can access the same data stores as the live experience, so use a separate test experience. Real profiles save periodically and on departure. If a profile cannot load or loses its save lease, the player can continue the adventure with purchases blocked and a save-status message. [Roblox data stores](https://create.roblox.com/docs/cloud-services/data-stores)

For ephemeral cosmetic testing, leave `StudioData = false` and set `StudioTestOwnership = true` in the same module. The test controls are restricted to the eligible local creator or IDs in `StudioTestUserIds`. Equip through **Boutique → Owned**. Use a test session to check the four VIP emotes, journal skin, nameplate, title, and lobby lounge.

## Configure purchases after acceptance

1. Keep the shipped `Enabled` and `EnableBundles` gates off while testing. With your approval to publish, create a private Roblox experience for release validation. In the start place’s **Access** settings, set **Maximum Visitor Count** to **8**. The project also caps a journey at eight. [Maximum players](https://create.roblox.com/docs/reference/engine/classes/Players#MaxPlayers)
2. Create a separate Game Pass for each approved permanent cosmetic or pass. In `PurchasesConfig.PassIds`, map the catalog ID to its actual pass ID. For example, `sparkRunner` is the catalog key for Spark Runner. Verify the asset and its player-visible price in Creator Dashboard and the in-game detail view. The prices in the catalog are targets. [Passes](https://create.roblox.com/docs/production/monetization/passes), [regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)
3. For a bundle you have tested, create an **Unlisted** Developer Product. Map its ID under `BundleIds` and configure every included item’s individual pass ID. The in-game prompt blocks existing owners of any included cosmetic. Keep the product unlisted to limit sales to this checked route. Compare the player-visible regional total with the bundle price before enabling sales. [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products)
4. When you authorize sales, enable only the offers you validated. For VIP Explorer, review its pass features and set its Catalog `release` field only after passing acceptance. Set `Enabled = true` to allow configured approved passes and `EnableBundles = true` to additionally allow configured approved bundles. Real purchase prompts remain blocked in Studio.
5. If you remove a bundle, preserve its old ID and item list in `RetiredBundleContents`. A receipt may arrive after the prompt was closed or after a player rejoins. Bundle receipts store the receipt ID and every entitlement in one fenced write before they are acknowledged.

The [testing guide](docs/TESTING.md) covers branch recipes, multiplayer, input, performance, and release checks. The separate [release and business guide](docs/RELEASE.md) covers Roblox eligibility, analytics, and the expansion roadmap.
