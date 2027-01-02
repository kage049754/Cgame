# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Direction
- 2D card-table interface with cinematic 3D presentation.
- Survival and Dungeon Run modes.
- Android only (ARM64 release APK; x86_64 Android emulator APK for CI testing). Windows is not a supported game target.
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
GitHub Actions imports the Godot project and runs blackjack rules, Trump Card effects, class, progression, build, active-run recovery, encounter, Dungeon route, safe-area, accessibility settings, opponent mechanics, opponent visuals, and full game-flow tests. It exports and verifies Android ARM64 and x86_64 emulator APKs, then installs and launches the emulator APK for runtime smoke testing. No Windows game package is produced.

## Current platform and UI direction

The supported release platform is **Android only**. Windows export presets and Windows CI runtime jobs are retired. The UI is being redesigned around a premium dark-fantasy card-table identity, with mobile-first touch controls, safe-area handling, portrait/landscape adaptation, and screenshot-led review. See [UI_REDESIGN_DIRECTION.md](UI_REDESIGN_DIRECTION.md). The current lobby and gameplay layout changes are in [PR #30](https://github.com/kage049754/Cgame/pull/30); they are not visually accepted until exact-head Android emulator screenshots have been reviewed.

## Historical CI checkpoints

The following older runs predate the Android-only scope and are retained as historical records, not current release gates.


[Run #262](https://github.com/kage049754/Cgame/actions/runs/49525146489) passed its main validation/export job on commit `2058166414e7f0c8b6501269e54c878a4dd08bf4`.
- All 13 automated suites and full scene/game-flow smoke test passed.
- Dealer hole-card reveal regression passed.
- Android ARM64 and emulator x86_64 APK exports and structural/signature/package checks passed.
- Windows x86-64 export passed.
- Windows runtime and Android emulator runtime jobs were still running at this checkpoint.

[Run #259](https://github.com/kage049754/Cgame/actions/runs/49523027358) also passed all tests, both Android APK exports/verification, Windows export, and the Windows headless runtime smoke. Its Android emulator attempt failed before installation because the runner's post-boot animation setting commands caused Android's settings service to return `Broken pipe (32)`. [Run #261](https://github.com/kage049754/Cgame/actions/runs/49524678940) removes those settings mutations and optional display-service queries; its Android runtime job was still in progress.

CI export and structural checks do not prove successful Android installation/gameplay. Windows headless startup and graceful shutdown smoke passed on Runs #257, #259, #260, #261, and #262; full interactive desktop gameplay remains open. Android emulator installs on Runs #261/#262 failed before app installation because Android's package manager service was unavailable after boot; the workflow now moves to API 35 and waits for package-manager readiness with diagnostic capture. Physical Android testing and mobile performance/safe-area validation remain open. Dealer, Shark, and Reaper now have distinct first-pass signature attack motions. Their models remain procedural prototypes, and fully illustrated cards/environments, designed music/ambience/SFX, and complete combat/victory/defeat cinematics are still outstanding.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), and [GODHOOD_MODE.md](GODHOOD_MODE.md).
