# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Direction
- 2D card-table interface with a generated cinematic 3D table.
- Survival and Dungeon Run modes.
- Android and Windows targets.
- Offline-first local gameplay and persistent class progression.
- Fresh Godot implementation informed by design ideas from the earlier ♠ Twenty One and Dungeon Dealer projects.

## Implemented gameplay
- Standard 52-card deck, ace-aware scoring, natural blackjack precedence, dealer soft-17 rules.
- Hit, stand, double down, pair split, late surrender, and dealer-ace insurance.
- Player health versus opponent health.
- Six Trump Cards: Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- Knight, Rogue, and Dealer classes with abilities, passives, and Trump Card synergies.
- Local victory progression, class unlocks, and run-based upgrade choices.
- Dealer → Shark → Reaper encounter rotation; Survival health scales by +4 each completed three-opponent cycle.
- Finite three-opponent Dungeon sequence with Reaper as its final encounter.
- Procedural 3D table, original vector game icon, and synthesized gameplay tones.

## Run locally
Open the repository in Godot 4.4.1 and run the main scene.

## Automated checks
```sh
godot --headless --path . --editor --quit
godot --headless --path . --script tests/test_blackjack.gd
godot --headless --path . --script tests/test_trump_cards.gd
godot --headless --path . --script tests/test_class_system.gd
godot --headless --path . --script tests/test_progression.gd
godot --headless --path . --script tests/test_build_system.gd
godot --headless --path . --script tests/test_encounter_director.gd
godot --headless --path . --quit-after 600 --script tests/test_game_flow.gd
```

GitHub Actions configures Godot 4.4.1 export templates, JDK 17, and the Android SDK, then runs the test suite and exports Android ARM64 and Windows x86-64 builds.

## Verification status
- GitHub Actions run #31 passed the blackjack, Trump Card, class, progression, build-system, and game-flow suites; Android APK structural checks and Windows export also passed.
- EncounterDirector integration, Survival scaling, and the deterministic reward-flow test fix are awaiting a completed CI run on the latest main commit.
- Android emulator/physical-device playtesting and Windows runtime validation remain open.
- The current table and opponent presentation are procedural; final art, distinct opponent mechanics, full music/SFX, and active-run save/resume remain roadmap work.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), and [GODHOOD_MODE.md](GODHOOD_MODE.md).
