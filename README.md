# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Direction
- 2D card-table interface with cinematic 3D presentation.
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
- Dealer → Shark → Reaper encounter rotation; Survival opponent health scales by +4 each completed three-opponent cycle.
- Shark — Debt Collector: doubled losing hands deal 2 additional damage.
- Reaper — Soul Toll: losing hands deal 1 additional damage; pushes drain 1 health.
- Finite three-opponent Dungeon sequence with Reaper as its final encounter.
- Responsive menu/reward panels, scrollable gameplay content, wrapping action controls, and compact typography for narrow viewports.
- Run-end summary with hand outcome totals and persistent Survival/Dungeon personal records (current development; CI verification pending).
- Display safe-area inset handling for notched devices, with scaled inset calculation and automated geometry tests (current development; CI/device verification pending).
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
godot --headless --path . --script tests/test_active_run_store.gd
godot --headless --path . --script tests/test_encounter_director.gd
godot --headless --path . --script tests/test_dungeon_route_system.gd
godot --headless --path . --script tests/test_safe_area_layout.gd
godot --headless --path . --script tests/test_opponent_system.gd
godot --headless --path . --quit-after 600 --script tests/test_game_flow.gd
```

GitHub Actions configures Godot 4.4.1 export templates, JDK 17, and the Android SDK, then runs the test suite and exports Android ARM64 and Windows x86-64 builds.

## Latest verified CI
[Run #99](https://github.com/kage049754/Cgame/actions/runs/49346116005) passed:
- Godot 4.4.1 import.
- All blackjack, Trump Card, class, progression, build, active-run save/recovery, encounter, Dungeon route, opponent, and gameplay flow tests.
- Pending Dungeon route selection restores correctly after returning to the menu and using Continue Run.
- Run-end summary and persistent personal-record tests.
- Android ARM64 debug APK export and structural verification.
- Windows x86-64 export and artifact upload.

Artifacts from run #99:
- Android debug APK artifact ID: `16787673000` (27,042,938 bytes).
- Windows x64 artifact ID: `16788852718` (34,228,163 bytes).

Safe-area inset handling and its dedicated tests were added after Run #99; they require the next CI run. Actual Android emulator/physical-device and Windows runtime validation remain open. Final card art, boss models/scenes, animations, music/SFX, settings, and accessibility remain on the roadmap.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), and [GODHOOD_MODE.md](GODHOOD_MODE.md).
