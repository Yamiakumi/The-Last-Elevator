# Selene playtest build

The permanent art direction is Midnight Art Deco × Impossible Worlds. Use brass and opal lanterns at elevator thresholds. Inside destinations, use local silhouettes and materials. Reserve bright signals for information a player can act on. Place decorative meshes outside playable collision and keep essential timing cues visible without sound.

## Build status

Lift-Selene.rbxlx contains all 25 project scripts. The updated place opened in Roblox Studio and a solo player spawned at the Terminal with the departure countdown, boarding controls and HUD. The journey, floors, world, interface and profiles checks passed with simulated Roblox services. The floor checks cover a missed lunar lock, expiry and recovery, and the four-player lock deadline. One or two players get eight seconds to transmit; larger crews get four. The displayed target width follows the same rule as the server.

## Original art

The art folder contains editable Blender files and GLB exports for PantryTin, MeridianLantern and SeleneReceiver. The place currently displays built-in geometry at the placements. To use the exact meshes, import each GLB with Studio's 3D importer under the experience owner, group each as a Model with the matching filename stem, set its pivot at the bottom center, and place it under ServerStorage/ElevatorArt. Check heights in studs: tin 3.78, lantern 2.52, receiver 1.74. Save the place with those imported templates. For future source builds retain the templates or their approved asset IDs in the build inputs.

## Remaining verification

Full Studio wins and losses on this build, four real clients, disconnect recovery, device controls, camera coverage, live saving and frame times remain unverified. The cargo report is unranked. Public competitive rankings, a full HUD pass and individual encounter redesigns for the remaining destinations are unfinished. The four-second transmission window is a playtest hypothesis.
