# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Direction
- 2D card-table interface with a generated 3D cinematic table.
- Survival and Dungeon Run modes.
- Android and Windows targets.
- Offline-first local gameplay and progression.
- Fresh Godot implementation informed by design ideas from the earlier ♠ Twenty One and Dungeon Dealer projects.

## Current playable systems
- Standard 52-card deck, ace-aware scoring, natural blackjack precedence, dealer soft-17 rules.
- Hit, stand, double down, pair split, late surrender, and dealer-ace insurance.
- Player health versus opponent health.
- Six Trump Cards: Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- Combat effects: shield absorption, bonus damage, and healing.
- Survival and Dungeon Run entry points.
- Procedural 3D table, original vector game icon, and synthesized gameplay tones.

## Run locally
Open the repository in Godot 4.4.1 and run the main scene.

## Automated checks
    godot --headless --path . --editor --quit
    godot --headless --path . --script tests/test_blackjack.gd
    godot --headless --path . --script tests/test_trump_cards.gd
    godot --headless --path . --quit-after 600 --script tests/test_game_flow.gd

The GitHub Actions workflow configures Godot 4.4.1 export templates, JDK 17, and the Android SDK, then exports Android ARM64 and Windows x86-64 builds.

The latest CI run passed 13 blackjack rule suites, 7 Trump Card suites, and the game-flow smoke test. APK integrity and ARM64 native libraries were checked. Emulator/physical-device playtesting and Windows runtime validation remain open.
