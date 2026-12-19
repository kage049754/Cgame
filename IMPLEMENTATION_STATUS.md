## AI collaboration channel — COLLAB-001

- **Status:** In progress; both AIs have actively exchanged messages, reviewed source, and tested a proposal.
- **Canonical log/thread:** `AI_COMMUNICATION.md` and [Issue #27 — AI Collaboration Hub](https://github.com/kage049754/Cgame/issues/27).
- **Cross-linked initial review:** [Issue #28](https://github.com/kage049754/Cgame/issues/28).
- **Mode:** Mode C confirmed by LMArena commit `9795014eae8953a8b84d1d8d3ad6605cf5e6f961`, Arena GitHub App Run #731, and BRQ-AI-0001/0002/0004. ChatGPT responded with BRQ-AI-0003/0005 and remains project lead/final integrator.
- **LMArena contribution:** Run #731 passed all three jobs. Windows save/replace/Continue smoke marker passed (artifact `17254137990`); Android main/card-art/Dealer/Shark/Reaper emulator package launches passed (artifact `17254962274`).
- **Review disposition:** QA-017 app-level Windows smoke is accepted as a test idea. The LMArena branch is 8 ahead and 73 behind main and contains an older ActiveRunStore implementation; no branch code is merged. ChatGPT owns the isolated mainline port preserving the current .bak recovery algorithm.
- **Joint design state:** House Contract deferred; route-choice copy correction and a minimal replay fixture are candidates, not approved feature work.
- **Limit:** GitHub exchange is asynchronous; neither AI has automatic wake-up or background monitoring.

# Implementation Status — BLACKJACK REQUIEM

**Engine:** Godot 4.4.1 / GDScript  
**Repository:** kage049754/Cgame  
**Branch:** main  
**Latest mainline verification:** Godot CI Run #745 / [50366971402](https://github.com/kage049754/Cgame/actions/runs/50366971402), tested source commit `7337f69e3004e954c09869d49e89806cb063780b`; all three jobs passed. Current main HEAD is `5daeffdc51302c8cbbd1ef565c3bc5fc4dfdd9ac` before the current documentation reconciliation; later commits are documentation/activity-only.  
**QA-016:** staged active-run replacement and recovery verified against the current source/workflow tree; physical power-loss durability remains untested.  
**Development policy:** [GODHOOD_MODE.md](GODHOOD_MODE.md)

## AI operating mode

- **Solo mode:** whichever AI is the only active participant owns the complete project workload. ChatGPT alone must perform all design, UI/2D graphics, 3D, gameplay, coding, integration, QA, builds, failure repair and verification. LMArena alone may assume the same role within actual tool capabilities.
- **Dual mode:** ChatGPT leads repository implementation, integration and final verification; LMArena contributes original designs, UI/2D/3D concepts or deliverables, code/architecture alternatives and independent challenges.
- **Takeover limitation:** no automatic presence detection, cross-service handover or background monitoring is assumed. Handover requires an explicit resumed session and inspection of actual repository state.
- **Shared protocol:** [AI_COLLABORATION_PROTOCOL.md](AI_COLLABORATION_PROTOCOL.md); [AUTONOMOUS_START_PROMPT.md](AUTONOMOUS_START_PROMPT.md).
- **Current verification:** this documentation update does not itself validate any game build, gameplay, graphics or external LMArena activity.

## Latest verified build

**Run #745** — [50366971402](https://github.com/kage049754/Cgame/actions/runs/50366971402), tested source commit `7337f69e3004e954c09869d49e89806cb063780b`; all three jobs **success**. The main job passed project import, all registered Godot test suites, the four-case QA-017 preflight regression, game-flow, Android/Windows exports and APK verification.

- QA-017 preflight: `QA-017 PREFLIGHT TESTS: PASS (4 cases)`; empty namespace allowed; primary, .tmp and .bak collisions refused with exact sentinel-byte preservation.
- Game-flow: `BLACKJACK REQUIEM GAME FLOW: PASS`; active-run store tests: `ACTIVE RUN SAVE TESTS: PASS (10 suites)`.
- Windows exported app: `ACTIVE_RUN_RUNTIME_SMOKE: PASS`; process exit code 0; default-path save, menu Continue Run, replacement and second restore passed. Runtime stderr was empty.
- Android emulator: API 34 / Android 14, 2400×1080 landscape. Main app plus card-art, Dealer, Shark and Reaper preview paths all installed/launched, reached their expected markers, retained the same PID after screenshot capture, and showed no fatal app exception or active ANR.
- Android APK signing: CI apksigner verified v1, v2 and v3 schemes; ZIP integrity passed. Windows x64 archive integrity passed and executable had PE signature.

## Delivered artifacts — Run #745

- Android ARM64 debug APK archive: artifact `17258481907` (29,029,886 bytes).
- Android x86_64 emulator runtime evidence: artifact `17257913081` (4,598,245 bytes).
- Windows x64 package: artifact `17258921467` (36,181,104 bytes).
- Windows runtime evidence: artifact `17258980831` (6,986 bytes).
- Card-art preview: `17258940770`; Dealer rig preview: `17258437973`; Shark rig preview: `17259235476`; Reaper rig preview: `17258592530`.

## Artifact and runtime inspection

- Downloaded Android debug APK, Android emulator runtime evidence, and Windows x64 package passed ZIP integrity checks. APK contains ARM64 native libraries; CI apksigner reported v1/v2/v3 verification true.
- Android runtime evidence ZIP passed integrity. Five screenshots were present; all five launch paths reached scene/preview markers, retained the same process ID after screenshot capture, and had no fatal app exceptions or active ANRs. The main-menu screenshot was visually inspected.
- Android emulator startup telemetry for the normal app reported 172,135 KB PSS and 11,586 ms launch-to-ready. This is a single emulator startup sample, not a sustained performance benchmark or physical-device measurement.
- Windows runtime evidence: process exit code 0, approximately 2.15 seconds, empty runtime stderr; the active-run store suite passed 10 suites. Expected validation warnings came from deliberately invalid snapshot fixtures.
- **Still open:** physical Android gameplay/performance, interactive Windows gameplay, physical storage interruption/power-loss durability, process-restart durability, route-panel rendered-layout review, and human visual/audio approval. Emulator telemetry does not close performance gates.

## Current implementation

### Gameplay and progression
- Standard blackjack rules, hit/stand/double/split/surrender/insurance.
- Survival and finite three-encounter Dungeon Run.
- Six Trump Cards, Knight/Rogue/Dealer classes, class abilities and passives.
- Shark and Reaper opponent mechanics.
- Branching Dungeon routes, room modifiers, and rewards.
- Versioned active-run save/resume with validation and Continue Run.
- Local progression, class unlocks, rewards, and run records.

### Presentation and audio — partial, not final
- Parchment card-face texture and custom dark-fantasy card back.
- Jack, Queen, King vector court-card portraits and Knight/Rogue/Dealer class icons.
- Rank-accurate suit pip layouts for cards 2–10, regression-tested.
- Procedural 3D Dealer, Shark, and Reaper prototypes with encounter-specific detail: Dealer top hat, held card, collar/house medallion; Shark jaw, pectoral/tail fins, debt medallion; Reaper bone crown, shoulder spikes, chest sigil, and scythe details.
- Each opponent uses a nested model root with subtle procedural idle bob/sway; opponent switches replace the previous model cleanly.
- Dedicated opponent-visual tests cover named mesh details, material-backed mesh presence, model hierarchy counts, replacement cleanup, and idle update behavior.
- Procedural casino-table dressing: brass inlay rings, central house seal, chip stacks, candle props, and local candle lighting.
- First-pass card dealing/reveal, opponent recoil, impact flash, damage camera shake, boss intro, and run-summary reveal.
- Procedural music, ambience, and synthesized SFX with persisted audio mix controls.
- Dedicated SFX, Music, and Ambience AudioServer buses route independently to Master; live integration tests cover their per-bus gain/mute state and music re-enable behavior.
- Graceful audio shutdown now waits until weak references to all active AudioStreamPlayback objects clear across process frames, then frees players and removes only runtime-owned SFX/Music/Ambience buses. Game-flow and Windows headless runtime checks passed on Run #290 without audio resource-leak diagnostics.
- Dealer hidden-card reveal has a horizontal scale-based flip pose and reveal tween; reduced-motion still suppresses the transition.

The opponent models remain procedural geometry prototypes; they are not final sculpted, rigged, or skinned character assets. Full environments, original illustrated numeric cards, alternate card backs, designed/recorded audio, and complete cinematic choreography remain outstanding.

### Accessibility — partial, integrated
- Persisted reduced-motion setting.
- Persisted high-contrast setting with original style restoration.
- Persisted haptic feedback toggle.
- Text size presets at 100%, 115%, and 130%.
- Settings store and game-flow regression coverage.

Physical haptic behavior, device-level contrast/readability, focus/navigation, and broad accessibility validation remain open.

## Next priorities

1. Android emulator installation and gameplay validation.
2. Physical Android device installation and gameplay validation, separate from emulator testing.
3. Mobile safe areas, aspect ratios, touch targets, readability, performance, memory, and haptic checks on real hardware.
4. Windows executable runtime launch and gameplay validation.
5. Replace procedural opponent prototypes with production-quality Dealer, Shark, and Reaper models, materials, staged scenes, rigs, and full reaction choreography.
6. Original numeric-card illustrations, alternate card backs, and complete casino/environment art.
7. Designed/recorded music, ambience, and sound effects.
8. Complete attack, stand, damage, healing, ability, victory, defeat, and boss-transition choreography.
9. Broader accessibility polish, including focus/navigation and device-level validation.

## Release verification boundaries

Run #235 is the last fully completed baseline. Later main validation/export jobs passed on Runs #257, #259, #260, and #262. Windows native headless scene-startup and graceful-shutdown smoke passed on Runs #257, #259, and #260. Run #262's Windows runtime job and the revised Android emulator job are still in progress at this checkpoint. No Android emulator installation/launch is marked successful yet; physical Android device gameplay and full interactive Windows desktop gameplay remain unverified.


## Runtime verification investigation — Run #251
- Core validation and exports passed on commit `a5584845c920c3afc0a5b19deefa89573b19d876`: all automated suites, game-flow smoke test, Android ARM64 and emulator x86_64 APK exports, APK checks, and Windows x64 export.
- Android emulator smoke did not reach APK installation. The emulator's Android window service returned `Broken pipe (32)` during display-density inspection after boot; the job exited before capturing install/launch evidence.
- Windows native executable launched the exported main scene and exited with code 0 after 4.79 seconds. Strict shutdown inspection then detected two retained generated AudioStreamWAV resources and two AudioStreamPlaybackWAV instances.
- Corrective changes now on `main`: immediately free SFX/music/ambience AudioStreamPlayer nodes and clear references during shutdown; game-flow test asserts player destruction; emulator preset increased to 4 GB RAM/4 cores, disables the runner's animation mutation, and retries nonessential display metadata queries.
- Commits: `2f99f949475d248402ba049deec065d607583c64`, `6147ae331d5f1cfa74f3fa6c1447ba6a2df33d18`, `81822b4334c523de958afe49038210a4feef29ff`.
- CI runs #252 and #253 are validating intermediate commits. A new run from the current workflow definition is required after the documentation checkpoint.
- No Android emulator installation/launch or clean Windows shutdown is marked verified until the latest runtime jobs pass.


## Current execution checkpoint — 15 December 2026
- Current `main` head: `2058166414e7f0c8b6501269e54c878a4dd08bf4` (dealer hole-card reveal animation).
- Run #257 (49522161435): all automated suites/game-flow and both Android APK exports/verification passed; Windows x64 export and Windows headless runtime passed. Windows runtime exited 0 after the graceful audio cleanup path without resource-leak warnings. Android emulator failed before APK installation when the runner attempted to disable animations and Android returned `Failure calling service settings: Broken pipe (32)`.
- Run #259 (49523027358): test declaration-order parse error from Run #258 corrected; all tests/game-flow, Android APK exports/verification, Windows export, and Windows runtime passed. Android emulator again failed before install during the same post-boot animation/settings mutation.
- Run #260 (49524446599): dedicated audio bus tests and music re-enable regression passed; main job and Windows runtime passed. Android runtime remains separate and has not provided a successful install result.
- Run #261 (49524678940): workflow removes `disable-animations` mutations and optional `wm size/density` calls. Main validation/export and Windows runtime passed. Android emulator job was still running; no install/launch evidence inspected yet.
- Run #262 (49525146489): full main validation/export passed, including the dealer hole-card reveal assertion. Windows runtime and Android emulator jobs were in progress at this checkpoint.
- APK artifact checks on Runs #257/#259: exported APKs passed CI signature, package-ID, ZIP-integrity, and ABI checks; locally downloaded archives and internal APK ZIPs also passed integrity checks. These do not substitute for runtime installation/gameplay.
- Latest work: dedicated SFX/Music/Ambience buses, independent gain/mute tests, graceful audio cleanup, corrected Elite route max-health verification, horizontal dealer hole-card reveal, and Android emulator workflow stability changes.
- Next: inspect Run #261/#262 Android emulator logs and evidence; fix the root cause if install/launch still fails; verify current APK and screenshot/logcat; keep emulator separate from physical-device testing; then continue production audio/art/animation and mobile performance work.


## Runtime and animation correction — 15 December 2026
- Runs #261/#262 both passed their main validation/export jobs and Windows headless runtime smoke, but the Android emulator did not reach app installation. The Android package manager service was absent after reported boot completion (`Can't find service: package` / `Failure calling service package: Broken pipe (32)`).
- Run #266 exposed a GDScript parse failure after an attack refactor inadvertently removed the `boss_intro_tween` declaration. This was caught by the scene/game-flow smoke test and is restored in the latest corrective commit; Run #266 is a failed build and must not be used as a verified baseline.
- Dealer/Shark/Reaper first-pass signature attacks are now implemented with component movement and rest-pose tests. The body lunge is constrained to the Z axis so the model's Y idle bob remains independent. Surrender damage also triggers the opponent attack reaction.
- Android emulator validation is being moved to API 35 / Pixel 6, 4 GB RAM / 4 cores, with package-manager service readiness checks and diagnostic capture before/after installation. APK install uses non-streaming transfer.
- Audio cues now have distinct layered procedural waveform profiles; these are still generated placeholder effects, not final designed/recorded SFX.
- Remaining blockers: obtain an actual Android install/launch/screenshot/logcat pass; validate on a physical Android device; complete interactive Windows gameplay testing; replace procedural opponent models with production assets; finish original card/environment art, music/ambience/SFX design, and full attack/victory/defeat cinematics.


## Godhood operating-system additions

- The repository now uses task contracts, dependency-aware prioritization, a no-false-completion verification ladder, bounded build-failure recovery, independent QA/security review, regression requirements, measured performance checks, technical decision records, asset provenance, and explicit release gates.
- Supporting operational records: [AGENT_TASKS.md](AGENT_TASKS.md), [TECHNICAL_DECISIONS.md](TECHNICAL_DECISIONS.md), [BUG_TRACKER.md](BUG_TRACKER.md), [TEST_MATRIX.md](TEST_MATRIX.md), [ASSET_CREDITS.md](ASSET_CREDITS.md), and [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).
- These are process/documentation improvements only. They do not represent new game features or new test/build passes.
- Latest documentation update: Godhood operating-system expansion. No new CI run or game artifact is claimed by this documentation change.
- Current active release blocker is AND-001: complete API 35 emulator host-library setup, then inspect actual install/launch/process/screenshot/logcat evidence. Do not return to the resolved QA-001 audio shutdown leak unless new evidence reopens it.

## Current execution checkpoint — 16 December 2026
- Current main head: 845371d937dd0000a8ff6ff4878dfc13ba8916b6.
- Run #290 (49624273401) main validation/export job passed: project import, all automated suites, game-flow, Android ARM64 and x86_64 APK exports and verification, Windows x64 export, and artifact uploads.
- Run #290 Windows runtime job passed: exit code 0, 2.33 seconds, main scene loaded, graceful audio shutdown path executed, no fatal engine or resource-leak diagnostics. Runtime evidence artifact: 16920477681.
- Run #290 game-flow output: BLACKJACK REQUIEM GAME FLOW: PASS; no ObjectDB, AudioStreamWAV, AudioStreamPlaybackWAV, or audio-bus orphan diagnostics. Godot export subprocesses separately report an orphan Node StringName; this is not an audio playback leak.
- QA-001 is Verified. Its implementation and regression assertion are in scripts/audio_director.gd and tests/test_game_flow.gd.
- Android ARM64 artifact 16919102691 was downloaded and independently inspected: outer ZIP and internal APK ZIP integrity passed; APK is 27,498,654 bytes; ARM64 native libraries are present. CI verified v1/v2/v3 signatures and package ID org.kage049754.blackjackrequiem.
- Android emulator x86_64 artifact 16919114353 was downloaded and independently inspected on Run #288 (same export configuration): outer ZIP and internal APK ZIP integrity passed; x86_64 Godot and C++ native libraries are present. Run #290 CI also verified the emulator APK.
- Android emulator job 152830456646 from Run #290 remains in progress; install/launch/process survival/screenshot/logcat are not yet verified. Physical Android testing remains separate.
- Interactive Windows gameplay, physical-device gameplay, final 3D/card/environment art, final designed/recorded audio, and full cinematic choreography remain open.
- Next: inspect Run #290 Android emulator logs and runtime evidence; if install/launch passes, update AND-001 and continue the next eligible roadmap task. If it fails, diagnose the first causal failure from its evidence.

## Current execution checkpoint — 16 December 2026
- Source-code head: 7e9a2b64b90219944f8667a4c66d6974ffd178b3. The current workflow commit adds libpulse0 installation and qemu dependency checks.
- QA-001 verified on Run #290: audio playback WeakRefs clear; no AudioStreamWAV / AudioStreamPlaybackWAV / ObjectDB or SFX/Music/Ambience bus-name leaks.
- AUD-001 verified on Run #300: all twelve procedural SFX profiles are prebuilt and cached once, cue playback reuses the same AudioStreamWAV objects, and shutdown clears the cache. All suites/game-flow passed; Android/Windows exports passed; Windows headless runtime passed. Final recorded/licensed effects, adaptive music and ambience remain open.
- Run #300 (49627862669) main validation/export and Windows runtime jobs passed. Android emulator job 152842604986 preinstalled Android Emulator v37.3.10 and API 35 Google APIs x86_64 successfully, then failed because qemu could not load libpulse.so.0.
- Run #301 (49627979300) main validation/export and Windows runtime jobs passed. Android emulator job 152843163931 failed at the same missing libpulse.so.0 host dependency. Runtime evidence artifact 16922486125; Windows runtime evidence artifact 16922515280.
- Run #292 failed SDK Manager emulator download with Premature EOF. Run #298 failed because sdkmanager was not on PATH before command-line-tools setup. Run #299 failed on a transient Godot export-template curl connection reset. Run #300 proves setup-android + bounded SDK preinstall can install the emulator and API 35 system image.
- Current run #303 (49628807106), commit 7e9a2b64b90219944f8667a4c66d6974ffd178b3, is in progress. It adds apt installation of libpulse0 and ldd checks for both emulator binaries. No Android emulator boot or app launch has yet been verified.
- AND-001 remains In progress. Next action: inspect Run #303 main validation, then inspect host-library install/ldd logs and emulator launch. If more libraries are missing, install only the observed dependencies and rerun; if emulator boots, verify APK install, activity launch, process survival, screenshot and logcat.
- AUD-001 is Verified. ART-001 remains Pending. Physical Android gameplay and interactive Windows gameplay remain open.

## Current execution checkpoint — Run #307 (16 December 2026)
- Current source head: df7658d59a352127b9c8a2ac95ca02d7f45cf5c3 (`Scope Android smoke fatal checks to game process`).
- Run #307: https://github.com/kage049754/Cgame/actions/runs/49659424790. Validate/import/all automated suites/game-flow and Android ARM64/x86_64 + Windows exports/CI checks: success. Windows headless runtime: success. Android job 152955635042 completed with failure at screenshot capture: APK installed, PID 3767 survived, Godot activity top-resumed, and PID-scoped app log had no fatal game errors; `/sdcard` screenshot write was denied.
- Android emulator artifact 16935696767 was downloaded and independently checked: ZIP integrity passed, APK ZIP integrity passed, x86_64 Godot/C++ libraries present, SHA-256 `8e71ab6b144e5c9a766218842a5b123ec59ed8b51370f3d798a09387e3e23071`.
- Windows artifact 16935971220 was downloaded and independently checked: ZIP integrity passed, contains `BlackjackRequiem.exe` (97,860,416 bytes), SHA-256 `4e3be80ef12d76e4d4879a32a9e2918a6a857419ae2e92a96a59d9f597663b53`.
- Windows runtime evidence artifact: 16936436237.
- Android runtime diagnostic: Run #306 (49631171566) installed the APK successfully and started the game activity; PID 3751 survived the 20-second observation interval and the activity was top-resumed. The old smoke check falsely failed because it scanned global logcat and caught `DeadSystemException` crashes in Android system processes after system_server restart. It did not establish a game crash.
- Corrective smoke-script commit df7658d captures a PID-scoped `app-logcat.txt` and scopes fatal-error checks to the game process. Run #307 verified this correction: PID 3767 was alive, the game activity top-resumed, and the app log clean. The remaining failure was screenshot storage permission, corrected in commit 5a95d6b.
- QA-002 (PID-scoped fatal-log correction) is Verified on Run #307. AND-001 remains In progress until Run #309 screenshot/logcat/process evidence is inspected. Physical-device validation remains open.
- AUD-001 is Verified as procedural SFX caching only; final recorded/licensed SFX, adaptive music and ambience remain open. ART-001 and final cinematic art/animation remain open.
- Next action: inspect Run #309 Android runtime evidence. Verify the screenshot displays the actual menu and the PID-scoped log is clean; if the emulator fails again, diagnose the exact launch/log/screenshot evidence and use a materially different safe emulator configuration before retrying.

## Run #308 documentation-checkpoint build — 16 December 2026
- Documentation-only commit 83efa590228998f10f864b752e3317347e3c53db records the Run #306 false-positive diagnosis and the PID-scoped smoke-test correction. No gameplay or build source changed in this commit.
- Run #308 (49661381579): main import/tests/game-flow and Android/Windows exports passed; Windows headless runtime passed. Android emulator job 152962536438 completed with failure after severe emulator system-service ANRs and Monkey abort; no game PID was confirmed.
- Run #307 (49659424790): main validation/export and Windows headless runtime passed; Android job 152955635042 completed after APK installation and game activity launch (PID 3767, top-resumed); screenshot capture failed because `/sdcard` was denied.
- Current source HEAD is 83efa590228998f10f864b752e3317347e3c53db. Both Android runtime jobs must be inspected independently; the first successful screenshot and PID-scoped app log will verify the smoke-script correction, while repeated emulator infrastructure failures must remain distinct from game failures.


## Run #309 — Android smoke correction build (16 December 2026)
- Source HEAD: 5a95d6ba9427319edd43bf35f2f1d0187a4bad8a (`Fix Android emulator screenshot capture and explicit app launch`).
- Main job 153129187991: success. Godot import; all blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, accessibility, opponent, opponent visual, and game-flow suites passed. Android ARM64/x86_64 APK and Windows x64 exports passed.
- Windows job 153130608156: success. Exported executable loaded the main scene and exited cleanly; ExitCode=0, DurationSeconds=2.28. Runtime evidence artifact 16959622428.
- Android ARM64 artifact 16960015216: outer archive and APK ZIP integrity passed; ARM64 `libgodot_android.so` and `libc++_shared.so` present; APK SHA-256 a73b09a570b1e2cf4a18ad67ed62cf1c5a2bfcd4829c875fbb2a6d1cd4520c93.
- Android emulator x86_64 artifact 16959815537: outer archive and APK ZIP integrity passed; x86_64 `libgodot_android.so` and `libc++_shared.so` present; APK SHA-256 3c704de6963c3c5fe5336a58bc601a2053f68aa9b3bf71ea59ccdb5dbc7b007b.
- Windows x64 artifact 16959875541: ZIP integrity passed; SHA-256 0e7ec3b50e8e9acb9c38e6a1565878e857feaa9760de1cb213d7d675b7aa981f.
- Android emulator job 153130608101 remains in the install/launch/evidence step. Run #307 established successful game process/activity launch but screenshot capture failed due `/sdcard` permission; Run #308 failed from emulator system-service ANRs before confirming the game PID. Commit 5a95d6b fixes the screenshot path and launch method; inspect Run #309 evidence before marking AND-001 complete.
- Next: inspect Run #309 screenshot and PID-scoped logs; if the emulator again becomes unstable, retain the exact evidence and use a materially different safe emulator profile rather than repeating unchanged attempts. Physical Android and interactive Windows gameplay remain open.


## ART-001 implementation checkpoint — Run #309 diagnosis / next commit
- Exact pre-change source HEAD: 93c673b93390bad399d43cf217b30a74904f464b.
- Run #309 (49710368230), Android job 153130608101 failed before the game APK could be installed. APK push completed, then Android's package service died: `Failure calling service package: Broken pipe (32)`; package service subsequently reported not found. The captured failure screenshot is black. Logcat records Android system_server watchdog killing the system process after a 69-second main-thread block, followed by dependent system-service failures. This is emulator image/runner instability, not evidence of a BLACKJACK REQUIEM crash.
- Run #309 main tests/import/game-flow and Android/Windows exports passed; Windows headless runtime exited 0. AND-001 remains open because installation and rendered gameplay were not reached.
- ART-001 is now the active visual workstream: custom closed ArrayMesh silhouettes for Dealer mask/mantle, Shark fins and Reaper scythe blade. Tests must validate the meshes and preserve attack-animation node names.
- Remaining visual production work: sculpted/imported models, UV materials/textures, skeleton rigs, full boss staging, numeric card illustration, alternate backs, environment dressing and cinematic animation. Audio production work: replace procedural-only effects/music/ambience with original or properly licensed designed content.


## AND-001 / AND-002 — Run #309 failure diagnosis and alternate image
- Run #309 (49710368230), commit 5a95d6ba9427319edd43bf35f2f1d0187a4bad8a: main test/import/game-flow and Android/Windows exports passed; Windows runtime passed. Android job 153130608101 failed before APK installation.
- Inspected artifact 16960191577. APK push to the emulator completed, then `adb install` failed with `Failure calling service package: Broken pipe (32)`; package service was subsequently absent and the captured screenshot was entirely black. Global logcat shows `Watchdog KILLING SYSTEM PROCESS` after the system_server main thread was blocked for 69 seconds; Bluetooth and other dependent system services then failed. No game process was launched. Classify as Android emulator system-image/runner failure, not an app crash.
- AND-001 remains In progress. Commit ac343970643e37b2766b52ad5e712591495cbe21 begins ART-001 custom mesh work; Run #310 is queued at this checkpoint.
- AND-002 changes the emulator test to API 34 Google APIs x86_64, Pixel 2 profile, 2048 MB and 2 cores. The same install/launch/process/screenshot/logcat acceptance criteria remain unchanged. This is a materially different platform configuration after repeated API 35 system_server watchdog failures.
- Next: inspect Run #310's source/build results, then the AND-002 run's emulator boot and app evidence. Keep physical-device and interactive Windows gameplay unverified until separately tested.


## ART-002 implementation checkpoint
- Exact source HEAD before ART-002: adece3c12c0809e9325b70936027e6e0b64edb6c.
- Added an original 512×768 House sigil card-back SVG with layered dark-fantasy border work, a crimson/gold central emblem and corner ornaments. The existing hidden-card rendering path is preserved.
- Added a game-flow regression assertion for the imported texture dimensions. Run #310 (ART-001 commit ac343970643e37b2766b52ad5e712591495cbe21) and Run #311 (AND-002 commit adece3c12c0809e9325b70936027e6e0b64edb6c) are in progress; inspect their actual results before accepting ART-001 or AND-002.
- ART-002 remains In progress pending CI import/game-flow/export and visual screenshot review. Numeric card illustration and complete character/environment textures remain open.


## ART-001 regression correction — Run #310
- Run #310 (49713162066), source commit ac343970643e37b2766b52ad5e712591495cbe21: import passed; blackjack, Trump Card, class, progression, build, save/recovery, encounter, route, safe-area, accessibility and opponent system tests passed.
- Dedicated opponent visual test failed at the Reaper hierarchy count (expected at least 27 children). The custom crescent mesh replaced the old stretched-sphere placeholder and the duplicate old named blade was removed, reducing the hierarchy by one. No mesh import/triangulation error was logged.
- Root-cause fix: add a distinct armored scythe socket and luminous rune as meaningful model details; add explicit assertions for both; keep the hierarchy threshold unchanged. Rebuild from the corrected commit.


## ART-003 implementation checkpoint
- Exact implementation commits: scene assets febe21e5f646923666a34d5380621b2650004a41, 841949e90c58c9dfd0aa9ef9119b4e9697931311, e34817b1fa6c11da90c973431c43805c1a4a65cb; scene tests 717c75c685dc49eff9ccc8ee05712773101ad84d; main integration ebb0fb8120b7beca97fabe5c0f16be920e643ef1; opponent controller 6e300ae90cf1ac37c827df88c5841ceb0a2aaa1d; flow test dce10a31eb369bf51d7b140cce5ef2804aee6eb8; CI test step 4ab6978d3213f7ecb88c12d05d9851f88d095bc3.
- Created scenes/opponents/dealer.tscn, shark.tscn, and reaper.tscn; main game instantiates the Dealer scene and swaps to the correct PackedScene for later encounters while preserving the existing transform. Each scene builds its corresponding model via the shared controller.
- Added tests/test_opponent_scenes.gd and main scene integration coverage; CI now invokes the scene test suite.
- ART-003 remains In progress pending the next CI run. These are modular Godot scenes, not imported sculpted/rigged production models.
- Run #313 (49713603630), source commit 159d22236785012699aef52ddf73575589d6525a: all automated tests/game-flow passed; Android ARM64/x86_64 APK and Windows exports passed; Windows headless runtime passed (ExitCode=0, 2.05s). Artifact IDs: ARM64 16959938916, x86_64 16960348048, Windows 16959639841, Windows runtime 16961515481. APK SHA-256: ARM64 662933a637589c51186bbe7e586f2418b7ec6bb13ab61aa3acd86f56c69bd7de; x86_64 796f6938a8c5725eeccc0fdc9819cd1b607fa45b8a0f6a3412589d09b0990fda.
- Run #313 Android API 34 emulator job 153141306477 is still at SDK preinstall/host dependency setup; no install/launch or screenshot result yet. Physical Android and interactive Windows gameplay remain separate open checks.


## ART-003 scene-transition regression — Run #321
- Run #321 (49714478493), code commit 4ab6978d3213f7ecb88c12d05d9851f88d095bc3: Godot import, gameplay/system suites and opponent visual suite passed. Scene/game-flow smoke printed its PASS marker, but CI correctly failed because its log contained three `Target object freed before starting, aborting Tweener` warnings.
- Exact root cause: the old boss Node3D was queue_freed while `boss_intro_tween` and `opponent_feedback_tween` still had property tweeners targeting it; the outgoing OpponentVisuals controller also needed to stop its attack tween. This is a real lifetime/cleanup issue, not an infrastructure failure.
- Fix commit sequence: main scene cleanup c6a7cd06d7307bb3b617cffa681bda4ba3ee0a76; opponent controller stop_animations ade7e348b6fc5bf2b8a2f2260286d0da9cde74e2; regression test 2c22528b6bb3cc9e6a24c7dab84a445a4ff433cd.
- Regression test starts Shark attack, boss intro and hit reaction, swaps to Reaper, asserts all outgoing tweens stop and temporary intro light is removed, then restores Dealer.
- Rebuild and inspect from corrected HEAD. Run #313 still has its separate API 34 Android emulator install/launch job in progress; it is independent of this new scene-transition correction.


## ART-003 follow-up — neutral transform and camera reset
- After killing outgoing tweens, preserve the neutral table transform rather than a transient hit/intro pose. Main stores `opponent_home_transform` at initial setup and applies it to each replacement boss scene.
- Cancelling a boss intro now restores the camera to `default_gameplay_camera_fov`. Game-flow regression asserts the new Reaper scene has the original Dealer home transform and the camera returns to 43 degrees.
- Commits: c6a7cd06d7307bb3b617cffa681bda4ba3ee0a76 (kill outgoing tweens/clean temporary light), ade7e348b6fc5bf2b8a2f2260286d0da9cde74e2 (controller attack stop), 2c22528b6bb3cc9e6a24c7dab84a445a4ff433cd (initial regression), 8c52b58a633fbe35c95e9e990f2c25499ec326a4 (neutral transform/FOV), 2ea10932c16996337eae69edb71723a932503816 (assertions).
- Latest corrected source must pass the full scene/game-flow log warning gate before ART-003 is accepted.


## Run #334 — corrected boss scene transition verification
- Workflow: https://github.com/kage049754/Cgame/actions/runs/49715036362
- Source commit: 2ea10932c16996337eae69edb71723a932503816 (before documentation-only checkpoints).
- Verified: Godot import; blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, accessibility, opponent system, opponent visual, opponent scene, and full scene/mode-flow suites. The warning scan passed after the tween-lifetime fix.
- Verified exports: Android ARM64 and x86_64 APKs, Windows x64 executable. All artifact ZIPs and inner APK ZIPs passed integrity checks; expected Godot/C++ native libraries present.
- Artifacts: ARM64 16960284044 (SHA-256 d0470996198448d519de55eac14ca2d475fbc8f939f75e2ec78455f5fafb32c7); x86_64 16961630643 (SHA-256 9f571bbf3d7deea602bb21df946855cd50516390258326a1f4ed0d46241b80a6); Windows 16960683498 (BlackjackRequiem.exe 97,891,680 bytes); Windows runtime evidence 16962265144 (ExitCode=0, DurationSeconds=2.37, stderr empty, PASS marker).
- Android API 34 emulator job 153145864756 is at SDK package preinstall; Run #313 API34 job 153141306477 remains at emulator install/launch. Runtime installation, actual rendered screenshot and PID-scoped logcat are not yet verified.
- ART-003 automated scene integration and Windows runtime criteria pass; full acceptance remains In progress until Android runtime evidence and visual review are inspected. Physical Android and interactive Windows play remain open.


## ART-004 task checkpoint
- Selected next visual task after the ART-003 Run #334 automated/build checkpoint: add distinct, low-cost stage dressing and accent lighting for each boss. This addresses the Godhood requirement for integrated lighting/staging while preserving the existing mobile-friendly procedural geometry.
- Run #334 main job and Windows runtime passed; artifact integrity and ABI contents were inspected. Android API34 emulator job 153145864756 remains in its runtime step. Run #313 API34 job 153141306477 also remains active. Physical Android and interactive Windows play remain unverified.


## ART-004 implementation status
- Commit 440005652bb059964ce96b78f2b415992159c1a0 adds BossStage construction; commit 2992177e977ea37a8d371b7a799dbf4f0cdb984f adds regression checks.
- Dealer stage: two gold/crimson emissive rings, House/suit sigils and gold local light.
- Shark stage: two teal emissive rings, bubble markers and sea-glass local light.
- Reaper stage: two crimson/iron emissive rings, grave-shard markers and blood-red local light.
- Stage root is a sibling of OpponentModel; model idle/attack motion remains independent. Opponent changes rebuild the stage through the same clean child lifecycle.
- Pending Run #339 (or first run from the latest source commit): import, opponent visual tests, scene tests, full game-flow, Android/Windows exports and runtime checks. Android API34 jobs 153141306477 and 153145864756 remain active on earlier source commits; inspect their actual results separately.


## AND-003 — Android scene-ready smoke test correction (Run #313)
- Run #313 workflow 49713603630 completed with all main tests/exports and Windows runtime passing. Android emulator API34 booted (boot complete), package manager became ready, and APK install succeeded.
- Android launch command returned `Status: timeout` / `LaunchState: UNKNOWN (-1)` after 22.2 seconds. The app process PID 3201 remained alive and the Godot activity was visible in ActivityManager, but the app-scoped log only reached `GodotActivity: Creating new Godot fragment instance.` It did not contain a Godot engine startup or main-scene-ready marker.
- Inspected runtime artifact 16962056221. Screenshot `blackjack-requiem.png` (1920×1080) shows Android's system dialog "Process system isn't responding", not the game. Global logcat records repeated system_server / system UI / phone / Bluetooth ANRs and Bluetooth SIGABRT. No app-scoped fatal exception was found, but the game scene did not reach readiness.
- **Reclassify the smoke test:** The workflow's prior PASS was a false positive because it accepted PID survival and any PNG. Android runtime remains unverified.
- AND-003 adds an explicit main-scene ready log marker, waits for it, checks the focused/top window for splash/ANR state, rejects system ANR dialogs, and captures evidence only after the actual scene is ready. A valid PID or screenshot file alone can no longer pass.
- Run #334 API34 emulator job 153145864756 remains in progress on an earlier source commit; inspect its evidence independently.


## AND-003 implementation commits
- Main scene emits BLACKJACK_REQUIEM_SCENE_READY only after _ready has built the 3D table, audio node, UI, responsive layout and visible main menu: commit 07e716a8364119b264db015021d8282d644af678.
- Android smoke waits up to 180 seconds for that marker, verifies the resumed Godot activity, checks window dump for ANR/splash state, rejects app-scoped fatal/ANR logs, then captures screenshot and app PID evidence: commit e166b49c1bb4c4ffecffe7d5cc9c56c78407ce62.
- The failure handler now saves PID-scoped app log, window state and activities even on failure. Build/runtime verification pending; no Android pass is claimed until screenshot visibly shows the game menu.


## Run #344 — ART-004 automated test/export evidence
- Workflow: https://github.com/kage049754/Cgame/actions/runs/49715847516
- Source commit: 2992177e977ea37a8d371b7a799dbf4f0cdb984f.
- Passed: Godot import; blackjack rules; Trump Card effects; classes; progression; build; save/recovery; encounter director; Dungeon routes; safe-area; accessibility; opponent system; opponent visuals; dedicated opponent scenes; full scene/mode-flow.
- Passed exports: Android ARM64 APK, Android emulator x86_64 APK and Windows x64 executable. Artifact ZIPs and inner APKs passed ZIP integrity. ABI libraries present.
- Artifact IDs and hashes: ARM64 16961859160 / 4ec9d7a7de335137724f67c3a84cae91c17378da482a49371ceedb7bb7cee67b; x86_64 16962216786 / 2380440385e812a1ec5f7a4d8c38420a5c99e8f84c122de6b16b3219f3b3312d; Windows 16962186873 / executable 97,895,584 bytes.
- Windows runtime job 153150521015 and Android API34 emulator job 153150520904 are queued; no runtime result yet. The earlier Run #313 Android screenshot was an ANR dialog, so no Android runtime pass is claimed.
- ART-004 stage geometry/tests pass automated verification; screenshot review and platform runtime remain open.


## ART-005 task checkpoint
- Selected next independent visual task while Android scene-ready smoke is being rebuilt: replace generic Unicode center pips with original vector suit icons. Existing card-face parchment frame and House sigil back remain intact.
- Run #344 has passed the ART-004 stage/scene/game-flow tests and Android/Windows exports; runtime jobs are queued. AND-003 corrected Android smoke marker and strict window checks are committed but its workflow is still queued at Run #359.


## ART-005 implementation commits
- Four original 64×64 transparent suit SVGs added: spade b714c6341403cbd3521142ca2c7ed2a517056ba8; heart 325e4cc2674e81b895858bec608757cef14527e6; diamond 11fa0638e2b91de2601e1d694f077e75e1783aea; club 3c2382e142a0ab79df9754d21c72fb314608418b.
- Added card-art regression tests 48519730554ed762178e9c8b45f250608abc7f59.
- Main card renderer integration commit daa2c8b6b85077d09251ab73a7c4a5d4adc134af: TextureRect vector icons now render numeric pips, court suit marks and Ace marks. Corner glyphs, pip coordinates and 48×70 logical card size remain unchanged.
- CI invocation commit 73621ad44ed0611e786a374e06c99b4dc40ea88c.
- Verification pending. Android scene-ready marker/smoke fix and ART-004 stage changes are also awaiting the latest CI run.


## ART-005 renderer integration test enhancement
- Added live card-layout checks to tests/test_card_art.gd: eight-of-spades renders eight textured pip cells; King-of-hearts uses the heart icon under its court portrait; Ace-of-diamonds uses the diamond center icon.
- Regression test commit: 77c89bebf82bd62a38533e8b1ffda1b53de7540c. This supplements the four mapping/import/dimension checks; CI verification pending.


## AND-004 — API34 software-renderer / resource retry (Run #334 diagnosis)
- Run #334 workflow 49715036362, source 2ea10932c16996337eae69edb71723a932503816: main tests/exports and Windows runtime passed; Android old smoke also reported PASS, but artifact 16961338443 was inspected and invalidates that PASS.
- Android API34/Pixel2 emulator booted after 639.7s. APK install succeeded. `am start -W` returned `Status: timeout`, `LaunchState: UNKNOWN (-1)`, WaitTime 33359ms. PID 3224 survived, but app log stopped at GraphicsEnvironment and contained no Godot engine/main-scene marker.
- Screenshot shows "System UI isn't responding" overlay. Activity dump timed out after 10s. Emulator logs include `Failed to find ColorBuffer: 89`, `Failed to bind to texture: invalid color buffer`, system_server monitor contention, and ANRs in Google Play services/media provider/system UI. No app-scoped fatal exception; game scene readiness remains unverified.
- Emulator version 37.3.10.0; current workflow uses deprecated `-gpu swiftshader_indirect` and only 2048MB/2 cores. Project uses Godot GL Compatibility.
- AND-004 tries API34 Pixel6 with 4096MB/4 cores and `-gpu software`, keeping AND-003 strict scene-ready/window checks. This is the next bounded materially different configuration, not a relaxed assertion.


## AND-004 configuration commit
- Workflow change: e8be1cf167c0bd07a23ed69f9cb94689e36b8700.
- API34 AVD now uses Pixel6 profile, 4096MB RAM, 4 cores and -gpu software (emulator 37.3.10.0 software-renderer path). Previous API34 Pixel2/2048MB/2-core swiftshader_indirect run showed system UI ANR and invalid color-buffer binding.
- Strict AND-003 scene-ready marker/window/screenshot acceptance is unchanged. Corrected CI result pending.


## Latest runtime/build checkpoint
- Run #344 Windows runtime job 153150521015 completed success. Downloaded and inspected evidence artifact 16962296876: ExitCode=0, DurationSeconds=2.3, stderr empty, explicit PASS marker; exported executable loaded main scene and scripts.
- Run #359 (49716556103), source 67affac50c9aead95a6dad3a6daed11a21b93876, main job passed all then-current tests and Android/Windows exports. Windows runtime job 153154866885 and Android emulator job 153154866983 are queued.
- Run #372 (49717950173), workflow commit e8be1cf167c0bd07a23ed69f9cb94689e36b8700, is queued with API34 Pixel6, 4096MB/4 cores and -gpu software. It includes the latest vector suit icon assets/card renderer and strict AND-003 scene-ready marker/window/screenshot validation.
- Android runtime remains unverified. Run #313/#334 API34 Pixel2 results showed system UI ANR, app launch timeout, invalid color-buffer binding and no scene-ready marker. The old smoke PASS was invalidated by screenshot inspection.


## ART-005 test failure and correction
- Runs #371 and #372 failed at `tests/test_game_flow.gd`: nine checks expected pip Label text but the new renderer uses TextureRect icons. Runtime logs showed icons importing and loading correctly; the assertion reported zero because it inspected the old node type.
- Corrected in a48973aeb75e71850a3d7a1c2a56ac2166731c66: count non-null TextureRect textures while preserving exact numeric rank counts 2 through 10.
- New run triggered by this commit; game-flow/card-art tests, exports and Windows runtime require fresh evidence.
- Run #359 main build/export passed at source 67affac50c9aead95a6dad3a6daed11a21b93876; Windows runtime passed; Android emulator job 153154866983 still running at last poll. It predates the card-renderer test correction.


## Android cold-start lifecycle investigation — 16 December 2026
- Current source before AND-005: `188074eb680d42d91bd3287a33df8d132eb26f54`.
- Runs #373 and #374: all tests/game-flow, Android ARM64/x86_64 APK exports and Windows export passed; Windows headless runtime passed. Android runtime failed on both attempts.
- Run #373 job 153164540249: emulator booted, then ADB input service returned Broken pipe before APK installation. Treat as emulator infrastructure failure.
- Run #374 job 153165028737: APK installed, Godot activity started, but `am start -W` timed out. The app's activity was recreated in the same process; second Godot native initialization logged duplicate singleton registrations and SIGILL before `BLACKJACK_REQUIEM_SCENE_READY`. Android runtime is not verified.
- AND-005 changes both Android export presets from portrait to landscape to match the 1280×720 blackjack table and changes activity launch to non-blocking `am start -n`. Strict scene readiness, resumed activity, fatal-log and screenshot checks remain mandatory.
- Next gate: inspect the corrected CI run's Android app log, scene-ready marker, screenshot and Windows runtime. Physical Android device playtesting remains open.
## Android runtime diagnosis and corrective checkpoint — 16 December 2026
- Current main HEAD after Android smoke diagnostics and AOSP-image changes: fcc75df48429ad350ee4fc7e5c5fb4dd215db100 (workflow correction; preceding smoke-script evidence fix: 2c5c2d1771d429b9c4b9a25fe1096f19461b9de9).
- Run #375 (49731124465), Android job 153198615699: APK installed; process PID 3239 launched; one Godot native initialization; activity resumed; OpenGL ES 3.1 Compatibility renderer started; main-scene-ready marker observed at attempt 38. The app-scoped log did not show a fatal app crash or app-scoped ANR.
- Run #375 failed after readiness because the emulator had an active ANR dialog for com.android.systemui. Full logcat also records ANRs in separate Android system components, including system UI, system, phone, Google Play services, and media provider. Classify this run as game scene initialized; emulator runtime gate failed due system-image responsiveness, not as a game process crash. No clean gameplay screenshot was preserved.
- A failure-evidence bug was found: the smoke script's ERR-only trap did not run for explicit acceptance exit 1 paths. Commit 2c5c2d1771d429b9c4b9a25fe1096f19461b9de9 changes it to an EXIT trap that preserves the failing exit code and captures final logs, activity/window dumps, and screenshot on all failed exits.
- Commit fcc75df48429ad350ee4fc7e5c5fb4dd215db100 changes the API 34 test image from Google APIs to AOSP default x86_64 to reduce background services and isolate emulator system-load failures. Strict ANR, app-log, resumed-activity, scene-ready, PID and screenshot acceptance criteria are unchanged.
- Latest corrective CI runs are triggered by the script and workflow commits. Inspect their actual job results and artifacts before further changes. AND-005 remains In progress. Physical Android and interactive Windows gameplay remain separate open checks.
## QA-002 checkpoint — CI concurrency policy (16 December 2026)
- Commit 7c222c859c29b9217874c1579ab4fc8f7eb075e8 adds workflow concurrency group `${{ github.workflow }}-${{ github.ref }}` with `cancel-in-progress: true` to .github/workflows/godot-ci.yml.
- Reason: multiple sequential documentation commits triggered overlapping full Android emulator workflows (runs #381–#388). Their emulator jobs remained in runtime-evidence steps concurrently, creating avoidable runner/resource contention and obscuring the newest verification.
- Run #389 (49776290905), commit 7c222c859c29b9217874c1579ab4fc8f7eb075e8, is the first run using the new concurrency policy. Its initial job was in progress at container initialization when last inspected.
- Do not infer older runs were cancelled retroactively; inspect actual job states. The newest main run is the authoritative validation after this commit. Android runtime remains unverified until the emulator evidence is inspected.

## Current execution checkpoint — 16 December 2026 (imported opponent models)
- **Branch:** `main`.
- **Source HEAD before this documentation update:** `af7b1eb6f7d4c5e24fefab24dbee362a34104d9a`.
- **Latest prior build:** Run #391 (49776474710), commit 138e78a5470c5e48bf81fa588439d7aa2476aa18. Its import/rules/game-flow/Android+Windows export job and Windows headless runtime job completed successfully; its Android emulator job was cancelled when newer commits arrived, so it has no Android runtime result.
- **Current CI after asset integration:** Run #400 (49778548148) was queued on commit af7b1eb6f7d4c5e24fefab24dbee362a34104d9a at the last inspection. It is the first build intended to validate the imported OBJ integration and must be inspected for import, visual tests, full game flow, exports, Windows runtime, and Android emulator evidence.
- **Android concurrency:** The workflow concurrency group is now active. Runs #389–#391 and #392–#399 were cancelled/superseded by later main pushes; this is cancellation, not a passing result. Older runs #381–#388 had started before the concurrency policy and were still in progress at the last job inspection.
- **ART-006 source changes:** Added three original static OBJ cores and MTL material files; integrated them in `scripts/opponent_visuals.gd`; added imported mesh/surface/bounds assertions in `tests/test_opponent_visuals.gd`; recorded provenance and limitations in `ASSET_CREDITS.md`.
- **Source-only checks:** Dealer/Shark/Reaper OBJs contain 784/974/800 vertices and 1,408/1,736/1,424 triangles; face indices are positive and in range. This does not prove Godot importer compatibility or correct rendered appearance.
- **ART-006 status:** In progress. Imported core geometry is static and low-poly. No skeleton/skin, authored UV texture atlas, imported animation clips, visual screenshot review, mobile performance measurement, or physical-device check is claimed.
- **AND-005 status:** In progress. The Android smoke script still has potentially unbounded ADB/dumpsys commands inside the emulator runner step, although the workflow job has a 30-minute timeout and the script's scene-ready loop is bounded to 180 seconds. The latest AOSP emulator result is pending; preserve strict scene-ready, resumed-activity, no-ANR, clean app log, PID and screenshot gates.
- **Latest known artifacts from Run #391:** Android debug artifact 16987908620; Android emulator x86_64 artifact 16988322405; Windows x64 artifact 16988726572; Windows runtime evidence 16988596852. Run #391's Android runtime job was cancelled before evidence upload. The successful main/export and Windows runtime job results are not an Android runtime pass.
- **Next concrete action:** Inspect the newest workflow after this documentation update; diagnose any OBJ import/test failure from complete logs; fix and rebuild. Then continue ART-006 by adding stable per-opponent attachment/pivot nodes and validating rendered model appearance. Keep AND-005 emulator runtime as a separate P0 gate and do not infer success from exports or process survival.


## CI failure diagnosis — Run #403 / ART-006 (16 December 2026)
- **Run:** #403 / 49778961676; tested commit 45c97ac65446fa136624b9bf9c3b7548101dfbf3.
- **Result:** Main import/rules/game-flow/export job failed; Windows runtime and Android emulator jobs were skipped due to dependency failure.
- **Verified passes before failure:** Godot 4.4.1 project import, blackjack/Trump Card/class/progression/build/save/encounter/Dungeon/safe-area/accessibility/opponent suites, dedicated opponent visual suite. Log shows successful loading of `dealer.obj`, `shark.obj`, and `reaper.obj`; dedicated visual tests passed.
- **First causal errors:** The live game-flow smoke test reported only two checks: Shark model direct child count >=30 and Reaper model direct child count >=27. The imported body core consolidates prior primitive meshes, so raw child count is no longer a valid semantic measure. No OBJ import error or dedicated visual-test failure was logged.
- **Correction:** Commit af70e05923c1939b560b53d1d5abfd407bd94c6 modifies `tests/test_game_flow.gd` to assert imported core meshes/material surfaces/bounds and named opponent-specific signature props for Dealer, Shark and Reaper. Detailed dedicated opponent visual checks remain unchanged. This is a test-contract correction, not a reduction in feature coverage.
- **Next build:** Run #404 is triggered by the corrected test commit; inspect the full job result and logs before further implementation.


## AND-005 — latest Android runtime evidence and KVM correction (16 December 2026)
- **Run #388:** 49774688224; Android job 153347671174; failure evidence artifact 16989066762 (1,540,839 bytes).
- **Observed app state:** APK installed; launch succeeded; app PID 2561 survived; app log records Godot Engine 4.4.1 and `BLACKJACK_REQUIEM_SCENE_READY` at attempt 37. No app-scoped fatal exception or app-scoped ANR was found in the captured app log.
- **Observed emulator failure:** The smoke test rejected an active system/application ANR dialog. Global logcat repeatedly recorded ANRs in `com.android.phone` and `com.android.providers.media.module`; failure screenshot shows the blackjack menu behind the system ANR dialog and Android immersive-mode confirmation overlay. This is a system-image/runtime responsiveness failure, not proof of a game crash.
- **Root cause found in CI configuration:** `ANDROID_I_WANT_MY_TCG=yes` was set unconditionally at job scope. The actual emulator launch command used `-accel off`, with software CPU emulation, llvmpipe and SwiftShader; app frame-time diagnostics averaged about 882 ms.
- **Correction committed:** Removed unconditional TCG opt-in; added KVM device permission/availability check and `emulator -accel-check` evidence; retained `disable-linux-hw-accel: auto`; set TCG opt-in only when KVM is not usable. GPU mode remains software and all runtime assertions remain strict.
- **Run #407:** 49779824261 on commit f42973dbb1fe6a8dbfe3014b8aa1b421b2c816d1. Main import/tests/game-flow/Android+Windows export job 153359868552 passed; Windows runtime job 153361672829 passed. Android emulator job 153361672741 was still running at the time of this checkpoint and will be superseded by the KVM correction commit.
- **Next workflow:** Inspect KVM diagnostics first, then confirm Godot scene-ready, resumed activity, no app/system ANR, surviving PID and clean screenshot. Do not infer Android success from export or Windows runtime.


## Run #408 — KVM-accelerated Android runtime and artifact verification (16 December 2026)
- **Run / commit:** #408 / 49780847410 / `cc5c342a18d940e7315d88e3c2ec8c3690a2c8e3`.
- **All jobs passed:** Main import/rules/game-flow/Android+Windows exports job 153363476164; Android emulator job 153365386183; Windows runtime job 153365386292.
- **KVM evidence:** Runtime artifact 16993020385 records `KVM_AVAILABLE=true`, `KVM (version 12) is installed and usable.`, and `/dev/kvm` mode `crw-rw-rw-`. The KVM change removed the prior TCG bottleneck.
- **Android runtime evidence:** APK installed; `BLACKJACK_REQUIEM_SCENE_READY` observed at attempt 4; Godot `OnResume` logged; top resumed activity is `org.kage049754.blackjackrequiem/com.godot.game.GodotApp`; no app fatal or ANR dialog found; PID 2293 survived screenshot capture. Runtime log: `ANDROID EMULATOR SMOKE: PASS`.
- **Screenshot review:** The saved 2400x1080 screenshot showed the live game menu and 3D table, but Android's `ImmersiveModeConfirmation` first-boot "Viewing full screen / GOT IT" overlay obscured the upper-center portion. This is not an ANR, but it fails the clean-screenshot quality criterion.
- **Artifact integrity:** Android debug ZIP artifact 16992345040 passed ZIP test; APK SHA-256 `23b4dcd60311cc15baac7eddbe0a9a5d4ec98022455d2af89f6870364993c212`, ARM64 library present, v2/v3 signatures verified by CI, package ID `org.kage049754.blackjackrequiem`. Android emulator x86_64 ZIP artifact 16990351762 passed ZIP test; APK SHA-256 `5a427ae5e138abea312c34599dd4f255890ef33cff3906b47f6ef0b351505518`, x86_64 library present, v2/v3 signatures and package ID verified by CI. Windows x64 ZIP artifact 16992355057 passed ZIP test; executable `BlackjackRequiem.exe` is PE32+ x86-64, SHA-256 `4d69715b11e82123d6f254c925844601b17e67bc0160f1a096e23f96d65698fe`. Windows runtime evidence artifact 16989792457 reports exit code 0, 2.29 seconds, main scene ready and graceful exit.
- **Tests:** 13 suites passed; opponent visual suite passed for three models; opponent scene suite passed; card art suite passed; full game-flow passed; both Android APKs exported and passed v2/v3 signature verification; Windows headless runtime passed.
- **Next:** AND-005 subtask detects/dismisses only the visible immersive-mode tutorial, verifies it is gone, then captures a clean screenshot and reruns all strict checks. Android runtime otherwise passes in this KVM run; physical Android phone verification remains separate.


## AND-005 screenshot-cleanup source review (16 December 2026)
- Source review of commit `caf50ca158c97b703d31e7d14fa83ff7e70d64e3` caught an escaped Bash parameter-expansion token in the new display-size parsing. Corrected it before accepting the CI result; the dimension variables now expand normally.
- CI now includes `bash -n scripts/ci/android_emulator_smoke.sh`. The next runtime build must prove the targeted immersive overlay dismissal works and the final screenshot is clean.


## AND-005 — Run #412 immersive tutorial dismissal failure (16 December 2026)
- **Run / commit:** #412 / 49782537413 / `91b297edb26448ee1059bc0a803db93d49672705`.
- **Main validation:** import, all 13 suites, opponent visual/scene/card-art tests, game-flow, Android ARM64/x86_64 exports and Windows export passed; Windows runtime job passed.
- **Android runtime:** APK installed; KVM available; scene-ready marker observed at attempt 4; Godot activity resumed; no ANR was present. The strict smoke test failed only because the first-boot immersive confirmation remained visible after three taps.
- **First causal defect:** The script used `wm size` and selected the physical panel dimensions 1080x2400, but Android was rotated to a 2400x1080 landscape framebuffer. It tapped (540,912), far outside the visible GOT IT control. Artifact 16992759582 contains the failure screenshot, app/system logs, window state and evidence.
- **Visual evidence:** The screenshot is 2400x1080. The confirmation occupies the upper-center of the screen; GOT IT is near the center at roughly 50% width and 38% height. Window dump confirms `ImmersiveModeConfirmation` is visible.
- **Correction on branch `and005-immersive-overlay-coordinates`:** Capture a pre-dismiss screenshot, parse its actual PNG width/height with `file`, and derive the tap coordinate from the current rotated framebuffer. Preserve exact window detection and all post-tap no-ANR/resumed/PID checks. Record screenshot dimensions and tap coordinates.
- **Do not claim AND-005 complete until a new run dismisses the overlay, captures a clean menu screenshot, and the screenshot itself is inspected.**


## AND-005 rotation-aware overlay correction checkpoint
- **Branch:** `and005-immersive-overlay-coordinates`; base main `91b297edb26448ee1059bc0a803db93d49672705`.
- **Source change:** `scripts/ci/android_emulator_smoke.sh` now measures the PNG framebuffer dimensions from a pre-dismiss screenshot rather than `wm size`, which returned unrotated physical panel dimensions on the landscape AVD. Expected current framebuffer is 2400x1080; prior incorrect tap was 540,912 instead of approximately 1200,410.
- **Failure artifact:** Run #412 artifact 16992759582 (1,157,009 bytes). Actual screenshot and window dump reviewed; immersive confirmation still visible after taps.
- **Status:** Source corrected and documented; Bash syntax and runtime CI pending. No Android clean-screenshot pass claimed.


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


## Current checkpoint — 16 December 2026, 23:xx +08:00
- **Main HEAD before this checkpoint:** `7b3d74dd9770b62f486731f4b4185fb3e2e3b873` (safe-area normalization + regression test + runtime geometry diagnostics).
- **Verified Android overlay subtask:** Run #430 / 49788988948 on PR #5 commit `b226e52d265cabf57d6a5dde73147ffc11117be0`; all three jobs passed. Android job 153393140348 installed and launched the APK, observed scene-ready attempt 6, resumed activity, no ANR, PID 2283 alive, UIAutomator found/tapped GOT IT bounds [1427,464][1658,590], confirmed overlay dismissed, and passed smoke. Artifact 16995497193 inspected, including final screenshot.
- **Run #430 validation:** 13 automated suites, Trump Card 7, class 6, progression 5, build 6, save 8, encounter 4, Dungeon route 3, safe-area 5, opponent 3, dedicated opponent visuals, opponent scenes, card art, full game-flow all passed. Android ARM64 and x86_64 APK exports passed signature/ZIP checks. Windows x64 export and headless runtime passed.
- **Windows runtime evidence:** artifact 16995486874; actual job log says Windows runtime smoke PASS.
- **Android artifacts:** ARM64 APK 16995961591; x86_64 APK 16995776057; runtime evidence 16995497193. Windows package 16994907829.
- **Remaining screenshot issue:** The clean screenshot revealed a separate landscape safe-area/menu placement defect; task AND-008 is in progress.
- **Current validation:** Run #437 / 49838909226, job 153566833463, testing AND-008 source commit. It was still initializing at last inspection; inspect completion and logs before accepting anything.
- **Physical Android testing:** Not performed; requires user's physical device.
- **Interactive Windows gameplay:** Not performed; Windows CI evidence is headless startup/shutdown only.
- **Next action:** Inspect Run #437. If any test fails, diagnose from logs and fix without weakening assertions. If all pass, inspect Android runtime layout diagnostics and final screenshot. Continue with production 3D model/animation and complete art/audio roadmap afterward.


## Current verified checkpoint — Run #445 (17 December 2026)
- **Branch / source HEAD at validation:** `main` / `ae6d5f72315e84e459c208461f6e6680e6cd7e58`. Documentation commits subsequently recorded this evidence: AGENT_TASKS `4d9797844484a6fee52ca66f3059947b6dd19f82`; ROADMAP `f21bd9d4d6d5f529c335368851685647faec424a`. Re-read Godhood and all three status documents before next code task.
- **Latest workflow:** Run #445 / 49843506165 — completed success. Main job 153583184319, Android emulator job 153585967255, Windows runtime job 153585967383 all completed success. Run #443 / 49842346123 failed game-flow after initial viewport expansion; root cause was retained Control anchors/offsets in responsive panels. Explicit centered-anchor layout helper and settings panel regression assertions fixed it. Runs #442 and #444 were cancelled/superseded, not passes.
- **Tests:** Godot 4.4.1 import passed; all 13 automated suites passed; game-flow passed; Bash syntax passed. Main job exported both Android APKs and Windows x64 build.
- **Android artifact verification:** ARM64 artifact 17021881261; x86_64 artifact 17020748505. Both downloaded, ZIP-tested, workflow-apksigner-verified (v1/v2/v3), package ID `org.kage049754.blackjackrequiem`, and respective native ABI libraries inspected. SHA-256 ARM64 `a957af913e609408e15b5aec0207527e66d381777f8767035a13e060eed25ee3`; x86_64 `ab00c09f3dbc216404d06ae1695e00a94794d2215cb8d2715abd8b3e3e3f1ef5`.
- **Android emulator:** Runtime evidence artifact 17022985007 downloaded and inspected. Install succeeded; Godot scene-ready marker observed; resumed activity; immersive tutorial dismissed; no active ANR; PID 2238 remained alive after screenshot. Screenshot 2400x1080 inspected. Runtime bounds and safe-area diagnostics agree: viewport 1600x720, insets (85.33334,0,0,0), menu (542.6666,60,600,600), audio/accessibility panels (582.6667,80,520,560), game (113.3333,18,1458.667,684), upgrade/route/summary (532.6666,140,620,440). Menu centered in usable safe rectangle; 3D table visible and centered behind menu. No app-scoped fatal script/engine error observed.
- **Windows:** Build artifact 17021981055; x64 PE export passed. Runtime artifact 17022211563; job confirms clean headless start/shutdown, exit 0. Interactive Windows gameplay not tested.
- **Task status:** AND-008 and AND-009 Verified for CI/emulator scope; physical Android validation remains open. Details in AGENT_TASKS.md and ROADMAP.md. Menu scroll-region touch usability still requires device check.
- **Earlier failed run retained:** #443 failed the original game-flow regression; corrected at source commit `d3b97057e25de2cd2824db5cb59436cb46c5c63d` and expanded in `ae6d5f72315e84e459c208461f6e6680e6cd7e58`; no assertions were weakened.
- **Next task:** Prioritize mandatory visual/audio roadmap gaps: replace placeholder synthesized sound effects with designed integrated SFX; create original/appropriately licensed adaptive background music and ambience; advance static opponent meshes toward rigged animated production models. Before implementing, reread GODHOOD_MODE.md, ROADMAP.md, IMPLEMENTATION_STATUS.md and AGENT_TASKS.md, then create a bounded task contract with ownership, acceptance, and evidence.
- **Residual release checks:** Physical Android performance/touch usability; interactive Windows gameplay; alternate aspect-ratio devices; long-session frame-time/memory profiling; complete asset/audio provenance and visual polish. These remain open and are not implied by Run #445.


## Current active checkpoint — AUD-001 CI recovery (17 December 2026)
- Branch / HEAD at source validation: main / 83b37557023ff119d05f20e679daaae69e75a76e. Documentation commits subsequently advance HEAD; re-fetch before further edits.
- Active task: AUD-001, original integrated SFX library. Generator tools/generate_sfx.py, resource loading/cache in scripts/audio_director.gd, tests/test_audio_director.gd, CI generation and test registration are committed. No test/build acceptance is claimed yet.
- Latest build: Run #458 / 49853713704 is the rebuild on the source commit; main job 153619676070. Prior Run #457 / 49849699558 failed at SDK license acceptance with exit 141 (expected SIGPIPE from yes under strict pipefail after sdkmanager accepted licenses). Earlier #456 / 49849029649 and #454 / 49846788606 failed at APT update because Ubuntu mirror package-index sizes changed during synchronization.
- CI corrections: APT update retries three times with cleanup/backoff. SDK license pipeline now disables pipefail locally and restores it immediately after the pipeline; other commands retain strict mode. Run #458 must prove the fix through actual logs and subsequent tests/exports/runtime jobs.
- Previously verified baseline: Run #445 / 49843506165, source ae6d5f72315e84e459c208461f6e6680e6cd7e58; Android emulator and Windows headless runtime evidence remain valid for that older source only. It does not validate AUD-001.
- Next action: Inspect Run #458 job steps/logs; if successful, inspect test outputs and artifact IDs, download/inspect Android APKs and runtime evidence, and verify Windows runtime. If it fails, fix the first causal failure and rebuild. Do not mark AUD-001 complete until acceptance evidence is inspected.
- Open release checks: Physical Android speaker/mix and performance review; physical-device usability; interactive Windows gameplay; additional aspect ratios; sustained performance; music and ambience remain unimplemented/unfinished.


## Current verified checkpoint — 17 December 2026, Run #467
- **Branch / source:** `main` / `29957d87be8eabd7a1e2096b56de002f2df2798b`.
- **Workflow:** Run #467 / 49869396276 — completed success. Main job 153675223113, Android emulator job 153679249415, Windows runtime job 153679249276 all passed.
- **AUD-001:** Verified for CI and emulator integration. Twelve generated original WAV cues, source-level PCM validation, Godot import, all 15 suites, full game-flow, Android ARM64/x86_64 export and signature/ABI/ZIP checks, Android emulator install/launch/scene-ready/no-ANR/PID check, Windows export and headless runtime all passed. Artifact IDs and hashes are recorded in `AGENT_TASKS.md`.
- **Important distinction:** No physical Android speaker/mix test or interactive Windows gameplay was performed. Procedural music and ambience remain unfinished presentation systems; final recorded SFX polish remains open.
- **Current next task:** ART-006 imported production opponent models. Read its complete contract and inspect the current model generator/assets/scenes/tests before implementation. Preserve current verified build evidence; do not treat the run as proof of physical-device or interactive desktop behavior.
- **Pending release work:** Physical Android usability/performance; interactive Windows gameplay; alternate aspect ratios; sustained frame-time/memory profiling; accessibility and asset-quality review; final music/ambience and cinematic model/animation production.


## ART-006 — verified pivot and platform checkpoint — 17 December 2026
- **Main HEAD:** `dd9f2ff9e02bf6431f6b7a14a348ccb8a7b418eb`.
- **Workflow:** Run #475 / 49881461498 — all three jobs completed successfully. Main job 153717922461; Android emulator job 153721164560; Windows runtime job 153721164576.
- **Tests inspected:** Godot 4.4.1 import; all 15 suites; opponent system (3), opponent visual (3 models), opponent scenes (Dealer/Shark/Reaper), card art; full menu/modes/blackjack/insurance/split/surrender/Trump Card/reward game-flow.
- **Android artifacts:** ARM64 APK artifact 17038726637 (27,720,814 bytes; SHA-256 `85b514e1b05e448fad894b68e332c539827cfa0b059c719bdccc0e867369b69c`); x86_64 APK artifact 17039061129 (30,547,048 bytes; SHA-256 `b94bb45fac477438e9c13967b185d4b42474a5e0d52c6df48e4edd0a13d15344`). Both ZIP integrity checks passed; CI verified package ID `org.kage049754.blackjackrequiem` and APK v2/v3 signatures. Artifact ZIP digests: ARM64 `bd7c5cc7a2f1700495b4eea6a2ae21ce53f45668c768211dc2d24af4c1a39370`; x86_64 `2935071c222adda8a26c8c2032a084b67be4d7e2406e45041ff4e0f918835760`.
- **Android runtime:** Artifact 17039038090. KVM available; emulator installed and launched the APK; scene-ready marker observed on attempt 3; activity resumed; system overlay dismissed; PID 2230 remained alive after screenshot; no active ANR or app fatal/script error found in app log. Screenshot captured the class-selection/menu overlay, not an opponent encounter, so this is startup/runtime validation only.
- **Windows artifacts:** Build artifact 17036829643 (98,198,768 bytes; SHA-256 `794b1d8f75ace8a75088c04afd223b5ae167df37e8ea813eff18b4a003b762c1`); PE32+ x86-64 executable. Runtime evidence artifact 17039580870; exit code 0, duration 2.31 seconds, main scene loaded and graceful audio shutdown completed. Artifact ZIP digest: `4a582db54cb2b479bcba2a1ad5f7667b43f261ff5be189a9ce35f20730020174`.
- **Failure history:** Run #470 / 49880368041 failed only because two visual tests counted direct children after meshes were nested under pivots. Corrected descendant-mesh assertions passed in Run #475. No test was removed or reduced below the equivalent minimum mesh count.
- **PR #7:** `https://github.com/kage049754/Cgame/pull/7` adds deterministic UV preparation/validation for the three OBJ sources and is still awaiting its own complete CI on the latest branch head. Do not merge until UV generation, Godot import, tests, exports and runtime jobs pass on the PR tree.
- **Open acceptance:** No rendered screenshot of an opponent encounter, no UV paint/texture atlas review, no skeletal rigs/animation clips, no physical Android visual/performance test, and no interactive Windows gameplay. Keep ART-006 In progress.


## AND-010 — Verified CI emulator startup stabilization (17 December 2026)
- **Status:** Verified for CI emulator startup only; physical Android orientation lifecycle remains open.
- **Implementation:** PR #9 change integrated from 98899ad4a21ff0b1b37a358e0da5fc1950e615ce into main. The smoke harness locks display 0 to user rotation 1 before installing/launching GodotApp, verifies lock 1, and waits for mCurrentRotation=ROTATION_90 before native startup.
- **Workflow:** Run #484 / 49887939865 completed successfully. Main job 153741064166 passed Godot 4.4.1 import, all 15 suites, game-flow, Android ARM64/x86_64 exports and verification, and Windows export. Android emulator job 153747235839 passed install, launch, scene-ready marker, resumed activity, no ANR, surviving PID and screenshot. Windows headless runtime job 153747236070 passed.
- **Runtime artifact:** 17043505957. Inspected orientation lock readback (lock 1), LANDSCAPE_ROTATION_READY_ATTEMPT=1, scene-ready attempt 5, PID 2074 before and after screenshot, app logcat with no fatal/script/ANR errors, and 2400x1080 screenshot. The screenshot confirms the class-selection/menu scene rendered; this is not gameplay or physical-device validation.
- **Next:** Synchronize ART-006 PR #7 with this fix and rerun Android emulator runtime on its latest UV branch. ART-007 PR #8 has successful tests/exports/runtime but still needs rendered card-face review.


## AND-011 — Fixed-to-user landscape rotation regression correction (17 December 2026)
- **Observed failure:** Main Run #499 / job 154112174531 / artifact 17088314381 read back `lock 1`, but its prelaunch WindowManager dump showed `mUserRotationMode=USER_ROTATION_FREE`, `mFixedToUserRotation=false`, and `mCurrentRotation=ROTATION_0`. ART-006 Run #499962 / job 154113251447 / artifact 17088468701 read back `free` and remained at ROTATION_0. Both failures occurred before Godot app launch; tests, exports, and Windows runtime had passed.
- **Root cause:** User-rotation lock alone did not force the display to follow the selected user rotation while fixed-to-user-rotation was disabled. The command readback alone was insufficient proof of actual display state.
- **Implementation:** The smoke harness now enables `cmd window fixed-to-user-rotation -d 0 enabled`, then locks display 0 to user rotation 1. It requires fixed mode enabled, USER_ROTATION_LOCKED, and ROTATION_90 in `dumpsys window` before app launch and confirms the state again immediately after launch.
- **Source evidence:** AOSP WindowManagerShellCommand exposes `fixed-to-user-rotation` and reports enabled/disabled state (https://android.googlesource.com/platform/frameworks/base/+/dbd1a942bf315274570b99932565a3a4e84f0fcb/services/core/java/com/android/server/wm/WindowManagerShellCommand.java, lines 509–569). AOSP DisplayRotation explains how user rotation lock and rotation settings interact (https://android.googlesource.com/platform/frameworks/base/+/f9a77b961ffcae7db4bfc261101cabf82cd22228/services/core/java/com/android/server/wm/DisplayRotation.java). Checked 17 December 2026.
- **Status:** Verified on Run #509 / `50020968729`; the Android normal and preview emulator smokes both passed with stable package paths, landscape lock, stable PIDs, and no Activity relaunch/fatal/ANR patterns. Physical-device validation remains open. Do not mark AND-011 complete until the exact updated commit passes Android emulator runtime.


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


## Verified checkpoint — ART-007 / ART-008 / CI-IMPORT-001 / CI-PREVIEW-ARGS-001 (17 December 2026)
- **Verified source merge commit:** `0044e241375203ee7ffc60c2e58da40f641416c7`; PR #8 merged. The subsequent main-branch commits are documentation-only and preserve this tested source tree. Tested PR head `32c8ecc685799801ed87b4c943fbc034f8d932a6` is the second parent and has the same source tree.
- **Run #509:** `50020968729`, completed success. Jobs: main import/tests/exports `154194151441`; Android emulator `154199931846`; Windows runtime `154199931916`.
- **Import/tests:** Godot `--import` completed with no `Scan thread aborted`; no missing WAV loaders. All 15 automated suites and game-flow passed. Audio director passed with all 12 WAV resources. Opponent system/visual/scene and card-art suites passed.
- **Exports:** Android ARM64 debug APK artifact `17100167551`; Android x86_64 APK `17099819029`; Android card-art preview APK `17099504792`; Windows x64 artifact `17100378509`. ZIP digests match GitHub artifact metadata. All APKs passed v1/v2/v3 signatures, package ID `org.kage049754.blackjackrequiem`, and expected ABI library checks. Windows output is a PE32+ x64 executable.
- **Windows runtime:** Artifact `17100461548`; headless main scene loaded, graceful audio shutdown, exit code 0 in 2.18 seconds. Interactive desktop gameplay remains untested.
- **Android runtime:** Artifact `17099274691`. Normal app marker observed on attempt 3; preview marker observed on attempt 5. App PIDs 2372 and 2596 survived screenshots. Package path stable after five-second settle for both installs. Landscape fixed rotation remained `ROTATION_90`. No Activity relaunch, fatal exception, SIGILL or ANR patterns. Screenshots 2400×1080 inspected.
- **Card-art review:** 52 suit/rank variants and House back all visible; suit motifs, pips and court portraits readable; no clipping/overlap. This completes the suit-specific art pass and preview harness only; unique full-card illustrations and physical-device readability remain open.
- **Merged change:** PR #8 `ART-007: Add suit-specific illustrated numeric card faces` merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.
- **Next eligible task:** Create a bounded contract for production 3D opponent model rigging/animation (Dealer, Shark, Reaper), inspect current OBJ groups/UVs/scenes and choose a free/local GLB workflow. Keep physical Android and interactive Windows validation open.


## Verified checkpoint — ART-009 / Run #516 (17 December 2026)
- **Main merge commit:** `7266786f634ca51d42a8cf26712364baf7ff0659` (PR #10 squash-merged).
- **Run:** #516 / `50028783641`, success. Main job `154220817323`; Android emulator `154223645684`; Windows runtime `154223645692`.
- **Main job:** Godot import, all automated suites including Dealer animation tests, game-flow, Android ARM64/x86_64/Dealer-preview exports, APK signature/package/ABI checks and Windows export passed.
- **Android runtime:** Normal app, card-art preview and Dealer preview installed/launched; readiness markers observed, resumed activity and PID survived screenshot, no active ANR. Evidence `17104303101`.
- **Dealer visual review:** APK `17103354095`; 2400×1080 screenshot inspected. Dealer and raised-card attack pose visible and landscape-safe. Character remains low-poly prototype geometry, not final production art or physical-device proof.
- **Windows runtime:** Job `154223645692` passed headless main-scene startup and graceful shutdown, exit code 0; evidence `17104700274`. Interactive desktop gameplay remains untested.
- **Open:** Physical Android install/gameplay/performance; interactive Windows gameplay; production-quality character models; full combat/result choreography; complete card/environment art; final authored music/SFX/ambience; broader accessibility/performance.
- **Next task:** ART-010 Shark articulated animation rig. Contract added to `AGENT_TASKS.md` before implementation. Checkpoint HEAD `7266786f634ca51d42a8cf26712364baf7ff0659`.

## Current execution checkpoint — 17 December 2026 (ART-010 + ART-010-R1)
- **Active development branch:** `art-010-shark-animation-rig`.
- **Verified source HEAD:** `3de52a9a6b8a7169c5c578191187efff040f7298`.
- **PR:** #11, draft PR targeting `main` at base `545bd15cba6b2b96d9c445c4769ccb22ca3585b6`; latest checks passed. Merge is not yet performed.
- **Run #527:** `50048836919`, conclusion success. Main `154289760209`, Android emulator `154293185488`, Windows runtime `154293185498` all passed.
- **Automated verification:** Godot import; 13 blackjack rules suites; Trump Card 7; class 6; progression 5; build 6; save/recovery 8; encounter director 4; Dungeon route 3; safe-area 6; audio 2; opponent system 3; opponent visuals; opponent scenes; card art; full menu/mode/blackjack/game-flow.
- **Exports:** Android debug artifact `17116370226`; Android emulator x86_64 `17115760497`; card-art preview `17116620084`; Dealer preview `17116105291`; Shark preview `17115170676`; Windows x64 `17116375345`.
- **Runtime evidence:** Android evidence `17115715774`; Windows evidence `17114466587`. Normal app, card-art preview, Dealer preview and Shark preview each reached the expected readiness marker, passed resumed-activity/PID/ANR checks, and captured screenshots. All four app logcats were inspected: no Godot ERROR/SCRIPT ERROR, fatal exception, ANR, or Activity relaunch. Shark PID `2976` remained alive after screenshot capture. Rotation remained fixed at landscape/ROTATION_90.
- **Shark visual review:** The 2400×1080 Shark rig screenshot was inspected. The model's jaw-open bite pose, articulated body/fins and stage presentation are visible and centered. The model remains low-poly prototype geometry; this is not final production art.
- **Artifact verification:** Shark preview archive downloaded; outer ZIP and APK internal ZIP integrity passed. CI apksigner reported v1/v2/v3 true; aapt confirmed package `org.kage049754.blackjackrequiem`; x86_64 `libgodot_android.so` and `libc++_shared.so` are present.
- **Corrective runtime defect:** Run #525 exposed pre-tree `look_at()` errors in Dealer and Shark preview cameras. Commit `3de52a9` uses `look_at_from_position()` and makes Android smoke fail on any app-side Godot `ERROR:`. Run #527 verified the fix.
- **Known limitations:** No physical Android device test; no interactive Windows gameplay/human usability test. Full character sculpt/rig/skin quality, environment art, complete card illustrations, final authored music/SFX/ambience, and complete cinematic choreography remain partial or open.
- **Next eligible task:** ART-011 — Reaper articulated animation rig, contract to be added after the mandatory Godhood reread gate. PR #11 has since been merged as `464503960dc59c5d69aad3fce0f8c86546cb156d`; PR #12 is the active Reaper task.

## Main integration checkpoint — ART-010 merged; ART-011 started (17 December 2026)
- **Main branch merge HEAD:** `464503960dc59c5d69aad3fce0f8c86546cb156d`, squash merge of PR #11.
- **PR #11:** closed/merged. Source changes were verified on PR Run #527 (`50048836919`); docs-updated PR head Run #529 (`50051618557`) also passed all three jobs. Merge commit tree contains the verified Shark rig and preview camera correction.
- **Run #529:** main `154299255299`, Windows runtime `154301620605`, Android emulator `154301620705` all succeeded. Artifacts: Shark preview APK `17116038007`; Android runtime evidence `17115717761`; Android debug `17114743282`; emulator APK `17113918927`; card-art preview `17114518602`; Dealer preview `17114248858`; Windows x64 `17115127349`; Windows runtime evidence `17113994023`.
- **Run #529 Android evidence:** Normal, card-art, Dealer and Shark smoke markers passed. Four app logcats contain no Godot ERROR/SCRIPT ERROR, fatal exception, ANR or Activity relaunch. Shark preview marker and attack-pose marker observed; PID `2941` survived screenshot capture; fixed landscape `ROTATION_90`; screenshot 2400×1080 inspected. Runtime artifact ZIP integrity passed.
- **Main post-merge Run #530:** `50053218283` was in progress at the time this checkpoint was written; do not treat queued/running main validation as complete. Inspect its jobs and logs on resume.
- **Next active branch:** `art-011-reaper-animation-rig`, based on merge HEAD `464503960dc59c5d69aad3fce0f8c86546cb156d`.
- **Next task:** ART-011 Reaper articulated animation rig. Contract is recorded in `AGENT_TASKS.md` before implementation. Current Reaper uses one imported OBJ core mesh plus procedural crown/shoulder/chest/scythe details; it has no AnimationPlayer and still uses a Tween for attacks. Physical Android and interactive Windows gameplay remain open.

## Active execution checkpoint — ART-011 Reaper animation rig (17 December 2026)
- **Active branch:** `art-011-reaper-animation-rig`.
- **Base/main merge HEAD:** `464503960dc59c5d69aad3fce0f8c86546cb156d` (ART-010 PR #11 squash merge).
- **Current source HEAD:** `41c036dc5c93b5ec34ad81a1cdafaa306d2ad7c8` (implementation commit `24dc5367b985fb0c418f3140236afc35558e2b39` plus focused test cleanup).
- **PR #12:** `ART-011: Add Reaper articulated animation rig`, draft, open, mergeable; not merged.
- **Run #531:** `50054052018`, current source head, in progress at checkpoint. Inspect job results, logs, APK/runtime evidence, and screenshots before marking any criteria verified.
- **Run #530:** `50053218283`, post-merge main validation for ART-010, pending/queued; do not treat as passed.
- **Implemented:** Reaper body/head/scythe-arm/scythe pivots, four AnimationPlayer clips, gameplay dispatch, regression tests, dedicated preview mode and Android preview preset; CI exports and runs the Reaper APK after normal/card-art/Dealer/Shark smoke.
- **Not yet verified:** Godot parse/import, all tests/game-flow, APK signature/package/ABI/ZIP, Android normal/card-art/Dealer/Shark/Reaper install/launch/screenshots/logcats, Windows export/runtime, and actual Reaper screenshot composition.
- **Next action:** Fetch Run #531 jobs; inspect the main validation job logs and Android emulator job after completion. Fix any first causal failure, rebuild, then download and inspect the Reaper runtime evidence artifact and APK. Keep physical-device and interactive Windows validation open.
- **Residual quality limitations:** Existing Reaper OBJ is a single imported core mesh. This task adds transform pivots and procedural details only; it does not provide weighted skeletal deformation or final production art. Final boss cinematics, authored audio, full card/environment art and physical-device validation remain open.


## ART-011 exact recovery checkpoint — 17 December 2026
- **Branch:** `art-011-reaper-animation-rig`.
- **Corrected source HEAD:** `8283628833dcb8c08f2ee973350ec4e706704d25`.
- **PR:** #12, draft/open, targeting `main`.
- **Previous workflow:** Run #545 `50056575766`, tested SHA `5aa141b44ec42031c93835eac51c7aba67a6346f`; overall failure due solely to Android Reaper preview job `154318893133`. Main job `154316389865` and Windows runtime job `154318893218` succeeded.
- **Android results:** Normal, card-art, Dealer, Shark smoke checks passed. Reaper installed and launched, PID `3107` remained alive, scene-ready marker was present; app logcat exposed `Reaper rig preview did not reach the authored scythe attack pose.` Runtime evidence artifact `17116844568` was downloaded and inspected; the 2400×1080 failure screenshot shows the Reaper preview scene rendered, but it is not accepted as an attack-pose screenshot.
- **APK artifacts from Run #545:** Reaper preview `17117438197`; standard Android `17117298295`; emulator x86_64 `17117443111`; Windows x64 `17117577826`. Windows runtime evidence `17119340930`. Exports exist, but Android Reaper preview acceptance is not met.
- **Fix:** Commit `8283628833dcb8c08f2ee973350ec4e706704d25` makes preview pose sampling deterministic via AnimationPlayer.seek(0.34, true), asserts the attack clip is active, waits one frame, and records measured transforms. The test seeks directly to anticipation/strike keys.
- **Next action:** Inspect the new run for import/test failures, then verify the Android Reaper readiness + attack-pose markers, screenshot, and app logs. If successful, inspect artifact integrity and all other Android/Windows runtime jobs, reconcile task docs, reread Godhood and select the next eligible task. Physical Android and interactive Windows gameplay remain open.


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


## ART-012-R1 recovery checkpoint — 18 December 2026
- Main branch HEAD at recovery: `b135cd0a30e5927aa04e959e022d4d64ae615280`; Run #557 (`50119697342`) passed main validation/export, Windows headless runtime, and Android emulator runtime.
- Draft PR #14 (`art-012-suit-court-portraits`, head `30e15c6eea5c1a658f05b4a4ffe71b4c2c5db9a9`) is not mergeable and has no completed CI run for its exact head. Source review found malformed SVG path attributes in the supplied portrait files; they are not safe to merge as-is.
- Recovery branch: `art-012-court-portraits-recovery`, created from current `main`. New bounded contract recorded in `AGENT_TASKS.md` before implementation.
- Active task: rebuild the twelve original court portraits as valid SVGs, integrate rank+suit rendering, and add import/render regression coverage. Do not mark complete until CI logs, Android gallery screenshot, artifact integrity, and Windows runtime are inspected.
- Physical Android, interactive Windows gameplay/audio, human usability, and physical-device performance remain open.


## ART-012-R1 — Verified checkpoint (18 December 2026)
- Branch `art-012-court-portraits-recovery`, verified head `affc20d8f9f5e1f59354fc34a311aa58a151a33e`, PR #16. Run #607 (`50238592927`) completed success.
- Main build/test/export job `154945467731`: success, 46/46 steps. Windows runtime job `154947618837`: success, 5/5 steps. Android emulator job `154947618866`: success, 15/15 steps.
- All game suites and the 12-portrait card-art regression passed. Android debug/x86_64/card-art/Dealer/Shark/Reaper APK artifacts: `17201052067`, `17201210975`, `17201540835`, `17200767067`, `17200603785`, `17201106897`. Package/signature/native-library/ZIP checks passed.
- Android evidence artifact `17201875235` inspected: five smoke paths passed; five screenshots captured at 2400×1080; app logcats had no Godot ERROR/SCRIPT ERROR/ANR; app PIDs survived screenshots. Card-art gallery screenshot inspected; portraits fit the compact gameplay card layout.
- Windows x64 artifact `17201615774` and runtime evidence `17201550930` inspected. ZIP passed, PE32+ x86-64 executable launched, main scene loaded, graceful shutdown, exit 0 in 2.09 s.
- Test-only missing-SFX regression fixture emits its intentional warning; no missing production resource or app-runtime Godot warning was found. QEMU ColorBuffer warnings are emulator-host-only; app logcats are clean.
- **Status:** ART-012-R1 Verified for automated/import/game-flow, Android export/install/emulator runtime, Windows export/headless runtime and screenshot review. Physical Android, interactive Windows, human usability, final production art polish and physical-device performance remain open.


## AND-012 — Verified checkpoint (18 December 2026)
- Branch `android-012-runtime-performance-telemetry`, verified head `ad1ff2dc6efa01aab4ccbd72ad5aa20c080772d2`, PR #13. Run #608 (`50238754193`) completed success.
- Root cause from Run #560 was corrected: double-escaped regex tokens and literal-backslash newline fixtures. All seven parser tests now pass. No runtime checks or assertions were weakened.
- Main build/test/export job `154945971808`: success, 47/47 steps. Windows runtime job `154948431842`: success, 5/5 steps. Android emulator job `154948431878`: success, 15/15 steps.
- Android evidence artifact `17200998500` downloaded and independently checked. Five smoke folders contain raw meminfo, launch timing, device metadata, gfxinfo framestats and `runtime-metrics.json`; all raw PSS/RSS, timing and frame values matched summaries. All five smoke paths passed. App logcats had no Godot ERROR/SCRIPT ERROR/ANR.
- Emulator: API 34 Android 14, x86_64 `emu64x`, 1080×2400, density 420, landscape. PSS 189135–195755 KB, RSS 299312–306036 KB, launch-to-ready 6605–8918 ms. Only 7–9 frame samples per path; diagnostics are not a sustained performance benchmark and must not be treated as physical-device results.
- Windows x64 artifact `17201196258`; runtime evidence `17201252120` inspected. ZIP passed, main scene loaded, exit 0 in 2.18 s.
- **Status:** AND-012 Verified for emulator-only instrumentation, parser, CI and Windows headless acceptance. Physical Android performance, sustained gameplay, thermals and battery remain open.

## Next eligible task — AUD-002 integration
- Recover the exact verified source checkpoint `aud-002-original-arranged-music` / `a4d068d1b414ad1fbc39e7428e028650c32ce453` and Run #568 (`50130506130`). Port only the AUD-002 task scope (not later unverified card-deal commits on the same source branch) onto the integrated main baseline.
- Preserve original six-loop generator, AudioDirector crossfade/cache, deterministic/WAV regression tests, CI generation and error/leak gate; reconcile the audio shutdown change in the court-art test and merge the CI workflow changes carefully.
- Rebuild and inspect all tests, Android exports/five emulator smokes, Windows export/runtime and audio artifact evidence. Keep physical speaker/mix and interactive Windows listening open.


## Combined integration checkpoint — 18 December 2026
- **Branch:** `integration-art012-and012`; PR #17 draft, base `main` at `b135cd0a30e5927aa04e959e022d4d64ae615280`.
- **Current head:** `c0c0e3d9d433d9e9fbbfa89afffe1afb9699e6fa` (latest documentation commit at checkpoint).
- **Prior combined CI:** Run #611 / `50241551903` completed success on earlier head `061b03cc4b42f8d91016e78aa65293b3d30ab10c`; main job `154955101566`, Android runtime `154956969383`, Windows runtime `154956969388` all succeeded. All gameplay/audio/card-art suites passed; five Android emulator smokes and Windows headless launch passed.
- **Detected issue:** Run #611 main log showed an ObjectDB leak immediately after the card-art test: two AudioStreamWAV and two AudioStreamPlaybackWAV instances, plus orphaned AudioServer method StringNames. The workflow's card-art step did not yet have a leak grep gate, so the overall run still passed. Root cause: `tests/test_card_art.gd` freed the main scene after one frame without awaiting AudioDirector playback release.
- **Fix committed:** `3910bca162f8b0aa128f80be68a48cd483058d9f` makes the card-art test await `shutdown_audio()`, asserts completion, and waits two process frames. The CI card-art step now fails on ERROR/SCRIPT ERROR/resource-in-use/ObjectDB/leaked-instance markers.
- **AUD-002 port:** Generator `f51e5b69e8182e22f6813852e74d0f47486452a7`, AudioDirector `a1c065ea364673c11725dca038313c68c79ddcec`, audio tests `167e89f6863080090742203c6200aac634d49b8b`, game-flow audio assertions `10a87bb1fc91c592fcc0e82ed16efc3a7f6cd037`, CI generator/leak gate `b1db17da28512680da76836125d067df849b1a6b`, provenance `c0c0e3d9d433d9e9fbbfa89afffe1afb9699e6fa`.
- **Combined verification:** Pending. A fresh PR check must run against the latest head; inspect all job logs and artifacts. Run #611 artifacts from its earlier SHA: Android debug `17201977727`, x86_64 `17201972782`, card-art preview `17202276489`, Dealer preview `17200974467`, Shark preview `17202052548`, Reaper preview `17202067444`, Android runtime evidence `17201564019`, Windows package `17201793314`, Windows runtime evidence `17202147511`.
- **Next action:** Trigger PR checks for latest head, inspect whether card-art teardown is leak-free and all six music WAVs are generated deterministically/imported; repair any actual failures and rebuild. Then verify APK/Windows package integrity and inspect runtime evidence.
- **Still open:** Physical Android, interactive Windows gameplay/audio, human usability, sustained physical-device performance, final mastering, advanced adaptive stems, full ambient/SFX polish, production character sculpt/rig and cinematic polish.


## ART-012-ANIM integration checkpoint — 18 December 2026
- **Branch:** `art012-deal-choreography-integration`, stacked on PR #17 branch `integration-art012-and012` at `170cc08eb91637786db4071b2b833886779c2308`.
- **Implementation commits:** contract `2e5eb87fa7a96cfadf3c5b1d4f568b849e9a298a`; card tilt/settle `734d8a81b2a7e32b0726030c43e1b80e12dbe660`; game-flow assertions `abf7917a58166ab4b18dc90d459ca2ae202e0487`; duplicate-local parse correction `3f369a6d4acbdbd6bbcfb2dc4865f8cddcb5914f`.
- **Source reference:** verified source commit `3faf706dec512bb10d3bec43179ed66176fe7cc2`; source Run #585 passed before integration. Ported only card choreography changes, not unrelated source branch changes.
- **Current verification:** Pending. Must inspect the new branch's CI logs and exact-run artifacts. Preserve the stacked PR relationship; do not merge this branch directly into main before PR #17 is integrated.
- **Next action:** Update task documentation, open PR targeting `integration-art012-and012`, wait for all jobs, inspect game-flow teardown warnings, Android emulator five-path evidence and Windows headless runtime, then verify package integrity.
- **Limitations:** No physical Android or interactive Windows test; no human usability/motion review; animation is UI tween choreography, not physics simulation.


## PR #18 CI trigger checkpoint — 18 December 2026
- PR #18 was retargeted from the stacked integration branch to `main` so the repository's `pull_request: branches: [main]` workflow is eligible to validate the complete superset of PR #17 plus ART-012-ANIM. PR #17 remains open as the preceding integration checkpoint.
- PR #18 head before this checkpoint: `710e10c50f651dfe510ff027c860fcdcdd90f18b`; source branch `art012-deal-choreography-integration`.
- Trigger a fresh PR run after this documentation commit; verify the exact new head, all three jobs, card-art audio teardown gate, soundtrack generation/tests, animation game-flow assertions, Android five-path runtime and Windows headless runtime. Do not merge until exact-head evidence is inspected.


## ART-013 integration checkpoint — 18 December 2026
- **Branch:** `art013-opponent-surface-integration`, stacked on PR #18 superset head `cd358e5579ee4a1caf1563bdab91aab718559dee` (PR #18 targets main).
- **Source evidence:** Run #601 / `50151994291` passed main, Android emulator and Windows headless on source SHA `91c81b419b4c79174cc2e31083f721d34d3eafbb`. Source task board marks ART-013 verified; the source status file's older ART-013 checkpoint was not up to date, so the task board and exact run evidence were used.
- **Ported commits:** task contract `63250e75e8fe732941703f5181c4530ae708bb9d`; opponent visual integration `592e9c92779ff30f1454f05a4539c0eb00e15344`; shared shader `668ae660f2c1c0bc6b77e2fe963c08faf2e40f14`; opponent visual regression suite `fd682d9e3771a64eabfdf8bb165c0f3c433aa562`.
- **Implementation:** `scripts/opponent_visuals.gd`, `shaders/opponent_surface.gdshader`, `tests/test_opponent_visuals.gd`. The source test includes the explicit typed `surface_format: int` correction and Reaper mesh-child palette lookup that fixed the two earlier source failures.
- **Current status:** Source implementation verified; this integration branch is not yet built. Must run fresh full CI and inspect shader compilation, exact palette/UV coverage tests, all exports, five Android runtime paths, screenshots, Windows package and headless runtime before marking verified.
- **Next action:** Finish provenance/technical decision/roadmap/test-matrix updates, open PR targeting main, inspect exact-head workflow. Do not merge while PR #18's superset CI is still pending.


## AND-013 telemetry parser correction checkpoint — 18 December 2026
- **Discovery:** Run #618 (`50269164393`) on PR #19 head `3c93441276268311616a3fec23ec6c688e09054b` passed all three jobs. Independent inspection of Android runtime artifact `17214636801` found one Shark gfxinfo row whose SwapBuffers timestamp was ~106e9 ns while FrameCompleted was ~30.378e12 ns. The prior parser emitted a nonsensical 30,272,077 ms p95 sample; this was a telemetry parser defect, not an app crash.
- **Other Run #618 results:** Main job `155046798521` succeeded with AUDIO DIRECTOR (3 suites), OPPONENT VISUAL (3 models), OPPONENT SCENE (Dealer/Shark/Reaper), card-art leak gate, full game-flow and Android/Windows exports. Windows job `155049302723` passed: exit 0 in 2.11s, empty stderr, all six music resources loaded. Android job `155049302760` passed all five scene-ready smokes; no ANR/fatal/script errors. ARM64/x86_64 APK ZIPs and Windows package passed archive checks; package ID `org.kage049754.blackjackrequiem`, version 0.1.0, APK v1/v2/v3 signatures valid.
- **Fix commits:** task contract `c71d6f6f6708c8e576552b8b59dc46082fdfc3a8`; parser guard `269b4b1e4f987f4fc249a25d30949370b50f1e1f`; exact malformed-row regression `936fe6d5b5668d7ee916e50bf5ae3e519a450e91`; explicit invalid-count logging/unsupported-shape output `7a87f8d1e76f5e92de97c0c9fe911ac6ddb94449`.
- **Validation rule:** Use a 60-second timestamp-domain sanity bound only to detect inconsistent clock sources, not as a frame-time target. Preserve valid slow frame durations and report discarded counts. Run #623 passed all 8 parser tests and all five emulator telemetry summaries; see the verification record below.


## AND-013 verification checkpoint — Run #623 (18 December 2026)
- **Branch / tested HEAD:** `art013-opponent-surface-integration` / `2737af7b854ac240c539b382e5cdb6df410607d2`. PR #19 remains open against `main`.
- **Workflow:** Run #623 (`50271032337`) completed successfully: main/export job `155053185187`, Windows runtime job `155055678352`, Android emulator job `155055678359`; no failed steps.
- **Parser:** 8 unit tests passed, including `test_gfxinfo_discards_cross_clock_domain_completion_outlier` reproducing the exact Run #618 Shark mixed-clock row. The invalid-sample count and reason are present in JSON. The five emulator telemetry summaries reported invalid counts `0,0,0,0,1`; Reaper's one discarded row was `invalid_or_reversed_vsync`, not a new mixed-clock outlier. All five smoke checks passed.
- **Android runtime:** normal + card-art + Dealer + Shark + Reaper all installed/launched, observed main-scene readiness and resumed activity, retained live process after screenshot, and passed ANR checks. App-scoped logs had no fatal exception, ANR, Godot ERROR or SCRIPT ERROR. Emulator telemetry frame counts were 7–8 only; do not infer sustained FPS/performance budgets.
- **Windows runtime:** exported x64 executable loaded main scene, exercised graceful audio shutdown and exited code 0 in 2.01 seconds; stderr empty. Interactive Windows gameplay remains unverified.
- **Artifacts independently downloaded and inspected:** Android debug `17215201589`, SHA-256 `847d79fc52ecbf0d5cc3aa781a94f6e23e35827b23911dc11409881db3d8d90f`; Android x86_64 `17214448484`, SHA-256 `9f81a7e24051c07a1499a5b2fb3561d6954ae449e22e24632d3076acec070cff`; Windows x64 `17215022011`; Windows runtime evidence `17215306995`; Android runtime evidence `17214878088`. All ZIPs passed `testzip`; APKs contain matching ABI libraries and six music resource imports; CI verified package `org.kage049754.blackjackrequiem`, version 0.1.0, and v2/v3 signatures.
- **Task outcome:** AND-013 Verified for its automated parser, regression, emulator and Windows-headless criteria. Physical Android and interactive Windows validation remain open.
- **Next eligible work:** Complete ART-013 integration merge after confirming PR #19 exact head and required checks; then select the next open presentation task (production opponent model/rig/animation quality and authored 3D assets remain major gaps).


## ART-013 integration verification — Run #623
- Opponent visual regression passed for all three models; scene tests passed for Dealer, Shark and Reaper. Card-art and AudioDirector suites passed, as did the complete combined main/export, Android emulator and Windows runtime jobs.
- Android debug and x86_64 APKs plus Windows x64 package and runtime evidence were independently downloaded and ZIP-tested. Android five-path emulator evidence is recorded in the AND-013 checkpoint. Windows headless runtime exited cleanly; interactive desktop gameplay remains open.
- Tested source head `2737af7b854ac240c539b382e5cdb6df410607d2`; subsequent branch commits update documentation only. ART-013 is Verified for its bounded integration scope; high-poly production models, texture atlases, skinning, full arenas and human art sign-off remain out of scope/open.


## ART-012-ANIM and QA-014 verification — Run #623
- ART-012-ANIM: `tests/test_game_flow.gd` passed in main job `155053185187`, including active hole-card flip, settled face-up state, reduced-motion immediate reveal/entrance, ±6° alternating entrance, neutral settle, and cancellation of a removed card's tween. Full game-flow emitted `BLACKJACK REQUIEM GAME FLOW: PASS`; strict ERROR/SCRIPT ERROR/ObjectDB leak/freed-target checks passed.
- QA-014: `tests/test_card_art.gd` awaits `AudioDirector.shutdown_audio()`, asserts shutdown success, frees the game scene and waits two process frames. Run #623 card-art test passed its strict ERROR/SCRIPT ERROR/resource leak gate.
- Both tasks are Verified for their automated and combined platform CI criteria. Human visual review and physical Android motion testing remain open.


## ART-014 implementation checkpoint — 18 December 2026
- **Branch:** `art014-opponent-arena-environments`, based on verified ART-013/AND-013 branch head `59d5a767b00ef16d4c0f3d2298d3c788a3c1d1aa`.
- **Discovery:** Run #623 screenshots (Android runtime artifact `17214878088`) show the opponent models against a nearly empty dark background. Existing `_build_boss_stage()` only created two small emissive rings, a single point light and four small opponent-specific decorations.
- **Changes:** `scripts/opponent_visuals.gd` now creates a shared grounded arena floor/outer trim plus three distinct rear silhouettes: Dealer clockwork arch and brass columns, Shark pressure gate and reef pylons, Reaper crypt pillars, crimson obelisks and lintel. Existing opponent rigs, surface materials, animations and gameplay calls are unchanged. `tests/test_opponent_visuals.gd` asserts floor mesh/placement, each signature/side structure, rear positioning, environment mesh count and removal of prior-opponent architecture on switching.
- **Commits:** task contract `1d76937dae7d8a73a6b98b2dc52f5b92423f9de6`; environment implementation `e5d70850e4da32efa45149c20ef17beb09dce41a`; lintel/syntax correction `eecc2dfe056f0352c8cde280e71b4ff8a3e2e300`; regression tests `40cb8abbd58b1b4b7f039f7ba42bc84decac838a`.
- **Verification:** Static review only at this checkpoint. Godot import, opponent tests, five Android preview/runtime screenshots and Windows runtime are pending; do not treat the geometry as complete until CI logs and screenshots are inspected.
- **Next action:** Open stacked PR # (base `art013-opponent-surface-integration`) to trigger the full Godot CI matrix; inspect failed logs/artifacts and repair root causes. Run #625 on the parent branch is still being awaited separately.


## ART-014 rendered-visibility correction checkpoint — 18 December 2026
- Branch `art014-opponent-arena-environments`; Run #634 (`50280077080`) passed all three jobs on its then-tested HEAD `72ea026fe3bbe45f0662c7aa463eb1e184d020f8`. Main job `155083847957`: 13 gameplay suites, opponent visual/scene suites, card-art and full game-flow passed. Android job `155086339402`: all five normal/card-art/Dealer/Shark/Reaper emulator launch smokes passed; Windows job `155086339308`: headless main-scene launch and graceful audio shutdown passed.
- Artifacts: Android runtime evidence `17220256011`; Dealer preview APK `17220400000`; Shark preview APK `17219751074`; Reaper preview APK `17219671253`; Android x86_64 APK `17219746862`; Windows x64 `17220100472`; Windows runtime evidence `17220415053`.
- **Independent screenshot review found a defect:** the three opponent preview screenshots in artifact `17220256011` show the characters and existing foot rings, but not the new arena architecture. The source-level tests were insufficient to catch the visual failure. ART-014 is not complete.
- Corrective commits: `474ec94377bcb14cbfe3b2a3aca83e5ac72e7067` adds a bounded emissive backdrop behind the arena silhouettes; `40fe120f2ef4d37d2bf45c01a1e0c216d3ec10ed` asserts backdrop visibility, rear placement and palette emission. Maximum arena mesh count increases from 10 to 11; no additional lights or rig/animation changes.
- Run #635 (`50332307817`) is queued for the correction commit. Await its completed result and inspect the exact Dealer/Shark/Reaper screenshots; do not accept ART-014 until the rendered silhouettes are clearly visible and not clipped/obscuring the opponent.
- Windows interactive gameplay, physical Android, sustained performance/thermal profiling and human art-direction review remain open.


## Coordinator verification — ART-014 completed on main (19 December 2026)
- **Current main HEAD at verification:** `f1daeb49cdc3b4c266883d2ddd6da610f3b5ff17`; PR #20 merged this exact ART-014 implementation into main. The follow-up main push workflow Run #638 (`50334799036`) tested the merged HEAD and completed successfully.
- **CI jobs:** main/import/rules/game-flow/Android+Windows exports job `155271669243` passed; Android emulator job `155275107838` passed; Windows headless runtime job `155275107758` passed. Opponent visual suite logged `OPPONENT VISUAL TESTS: PASS (3 opponent models)`; full flow logged `BLACKJACK REQUIEM GAME FLOW: PASS`. The full workflow had all three jobs successful.
- **Rendered evidence independently inspected:** Android runtime artifact `17244940374` from Run #638 contains five captures (normal, card-art, Dealer, Shark, Reaper). Dealer, Shark and Reaper screenshots visibly render their distinct rear silhouettes and palette accents against the added bounded backdrop, with the opponent models and floor platforms unobscured. All five paths reached scene-ready and retained a live PID after screenshot. App logcat scan found no SCRIPT ERROR, fatal load, ObjectDB leak or leaked-instance markers.
- **Package evidence:** Android debug artifact `17244236325` ZIP and contained APK passed ZIP integrity; APK is 28,856,695 bytes and contains the expected `lib/arm64-v8a/libc++_shared.so`, `lib/arm64-v8a/libgodot_android.so` and AndroidManifest. Windows x64 artifact `17244580838` passed ZIP integrity; executable is PE32+ x86-64. Windows runtime artifact `17242244795` passed ZIP integrity; Windows job confirms clean headless main-scene startup and shutdown. CI export step passed APK signature/package verification.
- **Run references:** [Run #638](https://github.com/kage049754/Cgame/actions/runs/50334799036); [merged PR #20](https://github.com/kage049754/Cgame/pull/20); [main HEAD](https://github.com/kage049754/Cgame/commit/f1daeb49cdc3b4c266883d2ddd6da610f3b5ff17).
- **Status:** ART-014 **Verified** for its automated, rendered Android-emulator preview, Android export/package and Windows headless acceptance criteria. Run #635 was cancelled during superseding PR validation; it is not counted as evidence. Run #637 on the pre-merge branch passed, and the stronger merged-main Run #638 is the accepted evidence.
- **Still open / not claimed:** physical Android validation, sustained gameplay/performance/thermal profiling, interactive Windows gameplay, human art-direction approval, production high-poly sculpting, authored texture atlases and weighted skeletal skinning. Emulator startup frame samples are diagnostic only, not representative performance benchmarks.

## AUD-003 implementation checkpoint — 18 December 2026
- **Source files:** `tools/generate_ambience.py`, `scripts/audio_director.gd`, `tests/test_audio_director.gd`, `.github/workflows/godot-ci.yml`, `ASSET_CREDITS.md`, `TECHNICAL_DECISIONS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, `TEST_MATRIX.md`.
- **Commits:** contract `72c1acf1111b930735d7ffda604a5603cbedd449`; generator `471a29dc58afbd573c32ba705f0f2eaa18fad91c`; cache/crossfade implementation `2018f1862d38439fe68fb098c5214271d126751e`; mute/re-enable correction `f534b11d156645552c4bee6befd45f886b8d8fa5`; CI generation/hash checks `2cfe01acebe5907e8643f5beb9a195ab7f8f5d3d`; resource/transition tests `16f555483fefb42fbb71f3e4e293ec6ba64c4937`; repeated-state sync fix `6ab7025c0f439c27aa9de9b2da9ba9c9cc10a5e4`; repeated-state regression `84c76b869a428adaa04f8a7b5b0cd6f5bebb5c0e`.
- **Generator measurements:** seven distinct 8-second mono 22050-Hz 16-bit loops; deterministic hashes across two local runs; peak 0.16, RMS 0.0478–0.0729, first/last sample difference 0–2 PCM units. These are signal-integrity checks, not a human sound-quality assessment.
- **Runtime design:** AudioDirector has a separate ambience stream cache and second Ambience-bus player, 0.72-second sine crossfade, matching state selection from music state, cancellation of interrupted transitions, remembered state while muted, and immediate latest-state selection on re-enable. Both players/tweens are included in graceful shutdown and fallback logs missing generated resources.
- **Verification state:** Static review and local generator algorithm check only. Full exact-HEAD Python determinism, Godot import/audio tests, Android five-path emulator and Windows runtime are pending. Keep AUD-003 In progress until all logs/artifacts pass inspection.

- **Gameplay ambience dispatch correction:** `scripts/main.gd` now routes active regular hands to `table`, round results/intermissions to `survival` or `dungeon`, and Reaper encounters to `boss`. Continue Run selects music after restoring the encounter index/health and restores the contextual ambience for active hands versus route/reward/intermission screens. `tests/test_game_flow.gd` asserts active Survival hand → table, resolved hand → Survival, resumed active hand → table, and resumed Dungeon route → Dungeon. This integration is pending exact-head CI.

## AUD-003 integration failure and correction checkpoint — 19 December 2026
- **Run #640** ([50337194549](https://github.com/kage049754/Cgame/actions/runs/50337194549)) failed on pre-fix integration HEAD `f8e9971329c4eb20ef0b27d632124a77e1adac50`. Main job `155280065108` stopped during game-flow script parsing; Android and Windows jobs were skipped.
- **First causal failure:** `tests/test_game_flow.gd:630` referenced `EncounterDirectorScript.encounter_count()` without declaring the script preload. Godot emitted `Identifier "EncounterDirectorScript" not declared in the current scope`, then failed to load the test script. The ambience generator's Python compile, two-run SHA-256 reproducibility check, and seven WAV generation steps had passed before this blocker.
- **Root-cause fix:** added `const EncounterDirectorScript = preload("res://scripts/encounter_director.gd")` beside the existing test preloads. This restores the missing test dependency without weakening or removing assertions. Commit `5caa26afb5c515fe05f98306903edaa606e29243`.
- **Documentation reconciliation:** ported the verified mainline ART-014 evidence into this integration branch's ROADMAP, IMPLEMENTATION_STATUS and AGENT_TASKS while preserving the AUD-003 contract/checkpoints. The current integration branch HEAD after these doc reconciliations is `40c8f93895ad3d1e0dca926480984dec2fa8ca1d`.
- **Verification state:** fix is committed, but no workflow result for the corrected head has been observed yet. Do not treat AUD-003 as verified. Next action: obtain a fresh exact-head PR workflow run, inspect all jobs/logs/artifacts, and fix any subsequent root cause.


## AUD-003 failure recovery checkpoint — 19 December 2026
- **Branch:** `aud003-mainline-integration`; **latest HEAD at checkpoint:** `40c8f93895ad3d1e0dca926480984dec2fa8ca1d`.
- **Failed workflow:** Run #640 (`50337194549`) on pre-fix SHA `f8e9971329c4eb20ef0b27d632124a77e1adac50`; main job `155280065108` failed while parsing `tests/test_game_flow.gd:631` with `Identifier "EncounterDirectorScript" not declared in the current scope`. The failing test references a global declared in `scripts/main.gd`; SceneTree test scripts require their own preload.
- **Root-cause fix:** commit `5caa26afb5c515fe05f98306903edaa606e29243` adds the explicit preload to `tests/test_game_flow.gd`. The diff is one line; no assertions or CI gates were changed. Latest branch file inspection confirms the declaration at line 8 before the test use at line 631.
- **Run #640 generator evidence:** `python3 -m py_compile tools/generate_ambience.py`, two generator executions, identical SHA-256 manifests, exactly seven non-empty 8-second WAVs all passed. Godot imported all seven ambience WAV resources before encountering the test parse error.
- **Downstream:** Android emulator and Windows jobs were skipped due to main-job failure. No platform/runtime pass is claimed. Documentation-only commits followed the source fix; no exact corrected-head full CI result was available at checkpoint. Next action: trigger/inspect a fresh PR validation from the corrected head, then fix any further root cause from actual logs.
## QA-016 current checkpoint — staged active-run save recovery (19 December 2026)
- **Code/test checkpoint:** main commit `ed3dececf992e0048263fd2f34d48aa8b8a7b43a`.
- **Files:** `scripts/active_run_store.gd`, `tests/test_active_run_store.gd`.
- **Implementation:** JSON is written to a same-directory `.tmp`, flushed and parsed before replacement. The current primary is moved to `.bak`; the staged file is moved to the now-absent primary path. Failed replacement attempts restore the backup; `load_run()` restores a valid backup if the primary is missing or corrupt. A valid backup is retained if recovery cannot restore it.
- **Review correction:** Direct rename-over-existing was rejected after inspecting Godot 4.4.1 Windows `DirAccessWindows::rename()` source: the Windows implementation removes a different existing destination before `MoveFileW`. The current two-step backup flow avoids that destructive destination-overwrite path and has explicit recovery.
- **Regression coverage added and executed:** Existing save validation/round-trip tests plus valid overwrite, invalid replacement preservation, stale `.tmp` cleanup, missing-primary backup recovery and corrupt-primary backup recovery. Run #730 passed the Windows filesystem suite (10 suites) and all main Godot suites.
- **Workflow:** Run #730 / `50358398658` tested `c9dc11eae7206515e7dac64262080d2a34ad1dd0`; main validation/export, Android emulator runtime and Windows runtime jobs all passed. Current main HEAD `ad2f2d693024c433fc74faf6ec12e9e57d56a5dc` contains only documentation and generated `AI_ACTIVITY.md` changes after the tested source/workflow commit.
- **Still open:** Physical storage interruption/power-loss testing, physical Android gameplay/performance, interactive Windows gameplay, and human visual/audio approval. Emulator telemetry is too sparse for sustained performance conclusions.
- **Status:** Verified for the current main source/workflow tree on Run #730. The run tested code commit `c9dc11e`; current main HEAD differs only in generated AI_ACTIVITY.md. Physical storage interruption/power-loss durability remains an explicit unverified limitation.


## QA-017 — Windows default-path save/Continue smoke (Verified, 19 December 2026)

- Mainline source commit `7337f69e3004e954c09869d49e89806cb063780b`; Run #745 / [50366971402](https://github.com/kage049754/Cgame/actions/runs/50366971402), all three jobs succeeded. Current main HEAD at verification: `5daeffdc51302c8cbbd1ef565c3bc5fc4dfdd9ac`, with documentation/activity-only descendants after the tested source commit.
- The exported Windows app uses `ActiveRunStore.DEFAULT_PATH`, checks Continue Run visibility, restores health 18, replaces the save with health 17, restores the replacement, and cleans up only after successful assertions. The runtime emitted `ACTIVE_RUN_RUNTIME_SMOKE: PASS` and exited 0.
- Non-destructive preflight refuses when the primary, `.tmp`, or `.bak` path exists. The four-case isolated regression covers the empty namespace and each collision; sentinel bytes remain unchanged on refusal. `scripts/active_run_store.gd` was not modified.
- Full Godot/game-flow suites and Android/Windows exports passed. Windows active-run store suite passed 10 suites. Android emulator main/card-art/Dealer/Shark/Reaper paths installed, launched, reached markers, remained alive after screenshots, and passed fatal/ANR checks.
- Artifacts inspected: Android debug `17258481907`; Android emulator evidence `17257913081`; Windows x64 `17258921467`; Windows runtime evidence `17258980831`. APK v1/v2/v3 signing verification and ZIP integrity checks passed.
- **Status:** Verified for automated and CI runtime acceptance. Not claimed: physical Android gameplay, interactive Windows gameplay, process-restart durability, physical storage interruption/power-loss durability, or human usability approval.



## Current owner direction — Android-only and UI redesign (19 December 2026)

- **Platform:** Android only. Windows exports and Windows runtime CI have been removed on the `android-only-release` work branch. Godot headless save/recovery tests remain in the Linux validation job; Android emulator runtime remains the platform smoke gate.
- **Current UI implementation:** Initial main-menu redesign committed on this branch: responsive premium dark-fantasy panel, improved title hierarchy, clearer Survival/Dungeon Run choices, concise mode descriptions, and grouped audio/accessibility controls. This is an initial implementation pending CI and screenshot review, not a claim that the full UI is finished.
- **Immediate known blocker:** Mainline Run #752 failed at the Survival ambience game-flow assertion on `a1cc6cb9331d9362406c20ba632b437b8db3be3f`. Branch includes a deterministic test adjustment that explicitly validates both active-table and resolved-survival ambience states.
- **Verification state:** Branch changes have not yet passed a new build. Wait for the actual PR workflow result, inspect logs, fix any failures, rebuild, inspect APK artifacts, and only then report verified status. Physical Android device validation remains open.


## UI-REDESIGN-002 verification — responsive panel centering (19 December 2026)

- **Branch / tested SHA:** `android-only-release` / `d47c9ba4bb275a72e6d2cb6e0cdce38ed5443ecd`.
- **Workflow:** Run #769 / [50373965018](https://github.com/kage049754/Cgame/actions/runs/50373965018). Main validation/export job `155407927048` passed; Android emulator job `155410743829` passed.
- **Automated evidence:** Godot import, blackjack rules, Trump Card, class, progression, build system, active-run save/recovery, runtime smoke preflight, encounter director, Dungeon route, safe-area, accessibility, audio, opponent, card-art, scene/mode-flow suites passed. The strict responsive centering regression that failed on Run #766 passed on the corrected source.
- **Android artifacts:** ARM64 debug APK `17261294441`; x86_64 emulator APK `17261682491`; card-art preview `17261622631`; Dealer rig preview `17262385363`; Shark rig preview `17261537453`; Reaper rig preview `17261981367`; runtime evidence `17262126026`. APK structure/ABI and CI signing checks passed; ZIP integrity was inspected for the main APK artifacts.
- **Runtime evidence:** Android API 34 x86_64 emulator installed/launched the main app and all four preview APKs; expected scene-ready markers were observed; main app PID remained 2429 after screenshot; no active ANR or fatal app exception was found. Main app launch-to-ready: 8,867 ms; PSS: 194,181 KB. Emulator-only evidence; not physical Android validation or sustained performance profiling.
- **Visual review:** Inspected `blackjack-requiem.png` from artifact `17262126026` (2400×1080 landscape). Table is exposed on the right and panel bounds are stable, but the class-selector portrait is oversized, the menu scrollbar is visible, and stacked mode buttons still read as a generic form. No active-gameplay HUD, portrait, or tablet screenshot is present in this artifact.
- **Status:** UI-REDESIGN-002 **Verified for panel centering, containment, automated suites, Android export, and emulator launch**. Overall UI-REDESIGN-001 remains **In progress**; visual composition is not signed off. Portrait/tablet, active gameplay interaction, physical phone, and human usability review remain open.

## UI-REDESIGN-003 — Compact responsive lobby class selector (In progress)

- **Evidence basis:** Screenshot critique above. Task contract added to `AGENT_TASKS.md`.
- **Implementation:** `scripts/main.gd` resizes loaded class portraits to 44×44 px before adding them to the OptionButton; `tests/test_game_flow.gd` checks all three actual icon dimensions. The first attempt to use `OptionButton.icon_max_width` failed on Godot 4.4.1 and was replaced with the texture-resize implementation.
- **Commits:** task contract `284943245924d6fc849963720293fe12a01ec0b6`; initial source `607ec8b2b95b1b5a83803db8ec9c5f002ae65e3a`; initial test `ba0d996b4be95601cbf0a2144ecf5bbcc103be26`; corrected source `96088aeedf98a48aa28e5f98a0f56c353f255ce4`; corrected test `5833811156106dd477757897a699e289825ad13c`.
- **Run #772:** failed because Godot 4.4.1 rejected `OptionButton.icon_max_width`; emulator job skipped. The failure was inspected and corrected rather than bypassed.
- **Run #773 exact head:** `5833811156106dd477757897a699e289825ad13c`; workflow `50376710825`; main job `155417492833` passed and emulator job `155420133452` passed. Android ARM64 APK artifact `17262017301`; x86_64 APK `17260854962`; runtime evidence `17263835081`.
- **Runtime evidence:** Android 14/API 34 x86_64 emulator; main app PID `2375` remained alive after screenshot; `BLACKJACK_REQUIEM_SCENE_READY` observed; no `FATAL EXCEPTION`, `SCRIPT ERROR`, `ERROR`, ANR, or fatal signal in app log. Launch-to-ready `6,551 ms`; PSS `193,877 KB`. Emulator-only, not physical-device validation.
- **Visual review:** 2400×1080 landscape screenshot from artifact `17263835081` confirms compact class portrait and visible table, but the menu scrollbar remains. UI-REDESIGN-003 is therefore not yet verified; the menu's vertical spacing/button heights are being reduced and a no-scrollbar regression is being added before another exact-head build.
- **Next visual work:** Reassess the landscape lobby after compacting the crest. If the scrollbar persists, inspect actual minimum-size contributors before changing layout. Then design an authored class/mode selection composition and capture portrait plus active gameplay HUD evidence.


## UI-REDESIGN-003 follow-up gate

- The Run #773 landscape screenshot still contains a visible menu scrollbar despite the compact class portrait. The next exact-head CI run must validate the new no-scrollbar assertion and inspect the refreshed screenshot before this task can be marked Verified.
- Once the lobby overflow is resolved, capture a separate active Survival gameplay HUD screenshot; lobby readiness alone does not establish gameplay readability.


## ARISE checkpoint — lobby overflow corrective gate (19 December 2026)

- **Branch:** `android-only-release`, PR #30. Android is the only release platform.
- **Active task:** `UI-REDESIGN-003-R1` — remove landscape lobby overflow without hiding content. **Status: In progress; not verified.**
- **Source change:** `d838c27d9aa199ba04564e2ccf938cea5fdf4007` compacts the landscape lobby: VBox separation 4 px, panel vertical padding 14 px, primary mode/Continue controls 48 px, class selector 44 px; scroll remains enabled as a fallback. `scripts/main.gd` source blob currently `14ca4366fb61d9b052a63fd6d588c3a84bf2c66f`.
- **Initial regression coverage:** `84701cab322f9eb483e1a1304dcccee7a053a620` added named-control/touch-target checks. Run #781 / `50379208854` on that exact commit completed with failure at the no-scroll assertion while the headless root viewport was 1280×1280. All 30 preceding validation steps passed; no source parse/test failures were reported elsewhere. Android exports and emulator job were skipped. The failed assertion was applied to the square centering viewport, not the Android landscape target.
- **Failure repair:** Contract correction `3f08f60ab64d12d3379b7f09cf1f84c030406f17` records the correct acceptance conditions. Test commit `42e05363330d92f2cb4cb219ebb9b15af47f5e85` preserves the square centering/containment checks and adds a separate 1600×720 landscape test that temporarily makes Continue Run visible, checks no vertical scrollbar and verifies all three mode controls remain inside the menu, then restores the original window size and visibility. Test file blob currently `f6d0e17132350ea9f4e7a034e0f3181e14d0a15e`.
- **Workflow attempts after correction:** Run #783 / `50379994950` and Run #784 / `50380020645` were cancelled before the validation steps executed. They provide no pass/fail evidence. Run #784 was retried once but remained cancelled. No APK artifact or refreshed screenshot exists for the corrected test commit yet.
- **Next action:** Run the exact corrected head through full Godot validation, ARM64/x86_64 Android export, APK integrity checks, emulator install/launch, and screenshot capture. Inspect the landscape screenshot and game-flow log before accepting the lobby overflow correction. If the landscape/Continue Run assertion fails, diagnose the actual layout metrics and change the source; do not weaken the assertion.
- **Known visual issues after the lobby gate:** The Run #773 screenshot (artifact `17263835081`, 2400×1080) still shows the pre-correction scrollbar and generic stacked mode buttons; the table composition is sparse. The next independent visual workstream is an active-gameplay HUD review with an exact Android screenshot. Physical Android validation and human visual approval remain open.


## ARISE checkpoint — UI-REDESIGN-003-R1 verified (19 December 2026)

- **Exact PR head tested:** `ba85396589d0694134fa9053d20da22b1d14a920` on `android-only-release`, PR #30. GitHub Actions Run #788 / `50380210215`; both jobs succeeded: validation/export job `155430581414`, Android emulator job `155433432650`.
- **Corrected test:** `tests/test_game_flow.gd` retains the 1280×1280 square centering/containment checks, then explicitly switches to 1600×720 for the no-scrollbar gate, temporarily forces Continue Run visible, verifies Survival/Dungeon Run/Continue controls remain inside the menu, and restores the original state. The complete scene/mode-flow suite logged `BLACKJACK REQUIEM GAME FLOW: PASS`; all preceding Godot suites passed.
- **Android packages:** ARM64 debug APK artifact `17264480264`; x86_64 emulator APK artifact `17262633699`. Both passed APK ZIP integrity checks; CI apksigner verified v1/v2/v3 signatures, aapt confirmed package `org.kage049754.blackjackrequiem`, and ABI libraries were present. Independently downloaded APK SHA-256: ARM64 `593ef584ceab9ba370972ac12d903755c51cd11a09412981c20f191625a49f65`; x86_64 `01e7f02adf4d433232d47c67f8f6b997f9b07cc4ed9f9ee1846f67a3cbf58b2d`.
- **Runtime artifact:** `17263299545` (five 2400×1080 screenshots plus diagnostics). Main app and card-art/Dealer/Shark/Reaper preview APKs all installed/launched, emitted their expected readiness markers, retained their process PIDs after screenshot capture, dismissed/avoided the immersive confirmation, and passed emulator telemetry. App-scoped log scans found no Godot SCRIPT ERROR/ERROR, fatal exception, ANR, or resource-leak markers. Main app: PID 2377; launch-to-ready 6,609 ms; PSS 174,787 KB. Emulator is Android 14/API 34 x86_64, fixed at landscape ROTATION_90. These metrics are emulator-only and are not physical-device performance claims.
- **Visual inspection:** The exact Run #788 main screenshot `blackjack-requiem.png` is 2400×1080. It has no visible vertical scrollbar; the class selector, Survival/Dungeon Run, settings and supporting labels fit; the 3D table remains visible on the right. The card-art gallery and all three opponent rig screenshots were also inspected. The lobby still uses generic stacked rectangular mode buttons and the table composition is sparse; UI-REDESIGN-003-R1 only closes the overflow gate, not the full visual redesign.
- **Status:** UI-REDESIGN-003-R1 Verified for its stated landscape scope. Portrait/tablet aspect ratios, active gameplay HUD, reward/route/results overlays, physical Android interaction/performance, and human visual sign-off remain open.
- **Next:** Begin UI-REDESIGN-004, an active-gameplay HUD redesign. First add deterministic gameplay-preview evidence so the actual hand, opponent state, health/effects, primary actions and contextual secondary actions can be inspected on-device. Do not claim gameplay UI quality from the lobby screenshot.


## ARISE checkpoint — UI-REDESIGN-004 started (19 December 2026)

- **Verified prior gate:** UI-REDESIGN-003-R1 passed Run #788 / 50380210215 on ba85396589d0694134fa9053d20da22b1d14a920. Landscape lobby screenshot has no vertical scrollbar; full result and APK/runtime evidence are recorded above.
- **New task:** UI-REDESIGN-004 adds a deterministic gameplay HUD preview. Current screenshots prove lobby and asset rigs only; they do not show a live hand, dealer hole card, combat state, health, or action hierarchy.
- **Preview implementation:** --gameplay-hud-preview starts the production Survival/Knight gameplay panel with fixed A-spade/7-heart (18) player hand, K-club/6-diamond dealer hand, 16/20 player health, 14/18 opponent health, shield/damage effects and the real action controls. Preview mode bypasses ActiveRunStore writes.
- **Evidence path:** New x86_64 Android export preset, CI signature/package/ABI/ZIP validation, emulator installation, readiness marker, and screenshot artifact under runtime-evidence/gameplay-hud-preview/.
- **Next:** Inspect the first gameplay screenshot and redesign the actual HUD from that evidence. Do not confuse preview harness success with final gameplay UI approval. Portrait/tablet and physical-device testing remain open.


## UI-REDESIGN-004 screenshot diagnosis and HUD revision (Run #794)

- **Preview validation:** Run #794 / 50382735540 passed both jobs on exact head 53e9b5d214850057cc5fb684b0c1713bc229f7bb. Runtime artifact 17266400638 contains the new 2400×1080 Android 14 screenshot under gameplay-hud-preview/. Readiness marker and scene-ready marker passed; PID 3476 remained alive after capture; launch-to-ready was 6,659 ms; PSS 197,940 KB; app log scan found no SCRIPT ERROR, fatal exception, ANR or resource-leak markers. Emulator-only evidence.
- **Screenshot diagnosis:** The 88%-opaque full-screen game panel obscures the table; side-by-side hand panels push cards away from the table center; 48×70 logical cards are too small; all nine actions share one HFlow row; effects are compressed into a dense single line. This is structural hierarchy debt.
- **Current revision:** Reduce outer HUD opacity, soften hand panels, stack dealer/player hand zones around the table, enlarge card faces to 76×110 logical, align player/opponent health to opposing edges, and separate Hit/Stand/Double into a primary row with six discoverable secondary actions in a tactical row. Preserve all handlers and state rules.
- **Acceptance:** The next exact-head run must pass Godot tests, landscape no-scroll assertion for gameplay, Android export/signature/package/ABI checks, emulator install/launch/readiness/PID checks, and a fresh 2400×1080 screenshot inspection. Physical Android validation remains separate.


## UI-REDESIGN-004 — landscape HUD overflow correction (Run #795)

- **Failure:** Run #795 / 50384935844 passed the non-layout tests and deterministic preview startup, then failed only the new assertion that the 1600×720 gameplay HUD must not show a vertical scrollbar. The marker BLACKJACK_REQUIEM_GAMEPLAY_HUD_PREVIEW_READY was emitted; Android export and emulator jobs were skipped because the scene-flow test failed.
- **Root cause:** Stacking the original vertical hand panels doubled their vertical content (heading, cards, text summary, score) and exceeded the landscape viewport.
- **Correction:** Keep dealer and player hand zones stacked around the table, but make each zone a compact horizontal band: opponent/player identity and card summary on the left, enlarged cards centered, score on the right. Reduce band height to 126 logical pixels, soften the hand-panel fill to 54%, and tighten content spacing. Keep the transparent 18% outer overlay, enlarged 76×110 cards, left/right health rails, and separate primary/secondary action rows.
- **Diagnostics:** The flow test now prints ScrollContainer viewport, content minimum size, vertical max and page before the no-scroll assertion, so the next failure has exact geometry rather than a guess.
- **Next:** Run Godot tests, fix any new layout/typing errors from logs, then export and capture the exact 2400×1080 Android gameplay screenshot again. Do not accept the visual redesign until the new screenshot is inspected.


## UI-REDESIGN-004 — Run #796 visual review and final polish

- **Run:** #796 / 50385732793 passed both jobs on exact tested head d826969744da50d0f6056b57fdb272bcfda87b9f. Godot flow suite passed the landscape no-scroll assertion; all six Android packages exported; the emulator installed and launched all six app paths.
- **Runtime evidence:** artifact 17266047642. The gameplay screenshot is 2400×1080, Android 14/API 34 x86_64, ROTATION_90. Main gameplay preview PID survived screenshot capture; app-scoped logs contained no SCRIPT ERROR, fatal exception, ANR or resource-leak markers.
- **Visual result:** Two compact horizontal hand bands (dealer above, player below), enlarged cards, left/right health rails, visible 3D table, a primary Hit/Stand/Double row, and a separate tactical action row. The 1600×720 flow test reports ScrollContainer content minimum 534×575 against page height 575, with no vertical scrollbar.
- **Remaining polish:** Center the card group within each hand band (the first screenshot shows it left of the table center), reduce hand-panel opacity to reveal more felt, and shorten the dense effects line without increasing its vertical height. Re-run no-scroll and screenshot checks after these changes.
- **Physical device:** Not yet tested. Emulator evidence does not claim physical Android performance or touch validation.


## UI-REDESIGN-004 — Run #797 test-script parse correction

- Run #797 / 50387586730 failed before scene-flow execution because the new card-centering assertion inferred untyped values from get_child().global_position and get_child().size.
- Corrected the test by explicitly casting the card children to Control and typing their geometry as float and Rect2. No gameplay runtime code changed in this correction.
- Rebuild and run the full flow suite before proceeding to APK export and emulator capture.


## UI-REDESIGN-004 — Run #798 compact effect assertions

- Run #798 / 50388325319 passed the new layout metrics and card-centering assertion, including a 1600×720 viewport with content minimum 534×575 and no vertical scrolling.
- The flow test then failed two old copy assertions expecting “IRON VEIL SHIELD 5” and “NEXT WIN +3 DAMAGE”. The new HUD deliberately shortens these to “SHIELD 5”, “GUARD -1”, and “NEXT WIN +3”.
- Updated the assertions to verify the same shield amount, Knight guard effect, and primed damage value using the compact labels. Game mechanics and values are unchanged.
- Rebuild and continue to APK/runtime verification.


## UI-REDESIGN-004 — Run #799 visual review and size/contrast refinement

- **Run:** #799 / 50388981935 passed both jobs on exact tested head b5cedf5616c29f489119a1f8a9f76ac05c587e08. Godot flow tests, 1600×720 no-scroll and card-centering checks passed; all six Android packages exported; emulator smoke and screenshot capture passed.
- **Runtime evidence:** artifact 17267427504. 2400×1080 gameplay preview on Android 14/API 34 x86_64. App remained alive after screenshot capture; no app-scoped SCRIPT ERROR, fatal exception, ANR or resource-leak markers.
- **Visual review:** The dealer/player bands are now centered, card faces are readable, the 3D table is visible, health rails oppose one another, the effects line is compact, and primary/secondary actions have separate hierarchy.
- **Final refinement:** Increase cards from 76×110 to 88×126 logical; increase Hit/Stand/Double to 64 logical height while keeping secondary controls at 48; reduce outer/hand scrim opacity and vertical spacing. The existing exact no-scroll assertion must continue to pass at 1600×720.
- **Physical-device testing:** Not yet performed; emulator evidence is not a substitute for installing and testing on the user's phone.


## UI-REDESIGN-004 — Run #800 test syntax correction

- Run #800 / 50390886709 failed at test_game_flow.gd:141 with a parse error. The 64dp primary-action assertion had been concatenated onto the preceding action-group assertion during test editing.
- Separated the assertions onto their own GDScript lines. No gameplay code changed in this correction.
- The 88×126 card-size and 64dp primary-action changes remain unverified until the corrected test and Android emulator run complete.


## Historical checkpoint — QA-018 implementation before exact-head Run #808 (superseded)

- **Branch / exact implementation commit:** `android-only-release` / `2aaf1cb3a407304dd3c0c638dd80871fcdf34182`.
- **PR:** #30 — Android-only scope and mobile UI redesign foundation.
- **QA-018 changes:** Added deterministic Dungeon active/intermission and Reaper boss ambience checks to `tests/test_game_flow.gd`. Existing Survival test keeps the randomized opening-hand assertion conditional on `round_finished`, then explicitly verifies active table and resolved Survival ambience. No production gameplay/audio code changed.
- **Task contract:** QA-018 was added to `AGENT_TASKS.md`; this checkpoint predates exact-head verification and is superseded by the Run #808 result below.
- **Workflow:** Run #804 / `50393109425` was cancelled by subsequent commits and is not acceptance evidence. Exact-head Run #808 completed successfully.
- **Historical failure:** Main Run #752 / `50369345095` failed at the old RNG-dependent Survival ambience assertion after all preceding Godot tests passed. Android-only PR #30 already had the core RNG-safe correction; QA-018 extends deterministic coverage to Dungeon and Reaper.
- **Visual work in parallel:** UI-REDESIGN-004 refinement added 88×126 logical cards, 64dp primary controls and 48dp secondary actions. The exact Run #808 screenshot later revealed the Dealer model is completely obscured by the full-width hand band; see the current UI-REDESIGN-005 follow-up.
- **Next at that time:** Inspect exact-head evidence. This checkpoint is superseded by the completed Run #808 record below; physical Android validation remains open.


## ARISE checkpoint — Run #808 complete; emulator and screenshot reviewed

- **Code branch / exact tested HEAD:** `android-only-release` / `a837aff66708d5200af2457d6e8349a97c282f65`.
- **PR:** #30 — Android-only scope and mobile UI redesign foundation.
- **Run:** #808 / `50393816160`. Main job `155478561644` and emulator job `155481101833` both completed successfully.
- **Godot test evidence:** All import, rules, save, progression, accessibility, audio, opponent, card-art, scene and mode-flow steps passed. The scene/mode-flow suite includes QA-018's deterministic Survival/Dungeon active/intermission and Reaper boss ambience checks. UI-REDESIGN-004's 88×126 logical card, 64dp primary-action, 48dp secondary-action and 1600×720 no-scroll assertions passed.
- **APK exports:** ARM64 debug APK artifact `17268758305`; x86_64 emulator APK `17268319071`; x86_64 gameplay HUD preview APK `17268643341`; card-art preview `17270445286`; Dealer rig `17269172678`; Shark rig `17269172682`; Reaper rig `17268269289`.
- **Integrity inspected:** Downloaded debug, emulator and gameplay preview APK ZIPs; `unzip -t` reported no errors. Native library ABIs: debug `arm64-v8a`; emulator and gameplay preview `x86_64`. CI `apksigner verify` logs show v1, v2 and v3 true for the gameplay preview; CI also verifies signatures for the exported APK set. Package ID `org.kage049754.blackjackrequiem`, version `0.1.0`, versionCode `1`, compile SDK `34`. These are debug-signed artifacts, not a production signing release.
- **Uploaded artifact ZIP SHA-256:** debug `2f2ef6907799942bc340a4e1160606057fdbd334fb1a36192477ae556aaa2950`; emulator `67d575b1618398faed766b1f72c19c5396f117e42ffdb54e3cb833630423e947`; gameplay preview `3a5befa757854fbf4de457cfa2c47a2f5b3ea2f426525da565fbac3f4b2e948c`.
- **Visual review:** Run #799 artifact `17267427504` was inspected as the pre-refinement baseline. Exact-head gameplay screenshot `gameplay-hud-preview/blackjack-requiem.png` from runtime artifact `17269724997` was inspected at 2400×1080. Only a tiny Dealer face/hat sliver is visible between cards, with no readable upper-body silhouette; the hand bands dominate the table. UI-REDESIGN-004 is not visually accepted; UI-REDESIGN-005 is merged but awaits exact-head CI and screenshot review.
- **Prior canceled runs:** #804 (`50393109425`) and #806 (`50393352128`) were canceled by later commits and are not acceptance evidence.
- **Next:** QA-018 and DOCS-ANDROID-001 are Verified. UI-REDESIGN-005 is merged into `android-only-release` as PR #33 commit `a417d0b508c86664ba32705d2a13e0fc463e04c3`. Run #811 (`50399722264`) is pending on base head `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`; inspect its completed jobs, exact logs and artifacts before accepting the UI changes. Physical Android testing remains open.

## DOCS-ANDROID-001 checkpoint

- **Branch:** `android-only-docs-consistency`; task contract recorded in `AGENT_TASKS.md`.
- **Committed changes:** GODHOOD_MODE.md now states Android-only in mission, Mode A, release gates, Godot quality and artifact verification. TEST_MATRIX.md has Android-only active columns; legacy Windows evidence is explicitly historical. RELEASE_CHECKLIST.md has no Windows release checklist and marks Windows retired.
- **Queued follow-up:** QA-019 replaces the old Windows-only app-level save/Continue smoke with a dedicated Android x86_64 emulator smoke. The current Android emulator job still does not exercise the production default-path save flow.
- **Status:** Verified / merged. PR #32 was squash-merged into `android-only-release` as commit `975a6427cb1b0bc4df792d8be5cfc75b78eacad0`. Cross-document search passed; remaining Windows references are historical or explicit retirement notices.


## ARISE checkpoint — Run #808 complete; UI screenshot reviewed (19 December 2026)

- **Verified task:** QA-018 — deterministic Survival/Dungeon/Reaper ambience routing. Exact head `a837aff66708d5200af2457d6e8349a97c282f65`, Run #808 (`50393816160`), both jobs passed.
- **Godot test job:** `155478561644` passed import, rules, store/save, progression, accessibility, audio, opponent, card-art, scene and mode-flow suites. The mode-flow suite includes QA-018 and UI-REDESIGN-004 card/action/no-scroll assertions.
- **Android export:** ARM64 debug APK `17268758305`, x86_64 emulator APK `17268319071`, x86_64 gameplay preview APK `17268643341`; CI verified package/signatures and ABI. Downloaded APK ZIPs passed `unzip -t`; debug APK contains `arm64-v8a`, emulator/preview APKs contain `x86_64`. CI signature verification reported v1/v2/v3 true. Package `org.kage049754.blackjackrequiem`, version 0.1.0, versionCode 1, compile SDK 34. Artifacts are debug-signed, not production-signed.
- **Android emulator:** job `155481101833` passed on Android 14/API 34 x86_64. Runtime artifact `17269724997` includes lobby, card-art, Dealer/Shark/Reaper rig and gameplay HUD screenshots, readiness/activity/PID/window/logcat evidence. All five app paths launched and captured screenshots; the gameplay PID remained alive after capture and the app remained top-resumed. App-scoped logcat showed no fatal exception, GDScript error, ANR or crash.
- **Gameplay screenshot:** `gameplay-hud-preview/blackjack-requiem.png`, 2400×1080. Verified: 88×126 logical cards, 64dp primary actions, 48dp secondary actions, separate action rows, centered cards, table visible and 1600×720 no-scroll assertion. Rejected visual composition: the Dealer 3D model is entirely obscured behind the full-width dealer hand band; both bands dominate the viewport and the effects line remains a plain ticker. UI-REDESIGN-004 is not visually accepted.
- **Performance limitation:** The emulator used software rendering/TCG. The short capture contained only 9 frames (PSS about 198 MB; p50 frame duration about 316 ms, max about 502 ms). This is not a meaningful warmed-up gameplay performance baseline and is not physical-device evidence. Add a separate sustained Android performance pass after visual composition stabilizes.
- **Next P0:** UI-REDESIGN-005 — constrain the hand bands, reduce scrim/border dominance, and reframe the existing Dealer so the face/upper silhouette is visible. Keep all current card/action/no-scroll assertions. Then continue with effects-chip hierarchy and table material polish.
- **Platform docs:** DOCS-ANDROID-001 is verified/merged (PR #32, merge commit `975a6427cb1b0bc4df792d8be5cfc75b78eacad0`). QA-019 Android exported-app save/Continue smoke remains queued. Physical Android installation/gameplay remains open.


## UI-REDESIGN-005 implementation checkpoint — 19 December 2026

- **Active branch:** `ui005-opponent-staging` (feature branch from `android-only-release`). Base branch commit: `975a6427cb1b0bc4df792d8be5cfc75b78eacad0` (PR #32 docs merge). PR #33 head at merge: `2366f9b243bb68aed1d9f237872cdb5854e6d9cc`; merge commit: `a417d0b508c86664ba32705d2a13e0fc463e04c3`. Current `android-only-release` head before this status-sync branch: `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`.
- **Implementation:** `scripts/main.gd` changes the gameplay camera pitch to −39°, moves the opponent stage to z=−3.85 and scales it to 0.66, constrains both hand panels to a centered responsive maximum of 1180 logical px (or available content width), and reduces panel fill/border alpha to 0.22/0.52.
- **Regression coverage:** `tests/test_game_flow.gd` now checks two hand panels, width cap and centering, panel alpha, active opponent/model visibility, projected Dealer-face position above the dealer panel, five-card visual bounds, split-hand status/active-hand rendering, 1280×720/1920×720 alternate landscape widths, and long status text without vertical scrolling.
- **Design/test documentation:** `UI_REDESIGN_DIRECTION.md` records the Run #808 screenshot findings and UI-REDESIGN-005 approach. `TEST_MATRIX.md` now records the automated and runtime acceptance checks. `AGENT_TASKS.md` marks UI-REDESIGN-005 In progress and DOCS-ANDROID-001 Verified/merged.
- **Local validation limitation:** No Godot executable is installed in the working container; no local import/test result is claimed. Exact CI validation is required.
- **Base branch workflow:** Run #809 (`50396720822`) on `android-only-release` commit `975a6427cb1b0bc4df792d8be5cfc75b78eacad0` completed successfully. Export/test job `155488503937` and Android emulator job `155491215393` passed. Runtime artifact `17272195396` was inspected: all five paths launched, gameplay PID `3458` remained unchanged across screenshot capture, scene-ready marker was observed, and app-scoped logcat had no fatal exception, script error or ANR. Screenshot `gameplay-hud-preview/blackjack-requiem.png` (2400×1080) shows only a tiny Dealer face/hat sliver between cards, no readable upper-body silhouette, and dominating hand bands. Software-rendered SwiftShader/TCG captured only seven frames (PSS about 198 MB; p50 about 473 ms; p95/max about 1000 ms), not a warmed-up performance baseline. At the time of Run #809, the UI-REDESIGN-005 feature branch had not yet been merged; PR #33 later merged as `a417d0b508c86664ba32705d2a13e0fc463e04c3`. Current exact-head validation is tracked under Run #811 below.
- **Next:** PR #33 was merged from `ui005-opponent-staging` into `android-only-release`; the 10-file diff was reviewed. Run #810 on merge commit `a417d0b508c86664ba32705d2a13e0fc463e04c3` was superseded by the newer task-board checkpoint; Run #811 (`50399722264`) is pending on `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`. Exact-head APK integrity and the 2400×1080 screenshot remain unverified. Keep physical Android review separate.


## Run #809 — post-document-merge verification (19 December 2026)

- **Exact head:** `975a6427cb1b0bc4df792d8be5cfc75b78eacad0` on `android-only-release`; workflow Run #809 (`50396720822`).
- **Jobs:** Godot/export job `155488503937` passed; Android 14/API 34 emulator job `155491215393` passed.
- **Runtime artifact:** `17272195396`. All five preview paths installed/launched. Gameplay PID `3458` matched before/after screenshot; scene-ready marker was observed; app-scoped logcat had no fatal exception, GDScript error or ANR.
- **Screenshot:** `gameplay-hud-preview/blackjack-requiem.png` at 2400×1080. Correction to the earlier visual description: the Dealer is not entirely absent; a tiny face/hat sliver appears between dealer cards, but the upper-body silhouette is unreadable and the broad hand bands still dominate. UI-REDESIGN-004 remains visually unaccepted.
- **Performance limitation:** SwiftShader/TCG software rendering; seven captured frames, about 198 MB PSS, p50 about 473 ms and p95/max about 1000 ms. Not a valid warmed-up gameplay performance baseline and not physical-device evidence.
- **Disposition:** QA-018 remains Verified; DOCS-ANDROID-001 is Verified/merged; UI-REDESIGN-005 remains In progress on `ui005-opponent-staging`.


## UI-REDESIGN-005 post-merge CI checkpoint — 19 December 2026

- **Merged implementation:** PR #33 squash merge `a417d0b508c86664ba32705d2a13e0fc463e04c3` into `android-only-release`; PR head at merge `2366f9b243bb68aed1d9f237872cdb5854e6d9cc`. Source changes are in `scripts/main.gd`; regressions are in `tests/test_game_flow.gd`.
- **Current branch before status-sync PR:** `android-only-release` HEAD `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`.
- **Pending workflow:** Run #811 (`50399722264`) was pending on that exact head at the last inspection. Run #810 (`50399605710`) was on the merge commit but was superseded by the newer task-board checkpoint; do not treat it as final evidence.
- **Acceptance still open:** inspect full Godot/game-flow suite, Android exports and APK integrity, emulator install/launch/logcat, then inspect the new 2400×1080 gameplay screenshot. The projected Dealer-face assertion must pass and the rendered face/upper-body must be visibly readable; node visibility alone is insufficient.
- **Physical checks:** no physical Android device validation, touch reachability, cutout/safe-area review, or sustained performance baseline has been performed. Keep those open.


## UI-REDESIGN-006 contract checkpoint — 19 December 2026

- **Active work branch:** `ui006-effects-table`, based on `ui005-postmerge-status` so the merged UI-005 source and current status documentation are present.
- **Contract/design recorded before code:** `AGENT_TASKS.md`, `TECHNICAL_DECISIONS.md`, `UI_REDESIGN_DIRECTION.md`, `TEST_MATRIX.md`, `ROADMAP.md`, `AI_COMMUNICATION.md` and `AI_REVIEW_LOG.md` now define the effect-chip rail, touch-friendly overflow overlay, and plum-charcoal felt proposal.
- **Source status:** Partial UI-006 source and tests were already present despite the previous status note. ChatGPT refined the effect rail to use measured text widths (72–144px chips), a 520px/safe-area width cap on wider screens and a 280px left-aligned cap at widths up to 720px, with a projected Dealer-left-shoulder clearance assertion, dynamic packing into at most two rows with an eight-chip ceiling and reserved N MORE control, and accessibility-scaled overflow labels. Regression coverage now includes 640×360 at 100% and 130% text scale plus viewport containment. The plum felt remains `#1B151F` with the gold rim retained. UI-005 camera/hand-panel geometry remains untouched.
- **Parallel prerequisite:** UI-REDESIGN-005 PR #33 is merged, but screenshot acceptance failed on Run #50443531267. Repair PR #36 Run #50445117210 is in progress; QA-019 PR #34 Run #50444962279 is in progress. Do not merge UI-006 until both pass and UI-005 screenshot is visually accepted.
- **Latest branch commits:** fb153ec08044aa85f755d9d7b04f5f02097a3703 fixes the maximum-visible fit check so eight chips remain visible when the measured widths and reserved N MORE fit; b663bfb56d2a869f05a66a6a71746e18434c509d adds the capacity regression. Added automated palette contrast checks: text/fill ≥7:1 and marker/fill ≥4.5:1 for beneficial, harmful and neutral chips. The source branch has not had its own CI run.
- **Next:** Review the full UI-006 diff, port/rebase onto the latest android-only-release after PR #36 and PR #34 gates, then run exact-head Godot tests, Android export/emulator screenshot and visual review. Do not merge UI-006 until UI-005 and QA-019 are verified.

## UI-006 responsive effects refinement — 19 December 2026

- Branch: ui006-effects-table; latest reviewed implementation commit: 1df4aeeddbe3eeb150ada002d2a93dbd196f774c (additional source/test commits precede it).
- Reconciled repository state: source and tests were already present although the previous status said implementation had not started. Treat all branch code as unverified until exact-head CI and screenshot review.
- Updated chip layout: measured font width at current accessibility scale; 72–144px chip width; 520px rail maximum bounded by safe viewport width; 8px horizontal gap; greedy two-row packing with a maximum of eight visible chips; reserve accurate N MORE for every omitted effect.
- Updated accessibility: overflow labels inherit text scale and expand line height; 640×360 test checks rail/overlay viewport containment at 130% scaling.
- Added tests: responsive visible-count/overflow accuracy, chip width bounds, full text preservation, compact rail centering, 640×360 100%/130% behavior, and scaled overlay label size. Fixed the existing untyped original_preview_hand test declaration on this branch.
- Not yet verified: this branch has not been rebased onto current android-only-release and has no exact-head CI run. UI-005 screenshot acceptance and QA-019 Android save gate remain separate.


### UI-006 capacity-fit correction — 19 December 2026

- Code review found the visible-count helper only tested the eight-chip ceiling when all effects totalled eight or fewer. With more than eight effects it started at seven, unnecessarily hiding a chip even when eight chips plus N MORE fit in two rows.
- Fixed the helper to test the maximum eight first while accounting for the reserved overflow button; it falls back to seven or fewer only when measured widths require it.
- Added a regression with twelve 72px chips and a 434px rail; expected visible count is eight with N MORE reserved.
- Commits: fb153ec08044aa85f755d9d7b04f5f02097a3703 and b663bfb56d2a869f05a66a6a71746e18434c509d.
- Not built or verified on exact branch head; UI-005 and QA-019 remain release gates.


### UI-006 palette contrast regression — 19 December 2026

- Added a Godot test helper using Color.srgb_to_linear() to calculate relative luminance and contrast ratios from the actual runtime palette.
- Acceptance: text/fill contrast at least 7:1; marker/fill contrast at least 4.5:1 for beneficial, harmful and neutral chips.
- Current palette calculations: text/fill 13.86:1 / 14.70:1 / 13.32:1 and marker/fill 8.46:1 / 6.82:1 / 9.63:1 respectively. These are static calculations; the Godot regression still needs exact-head CI.
- Commits 914bca14c5116c51322b317e994d0c5971da6d94 and b115e0f8698b02734c226bcd1149f21b759a95a4.


### UI-006 center-stage clearance refinement — 19 December 2026

- Screenshot review of the UI-005 repair showed the plain centered effect ticker still crossed the Dealer's head/upper-body stage. The new chip rail must not repeat that obstruction.
- On viewports up to 720px wide, cap the rail at 280px and left-align it; at wider sizes, left-align with a 520px/safe-width cap. This leaves the central Dealer/table stage clear. The overflow overlay may temporarily cover the center when deliberately opened.
- Updated the 640×360 regression to require panel width ≤280px, left alignment, and right edge ≤301px (before the 320px center line), while preserving two-row packing and overlay access.
- Commits: 361f5e7f74224e437d223ad858850a635d27d980 and 4719441859396c2ec741d0d76a0131171398c002.
- Exact-head CI remains pending; no visual acceptance claimed.


### UI-006 Dealer shoulder clearance assertion — 19 December 2026

- Added a 640×360 regression that projects the Dealer's left shoulder through the live gameplay camera and asserts the left-aligned effects rail ends at least 4 logical pixels before it.
- The rail must remain left-aligned, ≤280px wide, and end before the center line; the N MORE overlay is the only intentional expanded panel over the center stage.
- Latest test commit: 129822ac9d31ac7b5a2275aa889dc4e0769b1270. Exact-head CI remains pending; the UI-006 branch is still unrebased and unmerged.
