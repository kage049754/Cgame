# BLACKJACK REQUIEM

A dark-fantasy blackjack survival game built with **Godot 4 / GDScript**.

## Chosen direction
- **Presentation:** 2D card-table interface with a generated 3D cinematic table and lighting.
- **Modes:** Survival and Dungeon Run.
- **Platforms:** Android and Windows are the target platforms.
- **Offline-first:** Core gameplay and progression are designed to work locally without an account or network connection.
- **References:** Mechanics and design ideas from the earlier ♠ Twenty One and Dungeon Dealer projects are being consolidated here. This is a fresh Godot implementation, not a copy of either project's source.

## Current prototype
- Shuffled 52-card deck and blackjack hand scoring.
- Ace soft/hard handling and natural blackjack detection.
- Dealer stands on 17.
- Hit, Stand, Double Down.
- A first Trump Card prototype: Second Chance.
- Player health versus opponent health.
- Survival and Dungeon Run entry points.
- Procedurally generated 3D table, lighting, and UI-generated cards.
- Original vector emblem and procedurally synthesized UI/gameplay tones.

## Run
Open this folder in Godot 4.4.1 and run the main scene.

## Automated checks
Run the engine checks with:

    godot --headless --path . --editor --quit
    godot --headless --path . --script tests/test_blackjack.gd
    godot --headless --path . --quit-after 600 --script tests/test_game_flow.gd

Android export requires the matching Godot 4.4.1 export templates, JDK 17, and the Android SDK components configured by the GitHub Actions workflow. The project enables ETC2/ASTC texture import for Android compatibility.

The current build has passed headless rule and mode-flow checks plus Android/Windows export and static artifact inspection. Emulator/physical-device playtesting and visual rendering validation remain open.
