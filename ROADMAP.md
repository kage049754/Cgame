# BLACKJACK REQUIEM — Living Roadmap

## Product direction
A dark-fantasy blackjack roguelite built with Godot 4.4.1 / GDScript. Preserve the 2D card-table interface with cinematic 3D presentation, Survival and Dungeon Run modes, offline-first local progression, and Android + Windows targets. The game should combine tactical blackjack decisions, class identity, Trump Cards, run upgrades, distinct encounters, and increasingly rich presentation.

Roadmap rule: update this document whenever inspection discovers missing work or implementation changes. A feature is only complete when integrated and verified; CI export does not count as device/runtime playtesting.

## Milestone 1 — Playable foundation
- [x] Godot 4 project structure and main scene.
- [x] Standard 52-card deck, shuffle, ace-aware scoring.
- [x] Hit, Stand, Double Down; dealer stands on hard and soft 17.
- [x] Player-vs-opponent health loop.
- [x] Survival and Dungeon Run entry points.
- [x] Generated 3D table and 2D interface.
- [x] Procedural gameplay tones and original vector game emblem/icon.
- [x] Godot 4.4.1 import and blackjack rules tests.
- [x] Scene/mode-flow smoke test with no engine errors (latest reward-flow regression currently being rechecked).
- [x] Android ARM64 debug APK export, signing, package metadata, ZIP integrity, and native-library checks in CI.
- [x] Windows x86-64 export in CI.
- [ ] Android emulator/device launch, rendered UI, safe areas, and gameplay validation.
- [ ] Windows executable launch and runtime validation.

## Milestone 2 — Blackjack rules and combat
- [x] Split, surrender, and insurance decision rules.
- [x] Natural blackjack, dealer peek, bust, push, and soft-17 edge cases.
- [x] Reusable Trump Card framework and per-run usage validation.
- [x] Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- [x] Combat effects: shield absorption, bonus damage, healing, and status HUD.
- [x] Automated blackjack, Trump Card, and live game-flow coverage.

## Milestone 3 — Classes, progression, and run builds
- [x] Knight, Rogue, and Dealer class definitions and playable selection.
- [x] Class abilities and passives.
- [x] Class + Trump Card synergy combinations.
- [x] Persistent local victory progression and class unlock rules.
- [x] Run-based build choices and upgrade effects (Vitality, Fortified, Sharpened Edge, Fortune).
- [x] Dedicated class, progression, build-system, and live-flow tests passed in CI run #31.
- [ ] Re-run reward-selection regression checks after the newest encounter-director integration; run #33 exposed failures in reward-panel close, ownership, and Vitality state assertions.

## Milestone 4 — Modes, encounters, and roguelite depth
- [x] Shared encounter catalog for Dealer, Shark, and Reaper.
- [x] Dungeon's authored three-encounter sequence and fixed Reaper final encounter health.
- [x] Victory reward choice flow between encounters.
- [x] Endless Survival encounter rotation with +4 opponent health per completed three-opponent cycle (new EncounterDirector integration; CI verification pending).
- [x] Encounter director unit tests for rotation, scaling, finite Dungeon bounds, and invalid indices (CI step added; verification pending).
- [ ] Distinct opponent behaviors, signatures, and boss mechanics; opponents currently share the same dealer rules.
- [ ] Branching Dungeon map, route choices, encounter modifiers, and room-specific rewards.
- [ ] Active-run save/resume; current local persistence covers profile wins/unlocks/selected class, not an in-progress run.
- [ ] Run-end summary, records, and replay/restart polish.

## Milestone 5 — Presentation, audio, and accessibility
- [ ] Original card faces, card backs, table dressing, class portraits, and opponent art.
- [ ] Distinct 3D opponent/boss scenes.
- [ ] Card deal/reveal, hit, damage, victory, defeat, and boss cinematic effects.
- [ ] Original background music, ambience, and complete sound-effect set; current audio is limited to synthesized gameplay tones.
- [ ] Settings for music, effects, vibration, and accessibility.
- [ ] Mobile-first layout, aspect-ratio scaling, safe-area handling, and small-screen interaction tests.
- [ ] Accessibility pass for contrast, text scaling, focus/navigation, and reduced motion.

## Milestone 6 — Release verification
- [x] Android debug APK exported and structurally checked in CI.
- [x] Windows x86-64 build exported in CI.
- [ ] Latest CI after EncounterDirector integration: import, all tests, APK/Windows exports, and artifacts must pass before marking the changes verified.
- [ ] Android emulator install, launch, and full gameplay validation.
- [ ] Physical Android device install and gameplay validation (separate from emulator testing).
- [ ] Windows runtime launch and gameplay validation.
- [ ] Performance, accessibility, and edge-case testing.
- [ ] Versioned release package, release notes, and installation instructions.

## Newly discovered engineering priorities
1. **P0 — Restore and verify reward-flow regression:** investigate run #33's failed reward panel/upgrade assertions using logs; fix the root cause and retain deterministic coverage.
2. **P0 — Verify Survival scaling integration:** ensure encounter index 3 returns Dealer at 16 health, index 4 Shark at 20, index 5 Reaper at 26, then continues scaling.
3. **P1 — Opponent identity:** give Shark/Reaper distinct behaviors and make Reaper a real boss encounter rather than only a higher-health opponent.
4. **P1 — Save/resume:** design versioned, validated local save data for active runs without corrupting persistent unlock progression.
5. **P1 — Mobile usability:** add adaptive layout/safe-area behavior and verify with actual emulator/device screenshots and play sessions.
6. **P2 — Presentation pass:** replace procedural placeholders with coherent original art, animation, music, and effects.
