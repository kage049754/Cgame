# Implementation Status

**Project:** BLACKJACK REQUIEM  
**Engine:** Godot 4.4.1 / GDScript  
**Branch:** main

## Milestone 1 — Playable foundation: implemented and CI-verified
- Godot 4 project configuration and main scene.
- Procedural 3D blackjack table, camera, lighting, and 2D menu/table interface.
- Original vector game emblem used as the Android project icon.
- 52-card deck, ace-aware scoring, hit, stand, double down, and dealer stands on soft 17.
- Survival and Dungeon Run entry points.
- Procedural short gameplay tones.
- Headless scene/mode-flow smoke test covers menu startup, mode entry, hand resolution, and return to menu.
- Android ARM64 debug APK and Windows x86-64 executable export successfully.

## Milestone 2 — Blackjack rules and combat: implemented and CI-verified
- Natural blackjack beats ordinary three-card 21; two naturals push.
- Bust comparisons and dealer natural-blackjack peek.
- Pair split, sequential two-hand play, double-down on split hands, and split-hand resolution.
- Late surrender before the first player action after dealer blackjack check.
- Dealer-ace insurance offer, decline, 1-health stake, and 2:1 profit when dealer has natural blackjack.
- Reusable Trump Card framework with per-run usage validation and immutable state application.
- Six playable Trump Cards:
  - Second Chance — rewind the last card after a bust.
  - Iron Veil — absorb up to 3 incoming damage.
  - Loaded Draw — draw the highest-value card that does not bust.
  - Blood Pact — spend 2 health for +3 damage on the next winning hand.
  - Perfect Draw — draw a card that makes exactly 21.
  - Reincarnation — restore up to 5 health, capped at 20.
- Combat HUD displays active Iron Veil and Blood Pact status.
- Deterministic gameplay smoke tests cover insurance, split, surrender, all Trump Card effects, and menu/mode transitions.

## Latest verified GitHub Actions run
- Run #11 (`48919700351`, commit `34e1fca`) completed successfully:
  - Godot 4.4.1 project import passed.
  - Blackjack rules: 13 suites passed.
  - Trump Card system: 7 suites passed.
  - Scene/mode-flow smoke test passed, with no `ERROR:` or `SCRIPT ERROR:` output.
  - Android ARM64 debug APK export and structural checks passed.
  - Windows Desktop x86-64 export passed.
  - Android artifact ID: `16593215450`.
  - Windows artifact ID: `16593240350`.

## Downloaded artifact inspection
- APK: 27,223,278 bytes; valid ZIP/APK; contains `lib/arm64-v8a/libgodot_android.so` and `libc++_shared.so`.
- Windows EXE: 97,591,216 bytes; PE32+ GUI executable; x86-64 architecture.
- APK SHA-256: `2d790a42a09697fcb91bc7d00f8f18236db41cb3d63c082fa3151465be039bfe`.
- Windows EXE SHA-256: `34974480e11b94bc695f190b02faba0d23df1fabfc8cd002e7afb69cacfeb395`.

## Remaining milestones
- Milestone 3: classes, abilities, passives, combos, unlocks, and build choices.
- Milestone 4: endless Survival scaling, opponent rotation/AI, branching Dungeon Run, bosses, rewards, and local save/resume.
- Milestone 5: original card/character art, 3D opponent scenes, animations, full music/SFX, accessibility, and mobile safe-area UI.
- Milestone 6: emulator/physical-device gameplay, Windows launch validation, performance/accessibility, and versioned release.

## Known verification limits
- No Android emulator or physical-device installation/gameplay test has occurred.
- Windows executable was structurally inspected but not launched on Windows.
- The current table and opponent presentation are procedural placeholders; final art and cinematic presentation remain open.
