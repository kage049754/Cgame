# BLACKJACK REQUIEM

A dark-fantasy blackjack roguelite built with **Godot 4.4.1 / GDScript**.

## Development command

Type **`GAME`** to start or resume autonomous Cgame development. ChatGPT is the sole authorized project AI. The command reads the project rules, inspects the real GitHub state, resumes the highest-priority unfinished task, and follows the inspect/test/build/log-repair/artifact-verification/documentation loop. See [GAME_COMMAND.md](GAME_COMMAND.md) and [GODHOOD_MODE.md](GODHOOD_MODE.md).

## Platform

- **Android ARM64:** supported release target.
- **Android x86_64:** disposable CI emulator target only; not a distributable APK.
- **Windows:** not a supported target; Windows export/runtime/release jobs are retired.

## Game

- 2D blackjack table with cinematic 3D presentation.
- Survival and finite Dungeon Run modes.
- Offline-first local gameplay, versioned active-run saves, recovery, class progression, and run upgrades.
- Standard blackjack rules plus hit, stand, double, split, surrender, and insurance.
- Knight, Rogue, and Dealer classes with abilities/passives and six Trump Cards.
- Dealer → Shark → Reaper encounters with distinct mechanics and branching Dungeon routes.
- Original card faces/backs, vector court/class portraits, rank-accurate numeric suit pips, and detailed casino-table dressing.
- Original procedural opponent rigs, card dealing/reveal motion, encounter-specific presentation, original SFX/music/ambience, and persisted accessibility/audio controls.

## Build and validation

GitHub Actions imports the project, runs the Godot rules/system/save/encounter/accessibility/audio/opponent/card-art/game-flow suites, exports the Android ARM64 release APK and x86_64 emulator/visual-preview APKs, verifies APK signature/package/ABI/ZIP integrity, and installs the emulator packages to inspect scene-ready markers, screenshots, process survival, and logs. A separate disposable-emulator smoke validates Android default-path save, Continue discovery, restore, replacement, cleanup, and shutdown.

## Mobile UI direction

The current work makes the lobby compact and left-aligned in landscape, keeps the 3D table visible, separates primary Hit/Stand/Double actions from tactical actions, enlarges card faces, exposes the Dealer's upper-body stage, and adds a semantic effects rail with complete overflow access. See [UI_REDESIGN_DIRECTION.md](UI_REDESIGN_DIRECTION.md) and [VISUAL_QUALITY_CHARTER.md](VISUAL_QUALITY_CHARTER.md).

Physical Android gameplay, long-session/device performance, power-loss durability, tablet/human usability and final visual/audio review remain separate release gates. CI emulator/export evidence does not replace physical-phone validation.

See [ROADMAP.md](ROADMAP.md), [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), [AGENT_TASKS.md](AGENT_TASKS.md), [TEST_MATRIX.md](TEST_MATRIX.md), and [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).
