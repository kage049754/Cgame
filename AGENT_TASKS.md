# AGENT TASKS — BLACKJACK REQUIEM

**Operating model:** One AI coordinator orchestrates logical workstreams using available GitHub, research, and CI tools. These assignments do not imply separately running GPT agents. Do not claim background execution after the active session ends.

## Coordinator responsibilities
- Read the complete `GODHOOD_MODE.md` at session start and after every task checkpoint.
- Inspect branch/HEAD, roadmap, implementation status, tasks, commits, workflow runs, logs, and artifacts.
- Assign bounded tasks, avoid conflicting edits, integrate changes, independently verify evidence, and update all project records.
- Run independent work concurrently only when tool support and file ownership make it safe.

## Workstream lanes

| Lane | Scope | Completion evidence |
|---|---|---|
| Gameplay | Blackjack, combat, classes, Trump Cards, bosses, modes, progression, save/recovery | Unit + integration + game-flow tests and inspected logs |
| Visuals | Cards, opponents, environments, lighting, VFX, animation, cinematics | In-engine integration, visual regression/runtime evidence, performance checks |
| Audio | Music, SFX, ambience, routing, mix, accessibility | Audio integration tests, state-transition checks, runtime evidence |
| Android | Mobile UX, touch, safe areas, performance, APK, emulator/device | APK signature/package/ABI/integrity checks plus separate install/launch/gameplay evidence |
| Windows | Desktop UX, controls, export, runtime | Export/package checks plus actual executable launch and gameplay evidence |
| QA/Security | Independent regression, save integrity, crash/leak, security, release | Reproducible test results, inspected logs, documented findings |
| Research | Current docs, technical comparisons, risks and recommendations | Source links, date checked where relevant, clear fact/hypothesis distinction |

## Task board

Tasks are added below with IDs and updated as evidence becomes available. Do not mark a task complete based only on a workstream report.

| ID | Lane | Task | Status | Owner / file boundary | Acceptance evidence |
|---|---|---|---|---|---|
| QA-001 | QA/Security | Fix Run #285 AudioStreamWAV / AudioStreamPlaybackWAV / custom AudioServer bus shutdown leaks | Verified | Coordinator; `scripts/audio_director.gd`, `tests/test_game_flow.gd`, task/status docs | Run #290 game-flow and all suites passed; audio playback WeakRefs cleared; no audio ObjectDB/resource/bus-name leaks; Android ARM64/x86_64 and Windows exports passed; Windows runtime exited 0 |
| AND-001 | Android | Stabilize API 35 emulator SDK installation after SDK Manager Premature EOF; then verify install, launch, process survival, screenshot and logcat | In progress | Android lane; `.github/workflows/godot-ci.yml`, `scripts/ci/android_emulator_smoke.sh` | Runs #300/#301 preinstalled emulator + API 35 system image, then failed because qemu lacked libpulse.so.0; Run #303 adds libpulse0 and ldd checks; prove actual install, launch, surviving process, screenshot/logcat |
| WIN-001 | Windows | Reconfirm strict Windows headless runtime and document interactive gameplay boundary | Verified (headless only) | Windows lane | Run #290 Windows runtime evidence artifact 16920477681: exit code 0, 2.33 seconds, no fatal/resource-leak diagnostics; interactive desktop gameplay remains open |
| AND-005 | Android | Resolve Godot Android activity recreation during cold startup and verify landscape-first runtime | In progress | Android lane; `export_presets.cfg`, `scripts/ci/android_emulator_smoke.sh`, Android CI workflow | Correct landscape orientation for the 16:9 table; non-blocking launch; no activity re-entry/duplicate Godot singletons; scene-ready marker, clean app log, resumed activity and rendered menu screenshot; Android/Windows regression build |
| ART-006 | Visuals | Integrate original imported Dealer/Shark/Reaper core meshes, then advance them toward production-ready rigged characters | In progress | Visual lane; `assets/models/opponents/`, `scripts/opponent_visuals.gd`, opponent visual tests, `ASSET_CREDITS.md` | Each opponent loads its OBJ/MTL core below `OpponentModel`; material surfaces and non-trivial bounds asserted; boss stages/attack props/game flow remain intact; Godot import, visual/scene/game-flow tests and Android/Windows export regression pass; provenance recorded. Final rigs, UV textures, animation clips, rendered review and mobile performance still required |
| ART-001 | Visuals | Continue production opponent/card/environment art and complete animation gaps | Pending | Visual lane; assets/scenes ownership | Integrated in-game assets and visual/runtime evidence |
| AUD-001 | Audio | Build a cached original procedural SFX bank for all core card, UI, combat, reward and result cues; keep final recorded/licensed music and ambience work separate | Verified | Audio lane; `scripts/audio_director.gd`, `tests/test_game_flow.gd` | Run #300 game-flow and all suites passed; all twelve cues reuse distinct cached AudioStreamWAV resources; shutdown clears cache; Android/Windows exports and Windows runtime passed. Final recorded audio remains open |
| REL-001 | QA/Security | Release gate: performance, accessibility, save/recovery edge cases, versioned release packaging | Pending | Coordinator after platform gates | Full test matrix, inspected artifacts, release notes and install instructions |

## Per-task report template

For each task, record:
- **Task ID / status**
- **Repository HEAD before and after**
- **Files inspected and changed**
- **Implementation and design decisions**
- **Tests and workflows actually run**
- **Exact workflow/run IDs, commit SHAs, log evidence, artifact IDs/links**
- **Failures, unresolved risks, and next action**
- **Coordinator review result**

## Status vocabulary
- `Pending`: not started.
- `In progress`: implementation or investigation underway.
- `Blocked`: dependency or external limitation prevents progress; explain why.
- `Needs review`: implementation exists but coordinator verification is incomplete.
- `Verified`: acceptance criteria passed and evidence was inspected.
- `Deferred`: deliberately postponed with a documented reason.

Never convert a failed or skipped check into a pass. CI export is not device/runtime gameplay verification. Physical Android testing is separate from emulator testing. Windows headless startup is separate from interactive Windows gameplay.

## Task contract template

For every new task, record:
- **Objective / player value:**
- **Scope / out of scope:**
- **Dependencies:**
- **Affected files / ownership:**
- **Acceptance criteria:**
- **Required tests and platform checks:**
- **Risk / rollback:**
- **Evidence required:**
- **Status / coordinator review:**

## Prioritization policy

P0: data loss, security exposure, crash, broken core gameplay, release-blocking regression.
P1: major feature gaps, platform compatibility, critical UX/accessibility/performance defects.
P2: quality improvements, presentation polish, maintainability, non-blocking enhancements.
P3: optional experiments and low-impact refinements.

Re-score when new evidence changes severity or dependencies. Do not use priority labels to conceal a blocker.

## Build and failure policy

Never mark running/queued builds as passed. On failure, record the first causal error, inspect full relevant logs, identify root cause, fix it, add regression coverage, and rebuild. Infrastructure failures must be distinguished from code failures. Bound retries and document unresolved external blockers.

## Evidence policy

A workstream report is a claim, not evidence. Coordinator review must inspect diffs, test output, workflow logs, artifact metadata and (where required) runtime evidence. Distinguish source/import checks, automated tests, CI exports, emulator runtime, physical-device runtime, Windows headless runtime, and interactive Windows gameplay.


## Active task contract — QA-001

- **Objective / player value:** Ensure audio playback, generated WAV streams, and runtime-created audio buses shut down cleanly without retaining engine resources or producing shutdown warnings.
- **Scope / out of scope:** Trace Run #285 verbose diagnostics; correct audio player stop/stream release ordering and ownership/cleanup of runtime-created buses; add regression assertions. Do not replace the procedural audio library or alter mix behavior.
- **Dependencies:** Current main head and Run #285 logs; Godot 4.4.1 audio lifecycle.
- **Affected files / ownership:** Coordinator owns `scripts/audio_director.gd`, `tests/test_game_flow.gd`, and operational status documents.
- **Acceptance criteria:** All three players stop and release streams before node destruction; only buses created by this director are removed; test verifies cleanup; game-flow verbose shutdown has no AudioStreamWAV, AudioStreamPlaybackWAV, ObjectDB leak, or orphan SFX/Music/Ambience StringName diagnostics.
- **Required tests and platform checks:** Godot import, all existing suites, verbose game-flow; Android ARM64 + emulator APK exports and Windows export; inspect exact workflow logs. Emulator install and physical-device use remain separate gates.
- **Risk / rollback:** Audio shutdown changes could truncate final sound or remove a shared bus. Track bus ownership and preserve current volume/routing behavior; revert only the cleanup change if regression occurs.
- **Evidence required:** Corrected commit SHA, workflow/run ID, full game-flow log tail, artifact metadata and APK integrity if exports pass.
- **Status / coordinator review:** Verified on Run #290 / commit 845371d937dd0000a8ff6ff4878dfc13ba8916b6. Game-flow and all suites passed; shutdown returned success after WeakRefs to active playback objects cleared; audio buses were removed; Android/Windows exports and Windows headless runtime passed. Android emulator installation is tracked separately as AND-001.

## Active task contract — AUD-001

- **Objective / player value:** Replace the most noticeable synthesized placeholder SFX with a cohesive set of original, designed audio samples for card, UI, combat, reward and run-result feedback.
- **Scope / out of scope:** Refactor the twelve existing designed procedural cue profiles (card_draw, select, win, lose, reward, route, boss_intro, victory, defeat, attack, shield and heal) into reusable AudioStreamWAV resources built once and cached; play cached resources through the existing SFX bus; preserve persisted SFX volume/mute settings and procedural fallback. Music and ambience composition remain separate follow-up work.
- **Dependencies:** QA-001 verified; current SFX bus and graceful audio shutdown behavior.
- **Affected files / ownership:** Audio lane owns `scripts/audio_director.gd`, `tests/test_game_flow.gd`, and `IMPLEMENTATION_STATUS.md`.
- **Acceptance criteria:** All twelve cue keys map to distinct non-empty cached AudioStreamWAV resources; repeated cue playback reuses the same stream instance without per-play waveform allocation; missing-cache fallback remains safe; shutdown clears the cache after playback references are released; all existing audio settings and shutdown regressions pass.
- **Required tests and platform checks:** Godot import; all automated suites; game-flow cue/resource checks; verbose shutdown; Android ARM64/x86_64 APK exports and Windows export/runtime.
- **Risk / rollback:** Incorrect sample loudness or duration could obscure card information or clip. Keep samples short, peak-normalized below full scale, and mixed through the existing SFX bus; retain the procedural fallback and revert the asset mapping if any platform import fails.
- **Evidence required:** Asset list and provenance record; game-flow logs; corrected commit; APK/Windows artifact metadata; audio stream duration and peak checks.
- **Status / coordinator review:** In progress. Effects must be described as original procedural synthesis, not recorded instruments or third-party licensed audio; the final designed/recorded sample library remains a separate open requirement.

## Active task contract — AND-001

- **Objective / player value:** Obtain trustworthy Android API 35 emulator install/launch evidence so Android runtime compatibility is distinguished from successful APK export.
- **Scope / out of scope:** Stabilize Android SDK command-line tools and packages with bounded pre-install retries; install the required Linux emulator host libraries (currently missing `libpulse.so.0`) and verify qemu shared-library dependencies before invoking android-emulator-runner; preserve the API 35 Google APIs x86_64 Pixel 6 smoke test and all install/launch/process/screenshot/logcat assertions. Start `org.kage049754.blackjackrequiem/com.godot.game.GodotApp` explicitly with `am start -W`; capture PNG evidence through `adb exec-out screencap -p` to avoid scoped-storage denial; scope fatal-error checks to `adb logcat --pid=$APP_PID`, while preserving full global logcat as diagnostic evidence. Do not weaken or skip runtime checks. Do not change the game APK or package identity for SDK/host-library failures.
- **Dependencies:** QA-001 verified; successful x86_64 APK export from the validate-and-export job.
- **Affected files / ownership:** Android lane owns `.github/workflows/godot-ci.yml` and `scripts/ci/android_emulator_smoke.sh`; the smoke script was changed after Run #306 proved the global-log fatal scan was a false positive.
- **Acceptance criteria:** Android SDK command-line tools are available; emulator and API 35 system image install completes; qemu dependency scan reports no missing shared libraries; android-emulator-runner reuses installed packages; API 35 emulator boots; APK installs; package launches; process survives the observation interval; screenshot and logcat evidence are uploaded; no fatal app/runtime errors are found.
- **Required tests and platform checks:** New GitHub Actions run from the corrective commit; inspect SDK install logs, qemu ldd output, emulator boot, ADB install output, activity launch, process state, screenshot, and logcat. If the emulator SDK package still fails after three attempts, stop and report the external SDK repository/runner failure rather than retry indefinitely.
- **Risk / rollback:** SDK retries and apt host-library setup can increase CI time or hide persistent outages if unbounded. Limit SDK and apt update retries to three attempts with backoff, preserve diagnostics, install only the identified host dependency, and fail if qemu still has unresolved shared libraries. Revert the setup step if it destabilizes the action.
- **Evidence required:** Run ID, exact commit, successful SDK package install output, emulator boot evidence, app install/launch/process checks, screenshot/logcat artifact IDs.
- **Status / coordinator review:** In progress. Run #292 (49625981030), job 152835937320, failed before emulator boot: SDK Manager reported `Premature EOF`. Run #300 (49627862669), job 152842604986, and Run #301 (49627979300), job 152843163931, successfully preinstalled Android Emulator v37.3.10 and API 35 Google APIs x86_64 system image, then failed before emulator boot because qemu could not load `libpulse.so.0`. The APK artifacts downloaded successfully; no app launch occurred. These are runner infrastructure failures, not app crashes. Run #303 (49628807106) added libpulse0 and ldd checks; it then exposed a false positive in the global log scan. Run #306 (49631171566) installed the APK, started the game activity, and recorded a surviving game PID/top-resumed activity, but failed because unrelated Android system processes logged `DeadSystemException` after system_server restart. Commit df7658d scopes fatal checks to the game PID. Run #307 (49659424790), commit df7658d: main tests/exports and Windows runtime passed. Android job 152955635042 installed the APK, launched the game, recorded PID 3767, and showed the Godot activity top-resumed; PID-scoped logcat contained no fatal game error. The job failed only when `screencap -p /sdcard/...` was denied by scoped storage. Run #308 (49661381579) main tests/exports and Windows runtime passed, but Android emulator system services entered severe ANRs; Monkey aborted before a game PID was observed. These results do not establish a game crash. Commit 5a95d6b replaces Monkey with explicit `am start -W` and captures screenshots using `adb exec-out screencap -p`. Run #309 (49710368230): main tests/game-flow and Android/Windows exports passed; Windows headless runtime passed; Android job 153130608101 is in the emulator install/launch/evidence step. Inspect its uploaded screenshot and PID-scoped logs before closing AND-001.

## AUD-001 completion evidence
- **Status:** Verified on Run #300 (49627862669), commit 590bd1cc2db439e72144ad0d4dcbd5b70d841795.
- **Implementation:** All twelve designed procedural effect profiles are built once at AudioDirector startup and cached as AudioStreamWAV resources. Cue playback reuses the cached instance; missing entries have a safe build-and-cache fallback. Graceful shutdown waits for active playback references, frees players, and clears the SFX cache.
- **Verification:** All automated suites and game-flow passed; tests assert twelve distinct non-empty cached streams, playback identity reuse, and cache cleanup. Android ARM64/x86_64 and Windows exports passed. Windows headless runtime passed. Final recorded/licensed SFX, adaptive music, and ambience remain separate open requirements.

## QA-002 completion evidence — Android smoke false-positive correction
- **Status:** Verified on Run #307.
- **Objective:** Ensure Android emulator smoke test distinguishes BLACKJACK REQUIEM crashes from unrelated Android system-service crashes.
- **Evidence / root cause:** Run #306 (49631171566), job 152854348753. The global log scan matched `FATAL EXCEPTION` from `com.android.phone`, `com.android.systemui`, and `com.google.android.bluetooth` after Android `system_server` died/restarted. The game package installed successfully; PID 3751 survived; `activities.txt` shows the game activity as top-resumed. These system errors were not evidence of a game crash.
- **Fix:** `scripts/ci/android_emulator_smoke.sh` now captures full emulator logcat separately and captures `app-logcat.txt` using `adb logcat --pid="$APP_PID"`; fatal-error matching is restricted to the game process log.
- **Verification:** Run #307 (49659424790), job 152955635042, installed the APK, launched the Godot activity, recorded PID 3767, and showed the activity top-resumed. PID-scoped `app-logcat.txt` contained no fatal game error. The job failed only at screenshot capture because `/sdcard` was permission-denied. This verifies the PID-scoped fatal-check correction; the full Android smoke task AND-001 remains open.

## AND-001 live CI checkpoint — Run #307 / #308
- Source HEAD: 83efa590228998f10f864b752e3317347e3c53db (documentation-only update; smoke script unchanged from df7658d).
- Run #307 (49659424790): main tests/exports and Windows runtime passed; Android job 152955635042 completed after installing and launching the game, with PID 3767 alive and Godot activity top-resumed. PID-scoped log was clean; screenshot failed due `/sdcard` permission denial.
- Run #308 (49661381579): main tests/exports and Windows runtime passed; Android job 152962536438 failed after emulator system-service ANRs and Monkey abort; no game PID was confirmed.
- Next: inspect both Android jobs independently. QA-002 is Verified from Run #307's clean PID-scoped log. AND-001 remains In progress until a run yields inspected screenshot + PID-scoped logcat + surviving process/activity evidence; investigate any divergence between runs.


## AND-001 verification checkpoint — Run #307–#309
- Run #307 Android evidence artifact 16936534830: package installed; game PID 3767 survived; `activities.txt` shows `com.godot.game.GodotApp` top-resumed; `app-logcat.txt` contains no fatal app errors. Smoke failure was screenshot storage permission (`/sdcard` denied), not game launch.
- Run #308 Android evidence artifact 16939036256: emulator-wide system-service ANRs and CPU pressure caused Monkey to abort before a game PID was confirmed; classify as emulator infrastructure instability, not a game crash.
- Commit 5a95d6ba9427319edd43bf35f2f1d0187a4bad8a updates `scripts/ci/android_emulator_smoke.sh`: explicit Godot activity start with `am start -W`; screenshots captured to runner-local files with `adb exec-out screencap -p`; failure capture uses the same path.
- Run #309 (49710368230), exact source commit 5a95d6b: all automated suites/game-flow, Android ARM64/x86_64 exports, Windows export and Windows headless runtime passed. Android job 153130608101 remains in `Install, launch, and capture runtime evidence` at this checkpoint.
- Run #309 artifacts: ARM64 APK 16960015216 (internal APK SHA-256 a73b09a570b1e2cf4a18ad67ed62cf1c5a2bfcd4829c875fbb2a6d1cd4520c93); x86_64 emulator APK 16959815537 (internal APK SHA-256 3c704de6963c3c5fe5336a58bc601a2053f68aa9b3bf71ea59ccdb5dbc7b007b); Windows package 16959875541 (ZIP SHA-256 0e7ec3b50e8e9acb9c38e6a1565878e857feaa9760de1cb213d7d675b7aa981f); Windows runtime evidence 16959622428 (ExitCode=0, 2.28 seconds).
- AND-001 remains In progress until Run #309 screenshot, activity, PID-survival and app-logcat evidence are inspected. Physical Android and interactive Windows validation remain open.


## Active task contract — ART-001: Signature opponent mesh upgrade
- **Objective / player value:** Improve the three boss silhouettes with original custom 3D geometry that reads clearly at table scale and remains lightweight for Android.
- **Scope:** Add a reusable closed-polygon extrusion helper; replace Dealer's flat mask and add a shoulder mantle; replace Shark's cone-like dorsal/pectoral/tail fin proxies with custom silhouette meshes; replace Reaper's stretched-sphere scythe blade with a curved crescent mesh. Preserve named nodes, encounter switching, materials, idle motion and attack tweens.
- **Out of scope:** Claiming imported/sculpted final production models, UV texture sets, skeletal rigs, blend shapes, full cinematic scenes, or recorded audio. These remain separate roadmap tasks.
- **Dependencies:** Existing OpponentVisuals script, Godot 4.4.1, current opponent visual and game-flow test harness.
- **Files / ownership:** Visuals lane owns `scripts/opponent_visuals.gd` and `tests/test_opponent_visuals.gd`; coordinator owns this contract and the roadmap/status/technical decision/provenance updates.
- **Acceptance criteria:** All three opponents retain their named combat props; custom meshes triangulate to one non-empty ArrayMesh surface with non-degenerate bounds; opponent visual tests and full game-flow pass; Android and Windows exports succeed; Windows runtime smoke passes; no added external asset or license dependency.
- **Required checks:** Godot import; all automated suites; opponent visual tests; full game-flow; Android ARM64/x86_64 APK structural/signature checks; Windows export/runtime; inspect logs and exact commit artifacts. Android emulator installation and rendered visual review remain separate open gates.
- **Risk / rollback:** Incorrect polygon winding/triangulation can make meshes invisible or malformed. Keep the helper isolated, assert mesh surface/bounds in tests, and revert the custom mesh replacements if import/runtime tests fail.
- **Evidence:** Commit SHA, run ID, opponent test output, full suite/game-flow output, export/runtime artifact IDs and Windows runtime evidence.
- **Status / coordinator review:** In progress. Run #310 (49713162066) imported the custom meshes and passed all suites through opponent system tests, but the dedicated opponent visual test failed because removing the duplicate blade placeholder reduced Reaper child count below 27. Fix adds an armored scythe socket and glowing rune with explicit assertions; hierarchy threshold remains unchanged. Run #309 Android failure remains classified as emulator system_server watchdog failure before package installation.


## Active task contract — AND-002: Alternate Android emulator image/profile
- **Objective / player value:** Determine whether Android install/launch verification succeeds on a stable, materially different emulator image after API 35 system_server watchdog failures prevented package installation.
- **Scope:** Change only the CI emulator lane from API 35 Google APIs x86_64 / Pixel 6 / 4096 MB / 4 cores to API 34 Google APIs x86_64 / Pixel 2 / 2048 MB / 2 cores; preinstall matching API 34 system image and platform. Preserve APK identity, explicit Godot activity launch, PID-scoped fatal checks, screenshot and evidence upload.
- **Out of scope:** Weakening smoke assertions, ignoring missing package services, accepting black screenshots, changing game APK identity or claiming physical-device validation.
- **Dependencies:** Successful x86_64 Android APK export; installed emulator host libraries and SDK tools.
- **Affected files / ownership:** Android lane owns `.github/workflows/godot-ci.yml`; coordinator owns task and status/decision docs.
- **Acceptance criteria:** Emulator API 34 boots with package service available; APK installs; Godot activity starts; process remains alive; screenshot is a valid non-black PNG showing the actual game menu; PID-scoped app log contains no fatal app error; evidence is uploaded.
- **Required checks:** Workflow main job, SDK package install logs, emulator boot, package service, install output, launch output, process/activity evidence, screenshot pixel review, app logcat, APK artifacts. Physical device test remains separate.
- **Risk / rollback:** API 34 may reveal target-SDK compatibility differences or may not resolve host instability. Revert only the emulator image/profile change if it introduces a new failure; retain the original API 35 evidence.
- **Evidence required:** Exact commit/run/job IDs, SDK image installation output, emulator boot and package-service logs, screenshot, process/activity/logcat, APK artifact metadata.
- **Status / coordinator review:** In progress; Run #309 confirms the API 35 emulator system_server watchdog killed Android before the game APK installation. API 34 is a bounded, materially different diagnostic attempt.


## Active task contract — ART-002: Original House sigil card-back
- **Objective / player value:** Give hidden dealer cards a distinctive, legible visual identity that matches the dark-fantasy House theme.
- **Scope:** Replace `assets/art/card_back.svg` with original vector artwork at 512×768; preserve the existing file path and hidden-card rendering behavior; add a game-flow texture-dimension assertion.
- **Out of scope:** Numeric face illustration, alternate card-back selection UI, external fonts/textures, and claims of final art approval before rendered review.
- **Dependencies:** Existing hidden-card TextureRect rendering and SVG import pipeline.
- **Affected files / ownership:** Visuals lane owns `assets/art/card_back.svg` and `tests/test_game_flow.gd`; coordinator owns roadmap/status/provenance.
- **Acceptance criteria:** SVG imports to a 512×768 Texture2D; hidden dealer card still loads it; reveal animation and rank readability regressions pass; all CI suites/game-flow and Android/Windows exports pass.
- **Required checks:** Godot import, all suites, full game-flow, Android/Windows exports, artifact integrity and rendered screenshot review.
- **Risk / rollback:** Unsupported SVG primitives could fail import. Use basic paths, shapes, gradients and patterns; retain the previous SVG in Git history for immediate rollback.
- **Evidence required:** Commit SHA, workflow/run IDs, test output, exported artifacts and rendered card screenshot.
- **Status / coordinator review:** In progress; visual approval remains pending screenshot review.


## Active task contract — ART-003: Dedicated boss scene integration
- **Objective / player value:** Make Dealer, Shark and Reaper explicit, independently loadable Godot scenes so encounter presentation is modular and can grow into fully authored boss staging.
- **Scope:** Create three PackedScenes using the shared OpponentVisuals controller; add an exported initial opponent identity; instantiate Dealer on the main table; swap to Shark/Reaper scenes on encounter changes while preserving transform; test each scene's identity, generated model root and signature mesh; add workflow coverage.
- **Out of scope:** Claiming the scenes contain imported sculpted/rigged production models; high-poly sculpting, UV texture sets, skeletal animation and final cinematic staging remain separate tasks.
- **Dependencies:** ART-001 custom mesh helper and named model details; existing main scene encounter lifecycle.
- **Affected files / ownership:** Visuals lane owns scenes/opponents/*.tscn, scripts/opponent_visuals.gd, scripts/main.gd, tests/test_opponent_scenes.gd, tests/test_game_flow.gd and CI test invocation.
- **Acceptance criteria:** Main scene loads Dealer scene; encounter changes select the correct dedicated PackedScene; transform/scale remains stable; each scene builds its correct opponent model and signature custom mesh; attack animation tests remain green; all game-flow and platform builds pass.
- **Required checks:** Godot import, opponent visual + opponent scene tests, game-flow integration, full suites, Android ARM64/x86_64 + Windows exports, artifact integrity, Windows runtime and Android emulator runtime evidence.
- **Risk / rollback:** Scene swaps may queue-free a model during a running tween or change world transform. Preserve transform before adding the replacement, let the old node free after swap, and keep the existing controller/test suite; revert only scene swapping if combat or transform regressions occur.
- **Evidence required:** Commit SHA, workflow/run IDs, dedicated scene test output, full game-flow output, Android/Windows artifact metadata, Windows runtime evidence and Android screenshot/app logs.
- **Status / coordinator review:** Automated checks pass in Run #334 (49715036362): opponent visual and dedicated scene suites, full game-flow with warning scan, Android ARM64/x86_64 exports and Windows export/runtime. Regression starts Shark attack, boss intro and hit reaction, swaps scenes, and verifies outgoing tweens stop, temporary light is removed, neutral transform is restored and camera FOV returns to baseline. Android API34 emulator install/launch and rendered screenshot review remain in progress; models remain procedural meshes, not final imported rigged assets.


## Active task contract — ART-004: Opponent-specific stage rings and lighting
- **Objective / player value:** Make each boss encounter read as a distinct staged presentation, not just a character model floating over the table.
- **Scope:** Add a separate BossStage root with two emissive TorusMesh rings, a boss-specific local OmniLight3D, and original lightweight accent details: Dealer House/suit sigils, Shark bubbles/wave markers, Reaper grave-shards. Keep stage separate from OpponentModel so idle and attack motion do not distort the stage.
- **Out of scope:** Full 3D arena environments, imported GLB/FBX models, UV texture atlases, skeletal rigs, particle-heavy cinematics or third-party asset packs.
- **Dependencies:** ART-001 custom mesh silhouettes and ART-003 dedicated boss scene lifecycle.
- **Affected files / ownership:** Visuals lane owns scripts/opponent_visuals.gd, tests/test_opponent_visuals.gd, tests/test_opponent_scenes.gd and ASSET_CREDITS.md.
- **Acceptance criteria:** Dealer, Shark and Reaper each build a BossStage with two non-empty TorusMesh rings, one unique accent OmniLight3D color, and a named opponent-specific stage detail; switching opponents removes the previous stage without stale nodes; existing model/attack tests remain green.
- **Required checks:** Godot import, opponent visual tests, opponent scene tests, full game-flow with warning scan, Android ARM64/x86_64 and Windows exports, artifact integrity, Windows runtime and Android emulator evidence.
- **Risk / rollback:** Stage meshes/lights could obscure cards, exceed mobile fill-rate or be destroyed incorrectly on scene swaps. Keep geometry small and static, isolate it under BossStage, assert node cleanup and remove stage additions independently if frame-time or visibility regresses.
- **Evidence required:** Commit SHA, CI run/job IDs, per-opponent stage assertions, runtime screenshot, artifact metadata and platform logs.
- **Status / coordinator review:** Run #344 (49715847516), source 2992177e977ea37a8d371b7a799dbf4f0cdb984f, passed import, all gameplay/system tests, opponent visual/scene tests, full game-flow, Android ARM64/x86_64 exports and Windows export. Artifact integrity and ABI libraries were inspected. Windows runtime and API34 Android emulator jobs are queued; rendered screenshot review remains pending.


## Active task contract — AND-003: Android scene-ready runtime verification
- **Objective / player value:** Ensure the Android APK reaches and renders the actual BLACKJACK REQUIEM main menu, rather than treating a live native process or splash/ANR screenshot as a successful launch.
- **Scope:** Add `BLACKJACK_REQUIEM_SCENE_READY` print marker at the end of main scene `_ready()`; update Android emulator smoke script to wait for the marker, preserve app-scoped fatal checks, inspect top/resumed activity and window dump, reject Splash Screen / Application Not Responding windows, verify PID remains alive, then capture PNG and logs.
- **Out of scope:** Treating system-service ANRs as game crashes; physical-device validation; gameplay automation beyond confirming main menu.
- **Dependencies:** Android API34 emulator boot, x86_64 APK export, current main scene initialization.
- **Affected files / ownership:** Android lane owns scripts/ci/android_emulator_smoke.sh and .github/workflows/godot-ci.yml if dependencies change; gameplay lane owns scripts/main.gd readiness marker.
- **Acceptance criteria:** Install succeeds; launch returns/continues to actual app; scene-ready marker appears in app-scoped logcat within 180 seconds; PID remains alive; top focused window is Godot app, not splash/ANR; no app-scoped fatal/script errors; screenshot visibly shows the BLACKJACK REQUIEM menu; evidence uploaded.
- **Required checks:** Godot import/full suites, Android ARM64/x86_64 exports, emulator install/launch, scene-ready marker, PID/activity/window evidence, screenshot visual inspection, app-scoped logcat, Windows export/runtime regression.
- **Risk / rollback:** Emulator image may continue to ANR due GitHub runner resource pressure. Keep strict acceptance and classify repeated emulator-only failures as infrastructure blockers; do not weaken the scene-ready check.
- **Evidence required:** Commit SHA, run/job IDs, launch output, app logcat with marker, window/activity dump, screenshot, PID before/after and artifact ID.
- **Status / coordinator review:** In progress. Run #313 API34 install succeeded but launch timed out; app never emitted scene-ready marker and screenshot shows Android system ANR dialog. Prior smoke PASS is invalidated. Fix committed: main scene marker 07e716a8364119b264db015021d8282d644af678; smoke script waits for marker, checks resumed window/ANR and captures failure evidence in e166b49c1bb4c4ffecffe7d5cc9c56c78407ce62. Rebuild and inspect actual screenshot.


## Active task contract — ART-005: Original vector suit icons
- **Objective / player value:** Improve the visual identity and consistency of card faces by using original, crisp vector suit marks instead of generic Unicode glyphs for the central pips.
- **Scope:** Create four original transparent 64×64 SVG icons (spade, heart, diamond, club); add a suit-to-resource helper in main.gd; use TextureRect icons for numeric pips, court-card center marks and Ace center mark; keep corner rank/suit labels, pip positions, card dimensions and animations unchanged; add card-art tests and CI invocation.
- **Out of scope:** Redesigning card layout, changing blackjack rules, full portrait illustrations for every rank, alternative back selection, or external font/texture packs.
- **Dependencies:** Existing card renderer, SVG import pipeline, numeric pip layout.
- **Affected files / ownership:** Visuals lane owns assets/art/suit_*.svg, scripts/main.gd, tests/test_card_art.gd, tests/test_game_flow.gd if integration assertions are needed, CI workflow and ASSET_CREDITS.md.
- **Acceptance criteria:** All four suit mappings return correct resource paths; each SVG imports as a non-null 64×64 Texture2D; live card-layout test confirms eight-of-spades uses eight textured pips, King-of-hearts uses its court suit mark, and Ace-of-diamonds uses its center mark; rank labels and existing reveal animation remain unchanged; full test/game-flow and exports pass.
- **Required checks:** Godot import, card-art test, opponent visual/scene suites, full game-flow, Android ARM64/x86_64 and Windows exports, artifact integrity, Windows runtime and Android screenshot review.
- **Risk / rollback:** Missing or unsupported SVG import can make card marks invisible. Keep corner glyph labels as readable fallback, validate imported dimensions, and revert only icon substitutions if card readability regresses.
- **Evidence required:** Commit SHA, card-art test output, full game-flow output, exported artifacts and rendered card screenshot.
- **Status / coordinator review:** In progress. Original suit SVGs, renderer integration and card-art test are committed (assets b714c634..., 325e4cc..., 11fa0638..., 3c2382e...; test 4851973...; renderer daa2c8b...; CI 73621ad...). Verification pending. ART-004 automated tests/exports passed Run #344; Android/Windows runtime checks are pending. AND-003 scene-ready smoke correction is also awaiting CI.


## Active task contract — AND-004: API34 software-renderer/resource retry
- **Objective / player value:** Determine whether a better-provisioned API34 emulator using the current supported software GPU mode can initialize Godot and render the real game menu.
- **Scope:** Change emulator lane from API34 Pixel2 / 2048MB / 2 cores / deprecated swiftshader_indirect to API34 Pixel6 / 4096MB / 4 cores / -gpu software. Keep the same x86_64 APK, package, scene-ready marker, 180-second wait, resumed activity/window checks, ANR rejection, app-scoped fatal checks and screenshot review.
- **Out of scope:** Weakening AND-003 assertions, claiming a pass from PID survival, or replacing physical-device verification.
- **Dependencies:** AND-003 scene-ready smoke script and main-scene marker; API34 Google APIs x86_64 system image; Godot GL Compatibility export.
- **Affected files / ownership:** Android lane owns .github/workflows/godot-ci.yml and run evidence; no game-renderer changes unless the new evidence shows a game-side failure.
- **Acceptance criteria:** Emulator boots; APK installs; launch reaches BLACKJACK_REQUIEM_SCENE_READY within 180 seconds; Godot activity is resumed; no splash/ANR window; app PID survives; screenshot visibly shows menu; app-scoped log contains no fatal/script/ANR errors.
- **Required checks:** SDK/system image install, emulator boot logs, app install/launch, scene marker, activity/window dump, screenshot, app logcat, Android ARM64/x86_64 and Windows export/runtime regression.
- **Risk / rollback:** Larger AVD may take longer to boot; software GPU may reduce performance but is intended for compatibility. Keep boot timeout bounded at 900s. If still unstable, stop repeating API34 and record emulator infrastructure blocker; require physical-device validation.
- **Evidence required:** Commit SHA, workflow/job IDs, emulator version/options, launch status, scene marker log, PID/activity/window evidence, screenshot and app-scoped log.
- **Status / coordinator review:** In progress. ART-005 caused a stale game-flow assertion: it counted Label glyphs after the renderer changed to TextureRect. Root cause fixed in a48973aeb75e71850a3d7a1c2a56ac2166731c66 without changing pip-count expectations; corrected CI pending. AND-004 uses API34 Pixel6/4GB/4 cores/-gpu software. Run #359 Windows runtime passed; Android runtime job 153154866983 was still in progress at last poll. Android runtime is not verified until strict marker and real menu screenshot pass.


## Active task contract — ART-006: imported production opponent models

- **Objective / player value:** Deliver three visually distinct, production-ready 3D opponent assets that move beyond the current primitive procedural assemblies and support future cinematic animation.
- **Scope / out of scope:** Inspect the existing Godot import/export pipeline and available free tooling; create original Dealer, Shark and Reaper model source/assets with clean pivots, consistent scale/orientation, UV/material strategy and animation-ready structure; integrate them into the existing dedicated opponent scenes while preserving gameplay attack hooks and mobile-friendly LOD/mesh budgets. No paid asset packs, unclear-license models, or placeholder geometry represented as finished art.
- **Dependencies:** Existing scripts/opponent_visuals.gd, three opponent scenes, boss staging/attack hooks, Godot 4.4.1 and Android/Windows export workflow.
- **Affected files / ownership:** Visual lane owns assets/models/opponents/, model-generation source and import settings, scenes/opponents/, opponent scene tests and ASSET_CREDITS.md; coordinator owns integration and shared CI workflow.
- **Acceptance criteria:** Each opponent loads from an imported model asset (not solely runtime primitive construction); distinct silhouette/material identity; stable named attachment/pivot nodes for attack props and animation; model dimensions and visible details verified in-engine; Android/Windows exports succeed; no regression to boss stages or attack cues; provenance and license recorded.
- **Required tests and platform checks:** Model import validation, scene instantiation and attachment-node tests, all gameplay suites, Android ARM64/x86_64 and Windows exports, runtime evidence and performance review on Android. CI-only export is not a physical-device visual check.
- **Risk / rollback:** Imported models can increase APK size, memory, draw calls and animation complexity. Keep procedural scene fallback until each model passes import/runtime checks; use original assets and record the exact generator/source.
- **Evidence required:** Model source and imported asset paths, dimensions/mesh/material/rig report, scene screenshots, test logs, commit SHA, Android/Windows export artifacts and visual runtime evidence.
- **Status / coordinator review:** In progress. Existing opponent scenes are wrappers around scripts/opponent_visuals.gd; geometry is generated from Capsules/Spheres/Boxes and a few extruded polygon meshes. It is explicitly a procedural low-poly prototype, not imported production character models. No external models or asset packs are currently bundled.


## Active task contract — AND-005: Android cold-start lifecycle

- **Objective / player value:** Make the Android game launch reliably in its intended 16:9 table orientation and obtain trustworthy emulator runtime evidence.
- **Scope / out of scope:** Align both Android export presets with the landscape 1280×720 game viewport; remove the blocking activity-idle wait from the smoke launcher; preserve the strict scene-ready, app-scoped fatal-log, resumed-activity, ANR and screenshot gates. Do not weaken the readiness checks or treat PID survival as success.
- **Dependencies:** Godot 4.4.1 Android export presets, current Android smoke script and Run #374 app-scoped log.
- **Affected files / ownership:** Android lane owns `export_presets.cfg` and `scripts/ci/android_emulator_smoke.sh`; coordinator owns task/status/decision records and CI review.
- **Acceptance criteria:** Both Android presets request landscape to match the 1280×720 table; launch returns without waiting for full app idle; Godot initializes exactly once; the main-scene-ready marker appears; the Godot activity remains resumed; no app fatal error/ANR; screenshot shows the game menu; ARM64/x86_64 Android and Windows exports plus all tests pass.
- **Required tests and platform checks:** Godot import, all test suites, game-flow, Android ARM64 and x86_64 APK export/verification, Windows export/runtime, API34 emulator install/launch and screenshot inspection. Physical Android testing remains separate.
- **Risk / rollback:** Landscape orientation changes phone presentation. It matches the existing 16:9 table viewport; revert only if in-engine layout inspection demonstrates portrait is the intended product behavior. Retain the procedural UI and do not suppress crash diagnostics.
- **Evidence required:** Corrected commit, CI run/job IDs, app log showing one Godot initialization and scene-ready marker, activity/window dump, screenshot, APK integrity and Windows runtime log.
- **Status / coordinator review:** In progress. Run #374 installed the APK, but `am start -W` timed out; the activity was then relaunched in the same process. Godot logged duplicate Time/utility-function/InputMap/ProjectSettings singletons and terminated with SIGILL before scene readiness. Both Android presets were portrait while the game viewport is 1280×720 landscape. The corrective commit aligns orientation and uses non-blocking activity start; CI must confirm the lifecycle fix before acceptance.
## AND-005 — Run #375 diagnosis and corrective retry
- **Verified evidence:** Run #375 (49731124465), Android job 153198615699, installed the x86_64 APK and started one Godot activity/process (PID 3239). App-scoped log records one Godot native initialization, OnResume, OpenGL ES 3.1 Compatibility renderer, and the BLACKJACK_REQUIEM_SCENE_READY marker (smoke attempt 38). No app-scoped fatal exception, SIGSEGV, SIGABRT, or app ANR was observed in the captured log.
- **Failure:** The smoke script then rejected an active Application Not Responding dialog for com.android.systemui; full logcat shows separate ANRs in Android system components (com.android.systemui, system, com.android.phone, Google Play services and media provider). The game activity had reached scene readiness; this is evidence of emulator/system-image instability under software-rendering load, not proof of a game crash. No successful game screenshot was preserved.
- **Diagnostics defect found:** capture_runtime_failure was registered only on ERR, but acceptance branches call explicit exit 1; those exits bypassed the evidence trap. This caused missing failure-screen and final diagnostic files.
- **Correction commit:** 2c5c2d1771d429b9c4b9a25fe1096f19461b9de9 changes the collector to an EXIT trap, preserves the original non-zero status, and captures logs/window/activity/screenshot for explicit acceptance failures.
- **Environment experiment commit:** fcc75df48429ad350ee4fc7e5c5fb4dd215db100 switches the API 34 emulator from the Google APIs image to the leaner AOSP default;x86_64 image / target: default. All application acceptance gates remain unchanged, including rejecting any active ANR dialog.
- **Verification:** Pending CI run triggered by the corrective commits. Do not mark AND-005 verified until a clean game screenshot, scene-ready marker, resumed activity, surviving PID, no app fatal error, and no active ANR dialog are all inspected.
## QA-002 — CI branch concurrency and Android emulator contention
- **Objective:** Prevent successive pushes from running competing full Godot/Android emulator workflows for the same branch, reducing redundant SDK/emulator load and ensuring the newest branch state receives the primary runtime verification.
- **Scope:** Add a GitHub Actions concurrency group keyed by workflow and ref with cancel-in-progress enabled. Keep all validation assertions and job timeouts unchanged.
- **Out of scope:** Cancelling workflows on other branches or pull requests; weakening Android runtime acceptance; treating cancellation as a pass.
- **Affected files:** .github/workflows/godot-ci.yml.
- **Acceptance:** New workflow runs on the same branch share one concurrency group; newer pushes supersede older queued/in-progress runs; newest main run executes all validation jobs and preserves strict Android runtime gates.
- **Evidence:** Commit 7c222c859c29b9217874c1579ab4fc8f7eb075e8; workflow run #389 (49776290905) is the first run using the concurrency policy. Verify its job outcome. Earlier runs #381–#388 were created before the policy and may continue occupying runners.
- **Risk / rollback:** GitHub concurrency permits one running and one pending run per group; cancel-in-progress can cancel an older validation run. This is intentional for pushes to the same ref; the newest full validation is authoritative.
- **Status:** Implemented; CI verification pending.

## ART-006 — first imported-core integration slice (16 December 2026)
- **Current branch / source HEAD before this documentation update:** `main`, `af7b1eb6f7d4c5e24fefab24dbee362a34104d9a`.
- **Files added:** `assets/models/opponents/dealer.obj`, `dealer.mtl`, `shark.obj`, `shark.mtl`, `reaper.obj`, `reaper.mtl`.
- **Files changed:** `scripts/opponent_visuals.gd` loads the corresponding imported OBJ core; `tests/test_opponent_visuals.gd` validates imported meshes/material surfaces/bounds; `ASSET_CREDITS.md` records original provenance and limitations.
- **Implementation commits:** 1fe19b8036937bb42e62f810652a1526a419ae7c; d228110473f174800f21f0612f4d08b2797e2752; 00f6c4387a274df761504d715af5b692b2c254c5; 35f0615ba1fba630dac22251b2f44113083388a4; 63e370e8e4829d5e7289865f67901f4ae526fc82; f5b9fc92a7ba750727dfab81efe94b88c2acd5ea; 30fa750545852c94af95baa9e4e9705e60f3cab6; 01607550e449d6b3b0631a13c48778855e7c7a80; af7b1eb6f7d4c5e24fefab24dbee362a34104d9a.
- **Source review:** OBJ files contain 784/974/800 vertices and 1,408/1,736/1,424 triangle faces; positive face indices are within each vertex table. This is source-level structural validation only.
- **CI:** Run #400 (49778548148) was queued on the provenance commit when inspected. It must be inspected after completion; earlier Runs #391–#399 were superseded/cancelled as newer commits arrived. No Godot import/test/export/runtime pass is claimed for this ART-006 slice.
- **Remaining:** Validate Godot OBJ import and material groups; inspect imported bounds and actual rendered screenshot; verify Android ARM64/x86_64 and Windows exports/runtime; profile mobile cost; add real attachment/pivot structure, UV texture strategy and rigged animation-ready models. Keep ART-006 In progress.


## ART-006 — Run #403 regression and fix
- **Failing workflow:** Run #403 (49778961676), source commit 45c97ac65446fa136624b9bf9c3b7548101dfbf3.
- **Passed before failure:** Godot project import; all unit/system suites through opponent visual tests; dedicated opponent visual suite confirmed Dealer/Shark/Reaper imported cores load with material surfaces and expected bounds.
- **First causal failure:** `tests/test_game_flow.gd` still asserted the old direct child counts (Dealer >=22, Shark >=30, Reaper >=27). Consolidating the body into an imported OBJ mesh changes hierarchy counts. The game-flow log reported only the Shark and Reaper child-count checks.
- **Fix:** Commit af70e05923c1939b560b53d1d5abfd407bd94c6f replaces raw child-count assumptions with semantic checks for each imported core (mesh surfaces and bounds) plus its named signature props. The dedicated opponent visual suite retains the detailed mouth/fin/gill/crown/scythe/stage/attack checks; no acceptance requirement was removed.
- **Next workflow:** Run #404 from the corrected commit. Inspect game-flow, all exports, Windows runtime and Android emulator evidence. Do not mark ART-006 verified yet.


## AND-005 / AND-007 — system ANR and KVM acceleration experiment
- **Evidence reviewed:** Run #388 (49774688224), Android job 153347671174, artifact 16989066762. APK installed; PID 2561 survived; Godot 4.4.1 emitted `BLACKJACK_REQUIEM_SCENE_READY` at attempt 37. App-scoped log had no fatal app exception. Global log recorded repeated system service ANRs, including `com.android.phone` and media provider. Failure screenshot showed the game menu behind a system ANR dialog and immersive-mode confirmation overlay.
- **Root-cause hypothesis supported by workflow logs:** The workflow unconditionally exported `ANDROID_I_WANT_MY_TCG=yes`; the emulator launched with `-accel off` (software CPU TCG), and diagnostics reported llvmpipe/SwiftShader with ~882 ms average app frame time. The app did reach scene readiness; the remaining gate failure is system-emulator responsiveness, not an app crash.
- **Implementation:** The Android workflow now checks and enables `/dev/kvm` when present, records `emulator -accel-check`, uses the action's automatic hardware-acceleration detection, and only sets the TCG opt-in when KVM is unavailable. GPU remains software-backed; the two-core AVD profile is now explicit. All install/scene-ready/resume/fatal-log/ANR/PID/screenshot assertions remain unchanged.
- **Acceptance for next run:** Verify `runtime-evidence/kvm-availability.txt` and `kvm-accel-check.txt`; confirm actual launch uses KVM when available; app emits scene-ready once; no system/app ANR; Godot remains resumed; PID survives; capture a clean menu screenshot; inspect logs and artifacts. If KVM is unavailable, record TCG fallback and retain the failure as an infrastructure blocker rather than weakening tests.
- **Status:** In progress; next workflow must verify the new KVM/TCG selection.


## AND-005 subtask — dismiss Android immersive-mode tutorial before clean screenshot
- **Objective / player value:** Preserve the strict Android runtime smoke gate while ensuring the saved screenshot is a clean capture of the running game, not the first-boot Android immersive-mode tutorial.
- **Scope:** Detect the visible `ImmersiveModeConfirmation` system window after the app has passed ANR/resumed checks; derive the display center/confirmation-button location from `wm size`; tap only when that exact system window is visibly shown; verify the overlay is gone; recheck resumed activity/no ANR; then capture the game screenshot.
- **Out of scope:** Dismissing any ANR dialog, tapping game controls, weakening the ANR gate, modifying the game to disable fullscreen, or changing the required scene-ready marker.
- **Dependencies:** AND-007 KVM-enabled emulator run; current clean runtime acceptance.
- **Affected files:** `scripts/ci/android_emulator_smoke.sh`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`.
- **Acceptance:** Run #408 KVM evidence remains valid; next run records whether the immersive confirmation was present; if present it is dismissed only via its visible system window; final screenshot contains no tutorial overlay; activity remains resumed, app PID survives, no app/system ANR, and Godot scene-ready marker remains observed.
- **Required verification:** Bash syntax/import tests; full game-flow/export; Windows runtime; Android emulator install/launch and clean screenshot artifact; inspect screenshot and window-state evidence.
- **Risk / rollback:** Low. If detection or tap verification is ambiguous, do not tap; fail the clean-screenshot gate and preserve evidence. Keep strict ANR detection intact.
- **Owner / workstream:** Coordinator / Android + QA.
- **Status:** In progress; contract committed before implementation.


## AND-005 — Run #408 KVM runtime result and screenshot-cleanup correction
- **Verified:** Run #408 / 49780847410, commit `cc5c342a18d940e7315d88e3c2ec8c3690a2c8e3`; all jobs passed. KVM usable (version 12); scene-ready at attempt 4; resumed Godot activity; no ANR; PID 2293 alive; emulator smoke PASS.
- **Artifact:** Android runtime evidence 16993020385. The screenshot displays the live game menu and 3D table but is obscured by the Android `ImmersiveModeConfirmation` tutorial. This is not an ANR; the runtime gate passed, but the screenshot is not clean.
- **Correction under AND-005 subtask:** Detect only a visible `ImmersiveModeConfirmation` window, tap its GOT IT area using the device's reported display size, verify it disappears, recheck no ANR/resumed activity, and capture the final screenshot. Add `bash -n` validation to CI.
- **Do not** dismiss or ignore any ANR dialog; do not weaken scene-ready, resumed, PID, fatal-log, ANR, or screenshot checks.


## AND-005 screenshot-cleanup implementation review
- Source review caught escaped `\${dimensions...}` parameter expansions in the display-size parser. Corrected them before the validation build; this was caught during review, not an observed runtime failure.
- The script now derives width/height from `wm size`, taps only when a visible `ImmersiveModeConfirmation` window is detected, verifies that exact overlay disappears, and repeats the resumed/no-ANR checks before capture.


## AND-005 subtask — rotation-aware immersive tutorial tap coordinates
- **Objective / player value:** Capture an unobscured Android game-menu screenshot after first-boot immersive confirmation without dismissing unrelated system UI.
- **Scope:** Replace raw `wm size` coordinate derivation with dimensions measured from an actual PNG screenshot in the emulator's current rotation; tap the known confirmation-button region proportionally; preserve exact-window detection, post-tap disappearance verification, resumed-activity/no-ANR checks, and failure evidence.
- **Out of scope:** Disabling immersive mode in the game, dismissing ANR dialogs, tapping outside the confirmed tutorial, or relaxing runtime acceptance.
- **Dependencies:** Existing AND-005 smoke script, KVM-enabled emulator, and visible `ImmersiveModeConfirmation` window.
- **Affected files:** `scripts/ci/android_emulator_smoke.sh`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`.
- **Acceptance:** On a rotated 2400x1080 landscape emulator, the measured screenshot dimensions are used (not the unrotated 1080x2400 physical panel dimensions); tap lands on the visible GOT IT control; overlay disappears; activity remains resumed, no ANR is present, app PID survives, and final screenshot is unobscured.
- **Required verification:** Bash syntax; full import/tests/game-flow/exports; Android emulator install/launch, overlay disappearance, clean screenshot artifact inspection; Windows runtime. Physical Android remains separate.
- **Risk / rollback:** Medium. A wrong coordinate can leave the tutorial visible or tap game content. Tap only after exact window detection, use screenshot-derived orientation, preserve pre-tap screenshot and refuse to pass if the overlay remains.
- **Owner / workstream:** Coordinator / Android + QA.
- **Status:** In progress on `and005-immersive-overlay-coordinates`, based on main `91b297edb26448ee1059bc0a803db93d49672705`.


## AND-005 — Run #412 immersive tutorial dismissal failure (16 December 2026)
- **Run / commit:** #412 / 49782537413 / `91b297edb26448ee1059bc0a803db93d49672705`.
- **Main validation:** import, all 13 suites, opponent visual/scene/card-art tests, game-flow, Android ARM64/x86_64 exports and Windows export passed; Windows runtime job passed.
- **Android runtime:** APK installed; KVM available; scene-ready marker observed at attempt 4; Godot activity resumed; no ANR was present. The strict smoke test failed only because the first-boot immersive confirmation remained visible after three taps.
- **First causal defect:** The script used `wm size` and selected the physical panel dimensions 1080x2400, but Android was rotated to a 2400x1080 landscape framebuffer. It tapped (540,912), far outside the visible GOT IT control. Artifact 16992759582 contains the failure screenshot, app/system logs, window state and evidence.
- **Visual evidence:** The screenshot is 2400x1080. The confirmation occupies the upper-center of the screen; GOT IT is near the center at roughly 50% width and 38% height. Window dump confirms `ImmersiveModeConfirmation` is visible.
- **Correction on branch `and005-immersive-overlay-coordinates`:** Capture a pre-dismiss screenshot, parse its actual PNG width/height with `file`, and derive the tap coordinate from the current rotated framebuffer. Preserve exact window detection and all post-tap no-ANR/resumed/PID checks. Record screenshot dimensions and tap coordinates.
- **Do not claim AND-005 complete until a new run dismisses the overlay, captures a clean menu screenshot, and the screenshot itself is inspected.**


## AND-005 rotation-aware immersive overlay correction — implementation report
- **Branch:** `and005-immersive-overlay-coordinates`.
- **Change:** Save pre-dismiss screenshot; parse actual PNG framebuffer dimensions; derive and record tap coordinates in the current orientation; retain strict visible-window and post-tap checks.
- **Root cause:** `wm size` physical dimensions did not reflect the 90-degree landscape rotation, producing an incorrect tap.
- **Status:** In progress. Run #412 failed the overlay dismissal; branch correction requires Bash syntax, full CI, Android runtime and screenshot review.


## AND-005 follow-up — accessibility-bounds tap for immersive confirmation
- **Objective / player value:** Reliably dismiss the visible first-boot tutorial using the actual clickable control bounds, rather than a guessed percentage coordinate.
- **Scope:** After exact `ImmersiveModeConfirmation` detection, capture screenshot and dimensions, dump the Android UIAutomator hierarchy, locate the visible `GOT IT` text node and its nearest clickable ancestor, derive the center of that node's bounds, tap that point, and preserve XML/screenshot/coordinate evidence. Fail closed if the text/bounds cannot be found; never tap a guessed location.
- **Out of scope:** Dismissing ANR dialogs, tapping other system UI, disabling immersive mode, or weakening runtime checks.
- **Dependencies:** AND-005 overlay detection and screenshot evidence; Android emulator exposes UIAutomator.
- **Affected files:** `scripts/ci/android_emulator_smoke.sh`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`.
- **Acceptance:** UIAutomator resolves the clickable bounds for the visible GOT IT control; tap is inside those bounds; the confirmation window disappears; activity remains resumed, no ANR is present, app PID survives and clean screenshot is captured. Missing accessibility node produces diagnostic failure, not a guessed tap.
- **Required verification:** Bash syntax, Android runtime and artifact inspection, full regression/export and Windows runtime.
- **Risk / rollback:** Medium. A hierarchy dump may omit system overlay nodes; fail closed and preserve the dump rather than tap arbitrary coordinates.
- **Owner / workstream:** Coordinator / Android + QA.
- **Status:** In progress on `and005-immersive-overlay-coordinates`; screenshot-ratio tap (1200,410) did not dismiss the overlay in Run #420 / job 153385487321.


## AND-005 — Run #420 screenshot-coordinate attempt and next correction (16 December 2026)
- **Run / commit:** #420 / 49786025449 / initial rotation-aware commit `ad211b7c4ff8fdb20e151790e4f9cbc59c260b36`.
- **Main job:** Bash syntax, Godot import, all 13 suites, dedicated opponent visual/scene/card-art tests, game-flow, Android ARM64/x86_64 exports and Windows export passed. Windows runtime passed.
- **Android runtime:** APK installed; scene-ready and resumed activity observed; no ANR. Pre-dismiss screenshot is 2400x1080. The script calculated and recorded tap (1200,410), matching the visible GOT IT text in the screenshot, but the system overlay remained visible after three attempts.
- **Artifact:** 16995300409. Reviewed `immersive-overlay-before-dismiss.png`, screenshot metadata, dismissal record and window dump; `ImmersiveModeConfirmation` remained shown. This disproves the assumption that screenshot-framebuffer coordinates alone map directly to the ADB input tap space on this emulator.
- **Next correction:** Resolve the exact GOT IT text and clickable ancestor bounds from Android UIAutomator XML, tap the center of the returned accessibility bounds, preserve the XML and screenshot, and fail closed if the node is absent. No guessed coordinate fallback.
- **Status:** In progress. Run #420 is not an Android runtime pass.


## AND-005 accessibility-bounds correction implementation report
- **Change:** Smoke script now captures the current screenshot and framebuffer dimensions, dumps UIAutomator hierarchy, parses the `GOT IT` node and nearest clickable ancestor bounds, validates coordinates against the framebuffer, and records XML/tap evidence. It refuses to guess if the node cannot be resolved.
- **Evidence:** Run #420 artifact 16995300409 showed screenshot-based (1200,410) taps did not dismiss the overlay despite matching the visible label; exact root cause of input-coordinate mismatch remains unconfirmed.
- **Validation:** Parser logic tested against a representative UIAutomator XML fixture, producing the expected bounds center (1190,407). Actual emulator UIAutomator behavior and Android smoke remain pending.


## AND-008 — Normalize safe-area coordinates when Android display rotation differs (16 December 2026)
- **Objective / player value:** Keep the first-launch menu, settings, gameplay controls, and reward panels fully visible and centered on landscape Android screens with cutouts or gesture insets.
- **Observed evidence:** Run #430 (49788988948), commit `b226e52d265cabf57d6a5dde73147ffc11117be0`, passed the strict Android install/scene-ready/resumed/no-ANR/PID smoke checks and dismissed the immersive tutorial using UIAutomator bounds. Its inspected 2400x1080 landscape screenshot shows the menu panel clipped at the left/top instead of centered in the usable display. Android window diagnostics show ROTATION_90, display bounds 2400x1080, app bounds [128,0]-[2274,1080], while the emulator's physical panel is 1080x2400. The current safe-area helper scales screen and safe-rect coordinates without reconciling orientation.
- **Scope:** Make safe-area calculation robust when viewport, physical screen size, and safe rectangle use different orientations; preserve correct inset scaling and clamping. Add regression cases for portrait physical dimensions with a landscape viewport/safe rectangle, plus the existing portrait/landscape/cutout/invalid-input cases. Add concise layout diagnostics to the Android runtime log to confirm the actual viewport, screen, safe rect, and computed insets.
- **Out of scope:** Changing the game's intended landscape orientation, hiding UI elements, shrinking text indiscriminately, disabling safe-area handling, or changing the 3D table camera.
- **Dependencies:** AND-005 overlay-dismissal fix merged as PR #5; Godot 4.4.1 and current safe-area regression suite.
- **Affected files:** `scripts/safe_area_layout.gd`, `tests/test_safe_area_layout.gd`, `scripts/main.gd`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`.
- **Acceptance:** Safe insets are computed in the same orientation coordinate space as the viewport; the landscape cutout case returns the expected left/right insets without a false bottom inset; portrait tests remain unchanged; menu/settings panels stay inside the safe viewport; Android runtime log records dimensions/insets; clean 2400x1080 screenshot visibly shows the complete centered menu and table.
- **Required verification:** Godot import and all suites; dedicated safe-area tests; full game-flow; Android ARM64/x86_64 exports and signature/ZIP checks; Windows export/runtime; KVM Android emulator install/launch/no-ANR/PID checks; inspect final screenshot and layout diagnostics. Physical Android validation remains separate.
- **Risk / rollback:** Medium. Keep orientation normalization isolated in the pure helper and add regression tests before changing UI positioning. Revert normalization if portrait/landscape cases regress; never remove inset handling.
- **Owner / workstream:** Coordinator / Android + QA.
- **Status:** In progress; contract created before implementation.


## AND-005 — Run #430 UIAutomator overlay dismissal verified (16 December 2026)
- **Run / source:** #430 / 49788988948; PR #5 source commit `b226e52d265cabf57d6a5dde73147ffc11117be0`; merged to main as `e8c0a686f93a4e65dcf9f22c72513ea876d1fe94`.
- **Runtime:** KVM usable; APK installed; `BLACKJACK_REQUIEM_SCENE_READY` observed at attempt 6; Godot activity resumed; no active ANR dialog; app PID 2283 survived screenshot capture.
- **Overlay proof:** Artifact 16995497193 contains the pre-dismiss screenshot, UIAutomator XML, tap record and final screenshot. UIAutomator found the clickable `GOT IT` button at bounds `[1427,464][1658,590]`; the script tapped its center (1542,527), recorded `IMMERSIVE_CONFIRMATION=dismissed`, rechecked activity/no-ANR, and logged `ANDROID EMULATOR SMOKE: PASS`.
- **Screenshot review:** The final screenshot is unobscured by the Android tutorial. It exposes a separate landscape layout defect: the menu panel is clipped toward the left/top instead of centered in the usable 2400x1080 display. This is tracked independently as AND-008; the overlay-dismissal code does not claim to fix responsive layout.
- **PR:** #5 merged by squash as `e8c0a686f93a4e65dcf9f22c72513ea876d1fe94`.
- **Status:** The immersive tutorial dismissal subtask is Verified by runtime and artifact inspection. Physical Android device testing remains open.


## AND-008 implementation report
- **Source files:** `scripts/safe_area_layout.gd`, `tests/test_safe_area_layout.gd`, `scripts/main.gd`.
- **Change:** Normalize portrait physical dimensions to the rotated landscape coordinate space only when the safe rectangle exceeds the original bounds and fits the swapped dimensions. Preserve existing clamp and scale behavior otherwise. Added a regression test for the actual 1080x2400 physical / 2400x1080 safe-rect mismatch and runtime geometry diagnostics.
- **Validation:** Run #437 / 49838909226 / job 153566833463 was in progress at checkpoint. Do not mark complete until test logs and Android screenshot confirm the corrected menu placement.


## AND-009 — Android landscape viewport/menu alignment after safe-area correction (17 December 2026)
- **Objective / player value:** Ensure the first-launch menu, settings overlays, gameplay HUD, route/reward panels, and 3D table use the full usable landscape display and remain centered/visible on Android devices with 20:9 aspect ratios and display cutouts.
- **Observed evidence:** Run #438 (49839251206), source commit `5cdda08aa2fbf5a7ab904aeeda6d93ad2bfc4f1e`, passed all three jobs, including Android install/launch/scene-ready/resumed/no-ANR/PID checks. Artifact 17018244201 was downloaded and inspected. The final 2400x1080 screenshot still shows the menu clipped at the upper-left and the table/UI composition displaced, despite `BLACKJACK_REQUIEM_LAYOUT viewport=(1280,720) physical_screen=(2400,1080) safe_rect=[P:(128,0), S:(2272,1080)] insets=(68.26667,0,0,0)`. The immersive overlay was successfully dismissed. This is a real visual regression; the Android smoke success alone does not satisfy layout acceptance.
- **Scope:** Diagnose the mismatch between Godot logical viewport, Android app bounds/safe rectangle, CanvasLayer transform, and rendered framebuffer; correct the viewport/stretch/aspect or coordinate mapping at its actual source; add runtime diagnostics for the effective viewport/canvas transform and actual menu/settings/game/reward panel rectangles; add deterministic regression coverage for wide landscape and portrait configurations; retain cutout handling and avoid double-applying Android insets.
- **Out of scope:** Changing the intended landscape orientation, reducing text indiscriminately, hiding menu controls, changing gameplay camera/table art, dismissing unrelated system UI, or relaxing Android runtime gates.
- **Dependencies:** AND-008 safe-area normalization and AND-005 immersive overlay dismissal; Godot 4.4.1.
- **Affected files (expected):** `project.godot`, `scripts/main.gd`, `scripts/safe_area_layout.gd`, `tests/test_safe_area_layout.gd`, `tests/test_game_flow.gd`, `scripts/ci/android_emulator_smoke.sh`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md` (only modify files justified by diagnosis).
- **Acceptance:** (1) Full 2400x1080 emulator screenshot shows the entire main menu panel inside the app's usable area and visually centered; (2) the 3D table is centered in the visible game viewport rather than leaving a large unused black region; (3) audio/accessibility panels and gameplay/reward UI remain within bounds; (4) portrait and standard 16:9 regression cases remain correct; (5) safe-area insets are applied exactly once; (6) runtime geometry diagnostics agree with the inspected screenshot; (7) all existing automated suites, game-flow, Android ARM64/x86_64 exports, Windows export/runtime, and strict Android emulator install/launch/no-ANR/PID/screenshot checks pass.
- **Required verification:** Godot import; all test suites; targeted geometry tests; game-flow; Bash syntax; both Android APK export/signature/package/ABI/ZIP checks; Windows export and headless runtime; KVM Android emulator install/launch and screenshot/logcat artifact inspection. Physical Android and interactive Windows desktop testing remain separate and open.
- **Risk / rollback:** Medium. Viewport/stretch changes affect every UI control and 3D camera framing. Add tests before altering shared layout; preserve a reversible isolated configuration change; revert if portrait/16:9 behavior regresses.
- **Owner / workstream:** Coordinator / Android + QA, with UI/layout implementation.
- **Status:** In progress; contract created before implementation. Run #438 is a successful runtime smoke but fails visual layout acceptance.


## AND-009 — Verified by Run #445 (17 December 2026)
- **Status:** Verified for CI/emulator acceptance; physical Android and interactive Windows checks remain open.
- **Final source:** `ae6d5f72315e84e459c208461f6e6680e6cd7e58` on `main`.
- **Run:** #445 / 49843506165 — completed `success`; all three jobs passed: main import/tests/exports (153583184319), Android emulator runtime (153585967255), and Windows executable runtime (153585967383). Runs #442 and #444 were cancelled/superseded. Run #443 failed game-flow after the first viewport-expansion attempt; the causal issue was that centered panel Control nodes retained incompatible anchors/offsets. The correction uses an explicit centered-anchor layout helper and adds audio/accessibility panel geometry assertions. No test was weakened.
- **Automated verification:** Godot 4.4.1 import passed; all 13 automated test suites passed, including safe-area and accessibility tests; game-flow passed; Android smoke Bash syntax passed.
- **Android APKs:** ARM64 debug APK artifact 17021881261 and x86_64 emulator APK artifact 17020748505. Both were downloaded and inspected: ZIP integrity passed; workflow apksigner verification passed (v1/v2/v3); package ID `org.kage049754.blackjackrequiem`; required `lib/arm64-v8a` and `lib/x86_64` native libraries are present respectively. Downloaded APK SHA-256: ARM64 `a957af913e609408e15b5aec0207527e66d381777f8767035a13e060eed25ee3`; x86_64 `ab00c09f3dbc216404d06ae1695e00a94794d2215cb8d2715abd8b3e3e3f1ef5`.
- **Android runtime:** Artifact 17022985007 downloaded and inspected. x86_64 APK installed successfully; Godot scene-ready marker observed; Godot activity resumed; immersive confirmation dismissed via UIAutomator; no active ANR dialog; PID 2238 alive before and after screenshot. Screenshot is 2400x1080. Runtime diagnostics: logical viewport 1600x720, physical screen 2400x1080, safe rect origin (128,0), size (2272,1080), normalized insets (85.33334,0,0,0); menu global rect (542.6666,60,600,600); audio/accessibility panels (582.6667,80,520,560); gameplay rect (113.3333,18,1458.667,684); upgrade/route/summary rects (532.6666,140,620,440). The menu is centered within the safe usable rectangle, and the table composition is visible and centered behind the menu. No app-scoped SCRIPT ERROR/ERROR/FATAL/ANR was found in the inspected app log.
- **Windows:** Windows x64 artifact 17021981055 passed PE32+ x86-64 export checks. Runtime artifact 17022211563 and job log confirm headless executable started, completed the graceful audio shutdown path and exited code 0 in 2.3 seconds. This is not interactive desktop gameplay validation.
- **Safe-area outcome:** AND-008 normalization is validated on the actual rotated landscape emulator. Insets are applied once; screenshot and runtime geometry agree. AND-008 and AND-009 are Verified for automated/emulator scope.
- **Still open:** Physical Android device usability/performance, interactive Windows gameplay, long-session/performance profiling, and visual review on additional aspect ratios/devices. Menu content uses an internal scroll region; verify touch scrolling on a physical device.
- **Next eligible work:** Continue highest-priority missing mandatory presentation requirements in GODHOOD: replace/augment synthesized sound effects, create original integrated background music/ambience, and advance opponent models from static imported meshes toward rigged/animated production assets. Create a bounded contract in AGENT_TASKS before implementation.


## AUD-001 — Replace procedural placeholder SFX with original integrated audio assets (17 December 2026)
- **Objective / player value:** Replace the current runtime-generated synthetic beep/oscillator effects with a cohesive original dark-fantasy sound-effects library. Card, combat, shield, healing, reward, route, boss and result cues should sound designed and distinct, while remaining responsive and lightweight on Android and Windows.
- **Observed baseline:** `scripts/audio_director.gd` currently creates all 12 SFX streams at runtime from sine-wave notes and filtered noise via `_create_designed_effect_stream`; `SFX_EFFECTS` contains card_draw, select, win, lose, reward, route, boss_intro, victory, defeat, attack, shield and heal. The source repository contains a deterministic stdlib Python generator (tools/generate_sfx.py) that produces 12 original WAV assets during CI before Godot import; generated WAVs are build outputs and are not checked into Git. Existing separate SFX/Music/Ambience buses, settings persistence, playback cache and graceful shutdown must be preserved. Music and ambience loops are also procedural and remain separate follow-up work; do not describe them as finished music.
- **Scope:** Author original short WAV assets for all 12 SFX categories; add provenance records identifying them as original procedurally rendered assets authored for this project; load and cache them through AudioDirector with robust missing-resource behavior; preserve cue method names, bus volume/mute settings, settings persistence, cross-platform playback and graceful teardown; add audio regression tests for resource presence/format/duration/cache/dispatch and missing-file fallback. Keep the mix balanced and avoid clipping.
- **Out of scope:** Background music composition, ambience beds, voice acting, third-party sound packs, paid APIs/services, replacing the audio settings UI, or claiming final mastering/device speaker validation.
- **Dependencies:** Run #445 verified layout baseline; existing AudioDirector lifecycle and audio settings. No new paid dependencies.
- **Affected files (expected):** `assets/audio/sfx/*.wav`, `scripts/audio_director.gd`, a dedicated `tests/test_audio_director.gd`, CI workflow test registration, `ASSET_CREDITS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and this task board.
- **Acceptance:** (1) Each of the 12 cue methods plays a distinct original WAV resource in the intended SFX bus; (2) no oscillator-generated fallback is presented as the primary designed effect; missing resources fail gracefully and are reported; (3) effects are normalized with headroom and have intentional attack/decay/tail, not clipped; (4) cache reuses loaded streams and does not allocate waveform data on each trigger; (5) volume/mute settings and graceful audio shutdown continue to pass; (6) automated tests validate every cue resource and audio metadata; (7) Godot import, all existing tests, new audio tests, full game-flow, Android ARM64/x86_64 exports, Windows export/runtime and Android emulator runtime pass.
- **Required verification:** Inspect WAV headers/metadata and peak/RMS/duration programmatically; Godot resource import; dedicated audio tests including empty/missing resource handling and shutdown; full CI; inspect job logs and artifacts from the exact successful commit. Physical speaker/mix review on Android and interactive Windows remains separate and open.
- **Risk / rollback:** Medium. Audio resource import and lifecycle changes may break startup/shutdown or increase APK size. Keep cue API stable, load resources centrally, retain a safe silent/missing-resource behavior, and revert individual assets without reverting audio settings/lifecycle.
- **Owner / workstream:** Coordinator / Audio + QA; Android and Windows integration review.
- **Implementation checkpoint (17 December 2026):** tools/generate_sfx.py authors 12 deterministic original mono PCM WAVs (22,050 Hz, 16-bit) with normalized peaks; scripts/audio_director.gd now loads/caches WAV resources, reports missing/invalid files once and preserves silent graceful behavior. tests/test_audio_director.gd and workflow registration were added. The workflow generates and validates all 12 WAVs before Godot import. A shared SAMPLE_RATE constant was restored after source review showed music/ambience synthesis still depends on it. These are implementation changes, not accepted completion evidence.
- **CI recovery:** Run #454 failed at dependency setup because the Ubuntu mirrors returned mismatched package-index sizes. Run #456 repeated that transient mirror-sync issue. Run #457 passed apt update/install and SDK license acceptance, then failed with exit 141 because yes received SIGPIPE while sdkmanager --licenses had already completed. Workflow now retries apt index updates up to three times with cache cleanup and temporarily disables pipefail only around the SDK license pipeline; strict pipefail is restored immediately afterward. Run #458 / 49853713704 on HEAD 83b37557023ff119d05f20e679daaae69e75a76e is the rebuild to inspect.
- **Status:** In progress; generated assets and source/test changes are committed, but import/tests/exports/runtime acceptance have not yet passed on the current implementation.


## AUD-001 — CI, artifact, and emulator verification (17 December 2026)
- **Status:** Verified for automated CI and Android emulator integration. Physical Android speaker/mix review and interactive Windows gameplay remain open.
- **Source commit:** `29957d87be8eabd7a1e2096b56de002f2df2798b` on `main`.
- **Workflow:** Run #467 / 49869396276 — completed success. Main job 153675223113, Android emulator job 153679249415, Windows runtime job 153679249276 all completed success.
- **Tests:** Godot 4.4.1 import passed; blackjack, Trump Card, class, progression, build, save/recovery, encounter, Dungeon route, safe-area, audio director (2 suites), opponent system, opponent visual, opponent scene, and card-art suites passed. Full scene/mode-flow smoke passed with no checked engine/script errors.
- **SFX acceptance evidence:** CI generated all 12 deterministic original mono 22,050 Hz / 16-bit WAV cues before import; the dedicated audio test validated source WAV headers, sample data, normalized peak/RMS, cue duration, distinct waveforms, imported AudioStreamWAV resources, cache dispatch, SFX bus routing and graceful shutdown. Windows runtime log confirms the exported game loaded the generated cue resources.
- **Android artifacts:** ARM64 APK artifact 17033543181; emulator x86_64 APK artifact 17034580056. Both downloaded and passed ZIP integrity inspection; workflow apksigner verified v1/v2/v3; expected `lib/arm64-v8a` and `lib/x86_64` native libraries were present. SHA-256 ARM64 `4cd3cd84192e41733d0de27b8b3a54dc6db45ba3885f3024d2ad0805e5189c57`; x86_64 `a285d1f3d3ca8d78ffcc6df776a81becedc40b1810c531609b543f413c81b7d`.
- **Android runtime:** Evidence artifact 17033506631. Emulator install and launch passed; `BLACKJACK_REQUIEM_SCENE_READY` observed; immersive confirmation dismissed; no ANR detected; process remained alive after screenshot. Screenshot and app log were retained. This validates launch/integration, not speaker quality or physical-device playback.
- **Windows:** Export artifact 17034645051; inspected executable is PE32+ x86-64. Runtime evidence artifact 17034535581 confirms main scene startup and graceful audio shutdown, exit code 0. This is headless validation, not interactive desktop gameplay.
- **Artifact archive digests:** ARM64 artifact `682c9dd281e0f96f333b2df9df021153000854f42dc644391d7dbb66395f3d7d`; x86_64 artifact `0e27568eb7ffa0eaed8542c26c2a23cc32164ece8e588156c5270539df4b0a82`; Windows artifact `ec3ef73bcae589aab3547aac015556937a1dcf4d05b9f8d6a370ccea1002ded8`.
- **Residual work:** Physical Android speaker/mix review; interactive Windows gameplay; final authored/recorded SFX polish is still a separate product-quality improvement. Background music and ambience remain procedural and are not part of AUD-001.
- **Next eligible task:** ART-006 imported production opponent models; inspect the existing contract and latest model source/assets before implementation.


## ART-006 — Run #475 verified pivot checkpoint
- **Main source:** `dd9f2ff9e02bf6431f6b7a14a348ccb8a7b418eb`; Run #475 / 49881461498 succeeded across main, Android emulator, and Windows runtime jobs.
- **Verified:** Godot import; 15 test suites; opponent system/visual/scene suites; full game-flow; Android ARM64 and x86_64 exports, ZIP integrity, package ID and v2/v3 signatures; Android emulator install/launch/scene-ready/activity-resume/no-ANR/PID/screenshot; Windows PE32+ export and headless runtime exit code 0.
- **Artifact IDs:** ARM64 17038726637; x86_64 17039061129; Windows 17036829643; Android runtime 17039038090; Windows runtime 17039580870. Hashes and detailed evidence are in `IMPLEMENTATION_STATUS.md`.
- **Root-cause regression:** Run #470 failed because tests assumed opponent meshes were direct children. The corrected descendant-mesh assertions passed Run #475; no behavior test was weakened.
- **PR #7 / ART-006 UV stage:** Branch `art-006-opponent-uvs`, latest commit `369b869121f6922b247fb1f1f59317ee78023a93`, Run #479 / 49882036012 is still running. Its UV-generation CI step and subsequent import/tests/exports/runtime are not yet verified.
- **Status:** Imported low-poly OBJ cores and named attack pivots are integrated and CI/runtime checked. UV preparation is pending PR validation. Production GLB rigs, texture atlases, animation clips, opponent visual screenshot, physical-device performance, and interactive Windows checks remain open.

| ART-007 | Visuals | Add original suit-specific illustrated face details behind numeric card pips | In progress | PR #8; branch art-007-suit-illustrated-card-faces; assets/art/card_face_*.svg; scripts/main.gd; tests/test_card_art.gd | Four unique suit motifs; exact 2–10 pip counts; court portrait and hidden-back separation; Godot import, card-art/game-flow tests, Android/Windows exports and runtime; screenshot review required |

| AND-010 | Android / QA | Prevent CI emulator portrait-to-landscape activity recreation during Godot startup | In progress | PR #9; branch and-010-landscape-emulator-startup; scripts/ci/android_emulator_smoke.sh | Lock display 0 to ROTATION_90 before app launch; verify lock/readback/display; scene-ready, resumed activity, surviving PID, no native crash/ANR and screenshot; all platform gates pass |


## AND-010 — Android emulator landscape startup stabilization
- Root cause: PR #7 Run #481 / 49885059878, Android runtime artifact 17041436631. Emulator launched portrait; Android relaunched GodotApp during native startup for landscape. A second GodotFragment re-registered Time and utility functions, then libgodot_android.so crashed with SIGILL. Main tests/exports and Windows runtime passed; Android runtime failed. Run #479 had passed with the same UV feature source.
- Contract: Lock display 0 to user rotation 1 before installing/launching; verify lock readback and actual ROTATION_90; capture evidence; retain scene-ready, resumed-activity, PID, ANR and screenshot gates. Do not mutate Settings provider values or suppress crash checks. Physical Android remains open.
- Implementation: PR #9, branch and-010-landscape-emulator-startup, latest head 5b42f75e7dc1f3765c4db5e53fbc67a04efad5ce. Corrected Run #484 / 49887939865 is active; Run #483 / 49887372229 was superseded/cancelled after the rotation-state diagnostic was changed to use the full WindowManager dump.
- Prior evidence: shell syntax passed on both PR #9 commits (Run #483 and #484); full export/runtime validation is pending.

## ART-007 — Suit-specific illustrated numeric card faces
- Contract and implementation are on PR #8, branch art-007-suit-illustrated-card-faces, head 2b47193127e7fb01bfbe9188ee7d9861d498e575. Four original vector parchment watermarks are mapped per suit behind the numeric pip grid. The test suite checks each suit, ranks 2–10, court portrait retention, Ace icon and hidden House back.
- Run #482 / 49886233183 is still in progress at Android build-dependency installation; no import/test/export/runtime pass is claimed yet. Screenshot review of the card variants is still required; current Android smoke screenshot shows the menu, not cards.

## ART-006 — PR #7 UV verification status
- PR #7 / branch art-006-opponent-uvs, synchronized head 4a0a0aced94a17f64e665f490a6c0d23be87f161. Run #479 passed all jobs including Android emulator and Windows runtime. Run #481 passed the main Godot import/15 test suites/game-flow/Android and Windows exports and Windows runtime; Android emulator runtime failed with the orientation lifecycle crash documented above. Do not mark ART-006 complete; await AND-010 and rerun PR #7 on a synchronized head.


## AND-010 — Verified CI emulator startup stabilization (17 December 2026)
- **Status:** Verified for CI emulator startup only; physical Android orientation lifecycle remains open.
- **Implementation:** PR #9 change integrated from 98899ad4a21ff0b1b37a358e0da5fc1950e615ce into main. The smoke harness locks display 0 to user rotation 1 before installing/launching GodotApp, verifies lock 1, and waits for mCurrentRotation=ROTATION_90 before native startup.
- **Workflow:** Run #484 / 49887939865 completed successfully. Main job 153741064166 passed Godot 4.4.1 import, all 15 suites, game-flow, Android ARM64/x86_64 exports and verification, and Windows export. Android emulator job 153747235839 passed install, launch, scene-ready marker, resumed activity, no ANR, surviving PID and screenshot. Windows headless runtime job 153747236070 passed.
- **Runtime artifact:** 17043505957. Inspected orientation lock readback (lock 1), LANDSCAPE_ROTATION_READY_ATTEMPT=1, scene-ready attempt 5, PID 2074 before and after screenshot, app logcat with no fatal/script/ANR errors, and 2400x1080 screenshot. The screenshot confirms the class-selection/menu scene rendered; this is not gameplay or physical-device validation.
- **Next:** Synchronize ART-006 PR #7 with this fix and rerun Android emulator runtime on its latest UV branch. ART-007 PR #8 has successful tests/exports/runtime but still needs rendered card-face review.


## Active task contract — AND-011: Enforce fixed landscape rotation in CI emulator
- **Objective / player value:** Remove the remaining nondeterministic Android emulator startup failure so Android runtime validation is reliable and can verify the game rather than failing before launch.
- **Scope:** Update the CI smoke harness to enable WindowManager fixed-to-user-rotation for display 0, lock user rotation to landscape (ROTATION_90), verify both settings and WindowManager state (`mFixedToUserRotation`, `mUserRotationMode`, `mCurrentRotation`) before app launch, and capture those diagnostics. Preserve all existing app launch, scene-ready, resumed activity, PID, ANR, logcat, and screenshot checks.
- **Out of scope:** No production manifest or physical-device orientation changes; no bypassing Android runtime tests; no accepting a landscape APK screenshot if the display remains portrait.
- **Dependencies:** AND-010 landscape smoke harness; current failure evidence from main Run #499 / job 154112174531 / artifact 17088314381 and ART-006 Run #499962 / job 154113251447 / artifact 17088468701.
- **Affected files / owner:** Android + QA; scripts/ci/android_emulator_smoke.sh, AGENT_TASKS.md, ROADMAP.md, IMPLEMENTATION_STATUS.md, TECHNICAL_DECISIONS.md.
- **Acceptance criteria:** (1) fixed-to-user-rotation readback is enabled; (2) user-rotation readback is lock 1; (3) dumpsys confirms fixed-to-user-rotation true, USER_ROTATION_LOCKED, and ROTATION_90 before app launch; (4) the same state persists through app launch; (5) main and synchronized ART-006/ART-007 workflows pass Android install, scene-ready, resumed activity, no ANR/fatal, surviving PID, and screenshot; (6) all existing tests, exports, and Windows runtime remain passing.
- **Risk / rollback:** Medium. WindowManager fixed-to-user-rotation is a CI-emulator-only setting and may differ across Android API images. Keep it in the smoke harness, record the exact shell state, and revert only the new fixed-rotation command if an API incompatibility is demonstrated; do not remove the existing landscape assertion.
- **Evidence required:** Exact commit/run/job/artifact IDs, lock and fixed-rotation readbacks, WindowManager state dump, Android runtime screenshot/log, and all workflow conclusions.
- **Status / coordinator review:** Verified on main Run #49997479456; fixed rotation remained enabled and ROTATION_90 persisted before and after launch. A separate package-install Activity relaunch was then found on PR #7 and is tracked by AND-012.


## AND-011 — Fixed-to-user landscape rotation regression correction (17 December 2026)
- **Observed failure:** Main Run #499 / job 154112174531 / artifact 17088314381 read back `lock 1`, but its prelaunch WindowManager dump showed `mUserRotationMode=USER_ROTATION_FREE`, `mFixedToUserRotation=false`, and `mCurrentRotation=ROTATION_0`. ART-006 Run #499962 / job 154113251447 / artifact 17088468701 read back `free` and remained at ROTATION_0. Both failures occurred before Godot app launch; tests, exports, and Windows runtime had passed.
- **Root cause:** User-rotation lock alone did not force the display to follow the selected user rotation while fixed-to-user-rotation was disabled. The command readback alone was insufficient proof of actual display state.
- **Implementation:** The smoke harness now enables `cmd window fixed-to-user-rotation -d 0 enabled`, then locks display 0 to user rotation 1. It requires fixed mode enabled, USER_ROTATION_LOCKED, and ROTATION_90 in `dumpsys window` before app launch and confirms the state again immediately after launch.
- **Source evidence:** AOSP WindowManagerShellCommand exposes `fixed-to-user-rotation` and reports enabled/disabled state (https://android.googlesource.com/platform/frameworks/base/+/dbd1a942bf315274570b99932565a3a4e84f0fcb/services/core/java/com/android/server/wm/WindowManagerShellCommand.java, lines 509–569). AOSP DisplayRotation explains how user rotation lock and rotation settings interact (https://android.googlesource.com/platform/frameworks/base/+/f9a77b961ffcae7db4bfc261101cabf82cd22228/services/core/java/com/android/server/wm/DisplayRotation.java). Checked 17 December 2026.
- **Status:** Implemented on main; CI revalidation pending. Do not mark AND-011 complete until the exact updated commit passes Android emulator runtime.


## Active task contract — AND-012: Stabilize Android package-install asset-path lifecycle before launch
- **Objective / player value:** Prevent Godot's Android native runtime from being initialized twice when Android recreates the Activity during first-install package/asset-path updates.
- **Observed evidence:** ART-006 Run #49997620985 / Android job 154117588432 / artifact 17089413857. The emulator was correctly fixed to landscape (`mFixedToUserRotation=true`, `USER_ROTATION_LOCKED`, `ROTATION_90`) before and after launch. Logcat shows `wm_relaunch_resume_activity` for `org.kage049754.blackjackrequiem/com.godot.game.GodotApp` with config mask `80000000` (`CONFIG_ASSETS_PATHS`) immediately during first startup, followed by GodotActivity destroy, a second GodotFragment/native initialization, duplicate singleton registrations, and SIGILL. This is a package asset-path configuration relaunch, not a rotation failure.
- **Scope:** After successful APK installation, wait for package paths/state and allow the bounded PackageManager/asset-path update window to settle before starting Godot. Capture package path/state diagnostics. After launch, inspect full logcat for an Activity relaunch of this package during native startup and fail with evidence if one occurred. Keep the fixed landscape checks and all existing readiness/PID/ANR/screenshot assertions.
- **Out of scope:** No retry-on-crash behavior, no ignored SIGILL, no weakening scene-ready or PID checks, no changes to production Activity/manifest unless a later evidence-based task proves necessary, and no claim of physical-device validation.
- **Dependencies:** AND-011 fixed-to-user landscape verification on main Run #499974 / job 154117237334 / artifact 17090850162.
- **Affected files / owner:** Android + QA; scripts/ci/android_emulator_smoke.sh, AGENT_TASKS.md, ROADMAP.md, IMPLEMENTATION_STATUS.md, TECHNICAL_DECISIONS.md.
- **Acceptance criteria:** (1) Package install path and package metadata are readable before launch; (2) smoke waits a bounded settling interval after installation; (3) no Activity relaunch for the game package occurs during native startup; (4) Godot scene-ready marker, resumed activity, no ANR/fatal, surviving PID, and landscape screenshot all pass; (5) main, ART-006, and ART-007 workflows pass on their latest synchronized commits; (6) all automated suites, exports, and Windows runtime remain passing.
- **Risk / rollback:** Low-to-medium. The wait adds CI startup time only. Keep a strict upper bound and diagnostics; if asset-path relaunch persists, inspect package manager event timing rather than adding retries or suppressing crash detection.
- **Evidence required:** Exact commit/run/job/artifact IDs, package install/settle diagnostics, full logcat relaunch check, Android runtime screenshot and process evidence, and all workflow conclusions.
- **Status / coordinator review:** Implemented in scripts/ci/android_emulator_smoke.sh on main; fresh CI validation pending.


## AND-011 verification outcome — 17 December 2026
- **Status:** Verified on main commit 3298aa95922658ab9825abda7bd0c069d1d19c32, Run #49997479456. All 13 reported test suites, game-flow, Android ARM64/x86_64 exports and signature/package checks, Windows export, Android emulator smoke, and Windows headless runtime passed.
- **Android runtime evidence:** Job 154117237334 / artifact 17090850162. Prelaunch state: `mFixedToUserRotation=true`, `mUserRotationMode=USER_ROTATION_LOCKED`, `mCurrentRotation=ROTATION_90`; same state persisted after launch. Godot scene-ready on attempt 4; PID 2342 survived screenshot capture; no app fatal/ANR; screenshot 2400×1080 inspected and showed the rendered class-selection menu. Windows job 154117237420 passed.
- **Scope limit:** This verifies the CI emulator only. It does not prove physical-device orientation/lifecycle behavior.


## AND-012 — Package-install asset-path lifecycle correction (17 December 2026)
- **Observed failure:** ART-006 Run #49997620985 / job 154117588432 / artifact 17089413857. Landscape was stable before and after launch, but logcat recorded `wm_relaunch_resume_activity` for `org.kage049754.blackjackrequiem/com.godot.game.GodotApp` with config mask `80000000` immediately during first launch. GodotActivity was destroyed and a second GodotFragment initialized in the same process; duplicate singleton registrations then caused SIGILL. This is separate from the fixed-rotation issue.
- **Root cause:** A delayed Android PackageManager asset-path configuration update (`CONFIG_ASSETS_PATHS`) triggered Activity recreation during first launch after a fresh install. Godot's native singleton runtime was not safe to initialize twice in that process.
- **Implementation:** After install, the smoke script records and verifies the package APK path and package metadata, waits a bounded five-second settle interval, verifies the package path is stable, and checks full logcat for an app-specific `wm_relaunch_resume_activity` event after scene readiness. It does not retry a crashed app or suppress the failure.
- **Source evidence:** Android AOSP ActivityInfo identifies CONFIG_ASSETS_PATHS as an internal configuration change (https://android.googlesource.com/platform/frameworks/base/+/c644d2b9685d/core/java/android/content/pm/ActivityInfo.java). Android's activity manifest documentation explains that configuration changes can recreate activities unless handled, while AOSP marks this particular asset-path bit as internal-only (https://developer.android.com/guide/topics/manifest/activity-element). Checked 17 December 2026.
- **Status:** Implemented on main; CI revalidation pending.


## Active task contract — ART-008: Rendered card-art preview evidence
- **Objective / player value:** Produce a deterministic, in-engine visual review of all four suit-specific card faces, numeric pip layouts, Ace/court portraits, and the hidden House back. The current test suite proves resource mapping and node structure but the Android smoke screenshot only shows the menu.
- **Scope:** Add a hidden command-line preview mode to the existing main scene; render a gallery containing A, 2–10, J, Q, K for spade, heart, diamond, and club plus the hidden card back. Add a dedicated Android x86_64 preview export preset with its own command-line extra argument. Extend the CI emulator job to install and launch that preview APK after the normal app smoke test, capture a clean screenshot, and upload it as evidence. Reuse the existing strict install, scene-ready, resumed-activity, PID, ANR, logcat, and screenshot checks.
- **Out of scope:** No user-facing gallery navigation, no change to production card sizes/layout, no alteration of gameplay deck randomness, no weakening of normal Android smoke assertions, and no claim of physical-device readability.
- **Dependencies:** PR #8 suit-specific SVG implementation and card-art regression suite; AND-010 landscape-first emulator startup verified on Run #484.
- **Affected files / owner:** Visual + Android QA; scripts/main.gd, export_presets.cfg, .github/workflows/godot-ci.yml, scripts/ci/android_emulator_smoke.sh, AGENT_TASKS.md, ROADMAP.md, IMPLEMENTATION_STATUS.md, TECHNICAL_DECISIONS.md.
- **Acceptance criteria:** (1) Preview argument activates only the dedicated preview APK and leaves normal launch unchanged; (2) all 52 face variants (13 ranks × 4 suits) and a hidden card back are visible in a single landscape gallery; (3) preview screenshot is captured only after an explicit preview-ready marker; (4) screenshot has no immersive overlay, app ANR/fatal error, or dead process; (5) Godot import, all tests, game-flow, Android ARM64/x86_64 exports, preview APK integrity/signature/package checks, Android emulator main + preview runs, and Windows export/headless runtime pass; (6) coordinator inspects the actual screenshot and records any readability/art defects.
- **Risk / rollback:** Medium. Preview mode and preset could accidentally affect production startup or package. Keep the argument only in a separate preview export preset, retain normal presets unchanged, and run normal smoke before preview installation. Revert the preview-only code/preset/workflow changes if they affect the standard app.
- **Evidence required:** Commit SHA; workflow/run/job IDs; preview APK artifact ID; screenshot and app log artifact; inspected screenshot dimensions/content; all job conclusions; exact residual readability limitations.
- **Status / coordinator review:** Preview mode and export harness implemented on PR #8 branch rebased onto AND-012. The card-art unit-test step stalled in Run #499992, so this revision adds per-rank progress diagnostics and a strict 180-second timeout without changing assertions. Verified on Run #509 / `50020968729`: corrected preview argument, Android normal + preview runtime, all 15 suites, exports and Windows runtime passed. The 2400×1080 gallery screenshot was inspected; PR #8 merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.


## ART-007 / ART-008 — rendered card-art review implementation checkpoint (17 December 2026)
- ART-007's four suit-specific face SVGs and card renderer remain implemented on PR #8. The earlier PR #8 Run #482 succeeded on its older head, but its uploaded runtime screenshot was only the menu and did not visually verify card faces.
- ART-008 adds a hidden --blackjack-card-art-preview mode to the main scene. It displays all 13 ranks (A, 2–10, J, Q, K) for each of the four suits (52 faces) plus a hidden House-back example. Production startup and existing Android presets remain unchanged.
- A dedicated Android x86_64 export preset embeds the preview argument using Godot's documented Android command_line/extra_args setting. The emulator workflow runs normal smoke and preview smoke sequentially inside the same emulator action, with separate evidence folders and distinct readiness markers.
- Preview implementation is on PR #8 branch art-007-suit-illustrated-card-faces (workflow correction commit 963bb060cb8f4b6ab7ad071f8cd2dac77a152541; previous preview code commit 614c51254953db0ebc01fe003be5d8871fca2296). Verified on Run #509 / `50020968729`; actual 2400×1080 gallery screenshot inspected. All 52 variants and the House back are visible with readable pips and suit motifs and no clipping/overlap. PR #8 merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.
- The preview is a CI review harness, not a production gallery or proof of physical-device readability.


## CI-IMPORT-001 — Wait for Godot asset imports before tests (17 December 2026)
- **Objective:** Ensure generated/importable assets are fully imported before any test or export accesses them.
- **Failure evidence:** PR #8 head `22a0444ddb252eb48c48bb02256cf317e610a89d`, Run #504 / 50010466918, main job 154158563425. Godot's import step emitted `WARNING: Scan thread aborted...` after the initial filesystem scan; the following audio director test reported `No loader found` for all 12 generated WAV resources, then 25 assertions failed. All preceding suites passed; downstream jobs were skipped.
- **Root cause:** CI used `godot --headless --path . --editor --quit`. Godot 4.4.1 documents `--quit` as quitting after the first iteration, while `--import` waits for resources to finish importing and then quits. This was a CI lifecycle race, not an audio assertion or WAV generator defect.
- **Implementation:** Commit `56f5453b202693e8cfb0c582a530ffd7eaa7f9d9` changes the import step to `godot --headless --path . --import`. No tests or assertions were changed.
- **Acceptance:** Fresh PR workflow must complete the import step without an aborted scan, load all 12 AudioStreamWAV resources, pass all 15 suites and game-flow, export/sign/verify Android ARM64+x86_64 and preview APKs, export Windows, and pass normal + preview Android emulator runtime and Windows headless runtime. Inspect actual card-art screenshot before ART-007 merge.
- **Status:** Verified on Run #509 / `50020968729`. Blocking Godot import completed without scan abort; no missing WAV loaders; all 15 suites, game-flow, Android exports/runtime and Windows runtime passed. No assertions were weakened.

## Active task contract — CI-PREVIEW-ARGS-001: Forward Android preview argument as a Godot user argument
- **Objective / player value:** Ensure the dedicated card-art preview APK actually enters the 52-card review mode on Android, rather than silently starting the normal menu and timing out while waiting for the preview-ready marker.
- **Scope:** Inspect Godot 4.4.1 Android export argument serialization and the OS command-line API; update only the dedicated preview preset to include the explicit `--` separator before `--blackjack-card-art-preview`. Keep production Android presets and normal startup unchanged. Add a source/CI assertion if it can be kept stable without duplicating the runtime check.
- **Out of scope:** No gameplay, production APK, card renderer, layout, or normal smoke changes. Do not weaken preview readiness checks or replace the runtime marker with a process-only check.
- **Dependencies / files:** ART-008 preview mode and emulator smoke. Inspect `export_presets.cfg`, `scripts/main.gd`, Godot 4.4.1 Android exporter and Android host argument forwarding. Expected change: `export_presets.cfg`; record rationale in `TECHNICAL_DECISIONS.md`; update status docs.
- **Acceptance criteria:** (1) Android preset passes `--` followed by `--blackjack-card-art-preview`; (2) `OS.get_cmdline_user_args()` sees the preview switch; (3) normal Android and emulator presets remain without preview args; (4) fresh preview APK installs and emits `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY`; (5) the 52 faces plus House back screenshot is captured and visually inspected; (6) all existing strict runtime, test, export, and Windows checks remain green.
- **Evidence / rationale:** Godot 4.4 OS documentation states `get_cmdline_user_args()` returns only arguments after `--`. The Android preset's `command_line/extra_args` are serialized as the provided strings; the Godot 4.4.1 Android host forwards them to native setup without inserting a separator. The current preset supplies only the preview switch, so the runtime check needs an explicit separator.
- **Risk / rollback:** Low. The change is isolated to a dedicated preview preset. Revert the extra separator if the exact Android runtime proves the argument is already forwarded as a user arg; do not switch production startup behavior.
- **Owner / workstream:** Coordinator; Android + QA.
- **Implementation:** Commit `a92be7a564e0bc10d4bf77e9eebc040ba69da050` changes the dedicated preview preset to `-- --blackjack-card-art-preview`. The production Android and emulator presets remain unchanged.
- **Status:** Verified on Run #509 / `50020968729`, head `32c8ecc685799801ed87b4c943fbc034f8d932a6`. The Android preview emitted `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY` on attempt 5; normal startup remained unchanged. Runtime evidence artifact `17099274691` inspected.

## ART-007 / ART-008 / CI-IMPORT-001 / CI-PREVIEW-ARGS-001 — verified integration checkpoint (17 December 2026)
- **Main HEAD:** `0044e241375203ee7ffc60c2e58da40f641416c7` (PR #8 merge). Tested source head `32c8ecc685799801ed87b4c943fbc034f8d932a6` is the merge commit's second parent and has the same source tree.
- **Run #509:** `50020968729`, conclusion success. Main job `154194151441`; Android runtime job `154199931846`; Windows runtime job `154199931916`.
- **Tests/import:** Blocking Godot import completed without scan abort; no missing WAV loader errors. All 15 suites and full game-flow passed, including audio, opponent visual/scene and card-art checks.
- **Exports/artifacts:** Android ARM64 debug `17100167551`; Android x86_64 `17099819029`; card-art preview `17099504792`; Windows x64 `17100378509`. All ZIPs verified against GitHub SHA-256 digests; APK package ID, v1/v2/v3 signatures and ABI libraries checked. Windows runtime evidence `17100461548` passed, exit 0 in 2.18 sec.
- **Android runtime evidence:** Artifact `17099274691`. Normal app reached scene-ready on attempt 3; preview reached `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY` on attempt 5. Normal PID 2372 and preview PID 2596 survived screenshot capture. Both package paths stable after the five-second settle interval. Rotation remained fixed at landscape/ROTATION_90. No app Activity relaunch, fatal exception, SIGILL or ANR patterns. Both screenshots are 2400×1080.
- **Visual review:** The gallery displays 13 ranks for each of four suits (52 faces) plus a front/back House-card example. Pips, suit motifs and court portraits are readable; no card clipping or overlap. This is the suit-specific card-art milestone, not completion of the full unique 52-card illustration roadmap.
- **Merged change:** PR #8 `ART-007: Add suit-specific illustrated numeric card faces` merged as `0044e241375203ee7ffc60c2e58da40f641416c7`.
- **Next eligible task:** Production-quality 3D opponent models/rigging/animation for Dealer, Shark and Reaper. Existing OBJ UV assets and procedural motion are not the final production rigged models. Keep physical Android and interactive Windows checks open.

## Active task contract — ART-009: Dealer articulated animation rig (first production animation slice)
- **Objective / player value:** Replace the Dealer's ad-hoc whole-model motion with a reusable, inspectable animation rig so the first opponent has authored idle, attack, hit-reaction and defeat motion that can be tested and reused in gameplay.
- **Current-state evidence:** `scripts/opponent_visuals.gd` builds three distinct OBJ-backed opponent visuals and currently drives motion through transient Tweens. Dealer uses one imported OBJ core plus procedural details; the current scene has no `AnimationPlayer` or `Skeleton3D`. Existing opponent visual tests verify meshes/materials and scene identity but not named animation clips or rig tracks.
- **Scope:** Dealer only in this task. Add a named articulated Node3D pivot hierarchy around the existing OBJ core and separately movable details; add an `AnimationPlayer` with `idle` (loop), `attack` (anticipation/strike/recovery), `hit` (recoil/settle), and `defeat` (collapse) clips. Route Dealer's existing `play_attack`, `play_hit`, and defeat entry point through the clips while preserving public call signatures. Add a deterministic test that validates clip names, durations, loop mode, valid track paths, and pose changes. Add a dedicated `--dealer-rig-preview` mode, an Android Dealer-rig-preview export preset, and a strict runtime readiness marker so the actual articulated model can be inspected on the emulator.
- **Out of scope:** Replacing the OBJ model with a new paid or externally sourced asset; full weighted skin deformation; Shark/Reaper animation migration; gameplay balancing; new audio/music; full cinematic sequences. Shark and Reaper receive separate follow-up contracts after the Dealer pipeline is verified.
- **Constraints:** Free/local Godot 4.4.1 tools only; preserve existing OBJ UV/materials and gameplay calls; no network runtime dependencies; do not weaken existing tests or change the production startup path.
- **Acceptance criteria:** (1) Dealer scene contains an explicit articulated rig and `AnimationPlayer`; (2) all four clips exist and have valid non-empty tracks; (3) idle loops; attack, hit and defeat clips play deterministically and return/transition safely; (4) no invalid NodePath or animation warnings; (5) new animation tests and all existing suites/game-flow pass; (6) Android normal launch remains unchanged and the dedicated Dealer preview APK reaches `BLACKJACK_REQUIEM_DEALER_RIG_PREVIEW_READY`; (7) the 2400×1080 emulator screenshot is inspected for visible articulated pose, model readability and safe-area fit; (8) Windows headless runtime passes.
- **Verification strategy:** Test the actual Dealer scene and `OpponentVisuals` API; use a dedicated debug preview mode for Android evidence if the normal game flow cannot deterministically expose the Dealer. A process launch or exported APK alone is not runtime proof.
- **Risks / rollback:** Animation tracks can silently target missing nodes; tests must assert every track path resolves. Keep the existing Tween path available until the new clips pass runtime verification, then remove only the Dealer-specific duplicate motion. Revert the Dealer rig changes if they regress the opponent scene or combat timing.
- **Owner / workstream:** Coordinator; Godot gameplay/animation + QA.
- **Status:** Verified and merged as PR #10 / main commit `7266786f634ca51d42a8cf26712364baf7ff0659`. Run #516 (`50028783641`) passed all three jobs: main import/tests/game-flow/exports, Android normal + card-art + Dealer-rig preview runtime, and Windows headless runtime. Dealer preview APK artifact `17103354095`; Android runtime evidence `17104303101`; Windows runtime evidence `17104700274`. Screenshot inspected at 2400×1080: attack pose and landscape fit confirmed; visual quality remains low-poly prototype, not final production art. Physical Android, interactive Windows, and final character model quality remain open.

## Active task contract — ART-010: Shark articulated animation rig
- **Objective:** Extend the verified Dealer animation pipeline to Shark with idle, bite, hit-reaction and defeat motion integrated into the Debt Collector encounter.
- **Current evidence:** Main commit `7266786f634ca51d42a8cf26712364baf7ff0659` contains the Dealer AnimationPlayer rig. Shark remains Tween-driven; its imported OBJ core, lower-jaw pivot, dorsal/pectoral/tail fins and Debt Medallion are assembled in `scripts/opponent_visuals.gd`; scene is `scenes/opponents/shark.tscn`.
- **Scope:** Shark only. Add named body, jaw, dorsal/pectoral-fin and tail pivots; dedicated AnimationPlayer; looping `idle`, `bite` wind-up/strike/recovery, `hit` recoil/settle and `defeat` collapse clips. Preserve `play_attack`, `play_hit`, `play_defeat`; add deterministic clip/track/pose/recovery tests; add dedicated Android preview mode/preset and strict readiness marker.
- **Out of scope:** Final sculpted Shark art, Dealer changes, Reaper migration, balance, audio redesign, cinematics, physical-device validation.
- **Dependencies/files:** ART-009 merged. Inspect and likely edit `scripts/opponent_visuals.gd`, `scripts/main.gd`, `tests/test_opponent_visuals.gd`, `export_presets.cfg`, `.github/workflows/godot-ci.yml`, and status docs. Keep Dealer paths and preview behavior intact.
- **Acceptance:** Shark has explicit articulated pivots and AnimationPlayer; all four clips have valid non-empty tracks; bite visibly animates jaw/body/fins and recovers; hit returns to idle; defeat holds terminal pose; Dealer and all existing tests/game-flow pass; normal Android startup unchanged; Shark preview emits strict marker and 2400×1080 screenshot is inspected; Android APK integrity and Windows headless runtime pass.
- **Risk/rollback:** Medium; shared animation dispatch/export configuration could regress Dealer. Use Shark-specific names and tracks, preserve existing Dealer tests and normal export presets, revert only Shark-specific changes on failure.
- **Evidence:** Commit, workflow/job IDs, test output, APK signature/package/ABI checks, Android install/launch/PID/ANR/logcat/screenshot evidence, inspected screenshot, Windows runtime, and residual prototype/physical-device limitations.
- **Owner:** Coordinator; Visuals + Android + QA.
- **Status:** Verified on Run #525 / `50046749319` before the ART-010-R1 cleanup; final integrated verification is Run #527 / `50048836919` at head `3de52a9a6b8a7169c5c578191187efff040f7298`. All 13 blackjack rules suites, Trump Card (7), class (6), progression (5), build (6), active-run save (8), encounter director (4), Dungeon route (3), safe-area (6), audio (2), opponent system (3), opponent visual, opponent scene, card-art and full game-flow checks passed. Android normal/card-art/Dealer/Shark emulator smokes and Windows headless runtime passed. Shark preview APK artifact `17115170676`; runtime evidence `17115715774`. Screenshot inspected at 2400×1080; articulated Shark bite pose is visible and landscape framing is clear. Physical-device and human gameplay validation remain open.

## Active corrective contract — ART-010-R1: Remove preview camera tree-membership error
- **Objective / player value:** Eliminate a Godot runtime error emitted when the Dealer and Shark preview cameras call `Node3D.look_at()` before being added to the active scene tree. Keep preview framing correct and make the Android smoke gate reject app-side Godot errors.
- **Evidence:** Run #525 / `50046749319`, Android job `154284807061`, runtime artifact `17111099350`. Shark and Dealer preview logs both contain `ERROR: Node not inside tree. Use look_at_from_position() instead.` at `look_at`; both previews otherwise emitted their readiness markers and retained their app PIDs. The warning `Failed to load cached shader, recompiling` is separate and nonfatal.
- **Scope:** Update both preview camera setup blocks in `scripts/main.gd` to use the tree-independent `look_at_from_position()` API before adding the camera. Extend `scripts/ci/android_emulator_smoke.sh` to fail on app-side Godot `ERROR:` or `SCRIPT ERROR:` lines while allowing known shader-cache warnings. Add/adjust a deterministic source or runtime regression check if practical.
- **Out of scope:** No gameplay, model, animation, camera framing, production startup, or normal export behavior changes.
- **Acceptance:** Dealer and Shark previews keep the same framing; no Godot ERROR/SCRIPT ERROR appears in their app logs; Android normal/card-art/Dealer/Shark emulator smoke, all test suites, game-flow, Android APK checks, and Windows runtime pass; screenshots and PID/rotation evidence are inspected.
- **Risk / rollback:** Low. Only preview camera orientation initialization and strict app-log validation change. Revert the two camera API substitutions or smoke assertion independently if an unrelated known app log needs explicit review; do not suppress real errors.
- **Owner / workstream:** Coordinator; Visuals + Android + QA.
- **Implementation:** Commit `3de52a9a6b8a7169c5c578191187efff040f7298` uses `look_at_from_position()` for both preview cameras before tree insertion and expands the Android app-log gate to reject all Godot `ERROR:` lines.
- **Status:** Verified on Run #527 / `50048836919`. All three jobs passed: main `154289760209`, Android emulator `154293185488`, Windows runtime `154293185498`. Four Android app log sets (normal, card-art, Dealer, Shark) contain no Godot `ERROR:` or `SCRIPT ERROR:` entries. The Shark preview marker was observed; PID `2976` survived screenshot capture; landscape fixed rotation was `ROTATION_90`; Android runtime evidence artifact is `17115715774`. The 2400×1080 Shark screenshot was inspected. APK artifact `17115170676` ZIP and internal APK integrity passed; CI verified v1/v2/v3 signatures, package `org.kage049754.blackjackrequiem`, and x86_64 native libraries. The smoke gate now prevents recurrence.

## Active task contract — ART-011: Reaper articulated animation rig
- **Objective / player value:** Extend the verified Dealer/Shark AnimationPlayer pipeline to the Reaper, making the Dungeon Run's final boss visibly animate during idle, scythe attack, hit reaction and defeat. Replace Reaper's current attack-only Tween with reusable named clips and integrate hit/defeat reactions.
- **Current-state evidence:** Main merge commit `464503960dc59c5d69aad3fce0f8c86546cb156d` contains verified Dealer and Shark rigs. `scripts/opponent_visuals.gd` builds Reaper from `assets/models/opponents/reaper.obj` (OBJ groups include CloakCore, Hood, SkullFace, EyeLeft, CrownCenter, ChestSigil, ScytheShaft and BladeSocket) plus procedural crown, shoulder, chest and scythe details. The OBJ is currently loaded as one MeshInstance3D core; do not claim independent skin deformation. Reaper has an existing `ReaperScythePivot`, but no AnimationPlayer; `play_attack()` uses a Tween, and `play_idle()`, `play_hit()` and `play_defeat()` do not currently route to Reaper-specific clips.
- **Scope:** Reaper only. Add a named body/torso pivot around the imported core and details, a head/crown detail pivot, and an articulated scythe-arm/scythe pivot hierarchy that preserves authored transforms. Add a dedicated `ReaperAnimationPlayer` with looping `idle` and non-looping `attack`, `hit`, and `defeat` clips. Route existing `play_attack`, `play_idle`, `play_hit`, `play_defeat` through those clips while preserving public call signatures and the Dealer/Shark behavior. Add deterministic tests for clip existence, duration, loop mode, valid track targets, attack swing/body lunge, hit recoil/recovery and terminal defeat pose. Add a dedicated `--reaper-rig-preview` mode, Android preview export preset and strict `BLACKJACK_REQUIEM_REAPER_RIG_PREVIEW_READY` marker; reuse the corrected preview camera helper and strict Android app-log gate.
- **Out of scope:** New paid/external assets, final sculpted model, full weighted skeletal deformation, gameplay balance changes, new audio/music, full cinematic sequence, physical-device validation.
- **Dependencies / files:** ART-009 Dealer rig and ART-010 Shark rig + ART-010-R1 camera correction merged to main. Expected files: `scripts/opponent_visuals.gd`, `scripts/main.gd`, `tests/test_opponent_visuals.gd`, `export_presets.cfg`, `.github/workflows/godot-ci.yml`, `scripts/ci/android_emulator_smoke.sh`, `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`. Preserve all existing preview modes and normal startup.
- **Acceptance criteria:** (1) Reaper scene exposes the named pivots and `ReaperAnimationPlayer`; (2) all four clips have nonempty tracks, valid NodePaths and correct loop modes; (3) idle visibly moves body/head/scythe details; (4) attack has anticipation, readable scythe strike and recovery; (5) hit returns safely to idle; (6) defeat holds a terminal collapsed pose; (7) existing Dealer/Shark animation and gameplay tests pass; (8) Android normal launch unchanged and Reaper preview emits the strict marker; (9) actual 2400×1080 Reaper screenshot is inspected for visible attack pose, framing and safe-area fit; (10) APK package/signature/ABI/ZIP checks, Android emulator normal/card-art/Dealer/Shark/Reaper smokes, full test/game-flow, and Windows headless runtime pass; (11) no app-side Godot ERROR/SCRIPT ERROR or animation NodePath warnings.
- **Risk / rollback:** Medium-high; animation dispatch is shared by three opponents and Reaper is the Dungeon finale. Use Reaper-specific names/tracks and keep Dealer/Shark paths unchanged. Revert only Reaper rig/preview changes if existing opponent tests, encounter flow or Android previews regress.
- **Owner / workstream:** Coordinator; Visuals + Gameplay + Android + QA.
- **Implementation:** Commit `24dc5367b985fb0c418f3140236afc35558e2b39` adds the Reaper body/head/scythe-arm pivots, AnimationPlayer clips, dispatch integration, deterministic tests, preview mode, Android preset and five-mode CI smoke. Commit `41c036dc5c93b5ec34ad81a1cdafaa306d2ad7c8` removes a redundant post-defeat test attack.
- **PR:** #12, draft, targeting `main`; current source HEAD `41c036dc5c93b5ec34ad81a1cdafaa306d2ad7c8`.
- **CI:** Run #531 / `50054052018` is in progress; inspect all jobs/logs and the Reaper emulator evidence before acceptance. Run #530 / `50053218283` post-merge main validation is also pending/queued.
- **Status:** In progress; implementation committed, automated/runtime verification pending.

### ART-011 verification update — Run #545 failure and correction (17 December 2026)
- **Run #545:** `50056575766`, source HEAD `5aa141b44ec42031c93835eac51c7aba67a6346f`. Main validation/export job `154316389865` passed; Windows runtime job `154318893218` passed; Android emulator job `154318893133` failed during the Reaper preview smoke.
- **Inspected Android evidence:** Normal, card-art, Dealer, and Shark smoke markers all passed. Reaper APK installed and launched; PID `3107` remained alive and scene-ready marker was observed, but app logcat recorded `ERROR: Reaper rig preview did not reach the authored scythe attack pose.` The 2400×1080 failure screenshot shows the Reaper scene loaded but the preview did not certify its attack pose. Emulator also emitted ColorBuffer/texture errors around this time; the explicit app-side pose assertion is the first actionable project failure.
- **Root cause:** Preview sampled the attack after a wall-clock delay of 0.28s. That made the pose check dependent on emulator frame scheduling. The automated test already demonstrated that the authored attack keys can be evaluated deterministically; the preview must seek the actual authored strike key before asserting/capturing.
- **Correction commit:** `8283628833dcb8c08f2ee973350ec4e706704d25` changes preview capture to assert the attack clip, seek to 0.34s with update, wait one frame, and log measured body/scythe transforms before validating. The regression test now seeks directly to anticipation (0.08s) and strike (0.34s), preserving meaningful pose assertions.
- **Status:** In progress. Rebuild and rerun all gates from corrected HEAD. Do not mark ART-011 verified until the Reaper preview marker, attack-pose marker, screenshot, clean app log, all other Android previews, tests/exports and Windows runtime pass.


## Active corrective contract — ART-011-R1: Articulate the imported Reaper scythe shaft (17 December 2026)
- **Objective / player value:** Make the complete Reaper scythe (imported shaft/socket plus procedural blade, tip and rune) move as one connected weapon during idle and attack, avoiding a visibly detached/floating blade.
- **Evidence:** Run #547 / `50059688275` passed all CI jobs and all five Android emulator smoke checks. Reaper log confirms `REAPER_RIG_PREVIEW_POSE body_z=0.420 scythe_z=-62.00`, attack marker and ready marker. However, coordinator inspection of the actual 2400×1080 screenshot (artifact `17120986995`, `reaper-rig-preview/blackjack-requiem.png`) shows the blade separated from the shaft. The source OBJ contains distinct named groups `ScytheShaft` and `BladeSocket`, but the current implementation leaves the entire imported OBJ core under the body pivot while only the procedural blade parts are under `ReaperScythePivot`.
- **Scope:** Split the imported Reaper OBJ into per-surface MeshInstance3D nodes using the imported mesh's surface names/arrays/materials. Keep normal body groups under a `ReaperImportedCore` Node3D container beneath `ReaperBodyPivot`; parent imported `ScytheShaft` and `BladeSocket` surfaces under `ReaperScythePivot` with the procedural blade/tip/socket/rune. Add regression assertions for these parent relationships and preserve OBJ geometry, UVs, normals and materials.
- **Out of scope:** Dealer/Shark rigs, final sculpted art, weighted skinning, new assets, gameplay balance, audio and full cinematics.
- **Files:** `scripts/opponent_visuals.gd`, `tests/test_opponent_visuals.gd`, and task/status documentation.
- **Acceptance:** (1) Imported Reaper surface names are preserved; (2) `ScytheShaft` and `BladeSocket` are descendants of the animated scythe pivot; (3) other imported groups remain under the body pivot; (4) idle/attack/hit/defeat pose tests pass; (5) Android Reaper preview screenshot shows the blade physically connected to the moving shaft; (6) all five Android smoke checks, all automated suites, APK integrity, and Windows runtime pass with no Godot errors.
- **Risk / rollback:** Medium; surface splitting may affect OBJ material/UV rendering. Preserve the source surface arrays, material resources, primitive type and names. If a surface cannot be split safely, keep original core intact and implement a different mesh-authoring fix rather than hiding the defect.
- **Owner:** Coordinator; Visuals + QA.
- **Technical reference:** Godot 4.4 ArrayMesh API documents `add_surface_from_arrays`, `surface_set_material`, and `surface_set_name`: https://docs.godotengine.org/en/4.4/classes/class_arraymesh.html (checked 17 December 2026).
- **Status:** Verified on Run #555 / `50104156646`, head `b666e349a953a009f0cd01e67c9723cdc80ecaad`. The corrected body/shaft/socket OBJ assets retain the original face counts and coordinate bounds; opponent visual and full game-flow tests pass. Android normal/card-art/Dealer/Shark/Reaper smokes pass; Reaper attack marker and ready marker are present; screenshot inspected at 2400×1080 with the shaft and blade visibly connected; app log has no Godot ERROR/SCRIPT ERROR/NodePath warnings; PID 3047 survived screenshot capture; landscape rotation remained `ROTATION_90`. Android APK signatures v1/v2/v3, package ID `org.kage049754.blackjackrequiem`, x86_64 native libraries and ZIP integrity pass. Windows PE32+ x86-64 archive integrity and headless runtime smoke pass (exit 0). Physical Android, interactive Windows gameplay and human usability validation remain open; Reaper remains low-poly prototype art, not final sculpted production art.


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


## Active task contract — AUD-002: Original arranged adaptive soundtrack (18 December 2026)
- **Objective / player value:** Replace the current runtime-generated single-layer chord loops with six authored-in-code, deterministic original music arrangements for menu, Survival, Dungeon, boss, victory and defeat. Give each state a distinct dark-fantasy musical identity while preserving offline playback, seamless looping, state transitions, separate Music bus routing, persisted volume/mute settings and graceful shutdown.
- **Current-state evidence:** `scripts/audio_director.gd` currently synthesizes an eight-second mono chord loop at runtime in `_build_music_loop()`; it selects root-note arrays by state but uses one sustained harmonic texture. The music bus and fade transition system already exist. GODHOOD requires original/appropriately licensed adaptive music and clearly distinguishes this interim procedural baseline from final compositions.
- **Scope:** Add a deterministic standard-library Python generator for six original loop assets, with layered harmonic pad, melodic/plucked motif, low pulse and restrained percussion; create musical variations per game state while keeping a consistent shared motif; import/cache the generated WAVs in AudioDirector; crossfade state changes without abrupt silence or duplicate playback; preserve music enable/volume behavior and shutdown ownership. Add source-level/WAV validation and live state-dispatch/fade regression tests. Extend CI to generate music before Godot import and verify all six assets exist and are valid.
- **Out of scope:** Third-party samples, paid services, external audio APIs, licensed music packs, voice acting, final human mastering, additional ambience redesign, changing SFX, and claiming physical-speaker mix validation.
- **Dependencies / files:** Existing AudioDirector and Music bus; Godot 4.4.1; Python standard library. Expected files: `tools/generate_music.py`, `scripts/audio_director.gd`, `tests/test_audio_director.gd`, `.github/workflows/godot-ci.yml`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and this task board.
- **Acceptance criteria:** (1) Generator is deterministic and uses only Python standard library; (2) six state-specific original WAV loops are generated with valid RIFF/WAVE PCM headers, supported sample rate/bit depth, non-empty samples, loop-safe start/end and bounded peak/RMS; (3) each state arrangement is audibly/data-wise distinct while retaining a recognizable shared motif; (4) AudioDirector loads the correct cached resource for every supported state and rejects unknown states safely; (5) transitions crossfade and do not leave stale streams or restart unexpectedly; (6) mute/volume persistence, ambience/SFX behavior and graceful shutdown regressions pass; (7) all automated suites, game-flow, Android exports/emulator smokes, Windows export/runtime pass; (8) no Godot ERROR/SCRIPT ERROR/resource import failures; (9) docs accurately retain final mastering and physical speaker review as open.
- **Required evidence:** Python generator compile/run; deterministic hash comparison across two generation passes; WAV metadata/PCM analysis; Godot import and audio tests; complete CI logs; Android normal and five preview smokes; Windows headless runtime; exported APK/Windows artifact integrity. Physical-device speaker/mix review is explicitly not part of CI and must remain open.
- **Risk / rollback:** Medium. Runtime resource paths and state transitions affect every game mode. Keep a safe existing procedural fallback only for a missing resource if it is explicitly logged as a degraded fallback; do not silently mask missing assets. Revert the new generator/cache integration independently if audio playback or shutdown regresses.
- **Owner / workstream:** Coordinator; Audio + QA + Android/Windows.
- **Verified implementation:** Added deterministic original four-bar, 80-BPM loop generator in tools/generate_music.py; six-resource cache and two-player crossfade in scripts/audio_director.gd; RIFF/PCM/peak/RMS/duration/distinctness/loop/state/mute regression checks in tests/test_audio_director.gd; CI generates assets twice and compares SHA-256 manifests. Added explicit audio shutdown to the card-art test and a CI guard that fails on Godot errors or leaked resources.
- **Commits:** contract `a9d950f`; generator `898d1d2`; audio integration `7b25393` + `109c05a`; regression tests `d9ec33c` + `dc76bfd`; CI gate `73e72d3`.
- **Verified branch HEAD:** `a4d068d1b414ad1fbc39e7428e028650c32ce453`.
- **Status:** Verified for the bounded AUD-002 acceptance criteria on Run #568. Product-level background music remains partial: final mastering, advanced adaptive stems, physical speaker mix and interactive Windows audio listening are still open.

### AUD-002 verification record — Run #568
- Run #568 / 50130506130, source HEAD a4d068d1b414ad1fbc39e7428e028650c32ce453, all three jobs succeeded: main validation/export 154576242875, Windows headless runtime 154579528390, Android emulator runtime 154579528608.
- Automated validation: deterministic generator executed twice with matching SHA-256 manifests; six WAVs passed RIFF/PCM/sample-rate/bit-depth/peak/RMS/duration/distinctness checks; AudioDirector cache, full-loop bounds, state routing, two-player crossfade, muted-state recovery and shutdown tests passed. Full blackjack, Trump Card, class, progression, save/recovery, encounter, route, safe-area, accessibility, opponent, card-art and game-flow suites passed.
- Failure recovery: Run #566 (50127807127) exposed the removed ambience SAMPLE_RATE constant and a loop assertion placed before AudioDirector configured the imported stream. Restored the constant and moved the loop assertion to the configured cache. Run #567 (50128549716) exposed an audio resource leak in tests/test_card_art.gd; the test now awaits shutdown_audio() before freeing the main scene, and CI fails on engine errors/resource leaks. Run #568 passed with no resource-leak markers in the main job log.
- Android artifacts: Debug APK 17150768633 (SHA-256 664c6b6aaf6eb3ecef3bfdcd74eb5a9a4035bd239f5f344e0a03c96efc6de4c0); emulator x86_64 APK 17150149665 (SHA-256 a52901d0eab8b7b95190ee8961e0168f16407f38127ff8639094781204283e86); card-art preview 17150763683; Dealer preview 17150908467; Shark preview 17150588934; Reaper preview 17150538983. CI verifies package org.kage049754.blackjackrequiem, ARM64/x86_64 native libraries, v1/v2/v3 signatures and ZIP integrity. Both main APK archives independently downloaded and ZIP-tested.
- Android runtime: Evidence artifact 17150619321 (SHA-256 fae4b77a4ce6df2f477e3a9b086cf41b01d78756b6ce0c991e5bef9b57152264). Normal app plus card-art, Dealer, Shark and Reaper preview APKs all installed/launched; all five expected readiness markers observed; process IDs survived screenshot capture; landscape ROTATION_90 and immersive overlay checks passed; app-scoped logs have no fatal exception, ANR, SCRIPT ERROR or ERROR. Main and Reaper screenshots (2400×1080) inspected. This is emulator evidence only, not physical-device speaker testing.
- Windows artifacts/runtime: x64 package 17150139597 (SHA-256 eea23321b6a32141bfcbb5b5b3841c75d994ae7b116b648462ff925a5ed6a983), ZIP integrity passed and executable identified as PE32+ GUI x86-64. Headless runtime evidence 17151602556 (SHA-256 e23d1c959d65c64a7045ffd038728d194e5291463cf1c2ba37ba5b3571d9c930): main scene readiness, graceful audio shutdown, exit code 0, 2.15 seconds, no runtime error markers. Interactive Windows audio listening remains open.
- Limitations: No physical Android speaker/mix test, no interactive Windows gameplay/audio test, no human mastering review, no performance/thermal measurements. The loops are original procedural compositions generated by project code, not human-recorded tracks or licensed music packs. Ambience redesign and full SFX library remain separate roadmap items.

## Active task contract — ART-012: Card deal entrance choreography (18 December 2026)
- **Objective / player value:** Make newly dealt and hit cards read as physical cards arriving at the table, improving the tactile feel and visual clarity without obscuring rank/suit information or slowing blackjack decisions.
- **Current-state evidence:** `scripts/main.gd::_render_card_visuals()` preserves unchanged card controls and staggers new cards, but the current entrance is only a scale pop/fade; the dealer hole-card reveal is a narrow horizontal scale transition. `tests/test_game_flow.gd` already checks unchanged refresh, newly added card animation, reveal start pose and cancellation on removal.
- **Scope:** Upgrade the new-card entrance with restrained alternating rotation/tilt and a consistent settle-to-neutral animation alongside existing scale/fade; preserve stagger, existing-control identity, hole-card reveal semantics, reduced-motion behavior and tween cancellation. Add deterministic regression checks for entrance pose, tween completion/neutral settle, removal cancellation and reduced-motion suppression. Keep card values readable and avoid animating unchanged cards.
- **Out of scope:** Full 3D card flip, physical deck/card physics, new card illustrations, table redesign, combat cinematics, audio changes, and claiming device/human visual review from CI screenshots alone.
- **Dependencies / files:** Existing `scripts/main.gd` card renderer and reduced-motion settings; `tests/test_game_flow.gd`; `.github/workflows/godot-ci.yml`; task/status/roadmap docs. Godot 4.4.1 Control rotation/scale and Tween APIs.
- **Acceptance criteria:** (1) Newly inserted cards begin with a subtle deterministic alternating tilt and reduced scale/alpha; (2) the entrance settles to unit scale, zero rotation and full opacity; (3) stagger timing remains bounded and does not delay input; (4) unchanged cards retain node identity and active tween without replay; (5) dealer hole-card reveal remains a horizontal flip and ends face-up; (6) removed cards cancel active tweens without leaks; (7) reduced-motion setting bypasses entrance and reveal transitions; (8) all automated suites/game-flow, Android APK export + emulator smoke, Windows export + headless runtime pass with no Godot errors/leaks; (9) documentation labels this as 2D UI choreography, not full 3D card animation.
- **Required evidence:** Inspect implementation diff and tests; run card/game-flow and full CI; inspect job logs, Android runtime evidence/screenshots, APK package/signature/ABI/ZIP checks, Windows package integrity and headless runtime evidence. Physical Android and interactive Windows gameplay remain separate open checks.
- **Risk / rollback:** Low-medium. Card controls are container-managed; do not tween layout positions that HFlowContainer may overwrite. Restrict motion to scale, rotation and opacity. Keep reduced-motion behavior and existing card signatures unchanged. Revert only the animation-property changes if card layout, reveal, or runtime regressions appear.
- **Owner / workstream:** Coordinator; Visuals + Android + QA.
- **Implementation:** Commit `b317b96b5b864c618406a024059ad805db648f84` adds alternating ±6° card tilt and a 0.22-second neutral-rotation settle alongside the existing staggered scale/fade. Commit `417c153a5b987001bb5973a78391551708cc9fb5` adds game-flow assertions for initial tilt, active tween, neutral settle, and reduced-motion immediate rendering. Commit `13d36a3964a614f2888f8f82b06c903cf74262a5` ensures removal cancels the tween while it is still active; `baacac91290a080adef0f48fae77324c93b53199` adds a readability guard comment. Existing identity-preservation and reveal-start checks remain.
- **CI:** Run #571 / `50136393439` was cancelled twice during runner container initialization (job IDs `154597022571` and retry `154597998164`); logs end with `The operation was canceled` before Godot tests begin. This is not a code-test failure. The latest branch HEAD after the checkpoint documentation commits is `adb71d43949b31cb93661be720bd8821c3e3aa1a`; no workflow run is currently associated with the implementation head or later documentation head in the commit-run lookup. Re-trigger a PR workflow on the latest head before acceptance.
- **Status:** Blocked on CI execution; implementation and regression tests committed, but not verified. Do not merge.


## ART-012 execution update — Run #579 failure / Run #580 pending (18 December 2026)
- Run #579 / `50137211592`, main job `154599882596`: project import and every preceding suite passed through card-art. The game-flow script failed to parse because `reduced_motion_card` was declared twice in `tests/test_game_flow.gd` (line 248). Android/Windows exports and runtime checks were skipped. This was a project test-source failure, not runner infrastructure.
- Fix commit: `2151a73a15f538add6bbbbdd0c0fee19aac90ee7` renames the ART-012-specific local to `reduced_motion_entrance_card` and updates only the associated assertions.
- Run #580 / `50139805949` is now queued/in progress; main job `154608941800` was initializing its container at last inspection. No test/build result is available yet.
- **Status remains Blocked / In progress pending CI.** Do not mark ART-012 Verified or merge. Next: inspect Run #580 logs and all dependent Android/Windows jobs/artifacts if they execute; fix any first causal failure and rebuild.
- Exact tested source commit: `2151a73a15f538add6bbbbdd0c0fee19aac90ee7`; PR #15 remains open. Physical Android and interactive Windows gameplay remain open.

## ART-012 Run #580 retry status — 18 December 2026
- Run #580 / `50139805949` was cancelled before Godot tests, during Android SDK setup. Main job `154608941800` ended with `The operation was canceled`; dependent Android/Windows jobs `154609663610` and `154609664665` were cancelled.
- One bounded retry of main job `154608941800` was accepted by GitHub Actions; run currently reports queued and no retry jobs are available yet.
- Keep ART-012 Blocked/In progress. Do not merge or claim verification. Next: inspect retry attempt when available; after another infrastructure cancellation, stop repeated retries and record the external blocker.

## ART-012 bounded CI retry outcome — 18 December 2026
- Run #580 retry job `154609914923` was cancelled at `Initialize containers`; checkout, tests and exports were skipped. Dependent Windows job `154610200268` and Android job `154610200627` were cancelled.
- This follows two pre-test runner cancellations in Run #571 and the initial plus retry cancellations in Run #580. Bounded retry limit reached; do not issue more identical retries.
- Corrected code commit `2151a73a15f538add6bbbbdd0c0fee19aac90ee7` fixes the Run #579 duplicate-local parse failure but still needs a successful CI run. ART-012 remains Blocked/In progress, not Verified.
- Resume action: inspect current GitHub Actions infrastructure and use a materially different supported execution route if available; otherwise wait for runner recovery. Then validate game-flow, Android exports/emulator and Windows runtime before closing ART-012.

## ART-012 Run #583 verification evidence and final regression extension — 18 December 2026
- Run #583 / `50140249307` passed on source HEAD `1a749dbf0186ed12862fbf827d614a43acc59686`: main `154610520013`, Windows headless `154613633463`, Android emulator `154613634340` all succeeded.
- Full main suites and game-flow passed, including ART-012 entrance tilt, active tween, removal cancellation, neutral settle and reduced-motion entrance. Android five-path smoke passed; Windows headless startup/shutdown passed. APK and Windows package archives were independently downloaded and integrity-checked; package/signature/ABI and PE32+ evidence recorded in IMPLEMENTATION_STATUS.
- Review found that the dealer hole-card reveal test asserted only the narrow starting pose. Added regression checks for active reveal tween, full face-up settle, and reduced-motion immediate reveal in commit `24e0e4188900cd93d9d1b7184cdbd1edc5b62999`.
- Run #584 / `50145052111` is queued for that expanded test. **Do not close ART-012 until Run #584 passes and its exact-run jobs are inspected.**
- Physical Android and interactive Windows gameplay remain open release checks regardless of CI result.

## ART-012 final status — VERIFIED on Run #585 (18 December 2026)
- **Tested branch / PR:** `aud-002-original-arranged-music` / PR #15; source PR head `3faf706dec512bb10d3bec43179ed66176fe7cc2`; merge SHA tested by Actions `30d1a4908c7f4c458391f1fe525969180570d0de`.
- **Run #585 / `50145272568`:** main job `154628137819`, Android emulator job `154631588892`, Windows headless job `154631588972` all passed.
- The expanded game-flow assertions passed: deal tilt, active tween, unchanged identity/tween, cancellation, settled pose, reveal tween active, dealer reveal full face-up settle, reduced-motion immediate entrance and reveal.
- Android five-path runtime evidence artifact `17160115096`; Android APK artifacts `17159113209`, `17158953808`, `17157569716`, `17158383961`, `17159078533`, `17157889699`. Windows package `17158408783`, runtime evidence `17158357761`. Integrity/signature/package/ABI checks and emulator screenshot/PID/scene-ready checks recorded in IMPLEMENTATION_STATUS.md.
- **Status: Verified** for ART-012 scope. It is 2D UI scale/tilt/reveal choreography, not 3D card physics. Physical Android gameplay, interactive Windows gameplay, and human visual/motion review remain open release gates.
- **Next eligible task after mandatory Godhood reread:** define ART-013 for production-quality opponent presentation after inspecting current imported models, articulated rigs, materials, lighting, staging, animation and scene tests. Keep physical-device and interactive desktop release validation visible.

## ART-013 — Distinct opponent surface material treatment
- **Status:** In progress — contract created after ART-012 verification.
- **Objective / player value:** Upgrade the three existing original imported opponent meshes from flat MTL colors to a cohesive, distinctive, mobile-conscious PBR surface treatment. Give the Dealer, Shark and Reaper immediately readable material identities without replacing their current meshes or breaking their articulated rigs.
- **Scope:** Add one shared lightweight Godot spatial shader with UV-driven restrained microtexture, configurable base/accent colors, roughness, metallic response and subtle edge emission. Apply per-opponent/per-surface profiles to every imported Dealer, Shark and Reaper core/weapon mesh surface. Preserve original material groups, mesh topology, UVs, rig pivots, procedural props and boss-stage lights. Add deterministic automated coverage for material assignment, palette distinction, UV-backed shader use and safe fallback behavior. Add provenance notes for original procedural shader/material work.
- **Out of scope:** New sculpted/high-poly meshes, skeletal skinning, painted texture atlases, new animation clips, full arena/environment art, damage/attack choreography, final visual art direction sign-off, physical-device profiling and interactive Windows playtesting.
- **Dependencies:** ART-012 verified; existing UV mapping, imported OBJ surface groups, opponent rig pivots, opponent scene and visual test suites.
- **Affected files:** `scripts/opponent_visuals.gd`, new `shaders/opponent_surface.gdshader`, `tests/test_opponent_visuals.gd`, `ASSET_CREDITS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, `AGENT_TASKS.md`. Preview/export workflow files only if needed for evidence capture.
- **Acceptance criteria:**
  1. Dealer imported surfaces receive an obsidian/wine/brass/ember material profile; Shark receives deep-sea/silver/fin/ember/brass; Reaper receives obsidian/violet/bone/ember/steel. Same-named materials may share shader code but not incorrect opponent-specific palette values.
  2. Every imported core and Reaper weapon surface has a valid explicit override material; no imported surface silently retains the generic shared MTL palette.
  3. Shader detail is subtle, UV-based, stable at the existing model scale, and low-cost (single spatial pass, no screen-space effects, no runtime texture generation); metallic/roughness and emissive accents remain readable and do not wash out silhouette details.
  4. Existing geometry, imported surface names, rig hierarchy, attack/idle/hit/defeat animations and stage lighting remain intact.
  5. Automated opponent visual tests assert complete surface coverage, expected per-opponent palette values, shader assignment and UV presence for each imported mesh surface; existing scene/game-flow suites remain green.
  6. Android ARM64/emulator and Windows exports pass; five Android emulator preview/runtime paths and Windows headless startup/shutdown pass; preview screenshots are inspected for obvious clipping, black/missing materials, blown emission and opponent identity.
  7. No script/engine errors, missing shader resources, invalid materials, resource leaks or freed-node animation warnings appear in relevant logs.
  8. Asset provenance documents the shader and profiles as original project-authored procedural work; roadmap labels this as a material pass, not completed production sculpting or final character art.
- **Required evidence:** Full opponent visual and scene tests; all main gameplay suites; exact-run Android/Windows job logs; six APK/package artifact metadata and integrity; five emulator scene-ready/PID/screenshot checks; Windows headless result; screenshot review; artifact IDs and tested SHA in status docs.
- **Risk / rollback:** Medium. Shader compile/import compatibility and mobile fill cost are primary risks. Keep existing OBJ/MTL source intact. Roll back by removing surface overrides and shader preload while retaining the imported models and prior MTL fallback; revert only ART-013 commits if visual or platform regression occurs.
- **Owner/workstreams:** Visuals coordinator; QA, Android and Windows verification lanes.


## ART-013 CI failure and correction checkpoint — 18 December 2026
- Run #593 / `50148444134`, main job `154639349982`, failed at `tests/test_opponent_visuals.gd:301`: GDScript could not infer `surface_format` from `Mesh.surface_get_format()`. Shader/project import and all preceding gameplay/system tests passed; opponent scene/card/game-flow tests and all platform exports were skipped.
- Root cause fixed in `f85d7df16dc974484f6d731da007ee41fee9dcab` by declaring `var surface_format: int`; UV validation remains enabled. No assertions were removed or weakened.
- ART-013 remains **In progress** pending a fresh CI run on the corrected branch HEAD and complete Android/Windows verification.

## ART-013 Run #596 failure and correction — 18 December 2026
- Run #596 / `50149406977`, main job `154642704845`: shader import passed; all suites through opponent-system passed. Opponent visual test failed only on four Reaper expected-palette checks. Dealer and Shark expected palette checks passed; all imported surfaces received shader overrides and passed UV/material coverage.
- Root cause: `ReaperImportedCore` is a Node3D container, not a MeshInstance3D. Palette lookup used the container name and returned the sentinel color. Corrected in `18b79069fae8691800166aa1230153514d8283f9` to read its `ReaperImportedBodyMesh` child. No assertions were removed or weakened.
- Android/Windows exports and runtime jobs were skipped because the visual suite failed. ART-013 remains **In progress** pending a new successful run on the corrected test source.

## ART-013 final status — VERIFIED on Run #601 (18 December 2026)
- **Tested source:** `91c81b419b4c79174cc2e31083f721d34d3eafbb`; PR #15 branch `aud-002-original-arranged-music`.
- **Run #601 / `50151994291`:** main `154651872402`, Android emulator `154655111603`, Windows headless `154655111621` all succeeded.
- All gameplay/system suites, opponent visual/scene tests, card-art tests and game-flow passed. Every imported Dealer/Shark/Reaper core surface and Reaper weapon surface has a ShaderMaterial override using the shared UV spatial shader; tests verify UV format and exact per-opponent palette colors. Reaper bone color/roughness/rim values were tuned after preview screenshot inspection.
- Android artifacts: debug `17160864275`, emulator `17162606516`, card art `17162775532`, Dealer `17163045169`, Shark `17162626559`, Reaper `17162596557`, emulator evidence `17162905933`. Windows package `17163010238`, runtime evidence `17162720637`. Archive/APK integrity, signature, package, ABI, PE32+ and runtime evidence recorded in IMPLEMENTATION_STATUS.md.
- All five Android emulator paths passed scene-ready/PID/screenshot checks; Windows headless executable exited 0 in 1.97s. Android first-use shader-cache recompilation warning is non-fatal; no fatal app/script/ANR/SIGILL marker was found.
- **Status: Verified** for ART-013's defined procedural material pass only. Production sculpting, authored texture atlases, skeletons, staged boss scenes, cinematic animation, physical Android, interactive Windows and human visual/performance review remain open.
- **Next eligible task after mandatory reread:** continue P1 production opponent presentation. Inspect current procedural signature parts and define ART-014 to replace the most visibly primitive Dealer/Shark/Reaper parts with closed, triangulated original meshes; keep full production art and physical target validation open.
## ART-014 — UV-mapped materials and topology validation for signature meshes
- **Status:** In progress — contract created after ART-013 verification.
- **Objective / player value:** Extend the distinct opponent material treatment to the custom signature geometry that most defines each boss: Dealer mask and mantle, Shark dorsal/pectoral/tail fins, and Reaper crescent scythe blade. Give these meshes consistent procedural surface detail and verify that the extruded geometry is closed, triangulated and free of degenerate faces.
- **Scope:** Add normalized planar UVs to front/back faces and continuous perimeter UVs to side faces in the shared extruded-polygon builder. Apply the cached opponent ShaderMaterial profiles to the named signature meshes (Dealer gold mask/wine mantle; Shark fin surfaces; Reaper steel blade). Add deterministic mesh QA for UV coverage, triangle primitive type, non-degenerate triangles, and geometric edge manifold closure (each undirected edge used exactly twice). Preserve all node names, pivots, mesh silhouette, material groups, animation hooks and existing stage lighting.
- **Out of scope:** New high-poly sculpting, retopology of imported OBJ cores, new skeletal rigs, hand-painted texture atlases, new animations/cinematics, full boss arena environments, physical-device performance profiling and interactive Windows playtesting.
- **Dependencies:** ART-013 verified; current UV-mapped opponent surface shader; existing procedural Dealer/Shark/Reaper signature mesh builders and scene/visual test coverage.
- **Affected files:** scripts/opponent_visuals.gd, tests/test_opponent_visuals.gd, ASSET_CREDITS.md, TECHNICAL_DECISIONS.md, ROADMAP.md, IMPLEMENTATION_STATUS.md, AGENT_TASKS.md.
- **Acceptance criteria:**
  1. Every mesh created by the shared extruded-polygon builder contains a UV coordinate for every emitted vertex; front/back UVs are normalized to the polygon bounds and side UVs wrap consistently around the perimeter.
  2. Dealer mask and mantle, all Shark fins, and Reaper scythe blade use the correct cached opponent shader profile and preserve their existing node names, transforms, attachment pivots and silhouette bounds.
  3. Tests verify each signature mesh has one triangle surface, UV format/array, finite UV coordinates in the normalized range, and the intended material shader/profile.
  4. Tests validate geometric closure by counting position-quantized undirected triangle edges (exactly two uses per edge) and reject degenerate triangles; no test is weakened or skipped.
  5. Existing opponent visual, opponent scene, card-art and full game-flow suites pass without regressions; all prior gameplay/system suites remain green.
  6. Android ARM64/emulator and Windows exports pass; five Android emulator runtime/preview paths and Windows headless startup/shutdown pass. Preview screenshots are inspected for UV stretching, missing surfaces, seams, holes, overbright emission and readability.
  7. No script/engine errors, missing shader resources, invalid UV arrays, resource leaks or freed-node animation warnings appear in relevant logs.
  8. Provenance records the UV mapping and material application as original procedural project work. Roadmap distinguishes signature mesh UV/material completion from final sculpted production models and authored texture atlases.
- **Required evidence:** Full gameplay/system and opponent suites; mesh topology/UV assertions; exact-run Android/Windows logs; APK package/signature/ABI/ZIP integrity; five emulator scene-ready/PID/screenshot checks; Windows headless result; screenshot review; artifact IDs and tested SHA in status docs.
- **Risk / rollback:** Medium. UV seam layout and winding/topology changes can cause shader stretching or visible holes. Keep a rollback path to the prior extruded-polygon implementation and StandardMaterial3D assignments; preserve mesh silhouettes and pivots. Revert ART-014-only changes if geometry or platform regressions appear.
- **Owner/workstreams:** Visuals coordinator; QA, Android and Windows verification lanes.
