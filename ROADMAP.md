# BLACKJACK REQUIEM — Roadmap

## Milestone 1 — Playable foundation
- [x] Godot 4 project structure and main scene
- [x] Standard 52-card deck, shuffle, ace scoring
- [x] Hit, Stand, Double Down
- [x] Dealer stands on 17
- [x] Player-vs-opponent health loop
- [x] Survival and Dungeon Run entry points
- [x] Generated 3D table and 2D interface
- [x] Procedural gameplay tones
- [x] Original vector game emblem/icon
- [x] Godot 4.4.1 project import and 7-suite blackjack rules tests
- [x] Android ARM64 debug APK export, signing, package metadata, ZIP integrity, and native-library checks (CI run #5)
- [x] Windows x86-64 export and PE executable architecture inspection (CI run #5)
- [ ] Scene/mode-flow smoke test in CI (new test added; pending next run)
- [ ] Emulator/device launch, UI rendering, safe areas, and gameplay validation

## Milestone 2 — Blackjack rules and combat
- [ ] Split, surrender, insurance decision rules where appropriate
- [ ] Refine natural blackjack and dealer edge cases in the gameplay loop
- [ ] Reusable Trump Card framework and effect validation
- [ ] Trump Card effects: Iron Veil, Second Chance, Loaded Draw, Blood Pact, plus additional original effects
- [ ] Combat balancing and status effects

## Milestone 3 — Classes and builds
- [ ] Knight, Rogue, and Dealer playable classes
- [ ] Class abilities, passives, and combo system
- [ ] Unlocks and run-based build choices

## Milestone 4 — Modes and opponents
- [ ] Endless Survival scaling and opponent rotation
- [ ] Dungeon map, branching encounters, rewards, and boss encounters
- [ ] Dealer, Shark, Reaper behavior and distinct opponent abilities
- [ ] Save/resume and local progression

## Milestone 5 — Presentation and audio
- [ ] Original card art, table dressing, character portraits, and 3D opponent scenes
- [ ] Card dealing, reveal, hit, damage, win, defeat, and boss cinematic effects
- [ ] Original background music, ambience, and full sound-effect set
- [ ] Settings for music, effects, vibration, and accessibility
- [ ] Mobile-first UI scaling and safe-area checks

## Milestone 6 — Release verification
- [ ] Full automated rules and mode tests
- [ ] Android APK install, runtime, and artifact verification
- [ ] Windows build launch validation
- [ ] Device gameplay test, performance, and accessibility checks
- [ ] Release notes and versioned builds
