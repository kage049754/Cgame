# Implementation Status

**Project:** BLACKJACK REQUIEM  
**Engine:** Godot 4 / GDScript  
**Branch:** main

## Repository inspection
- The repository root initially contained only README.md and LICENSE.
- The reset commit is retained in history; the new implementation starts from the clean main branch.
- The MIT license is retained.

## Implemented in the first source commit
- Godot project configuration and main scene.
- Procedural 3D blackjack table, camera, and lighting.
- 2D menu and card-table interface.
- Deck creation/shuffle, card drawing, ace-aware hand totals, blackjack check.
- Dealer draw logic (stands on 17).
- Hit, Stand, Double Down, and a Second Chance Trump Card prototype.
- Player/opponent health loop and Survival/Dungeon Run mode entry points.
- Procedural short audio tones.
- Initial engine-level test script and CI workflow.

## Verified by GitHub Actions
- Run #1 (`48841572812`) completed successfully on Godot 4.4.1.
- Project import completed successfully.
- Initial blackjack rule test completed and printed `BLACKJACK REQUIEM TESTS: PASS`.
- No artifacts were produced by run #1.

## Current changes awaiting CI
- Added Android ARM64 debug and Windows x86-64 export presets and export steps.
- Expanded rules tests for soft aces, natural-blackjack precedence, dealer S17, and empty-deck behavior.
- Corrected soft-ace detection for multiple-ace hands and natural-blackjack comparison.

## Not yet verified
- Expanded test suite and Android/Windows exports (next CI run).
- Runtime UI interaction and 3D rendering.
- APK installation on emulator or physical device.
- Windows launch validation.
- Full card art, 3D character models, animations, full music and sound library.

Do not describe these items as complete until there is a successful build or test artifact and the relevant behavior has been inspected.
