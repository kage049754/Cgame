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
- Responsive mobile-first interface, safe-area inset handling, and card deal/reveal animations.
- Procedural 3D opponent prototypes, custom SVG card-back artwork, and synthesized gameplay tones.

## Run locally
Open the repository in Godot 4.4.1 and run the main scene.

## Automated checks
Run the test scripts listed in the GitHub Actions workflow. CI imports the Godot project, runs all 13 automated suites plus the gameplay-flow smoke test, exports an Android ARM64 debug APK and Windows x86-64 build, verifies the APK structure, and uploads both artifacts.

## Latest verified CI

[Run #187](https://github.com/kage049754/Cgame/actions/runs/49366054406) passed on commit `7eaa9ec9b77c8ca08086508d86b968f494ee9d67`.
- Godot 4.4.1 import, all 13 automated suites, and gameplay-flow smoke tests passed.
- Audio settings navigation, persisted independent music/effects/ambience controls, and expanded procedural sound cue checks passed.
- Android ARM64 debug APK export, signature/package/ZIP/native-library verification passed.
- Windows x86-64 export passed; both artifacts uploaded.

Artifacts:
- Android debug APK archive ID: `16798450968`
- Windows x64 archive ID: `16797336624`
- Download from the [Run #187 Actions page](https://github.com/kage049754/Cgame/actions/runs/49366054406).

The APK and Windows archives were downloaded and inspected; both passed ZIP integrity checks. The APK contains ARM64 native libraries; the Windows executable is a PE32+ x86-64 binary. CI export does not replace device/runtime playtesting.

The generated music, ambience, and sound effects remain first-pass procedural audio, not final designed/recorded assets. The opponent models remain procedural prototypes. Current branch head `8546a5d2` adds state-aware music transitions and awaits CI validation.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), and [GODHOOD_MODE.md](GODHOOD_MODE.md).
