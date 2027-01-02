# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Development command

Type **`GAME`** to start or resume autonomous Cgame development. ChatGPT is the sole authorized project AI. The command reads the project rules, inspects the real GitHub state, resumes the highest-priority unfinished task, and follows the inspect/test/build/log-repair/artifact-verification/documentation loop. See [GAME_COMMAND.md](GAME_COMMAND.md) and [GODHOOD_MODE.md](GODHOOD_MODE.md).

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
- Responsive mobile-first interface, safe-area inset handling, card dealing motion, and a horizontal dealer hole-card reveal transition.
- Parchment card faces, custom card back, vector court-card and class portraits, and rank-accurate suit pips for numeric cards 2–10.
- Procedural 3D Dealer/Shark/Reaper prototypes with encounter-specific costume/creature accessories, named detail meshes, nested model roots, and subtle idle motion.
- Procedural casino-table dressing: brass inlays, a house seal, chip stacks, candle props, and local candle lighting.
- Persisted independent SFX/Music/Ambience bus mix settings and accessibility controls for reduced motion, high contrast, haptics, and text scaling.

## Run locally
Open the repository in Godot 4.4.1 and run the main scene.

## Automated checks
GitHub Actions imports the Godot project and runs blackjack rules, Trump Card effects, class, progression, build, active-run recovery, encounter, Dungeon route, safe-area, accessibility settings, opponent mechanics, opponent visuals, and full game-flow tests. It then exports an Android ARM64 debug APK and Windows x86-64 executable, verifies APK signatures/package/native libraries and Windows binary architecture, and uploads both artifacts.

## Latest verified mainline CI checkpoint

[Godot CI Run #745](https://github.com/kage049754/Cgame/actions/runs/50366971402) passed all three jobs on tested source commit `7337f69e3004e954c09869d49e89806cb063780b` (19 December 2026).

- Project import, all registered Godot suites, four-case non-destructive runtime-smoke preflight, and full game-flow validation passed.
- Android ARM64 debug and x86_64 emulator APK exports passed package/signature/ABI/ZIP checks. The main app and card-art, Dealer, Shark, and Reaper preview paths installed, reached their expected markers, and passed the recorded emulator smoke checks.
- Windows x86-64 export and headless runtime passed. The exported-app default-path save/replace/Continue Run smoke passed.
- Inspected artifacts: Android APK archive `17258481907`, Android emulator evidence `17257913081`, Windows package `17258921467`, and Windows runtime evidence `17258980831`.

This is the latest verified mainline game-build checkpoint found during the January 2, 2027 repository inspection. Later January 2 commits were automated activity-heartbeat refreshes, not new Godot game builds. Physical Android gameplay, interactive Windows gameplay, process-restart/power-loss save durability, sustained physical-device performance, and human visual/audio review remain open. CI emulator/export evidence does not replace those checks.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), [GODHOOD_MODE.md](GODHOOD_MODE.md), and [GAME_COMMAND.md](GAME_COMMAND.md).
