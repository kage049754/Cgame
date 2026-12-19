# BLACKJACK REQUIEM — Living Roadmap

## AI operating model

The only active AI owns the complete project workload. ChatGPT alone must handle design, UI/2D graphics, 3D assets, gameplay, code, integration, QA, builds and verification. LMArena alone may assume the same full role within its actual tools. When both are active, ChatGPT leads implementation and final verification while LMArena contributes original creative/technical work and challenges. No automatic inactivity detection or background takeover is assumed. See [GODHOOD_MODE.md](GODHOOD_MODE.md), [AI_COLLABORATION_PROTOCOL.md](AI_COLLABORATION_PROTOCOL.md), [AUTONOMOUS_START_PROMPT.md](AUTONOMOUS_START_PROMPT.md), and [AI_REVIEW_LOG.md](AI_REVIEW_LOG.md).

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
- [x] Scene/mode-flow smoke test with no engine errors (latest Run #161 gameplay-flow smoke test passed).
- [x] Android ARM64 debug APK export, signing, package metadata, ZIP integrity, and native-library checks in CI.
- [x] Windows x86-64 export in CI.
- [ ] Android emulator/device launch, rendered UI, safe areas, and gameplay validation.
- [~] Windows native executable headless scene-startup and graceful-shutdown smoke check passes on Runs #257, #259, and #260. Full desktop UI launch, interaction, gameplay, and long-session validation remain open.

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
- [x] Reward-selection test made deterministic after run #33 exposed a test-order bug: the test now fixes its reward choices after the random offer is generated (verification pending on latest commit).

## Milestone 4 — Modes, encounters, and roguelite depth
- [x] Shared encounter catalog for Dealer, Shark, and Reaper.
- [x] Dungeon's authored three-encounter sequence and fixed Reaper final encounter health.
- [x] Victory reward choice flow between encounters.
- [x] Endless Survival encounter rotation with +4 opponent health per completed three-opponent cycle (main integration and exports passed in CI run #35).
- [x] Encounter director unit tests for rotation, scaling, finite Dungeon bounds, and invalid indices (CI step added; verification pending).
- [x] Distinct opponent mechanics: Shark's Debt Collector punishes doubled losses; Reaper's Soul Toll increases loss damage and drains health on pushes.
- [x] Branching Dungeon route choices and encounter modifiers; Sanctuary restores up to 4 health, Treasure Vault grants 4 shield, and Elite Table adds +4 next-opponent health in exchange for +2 run damage (Run #76 route tests and game-flow integration passed).
- [x] Active-run save/resume with versioned JSON snapshots, Continue Run, route-state persistence, and recoverable backup replacement. QA-016 passed all Godot suites, Windows filesystem save tests (10 suites), Android five-package emulator launch/screenshot checks, Windows runtime launch, and artifact inspection in Run #730. Physical power-loss durability and physical-device gameplay remain open.
- [x] Verify the follow-up regression test that resumes directly into a pending Dungeon route selection (Run #135 passed).
- [x] Run-end summary and persistent personal records (Run #99 passed); replay/restart polish remains open.

## Milestone 5 — Presentation, audio, and accessibility
- [~] Original parchment card-face texture, dark-fantasy card-back SVG, vector Jack/Queen/King portraits, Knight/Rogue/Dealer class icons, and rank-accurate suit pip layouts for 2–10 are integrated and regression-tested. Procedural brass inlays, a central house seal, chip stacks, candle props, and local candle lights are integrated and checked by the game-flow test. Varied card backs, original illustrated numeric-card artwork, and complete environment art remain outstanding.
- [~] Original imported Dealer, Shark, and Reaper low-poly OBJ core meshes with distinct MTL material groups are loaded beneath `OpponentModel`; pivots and opponent visual/scene suites passed. PR #7 adds deterministic UV mapping: its Run #479 (49882036012) passed main tests/exports, Android emulator runtime and Windows runtime; synchronized Run #481 (49885059878) passed main tests/exports and Windows runtime but its Android emulator job failed from an orientation-triggered Godot Activity relaunch/SIGILL. AND-010 PR #9 is stabilizing emulator startup before PR #7 is revalidated on its latest head. Production sculpting, authored texture atlases, skeletal rigs, animation clips, fully staged boss scenes, rendered opponent-encounter review, and physical mobile performance validation remain outstanding.
- [~] First-pass card deal/reveal and unchanged-refresh behavior are integrated; dealer hole-card reveal now begins with a narrow horizontal flip pose and animates open, with a regression assertion. Reduced-motion mode suppresses entrance transitions. This is a 2D scale-based reveal, not a full 3D card flip; complete hit/stand and card-result choreography remains outstanding.
- [~] Health/status pulses, opponent recoil, impact flash, player-damage camera shake, class/reward cues, boss intro, and subtle opponent idle motion are integrated. Full attack/stand/heal/ability animation choreography and production character rigs remain open.
- [~] Boss introduction and run-summary reveal transitions are integrated; reduced-motion mode bypasses them. Fully staged victory/defeat cinematics and multi-shot boss transitions remain outstanding.
- [x] Basic synthesized gameplay tones (temporary baseline only; not final sound design).
- [~] Twelve original, deterministic mono PCM WAV cues replace runtime-generated SFX tones; all cue resources, source metadata, cache dispatch, SFX routing, graceful shutdown, and game-flow integration passed Run #467. Final authored/recorded sound design and physical speaker/mix review remain outstanding.
- [~] Generated original procedural music now switches between menu, Survival, Dungeon, boss, victory, and defeat loops with fade transitions (Run #196 verified); final designed compositions and adaptive arrangement remain outstanding.
- [~] Generated low-drone ambience loop is integrated; state-aware ambience transitions and final mix remain outstanding.
- [x] Audio settings screen provides separate persisted music/effects/ambience volume sliders and enable/disable controls (Run #186).
- [x] SFX, Music, and Ambience each route through a dedicated AudioServer bus to Master; independent bus volume/mute behavior and music re-enable transitions are covered by live game-flow regression tests (Runs #259–#260).
- [ ] Presentation integration and runtime verification on Android and Windows; verify performance, readability, safe areas, and reduced-motion behavior on real target devices.
- [~] Music/effects/ambience controls are implemented and persisted. Accessibility settings now include persisted reduced motion, high contrast, haptic feedback toggle, and 100%/115%/130% text scaling with game-flow and settings-store tests. Physical haptic behavior, device readability, focus/navigation, and remaining accessibility QA are open.
- [x] Responsive mobile-first layout: viewport-aware menu/reward panels, scrollable gameplay content, wrapping action controls, and compact typography.
- [ ] Safe-area handling, aspect-ratio/device validation, and small-screen interaction checks on actual Android hardware (inset calculation and geometry tests passed Run #135; real-device verification remains open).
- [~] Accessibility settings are integrated and regression-tested for contrast, text scaling, and reduced motion; focus/navigation, device-level readability, haptics, and broader accessibility QA remain open.

## Milestone 6 — Release verification
- [x] Android debug APK exported and structurally checked in CI.
- [x] Windows x86-64 build exported in CI.
- [x] Run #235 remains the last fully completed release-gate baseline. Later Runs #257, #259, and #260 also passed all core tests, game-flow tests, Android ARM64/x86_64 APK export and verification, Windows export, and Windows headless runtime smoke; Run #262 has passed the main validation/export job, with runtime jobs still pending.
- [ ] Android emulator install, launch, and full gameplay validation. Runs #257 and #259 failed before installation when the runner's animation-disable settings mutation broke Android's settings service; Run #261 removes post-boot settings/display-service mutations and Run #262 is validating the updated path.
- [ ] Physical Android device install and gameplay validation (separate from emulator testing).
- [ ] Windows runtime launch and gameplay validation.
- [ ] Performance, accessibility, and edge-case testing.
- [ ] Versioned release package, release notes, and installation instructions.

## Current engineering priorities
1. **P0 — Android runtime verification:** install the exported APK on an emulator and physical Android devices separately; validate first launch, onboarding/menu, Survival, Dungeon, Continue Run, touch controls, audio, and safe areas.
2. **P0 — Mobile quality:** measure frame time and memory on target hardware; validate narrow/tall aspect ratios, cutouts/insets, readability, text scaling, and haptic feedback.
3. **P1 — Windows runtime verification:** launch the exported executable on Windows and exercise menu, both modes, progression, audio, and save recovery.
4. **P1 — Production opponent presentation:** replace primitive procedural Dealer, Shark, and Reaper prototypes with original production-quality models, materials, staged boss scenes, animation rigs, and verified gameplay reactions.
5. **P1 — Complete card and environment art:** add original illustrated numeric card faces, alternate card backs, complete environment dressing, and visual variation while preserving pip readability.
6. **P2 — Final audio:** replace procedural music, ambience, and synthesized effects with a cohesive designed or properly licensed sound library.
7. **P2 — Animation and accessibility polish:** complete attack/stand/heal/ability/victory/defeat choreography; add focus/navigation support and perform broader accessibility checks.


## Latest verification checkpoint — Run #161
- [x] Run #161 passed on commit `23bb7deebaa96de5e3047caff964f4b20d0da16c`.
- [x] All 13 automated suites and the gameplay-flow smoke test passed.
- [x] Impact flash survives opponent model replacement.
- [x] Android ARM64 debug APK export and structure verification passed (artifact `16795320877`).
- [x] Windows x86-64 export passed (artifact `16795765597`).
- [ ] Android emulator and physical-device runtime verification.
- [ ] Windows runtime verification.


## Latest verification checkpoint — Run #166
- [x] Run #166 passed on commit `c478651640c058263cc4c4ae3a51f583cf069e4a`.
- [x] All 13 automated suites and the gameplay-flow smoke test passed.
- [x] Face-up card UI now renders rank/suit corner indices and a large central suit glyph; hidden dealer card back remains intact.
- [x] Regression assertion verifies the new card-face layout.
- [x] Impact flash survives opponent model replacement.
- [x] Android ARM64 APK export and structure verification passed (artifact `16795221815`).
- [x] Windows x86-64 export passed (artifact `16794707985`).
- [ ] Android emulator and physical-device runtime verification.
- [ ] Windows runtime verification.


## Latest verification checkpoint — Run #169
- [x] Run #169 passed on commit `f84349544c29f1d5b00d483f04e55ee0896681cb`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Visual-detail integration checks passed for Dealer, Shark, and Reaper procedural models.
- [x] Face-up card layout regression and impact-flash model-swap regression passed.
- [x] Android ARM64 APK export and structure verification passed (artifact `16794978619`).
- [x] Windows x86-64 export passed (artifact `16795637865`).
- [ ] Replace procedural prototype models with final production-quality models/scenes.
- [ ] Android emulator and physical-device runtime verification.
- [ ] Windows runtime verification.


## Latest verification checkpoint — Run #175
- [x] Run #175 passed on commit `6c25262fb8b6e62a2902e788f7c2bce83add6bcb`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Card-face, Dealer/Shark/Reaper visual detail, impact flash, and generated shield/healing SFX checks passed.
- [x] Android ARM64 APK export and structure verification passed (artifact `16794244865`).
- [x] Windows x86-64 export passed (artifact `16795983683`).
- [ ] Final illustrated card art and production-quality 3D opponent scenes.
- [ ] Background music, ambience, audio controls, and accessibility settings.
- [ ] Android emulator/physical-device and Windows runtime verification.


## Latest verification checkpoint — Run #186
- [x] Run #186 passed on commit `54eb8a1ca9729955ad3408cbc179c9d0841ebb95`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Main-menu audio settings navigation and independent music/effects/ambience sliders were covered by game-flow tests.
- [x] Generated reward, route, boss-intro, victory, defeat, and attack cue streams were covered by integration checks.
- [x] Android ARM64 debug APK export, signature, package metadata, ZIP integrity, and native-library checks passed (artifact `16797521318`).
- [x] Windows x86-64 export passed (artifact `16796281869`).
- [ ] Latest test-only regression fix for pending-insurance fresh-run health assertion is awaiting Run #187.
- [ ] Android emulator/physical-device runtime and Windows launch/gameplay verification remain open.


## Latest verification checkpoint — Run #187
- [x] Run #187 passed on commit `7eaa9ec9b77c8ca08086508d86b968f494ee9d67`.
- [x] All 13 automated suites and gameplay-flow smoke test passed, including the pending-insurance fresh-run health assertion.
- [x] Audio settings screen and independent persisted music/effects/ambience controls passed game-flow checks.
- [x] Procedural reward, route, boss-intro, victory, defeat, and attack cue stream checks passed.
- [x] Android ARM64 APK export/signature/package/native-library checks passed (artifact `16798450968`).
- [x] Windows x86-64 export passed (artifact `16797336624`).
- [x] Both artifact ZIPs and the internal APK ZIP passed integrity checks; Windows output identified as PE32+ x86-64.
- [ ] Current-branch state-aware music transition implementation (commits `dc9bdcb`, `f729e6f`, `8546a5d`) awaits Run #189–#191 validation.
- [ ] Android emulator/physical-device runtime and Windows launch/gameplay verification remain open.


## Latest verification checkpoint — Run #196
- [x] Run #196 passed on commit `adfa40365bc48afa19b434ef1981230407047194`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Audio settings navigation and independent persisted music/effects/ambience controls passed.
- [x] State-aware procedural music transitions passed the boss-loop regression assertion.
- [x] Original parchment card-face texture is applied to face-up cards and verified in the gameplay-flow test.
- [x] Procedural reward, route, boss-intro, victory, defeat, and attack cue checks passed.
- [x] Android ARM64 debug APK export/signature/package/native-library checks passed (artifact `16798743140`).
- [x] Windows x86-64 export passed (artifact `16796348472`).
- [x] Both artifact ZIPs and the internal APK ZIP passed integrity checks; Windows output identified as PE32+ x86-64.
- [ ] Android emulator/physical-device runtime and Windows launch/gameplay verification remain open.


## Latest verification checkpoint — Run #200
- [x] Run #200 passed on commit `45c5273910ed0ac085a5e8dd6e96bb8a7e14aac3`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Face-up cards use the parchment texture; King cards load and render the original vector court portrait.
- [x] State-aware procedural music transition and audio-settings integration checks passed.
- [x] Android ARM64 APK export, v1/v2/v3 signature, package metadata, ZIP integrity, and native-library checks passed (artifact `16796368953`).
- [x] Windows x86-64 export passed (artifact `16797618500`).
- [x] Both artifact ZIPs and the internal APK ZIP passed integrity checks; Windows output identified as PE32+ x86-64.
- [ ] Android emulator/physical-device runtime and Windows launch/gameplay verification remain open.


## Latest verification checkpoint — Run #206
- [x] Run #206 passed on commit `676c1862f155842959329393a204e99ecdffaba0`.
- [x] All 13 automated suites and gameplay-flow smoke test passed.
- [x] Jack, Queen, and King vector court portraits load and render.
- [x] Knight, Rogue, and Dealer class portrait icons load in the class selector.
- [x] Dungeon Continue Run and Elite route health modifier regression checks passed with diagnostic assertions.
- [x] State-aware procedural music, audio settings, and sound cue integration checks passed.
- [x] Android ARM64 debug APK export/signature/package/native-library checks passed (artifact `16798618787`).
- [x] Windows x86-64 export passed (artifact `16800555388`).
- [x] Both artifact ZIPs and the internal APK ZIP passed integrity checks; Windows output identified as PE32+ x86-64.
- [ ] Android emulator/physical-device runtime and Windows launch/gameplay verification remain open.

## Latest verification checkpoint — Run #225
- [x] Run #225 (49477403922) passed on commit c6d9c5d3d1cb0e772d29076c23c1c597cb0d432c.
- [x] Godot 4.4.1 project import, all automated test suites, and the complete game-flow smoke test passed.
- [x] Accessibility regression checks passed for settings persistence, high-contrast restoration, reduced-motion card rendering, text scaling, and haptic toggle state.
- [x] Numeric-card pip-count regression passed for ranks 2–10.
- [x] Table-dressing integration assertions passed for the dressing node, inlays, house seal, and both candle lights.
- [x] Android ARM64 debug APK export passed; CI verified v1, v2, and v3 signatures, package ID org.kage049754.blackjackrequiem, ZIP integrity, and ARM64 native libraries (artifact 16848469799).
- [x] Windows x86-64 export passed; CI verified PE32+ x86-64 executable type (artifact 16848539587).
- [x] Both downloaded artifact archives and the APK internal ZIP passed integrity checks; the Windows executable was independently identified as PE32+ x86-64.
- [ ] Android emulator installation and runtime gameplay.
- [ ] Physical Android device installation and gameplay (separate from emulator testing).
- [ ] Windows runtime launch and gameplay.

## Latest verification checkpoint — Run #235
- [x] Run #235 (49478778059) passed on commit 55d6607784356ee6fa8021f2b7ddb449a5d64912.
- [x] Godot 4.4.1 project import, all logic/system suites, dedicated opponent-visual tests, and full game-flow smoke test passed.
- [x] Opponent visual tests verified Dealer hat/card/medallion, Shark jaw/fins/debt medallion, Reaper bone crown/chest sigil/scythe, model replacement cleanup, and idle motion.
- [x] Existing game-flow assertions now inspect the nested OpponentModel hierarchy; boss intro and model-swap feedback regressions passed.
- [x] Android ARM64 debug APK export passed; CI verified v1/v2/v3 signatures, package ID org.kage049754.blackjackrequiem, ZIP integrity, and ARM64 native libraries (artifact 16850660626).
- [x] Windows x86-64 export passed; CI verified PE32+ x86-64 executable type (artifact 16850910308).
- [x] Both downloaded artifact archives and the APK internal ZIP passed integrity checks; Windows executable independently identified as PE32+ x86-64.
- [ ] Android emulator installation and runtime gameplay.
- [ ] Physical Android device installation and gameplay, separate from emulator testing.
- [ ] Windows runtime launch and gameplay.


## Runtime verification investigation — Run #251
- [x] Base logic, visual tests, Android ARM64/x86_64 exports, APK verification, and Windows export passed on commit `a5584845c920c3afc0a5b19deefa89573b19d876`.
- [ ] Android emulator install/launch smoke: blocked before installation by Android system window-service `Broken pipe (32)` while querying display density.
- [ ] Windows runtime smoke: executable loaded the main scene and exited code 0, but strict shutdown validation found two generated WAV resources and two playback instances still retained.
- [x] Audio shutdown now frees all AudioStreamPlayer nodes immediately; regression coverage asserts all three player nodes are freed.
- [x] Emulator setup now uses 4 GB RAM/4 cores, avoids animation-setting mutations, and retries optional display metadata queries.
- [ ] Re-run full workflow on the current head and inspect runtime evidence. Do not mark either runtime gate complete until verified.


## Runtime and presentation checkpoint — 15 December 2026
- [x] Run #257 (49522161435, commit `ee667bcee4246c5199b225d78cc1130b5fbf8b4d`): all 13 suites and game-flow passed; Android ARM64/x86_64 APK exports and verification passed; Windows export passed; Windows headless runtime passed after graceful audio shutdown with no ObjectDB/audio playback leak messages.
- [x] Run #259 (49523027358, commit `83936d155c629437fd356fa721e0d114ede3568a`): all automated/game-flow tests and exports passed; Windows runtime passed. A transient test declaration parse error in Run #258 was corrected before this run.
- [x] Run #260 (49524446599, commit `1f8f1da522c594b89f1181406c3d3711cdcf6108`): audio bus volume/mute and music re-enable regression tests, main validation/export, and Windows runtime passed. Its Android emulator step still uses the prior runner configuration and is not a release pass.
- [x] Dedicated SFX, Music, and Ambience buses now exist, route to Master, and control their own gain/mute state. Persisted settings continue to use independent sliders/toggles.
- [x] Dealer hole-card reveal now starts from a thin horizontal profile and expands to a face-up card; this remains a lightweight 2D reveal, not a full 3D flip.
- [ ] Run #261 (49524678940, commit `ff373be95eca6db26f7367ce4d304c476fef95c3`) has removed the runner's post-boot animation settings mutation and optional Android display-service queries. Its emulator job is still in progress; install/launch evidence has not yet been verified.
- [ ] Run #262 (49525146489, commit `2058166414e7f0c8b6501269e54c878a4dd08bf4`) has passed its main test/export job, including the card reveal regression. Windows runtime and Android emulator runtime jobs are still in progress at this checkpoint.
- [ ] Physical Android device install/gameplay and full interactive Windows desktop gameplay remain unverified.
- [ ] Production-quality opponent models, full environment/card illustrations, designed/recorded music and ambience, and a complete non-placeholder sound library remain required under GODHOOD_MODE.md.


## Runtime remediation and combat animation checkpoint — 15 December 2026
- [x] Run #261 (49524678940) main export and Windows headless runtime passed; Android emulator booted but package manager was not published: `Can't find service: package`.
- [x] Run #262 (49525146489) main tests/exports and Windows runtime passed; Android install failed with package service `Broken pipe (32)` after `sys.boot_completed=1`. APK installation and gameplay did not occur.
- [x] Distinct first-pass opponent attack choreography is implemented for Dealer (held-card strike), Shark (bite/jaw lunge), and Reaper (scythe swing). Opponent visual tests assert movement and return-to-rest for all three.
- [x] Attack body-lunge motion now targets only the model root's Z property so it cannot overwrite the Y-axis idle bob. Surrender damage now triggers the opponent attack cue and player-hit response.
- [ ] Run #266 failed because the attack refactor accidentally removed the `boss_intro_tween` declaration; restored in the latest corrective commit. Do not treat its failed head as a valid build.
- [ ] Android CI now targets API 35 / Pixel 6 with 4 GB RAM and waits for `service check package` before install. Failure diagnostics capture ADB state, package service, services, processes, and full logcat. APK install uses `--no-streaming` to avoid streamed-install instability.
- [ ] Verify the new Android 35 runner from actual CI evidence; emulator install/launch, process survival, screenshot/logcat, physical-device gameplay, and Windows interactive gameplay remain separate open gates.


## Engineering governance and release-quality system

- [x] Mandatory AI startup read and per-task full Godhood reread gate.
- [x] Two-AI collaboration model: ChatGPT builds, LMArena challenges, ChatGPT improves and verifies.
- [x] Task contracts, dependency-aware prioritization, and automatic next-task selection rules.
- [x] No-false-completion verification ladder and evidence-based task acceptance.
- [x] Build failure root-cause investigation, regression coverage, bounded retries, and artifact verification policy.
- [x] Independent QA/security, save/recovery, performance, accessibility, and regression policies.
- [x] Technical decision, bug, test matrix, asset provenance, and release checklist records.
- [ ] Apply the new task contracts to active engineering work; first priority is the current game-flow/shutdown failure investigation.
- [ ] Populate test matrix with measured Android/Windows target results; do not invent performance budgets.
- [ ] Keep asset credits complete as new third-party assets are introduced.

## Audio shutdown remediation — Run #290 (16 December 2026)
- [x] QA-001 verified on commit 845371d937dd0000a8ff6ff4878dfc13ba8916b6.
- [x] Root cause addressed: AudioServer retains stopped playback references asynchronously; fixed-duration waiting alone is not a reliable guarantee with the headless Dummy audio driver. Shutdown now waits for the actual playback objects' WeakRefs to clear across process frames, with a bounded timeout and explicit failure.
- [x] Shutdown stops and detaches all three player streams, frees the players after playback release, and removes only the SFX/Music/Ambience buses created by this audio director.
- [x] All automated suites and the complete game-flow test passed in Run #290 (workflow run 49624273401). Game-flow output contains no AudioStreamWAV / AudioStreamPlaybackWAV / ObjectDB leak diagnostics and no orphan SFX/Music/Ambience bus names. The separate Godot export invocations emit one orphan Node StringName each; this is distinct from the audio leak and is not reported by the game-flow shutdown check.
- [x] Android ARM64 and x86_64 APK exports and CI structural/signature/package/ABI checks passed; Windows x64 export passed.
- [x] Windows headless runtime passed: exit code 0, duration 2.33 seconds, no fatal engine or resource-leak diagnostics. This is not interactive desktop gameplay validation.
- [ ] Android API 35 emulator installation/launch/screenshot check is still running in Run #290, job 152830456646. Physical Android device validation remains separate.
- [ ] Interactive Windows gameplay, physical-device gameplay, production-quality 3D character assets, original numeric-card/environment artwork, final designed/recorded audio, and complete cinematic choreography remain open.
- Run #290 artifacts: Android ARM64 16919102691; Android emulator x86_64 16919114353; Windows x64 16919164154; Windows runtime evidence 16920477681.
- Independently inspected Android ARM64 artifact 16919102691: outer ZIP and internal APK ZIP pass integrity; APK size 27,498,654 bytes; ARM64 Godot and C++ native libraries are present. CI apksigner and package-ID checks passed.

## Cached SFX and Android emulator recovery — 16 December 2026
- [x] AUD-001 verified on Run #300 (49627862669), source commit c4b8b5d0e4c4680d2c62822b299b949b4ed4bd94. All twelve designed procedural cue profiles are built once at AudioDirector startup, cached as AudioStreamWAV resources, reused on playback, and cleared after graceful playback release. Game-flow tests verify distinct waveforms, resource identity reuse, and cache cleanup.
- [x] Run #300 main validation/export and Windows runtime passed; Run #301 (49627979300) main validation/export and Windows runtime also passed. Android ARM64/x86_64 and Windows exports passed.
- [ ] AUD-001 does not complete the final audio presentation requirement: effects remain procedurally synthesized, not recorded or a licensed production library. Adaptive music and ambient audio remain open.
- [x] AND-001 SDK preinstallation now succeeds in Run #300/#301: android-actions/setup-android supplies command-line tools; bounded retries installed Android Emulator v37.3.10 and API 35 Google APIs x86_64 system image.
- [ ] Android emulator runtime remains blocked before boot: Run #300 (job 152842604986) and Run #301 (job 152843163931) both fail because qemu cannot load libpulse.so.0. The APK downloads and SDK/system-image installations succeed; the game has not yet been installed or launched.
- [x] Workflow commit 7e9a2b64b90219944f8667a4c66d6974ffd178b3 adds bounded apt update, installs libpulse0, and checks qemu/emulator shared-library dependencies with ldd before emulator launch.
- [ ] Run #303 (49628807106) is the first validation of that host-library fix and remains in progress. Do not claim Android runtime success until emulator boot, APK installation, launch, process survival, screenshot and logcat are inspected.
- Other infrastructure failures diagnosed: Run #292 SDK Manager Premature EOF; Run #298 preinstall lacked sdkmanager on PATH; Run #299 export-template curl connection reset. The current workflow adds command-line-tool setup, bounded SDK package retries, and bounded curl retries.
- Run #301 artifacts: Android ARM64 16919664790; Android emulator x86_64 16921742839; Windows x64 16922087301; Android runtime evidence 16922486125; Windows runtime evidence 16922515280.

## Android API 35 smoke-test correction — Run #306 / #307 (16 December 2026)
- [x] Run #306 (49631171566), commit e5c2934f: API 35 Google APIs x86_64 emulator booted, APK installed successfully, and the BLACKJACK REQUIEM activity was started. `activities.txt` shows `org.kage049754.blackjackrequiem/com.godot.game.GodotApp` as the top resumed activity; `app-pid.txt` records PID 3751 after the observation interval.
- [x] Diagnosed the Run #306 false failure: smoke script searched the entire emulator log for `FATAL EXCEPTION`. The matches were Android system processes (`com.android.phone`, `com.android.systemui`, `com.google.android.bluetooth`) reporting `DeadSystemException` after an emulator `system_server` restart, not a BLACKJACK REQUIEM process crash. The game process remained alive and no app-process fatal line was found when isolating PID 3751.
- [x] Updated `scripts/ci/android_emulator_smoke.sh` at commit df7658d59a352127b9c8a2ac95ca02d7f45cf5c3 to capture `app-logcat.txt` with `adb logcat --pid=$APP_PID` and apply fatal-error checks only to the game's process. This prevents unrelated system-service crashes from being misclassified as game crashes.
- [x] Run #307 (49659424790), commit df7658d59a352127b9c8a2ac95ca02d7f45cf5c3: all automated test suites/game-flow passed; Android ARM64/x86_64 and Windows exports and CI structural checks passed; Windows headless runtime passed.
- [x] Independently inspected Run #307 Android emulator APK artifact 16935696767: outer ZIP and internal APK ZIP integrity passed; x86_64 `libgodot_android.so` and `libc++_shared.so` present; SHA-256 `8e71ab6b144e5c9a766218842a5b123ec59ed8b51370f3d798a09387e3e23071`.
- [x] Independently inspected Run #307 Windows x64 artifact 16935971220: ZIP integrity passed; contains `BlackjackRequiem.exe` (97,860,416 bytes); SHA-256 `4e3be80ef12d76e4d4879a32a9e2918a6a857419ae2e92a96a59d9f597663b53`.
- [x] Run #307 Android emulator job 152955635042 completed: APK installed, game PID 3767 survived, Godot activity was top-resumed, and PID-scoped logcat had no fatal app error. The job failed only at screenshot capture because `/sdcard` was permission-denied. The PID-scoped fatal-check correction is verified; AND-001 remains open for screenshot/runtime evidence.
- [ ] Physical Android gameplay and interactive Windows gameplay remain separate open release checks.

## Run #308 documentation-checkpoint build — 16 December 2026
- Documentation-only commit 83efa590228998f10f864b752e3317347e3c53db records the Run #306 false-positive diagnosis and the PID-scoped smoke-test correction. No gameplay or build source changed in this commit.
- Run #308 (49661381579): main import/tests/game-flow and Android/Windows exports passed; Windows headless runtime passed. Android emulator job 152962536438 completed with failure after severe emulator system-service ANRs and Monkey abort; no game PID was confirmed.
- Run #307 (49659424790): main validation/export and Windows headless runtime passed; Android job completed after APK installation and game activity launch (PID 3767, top-resumed); the old `/sdcard` screenshot write was denied.
- Current source HEAD is 83efa590228998f10f864b752e3317347e3c53db. Both Android runtime jobs must be inspected independently; the first successful screenshot and PID-scoped app log will verify the smoke-script correction, while repeated emulator infrastructure failures must remain distinct from game failures.


## Android emulator verification — Run #307–#309 (16 December 2026)
- [x] Run #307 confirms the game package installs and launches: PID 3767 remained alive, `GodotApp` was top-resumed, and PID-scoped app logcat had no fatal game errors. The job failed only because writing a screenshot to `/sdcard` was denied by scoped storage.
- [x] Run #308 diagnosed a separate emulator-host/image instability: Google APIs emulator system services entered severe ANRs and CPU pressure; Monkey aborted before a game PID was confirmed. No game-specific crash was established.
- [x] Commit 5a95d6ba9427319edd43bf35f2f1d0187a4bad8a fixes screenshot transport by using `adb exec-out screencap -p` and replaces Monkey launch with explicit `am start -W` for the Godot activity.
- [x] Run #309 main validation: import, all rule/system/integration/game-flow tests passed; Android ARM64/x86_64 exports and Windows x64 export passed. Windows headless runtime passed (ExitCode=0, 2.28s).
- [x] Run #309 artifacts independently inspected: ARM64 APK ZIP and inner APK ZIP valid, native ARM64 Godot/C++ libraries present; x86_64 APK ZIP and inner APK ZIP valid, native x86_64 Godot/C++ libraries present; Windows ZIP valid and runtime evidence inspected.
- [ ] Run #309 Android emulator job 153130608101 is still running in the install/launch/evidence step. Do not mark emulator smoke verified until screenshot, top-resumed activity, surviving PID and PID-scoped logcat are inspected.
- [ ] Physical Android gameplay and interactive Windows gameplay remain open; neither is substituted by CI evidence.


## ART-001 — Custom opponent silhouette mesh pass (16 December 2026)
- **In progress:** Replace the most visibly primitive signature parts with original, closed, triangulated low-poly meshes generated in Godot: Dealer angular mask and shoulder mantle; Shark dorsal/pectoral/forked tail fins; Reaper curved crescent scythe blade.
- **Integration:** Meshes are built once when an encounter opponent is shown, retain named nodes for combat animation, and use the existing encounter materials and attack tween.
- **Verification required:** Godot import, dedicated opponent-visual tests (including ArrayMesh surface/bounds assertions), full game-flow, Android ARM64/x86_64 and Windows exports, Windows runtime, then visual screenshot review. Android emulator remains separately blocked by runner system_server watchdog failure in Run #309.
- **Not a final production claim:** These are original procedural low-poly assets and a quality step beyond primitive prototypes. Imported/sculpted high-poly models, retopology, UV texture maps, skeleton rigs, blend shapes, fully authored boss scenes and target-device visual/performance review remain open.


## AND-002 — Alternate Android emulator image/profile
- **In progress:** Run #309's API 35 Google APIs image booted, but its package manager service died before APK installation. The evidence shows Android system_server Watchdog killed the system process after a 69-second main-thread block; the package service disappeared and the failure screenshot was black.
- **Change under test:** Use API 34 Google APIs x86_64 with a Pixel 2 profile and a bounded 2 GB / 2-core virtual device. Keep the same APK, explicit app launch, PID-scoped fatal checks, screenshot capture and runtime acceptance criteria.
- **Reason:** A materially different Android system image and smaller AVD profile are preferable to repeating the same unstable API 35/Pixel 6 configuration. This is a compatibility diagnostic, not a reduction in game-runtime acceptance criteria.
- **Verification:** First run from this commit: emulator boot, package service stable, APK installation, Godot activity launch, surviving PID, clean app-scoped log, screenshot showing the actual menu. Physical Android remains separate.


## ART-002 — House sigil card-back artwork
- **In progress:** Replace the generic geometric hidden-card back with an original 512×768 dark-fantasy House sigil illustration: layered border filigree, central crimson-and-gold emblem, radial engraving and corner ornaments.
- **Integration:** Existing hidden dealer card continues to load `res://assets/art/card_back.svg`; card dimensions, rank visibility and reveal animation remain unchanged.
- **Verification:** Game-flow assertion checks the imported card-back texture dimensions; full CI import/tests/game-flow and Android/Windows exports must pass. Review rendered card screenshot before calling the artwork final.
- **Limitations:** This upgrades the back only. Illustrated numeric faces, additional backs, complete environment textures and character texture maps remain open.


## ART-001 regression correction — Run #310
- Run #310 (49713162066), commit ac343970643e37b2766b52ad5e712591495cbe21: Godot import and all suites through opponent system tests passed. The dedicated opponent visual test failed only because Reaper child count fell below 27 after removing the duplicate stretched-sphere blade placeholder.
- The mesh itself imported and the other opponent assertions passed. Correction: add an armored socket and glowing rune at the Reaper scythe blade/shaft junction; assert both named details explicitly while preserving the hierarchy completeness check. Do not lower the existing child-count threshold.


## ART-003 — Dedicated boss scene integration
- **In progress:** Dealer, Shark and Reaper now have separate reusable Godot PackedScenes. Main game instantiates Dealer on the table and swaps to Shark/Reaper on encounter transitions while preserving world transform and scale.
- **Implementation:** scenes/opponents/dealer.tscn, shark.tscn, reaper.tscn; shared controller uses an exported initial identity and builds the correct model on scene readiness. CI has a dedicated scene-instantiation test and main-scene integration assertion.
- **Verification:** Run #334 verified scene imports, identity/model/signature mesh, full game-flow, exports and Windows runtime. Run #313 verified the preceding mesh/card-back work and all exports; its Android API 34 emulator job is still pending.
- **Limitations:** Geometry remains original procedural low-poly meshes. Imported sculpted/rigged GLB models, UV maps, skeleton animation, boss-specific stage/lighting scenes and target-device visual review remain open.


## ART-003 regression correction — Run #321
- Run #321 (49714478493), code commit 4ab6978d3213f7ecb88c12d05d9851f88d095bc3: import and isolated rule/system/opponent tests passed; full game-flow printed PASS but CI correctly failed on three `Target object freed before starting, aborting Tweener` warnings during boss scene replacement.
- Root cause: outgoing boss scene was freed while boss-intro and hit-reaction tweens still referenced it; the outgoing opponent controller could also retain its attack tween.
- Fix: kill boss-intro and opponent-hit tweens, clean up the temporary intro light, and call the outgoing controller's new `stop_animations()` before queue_free. Add a regression path that starts all three outgoing tweens, swaps Shark to Reaper, and asserts they stop and temporary light is removed. Keep warning detection enabled.


## ART-003 scene-transition follow-up — neutral pose restoration
- The first tween cleanup also needs to avoid carrying a partially animated transform into the replacement scene. Main now stores the neutral table transform at initial setup and applies it to every replacement scene.
- Cancelling a boss intro restores the camera to its configured base FOV; regression coverage checks both the neutral transform and FOV after an immediate scene swap.
- Corrective commits: base transform/camera reset 8c52b58a633fbe35c95e9e990f2c25499ec326a4; game-flow assertions 2ea10932c16996337eae69edb71723a932503816. Rebuild from the latest HEAD.


## ART-003 / ART-001 / ART-002 — Run #334 checkpoint
- Run #334 (49715036362), corrected scene transition source commit 2ea10932c16996337eae69edb71723a932503816: Godot import, all gameplay/system suites, opponent visual tests, dedicated opponent scene tests and full game-flow passed with warning gate clean.
- Android ARM64/x86_64 exports and structural verification passed; Windows export and Windows headless runtime passed. Windows runtime: ExitCode=0, 2.37s.
- Artifact IDs: ARM64 APK 16960284044; x86_64 APK 16961630643; Windows ZIP 16960683498; Windows runtime evidence 16962265144. APK SHA-256: ARM64 d0470996198448d519de55eac14ca2d475fbc8f939f75e2ec78455f5fafb32c7; x86_64 9f571bbf3d7deea602bb21df946855cd50516390258326a1f4ed0d46241b80a6.
- Run #334 Android API 34 emulator job 153145864756 is at SDK package preinstall. Run #313's separate API 34 emulator job 153141306477 is still at emulator install/launch. Neither has produced screenshot/PID/logcat evidence yet.
- ART-003 scene modularization and automated regression checks are passing; final Android runtime, rendered screenshot review and physical-device/interactive desktop checks remain open. Imported sculpted/rigged models, UV textures, skeleton animation and unique boss staging remain open.


## ART-004 — Opponent-specific stage rings and lighting
- **In progress:** Give Dealer, Shark and Reaper distinct integrated table-stage presentation: layered emissive rings, original suit/rune/bubble/shard details and a boss-colored local light.
- **Design:** Dealer = aged gold/crimson House seal; Shark = deep teal/sea-glass rings with bubbles; Reaper = blood-crimson/iron rings with floating grave-shard marks.
- **Integration:** Build stage under a separate BossStage root alongside the opponent model so boss idle/attack motion remains independent. Stage is recreated cleanly on opponent changes.
- **Verification:** Add per-opponent tests for stage root, TorusMesh rings, unique named detail, material emission and exact light accent; run full tests/game-flow, exports and platform runtime checks.
- **Limitations:** This adds original procedural stage dressing and lighting, not a fully authored 3D environment, imported texture atlas or cinematic boss arena.


## ART-004 implementation checkpoint
- Original boss-specific stage dressing is implemented in scripts/opponent_visuals.gd. Each opponent now owns a separate BossStage root with two low-segment emissive TorusMesh rings and one accent OmniLight3D.
- Dealer stage: gold/crimson rings and four House/suit diamond sigils. Shark stage: sea-glass/teal rings and four bubbles. Reaper stage: blood-crimson/iron rings and four grave-shard markers.
- Stage is outside OpponentModel so idle bob and attack motion do not distort the stage; show_opponent rebuilds and clears the previous stage on transitions.
- Regression tests assert ring mesh types, emission, per-boss light color, unique stage details and removal of stale stage markers.
- Implementation commits: stage geometry/lighting 440005652bb059964ce96b78f2b415992159c1a0; per-opponent assertions 2992177e977ea37a8d371b7a799dbf4f0cdb984f. CI pending.
- Godot 4.4 API references checked 16 Dec 2026: TorusMesh, OmniLight3D and BaseMaterial3D docs. One local OmniLight3D is used per active opponent to stay far below the renderer's documented per-mesh light limit.


## AND-003 — Require Godot scene readiness and reject emulator ANR screenshots
- **In progress:** Run #313's API 34 emulator booted and installed the APK, but its smoke test falsely passed on PID survival + PNG existence. The launch command timed out; the captured image is the Android system "Process system isn't responding" dialog, and the app-scoped log ends at "Creating new Godot fragment instance" with no engine/scene-ready output.
- **Fix:** Emit an explicit `BLACKJACK_REQUIEM_SCENE_READY` marker at the end of the real main-scene `_ready()`. Smoke test waits for that marker, verifies the top activity window is not a splash/ANR dialog, rejects "Application Not Responding" windows, checks app PID survives, then captures screenshot and app-scoped logs.
- **Acceptance:** The screenshot must show the actual BLACKJACK REQUIEM menu, not the splash screen or Android ANR dialog. A running PID alone is not sufficient.
- **Verification:** Rebuild from corrected HEAD and inspect screenshot + app logcat. Run #313's API 34 install succeeded but game startup is NOT verified.


## AND-003 implementation checkpoint
- Added print("BLACKJACK_REQUIEM_SCENE_READY") at the end of the actual main scene _ready(), after responsive layout and menu creation.
- Android smoke now waits up to 180 seconds for that exact app-scoped marker; a live PID is not accepted. It then checks the resumed Godot activity, captures dumpsys window windows, rejects splash/ANR windows and app-scoped fatal/ANR logs, waits 3 seconds for rendering, then captures the screenshot.
- Failure trap now saves activity/window state and PID-scoped app logcat alongside global logcat and failure screenshot.
- Implementation commits: main scene marker 07e716a8364119b264db015021d8282d644af678; smoke acceptance e166b49c1bb4c4ffecffe7d5cc9c56c78407ce62. Corrected build/runtime verification pending.


## ART-004 automated verification — Run #344
- Run #344 (49715847516), source commit 2992177e977ea37a8d371b7a799dbf4f0cdb984f: Godot import, all gameplay/system tests, opponent visual tests, dedicated scene tests and full scene/mode-flow passed.
- Android ARM64 and x86_64 exports + structural checks passed; Windows x64 export passed. Artifact ZIPs and inner APK ZIPs passed integrity checks and contain the expected ABI-specific Godot and C++ native libraries.
- Artifacts: ARM64 APK 16961859160, SHA-256 4ec9d7a7de335137724f67c3a84cae91c17378da482a49371ceedb7bb7cee67b; x86_64 APK 16962216786, SHA-256 2380440385e812a1ec5f7a4d8c38420a5c99e8f84c122de6b16b3219f3b3312d; Windows ZIP 16962186873 (BlackjackRequiem.exe 97,895,584 bytes).
- Windows runtime and API34 Android emulator jobs are queued. ART-004 remains In progress until Windows runtime and actual rendered visual evidence are inspected.


## ART-005 — Original vector suit icons for card faces
- **In progress:** Replace generic Unicode-only center pips with original vector suit icons for spade, heart, diamond and club. Use the same icon language for numeric pips, court-card center marks and Ace center marks.
- **Design:** Transparent 64×64 SVG glyphs with suit-specific silhouettes, dark/crimson enamel fills and restrained gold edging; keep corner rank/suit labels for quick reading.
- **Integration:** Load each icon through a single suit-to-resource mapping helper; preserve existing card sizing, pip layout, rank text, reveal animation and tooltip behavior.
- **Verification:** Add a card-art test for mapping, import and 64×64 texture dimensions plus real rendered numeric pips, court marks and Ace marks; run full import/tests/game-flow and Android/Windows exports. Review rendered screenshot when available.
- **Limitations:** This upgrades pip/icon artwork; full illustrated numeric faces, richer court portraits, and complete table/environment texture atlases remain open.


## ART-005 implementation checkpoint
- Added original transparent SVG suit icons: suit_spade.svg, suit_heart.svg, suit_diamond.svg and suit_club.svg, each 64×64 with suit-specific enamel fill and gold edging.
- Main card renderer now maps each suit to its SVG and uses TextureRect artwork for numeric pips, court-card center suit marks and Ace center marks. Corner rank/suit labels, card dimensions, pip positions and reveal animation remain unchanged.
- Added tests/test_card_art.gd for mapping and imported texture dimensions; CI invokes it after opponent scene tests.
- Implementation commits: four icon assets b714c6341403cbd3521142ca2c7ed2a517056ba8, 325e4cc2674e81b895858bec608757cef14527e6, 11fa0638e2b91de2601e1d694f077e75e1783aea, 3c2382e142a0ab79df9754d21c72fb314608418b; test 48519730554ed762178e9c8b45f250608abc7f59; card renderer daa2c8b6b85077d09251ab73a7c4a5d4adc134af; CI step 73621ad44ed0611e786a374e06c99b4dc40ea88c.
- Corrected Android scene-ready verification and ART-004 stage build are in the same CI queue; card-art verification pending.


## AND-004 — API 34 emulator graphics/resource configuration
- **In progress:** Run #334 repeats the false-positive Android result on API34/Pixel2/2GB/2 cores with `swiftshader_indirect`. APK installs, but activity start times out after 33.4s; screenshot shows "System UI isn't responding"; ActivityManager dumps time out; global log shows system-server contention and ANRs in Google Play services/media provider/system UI. App log stops at Android GraphicsEnvironment and never emits the Godot scene-ready marker.
- **Additional evidence:** Emulator version is 37.3.10.0. Emulator stderr reports `Failed to find ColorBuffer` and `Failed to bind to texture: invalid color buffer`. Project renderer is Godot GL Compatibility. Android Emulator docs now mark `swiftshader_indirect` deprecated and recommend `software` mode when GPU compatibility problems occur.
- **Change under test:** Keep API34 Google APIs x86_64 but use Pixel 6, 4096MB RAM, 4 cores and `-gpu software`. Keep strict AND-003 marker/window/screenshot checks unchanged.
- **Acceptance:** Actual scene-ready marker, resumed Godot window, no system/app ANR, screenshot of menu, PID alive, clean app log. Do not accept install/PID alone.


## AND-004 configuration committed
- Workflow commit e8be1cf167c0bd07a23ed69f9cb94689e36b8700 changes the API34 AVD from Pixel2/2048MB/2 cores with deprecated swiftshader_indirect to Pixel6/4096MB/4 cores with -gpu software.
- AND-003's scene-ready marker, 180-second wait, resumed-window check, ANR rejection and screenshot capture remain unchanged.
- The next corrected run must show BLACKJACK_REQUIEM_SCENE_READY and a real menu screenshot; no weaker fallback.


## Platform checkpoint — Run #344 Windows runtime and Run #359 main build
- Run #344 Windows runtime job 153150521015 passed: ExitCode=0, DurationSeconds=2.3, stderr empty, Godot loaded main scene/scripts and exited cleanly. Evidence artifact 16962296876.
- Run #359 (49716556103), source 67affac50c9aead95a6dad3a6daed11a21b93876, passed its main import/rules/system/opponent/scene/game-flow suites and Android ARM64/x86_64 + Windows exports. Windows and Android emulator runtime jobs remain queued.
- Run #372 (49717950173) is the first workflow using API34 Pixel6/4096MB/4 cores/-gpu software and includes the latest card-art code plus strict AND-003 scene-ready checks.


## ART-005 regression correction — test compatibility
- Runs #371 (49717557840) and #372 (49717950173) both failed in the existing game-flow suite, not the new art test: the legacy pip assertion still counted Unicode Label glyphs and reported zero pips after the renderer correctly switched to TextureRect icons.
- Root cause fixed in commit a48973aeb75e71850a3d7a1c2a56ac2166731c66: game-flow test now counts non-null TextureRect textures, preserving the exact 2–10 pip-count assertion. This updates the test to observe the new real rendering contract; it does not weaken expected counts.
- Rebuild and all downstream tests/platform exports are pending on the corrected commit.


## Android cold-start lifecycle correction — AND-005
- Runs #373 (49719864762) and #374 (49720010500): all automated suites, game-flow, Android ARM64/x86_64 APK exports and Windows export passed. Both Windows headless runtime jobs passed. Both Android emulator runtime jobs failed.
- Run #373 failed during emulator boot handoff with ADB `Failure calling service input: Broken pipe (32)`; this is an emulator host/service failure before app install.
- Run #374 installed the x86_64 APK. App-scoped log shows Godot activity initialization followed by activity recreation; the same process then attempted to initialize Godot a second time, logged duplicate singleton/utility registration errors and terminated with SIGILL before the main-scene-ready marker. This is an actual app startup failure, not merely a missing screenshot.
- The Android presets requested portrait while the project viewport and blackjack table are 1280×720 landscape. AND-005 aligns both Android presets to landscape and changes the smoke script to start the activity asynchronously rather than blocking on Android's activity-idle wait. All strict readiness assertions remain enabled.
- Rebuild from the correction and inspect the next app-scoped log. If Godot still re-enters, investigate the first activity recreation trigger rather than weakening the test.
## Android cold-start evidence update — Run #375
- Run #375 (49731124465) confirms APK installation, one Godot initialization, resumed Godot activity, and the main-scene-ready marker at smoke attempt 38.
- The Android gate failed because the emulator displayed an ANR dialog for Android System UI and the full emulator log contains multiple system-component ANRs. The captured game process log did not show an app crash. The game was not yet accepted because no clean menu screenshot was captured and the ANR gate remains mandatory.
- The smoke script previously missed explicit exit 1 paths with its ERR-only trap. Fixed by commit 2c5c2d1771d429b9c4b9a25fe1096f19461b9de9, using an EXIT evidence collector.
- API 34 emulator image changed from Google APIs to AOSP default in commit fcc75df48429ad350ee4fc7e5c5fb4dd215db100 to reduce background system load. All runtime acceptance assertions remain strict.
- Next: inspect the corrective CI run's emulator boot, install, app log, ANR/window state, and screenshot artifact. Keep Android runtime open until every criterion passes.

## ART-006 — imported opponent core integration checkpoint (16 December 2026)
- **Source assets committed:** `assets/models/opponents/dealer.obj` / `.mtl`, `shark.obj` / `.mtl`, and `reaper.obj` / `.mtl`. Each OBJ contains original project-generated geometry with material groups; source inspection found 784/974/800 vertices and 1,408/1,736/1,424 triangle faces respectively, with valid positive face indices.
- **Integration:** `scripts/opponent_visuals.gd` now loads each OBJ as a Mesh resource beneath its stable `OpponentModel` root. Existing named attack props, boss stages and encounter hooks remain in place.
- **Regression coverage:** `tests/test_opponent_visuals.gd` now asserts each imported core exists, exposes material surfaces, and has a non-trivial 3D bound while preserving opponent-specific attack/stage checks.
- **Provenance:** `ASSET_CREDITS.md` records these as original static OBJ/MTL assets with no third-party dependencies and explicitly documents their current limitations.
- **Commits:** Dealer OBJ 1fe19b8036937bb42e62f810652a1526a419ae7c; Dealer MTL d228110473f174800f21f0612f4d08b2797e2752; Shark OBJ 00f6c4387a274df761504d715af5b692b2c254c5; Shark MTL 35f0615ba1fba630dac22251b2f44113083388a4; Reaper OBJ 63e370e8e4829d5e7289865f67901f4ae526fc82; Reaper MTL f5b9fc92a7ba750727dfab81efe94b88c2acd5ea; integration 30fa750545852c94af95baa9e4e9705e60f3cab6; tests 01607550e449d6b3b0631a13c48778855e7c7a80; provenance af7b1eb6f7d4c5e24fefab24dbee362a34104d9a.
- **Verification:** Source and OBJ structure inspected; Godot import, visual tests, gameplay flow, Android/Windows exports and runtime verification are pending on the latest workflow. Do not mark ART-006 verified. Rigging, UV/texture work, animation-ready per-part pivots, rendered screenshot review and Android performance remain open.


## ART-006 — first imported-core CI regression and correction (16 December 2026)
- Run #403 (49778961676), commit 45c97ac65446fa136624b9bf9c3b7548101dfbf3: Godot project import passed and the dedicated opponent visual suite passed, including all three imported core mesh/surface/bounds assertions.
- The full game-flow suite then failed on two stale hierarchy-size assertions: Shark expected at least 30 direct model children and Reaper at least 27, although the new imported OBJ cores intentionally consolidate multiple former primitive body meshes. The failure was in tests/test_game_flow.gd, not OBJ import or the dedicated visual suite.
- Correction commit af70e05923c1939b560b53d1d5abfd407bd94c6 replaces brittle child-count checks with semantic integration assertions for each imported core and opponent-specific signature props. This preserves coverage of the actual visual contract rather than relaxing it.
- Run #404 from the correction is the next authoritative validation. ART-006 remains In progress until all suites/game flow, Android and Windows exports, Windows runtime, imported material/visual review, and Android performance/runtime gates pass.


## AND-005 — emulator TCG contention diagnosis and KVM experiment (16 December 2026)
- Run #388 (49774688224), Android job 153347671174, artifact 16989066762: APK installed; Godot process PID 2561 survived; Godot 4.4.1 emitted the main-scene-ready marker at attempt 37. No app-scoped fatal error was found. The strict runtime job failed because the AOSP emulator displayed a system ANR dialog; global logcat showed repeated ANRs in system services including phone and media provider. The screenshot shows the actual game menu behind the system dialog.
- Workflow logs show the emulator launched with `-accel off` because the job unconditionally set `ANDROID_I_WANT_MY_TCG=yes`. Emulator diagnostics show software CPU emulation with llvmpipe/SwiftShader and approximately 882 ms average app frame time. This is the leading cause of system-service starvation.
- The workflow now enables `/dev/kvm` if available, records an acceleration check, lets Android Emulator Runner select hardware acceleration automatically, and uses TCG opt-in only when KVM is unavailable. GPU remains in compatibility software mode; the AVD core count is explicit. No ANR or scene-readiness assertion was relaxed.
- Next: inspect the next run's KVM diagnostics, app/system logs, runtime evidence and screenshot. AND-005 remains In progress until the clean runtime acceptance passes; physical-device verification is still separate.


## AND-005 — clean Android runtime screenshot after KVM acceleration (16 December 2026)
- Run #408 (49780847410), commit `cc5c342a18d940e7315d88e3c2ec8c3690a2c8e3`, completed all three jobs successfully. KVM preflight recorded `KVM_AVAILABLE=true` and `KVM (version 12) is installed and usable`.
- Android smoke log: scene-ready marker at attempt 4, Godot activity resumed, no active ANR dialog, PID alive, and smoke gate passed. The app reached the actual game menu.
- **Remaining evidence-quality issue:** the captured screenshot still showed Android's first-boot `ImmersiveModeConfirmation` "Viewing full screen / GOT IT" overlay. This is not an ANR and did not invalidate the runtime pass, but it obscures the final screenshot.
- The next AND-005 subtask detects that exact visible system window, taps its confirmation button using display dimensions, verifies the overlay is gone, rechecks resumed activity/no ANR, and only then captures the final screenshot. The strict ANR gate remains unchanged.


## AND-005 — Run #412 immersive tutorial dismissal failure (16 December 2026)
- **Run / commit:** #412 / 49782537413 / `91b297edb26448ee1059bc0a803db93d49672705`.
- **Main validation:** import, all 13 suites, opponent visual/scene/card-art tests, game-flow, Android ARM64/x86_64 exports and Windows export passed; Windows runtime job passed.
- **Android runtime:** APK installed; KVM available; scene-ready marker observed at attempt 4; Godot activity resumed; no ANR was present. The strict smoke test failed only because the first-boot immersive confirmation remained visible after three taps.
- **First causal defect:** The script used `wm size` and selected the physical panel dimensions 1080x2400, but Android was rotated to a 2400x1080 landscape framebuffer. It tapped (540,912), far outside the visible GOT IT control. Artifact 16992759582 contains the failure screenshot, app/system logs, window state and evidence.
- **Visual evidence:** The screenshot is 2400x1080. The confirmation occupies the upper-center of the screen; GOT IT is near the center at roughly 50% width and 38% height. Window dump confirms `ImmersiveModeConfirmation` is visible.
- **Correction on branch `and005-immersive-overlay-coordinates`:** Capture a pre-dismiss screenshot, parse its actual PNG width/height with `file`, and derive the tap coordinate from the current rotated framebuffer. Preserve exact window detection and all post-tap no-ANR/resumed/PID checks. Record screenshot dimensions and tap coordinates.
- **Do not claim AND-005 complete until a new run dismisses the overlay, captures a clean menu screenshot, and the screenshot itself is inspected.**


## AND-005 — Run #420 screenshot-coordinate attempt and next correction (16 December 2026)
- **Run / commit:** #420 / 49786025449 / initial rotation-aware commit `ad211b7c4ff8fdb20e151790e4f9cbc59c260b36`.
- **Main job:** Bash syntax, Godot import, all 13 suites, dedicated opponent visual/scene/card-art tests, game-flow, Android ARM64/x86_64 exports and Windows export passed. Windows runtime passed.
- **Android runtime:** APK installed; scene-ready and resumed activity observed; no ANR. Pre-dismiss screenshot is 2400x1080. The script calculated and recorded tap (1200,410), matching the visible GOT IT text in the screenshot, but the system overlay remained visible after three attempts.
- **Artifact:** 16995300409. Reviewed `immersive-overlay-before-dismiss.png`, screenshot metadata, dismissal record and window dump; `ImmersiveModeConfirmation` remained shown. This disproves the assumption that screenshot-framebuffer coordinates alone map directly to the ADB input tap space on this emulator.
- **Next correction:** Resolve the exact GOT IT text and clickable ancestor bounds from Android UIAutomator XML, tap the center of the returned accessibility bounds, preserve the XML and screenshot, and fail closed if the node is absent. No guessed coordinate fallback.
- **Status:** In progress. Run #420 is not an Android runtime pass.


## AND-005 — Run #430 UIAutomator overlay dismissal verified (16 December 2026)
- **Run / source:** #430 / 49788988948; PR #5 source commit `b226e52d265cabf57d6a5dde73147ffc11117be0`; merged to main as `e8c0a686f93a4e65dcf9f22c72513ea876d1fe94`.
- **Runtime:** KVM usable; APK installed; `BLACKJACK_REQUIEM_SCENE_READY` observed at attempt 6; Godot activity resumed; no active ANR dialog; app PID 2283 survived screenshot capture.
- **Overlay proof:** Artifact 16995497193 contains the pre-dismiss screenshot, UIAutomator XML, tap record and final screenshot. UIAutomator found the clickable `GOT IT` button at bounds `[1427,464][1658,590]`; the script tapped its center (1542,527), recorded `IMMERSIVE_CONFIRMATION=dismissed`, rechecked activity/no-ANR, and logged `ANDROID EMULATOR SMOKE: PASS`.
- **Screenshot review:** The final screenshot is unobscured by the Android tutorial. It exposes a separate landscape layout defect: the menu panel is clipped toward the left/top instead of centered in the usable 2400x1080 display. This is tracked independently as AND-008; the overlay-dismissal code does not claim to fix responsive layout.
- **PR:** #5 merged by squash as `e8c0a686f93a4e65dcf9f22c72513ea876d1fe94`.
- **Status:** The immersive tutorial dismissal subtask is Verified by runtime and artifact inspection. Physical Android device testing remains open.


## AND-008 — Landscape safe-area orientation mismatch (16 December 2026)
- Run #430's clean screenshot revealed the menu panel clipped at the left/top on a 2400x1080 landscape emulator.
- Android window diagnostics report ROTATION_90 and app bounds `[128,0]-[2274,1080]`, while the physical panel dimensions are 1080x2400. The safe rectangle is in rotated landscape coordinates, but the existing helper used the portrait physical dimensions when scaling/clamping it.
- Regression task contract created in `AGENT_TASKS.md`. The helper now normalizes the screen dimensions when the safe rectangle exceeds the physical portrait bounds but fits the swapped landscape bounds. A regression case covers viewport 1200x540, physical screen 1080x2400 and safe rect (128,0,2146,1080); expected scaled insets are left 64, right 63, top/bottom 0.
- `scripts/main.gd` now logs viewport, physical screen, safe rectangle and calculated insets for direct Android runtime evidence.
- **Source commits:** `2fad58aaa7f07ea6daae4542bf2856952a9beed0`, `3c9bb92e4fc563a5c03d05ce57fbb33d429b674b`, `7b3d74dd9770b62f486731f4b4185fb3e2e3b873`.
- **Validation:** Run #437 / 49838909226 on `7b3d74dd9770b62f486731f4b4185fb3e2e3b873` is in progress. No test/build/runtime pass is claimed for AND-008 yet.


## AND-008 / AND-009 — landscape safe-area and responsive viewport verification (17 December 2026)
- **Status:** Verified for CI and Android emulator scope on Run #445 / 49843506165, commit `ae6d5f72315e84e459c208461f6e6680e6cd7e58`.
- Safe-area orientation normalization is validated against the actual rotated 2400x1080 emulator. Godot reports viewport 1600x720, safe rectangle (128,0)-(2400,1080), and insets (85.33334,0,0,0). Menu global rect is (542.6666,60,600,600), centered in the safe usable rectangle; settings and gameplay/reward panels remain within bounds.
- `window/stretch/aspect="expand"` provides the wide landscape logical viewport. Responsive panels now receive explicit centered anchors and offsets; regression tests cover menu containment/centering and settings panel bounds/centering. Run #443 exposed an anchor/offset interaction; it was corrected without relaxing tests. Run #445 passed all 13 suites and full game-flow.
- Android ARM64/x86_64 APK exports, signing, package ID and ABI library checks passed. x86_64 APK installed/launched in the emulator, scene-ready marker observed, immersive confirmation dismissed, no active ANR, PID survived screenshot capture; inspected 2400x1080 screenshot shows the full menu panel centered in the usable area and table visible behind it. Android runtime evidence artifact 17022985007.
- Windows x64 export and headless runtime passed; runtime evidence artifact 17022211563. Android APK artifacts 17021881261 and 17020748505; Windows package artifact 17021981055.
- **Residual validation:** Physical Android device, interactive Windows gameplay, touch-scroll usability, other aspect ratios and sustained performance remain open. Emulator/CI evidence is not a substitute for these checks.


## AUD-001 — Original integrated gameplay SFX (17 December 2026)
- Status: In progress. The deterministic generator, WAV resource loader/cache, dedicated regression test, and CI generation/validation step are implemented. Twelve 22,050 Hz mono 16-bit PCM effects are generated from original procedural synthesis with normalized headroom.
- Current verification: Not yet accepted. Runs #454 and #456 failed during Ubuntu APT mirror synchronization (package index size mismatch). Run #457 passed dependency installation and SDK license acceptance but exited 141 because strict pipefail treated the expected yes SIGPIPE as failure. The workflow now retries transient APT index sync and scopes pipefail off only for the yes | sdkmanager --licenses pipeline, restoring strict mode immediately afterward.
- Next gate: Run #458 / 49853713704 on commit 83b37557023ff119d05f20e679daaae69e75a76e. Inspect WAV generation, Godot import/audio tests, game flow, Android/Windows exports and both runtime jobs. Do not mark the sound library complete until its cue integration is verified in runtime; physical mix review remains separately open.


## Latest verification checkpoint — AUD-001 / Run #467 (17 December 2026)
- [x] Run #467 / 49869396276 passed on source commit `29957d87be8eabd7a1e2096b56de002f2df2798b`; all three jobs passed.
- [x] Godot 4.4.1 import, all 15 automated suites, audio director tests, opponent visual/scene/card-art tests, and full scene/mode-flow smoke passed.
- [x] Twelve original generated WAV effects passed source PCM peak/RMS/duration/distinctness checks, imported stream checks, cache dispatch, SFX bus and graceful shutdown tests.
- [x] Android ARM64 APK artifact 17033543181 and x86_64 emulator APK artifact 17034580056 passed archive ZIP integrity, v1/v2/v3 signature, package and ABI checks; both downloaded artifacts were independently inspected.
- [x] Android emulator runtime artifact 17033506631 confirms install, launch, scene-ready, overlay dismissal, no ANR and process alive after screenshot.
- [x] Windows x64 artifact 17034645051 passed PE32+ inspection; Windows runtime artifact 17034535581 confirms clean headless startup/shutdown and exit 0.
- [ ] Physical Android speaker/mix and device usability/performance validation.
- [ ] Interactive Windows gameplay and long-session performance validation.
- [ ] Final authored/recorded SFX, music and ambience remain presentation improvements.

- [~] ART-007 adds four original suit-specific illustrated numeric-card face watermarks behind the existing 2–10 pip grids. PR #8 / Run #482 is validating import, all tests, Android/Windows exports and runtime. Four vector SVGs and expanded card-art assertions are committed on the PR branch; rendered card-gallery review and physical-device readability remain open.

- [ ] AND-010: Lock Android CI emulator to landscape before Godot launch and verify orientation state to prevent native startup relaunch crashes. PR #9 / Run #484 is the corrected validation; physical-device orientation behavior remains a separate check.


## AND-010 verification update — 17 December 2026
- [x] CI emulator landscape lock/readback and ROTATION_90-before-launch checks verified in Run #484 / 49887939865.
- [x] Android emulator install, Godot scene-ready, resumed activity, surviving PID, no app fatal/ANR, and rendered 2400x1080 menu screenshot inspected (artifact 17043505957).
- [x] All automated suites, Android ARM64/x86_64 exports, Windows export, and Windows headless runtime passed on the PR commit.
- [ ] Physical Android orientation/lifecycle behavior remains untested; do not infer device validation from CI.


## AND-011 — Fixed-to-user landscape rotation regression correction (17 December 2026)
- **Observed failure:** Main Run #499 / job 154112174531 / artifact 17088314381 read back `lock 1`, but its prelaunch WindowManager dump showed `mUserRotationMode=USER_ROTATION_FREE`, `mFixedToUserRotation=false`, and `mCurrentRotation=ROTATION_0`. ART-006 Run #499962 / job 154113251447 / artifact 17088468701 read back `free` and remained at ROTATION_0. Both failures occurred before Godot app launch; tests, exports, and Windows runtime had passed.
- **Root cause:** User-rotation lock alone did not force the display to follow the selected user rotation while fixed-to-user-rotation was disabled. The command readback alone was insufficient proof of actual display state.
- **Implementation:** The smoke harness now enables `cmd window fixed-to-user-rotation -d 0 enabled`, then locks display 0 to user rotation 1. It requires fixed mode enabled, USER_ROTATION_LOCKED, and ROTATION_90 in `dumpsys window` before app launch and confirms the state again immediately after launch.
- **Source evidence:** AOSP WindowManagerShellCommand exposes `fixed-to-user-rotation` and reports enabled/disabled state (https://android.googlesource.com/platform/frameworks/base/+/dbd1a942bf315274570b99932565a3a4e84f0fcb/services/core/java/com/android/server/wm/WindowManagerShellCommand.java, lines 509–569). AOSP DisplayRotation explains how user rotation lock and rotation settings interact (https://android.googlesource.com/platform/frameworks/base/+/f9a77b961ffcae7db4bfc261101cabf82cd22228/services/core/java/com/android/server/wm/DisplayRotation.java). Checked 17 December 2026.
- **Status:** Verified on Run #509 / `50020968729`: normal and preview Android runtime both passed; package paths stable after settle, landscape lock persisted, no relaunch/fatal/ANR patterns. Physical-device validation remains open. Do not mark AND-011 complete until the exact updated commit passes Android emulator runtime.


## AND-011 verification outcome — 17 December 2026
- **Status:** Verified on main commit 3298aa95922658ab9825abda7bd0c069d1d19c32, Run #49997479456. All 13 reported test suites, game-flow, Android ARM64/x86_64 exports and signature/package checks, Windows export, Android emulator smoke, and Windows headless runtime passed.
- **Android runtime evidence:** Job 154117237334 / artifact 17090850162. Prelaunch state: `mFixedToUserRotation=true`, `mUserRotationMode=USER_ROTATION_LOCKED`, `mCurrentRotation=ROTATION_90`; same state persisted after launch. Godot scene-ready on attempt 4; PID 2342 survived screenshot capture; no app fatal/ANR; screenshot 2400×1080 inspected and showed the rendered class-selection menu. Windows job 154117237420 passed.
- **Scope limit:** This verifies the CI emulator only. It does not prove physical-device orientation/lifecycle behavior.


## AND-012 — Package-install asset-path lifecycle correction (17 December 2026)
- **Observed failure:** ART-006 Run #49997620985 / job 154117588432 / artifact 17089413857. Landscape was stable before and after launch, but logcat recorded `wm_relaunch_resume_activity` for `org.kage049754.blackjackrequiem/com.godot.game.GodotApp` with config mask `80000000` immediately during first launch. GodotActivity was destroyed and a second GodotFragment initialized in the same process; duplicate singleton registrations then caused SIGILL. This is separate from the fixed-rotation issue.
- **Root cause:** A delayed Android PackageManager asset-path configuration update (`CONFIG_ASSETS_PATHS`) triggered Activity recreation during first launch after a fresh install. Godot's native singleton runtime was not safe to initialize twice in that process.
- **Implementation:** After install, the smoke script records and verifies the package APK path and package metadata, waits a bounded five-second settle interval, verifies the package path is stable, and checks full logcat for an app-specific `wm_relaunch_resume_activity` event after scene readiness. It does not retry a crashed app or suppress the failure.
- **Source evidence:** Android AOSP ActivityInfo identifies CONFIG_ASSETS_PATHS as an internal configuration change (https://android.googlesource.com/platform/frameworks/base/+/c644d2b9685d/core/java/android/content/pm/ActivityInfo.java). Android's activity manifest documentation explains that configuration changes can recreate activities unless handled, while AOSP marks this particular asset-path bit as internal-only (https://developer.android.com/guide/topics/manifest/activity-element). Checked 17 December 2026.
- **Status:** Verified on Run #509 / `50020968729`: normal and preview Android emulator smokes passed. Package paths stayed stable after the five-second settle interval, landscape lock persisted, both app PIDs survived screenshot capture, and no app Activity relaunch/fatal/ANR patterns were found. Physical-device validation remains open.


## ART-008 / CI-IMPORT-001 checkpoint — 17 December 2026
- [x] Diagnosed Run #504 / 50010466918: Godot asset import scan was aborted because CI used `--editor --quit`; the audio test then could not load all 12 generated WAV resources. No tests were weakened.
- [x] Corrected the import command on PR #8 branch: commit `56f5453b202693e8cfb0c582a530ffd7eaa7f9d9` now uses `godot --headless --path . --import`, which waits for resource imports to finish.
- [x] Run #509 (`50020968729`) passed the corrected import, all 15 suites, game-flow, Android exports, preview APK, Android normal + card-art preview emulator smoke, Windows export/runtime.
- [x] Android runtime artifact `17099274691` inspected: 52 faces + House back visible, readable pips and suit motifs, no clipping/overlap; exact normal and preview readiness markers observed; package paths and PIDs stable; landscape lock persisted; no fatal/ANR/relaunch patterns.
- [x] PR #8 merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.
- [ ] Physical Android readability/performance and interactive Windows gameplay remain separate open checks.

## CI-PREVIEW-ARGS-001 checkpoint — 17 December 2026
- Godot 4.4.1 source review found that Android `command_line/extra_args` tokens are forwarded without an automatic `--` separator, while the preview code reads `OS.get_cmdline_user_args()`.
- The dedicated preview preset now includes the explicit separator in commit `a92be7a564e0bc10d4bf77e9eebc040ba69da050`. Normal app presets remain unchanged.
- Verified on Run #509 / `50020968729`: the Android preview emitted `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY` on attempt 5 and the actual 2400×1080 gallery screenshot was inspected. PR #8 merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.


## ART-007 / ART-008 verification — 17 December 2026
- **Verified:** PR #8 merged as `0044e241375203ee7ffc60c2e58da40f641416c7`; source head tested in Run #509 / `50020968729`.
- Four suit-specific card-face illustrations and the House back are integrated. The Android preview harness rendered all 52 variants and the back; screenshot artifact `17099274691` inspected at 2400×1080. Pips and suit motifs readable, no clipping/overlap.
- CI import race fixed with blocking `godot --headless --path . --import`; preview argument now includes the explicit `--` separator. No tests weakened.
- Run #509 passed all 15 suites, game-flow, Android ARM64/x86_64/preview APK exports and signature/package/ABI checks, Windows export, Android normal + preview emulator runtime, and Windows headless runtime.
- **Still partial:** The broader custom-card-art requirement is not complete: the current milestone adds suit-specific motifs/pips and court portraits, not 52 individually illustrated unique faces. Physical-device readability and interactive Windows gameplay remain open.
- **Next priority:** Production-quality rigged 3D opponent models and animation for Dealer, Shark, and Reaper; existing OBJ UV assets and procedural motion are not the final production rigged models.


## ART-009 — Dealer articulated animation rig verification (17 December 2026)
- [x] Added torso, head, arm and held-card pivots around the existing Dealer OBJ/procedural details.
- [x] Added looping idle plus attack, hit-reaction and defeat AnimationPlayer clips with deterministic track/pose tests.
- [x] Integrated hit and defeat reactions into gameplay; added dedicated Dealer preview APK and strict Android readiness marker.
- [x] PR #10 merged as `7266786f634ca51d42a8cf26712364baf7ff0659`.
- [x] Run #516 (`50028783641`): main job `154220817323`, Android emulator `154223645684`, Windows runtime `154223645692` all passed.
- [x] Android normal app, card-art preview and Dealer preview installed/launched; expected markers observed, resumed activity/PID survived screenshots, no active ANR. Runtime evidence `17104303101`.
- [x] Dealer preview APK `17103354095`; 2400×1080 screenshot inspected: attack pose visible, centered and landscape-safe.
- [~] First animation slice verified; Dealer remains low-poly OBJ/procedural prototype. Production model, materials, skin deformation and cinematic quality remain open.
- [ ] Physical Android validation and interactive Windows gameplay remain open.

## Next animation slice — ART-010 Shark
- [ ] Add Shark body/jaw/fin/tail pivots and idle/bite/hit/defeat clips using the verified Dealer pattern.
- [ ] Add deterministic animation tests, dedicated Android preview, screenshot review, regression/export/runtime verification.
- [ ] Preserve Dealer behavior and normal startup.

## ART-010 — Shark articulated animation rig verification (17 December 2026)
- [x] Added articulated Shark body, jaw, dorsal/pectoral-fin and tail pivots with idle, bite, hit and defeat AnimationPlayer clips.
- [x] Integrated attack, hit and defeat dispatch into the existing opponent visual API; Dealer animation behavior remains intact.
- [x] Deterministic tests validate clip names, nonempty tracks, loop modes, track targets, bite jaw/tail/body motion, recovery, hit reaction and terminal defeat state.
- [x] Android Shark preview APK exported and installed; strict `BLACKJACK_REQUIEM_SHARK_RIG_PREVIEW_READY` and `SHARK_RIG_PREVIEW_ATTACK_POSE: PASS` markers observed.
- [x] Run #525 (`50046749319`) passed main tests/exports, Windows runtime and Android normal/card-art/Dealer/Shark smokes. Its screenshot exposed a Godot preview-camera tree-membership error; fixed in ART-010-R1 below.
- [x] Run #527 (`50048836919`) at `3de52a9a6b8a7169c5c578191187efff040f7298` passed all three jobs: main `154289760209`, Android emulator `154293185488`, Windows runtime `154293185498`.
- [x] Runtime artifact `17115715774` inspected. All four Android app log sets contain no Godot ERROR/SCRIPT ERROR, fatal exception, ANR or Activity relaunch; Shark PID `2976` survived screenshot capture; landscape rotation stayed fixed at `ROTATION_90`. Shark screenshot 2400×1080 inspected; body/jaw/fins/tail are visible in the bite pose and fit the landscape preview.
- [x] Shark preview APK artifact `17115170676` downloaded; outer ZIP and internal APK ZIP integrity passed. CI verified v1/v2/v3 signatures, package ID `org.kage049754.blackjackrequiem`, and x86_64 native libraries.
- [~] Character is still a low-poly OBJ/procedural prototype, not final sculpted/weighted production art. Physical Android and interactive Windows gameplay remain open.

## ART-010-R1 — Preview camera runtime error correction (17 December 2026)
- [x] Replaced pre-tree `Camera3D.look_at()` calls in both Dealer and Shark previews with `look_at_from_position()`.
- [x] Expanded Android smoke app-log validation to reject any Godot `ERROR:` line or `SCRIPT ERROR:`; known shader-cache warnings remain nonfatal.
- [x] Run #527 passed all three jobs and all four Android runtime smokes; actual app logcats were inspected and contained no Godot errors.

## Next visual milestone
- Reaper articulated animation rig is the next eligible opponent-animation task after the Shark pipeline verification. Dealer and Shark remain prototype geometry; production character sculpting, weighted skinning and fully staged boss cinematics are still open.

## ART-010 integration — merged to main (17 December 2026)
- [x] PR #11 `ART-010: Add Shark articulated animation rig` merged by squash as `464503960dc59c5d69aad3fce0f8c86546cb156d`.
- [x] PR branch Run #529 (`50051618557`) passed main, Android emulator and Windows runtime jobs after documentation reconciliation. Normal, card-art, Dealer and Shark emulator smokes all passed; the 2400×1080 Shark screenshot and app logcats were inspected. The ART-010 source tree was verified in Run #527 and the merged tree is the same tested source.
- [ ] Main-branch post-merge validation Run #530 (`50053218283`) is still in progress at this checkpoint; inspect all jobs before treating main integration as complete.
- **Next task:** ART-011 — Reaper articulated animation rig. Existing Reaper OBJ is one imported core mesh plus procedural details and scythe attachment; add explicit body/head/scythe pivots and four named clips without claiming weighted skin deformation.

## ART-011 — Reaper articulated animation rig (17 December 2026)
- [x] Defined bounded task contract before implementation in `AGENT_TASKS.md`.
- [x] Added `ReaperBodyPivot`, `ReaperHeadPivot`, `ReaperScytheArmPivot` and nested `ReaperScythePivot`, preserving existing model-space transforms.
- [x] Added `ReaperAnimationPlayer` with idle, attack, hit and defeat clips; connected existing public gameplay reactions to Reaper-specific clips.
- [x] Added deterministic track/loop/NodePath/pose/recovery/terminal-state assertions.
- [x] Added `--reaper-rig-preview`, Android x86_64 preview preset, APK integrity steps, artifact upload/download, and strict emulator readiness smoke.
- [ ] Run #531 (`50054052018`) full tests/exports/Windows runtime/Android five-mode emulator smoke; inspect Reaper screenshot and app logcat.
- [ ] Inspect Reaper preview APK signature/package/ABI/ZIP integrity and Windows runtime artifact.
- [ ] Merge PR #12 only after all acceptance evidence is inspected; then verify main integration.
- [~] Reaper source OBJ remains a single imported mesh with procedural detail; new Node3D pivots provide transform animation, not weighted skeletal deformation or final production sculpting. Physical Android and interactive Windows gameplay remain open.


## ART-011 runtime correction checkpoint — Run #545 (17 December 2026)
- [x] Main validation job `154316389865` passed on Run #545 (`50056575766`); test suites/game-flow and Android/Windows exports passed.
- [x] Windows headless runtime job `154318893218` passed.
- [x] Android normal, card-art, Dealer and Shark emulator smoke checks passed.
- [ ] Reaper emulator preview did not pass: job `154318893133` logged an app-side pose assertion error; APK installed and Reaper scene rendered, but attack-pose readiness was not certified.
- [x] Root-cause correction committed as `8283628833dcb8c08f2ee973350ec4e706704d25`: preview now seeks to the authored 0.34s strike key and waits a frame before checking/logging the articulated transforms; automated test checks anticipation and strike at deterministic animation times.
- [ ] Rebuild and verify the corrected Reaper Android preview, screenshot, app logs, and all platform gates before closing ART-011.


## ART-011-R1 implementation checkpoint — 18 December 2026
- Run #552 (`50063037894`) failed in main validation job `154338560387`. All earlier suites shown in the log passed; `tests/test_opponent_visuals.gd` failed two meaningful assertions because the imported OBJ exposed material surface names (obsidian/violet/bone/ember/steel), not group names (ScytheShaft/BladeSocket). Android and Windows jobs were skipped because main validation failed. No artifacts were produced.
- Root cause: Godot's OBJ importer consolidated OBJ groups by material, so surface-name-based splitting could not identify weapon groups. The source OBJ itself retains explicit group sections.
- Corrective commit: `3889d4ed0cbf25efcc4cd3957ba3c50f4beb2a9f` extracts the original OBJ groups into three source assets: `reaper_body.obj`, `reaper_scythe_shaft.obj`, and `reaper_blade_socket.obj`. The body mesh is parented under `ReaperImportedCore`; the shaft and socket are separate MeshInstance3D nodes parented under `ReaperScythePivot`. Original vertices, UV declarations, normals, faces, and MTL material references are retained. Regression assertions now require both imported weapon meshes to have material surfaces and remain children of the animated scythe pivot.
- Run #553 (`50102703474`) is in progress on the corrective commit. Main job, Android emulator runtime, and Windows runtime have not yet been inspected to completion. Do not mark ART-011-R1 or ART-011 verified.
- Next action: inspect Run #553 jobs/logs; fix any first causal failure; verify the Android Reaper screenshot and app logcat plus all four other emulator smokes; inspect APK signature/package/ABI/ZIP and Windows runtime evidence. Physical Android and interactive Windows gameplay remain open.


## ART-011 / ART-011-R1 final verification — 18 December 2026
- **Branch / source HEAD:** `art-011-reaper-animation-rig` / `b666e349a953a009f0cd01e67c9723cdc80ecaad` (PR #12, base `main` at `464503960dc59c5d69aad3fce0f8c86546cb156d`).
- **Corrective implementation:** Original Reaper OBJ is separated by its actual `g` sections into body, shaft and blade-socket OBJ resources. Original face counts and used vertex coordinate bounds match the source: body groups CloakCore/Hood/SkullFace/EyeLeft/CrownCenter/ChestSigil; shaft 56 faces; socket 192 faces. Imported shaft/socket are attached to `ReaperScythePivot`; body remains beneath `ReaperBodyPivot`. The game-flow imported-core helper now supports both monolithic MeshInstance3D and grouped Node3D core containers.
- **Failure recovery:** Run #552 failed because Godot exposes OBJ surfaces by material rather than source group; Run #554 then exposed the old game-flow helper's MeshInstance3D-only assumption. Both failures were fixed at their root and the original assertions retained.
- **Final CI:** Run #555 / `50104156646`, head `b666e349a953a009f0cd01e67c9723cdc80ecaad`, all three jobs succeeded: main import/tests/exports `154483393677`, Windows runtime `154486630687`, Android emulator `154486630753`. All blackjack, Trump Card, class, progression, build, save/recovery, encounter, route, safe-area, accessibility, audio, opponent system/visual/scene, card-art and game-flow tests passed.
- **Android runtime:** All five smoke paths (normal, card art, Dealer, Shark, Reaper) installed/launched and passed readiness, resumed-activity, PID, ANR and screenshot checks. Evidence artifact `17139568427`. Reaper log confirms `REAPER_RIG_PREVIEW_POSE body_z=0.420 scythe_z=-62.00`, `REAPER_RIG_PREVIEW_ATTACK_POSE: PASS`, and `BLACKJACK_REQUIEM_REAPER_RIG_PREVIEW_READY`; no app-side Godot ERROR/SCRIPT ERROR/NodePath warnings. Reaper PID `3047` remained alive after screenshot; orientation stayed fixed at landscape `ROTATION_90`. Screenshot `reaper-rig-preview/blackjack-requiem.png` (2400×1080) inspected: imported shaft, socket and blade form one connected weapon in the authored attack pose; model is centered and visible within landscape framing.
- **Android artifacts:** Debug APK `17140600943`; emulator x86_64 APK `17140166833`; card-art preview `17140975423`; Dealer preview `17139857281`; Shark preview `17141065240`; Reaper preview `17138403331`. CI verified v1/v2/v3 signatures, package `org.kage049754.blackjackrequiem`, x86_64 `libgodot_android.so` and `libc++_shared.so`, and APK ZIP integrity. Reaper preview archive and internal APK ZIP were independently downloaded and integrity-checked.
- **Windows artifacts/runtime:** Windows x64 artifact `17140336684` downloaded; ZIP integrity passed and executable identified as PE32+ GUI x86-64. Windows runtime evidence `17141355671` inspected: main scene loaded, graceful audio shutdown path ran, exit code 0, 2.25 seconds.
- **Status:** ART-011 and ART-011-R1 are Verified for the stated CI/Android emulator/Windows headless acceptance criteria. This does not certify physical Android use, interactive Windows gameplay, human usability, performance on physical devices, or final production-quality character sculpting/weighted skinning; those remain open.


## ART-012-R1 — Suit-specific illustrated court portraits
- [x] Add twelve validated original Jack/Queen/King SVG portraits across all four suits.
- [x] Integrate deterministic rank+suit mapping into rendered cards and the 52-card review gallery.
- [x] Verify SVG import dimensions, unique mapping, face-card rendering, numeric pips, Ace and House back.
- [x] Run full tests, Android/Windows exports, five Android emulator smokes, Windows headless runtime, and inspect the gallery screenshot.
- [x] Record exact CI and artifact evidence; keep physical-device readability open.
- **Verification:** Run #607 / `50238592927`, commit `affc20d8f9f5e1f59354fc34a311aa58a151a33e`; all three jobs passed. Android runtime evidence `17201875235`, card-art preview `17201540835`, Windows runtime evidence `17201550930`.
- **Residual scope:** Physical-device readability, interactive Windows play and final production art polish remain open. The overall custom-card-art roadmap item is still partial; this task delivers the first original court-portrait set.


## AND-012 — Android emulator runtime performance telemetry
- [x] Capture launch-to-scene-ready timing, process identity and emulator build/display metadata for all five smoke paths.
- [x] Capture raw meminfo and gfxinfo frame stats; represent unsupported stats explicitly.
- [x] Add and pass seven parser/summary fixture tests without weakening app error or ANR gates.
- [x] Run all game tests, Android/Windows exports, five Android emulator smokes and Windows headless runtime.
- [x] Independently compare raw PSS/RSS, launch timestamps and frame samples against all five generated JSON summaries.
- **Verification:** Run #608 / `50238754193`; all three jobs passed. Android runtime evidence `17200998500`, Windows runtime evidence `17201252120`.
- **Measured baseline:** API 34 x86_64 CI emulator only; PSS 189–196 MB, RSS 299–306 MB, launch-to-ready 6.6–8.9 s. Frame-stat samples are only 7–9 startup frames and are not a sustained FPS benchmark. No performance budget is inferred.
- **Residual:** Physical Android performance, thermals, battery and long-session behavior remain open.

## AUD-002 — Original arranged adaptive soundtrack verification (18 December 2026)
- Branch / verified HEAD: aud-002-original-arranged-music / a4d068d1b414ad1fbc39e7428e028650c32ce453.
- CI: Run #568 / 50130506130, source HEAD a4d068d1b414ad1fbc39e7428e028650c32ce453, all three jobs succeeded: main validation/export 154576242875, Windows headless runtime 154579528390, Android emulator runtime 154579528608.
- Implementation: Six deterministic, original 12-second mono 16-bit/22.05-kHz WAV loops at 80 BPM, four bars each; layered pad, transposed shared motif, bass pulse and restrained percussion. Runtime caches the WAVs, sets forward loop bounds, and crossfades state changes through two Music-bus players.
- QA corrections: Restored the ambience sample-rate constant and moved loop-bound assertions to AudioDirector-configured resources after Run #566. Added awaited audio shutdown to the card-art test and a CI resource-leak/error guard after Run #567 exposed a menu.wav/playback leak. Run #568 passed with no resource-leak markers.
- Tests/runtime: All automated suites and game-flow passed; all six WAVs passed deterministic/PCM checks; Android debug and x86_64 APKs passed package/signature/ABI/ZIP checks; all five Android emulator smoke paths passed; Windows x64 archive and headless runtime passed.
- Artifacts: Android debug 17150768633; Android emulator x86_64 17150149665; Android runtime evidence 17150619321; Windows x64 17150139597; Windows runtime evidence 17151602556; preview artifacts: card art 17150763683, Dealer 17150908467, Shark 17150588934, Reaper 17150538983.
- Residual work: Music is partial, not final mastering. Human composition/mastering, advanced adaptive stems, physical mix review, interactive Windows audio listening, ambient audio redesign and full SFX library remain open.

## ART-012 — Card deal entrance choreography verified (18 December 2026)
- Source branch: `aud-002-original-arranged-music`; verified CI source HEAD: `3faf706dec512bb10d3bec43179ed66176fe7cc2` (includes test extension commit `24e0e4188900cd93d9d1b7184cdbd1edc5b62999`).
- Run #585 / `50145272568` completed successfully. Main job `154628137819`, Android emulator job `154631588892`, and Windows headless job `154631588972` all succeeded.
- The regression covers alternating initial tilt, active entrance tween, unchanged card/tween identity, cancellation on removal, settled scale/rotation/opacity, active dealer reveal tween, fully face-up reveal completion, and reduced-motion immediate entrance/reveal.
- Android emulator evidence artifact `17160115096`: all five smoke paths passed scene readiness, resumed activity, no active ANR, stable PID after screenshot, and screenshot capture. Windows headless evidence artifact `17158357761`: process exit code 0, 2.18 seconds, graceful audio shutdown.
- Physical Android playtesting, human review of the deal motion, and interactive Windows gameplay remain open release checks. Do not label this feature as full 3D card physics.

- [x] ART-013 — Shared UV-driven opponent surface shader and distinct Dealer/Shark/Reaper PBR surface palettes verified on Run #601: full automated suites, Android ARM64/emulator exports, five Android emulator preview/launch/screenshot paths, Windows x64 export and headless runtime. Reaper bone shading was tuned after screenshot review. This is an original procedural material pass, not final sculpted/rigged production character art; the broader production opponent presentation milestone remains open.
- **Integration status:** Combined branch passed Run #623: AudioDirector tests, card-art leak gate, five Android emulator paths, Windows headless runtime and package integrity. Procedural arrangements are integrated; human mastering, physical speaker/mix review, interactive Windows listening and ambience redesign remain open.


## AUD-002 — Adaptive soundtrack integration on combined branch
- Ported the verified Run #568 implementation into `integration-art012-and012`: deterministic standard-library generator, six original state loops, AudioDirector resource cache and dual-player crossfade, audio dispatch/PCM regression tests, game-flow assertions for active-player promotion and shutdown, and CI generation with two-pass SHA-256 determinism checks.
- Audio provenance is recorded in `ASSET_CREDITS.md`; no third-party samples, paid APIs or recordings were introduced.
- Source branch Run #568 remains the prior isolated evidence. Combined-branch verification is pending; do not mark the integration verified until the updated card-art leak gate, all test suites, Android five-path emulator runtime, Windows headless runtime and artifact integrity have been inspected.
- Human mastering, advanced adaptive stems, physical speaker/mix review, interactive Windows audio listening and ambience redesign remain open.


## ART-012-ANIM — Card deal entrance and hole-card reveal integration
- Integrated the verified choreography slice into the stacked branch: alternating ±6° entrance tilt, tweened rotation/scale/opacity settle, existing cancellation on card removal, active horizontal hole-card reveal, full face-up settle and reduced-motion immediate behavior.
- Added regression coverage for initial tilt, active tween identity, cancellation, neutral settle, reduced-motion entrance and reveal, while retaining court portrait and adaptive soundtrack tests.
- Source evidence Run #585 passed on the prior source branch. This combined branch still needs a fresh complete CI run and artifact/runtime review.
- This is 2D UI choreography, not 3D rigid-body card physics. Physical Android motion/readability review and interactive Windows review remain open.


## ART-013 integration — verified source port, combined verification pending
- Ported the Run #601 verified source material pass: shared UV spatial shader, cached per-opponent/per-surface ShaderMaterial profiles, explicit coverage for imported Dealer/Shark/Reaper core surfaces and Reaper weapon, and exact palette/UV regression assertions.
- Original source verification: Run #601 / `50151994291`, source SHA `91c81b419b4c79174cc2e31083f721d34d3eafbb`; all main, Android emulator and Windows headless jobs passed.
- Combined branch passed Run #623: opponent visual/scene suites, all five Android emulator paths, Windows headless runtime and package integrity. Shader/material integration verified; production sculpting, authored texture atlases, skeletal skinning, fully staged boss environments, human visual sign-off, physical Android and interactive Windows validation remain open.


## AND-013 — Android gfxinfo timestamp-domain validation
- Run #618 Shark preview evidence exposed one mixed-clock gfxinfo row: intended/swap timestamps around 106e9 ns but FrameCompleted around 30.378e12 ns. The previous parser misreported it as a 30,272,077 ms frame.
- Added a parser sanity check against SwapBuffers (fallback to IntendedVsync when missing), a 60-second timestamp-domain bound (not a performance target), explicit invalid sample counts/reasons, and a regression fixture matching the exact row. Valid slow frames below the bound remain represented.
- Fresh combined Run #623 passed parser tests and produced five Android summaries with valid/discarded sample counts; no emulator performance budget is inferred.


## AND-013 — Android gfxinfo timestamp-domain validation
- **Verified in Run #623** (`50271032337`, head `2737af7b854ac240c539b382e5cdb6df410607d2`): exact mixed-clock regression passes; all eight parser tests pass; five Android emulator paths report invalid sample counts/reasons; Windows headless runtime and all build jobs pass. This parser correction is complete.
- The 60-second bound is a clock-domain sanity check, not a performance budget. Five startup windows produced only 7–8 frame samples each; do not treat them as sustained performance benchmarks.


## ART-012-ANIM — card entrance and dealer reveal choreography
- **Verified in Run #623:** full game-flow test passed with assertions for alternating ±6° card entrance tilt, settle to neutral transform/opacity, cancellation on removal, active dealer hole-card horizontal reveal, and immediate reduced-motion paths without tweens. Android five-path emulator and Windows headless checks passed. Physical-device animation quality remains open.

## QA-014 — card-art test audio teardown leak
- **Verified in Run #623:** card-art test passes after awaiting AudioDirector shutdown and two process frames; strict card-art log gate found no Godot errors or leaked resources. No leak-gate weakening was introduced.


## ART-014 — Distinct opponent arena environments (verified)
- Run #623 preview screenshots revealed that Dealer, Shark and Reaper still stand in a near-black void with only small foot rings and tiny decorations. The stage helper did not provide a grounded platform or recognizable arena silhouettes.
- Added a bounded arena floor and opponent-specific rear architecture: Dealer clockwork arch/brass columns, Shark submerged gate/reef pylons, Reaper crypt pillars/obelisk/lintel. Architecture is placed behind the model, uses low-cost primitive/custom meshes, and keeps existing rig and material systems separate.
- Added regression assertions for grounded floor, named per-opponent architectural signatures, rear placement, mesh budget and cleanup when switching opponents. Full CI, Android five-path previews/screenshots and Windows runtime verification are pending.
- Production sculpting/high-poly models, authored texture atlases, weighted skinning, attack cinematics and human visual approval remain separate/open.

- **Run #634 visual-review finding:** all three jobs passed (main `155083847957`, Windows `155086339308`, Android `155086339402`), and five emulator paths launched. However, direct inspection of Dealer/Shark/Reaper screenshots from Android runtime artifact `17220256011` showed only opponent rigs and floor rings; the new rear architecture was not visually legible. Source tests checked node presence/placement but did not catch rendered visibility. ART-014 therefore remains **In progress** despite green CI.
- **Correction:** added `BossArenaBackdrop`, a bounded palette-matched emissive rear panel behind the architecture, and expanded `_check_arena` to assert the backdrop is visible, behind the scene and uses restrained emission. Existing arena mesh budget increased by exactly one mesh (maximum 11); no lights or rig changes added. Commits: visibility correction `474ec94377bcb14cbfe3b2a3aca83e5ac72e7067`; regression assertion `40fe120f2ef4d37d2bf45c01a1e0c216d3ec10ed`.
- **Run #635:** queued for PR validation on commit `40fe120f2ef4d37d2bf45c01a1e0c216d3ec10ed`; result not yet available. Next: inspect all three new screenshots from the exact successful run; if architecture still fails to render, instrument preview node visibility/world transforms and correct the actual rendering cause before acceptance.

## ChatGPT verification — ART-014 completed on main (19 December 2026)
- **Current main HEAD at verification:** `f1daeb49cdc3b4c266883d2ddd6da610f3b5ff17`; PR #20 merged this exact ART-014 implementation into main. The follow-up main push workflow Run #638 (`50334799036`) tested the merged HEAD and completed successfully.
- **CI jobs:** main/import/rules/game-flow/Android+Windows exports job `155271669243` passed; Android emulator job `155275107838` passed; Windows headless runtime job `155275107758` passed. Opponent visual suite logged `OPPONENT VISUAL TESTS: PASS (3 opponent models)`; full flow logged `BLACKJACK REQUIEM GAME FLOW: PASS`. The full workflow had all three jobs successful.
- **Rendered evidence independently inspected:** Android runtime artifact `17244940374` from Run #638 contains five captures (normal, card-art, Dealer, Shark, Reaper). Dealer, Shark and Reaper screenshots visibly render their distinct rear silhouettes and palette accents against the added bounded backdrop, with the opponent models and floor platforms unobscured. All five paths reached scene-ready and retained a live PID after screenshot. App logcat scan found no SCRIPT ERROR, fatal load, ObjectDB leak or leaked-instance markers.
- **Package evidence:** Android debug artifact `17244236325` ZIP and contained APK passed ZIP integrity; APK is 28,856,695 bytes and contains the expected `lib/arm64-v8a/libc++_shared.so`, `lib/arm64-v8a/libgodot_android.so` and AndroidManifest. Windows x64 artifact `17244580838` passed ZIP integrity; executable is PE32+ x86-64. Windows runtime artifact `17242244795` passed ZIP integrity; Windows job confirms clean headless main-scene startup and shutdown. CI export step passed APK signature/package verification.
- **Run references:** [Run #638](https://github.com/kage049754/Cgame/actions/runs/50334799036); [merged PR #20](https://github.com/kage049754/Cgame/pull/20); [main HEAD](https://github.com/kage049754/Cgame/commit/f1daeb49cdc3b4c266883d2ddd6da610f3b5ff17).
- **Status:** ART-014 **Verified** for its automated, rendered Android-emulator preview, Android export/package and Windows headless acceptance criteria. Run #635 was cancelled during superseding PR validation; it is not counted as evidence. Run #637 on the pre-merge branch passed, and the stronger merged-main Run #638 is the accepted evidence.
- **Still open / not claimed:** physical Android validation, sustained gameplay/performance/thermal profiling, interactive Windows gameplay, human art-direction approval, production high-poly sculpting, authored texture atlases and weighted skeletal skinning. Emulator startup frame samples are diagnostic only, not representative performance benchmarks.

## AUD-003 — Original layered state-aware ambience (in progress)
- The current AudioDirector had one generic six-second low-drone loop for every state; music changed context but ambience did not.
- Added an offline deterministic Python generator for seven original 8-second loops (menu, table, Survival, Dungeon, boss, victory, defeat). Each combines quiet detuned room-tone, low-passed deterministic air texture and a restrained state-specific tonal detail. Generated WAVs are build outputs; no third-party samples or paid tools.
- AudioDirector caches the seven resources and crossfades a dedicated second Ambience-bus player when `set_music_state` changes. Ambience mute/re-enable selects the latest state; interrupted crossfades replace the incoming stream; missing generated resources log a warning and use the old low-drone fallback.
- Regression coverage checks determinism, WAV format, duration, peak/RMS, DC offset, loop seam, distinctness, loop bounds, state transitions, mute/re-enable, interrupted transitions and shutdown. Full CI/runtime verification pending.
- Final human sound design, physical speaker/mix review, authored/recorded Foley and spatial/3D ambience remain open.


## AUD-003 implementation update
- Seven deterministic state-aware ambience WAVs are generated offline by `tools/generate_ambience.py`; CI now generates twice and compares SHA-256 manifests. AudioDirector caches and crossfades the dedicated Ambience-bus player with state changes; mute/re-enable and interrupted-transition handling are covered by new tests. Exact-head CI/runtime verification is pending.

- **Gameplay ambience dispatch:** regular active blackjack hands select the dedicated `table` ambience; round resolution returns to the current Survival/Dungeon intermission ambience; Reaper encounters retain `boss` ambience. Continue Run restores the correct active-hand/intermission/boss ambience as well as the matching music state.

## AUD-003 integration failure and correction checkpoint — 19 December 2026
- **Run #640** ([50337194549](https://github.com/kage049754/Cgame/actions/runs/50337194549)) failed on pre-fix integration HEAD `f8e9971329c4eb20ef0b27d632124a77e1adac50`. Main job `155280065108` stopped during game-flow script parsing; Android and Windows jobs were skipped.
- **First causal failure:** `tests/test_game_flow.gd:630` referenced `EncounterDirectorScript.encounter_count()` without declaring the script preload. Godot emitted `Identifier "EncounterDirectorScript" not declared in the current scope`, then failed to load the test script. The ambience generator's Python compile, two-run SHA-256 reproducibility check, and seven WAV generation steps had passed before this blocker.
- **Root-cause fix:** added `const EncounterDirectorScript = preload("res://scripts/encounter_director.gd")` beside the existing test preloads. This restores the missing test dependency without weakening or removing assertions. Commit `5caa26afb5c515fe05f98306903edaa606e29243`.
- **Documentation reconciliation:** ported the verified mainline ART-014 evidence into this integration branch's ROADMAP, IMPLEMENTATION_STATUS and AGENT_TASKS while preserving the AUD-003 contract/checkpoints. The current integration branch HEAD after these doc reconciliations is `40c8f93895ad3d1e0dca926480984dec2fa8ca1d`.
- **Verification state:** fix is committed, but no workflow result for the corrected head has been observed yet. Do not treat AUD-003 as verified. Next action: obtain a fresh exact-head PR workflow run, inspect all jobs/logs/artifacts, and fix any subsequent root cause.


## AUD-003 — Run #640 root-cause correction
- Run #640 failed in full game-flow parse because the separate test script referenced `EncounterDirectorScript` without declaring its own preload. Added `const EncounterDirectorScript = preload("res://scripts/encounter_director.gd")` to `tests/test_game_flow.gd` in `5caa26afb5c515fe05f98306903edaa606e29243`.
- Generator compilation, deterministic double-generation/hash comparison and all seven WAV resource imports passed before the parse failure. Android and Windows runtime jobs were skipped as downstream dependencies.
- Rebuild the corrected branch head; keep AUD-003 In progress until all main/audio/game-flow tests, Android five-path runtime, Windows headless runtime and artifacts pass.

## QA-016 — Active-run save integrity hardening (19 December 2026)
- **Implemented:** Save writes are staged and validated before the current save is moved aside. A `.bak` recovery path protects the last known-good snapshot across the two-step replacement used to accommodate Godot 4.4.1 Windows rename semantics. Missing/corrupt primary saves recover from a valid backup.
- **Regression coverage:** Existing round-trip and validation suites plus overwrite, invalid replacement preservation, stale temporary cleanup, missing-primary recovery and corrupt-primary recovery.
- **Status:** Verified for the current main source/workflow tree in Run #730 (all three jobs passed). The run's tested commit is c9dc11e; current main HEAD differs only in generated AI_ACTIVITY.md. Physical power-loss/storage-interruption behavior remains open.


## QA-017 — Windows exported-app default-path save/continue smoke

- **Priority:** P1 platform-specific save/resume coverage.
- **Decision:** Accept LMArena's test concept; ChatGPT will port an isolated version onto current main. Do not merge the divergent LMArena branch.
- **Contract:** Verify default user://active_run.json save, Continue Run menu visibility, restoration, replacement with distinguishable state, second restoration, cleanup, and a marker-gated Windows exported-runtime job.
- **Out of scope:** Save-format or ActiveRunStore algorithm changes, process-restart claims, interactive Windows testing, Android device testing, and power-loss durability.
- **Status:** Superseded by the completed QA-017 implementation and verification record below. QA-016 remains verified; physical power-loss remains open.


## QA-017 — Windows default-path save and Continue Run integration (Verified)
- The exported Windows app smoke exercises the production default save path, menu discovery, initial restore, replacement restore, and success-only cleanup. A non-destructive preflight refuses to touch a non-empty primary/.tmp/.bak namespace.
- Four isolated regression cases cover an empty namespace and each primary, temporary, and backup collision; sentinel bytes are compared after refusal.
- Main Run #745 (`50366971402`) passed all three jobs on source commit `7337f69e3004e954c09869d49e89806cb063780b`. Windows runtime marker, exit code 0, 10-suite save-store test, Android five-path emulator launch evidence, APK signing, and Android/Windows artifact ZIP integrity were inspected. Artifacts: Android debug `17258481907`, Android emulator evidence `17257913081`, Windows x64 `17258921467`, Windows runtime evidence `17258980831`.
- **Status:** Verified for automated and CI runtime scope. Process restart, interactive Windows gameplay, physical Android gameplay, and power-loss durability remain separate open checks.


## ANDROID-ONLY SCOPE — supersedes Windows deliverables (19 December 2026)

- The product target is Android only. Windows export presets, packages, release gates and Windows runtime jobs are retired. The Godot editor may still run on desktop as a development tool; that does not make Windows a supported game platform.
- Preserve save/recovery coverage through the existing platform-neutral Godot headless tests and Android runtime tests. Do not delete the 10-suite ActiveRunStore regression simply because the former Windows wrapper is removed.
- Release gates: exact-head Godot suites; ARM64 Android APK export/package/signature/ABI/ZIP verification; x86_64 emulator APK export; install/launch/game-flow smoke on Android emulator; visual screenshot review; then physical Android install and gameplay separately. Emulator success is not physical-device success.
- UI redesign P0: replace the current generic menu and inconsistent HUD with a coherent mobile-first dark-fantasy card-game design system. First menu pass is on branch android-only-release; it is a starting iteration, not final approval. Next: inspect real emulator screenshots, revise gameplay HUD/cards/action controls, then mode/reward/results/settings screens and test across aspect ratios.
- Earlier QA-017 Windows export/runtime evidence remains historical evidence for the exact tested commit only. It is not a current release deliverable and must not appear as an open Windows release gate.


## UI-REDESIGN-003-R1 — landscape lobby overflow verified (19 December 2026)

- Run #788 / `50380210215` on PR #30 head `ba85396589d0694134fa9053d20da22b1d14a920` passed both validation/export and Android emulator jobs.
- The square 1280×1280 centering checks remain separate from the 1600×720 landscape no-scrollbar assertion. Continue Run is forced visible during the landscape regression so returning-player layout is covered.
- ARM64 and x86_64 APKs passed export, signing, package, ABI and ZIP checks. Five Android emulator app paths passed readiness, resumed-activity, PID, no-ANR and screenshot checks. Runtime evidence artifact: `17263299545`.
- Inspected the 2400×1080 lobby screenshot: no vertical scrollbar; controls fit; the 3D table remains visible. The generic stacked mode buttons and sparse table composition are still design debt, so the full UI redesign is not complete.
- **Next P0:** UI-REDESIGN-004 — active gameplay HUD and action hierarchy. Add a deterministic Android gameplay-preview path, capture actual gameplay screenshots, then refine card/hand prominence, opponent/health state, primary action placement and contextual secondary actions. Portrait/tablet and physical-device validation remain separate.


## UI-REDESIGN-004 — gameplay HUD preview and redesign (19 December 2026)

- Add a deterministic production-gameplay preview mode and dedicated Android x86_64 APK so CI captures the actual gameplay screen rather than only the lobby and isolated asset rigs.
- The preview fixture must be deterministic and must not write ActiveRunStore data. Validate the fixed player/dealer hands, health/effects, card visuals and primary action controls in Godot tests.
- Inspect the exact 2400×1080 Android emulator screenshot. Use it to improve card/hand prominence, opponent and health hierarchy, status/effect density, and primary/secondary action placement. Keep touch targets reachable and preserve game rules.
- Physical Android testing and portrait/tablet layouts remain separate release checks.


## UI-REDESIGN-004 — gameplay HUD screenshot diagnosis (Run #794)

- Deterministic Android gameplay preview now passes tests, APK export and emulator launch. Evidence artifact: 17266400638; screenshot is 2400×1080.
- The first screenshot reveals the actual problems: 88%-opaque overlay obscures the 3D table, hands sit side-by-side, cards are undersized, and nine actions have no hierarchy.
- Current correction: transparent table overlay, vertically stacked dealer/player hand zones, larger cards, left/right health rails, primary Hit/Stand/Double row, and secondary tactical action row. Rebuild and inspect exact-head screenshot before marking UI-REDESIGN-004 complete.


## UI-REDESIGN-004 — landscape gameplay HUD overflow correction (Run #795)

- Run #795 exposed a vertical scrollbar after stacking two full-height vertical hand panels. This is a layout regression, not a game-rule or preview-startup failure.
- Keep dealer/player zones stacked, but convert each to a compact horizontal band: identity/card summary left, large cards centered, score right. This preserves the blackjack table composition without doubling vertical hand content.
- Tighten vertical spacing and capture exact ScrollContainer geometry in test logs. Rebuild, verify no scrollbar at 1600×720, then inspect the new Android screenshot.


## UI-REDESIGN-004 — Run #796 screenshot review

- Run #796 passed Godot tests, all Android exports and the Android emulator job. Runtime artifact 17266047642 includes the redesigned 2400×1080 gameplay screenshot.
- The gameplay HUD now fits at 1600×720 without vertical scrolling. Dealer/player hands are stacked in horizontal bands; the table is visible; primary and secondary actions are separated.
- Final polish centers cards over the table, lowers hand-band opacity, and compresses the effects summary. Verify exact-head screenshot again before acceptance; physical device remains open.


- Run #797 surfaced a GDScript test-only type inference error in the card-centering assertion. Explicit Control casts and float/Rect2 annotations are applied; rerun the complete flow suite and runtime verification.


- Run #798 confirmed no-scroll geometry and card centering, but two legacy test strings no longer matched the compact effects copy. Updated assertions to verify SHIELD 5 + GUARD -1 and NEXT WIN +3; no game rules changed. Rerun.


## UI-REDESIGN-004 — Run #799 visual acceptance candidate

- Run #799 passed the flow suite, landscape no-scroll, card-centering, Android exports and emulator runtime screenshot.
- Evidence artifact 17267427504 shows the redesigned table-first HUD with compact hand bands, visible 3D table, readable effects and separate action hierarchy.
- Final refinement raises card faces to 88×126 logical and primary actions to 64 logical high, while lowering overlay opacity and preserving the 1600×720 no-scroll test. Rebuild and inspect exact-head evidence before acceptance.


- Run #800 failed before flow execution due a missing newline between the primary-action group assertion and the new 64dp target assertion. The syntax is corrected; rerun the full test suite and validate the enlarged cards/no-scroll budget.


## QA-018 — Deterministic ambience routing regression coverage

- Mainline Run #752 (`50369345095`) exposed an RNG-dependent test assumption: a newly started random Survival hand can immediately resolve on a natural blackjack/dealer peek, correctly returning ambience to Survival before the test assertion.
- The Android-only branch already checks the actual `round_finished` outcome for the randomized opening and explicitly exercises Survival active/intermission routing. QA-018 extends direct deterministic coverage to Dungeon table/intermission routing and persistent Reaper boss ambience.
- Implementation commit `2aaf1cb3a407304dd3c0c638dd80871fcdf34182`; task contract is in `AGENT_TASKS.md`.
- Exact-head Run #808 (`50393816160`) on `a837aff66708d5200af2457d6e8349a97c282f65` completed successfully. The full Godot suite passed, including QA-018; ARM64 debug and x86_64 emulator/gameplay-preview APKs exported; CI v1/v2/v3 signature and package checks passed; APK ZIP integrity/ABIs were independently inspected; Android 14/API 34 emulator job `155481101833` installed/launched all five paths, captured screenshots, and found no app-scoped fatal/script/ANR errors. QA-018 is Verified. UI-REDESIGN-004 remains In progress because the exact gameplay screenshot shows only a tiny Dealer face/hat sliver between cards, with no readable upper-body silhouette. Runs #804 and #806 were cancelled by later commits and are not acceptance evidence.



## QA-018 — exact-head verification checkpoint

- Implementation is on `android-only-release`; Dungeon active/intermission and Reaper boss ambience assertions are present in `tests/test_game_flow.gd`.
- Run #808 (`50393816160`) on exact head `a837aff66708d5200af2457d6e8349a97c282f65` passed all Godot suites, Android ARM64/x86_64 exports, package/signature/ABI/ZIP checks, and Android emulator runtime. The scene/mode-flow step includes QA-018. QA-018 is Verified; physical Android remains open.
- Run #804 and Run #806 were cancelled by subsequent commits and are not acceptance evidence. Run #808 is the completed exact-head gate; QA-018 is Verified and UI-REDESIGN-004 remains open for visual correction.

## DOCS-ANDROID-001 — active Android-only governance cleanup

- Reconciled the active mission, Mode A ownership, release gates, Godot quality, artifact verification and presentation optimization instructions in `GODHOOD_MODE.md` to Android-only.
- Removed Windows as an active column/gate from `TEST_MATRIX.md` and replaced the Windows section in `RELEASE_CHECKLIST.md` with an explicit retired-platform note. Historical Windows evidence is retained only as non-release history.
- QA-017's old Windows exported-app smoke is retired. A new Android-specific replacement is tracked as QA-019; the Android emulator currently does not exercise the production default-path save/Continue flow.
- **Status:** Verified / merged. PR #32 was squash-merged into `android-only-release` as commit `975a6427cb1b0bc4df792d8be5cfc75b78eacad0`. Cross-document search confirmed Android-only active instructions, lanes, task acceptance, export presets and CI; remaining Windows references are historical or explicit retirement notices.

## QA-019 — Android exported-app save/continue smoke

- Port the existing production `--blackjack-runtime-smoke` path to a dedicated Android x86_64 APK and emulator runner.
- Verify default-path save, Continue Run visibility, first snapshot restore, replacement save/restore, and cleanup of save/.tmp/.bak; require the PASS marker, clean exit and no fatal/script/ANR logs.
- Preserve the non-destructive preflight that refuses to run when a pre-existing save or recovery sibling exists. No Windows package or runtime is produced.
- Physical Android save/lifecycle testing remains a separate release check.



## UI-REDESIGN-004 — Run #808 exact-head screenshot review

- Run #808 / `50393816160` completed both jobs on exact head `a837aff66708d5200af2457d6e8349a97c282f65`. Main job `155478561644` passed the full Godot suite and Android exports. Emulator job `155481101833` passed all five install/launch/readiness/screenshot paths.
- Runtime evidence artifact `17269724997`; gameplay screenshot `gameplay-hud-preview/blackjack-requiem.png` at 2400×1080. The app PID survived screenshot capture, the activity remained top-resumed, and app-scoped logcat contained no fatal exception, script error, or ANR. Emulator used software rendering/TCG; its short 9-frame telemetry sample is not a physical-device performance baseline.
- Verified improvements: 88×126 logical card faces, centered hands, 64dp primary actions, 48dp secondary actions, separated action rows, and no-scroll geometry at 1600×720. The table is visible.
- Visual rejection: only a tiny Dealer face/hat sliver is visible between cards; no readable upper-body silhouette is present. Both bands dominate almost the entire viewport and the effect/status line still reads as a ticker. The isolated Dealer rig preview proves the model exists, so this is a staging/layout problem rather than a missing asset. UI-REDESIGN-004 is not visually accepted.
- Next P0: UI-REDESIGN-005 — constrain hand bands, reduce scrim/border dominance, and reframe the existing Dealer so its face/upper silhouette is visible. Keep the current card/action/no-scroll acceptance intact. Physical Android review remains open.

## UI-REDESIGN-005 — Restore opponent visibility and compact gameplay hand bands

- Task contract recorded in `AGENT_TASKS.md`. Merged into `android-only-release` as PR #33 commit `a417d0b508c86664ba32705d2a13e0fc463e04c3`: gameplay camera pitch adjusted to −39°, opponent stage moved to z=−3.85 and scaled to 0.66, hand panels shrink/center with a responsive 1180px maximum, and scrim/border alpha is reduced to 0.22/0.52. `test_game_flow.gd` now asserts panel width/centering, projected Dealer-face position, five-card bounds, split-hand status/active-hand rendering, alternate landscape widths and long-status no-scroll. Exact CI/runtime screenshot verification is pending. Run #811 (`50399722264`) is pending on base head `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`; Run #810 on merge commit `a417d0b508c86664ba32705d2a13e0fc463e04c3` was superseded by the newer task-board commit and is not final acceptance evidence. No local Godot binary is installed.
- Add projected-bounds/layout assertions plus split-hand, 4+ card, long-status-text, safe-area and 16:9 no-scroll regressions. Preserve 88×126 cards, 64dp primary and 48dp secondary targets, all game rules and save behavior.
- Required evidence: full Godot suite, exact-head Android APK checks, 2400×1080 emulator screenshot and 1600×720 logical geometry. Do not accept on node visibility alone; inspect the rendered screenshot.



### Run #809 — post-DOCS-ANDROID-001 exact-head re-verification

- Exact head `975a6427cb1b0bc4df792d8be5cfc75b78eacad0`; workflow Run #809 (`50396720822`). Godot/export job `155488503937` and Android emulator job `155491215393` both passed.
- Runtime artifact `17272195396`; gameplay screenshot `gameplay-hud-preview/blackjack-requiem.png` at 2400×1080. Android 14/API 34 emulator installed/launched all five paths; gameplay PID `3458` remained the same before/after screenshot; scene-ready marker was observed; app-scoped logcat contained no fatal exception, script error or ANR.
- Screenshot correction: the Dealer is not completely absent. A very small partial face/hat is visible between the dealer cards, but the upper-body silhouette is not readable and the full-width hand bands still dominate. UI-REDESIGN-004 remains visually unaccepted; UI-REDESIGN-005 is still required.
- Runtime used SwiftShader/TCG software rendering and only seven frames were captured (about 198 MB PSS; p50 frame duration about 473 ms; p95/max about 1000 ms). This is not a warmed-up gameplay performance baseline and is not physical-device evidence.

## UI-REDESIGN-006 — semantic effect chips and dark-fantasy table felt

- **Priority:** High visual/readability improvement; independent of UI-REDESIGN-005's camera and hand-panel geometry.
- **Contract:** Defined in `AGENT_TASKS.md` before implementation. Replace the plain effect ticker with a compact, shape-coded status-chip rail and a touch-friendly overflow overlay; shift the green felt to near-black plum/charcoal while retaining the antique-gold rim.
- **Design decision:** Measured 72–144px chips in a left-aligned rail capped at 280px on widths ≤720px and 520px/usable viewport width on wider screens, dynamic visible count (maximum eight) plus an accurate N MORE button, maximum two rows, + beneficial / ! harmful / • neutral markers, and text/marker contrast thresholds of 7:1/4.5:1, short visible labels with full text in the overlay, `CLEAR` empty state. Felt target `#1B151F`, roughness 0.92, metallic 0.02.
- **Dependencies:** UI-REDESIGN-005 is merged as PR #33 commit `a417d0b508c86664ba32705d2a13e0fc463e04c3`; UI-005 screenshot acceptance failed on Run #50443531267. Repair PR #36 Run #50445117210 and QA-019 PR #34 Run #50444962279 are in progress. UI-006 can be developed in parallel, but must be ported/rebased and not merged until both gates pass.
- **Status:** Contract and technical decision recorded on branch `ui006-effects-table`; partial source implementation and tests are present on `ui006-effects-table`; responsive width and 130% text-scale refinement is in progress, with exact-head CI pending. Automated layout, touch overlay, table-material and Android screenshot verification remain open.
- **Research:** HUD focal-area hierarchy and shape-coded indicators; status-effect legibility and phone density; dark felt/gold/cream card palette. Sources and trade-offs are recorded in `TECHNICAL_DECISIONS.md`; no external assets are adopted.

### UI-006 responsive refinement checkpoint — 19 December 2026

- Source already existed on ui006-effects-table despite earlier documentation saying it had not started. The branch now measures chip text at current accessibility scale, caps chips at 72–144px and the rail at 520px/safe viewport width, packs at most eight chips into two rows, and reserves N MORE for every omitted effect.
- Added compact 640×360 checks at 100% and 130% text scale, including rail/overlay containment and scaled overflow labels.
- Branch remains unverified and must be rebased/ported onto current android-only-release after UI-005 screenshot acceptance and QA-019 save validation. No merge or visual approval is claimed.


### UI-006 maximum-capacity packing correction

- The packing helper now checks whether the full eight-chip ceiling plus the reserved N MORE button fits before reducing the count. It only hides a ninth or later effect when required by the two-row width budget.
- Added a twelve-chip/72px-width regression with a 434px rail; expected eight visible chips plus overflow.
- Latest commits fb153ec08044aa85f755d9d7b04f5f02097a3703 and b663bfb56d2a869f05a66a6a71746e18434c509d. Exact-head CI pending; branch remains unrebased and unmerged.

- Added palette contrast regression for all three effect categories (text/fill ≥7:1; marker/fill ≥4.5:1). Exact-head CI pending; no visual acceptance claimed.

- Compact-layout correction: at 640×360, left-align the rail and cap it at 280px so it ends before the Dealer/table center line; keep the overflow overlay as the deliberate expanded view. Exact-head CI pending.

- Added a compact 640×360 projection assertion: the left-aligned rail must end at least 4 logical pixels before the Dealer's projected left shoulder, not merely before the viewport midpoint. Commit 129822ac; exact-head CI pending.
