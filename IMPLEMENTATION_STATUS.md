# Implementation Status — BLACKJACK REQUIEM

**Engine:** Godot 4.4.1 / GDScript  
**Repository:** kage049754/Cgame  
**Branch:** main  
**Latest CI-verified code commit:** `9ecc7fd48a8b9ac67ca191a89eaefc06a6db0a4f` (Run #99)
**Current main branch:** Adds safe-area inset handling and dedicated geometry tests after Run #99; the new safe-area revision awaits CI verification.  
**Development policy:** [GODHOOD_MODE.md](GODHOOD_MODE.md), referenced by [AGENTS.md](AGENTS.md)

## Current project state
The playable blackjack foundation, combat rules, Trump Cards, classes, persistent progression, run upgrades, Survival scaling, and finite Dungeon encounters are implemented. Shark and Reaper now have distinct combat mechanics. The gameplay interface has responsive viewport-aware panels, scrollable content, and wrapping action controls. Automated checks and Android/Windows exports passed in the latest verified build.

## Latest verified GitHub Actions run
**Run #99** — [49346116005](https://github.com/kage049754/Cgame/actions/runs/49346116005), commit `9ecc7fd48a8b9ac67ca191a89eaefc06a6db0a4f`: **success**.
- All Godot imports and automated test steps passed, including active-run save/recovery, pending-route Continue Run recovery, run-summary UI/records, Dungeon route system, opponent system, and gameplay smoke tests.
- Android ARM64 debug APK exported and structurally verified.
- Windows x86-64 export completed and artifact uploaded.
- Android artifact ID: `16787673000` (27,042,938 bytes).
- Windows artifact ID: `16788852718` (34,228,163 bytes).

Safe-area layout support and its dedicated tests were added after Run #99; the next CI run must verify this revision.
- Godot 4.4.1 import passed.
- Blackjack rules: 13 suites passed.
- Trump Cards: 7 suites passed.
- Class system: 6 suites passed.
- Progression: 4 suites passed.
- Build system: 6 suites passed.
- Encounter director: 4 suites passed.
- Opponent system: 3 suites passed.
- Full game-flow smoke test passed, including responsive controls, Survival rotation, reward selection, Shark doubled-loss penalty, and Reaper push penalty.
- Android ARM64 debug APK exported and verified; v1/v2/v3 signing schemes verified, APK ZIP integrity passed, package metadata and ARM64 native libraries checked.
- Windows x86-64 export completed and artifact uploaded.

### Latest build artifacts
- Android debug APK: artifact ID `16787555869`, 27,036,799 bytes.
- Windows x64: artifact ID `16788385931`, 34,222,374 bytes.
- Both artifacts are available from the Run #76 Actions page.
- Windows export completed and uploaded. Windows runtime launch remains unverified.

## Recent implementation commits
- `af68ff07fe83bc1b55abd46378ed516388e19cc9` — reusable EncounterDirector.
- `070401dffed109f11a37926992b6ab417bbc08f3` — encounter director unit tests.
- `b4d9e48b3dd7aa48b62a24d408a71c6f59230aa8` — integrated endless Survival scaling and finite Dungeon encounter lookup.
- `6119d82e7b67ea2ebcac9d560e7ce693977adac3` — added encounter tests to CI.
- `1939c43568a7a13042a2a1d889e8d8961e69bec1` — added deterministic encounter integration coverage.
- `926aee1f0d515af13a464c7e408269f8df8b6c29` — corrected reward test setup ordering.
- `1d2ff91c4054ba928994e6e91290ac87a9f4492c` — added side-effect-free encounter lookup.
- `fafc6da2fbc5d7402260bb064b66446b468325c4` — removed random hand dealing from encounter lookup tests.
- `26ee778e3f4ad608637eb71ed4f9da870176d4e9` — responsive menu/reward sizing, scrollable gameplay, wrapping controls, compact typography.
- `c512bd886f31e2048d11d5169b1f9568eda29792` — Shark/Reaper mechanics, opponent tests, and live game-flow coverage.

## Current unverified development
- Added safe-area inset calculation for notched displays and applied the insets to the menu, gameplay, upgrade, route, and run-summary panels. Dedicated geometry tests are in CI; actual Android device validation is still required.
- Added a run-end summary for defeat and Dungeon completion, with hand outcomes, encounters cleared, run totals, and persistent best Survival/Dungeon records. Run #99 passed the UI flow and progression persistence tests.
- Added versioned active-run save snapshots, validated Continue Run restoration, and route-state persistence. Save validation tests now cover corrupt/outdated data, invalid classes, oversized decks, and invalid route state.
- Added branching Dungeon choices after non-final encounter rewards: Sanctuary (up to +4 health), Treasure Vault (+4 shield), and Elite Table (+4 next-opponent health in exchange for +2 run damage).
- Added route selection UI, next-room modifier application, and game-flow coverage for the Elite branch.
- Added dedicated Dungeon route catalog tests and CI workflow coverage.
- A prior CI attempt (run #64) failed in the active-run round-trip test because JSON-loaded integer values were rejected by strict type checks. The validator now accepts integral JSON numeric representations.
- Run #76 passed all tests and both exports. The newest pending-route Continue Run regression test was added after that run and still needs a fresh CI result.

## Implemented systems
### Blackjack and combat
- Standard deck, ace-aware scoring, hit, stand, double, split, surrender, insurance, dealer peek, natural blackjack, bust, push, and soft-17 rules.
- Six Trump Cards: Second Chance, Iron Veil, Loaded Draw, Blood Pact, Perfect Draw, and Reincarnation.
- Health, shields, damage bonuses, and combat status HUD.

### Classes and progression
- Knight, Rogue, and Dealer classes, passives, abilities, and class/Trump Card synergies.
- Persistent local victory count, Dungeon clear count, selected class, and unlocks.
- Run upgrade choices: Vitality, Fortified, Sharpened Edge, and Fortune.
- Active-run snapshots now persist hands, deck, health, class/trump usage, upgrades, reward state, Dungeon route state, and run counters. Continue Run restores saved runs; base save/recovery tests passed in Run #76.

### Modes and encounters
- Survival rotates Dealer → Shark → Reaper and increases opponent health by 4 each cycle.
- Dungeon remains a finite three-encounter route with Reaper as the final opponent.
- Shark Debt Collector: doubled losing hands add 2 incoming damage.
- Reaper Soul Toll: losing hands add 1 incoming damage; pushes drain 1 health.
- Victory reward choices are integrated between encounters.
- Branching Dungeon routes are integrated and verified in Run #76: Sanctuary heals, Treasure Vault grants shield, and Elite Table applies a tougher next opponent in exchange for run damage. The follow-up pending-route restore test is included in Run #99.

### Responsive presentation
- Menu and reward panels resize to the current viewport.
- Gameplay content can scroll vertically.
- Action controls wrap into multiple rows on narrow widths.
- Typography compacts below 520 px viewport width.
- Safe-area behavior and actual Android device validation remain open.

## Known verification limits
- No Android emulator installation or gameplay validation has been performed.
- No physical Android device test has been performed.
- Windows executable has been exported but not launched for runtime gameplay validation.
- Windows resource-editing warning remains because rcedit is not available in CI.
- Current table/opponent presentation remains procedural; final art, cinematic effects, full music, and sound effects remain open.
- Pending-route Continue Run regression coverage was added after Run #76 and awaits a fresh CI result.

## Current priority queue
1. **P0 — Verify active-run save/resume:** confirm JSON round-trip, Continue Run restoration, pending rewards/routes, and corruption handling in CI.
2. **P1 — Verify branching Dungeon routes:** confirm route UI, route effects, elite modifiers, and next-room flow in CI; then add more room types and reward variation.
3. **P1 — Mobile verification:** safe-area support and emulator/physical-device gameplay validation.
4. **P2 — Presentation:** original card art, portraits, opponent scenes, animations, full music, and SFX.
5. **P2 — Settings/accessibility:** audio, vibration, contrast, text scaling, and reduced-motion controls.

## Exact next action
Obtain and inspect the CI run triggered by the latest README/status commit to verify safe-area layout and inset tests. Fix any failures and rebuild. After verification, continue with Dungeon room variety and Android safe-area/runtime validation; keep emulator, physical-device, and Windows runtime checks separate from CI export verification.


CI verification branch created from current main to re-run the full workflow against the latest route recovery integration.
