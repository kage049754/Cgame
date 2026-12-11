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

## Not yet verified
- Godot headless import and test execution.
- Runtime UI interaction and 3D rendering.
- Android APK export/install.
- Windows export/launch.
- Full card art, 3D character models, animations, full music and sound library.

Do not describe these items as complete until there is a successful build or test artifact and the relevant behavior has been inspected.
