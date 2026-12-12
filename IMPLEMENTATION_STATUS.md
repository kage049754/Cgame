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
- Run #2 (`48843928204`) imported the project and passed all 7 expanded blackjack test suites. Android export failed because export templates, Java, and signing configuration were missing.
- Run #3 (`48913829716`) installed JDK 17, Android SDK packages, Godot export templates, and a CI debug keystore; project import and all 7 rule suites passed. Android export still failed during SDK configuration. Its log showed Godot falling back to build-tools 33.0.2 because the installed 35.0.0 package did not match Godot 4.4's expected target SDK tooling.
- Windows export was skipped in both failed runs because the Android export step runs first.
- No Android or Windows artifacts have yet been verified.

## Latest corrective commit
- Added the Windows Desktop x86-64 export preset.
- Changed CI Android dependencies to the Godot 4.4 documented toolchain: platform-tools, build-tools 34.0.0, Android platform 34, command-line tools, CMake 3.10.2.4988404, and NDK 23.2.8568313.
- Retained JDK 17, matching Godot 4.4.1 export templates, CI-only debug keystore, and Godot editor settings.
- Added APK integrity, ARM64 native-library, and package-name checks before artifact upload.

## Not yet verified
- Corrected Android/Windows export pipeline (awaiting the next CI result).
- Runtime UI interaction and 3D rendering.
- APK installation and gameplay on emulator or physical device.
- Windows launch validation.
- Full card art, 3D character models, animations, original music, and complete sound library.

Do not describe exports or gameplay behavior as complete until the relevant build and runtime checks have passed.
