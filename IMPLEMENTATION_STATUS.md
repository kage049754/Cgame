# Implementation Status — BLACKJACK REQUIEM

**Engine:** Godot 4.4.1 / GDScript  
**Repository:** kage049754/Cgame  
**Branch:** main  
**Latest fully completed baseline:** Run #235 / commit 55d6607784356ee6fa8021f2b7ddb449a5d64912
**Current source-code head:** 7e9a2b64b90219944f8667a4c66d6974ffd178b3 (the next checkpoint commit updates documentation only)  
**Development policy:** [GODHOOD_MODE.md](GODHOOD_MODE.md)

## Latest verified build

**Run #301** — [49627979300](https://github.com/kage049754/Cgame/actions/runs/49627979300): main validation/export and Windows runtime jobs **success**; Android emulator job **failed before boot** because qemu could not load libpulse.so.0. Run #303 is validating the host-library fix.

The workflow completed:
- Godot 4.4.1 project import.
- Blackjack rules, Trump Card, class, progression, build, active-run save/recovery, encounter director, Dungeon route, safe-area, accessibility settings, and opponent mechanics test suites.
- Dedicated opponent-visual tests for Dealer, Shark, and Reaper.
- Full scene and mode-flow smoke test.
- Android ARM64 debug APK export and signature/package/native-library verification.
- Windows x86-64 export and PE32+ executable-type verification.
- Artifact uploads.

## Delivered artifacts

- Android debug APK archive: artifact 16850660626 (27,230,585 bytes).
- Windows x64 archive: artifact 16850910308 (34,411,228 bytes).
- Download from the [Run #235 Actions page](https://github.com/kage049754/Cgame/actions/runs/49478778059).

## Artifact inspection

Both downloaded artifact archives passed ZIP integrity checks. The APK inside the Android archive also passed internal ZIP integrity.

Android APK:
- File size: 27,482,270 bytes.
- Package ID: org.kage049754.blackjackrequiem.
- CI apksigner verification: v1, v2, and v3 signatures passed.
- ARM64 native libraries present: libc++_shared.so and libgodot_android.so.

Windows:
- Executable: BlackjackRequiem.exe.
- File inspection identifies it as a PE32+ Windows GUI executable for x86-64.
- Outer ZIP integrity passed.

These checks verify export/package structure, not successful runtime installation or gameplay on a target device.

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

## Verified milestone — AUD-002 original arranged adaptive soundtrack (18 December 2026)
- Branch / HEAD: aud-002-original-arranged-music / a4d068d1b414ad1fbc39e7428e028650c32ce453.
- PR: #15 — Original arranged adaptive soundtrack.
- Latest workflow: Run #568 / 50130506130; all three jobs succeeded: main validation/export 154576242875, Windows headless runtime 154579528390, Android emulator runtime 154579528608.
- Implementation: Six deterministic original 12-second, 80-BPM WAV loops; AudioDirector cache and dual-player crossfade; preserved Music bus, volume/mute persistence and graceful shutdown; resource cleanup in card-art test and CI leak/error guard.
- Tests: Generator compile/run and two-pass SHA-256 reproducibility; all six RIFF/PCM/peak/RMS/duration/distinctness checks; AudioDirector loop/cache/state/crossfade/mute/shutdown tests; all blackjack/Trump Card/class/progression/save/recovery/encounter/route/safe-area/accessibility/opponent/card-art/game-flow suites passed.
- Android: Debug APK artifact 17150768633, emulator x86_64 APK 17150149665, runtime evidence 17150619321. Package org.kage049754.blackjackrequiem; ARM64 and x86_64 native library checks; v1/v2/v3 signatures; ZIP integrity. Five of five emulator install/launch/readiness/PID/ANR/landscape/screenshot checks passed; app-scoped logs clean. Screenshots inspected at 2400×1080.
- Windows: x64 artifact 17150139597 ZIP checked and PE32+ x86-64 executable identified. Runtime evidence 17151602556: main scene ready, graceful audio shutdown, exit code 0, 2.15 seconds.
- Failure history: Run #566 (50127807127) failed on missing ambience sample-rate constant and pre-configuration loop assertion; both fixed. Run #567 (50128549716) exposed a resource leak in card-art test teardown; test now awaits AudioDirector shutdown and CI fails on resource leaks/errors. Run #568 passed.
- Artifact SHA-256: debug APK archive 664c6b6aaf6eb3ecef3bfdcd74eb5a9a4035bd239f5f344e0a03c96efc6de4c0; emulator APK archive a52901d0eab8b7b95190ee8961e0168f16407f38127ff8639094781204283e86; Windows archive eea23321b6a32141bfcbb5b5b3841c75d994ae7b116b648462ff925a5ed6a983; Android runtime evidence fae4b77a4ce6df2f477e3a9b086cf41b01d78756b6ce0c991e5bef9b57152264; Windows runtime evidence e23d1c959d65c64a7045ffd038728d194e5291463cf1c2ba37ba5b3571d9c930.
- Status: AUD-002 Verified for its bounded criteria. Background music remains a partial product requirement; generated arrangements are not human-mastered recordings. Physical Android speaker review, interactive Windows audio listening, human mix/mastering and performance/thermal measurements remain open. Ambient audio and full SFX library remain open.
- Next action: After the mandatory Godhood reread gate, inspect the card interaction/rendering path and select the next eligible visual/gameplay task. Do not equate this audio milestone with full game completion.

## Active checkpoint — ART-012 card deal entrance choreography (18 December 2026)
- **Branch:** `aud-002-original-arranged-music`; source changes are on the existing AUD-002 PR branch.
- **Latest implementation commits:** `b317b96b5b864c618406a024059ad805db648f84` (alternating card tilt + neutral settle tween); `417c153a5b987001bb5973a78391551708cc9fb5` (initial-pose, active-tween, settle, and reduced-motion game-flow assertions); `13d36a3964a614f2888f8f82b06c903cf74262a5` (keeps removal-cancellation assertion active before testing settle); `baacac91290a080adef0f48fae77324c93b53199` (source readability comment); task/documentation commits `acc5359410ebe7c8eef02813ba0bc179d360f7d0`, `ff7b1c5d081941051c7c19dbe11a3868ceb2fa46`, `adb71d43949b31cb93661be720bd8821c3e3aa1a`.
- **Prior verified baseline:** AUD-002 Run #569 / `50133047316` on `a14f37114cc5e18cdd1b9efe69f59a96478ab976`; main validation/export job `154585217794`, Windows headless runtime `154588264365`, Android emulator runtime `154588264445` all succeeded. Inspected logs show all 13 gameplay/system suites, card-art, and game-flow passed; Windows runtime smoke passed; Android normal, card-art, Dealer, Shark and Reaper smoke markers passed. Run #569 artifacts include Android debug `17153266114`, emulator APK `17154155417`, Android runtime evidence `17152692363`, Windows x64 `17151333894`, Windows runtime evidence `17153732379`, and four preview APKs `17153945647`, `17152826573`, `17154040651`, `17152642107`.
- **Current validation:** Run #571 / `50136393439` and manual retry job `154597998164` were both cancelled before checkout/tests. Run #569 validates the prior code only and is not ART-012 evidence.
- **Changes:** Newly inserted cards begin with deterministic alternating ±6° tilt and settle rotation to zero alongside scale/fade. Existing card controls are not rebuilt; reveal remains the existing horizontal scale flip; reduced motion skips the animation. Test adds pose/tween/settle/reduced-motion assertions while retaining existing unchanged-card, reveal and removal-cancellation checks.
- **Next action:** Trigger a fresh PR workflow on the latest head and inspect the full game-flow log. If it fails, diagnose the first causal assertion, fix without weakening tests, and rebuild. On success inspect exact-run Android/Windows jobs, artifacts, APK metadata/signatures/ABIs/ZIP integrity, emulator screenshots/logcats and Windows headless evidence. Then update ART-012 status and perform the mandatory full Godhood reread before selecting another task.
- **Open checks:** Physical Android usability/performance, physical speaker output, and interactive Windows gameplay remain untested. This is 2D UI choreography, not full 3D card animation.


## ART-012 CI interruption update — 18 December 2026
- **Latest branch HEAD:** `adb71d43949b31cb93661be720bd8821c3e3aa1a` on `aud-002-original-arranged-music` (PR #15).
- **Implementation:** Card deal entrance now adds deterministic alternating ±6° tilt and returns to neutral rotation with existing scale/fade; tests check initial pose, active tween, cancellation while active, neutral settle, and reduced-motion immediate rendering.
- **Workflow interruption:** Run #571 / `50136393439` job `154597022571` was cancelled during container image initialization. A manual retry created job `154597998164`, which was also cancelled during runner container initialization. The inspected log ends with `The operation was canceled` after Docker image layer pulls and before project checkout/import/tests. Android and Windows jobs were cancelled as dependent jobs. This is infrastructure cancellation, not a Godot failure or pass.
- **Latest-head workflow lookup:** No PR or push workflow run was returned for latest implementation commit `baacac91290a080adef0f48fae77324c93b53199` or later workflow/documentation commits at last inspection. Do not use Run #569 as ART-012 evidence; it validates the prior AUD-002 code only.
- **Next action:** Re-trigger GitHub Actions for the latest PR head, inspect full main job output (especially game-flow test), fix any first causal project failure, then inspect Android/Windows runtime jobs and artifacts. If runner cancellation repeats, capture diagnostics and record the infrastructure blocker; do not mark ART-012 Verified.
- **Known limits:** No physical Android test or interactive Windows gameplay performed. ART-012 remains 2D card UI motion, not full 3D dealing/flip choreography.


## ART-012 retry and correction checkpoint — 18 December 2026
- **Source branch / tested commit:** `aud-002-original-arranged-music` / `2151a73a15f538add6bbbbdd0c0fee19aac90ee7` (PR #15).
- **Run #579:** `50137211592`; main job `154599882596` initialized successfully, imported the project, and passed all preceding blackjack, Trump Card, class, progression, build, save/recovery, encounter, route, safe-area, accessibility, audio, opponent system/visual/scene, and card-art suites. Game-flow then failed at parse time: `tests/test_game_flow.gd:248` declared `reduced_motion_card` a second time in the same function scope. Android and Windows exports/runtime jobs were skipped because the main job failed.
- **Root-cause fix:** Commit `2151a73a15f538add6bbbbdd0c0fee19aac90ee7` renames the new ART-012 variable and its two assertions to `reduced_motion_entrance_card`; no assertion was removed or weakened.
- **Run #580:** `50139805949` was triggered for the fix commit. Main job `154608941800` was in progress at the last inspection, still initializing its container; no test result or artifact exists yet. Android and Windows jobs are not yet available/started.
- **Next action:** Inspect Run #580 after the main job advances. If game-flow fails, inspect the first causal assertion and correct it. If it passes, inspect Android/Windows jobs, complete logs, artifacts, APK signature/package/ABI/ZIP checks, emulator smoke evidence/screenshots/logcats, and Windows headless runtime. ART-012 remains unverified until all applicable acceptance criteria are evidenced.
- **No physical-device or interactive Windows validation has been performed.**

## ART-012 infrastructure retry checkpoint — 18 December 2026
- Run #580 / `50139805949` was cancelled during the Android SDK dependency-install setup, before Godot tests. Its main job `154608941800` log ends immediately after the SDK setup command starts with `The operation was canceled`; dependent Android and Windows jobs `154609663610` and `154609664665` were cancelled. This is infrastructure cancellation, not a test result.
- A single bounded retry of main job `154608941800` was accepted by GitHub Actions (`rerun_workflow_job` success). The workflow currently reports queued; no retry-attempt jobs/logs are available yet.
- Tested code remains commit `2151a73a15f538add6bbbbdd0c0fee19aac90ee7`, which fixes the duplicate GDScript local declaration. Latest documentation HEAD is recorded by the following checkpoint commits.
- Next: inspect the retry attempt once jobs appear; if it cancels again at infrastructure setup, stop retrying and record the runner blocker. If tests proceed, inspect game-flow, Android emulator and Windows jobs/artifacts. ART-012 remains unverified.

## ART-012 bounded retry outcome — 18 December 2026
- The accepted retry of Run #580 / `50139805949` produced main job `154609914923`, which was cancelled during container initialization before checkout, Android SDK setup, project import or tests. Dependent Windows job `154610200268` and Android emulator job `154610200627` were cancelled.
- The retry log/step state shows `Initialize containers` cancelled; all checkout/test/export steps skipped. This is the second infrastructure cancellation for Run #580 and follows the two cancelled runner attempts recorded for Run #571.
- **Bounded retry policy reached:** no further identical runner retries will be launched. The corrected GDScript commit `2151a73a15f538add6bbbbdd0c0fee19aac90ee7` remains unverified because CI never reached checkout/tests on the retry attempts. Run #579 did execute project tests but failed on the duplicate variable that this commit fixes.
- **Next action on resume:** re-read full GODHOOD_MODE.md and required docs; inspect whether GitHub Actions infrastructure has recovered or a materially different supported workflow execution route exists. Then run the same corrected source through CI and inspect game-flow, Android and Windows results. Do not mark ART-012 Verified until that evidence exists.

## ART-012 CI recovery — Run #583 passed; reveal-completion regression expanded (18 December 2026)
- **Validated source HEAD:** `1a749dbf0186ed12862fbf827d614a43acc59686` on `aud-002-original-arranged-music`, PR #15. Run #583 / `50140249307` completed successfully: main job `154610520013`, Windows runtime job `154613633463`, Android emulator job `154613634340`.
- **Automated tests:** Godot 4.4.1 import succeeded; blackjack (13 suites), Trump Cards (7), classes (6), progression (5), build system (6), active-run save (8), encounter director (4), Dungeon routes (3), safe-area (6), audio (3), opponent system (3), opponent visual (3 models), opponent scene (Dealer/Shark/Reaper), card-art, and full game-flow all passed. The game-flow log has `BLACKJACK REQUIEM GAME FLOW: PASS` and no matched Godot error/script-error/resource-leak markers.
- **Android exports:** Debug ARM64 APK artifact `17156841106`; emulator x86_64 APK `17156318548`; card-art `17156048291`; Dealer `17156008522`; Shark `17154214992`; Reaper `17156600854`. CI verified package `org.kage049754.blackjackrequiem`, v1/v2/v3 signatures, expected ABI libraries, and APK ZIP structure. Independently downloaded debug artifact archive and internal APK ZIP both passed integrity checks; internal APK SHA-256 `61060ed8439947dc43db6dcae5802dafc9ffdf1a18b91897ec228b56783a8307`.
- **Android emulator:** All five paths (normal, card-art, Dealer, Shark, Reaper) passed installation, scene-ready marker, resumed activity, no active ANR, live PID after screenshot, and screenshot capture. Evidence artifact `17158455012`; all PIDs remained unchanged after screenshot. Landscape rotation lock readback was `USER_ROTATION_SHELL_READBACK=lock 1`; package path remained stable after the five-second settle. App-scoped logs contained expected readiness/layout markers and no fatal exception, ANR, SIGILL or Godot script-error marker. Normal screenshot (2400×1080) inspected; this is emulator evidence, not physical-device validation.
- **Windows:** x64 artifact `17156406096`; downloaded ZIP SHA-256 `a3421bdcee28722ebd40652eeac9055a2b51527df72004acce876e431e7b2cbd`, ZIP integrity passed, executable identified as PE32+ GUI x86-64. Runtime evidence artifact `17156937310`: exit code 0, duration 2.1 seconds, graceful audio shutdown, no fatal engine/leak markers. This is headless runtime only, not interactive desktop gameplay.
- **Additional acceptance gap found during review:** existing ART-012 regression checked the dealer hole-card horizontal flip start pose but did not assert completed face-up settle or reduced-motion reveal suppression. Added both assertions in commit `24e0e4188900cd93d9d1b7184cdbd1edc5b62999`; PR Run #584 / `50145052111` is queued for this test-only extension. Keep ART-012 **In progress** until Run #584 validates the new assertions and exports/runtime dependencies.
- **Remaining limits:** no physical Android device, human visual review of the live deal motion, interactive Windows gameplay, speaker/mix review, or performance/thermal measurement.

## ART-012 final verification — Run #585 passed (18 December 2026)
- **Verified source tree:** PR #15 branch `aud-002-original-arranged-music`, tested merge SHA `30d1a4908c7f4c458391f1fe525969180570d0de`, PR head `3faf706dec512bb10d3bec43179ed66176fe7cc2`; test-extension source commit `24e0e4188900cd93d9d1b7184cdbd1edc5b62999`.
- **Run #585:** `50145272568`, conclusion success. Main job `154628137819` passed import, all rule/system/game-flow suites, six Android APK exports/verification, Windows export and uploads. Android emulator job `154631588892` passed; Windows runtime job `154631588972` passed.
- **Expanded game-flow:** all suites passed, including ART-012 active deal tween, initial alternating tilt, unchanged-card identity/tween retention, removal cancellation, neutral settled pose, dealer hole-card reveal active tween, full face-up settle, and reduced-motion immediate reveal. Game-flow rejects script errors, engine errors, leaked ObjectDB/resources and freed-target tween warnings; run output includes `BLACKJACK REQUIEM GAME FLOW: PASS`.
- **Android artifacts:** debug ARM64 `17159113209` (ZIP digest `1d88f9517f7ede744a2963381fe3fa66d52ee492fca33ea66a8719640e3447cf`); emulator x86_64 `17158953808`; card art `17157569716`; Dealer `17158383961`; Shark `17159078533`; Reaper `17157889699`. CI checked package ID `org.kage049754.blackjackrequiem`, version `0.1.0`, v1/v2/v3 signatures, ABI and APK structure. Independently downloaded debug archive and internal APK passed ZIP integrity; internal APK SHA-256 `cea94f6df264a46894bbc74965288422d0274e1edfe70eebb576a857bb4390f3`; expected native `lib/arm64-v8a/libgodot_android.so` and `libc++_shared.so` are present.
- **Android emulator:** artifact `17160115096`, digest `d5167d5b9e4e0f454b0639b5553147aebb0caa82ddd78aae7cd52cb8765528b7`; ZIP integrity passed, 158 files. Normal, card-art, Dealer, Shark and Reaper each installed, launched, reached their scene-ready marker, retained the same PID through screenshot, had no active ANR/fatal app error, and captured 2400x1080 screenshots. Landscape lock readback and stable package path after install were verified. Main screenshot inspected. This is emulator, not physical-device evidence.
- **Windows:** package artifact `17158408783`, ZIP digest `c3e86e18eafd49e0048f6729697c1a93fe574b326e3ddd88236a064f3edaa329`; ZIP passed, executable is PE32+ GUI x86-64. Runtime artifact `17158357761`, ZIP digest `875de3da162f48e03354dd90141d50f6cb69df5fc89264a0c85302b9af152f50`; process exit 0, 2.18s, graceful audio shutdown, no fatal engine/resource leak marker. This is headless startup/shutdown, not interactive gameplay.
- **ART-012 status: VERIFIED** for the defined automated, emulator, export, and headless-runtime criteria. Scope is 2D UI entrance and scale-based reveal; full 3D card physics remains out of scope. Physical Android testing, interactive Windows gameplay, live deal-motion human review and performance/thermal measurements remain open release gates.
- **Next eligible task:** after mandatory Godhood reread, inspect the production opponent presentation gap and define a bounded ART-013 task; keep physical Android and interactive Windows checks open.

## ART-013 implementation checkpoint — first CI failure and source fix (18 December 2026)
- **Branch:** `aud-002-original-arranged-music`; source implementation commits: shader `f5f8d8cd839ed9915ba1d02163b52c93179fdcb7`, material integration `3616b54c86a473ec565afb4d5fd66ad96188ed59`, test palette captures `13db54e1e40a62642e1b35f6ea10625b1f5864ac`, exact palette tests `7cce94caf5827406d4cae18f73d3a07377df0d64`, explicit test type fix `f85d7df16dc974484f6d731da007ee41fee9dcab`.
- **Run #593:** `50148444134`, tested head `7cce94caf5827406d4cae18f73d3a07377df0d64`; main job `154639349982` failed at opponent visual tests. Godot 4.4.1 project import succeeded, proving shader resource compiled/imported. Blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, accessibility, audio and opponent-system suites passed. Android/Windows exports and runtime jobs were skipped after the test failure.
- **First causal failure:** `tests/test_opponent_visuals.gd:301` used inferred `var surface_format := instance.mesh.surface_get_format(surface_index)`; Godot could not infer the type and rejected the script. No shader compile failure was reported. Corrected in `f85d7df16dc974484f6d731da007ee41fee9dcab` to explicit `var surface_format: int = ...`; UV assertion remains intact.
- **Current state:** ART-013 remains In progress; corrected source awaits a successful fresh CI run. No ART-013 export, emulator screenshot or Windows runtime result is claimed. Prior ART-012 Run #585 evidence remains valid only for ART-012 source.
- **Review notes:** imported OBJ material groups are preserved and assigned opponent-specific cached ShaderMaterials. The shader is one spatial pass using UV, NORMAL/VIEW, ALBEDO, METALLIC, ROUGHNESS, SPECULAR and EMISSION. Existing OBJ importer warnings about ignored MTL ambient terms are non-fatal; do not suppress them without a separate justified cleanup.
- **Next:** run current branch HEAD through CI; inspect opponent visual tests first, then all scene/game-flow tests, exports, emulator previews/screenshots and Windows headless evidence. Fix the first causal failure and rebuild.

## ART-013 second CI failure and test correction — Run #596 (18 December 2026)
- **Run:** `50149406977`; tested source head `79479cefd91f75093935a8ac632e9391add9492b`; main job `154642704845`.
- Project import and shader compilation passed. Blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, accessibility, audio and opponent-system suites passed. Opponent visual tests then failed only on four Reaper palette assertions; Dealer and Shark palette checks and all surface shader/UV coverage assertions passed. Android/Windows export and runtime jobs were skipped.
- **First causal issue:** the Reaper imported core node is a `Node3D` container; its actual mesh is child `ReaperImportedBodyMesh`. The palette helper incorrectly cast the container `ReaperImportedCore` to `MeshInstance3D`, returned its sentinel color, and failed all four Reaper profile checks. This was a test lookup defect, not a material or shader defect.
- **Fix:** commit `18b79069fae8691800166aa1230153514d8283f9` changes the Reaper palette assertions to read `ReaperImportedBodyMesh` while keeping the core hierarchy and all assertions intact.
- **Current state:** ART-013 remains In progress. The corrected test requires a fresh full CI run, followed by opponent scene/game-flow tests, Android/Windows exports, five emulator preview paths, and Windows headless runtime. No ART-013 platform build is claimed.

## ART-013 final verification — Run #601 passed (18 December 2026)
- **Verified branch/source:** `aud-002-original-arranged-music`, tested SHA `91c81b419b4c79174cc2e31083f721d34d3eafbb`, PR #15. Run #601 / `50151994291` completed successfully; main job `154651872402`, Android emulator job `154655111603`, Windows headless job `154655111621` all succeeded.
- **Automated tests:** Godot 4.4.1 import and all blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, accessibility, audio, opponent system, opponent visual, opponent scene, card-art and full game-flow suites passed. The visual tests verify every imported Dealer/Shark/Reaper core and Reaper weapon surface has the shared shader override and UV format, and check exact per-opponent surface palettes. No GDScript/engine error, leak or freed-tween-target failure was reported. Shader loaded from `res://shaders/opponent_surface.gdshader` in the Windows runtime log.
- **Android packages:** debug ARM64 artifact `17160864275` (archive SHA-256 `6accaf37c19258d6db7512f57bedfee810a706d19d83c2fcec68ff7216c6838b`); independently downloaded archive ZIP and internal APK ZIP passed. Internal APK SHA-256 `95b95a994128d750eea77757fc677c67fb7b4383bff18d450df3912f7cd2ab0b`, 28,493,757 bytes, package `org.kage049754.blackjackrequiem`, version `0.1.0`, v1/v2/v3 signature checks passed, ARM64 libraries `libgodot_android.so` and `libc++_shared.so` present. Emulator x86_64 APK `17162606516`; card-art `17162775532`; Dealer `17163045169`; Shark `17162626559`; Reaper `17162596557`.
- **Android emulator:** evidence artifact `17162905933`, SHA-256 `e52b1f4f78328499c6abda0ddaff1498b08281750dc58475b5d985acdccc6f62`; archive integrity passed, 158 files. Normal, card-art, Dealer, Shark and Reaper paths all installed/launched, reached scene-ready markers, retained stable PIDs through screenshot capture, reported no active ANR/fatal exception/SIGILL/Godot script error, and captured 2400×1080 screenshots. Orientation lock readback and five-second stable package install checks passed. Dealer, Shark and Reaper preview screenshots were inspected; the Reaper bone profile was darkened to retain facial detail under the stage lighting.
- **Android warning:** the preview APK launches emitted Godot's non-fatal `Failed to load cached shader, recompiling` warning on first use. The shader resource loaded, scene-ready markers arrived, screenshots were captured, and no fatal error occurred. Each preview is a separate install; first-use compilation/cache warm-up remains a device-performance observation, not a failure. No physical-device frame-time or thermal claim is made.
- **Windows package/runtime:** x64 package artifact `17163010238`, ZIP SHA-256 `b982ae78f12bfa020c51444d0cc3eba31b4e23b8a3ad1727e29c6cf011014772`, ZIP integrity passed, executable is PE32+ GUI x86-64. Runtime evidence artifact `17162720637`, ZIP SHA-256 `c50486ccdf0bbbaf675f64e430e82a5ef2e6f640063394893b999575053c39c0`, ZIP integrity passed; process exit 0 in 1.97s, graceful audio shutdown, no stderr errors. This remains headless startup/shutdown, not interactive Windows gameplay.
- **ART-013 status: VERIFIED** for the defined procedural surface-material task. It does not complete the wider production opponent presentation: sculpted/high-poly models, authored texture atlases, skeletal skinning, fully staged boss scenes, cinematic animation, and human art-direction sign-off remain open. Physical Android and interactive Windows checks remain separate release gates.