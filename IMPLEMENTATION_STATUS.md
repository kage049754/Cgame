# Implementation Status

**Project:** BLACKJACK REQUIEM  
**Engine:** Godot 4 / GDScript  
**Branch:** main

## Implemented
- Godot project configuration and main scene.
- Procedural 3D blackjack table, camera, and lighting.
- 2D menu and card-table interface.
- 52-card deck creation and shuffle, ace-aware hand totals, natural blackjack comparison.
- Dealer draw logic (stands on hard and soft 17).
- Hit, Stand, Double Down, and a limited Second Chance prototype.
- Player/opponent health loop and Survival/Dungeon Run entry points.
- Procedural short gameplay tones.
- Automated rule tests.

## Verified by GitHub Actions
- Run #1 (`48841572812`) completed successfully on Godot 4.4.1; project import and original rules test passed.
- Run #2 (`48843928204`) imported the project and passed all 7 expanded blackjack test suites.
- Run #2 Android export failed before producing an APK. The actual log reported missing Godot 4.4.1 Android export templates, missing Java SDK configuration, missing debug keystore configuration, and an Android build-tools version mismatch.
- Windows export was skipped because the Android export step failed first.
- No Android or Windows artifacts have yet been verified.

## Latest corrective commit
- Added the missing Windows Desktop x86-64 export preset.
- Updated CI to install JDK 17 and Android SDK platform/build tools, generate a CI-only debug keystore, install matching Godot 4.4.1 export templates, and configure Godot's Android editor settings.
- Added APK integrity, ARM64 native-library, and package-name checks before artifact upload.

## Not yet verified
- Corrected Android/Windows export pipeline (awaiting the next CI result).
- Runtime UI interaction and 3D rendering.
- APK installation and gameplay on emulator or physical device.
- Windows launch validation.
- Full card art, 3D character models, animations, original music, and complete sound library.

Do not describe exports or gameplay behavior as complete until the relevant build and runtime checks have passed.
