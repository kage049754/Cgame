# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Direction
- 2D card-table interface with cinematic 3D presentation.
- Survival and Dungeon Run modes.
- Android ARM64 and Windows x86-64 targets.
- Offline-first local gameplay, active-run recovery, class progression, and roguelite upgrades.
- Fresh Godot implementation informed by design ideas from the earlier ♠ Twenty One and Dungeon Dealer projects.

## Implemented gameplay
- Standard 52-card deck, ace-aware scoring, natural blackjack precedence, and dealer soft-17 rules.
- Hit, stand, double down, pair split, late surrender, and dealer-ace insurance.
- Player health versus opponent health, shield, healing, and combat status feedback.
- Six Trump Cards: Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- Knight, Rogue, and Dealer classes with abilities, passives, and Trump Card synergies.
- Local victory progression, class unlocks, and run-based upgrade choices.
- Dealer → Shark → Reaper encounter rotation; Survival opponent health scales by +4 each completed three-opponent cycle.
- Shark — Debt Collector: doubled losing hands deal 2 additional damage.
- Reaper — Soul Toll: losing hands deal 1 additional damage; pushes drain 1 health.
- Finite three-opponent Dungeon sequence with Reaper as its final encounter.
- Branching Dungeon routes, Sanctuary healing, Treasure Vault shield, and Elite Table modifiers.
- Versioned local active-run save/resume and run-end records.
- Responsive mobile-first interface, safe-area inset handling, and card deal/reveal motion.
- Parchment card faces, custom card back, vector court-card and class portraits, and rank-accurate suit pips for numeric cards 2–10.
- Procedural 3D Dealer/Shark/Reaper prototypes with encounter-specific costume/creature accessories, named detail meshes, nested model roots, and subtle idle motion.
- Procedural casino-table dressing: brass inlays, a house seal, chip stacks, candle props, and local candle lighting.
- Persisted audio mix settings and accessibility controls for reduced motion, high contrast, haptics, and text scaling.

## Run locally
Open the repository in Godot 4.4.1 and run the main scene.

## Automated checks
GitHub Actions imports the Godot project and runs blackjack rules, Trump Card effects, class, progression, build, active-run recovery, encounter, Dungeon route, safe-area, accessibility settings, opponent mechanics, opponent visuals, and full game-flow tests. It then exports an Android ARM64 debug APK and Windows x86-64 executable, verifies APK signatures/package/native libraries and Windows binary architecture, and uploads both artifacts.

## Latest verified CI

[Run #235](https://github.com/kage049754/Cgame/actions/runs/49478778059) passed on commit 55d6607784356ee6fa8021f2b7ddb449a5d64912.
- Godot 4.4.1 import and all automated/game-flow suites passed.
- Accessibility settings, numeric card pip counts, table dressing, opponent model hierarchy/detail, opponent replacement, and idle-motion checks passed.
- Android ARM64 debug APK export, v1/v2/v3 signatures, package verification, ZIP integrity, and native-library checks passed.
- Windows x86-64 export and PE32+ executable verification passed.

Artifacts:
- Android debug APK archive ID: 16850660626
- Windows x64 archive ID: 16850910308
- Download both from the [Run #235 Actions page](https://github.com/kage049754/Cgame/actions/runs/49478778059).

The uploaded APK and Windows archives were downloaded and inspected. Both outer archives and the APK's internal ZIP passed integrity checks. The APK is 27,482,270 bytes and includes the expected ARM64 native libraries. The Windows executable is a PE32+ x86-64 binary.

CI export and structural checks do not prove runtime installation or gameplay on a physical Android device, Android emulator, or Windows desktop. Those checks remain open. The three opponent models are still procedural prototype geometry, not final rigged production models. Card illustrations, complete environment art, music, ambience, and sound effects also remain presentation work.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), and [GODHOOD_MODE.md](GODHOOD_MODE.md).
