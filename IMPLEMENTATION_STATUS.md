# Implementation Status — BLACKJACK REQUIEM

**Engine:** Godot 4.4.1 / GDScript  
**Repository:** kage049754/Cgame  
**Branch:** main  
**Development policy:** [GODHOOD_MODE.md](GODHOOD_MODE.md), referenced by [AGENTS.md](AGENTS.md)

## Current project state
The playable blackjack foundation, combat rules, Trump Cards, class systems, local unlock progression, and run-upgrade reward system are implemented. A reusable EncounterDirector now owns the encounter catalog and Survival scaling; the main game flow has been integrated with it. Automated unit and integration coverage has been added to CI. The newest encounter changes are not yet verified by a completed CI run.

## Verified baseline
**GitHub Actions run #31** — [49323387969](https://github.com/kage049754/Cgame/actions/runs/49323387969), commit `2ea0180a19c09eaf9868f5767c06f681feb05e73`: **success**.
- Godot 4.4.1 project import passed.
- Blackjack rules: 13 suites passed.
- Trump Card system: 7 suites passed.
- Class system: 6 suites passed.
- Progression: 4 suites passed.
- Build system: 6 suites passed.
- Game-flow smoke test passed for menu, modes, blackjack, insurance, split, surrender, Trump Cards, and run-upgrade rewards.
- Android ARM64 debug APK exported, signed, and structurally verified (APK ZIP integrity, package ID, ARM64 native library).
- Windows x86-64 export completed and artifact uploaded.
- This is a verified baseline for the state at that commit; it does not verify later EncounterDirector changes.

## Recent changes and CI state
- `af68ff07fe83bc1b55abd46378ed516388e19cc9` — added reusable `scripts/encounter_director.gd`.
- `070401dffed109f11a37926992b6ab417bbc08f3` — added encounter director unit tests.
- `b4d9e48b3dd7aa48b62a24d408a71c6f59230aa8` — integrated encounter catalog and scaling into `scripts/main.gd`; Survival now rotates Dealer → Shark → Reaper and adds 4 opponent health each cycle, while Dungeon remains finite.
- `6119d82e7b67ea2ebcac9d560e7ce693977adac3` — added encounter director tests to GitHub Actions.
- `1939c43568a7a13042a2a1d889e8d8961e69bec1` — added game-flow integration checks for the Reaper's Dungeon health and Survival's scaled Dealer rotation.
- `230718e85f267a01cff779218f82580bd81b5324` — documented standing GODHOOD development policy.
- `c8dde05756e25002ffeafca22fca0416e2267678` — added repository-level `AGENTS.md` instructions.
- `926aee1f0d515af13a464c7e408269f8df8b6c29` — made reward-choice smoke test deterministic by setting the expected choices after generating the reward panel.
- `1d2ff91c4054ba928994e6e91290ac87a9f4492c` — added a side-effect-free encounter lookup used by the main game flow.
- `fafc6da2fbc5d7402260bb064b66446b468325c4` — changed encounter integration tests to validate deterministic lookup instead of dealing random opening hands.

### Workflow results requiring attention
- Run #33 — [49330497459](https://github.com/kage049754/Cgame/actions/runs/49330497459): failed because the test set fixed reward choices before `_show_upgrade_reward()`, which overwrote them with a random roll. Vitality was therefore sometimes absent; the reward implementation itself was not shown to be broken.
- Run #34 — [49331131495](https://github.com/kage049754/Cgame/actions/runs/49331131495): **success**; main encounter-director integration parsed and the existing rules/game-flow and Android/Windows export pipeline passed.
- Run #35 — [49331157950](https://github.com/kage049754/Cgame/actions/runs/49331157950): **success**; all rules, class, progression, build, encounter-director (4 suites), and game-flow tests passed; Android and Windows exports and artifact uploads passed. Artifacts: Android `16776054367` (27,010,028 bytes); Windows `16775829426` (34,196,714 bytes).
- Run #36 — [49331178596](https://github.com/kage049754/Cgame/actions/runs/49331178596): failed because the added integration test called `_start_encounter()`, which deals a random opening hand and can immediately resolve a natural blackjack, changing the health under test. The same run also exposed the reward-test ordering issue described above.
- The reward test now fixes its choices after generating the offer. Main now exposes a side-effect-free `_get_encounter_for_index()` lookup, and the integration test uses it rather than starting a random hand.
- Run #41 and later workflows are checking these deterministic fixes; latest known run #44 is queued for commit `fafc6da2fbc5d7402260bb064b66446b468325c4`. Check the newest run for current main before claiming final verification.

## Implemented systems
### Blackjack and combat
- Standard deck, ace-aware scoring, hit, stand, double, split, surrender, insurance, dealer peek, natural blackjack, bust, push, and soft-17 rules.
- Six Trump Cards: Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- Health, shields, damage bonuses, and combat status HUD.

### Classes and progression
- Knight, Rogue, and Dealer class definitions, passives, abilities, and class/Trump Card synergies.
- Persistent local victory count, Dungeon clear count, selected class, and unlocks.
- Run upgrade choices: Vitality, Fortified, Sharpened Edge, and Fortune.
- Active run upgrades reset when a new run starts; active-run save/resume is not implemented.

### Modes and encounters
- Survival and Dungeon Run entry points.
- Dealer, Shark, and Reaper encounter data.
- EncounterDirector unit coverage for rotation, health scaling, Dungeon bounds, and invalid indices.
- Main scene now uses EncounterDirector; latest integration tests are pending CI verification.
- Opponent-specific behavior and branching Dungeon map are not implemented.

## Known verification limits
- No Android emulator installation or gameplay validation has been performed.
- No physical Android device test has been performed.
- Windows executable has been exported but not launched for runtime gameplay validation.
- The current table/opponent presentation remains procedural; final art, opponent scenes, cinematic effects, full music, and settings remain open.
- No active-run save/resume exists.

## Current priority queue
1. **P0 — Diagnose and fix reward-flow assertions** from run #33. Inspect full logs and reproduce in the newest test flow before editing.
2. **P0 — Verify EncounterDirector integration** through the newest completed CI run, including Survival scaling and finite Dungeon behavior.
3. **P1 — Distinct opponent behavior and Reaper boss mechanics.**
4. **P1 — Versioned active-run save/resume with validation and recovery behavior.**
5. **P1 — Mobile layout/safe areas and actual emulator/device playtesting.**
6. **P2 — Original art, animations, music, sound effects, settings, and accessibility pass.**

## Exact next action
Inspect the latest GitHub Actions result for current main commit `fafc6da2fbc5d7402260bb064b66446b468325c4`. If deterministic tests pass, continue with the highest-priority gameplay gap: distinct Shark/Reaper mechanics. If any test fails, use its log to fix the root cause, rebuild, and re-verify before proceeding.
