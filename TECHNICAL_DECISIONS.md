# Technical Decisions — BLACKJACK REQUIEM

Record consequential architecture and dependency decisions here.

## Decision record template
- **ID / date / status:**
- **Context and problem:**
- **Constraints:** Android, Windows, Godot version, offline-first behavior, free/local preference, performance and accessibility.
- **Options considered:**
- **Evidence and sources:** authoritative links and date checked where freshness matters.
- **Decision and rationale:**
- **Trade-offs / risks:**
- **Implementation references:**
- **Verification evidence:**
- **Revisit triggers:**

Separate confirmed facts, measured results, assumptions, and recommendations. Do not record an unverified proposal as an adopted architecture decision. Update or supersede decisions when evidence changes.

## AUDIO-001 — Wait for AudioServer playback release before shutdown
- **ID / date / status:** AUDIO-001 / 16 December 2026 / Adopted and verified.
- **Context and problem:** Run #285 emitted leaked AudioStreamWAV and AudioStreamPlaybackWAV instances and orphan SFX/Music/Ambience StringNames during game-flow shutdown. The earlier fixed 0.15-second wait and immediate player destruction did not reliably guarantee AudioServer playback references had been released.
- **Constraints:** Godot 4.4.1; Android and Windows; headless CI uses a Dummy audio driver; preserve current SFX/music/ambience behavior and independent volume buses.
- **Options considered:** (1) Fixed delay after stop; (2) stop and detach streams, then poll WeakRefs to active AudioStreamPlayback objects across process frames; (3) remove audio bus routing entirely. Option 3 would regress independent mix controls and was rejected.
- **Evidence and sources:** Godot 4.4 AudioStreamPlayer docs: https://docs.godotengine.org/en/4.4/classes/class_audiostreamplayer.html. Godot AudioServer remove_bus API: https://docs.godotengine.org/en/4.4/classes/class_audioserver.html. Godot issue #76745 documents asynchronous playback-reference release and reports that waiting for WeakRefs to clear across process frames avoids shutdown leaks with the Dummy audio driver: https://github.com/godotengine/godot/issues/76745 (checked 16 December 2026).
- **Decision and rationale:** Kill the music transition tween; capture WeakRefs for active SFX/music/ambience playbacks; stop players and detach streams; wait up to 120 process frames for all playback WeakRefs to clear; free players; wait a frame; remove only audio buses created by this AudioDirector; return failure and push an error if playback references do not clear. Keep a synchronous cleanup fallback for unexpected scene teardown.
- **Trade-offs / risks:** A bounded wait prevents indefinite shutdown. If the audio server cannot release a playback within 120 frames, shutdown reports failure rather than hiding the leak. Runtime-owned bus tracking avoids deleting project-defined buses.
- **Implementation references:** scripts/audio_director.gd, tests/test_game_flow.gd.
- **Verification evidence:** Run #290 (49624273401) on commit 845371d937dd0000a8ff6ff4878dfc13ba8916b6: all automated suites and game-flow passed; game-flow shutdown returned true; no AudioStreamWAV, AudioStreamPlaybackWAV, ObjectDB or SFX/Music/Ambience orphan diagnostics; Android ARM64/x86_64 APK and Windows exports passed; Windows headless runtime exited 0 in 2.33 seconds without resource-leak diagnostics. Android emulator installation remains separately in progress.
- **Revisit triggers:** Godot engine upgrade, changes to audio playback ownership, introduction of AudioEffect/GDExtension audio resources, or a new shutdown leak in platform runtime logs.

## ANDROID-001 — Preinstall SDK packages and verify emulator host libraries
- **ID / date / status:** ANDROID-001 / 16 December 2026 / In progress; Run #303 pending.
- **Context:** Run #292 failed downloading the Android Emulator SDK package with Premature EOF. Run #298 showed sdkmanager was not on PATH before the emulator action's SDK setup. Runs #300 and #301 used android-actions/setup-android plus bounded sdkmanager retries; emulator v37.3.10 and API 35 Google APIs x86_64 system image installed successfully, but qemu exited before boot because libpulse.so.0 was missing.
- **Constraints:** Preserve the strict API 35 Google APIs x86_64 emulator smoke test; do not weaken install/launch/process/screenshot/logcat checks; use bounded retries and free GitHub-hosted runner dependencies.
- **Options considered:** Retry the emulator action blindly (rejected because it fails before boot); install command-line tools and SDK packages explicitly with bounded retries (selected for reproducible package setup); install the observed Linux host dependency and run ldd before emulator launch (selected after the qemu error).
- **Decision under test:** Use android-actions/setup-android@v4 with cmdline-tools 22.0; set ANDROID_HOME and ANDROID_SDK_ROOT to the same SDK root; preinstall build-tools 37.0.0, platform-tools, API 35 platform, emulator, and API 35 Google APIs x86_64 image with at most three attempts and backoff; install libpulse0; run ldd on emulator and qemu binaries and fail if any shared library remains unresolved; then run android-emulator-runner@v2.38.0.
- **Trade-offs / risks:** SDK preinstallation and apt setup increase job duration. Bounded retries prevent indefinite retries; ldd provides evidence for missing host libraries before emulator boot. More dependencies should be installed only when ldd or runtime logs identify them.
- **Sources checked:** Android SDK Manager documentation https://developer.android.com/tools/sdkmanager; Android Emulator command-line documentation https://developer.android.com/studio/run/emulator-commandline; setup action https://github.com/android-actions/setup-android; emulator runner https://github.com/ReactiveCircus/android-emulator-runner (16 December 2026).
- **Verification so far:** Run #300/#301 prove SDK preinstallation succeeds but qemu lacks libpulse.so.0. Run #303 adds libpulse0 and ldd checks; no result yet. No emulator boot, app install, or app launch has been verified.
- **Revisit triggers:** Run #303 ldd output, emulator boot logs, future Ubuntu runner image changes, SDK repository download failures.

## AUDIO-002 — Cache designed procedural SFX streams
- **ID / date / status:** AUDIO-002 / 16 December 2026 / Adopted and verified.
- **Context:** Twelve gameplay cues previously generated a new AudioStreamWAV on each playback. This created repeated waveform allocations and complicated resource ownership.
- **Decision:** Build all twelve cue profiles once in AudioDirector._ready(), cache the resulting AudioStreamWAV objects, reuse the exact cached resource for each cue, safely build-and-cache a missing entry, and clear the cache only after active playback references have been released during graceful shutdown.
- **Verification:** Run #300 (49627862669): all automated suites and game-flow passed; tests assert twelve distinct non-empty cached streams, resource identity reuse, and cache clearing. Android ARM64/x86_64 and Windows exports passed; Windows headless runtime passed. This remains procedural synthesized audio, not final recorded/licensed SFX.
- **Revisit triggers:** memory profiling on physical Android devices, changes to cue count or sample generation, introduction of imported recorded audio.


## ART-001 — Lightweight custom opponent silhouette meshes
- **ID / date / status:** ART-001 / 16 December 2026 / In progress pending CI verification.
- **Context:** Dealer, Shark and Reaper had distinct named details and attack motion, but several signature shapes were still represented by boxes, cones or stretched spheres. This reads as a prototype rather than a production-ready boss presentation.
- **Constraints:** Godot 4.4.1, GL Compatibility renderer, Android + Windows, low CPU/memory overhead, preserve existing animation node names and avoid paid or unclear-provenance assets.
- **Options considered:** Import third-party models (rejected for provenance/licensing and integration overhead); add high-poly meshes generated at runtime (rejected for mobile CPU cost); use original custom triangulated low-poly meshes for key silhouette pieces (selected as an incremental improvement, not the final production model).
- **Decision:** Build closed polygon extrusions with Geometry2D.triangulate_polygon and SurfaceTool; use them for the Dealer mask/mantle, Shark fins and Reaper crescent scythe blade. Generate normals once at opponent construction, not per frame.
- **Evidence / sources:** Godot 4.4 Geometry2D API: https://docs.godotengine.org/en/4.4/classes/class_geometry2d.html; SurfaceTool API: https://docs.godotengine.org/en/4.4/classes/class_surfacetool.html; procedural geometry guidance: https://docs.godotengine.org/en/4.4/tutorials/3d/procedural_geometry/index.html (checked 16 December 2026).
- **Trade-offs / risks:** Polygon triangulation can fail for invalid contours; tests assert non-empty single-surface ArrayMeshes and non-degenerate bounds. Flat-shaded low-poly surfaces are lightweight but do not replace sculpting, retopology, UV texturing, rigging or final boss-scene lighting.
- **Implementation:** `scripts/opponent_visuals.gd`; regression coverage in `tests/test_opponent_visuals.gd`.
- **Verification:** Pending corrected commit CI.
- **Revisit triggers:** Import/mesh assertion failure, visual clipping at table camera distance, Android frame-time regression, or availability of original rigged character assets with verified provenance.


## AND-002 — Use API 34 emulator after API 35 system_server watchdog failures
- **ID / date / status:** AND-002 / 16 December 2026 / In progress.
- **Context:** Run #309's API 35 Google APIs x86_64 Pixel 6 emulator booted, but Android system_server's Watchdog killed the system process after a 69-second main-thread block. The package service disappeared before the APK could be installed. The failure screenshot was black; the game never launched.
- **Constraints:** Preserve strict install/launch/process/screenshot/app-log acceptance checks, use free GitHub-hosted runners, keep the exported APK/package unchanged.
- **Options:** Repeat API 35 unchanged (rejected as low-information); change to API 34 Google APIs x86_64 and Pixel 2 with 2 GB/2 cores (selected as a materially different diagnostic); remove emulator runtime checks (rejected).
- **Decision under test:** Preinstall API 34 platform/system image and run android-emulator-runner with API 34, Pixel 2, 2048 MB and 2 cores. Keep all application acceptance assertions unchanged.
- **Evidence:** Run #309 artifact 16960191577: `install.txt` says package service broken pipe; `package-service.txt` says service not found; screenshot is black; logcat contains `Watchdog KILLING SYSTEM PROCESS` after 69-second system_server main-thread blockage. No game PID exists.
- **Trade-offs:** API 34 is a different Android image and may behave differently from API 35. A smaller virtual device lowers emulator resource pressure but is not a physical-device substitute.
- **Revisit:** API 34 boot/install result, Android app launch compatibility, and future runner image changes.


## ART-003 — Dedicated PackedScenes for boss encounters
- **ID / date / status:** ART-003 / 16 December 2026 / In progress pending CI.
- **Context:** All three boss models were created through a shared visual controller, but the main game held one generic controller instance and rebuilt its children on every encounter. Separate scene resources make encounter presentation modular and enable scene-specific stage content later.
- **Constraints:** Preserve current encounter names, combat tween behavior, opponent model transforms and mobile rendering performance.
- **Options:** Keep rebuilding one generic Node3D (rejected for modularity); create separate scenes with duplicated geometry scripts (rejected due drift); use three small PackedScenes sharing one controller with an exported initial identity (selected).
- **Decision:** Create Dealer/Shark/Reaper PackedScenes and instantiate the matching scene when encounter identity changes. Preserve the previous transform; the controller builds the correct model on ready.
- **Implementation:** scenes/opponents/*.tscn, scripts/main.gd, scripts/opponent_visuals.gd, tests/test_opponent_scenes.gd.
- **Verification:** Pending Run #314 import/scene/game-flow/export checks. Run #313 verified preceding custom meshes/card-back and all platform exports.
- **Revisit:** Imported rigged character assets become available; scene-specific lighting, animations or staged environments are introduced.


## ART-004 — Lightweight opponent-specific stage dressing
- **ID / date / status:** ART-004 / 16 December 2026 / In progress.
- **Context:** Separate boss PackedScenes and signature low-poly meshes are now integrated, but opponents still share the same generic presentation plane. Godhood requires distinct staging and integrated lighting.
- **Constraints:** Godot 4.4.1, Android + Windows, existing 2D card/table readability, low draw-call/geometry overhead, no paid or unclear-provenance assets.
- **Options:** Full 3D arenas (deferred due cost and scene complexity); static boss-specific stage rings/details and one local accent light (selected as a low-cost step); particle-heavy effects (deferred until device performance is measured).
- **Decision:** Build a separate BossStage Node3D with two low-segment TorusMesh rings, a boss-specific emissive material palette and one OmniLight3D. Add only a few original low-poly markers per opponent. Keep BossStage separate from OpponentModel so attacks and idle bob do not deform the stage.
- **Trade-offs:** Procedural stage details are lightweight and license-free but do not replace fully authored arena environments, UV texture maps or final cinematic staging.
- **Verification:** Pending opponent visual/scene tests and platform builds.
- **Revisit:** Android screenshot review, performance evidence and future imported character/arena assets.


## ART-004 — Boss-specific stage rings, emissive materials and accent lights
- **ID / date / status:** ART-004 / 16 December 2026 / Implemented; CI pending.
- **Context:** Dedicated boss scenes had no distinct stage language. A small stage layer should separate each encounter visually without adding a heavy environment.
- **Decision:** Use two low-segment TorusMesh rings, emissive StandardMaterial3D accents, one local OmniLight3D, and a few simple original marker meshes per boss. Keep BossStage as a sibling of OpponentModel so character animation does not move the floor stage.
- **Palette:** Dealer gold/crimson with suit sigils; Shark teal/sea-glass with bubbles; Reaper blood red/iron with grave-shards.
- **Performance constraint:** One OmniLight3D per active boss and no real-time shadows. Godot 4.4 docs note a maximum of eight OmniLights per mesh resource under Mobile/Compatibility renderers; this design uses one.
- **API references checked 16 Dec 2026:** https://docs.godotengine.org/en/4.4/classes/class_torusmesh.html; https://docs.godotengine.org/en/4.4/classes/class_omnilight3d.html; https://docs.godotengine.org/en/4.4/classes/class_basematerial3d.html.
- **Implementation:** scripts/opponent_visuals.gd; regression coverage in tests/test_opponent_visuals.gd.
- **Verification:** Pending CI import/visual tests/game-flow/exports and runtime screenshots.
- **Revisit:** If Android fill-rate or light contribution causes visible overexposure or frame-time regression, reduce ring segments/light range/energy or switch to emissive-only stage lighting.


## AND-003 — Verify Android scene readiness, not process existence
- **ID / date / status:** AND-003 / 16 December 2026 / In progress.
- **Context:** Run #313 API34 emulator successfully booted and installed APK, but `am start -W` returned timeout; app-scoped log stopped at Godot fragment creation; screenshot showed Android "Process system isn't responding" dialog. PID survival alone did not prove the app rendered.
- **Decision:** Add a main-scene readiness marker emitted only after the actual main scene completes `_ready()`. Android smoke waits for it, checks the focused/top window for Splash Screen or Application Not Responding, verifies PID still alive and app log has no fatal/script errors, then captures the screenshot. Do not grep unrelated global system ANRs as app crashes, but do reject an active ANR dialog/window.
- **Acceptance:** Screenshot must visibly show the game menu; a process PID or PNG file alone is insufficient.
- **Evidence:** Run #313 artifact 16962056221; screenshot 1920×1080 displays the system ANR dialog; app PID 3201; launch status timeout; app log lacks the scene-ready marker.
- **Revisit:** After the first corrected API34 run; if emulator remains system-ANR-bound, test a materially different API/system image or treat CI emulator runtime as blocked and require separate physical-device verification.


## AND-003 implementation — explicit Godot scene-ready marker
- **Implementation commits:** 07e716a8364119b264db015021d8282d644af678 (main scene marker); e166b49c1bb4c4ffecffe7d5cc9c56c78407ce62 (Android smoke assertions).
- **Marker location:** scripts/main.gd, after _show_menu() at the end of _ready(). This is later than Android activity creation and proves the actual main scene initialized its table, audio, UI, responsive layout and menu.
- **Smoke behavior:** wait up to 180 seconds for marker in app-scoped logcat; verify resumed Godot activity; dump window state; reject splash and ANR dialogs; reject app-scoped fatal/ANR logs; wait for a render frame; capture screenshot and PID.
- **Failure evidence:** capture app-scoped logcat, activity dump and window dump even if marker never appears.
- **Verification:** Pending corrected Run. Run #313's old smoke PASS was invalidated after screenshot inspection revealed a system ANR dialog.


## ART-005 — Original vector suit glyphs
- **ID / date / status:** ART-005 / 16 December 2026 / In progress.
- **Context:** Numeric cards currently render suit symbols as generic font glyphs in a grid; court/Ace center marks also use font glyphs. This can vary by platform/font and lacks a consistent custom art style.
- **Constraints:** 48×70 logical card panels, 4-column pip grid, readable rank corners, Android/Windows font/render parity, no external font or asset dependency.
- **Options:** Keep system Unicode glyphs (rejected for art consistency); raster sprite atlas (deferred until texture packing is needed); four original 64×64 SVG icons rendered as TextureRects (selected).
- **Decision:** Create original transparent vector suits with dark/crimson fills and gold outlines; use one mapping helper for pip/court/Ace marks. Preserve text suit glyphs in the card corners as a fallback/readability aid.
- **Trade-offs:** SVG icons are scalable and license-free but require import validation and may add several TextureRect nodes per card; existing card size and pip count remain unchanged.
- **Verification:** Pending card-art test, game-flow, exports and rendered screenshot.
- **Revisit:** If card readability at small phone scale is poor, simplify icon detail or use a packed atlas.


## ART-005 — Original vector suit icon integration
- **ID / date / status:** ART-005 / 16 December 2026 / Implemented; CI pending.
- **Assets:** Four original 64×64 SVGs with transparent backgrounds, enamel gradients and restrained gold outlines.
- **Decision:** Use one suit-to-resource mapping helper in main.gd and TextureRect for numeric pip marks, court suit marks and Ace center mark. Keep Unicode corner labels for quick rank/suit recognition and fallback readability.
- **Constraints preserved:** 48×70 logical card size, numeric pip grid positions, rank corner labels, tooltip and reveal animation.
- **Tests:** tests/test_card_art.gd verifies mapping and imported 64×64 textures; workflow invokes the test.
- **Implementation commits:** SVG assets b714c6341403cbd3521142ca2c7ed2a517056ba8, 325e4cc2674e81b895858bec608757cef14527e6, 11fa0638e2b91de2601e1d694f077e75e1783aea, 3c2382e142a0ab79df9754d21c72fb314608418b; test 48519730554ed762178e9c8b45f250608abc7f59; renderer daa2c8b6b85077d09251ab73a7c4a5d4adc134af; CI step 73621ad44ed0611e786a374e06c99b4dc40ea88c.
- **Verification:** Pending Godot import/card-art/game-flow/platform build.


## ART-005 renderer regression coverage
- Test file tests/test_card_art.gd first checks all suit-to-resource mappings and 64×64 Texture2D imports.
- Commit 77c89bebf82bd62a38533e8b1ffda1b53de7540c adds live main-scene renderer checks for eight numeric pip textures, a court-card suit mark and an Ace center mark.
- This verifies the icons are integrated into the real card layout, not merely present as unused files.


## AND-004 — API34 emulator software GPU and larger AVD
- **ID / date / status:** AND-004 / 16 December 2026 / In progress.
- **Evidence:** Run #334 emulator version 37.3.10.0 with API34 Pixel2, 2048MB, 2 cores and `-gpu swiftshader_indirect`: 639.7s boot; install success; app launch timeout; screenshot system UI ANR; Android system_server contention and multiple system component ANRs; app log stops at GraphicsEnvironment; emulator reports invalid ColorBuffer/texture binding. The Godot project renderer is GL Compatibility.
- **Research checked 16 Dec 2026:** Android Emulator docs say `software` selects the most suitable software renderer and is recommended when auto/host GPU modes cause compatibility problems; `swiftshader_indirect` is deprecated in newer emulator releases. See https://developer.android.com/studio/run/emulator-acceleration and https://developer.android.com/studio/run/emulator-troubleshooting.
- **Decision under test:** API34 Google APIs x86_64, Pixel6 profile, 4096MB RAM, 4 cores, `-gpu software`. Preserve strict scene-ready marker and no-ANR/screenshot checks.
- **Trade-offs:** More memory/cores may improve system UI responsiveness; software renderer prioritizes compatibility over speed. This remains CI emulator evidence, not physical-device validation.
- **Revisit:** Corrected API34 result. If it still fails, stop repetitive emulator retries and treat Android runtime as blocked pending physical device test or a different host runner.


## AND-004 configuration implementation
- **Commit:** e8be1cf167c0bd07a23ed69f9cb94689e36b8700.
- **AVD:** API34 Google APIs x86_64, Pixel6 profile, 4096MB RAM, 4 cores.
- **GPU:** `-gpu software`, replacing deprecated `swiftshader_indirect`.
- **Assertions unchanged:** scene-ready marker within 180s, resumed Godot activity, no splash/ANR window, PID alive, app-scoped clean log and screenshot visual review.
- **Verification:** Pending next workflow run.


## ART-005 — game-flow test adapts to vector icon renderer
- **Date:** 16 December 2026.
- **Failure evidence:** Runs #371/#372 showed nine false failures because test_game_flow.gd searched for Label suit glyphs, while the new production renderer uses TextureRect suit textures.
- **Fix:** Commit a48973aeb75e71850a3d7a1c2a56ac2166731c66 counts only TextureRect children with non-null textures; exact rank-to-pip-count assertion remains unchanged.
- **Verification:** Corrected CI is pending; no completion claim until test/game-flow and exports pass.


## AND-005 — Android orientation and cold-start launch lifecycle
- **ID / date / status:** AND-005 / 16 December 2026 / In progress.
- **Evidence:** Run #374 (49720010500), Android job 153165028737, installed the x86_64 APK. `am start -W` timed out; Godot activity was destroyed/recreated within the same app process. The second native initialization logged duplicate Time, utility-function, InputMap and ProjectSettings singleton errors, then SIGILL. No main-scene-ready marker was emitted. Run #373 separately failed at the emulator ADB input service before install.
- **Observed mismatch:** The game viewport is 1280×720 (landscape), but both Android export presets requested portrait.
- **Decision under test:** Request landscape in both Android presets and start the activity asynchronously (`am start -n`) so the smoke script does not block on Android's activity-idle wait during software-rendered startup. Keep all runtime assertions unchanged.
- **Trade-offs:** Landscape better matches the blackjack table and viewport; portrait phone play is not the intended presentation. Non-blocking launch does not itself prove readiness; the explicit Godot scene marker remains the gate.
- **Verification:** Pending corrected emulator run and screenshot inspection.
- **Revisit:** If the activity still recreates or Godot fails to initialize once, inspect full system/app lifecycle logs and manifest config-change handling; do not weaken the smoke test.
## AND-006 — AOSP Android emulator image and failure evidence capture
- **ID / date / status:** AND-006 / 16 December 2026 / Implemented; CI verification pending.
- **Context:** Run #375 (49731124465) installed the x86_64 APK, launched PID 3239, initialized Godot once, resumed the Godot activity, and emitted BLACKJACK_REQUIEM_SCENE_READY at smoke attempt 38. The job failed because the emulator had an active ANR dialog for com.android.systemui; global logcat also showed ANRs in other system components. The app-scoped log did not establish a game crash.
- **Diagnostics defect:** The smoke script registered its failure collector on ERR only, so explicit acceptance exit 1 branches bypassed evidence capture.
- **Decision:** Register the failure collector on EXIT, preserve the original exit status, and capture final app/global logcat, activity/window state and screenshot for all non-zero exits. Switch the API 34 emulator system image from Google APIs x86_64 to AOSP default x86_64 to reduce background services during software-rendered app startup.
- **Constraints:** Do not weaken the scene-ready, resumed-activity, app-fatal, ANR-dialog, process-alive or screenshot gates. AOSP image experiment is CI emulator-only and does not substitute for physical Android validation.
- **Implementation:** scripts/ci/android_emulator_smoke.sh; .github/workflows/godot-ci.yml.
- **Commits:** 2c5c2d1771d429b9c4b9a25fe1096f19461b9de9 (EXIT evidence trap); fcc75df48429ad350ee4fc7e5c5fb4dd215db100 (AOSP default image).
- **Verification:** Pending resulting workflow jobs and runtime evidence.
- **Revisit:** If AOSP emulator still produces system ANRs, compare emulator host resource contention and consider a materially different runner/emulator strategy; retain strict acceptance and preserve failure artifacts.

## AND-007 — Android emulator CPU acceleration and system-ANR root cause
- **Date / status:** 16 December 2026 / implementation committed; CI verification pending.
- **Evidence:** Run #388 (49774688224), Android job 153347671174, failure-evidence artifact 16989066762. The APK installed and launched; app PID 2561 remained alive; Godot 4.4.1 initialized and logged `BLACKJACK_REQUIEM_SCENE_READY` at attempt 37. The app-scoped log contained no app fatal exception or app-scoped ANR. The emulator failed the strict gate because Android system services repeatedly ANR'd (including `com.android.phone` and `com.android.providers.media.module`), and the failure screenshot shows the game menu behind a system ANR dialog/immersive confirmation overlay.
- **First causal infrastructure finding:** The workflow set `ANDROID_I_WANT_MY_TCG=yes` unconditionally. Run #388's emulator command therefore used `-accel off`; emulator diagnostics identify software CPU emulation, llvmpipe and SwiftShader. App frame-time diagnostics averaged about 882 ms. This is consistent with a heavily CPU-starved software-emulated Android guest; it does not establish an app crash.
- **Decision:** Remove the unconditional TCG override. Before emulator launch, make `/dev/kvm` readable/writable when present and record `emulator -accel-check`. Keep the emulator action's `disable-linux-hw-accel: auto`; only set `ANDROID_I_WANT_MY_TCG=yes` when KVM is genuinely unavailable. Keep GPU mode `software` for compatibility and retain every strict runtime assertion. Configure the AVD with two cores rather than overriding the action-created profile with four emulator cores.
- **Trade-offs:** KVM can accelerate x86_64 guest CPU execution while GPU rendering remains software-backed. If the hosted runner does not expose usable KVM, the explicit TCG fallback remains slow and the job may still fail; that result must be recorded rather than bypassed.
- **Sources checked 16 Dec 2026:** GitHub-hosted runner reference (Linux Android hardware acceleration): https://docs.github.com/en/actions/reference/runners/github-hosted-runners ; GitHub Actions KVM enablement note: https://github.blog/changelog/2024-04-02-github-actions-hardware-accelerated-android-virtualization-now-available/ ; Android Emulator Runner KVM setup and `disable-linux-hw-accel` input: https://github.com/marketplace/actions/android-emulator-runner ; Android Emulator GPU modes: https://developer.android.com/studio/run/emulator-acceleration.
- **Revisit:** Inspect the next run's `kvm-availability.txt`, `kvm-accel-check.txt`, actual emulator launch command, boot duration, frame timing, system ANR state and screenshot. Do not relax the ANR gate.


## AND-009 — Use expanding landscape canvas for wide Android displays
- **Date / status:** 17 December 2026 / implementation under CI verification.
- **Observed evidence:** Run #438 (49839251206), commit `5cdda08aa2fbf5a7ab904aeeda6d93ad2bfc4f1e`, passed Android installation/launch and smoke assertions, but inspected artifact 17018244201 shows the 2400x1080 game UI clipped at the upper-left and the table composition displaced. Runtime reports a 1280x720 logical viewport on a 2400x1080 landscape display.
- **Decision:** Keep the 1280x720 landscape design baseline and `canvas_items` stretch mode, but explicitly set `window/stretch/aspect="expand"` so the logical canvas expands horizontally on wider displays instead of retaining a fixed 16:9 canvas region. Record effective root viewport and menu global geometry at runtime; assert that the main menu rectangle is contained and centered in the visible viewport.
- **Trade-offs:** Wider screens expose additional horizontal canvas space; anchored content must remain correctly positioned. The 3D camera remains perspective-driven and is not intentionally changed. Existing safe-area calculations remain in place pending runtime evidence that insets are applied once.
- **Source checked 17 Dec 2026:** Godot 4.4 multiple-resolution guidance recommends `canvas_items` + `expand` for landscape mobile games and describes expand as retaining aspect ratio while enlarging the viewport in the wider dimension: https://docs.godotengine.org/en/4.4/tutorials/rendering/multiple_resolutions.html .
- **Implementation:** `project.godot`, `scripts/main.gd`, `tests/test_game_flow.gd`.
- **Verification:** Run #442 (49842245502) is validating the config, runtime geometry diagnostics, regression assertions, Android emulator screenshot, and platform exports. No visual fix is accepted until the screenshot is inspected.
- **Revisit:** If viewport expansion does not resolve the screenshot, inspect actual root viewport dimensions, canvas/window transforms and panel global rectangles before changing safe-area math or UI anchors.


## ART-006 — Opponent model format and animation strategy
- **Date / status:** 17 December 2026 / decision recorded; production model migration pending.
- **Observed source state:** Dealer, Shark, and Reaper are original Wavefront OBJ meshes with separate MTL groups and fewer than 1,800 triangles each. They are static mesh assets without skeletons, skin weights, or authored animation clips. GDScript attack pivots provide stable attachment points but do not constitute a character rig.
- **Decision:** Keep OBJ + MTL as the editable static prototype/interim core while UV generation and import validation are stabilized. Use glTF 2.0 / GLB for the production character pipeline because Godot 4.4 documents glTF as the recommended 3D format and OBJ does not support skinning or animation. Production GLB assets should contain explicit named nodes, skeleton/skin data, material assignments, and animation clips; retain GDScript pivots only for gameplay-specific attachment effects where needed.
- **Alternatives:** Continue expanding OBJ + runtime primitives (rejected for final rigs because OBJ cannot carry skinning/animation); hand-build Godot Skeleton3D resources (possible but duplicates modeling/weight-paint workflows); use Blender-authored GLB (preferred free/local route).
- **Trade-offs:** GLB supports a real imported node hierarchy and rig/animation data but requires a modeling/rigging workflow and increases asset review/integration work. Keep current runtime hooks and low-poly fallback until each GLB passes import, scene, game-flow, Android/Windows export, visual, and performance checks.
- **Source checked 17 Dec 2026:** Godot 4.4 “Available 3D formats” documentation: https://docs.godotengine.org/en/4.4/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html ; Godot 4.4 “Import configuration” documentation: https://docs.godotengine.org/en/4.4/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html .
- **Revisit:** When a rigged GLB prototype is available, verify skeleton import, named bone/pivot paths, animation playback, material fidelity, APK size, draw calls and frame time on Android. Do not mark ART-006 complete from UVs or pivots alone.


## AND-010 — Android emulator orientation stabilization
- **Status:** CI harness fix in progress, 17 Dec 2026.
- **Root cause evidence:** Run #481 logcat shows `GodotActivity` resumed, then stopped/destroyed for `handleRelaunchActivity` as the display rotates from ROTATION_0 to ROTATION_90. The same process creates a second GodotFragment and calls native setup again, producing duplicate singleton/utility registrations and SIGILL. Runtime artifact: 17041436631.
- **Selected approach:** Freeze default display 0 at rotation 1 before app launch; verify using `cmd window user-rotation -d 0` readback and `dumpsys window` state. AndroidX UiDevice uses `cmd window user-rotation -d <displayId> lock <rotation>` on Android 12+; AOSP WindowManagerShellCommand documents the syntax. Sources: https://android.googlesource.com/platform/frameworks/support/+/635e3be45b8889c3e3985e6ed236b02ec40cb748/test/uiautomator/uiautomator/src/main/java/androidx/test/uiautomator/UiDevice.java ; https://android.googlesource.com/platform/frameworks/base/+/dbd1a942bf315274570b99932565a3a4e84f0fcb/services/core/java/com/android/server/wm/WindowManagerShellCommand.java . Checked 17 Dec 2026.
- **Residual risk:** This stabilizes CI's landscape startup; it does not prove physical-device portrait-to-landscape lifecycle behavior. Keep that manual check open.


## AND-010 verification outcome — 17 December 2026
- **Status:** CI validation passed on Run #484 / 49887939865; implementation is integrated on main. This decision stabilizes the test emulator only.
- **Observed evidence:** Runtime artifact 17043505957 confirms lock 1, landscape rotation ready on first check, Godot scene-ready on attempt 5, activity resumed, PID 2074 surviving screenshot capture, no app-scoped fatal error/ANR, and a rendered 2400x1080 menu screenshot.
- **Residual risk:** Physical Android rotation and activity recreation remain untested. Revisit if physical devices show startup/reorientation failures or if CI moves to an emulator API that changes WindowManager shell syntax.


## AND-011 — Fixed-to-user landscape rotation regression correction (17 December 2026)
- **Observed failure:** Main Run #499 / job 154112174531 / artifact 17088314381 read back `lock 1`, but its prelaunch WindowManager dump showed `mUserRotationMode=USER_ROTATION_FREE`, `mFixedToUserRotation=false`, and `mCurrentRotation=ROTATION_0`. ART-006 Run #499962 / job 154113251447 / artifact 17088468701 read back `free` and remained at ROTATION_0. Both failures occurred before Godot app launch; tests, exports, and Windows runtime had passed.
- **Root cause:** User-rotation lock alone did not force the display to follow the selected user rotation while fixed-to-user-rotation was disabled. The command readback alone was insufficient proof of actual display state.
- **Implementation:** The smoke harness now enables `cmd window fixed-to-user-rotation -d 0 enabled`, then locks display 0 to user rotation 1. It requires fixed mode enabled, USER_ROTATION_LOCKED, and ROTATION_90 in `dumpsys window` before app launch and confirms the state again immediately after launch.
- **Source evidence:** AOSP WindowManagerShellCommand exposes `fixed-to-user-rotation` and reports enabled/disabled state (https://android.googlesource.com/platform/frameworks/base/+/dbd1a942bf315274570b99932565a3a4e84f0fcb/services/core/java/com/android/server/wm/WindowManagerShellCommand.java, lines 509–569). AOSP DisplayRotation explains how user rotation lock and rotation settings interact (https://android.googlesource.com/platform/frameworks/base/+/f9a77b961ffcae7db4bfc261101cabf82cd22228/services/core/java/com/android/server/wm/DisplayRotation.java). Checked 17 December 2026.
- **Status:** Implemented on main; CI revalidation pending. Do not mark AND-011 complete until the exact updated commit passes Android emulator runtime.


## AND-011 verification outcome — 17 December 2026
- **Status:** Verified on main commit 3298aa95922658ab9825abda7bd0c069d1d19c32, Run #49997479456. All 13 reported test suites, game-flow, Android ARM64/x86_64 exports and signature/package checks, Windows export, Android emulator smoke, and Windows headless runtime passed.
- **Android runtime evidence:** Job 154117237334 / artifact 17090850162. Prelaunch state: `mFixedToUserRotation=true`, `mUserRotationMode=USER_ROTATION_LOCKED`, `mCurrentRotation=ROTATION_90`; same state persisted after launch. Godot scene-ready on attempt 4; PID 2342 survived screenshot capture; no app fatal/ANR; screenshot 2400×1080 inspected and showed the rendered class-selection menu. Windows job 154117237420 passed.
- **Scope limit:** This verifies the CI emulator only. It does not prove physical-device orientation/lifecycle behavior.


## AND-012 — Package-install asset-path relaunch stabilization
- **Decision:** Keep the app's production manifest unchanged. The failure occurred during a delayed Android package asset-path configuration update after first install, before Godot scene readiness. Wait five seconds after install, verify the APK path is stable, and fail if the game Activity is relaunched during startup.
- **Evidence:** ART-006 Run #49997620985 / job 154117588432 / artifact 17089413857: fixed landscape state was stable; `wm_relaunch_resume_activity` for the game Activity preceded duplicate Godot singleton initialization and SIGILL.
- **Sources checked 17 Dec 2026:** AOSP ActivityInfo internal CONFIG_ASSETS_PATHS definition: https://android.googlesource.com/platform/frameworks/base/+/c644d2b9685d/core/java/android/content/pm/ActivityInfo.java ; Android Activity configuration handling: https://developer.android.com/guide/topics/manifest/activity-element .
- **Revisit:** If the bounded settle interval does not prevent the relaunch, inspect PackageManager event timing and Android API behavior before changing manifest or engine templates. Do not add retry-on-crash behavior.


## CI-PREVIEW-ARGS-001 — Separate Android preview arguments from engine arguments (17 December 2026)
- **Observed implementation risk:** The Android preview preset used `command_line/extra_args="--blackjack-card-art-preview"`, while `scripts/main.gd` checked `OS.get_cmdline_user_args()`. Godot's user-argument API only returns tokens after the `--` separator.
- **Source inspection:** Godot 4.4.1 `EditorExportPlatformAndroid::get_command_line_flags` tokenizes `command_line/extra_args` into the exported command-line vector. The Android host `Godot.kt` forwards unknown tokens to `GodotLib.setup` and does not insert a `--` separator. Thus the original preset did not guarantee the preview token would be available through `get_cmdline_user_args()`.
- **Decision / implementation:** Add an explicit separator: `command_line/extra_args="-- --blackjack-card-art-preview"` in the dedicated preview preset only. Keep the standard Android and emulator presets unchanged. Keep the runtime's explicit `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY` assertion; do not accept process liveness as proof.
- **Sources checked 17 Dec 2026:** Godot 4.4 OS API (get_cmdline_user_args returns only arguments after `--`): https://docs.godotengine.org/en/4.4/classes/class_os.html ; Android export preset `command_line/extra_args` property: https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformandroid.html ; Godot 4.4.1 Android exporter source: https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export_plugin.cpp ; Android host argument forwarding: https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/java/lib/src/org/godotengine/godot/Godot.kt .
- **Verification:** Code correction committed as `a92be7a564e0bc10d4bf77e9eebc040ba69da050`. Verified on Run #509 / `50020968729`: Android preview emitted `BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY` on attempt 5; normal app emitted its scene-ready marker on attempt 3; 2400×1080 gallery screenshot inspected. The production Android and emulator presets remained unchanged.
- **Revisit:** If the corrected Android run still misses the marker, inspect exported `_cl_` arguments and app logcat before changing the argument API or smoke assertions.

## ART-009 — Use a Godot-native articulated pivot rig for the Dealer first (17 December 2026)
- **Context:** The current Dealer, Shark and Reaper visuals are OBJ-backed low-poly cores with procedural detail nodes and Tween-driven whole-model motion. The imported OBJ groups are UV/material sections, not a weighted armature; the scenes do not currently contain an `AnimationPlayer` or `Skeleton3D`.
- **Decision:** For the first animation milestone, keep the existing Dealer OBJ and materials, create explicit Node3D pivots for torso/head/arms/card prop, and drive named `idle`, `attack`, `hit`, and `defeat` clips with Godot's built-in `AnimationPlayer`. This is a free, local, engine-native path and is testable without a paid service or external asset dependency.
- **Alternatives considered:** (1) Add a Blender-authored weighted GLB immediately; this is the better long-term deformation pipeline but Blender is not available in the current authoring environment and would add a large asset-generation/CI dependency before the current models have articulated parts. (2) Keep transient Tweens; rejected because clips are not named, reusable, or inspectable and have weak deterministic test coverage.
- **Tradeoff / limitation:** This milestone is an articulated rigid-pivot rig, not weighted skin deformation. It must not be described as a final skeletal GLB. Shark/Reaper follow after the Dealer clip/preview pipeline is proven; a later task can migrate all three to weighted GLB rigs if the visual requirements justify the Blender pipeline.
- **Verification:** Extend the existing opponent visual test with clip/track/pose assertions, and export a dedicated Android Dealer preview APK. Runtime evidence must show the normal app unchanged and the Dealer preview marker plus screenshot.


## ART-013 — Shared procedural PBR surface shader for imported opponents (18 December 2026)
- **Context:** Dealer, Shark and Reaper use original UV-mapped OBJ core/weapon meshes with separate MTL surface groups. The current flat MTL palette is generic and lacks differentiated roughness/metallic response and fine surface detail.
- **Options considered:** (1) keep MTL/StandardMaterial3D only (lowest complexity, but limited visual identity/detail); (2) generate NoiseTexture2D resources at runtime (adds texture generation, memory and import/performance cost); (3) use one shared Godot spatial shader with per-opponent/per-surface cached parameters (selected).
- **Decision:** Use a single spatial pass with UV micrograin, base/accent colors, metallic and roughness uniforms, and restrained edge/emission accents. Cache one ShaderMaterial per opponent/surface name. Keep all OBJ/MTL sources and mesh topology unchanged; leave the imported MTL as a fallback for any unknown surface while logging a clear error.
- **Godot API evidence (checked 18 December 2026):** Spatial shader documentation lists UV, VIEW and NORMAL fragment built-ins plus ALBEDO, METALLIC, ROUGHNESS, SPECULAR and EMISSION outputs: https://docs.godotengine.org/en/4.4/tutorials/shaders/shader_reference/spatial_shader.html. Shader language documentation describes uniform parameters and the `source_color` hint, required for color inputs in Forward+ and Mobile renderers: https://docs.godotengine.org/en/4.4/tutorials/shaders/shader_reference/shading_language.html.
- **Trade-offs / risks:** A shared shader reduces code duplication and avoids texture assets/runtime generation, but still adds per-fragment UV math and a unique material binding for each opponent surface. Keep grain subtle; verify screenshot readability, shader compilation, Android emulator and Windows rendering. No measured frame-time/thermal claim is made until measured on a target device.
- **Implementation:** `shaders/opponent_surface.gdshader`, `scripts/opponent_visuals.gd`; coverage in `tests/test_opponent_visuals.gd`.
- **Source verification:** Run #601 (`50151994291`) passed all three jobs on source SHA `91c81b419b4c79174cc2e31083f721d34d3eafbb`. The integrated mainline branch still requires a fresh full CI and artifact review.
- **Revisit:** After ART-013 Android/Windows preview evidence and measured physical-device performance; replace procedural grain with authored texture atlases as part of the later production asset pipeline.

## AUD-003 — Offline state-aware ambience generation and crossfade (18 December 2026)
- **Decision:** Generate seven deterministic mono PCM ambience loops offline with a Python-standard-library tool, cache the imported WAVs in AudioDirector, and crossfade the dedicated Ambience-bus players when the game/music state changes.
- **Alternatives:** Keep one generic low drone (current behavior, not contextual); synthesize all ambience at runtime (adds startup CPU and obscures asset validation); use third-party/paid samples (adds provenance/licensing and online acquisition concerns). The selected generator is deterministic, offline, testable and keeps source assets reproducible.
- **Implementation:** `tools/generate_ambience.py`, `assets/audio/ambience/*.wav`, `scripts/audio_director.gd`, `tests/test_audio_director.gd`, and `.github/workflows/godot-ci.yml`. Seven states: menu, table, survival, dungeon, boss, victory and defeat. Existing persisted ambience volume/mute settings and bus routing remain unchanged.
- **Trade-offs / risks:** A deterministic procedural loop can sound synthetic and is not a substitute for final authored/recorded ambience. Crossfade player ownership increases shutdown complexity; regression tests must prove interrupted transitions, muted state changes, re-enable behavior and weak-reference cleanup. Keep the ambience peak/RMS materially below the music/SFX mix and do not infer a final mix from CI.
- **Evidence:** Python generator determinism, RIFF/PCM/peak/RMS/seam checks, Godot import/audio tests, game-flow, Android five-path emulator runtime and Windows headless runtime are required. Physical speaker/mix and human review remain open.
- **Revisit:** After a human sound-design pass or physical-device listening identifies a need for authored field recordings, Foley, spatial ambience or additional adaptive layers.

## QA-016 — Recoverable staged active-run save replacement (19 December 2026)
- **Status:** Implemented and verified for the current main source/workflow tree in Run #730; physical storage-interruption durability remains unverified.
- **Context:** `ActiveRunStore.save_run()` previously opened the live save with `FileAccess.WRITE`, truncating the previous snapshot before the replacement payload had been completely written. A same-directory temporary file and validation are necessary, but Godot 4.4.1 platform behavior also matters during replacement.
- **Platform source inspection:** Godot 4.4.1 Unix `DirAccessUnix::rename()` calls POSIX `rename()`, while Windows `DirAccessWindows::rename()` removes an existing destination before calling `MoveFileW` when source and destination names differ. A direct temp-to-existing-save rename therefore does not provide the same replacement safety on Windows. Sources checked 19 December 2026: https://github.com/godotengine/godot/blob/4.4.1-stable/drivers/unix/dir_access_unix.cpp and https://github.com/godotengine/godot/blob/4.4.1-stable/drivers/windows/dir_access_windows.cpp .
- **Decision:** Write JSON to a same-directory `.tmp` sibling, flush/close it, and parse/validate the staged snapshot before touching the current save. Move the current primary to a `.bak` sibling, then move the validated temporary file into the now-absent primary path. If the second move fails, attempt to restore the backup; if restoration also fails, preserve the backup and return an error. `load_run()` prefers a valid primary and restores a valid backup when the primary is missing or corrupt. This is a recoverable two-step replacement, not a claim of single-operation atomicity on all platforms.
- **Trade-offs / risks:** A process interruption between the two moves can temporarily leave the primary absent; the next load recovers the previous valid `.bak`. A backup that cannot be restored is never deliberately deleted by the save path. Flush does not establish a hardware-level fsync/power-loss guarantee. Physical storage interruption and platform filesystem behavior remain manual validation items.
- **Implementation:** `scripts/active_run_store.gd`; regression coverage in `tests/test_active_run_store.gd` for overwrite, invalid replacement preservation, stale temp cleanup, missing-primary recovery and corrupt-primary recovery.
- **Verification:** Run #730 / 50358398658 passed all three jobs on c9dc11eae7206515e7dac64262080d2a34ad1dd0. Windows active-run save tests passed 10 suites; Android main/card-art/Dealer/Shark/Reaper emulator packages installed, reached scene-ready markers, retained resumed activity and produced inspected screenshots; Windows exported runtime exited 0. Android debug artifact 17255275641, emulator evidence 17254772140, Windows package 17255475791 and Windows runtime evidence 17254626484 were inspected. Current main HEAD differs only by generated AI_ACTIVITY.md. Physical storage interruption/power-loss and physical-device gameplay remain open; emulator frame telemetry is too sparse for sustained performance conclusions.
- **Revisit:** Any change to save path layout, Godot version, filesystem behavior, backup recovery, or a reproducible storage interruption/data-loss report.


## QA-017 — Windows exported-app default-path save/continue smoke

- **Status:** Test strategy accepted; implementation pending.
- **Context:** QA-016's Windows store suite uses a dedicated test path; game-flow Continue Run assertions execute on Linux; Windows exported runtime currently verifies only scene startup and graceful shutdown.
- **Decision:** Add a narrowly scoped Windows exported-app smoke using the production default user://active_run.json path. It must verify menu Continue Run visibility, first restoration, replacement with distinguishable state, second restoration, successful cleanup, and a marker required by the Windows workflow.
- **Alternatives considered:** Rely only on store tests and Linux game-flow tests (rejected because they do not jointly exercise the production default path on Windows); add an interactive UI automation stack (deferred due maintenance cost and separate usability scope).
- **Constraints:** Preserve current ActiveRunStore staged + .bak replacement/recovery implementation. Same-process smoke does not prove process-restart or power-loss durability.
- **Safety refinement:** Before starting Survival or touching save state, refuse if the production primary, `.tmp`, or `.bak` path already exists. The refusal path performs no cleanup or writes. `tests/test_runtime_smoke_preflight.gd` verifies an empty namespace is accepted and each collision is rejected while exact sentinel bytes remain unchanged.
- **Verification:** Main Run #745 (`50366971402`) on source commit `7337f69e3004e954c09869d49e89806cb063780b` passed the four-case preflight test, all Godot/game-flow suites, Android/Windows exports, Windows exported-app default-path smoke, Windows 10-suite save-store tests, and Android five-path emulator runtime. Artifacts `17258481907`, `17257913081`, `17258921467`, and `17258980831` were inspected; ZIP integrity and CI APK v1/v2/v3 signing checks passed.
- **Status:** Verified for automated and CI runtime scope. Interactive Windows gameplay, process-restart durability, physical storage interruption/power-loss, and physical Android validation remain open.


## DEC-ANDROID-ONLY — Android is the sole release platform (19 December 2026)

- **Decision:** Support Android only. Retire Windows export preset, export job, artifact, and Windows runtime smoke job.
- **Rationale:** The owner has explicitly identified this as an Android game. Windows build maintenance is not part of the product scope.
- **Coverage preserved:** `tests/test_active_run_store.gd` remains in the primary Godot headless validation path. The Windows-specific wrapper's extra default-path smoke is historical and not sufficient reason to ship a Windows build. Any unique app-level save/continue invariant must be ported to a platform-neutral Godot harness or Android runtime smoke before being considered closed.
- **Acceptance:** Android ARM64 APK package/signature/ABI checks, Android x86_64 emulator package checks, install/launch/runtime smoke, visual evidence, and separately reported physical-device validation.


## UI-REDESIGN-006 — semantic effect chips and plum-charcoal felt (19 December 2026)

### Context and evidence

- Run #809 screenshot `17272195396` shows the effect state as one long `EFFECTS • ...` ticker and the table surface as dark green. The UI-REDESIGN-006 contract targets those two visual issues without changing gameplay effect data or the UI-005 hand-panel/camera geometry.
- HUD guidance recommends keeping the central focal area clear, moving persistent buffs/debuffs to a secondary band, using shape-coded indicators plus numbers, and not relying on color alone: https://github.com/duanbox/skills/blob/master/game-ui-designer/references/hud.md (checked 2026-12-19).
- A current status-effect design article recommends small, distinct silhouettes, separating buff/debuff meaning by shape as well as color, keeping stack/turn numbers in UI text, limiting crowded phone status rows, and checking at actual display size: https://gameiconpack.com/blog/common-rpg-status-effects (published 2026-12-07; checked 2026-12-19). No icons or paid assets from this page are adopted.
- A card-game palette reference uses dark felt `#1A1612`, gold `#C8A050`, and cream `#F2EAD8`; its contrast table also shows gold on cream is insufficient for small text, so gold is reserved for borders/markers on dark surfaces: https://everyhexcode.com/palettes/card-battler-deck-frame (checked 2026-12-19).
- A separate dark card-game style reference supports a near-black canvas, bright card faces, and restrained accent outlines rather than filling large areas with saturated colors: https://geoffreymanda.github.io/design-atlas/styles/cards-against-humanity.html (checked 2026-12-19). This is a principle reference only; do not copy its layout, typography, branding or assets.

### Decision

- Replace the plain ticker with an `EFFECTS` header and an `HFlowContainer` status rail. Left-align the rail so it does not cross the Dealer/table center stage. For viewport widths ≤720px cap it at 280px; on wider displays cap it at min(520px, usable viewport width − 32px). Measure each label at the current accessibility text scale and clamp chips to 72–144px. Pack a width-driven visible count into at most two rows, with an eight-chip ceiling, and reserve a `N MORE` button whenever effects are omitted. The button opens a compact touch-friendly overlay listing every omitted effect; tooltips are supplemental, not the only way to read overflow.
- Each chip uses a marker and text as well as a semantic tone: `+` for beneficial, `!` for harmful, `•` for neutral. Default unknown effects to neutral. Use a maximum of two rows in the main HUD; truncate long visible labels with an ellipsis while preserving the full text in the overlay/tooltip. Show a `CLEAR` chip when no effects are active.
- Keep the main rail visually secondary: small uppercase `EFFECTS` header, compact 12px labels, modest spacing, restrained charcoal/plum panels, antique-gold outline for beneficial state, deep crimson only for harmful state, and parchment text. Do not use color as the sole signal.
- Shift the table felt from green to deep plum-charcoal `#1B151F` (Godot `Color("#1B151F")`), roughness 0.92 and metallic 0.02. Preserve the existing gold rim, stage details and lighting; do not add a texture/shader in this task.
- No external image/icon assets are needed. Build chips from native Godot controls and text markers so the result stays original, free, and easy to maintain.

### Alternatives and trade-offs

- Rejected: another single-line ticker (still hard to scan); icon-only dots (ambiguous); color-only buff/debuff coding (poor accessibility); placing every effect permanently on screen (clutter); tooltip-only overflow (not reliable on touch); pure black felt (risks losing table depth); new procedural shader/texture (unnecessary scope and Android rendering risk).
- The overflow overlay adds a small interaction path, but keeps the main HUD height bounded and makes the complete state readable on touch.
- The felt color is intentionally a proposal until the exact Android screenshot is reviewed. If table edges, cards or Dealer contrast are crushed, adjust toward a lighter plum-charcoal or revert only the felt material.

### Revisit triggers

- Revisit chip count/spacing if more than two rows or clipping appears at 640×360 (100%/130% text scale), 1280×720, 1600×720 or 1920×720; if the overlay obscures the hand/actions; if text is not readable at 2400×1080 screenshot scale; or if the table becomes too dark under Android lighting.
- Final acceptance requires automated layout tests, Android emulator screenshot review, and separate physical-device touch/safe-area review.

### Responsive-width refinement — 19 December 2026

- Fixed-count-only visibility was rejected because a fixed eight chips can crowd or clip a compact phone rail even if a two-row assertion passes. The implementation now measures the current text width, clamps each chip to 72–144px, caps the rail at 520px/usable safe viewport width, packs at most eight visible chips into two rows, and reserves the accurate N MORE button for omitted effects.
- At 640×360, 100% and 130% text-scale checks cover rail containment, two-row limit, overlay containment, and scaled overflow text. The 1280×720/1600×720/1920×720 tests retain no-scroll and no-clipping checks.
- Trade-off: a narrow display may show fewer visible effects, but every omitted label remains accessible in the overlay. This is preferable to reducing touch targets or forcing a third row.
- Status: source/test changes are committed on ui006-effects-table; CI and screenshot review remain pending. Rebase/port after UI-005 and QA-019 release gates.


### UI-006 eight-chip capacity packing correction — 19 December 2026

- Review found that the maximum-visible branch tested eight chips only when total effect count was eight or fewer. For larger effect sets, it began at seven and could unnecessarily hide a chip even when eight chips plus N MORE fit.
- The helper now tests the eight-chip ceiling with the overflow button included, then falls back only if the measured widths exceed the two-row budget.
- Regression: twelve 72px chips in a 434px rail must yield eight visible chips and a reserved N MORE button.
- Status: code/test committed on ui006-effects-table; exact-head CI pending. Port/rebase after UI-005 and QA-019 release gates.


### External HUD research applied to UI-006 — 19 December 2026

- Airogel's mobile HUD guide recommends a compact top status band, a separate short-lived prompt band, a clear center, and flow-based panels to avoid overlap as text grows. Requiem applies those principles to its landscape table: effects remain in a top strip, the central table/Dealer/hands stay visually dominant, and the chip rail uses HFlow measurement rather than fixed character-count placement. Source: https://docs.airogeledit.org/docs/mobile-hud.
- The AEVI/ONCE accessibility white paper lists HUD customisation for scale, background, colour and flicker. Requiem's UI-006 work preserves text scaling, shape/text markers and reduced-motion behavior; color customization remains tied to the existing appearance system. Source: https://www.aevi.org.es/web/wp-content/uploads/2023/09/White-Paper-on-Accesibility.pdf#page=73.
- The external sources inform principles only; no existing game's layout or artwork is copied.


### UI-006 palette contrast thresholds — 19 December 2026

- Added runtime-palette contrast regression using Godot Color.srgb_to_linear() and relative luminance.
- Require at least 7:1 for label text against chip fill and 4.5:1 for the semantic marker against fill; this preserves readable text and marker distinction in all three categories.
- Current hex palette calculations: beneficial 13.86:1 text / 8.46:1 marker; harmful 14.70:1 text / 6.82:1 marker; neutral 13.32:1 text / 9.63:1 marker.
- The marker glyph remains +, !, or •, so category recognition is not color-only.
- Exact-head Godot test still pending; static ratios do not replace runtime screenshot review.


### UI-006 compact center-stage clearance — 19 December 2026

- The UI-005 emulator screenshot shows the centered plain effects ticker crossing the Dealer head/upper-body stage. The replacement chip rail must keep the central stage clear.
- Decision: left-align the rail. At widths ≤720px, cap it at 280px; above 720px, cap it at min(520px, usable width − 32px). At 640×360 the 280px rail ends before the 320px center line, leaving the Dealer visible.
- The overflow overlay is intentionally centered only when the player taps N MORE; it is transient and dismissible.
- Regression checks compact rail bounds/left alignment/center clearance at 640×360 at 100% and 130% text scale.


### UI-006 compact rail versus Dealer shoulder — 19 December 2026

- The 280px compact rail ends before the viewport center, but the stronger requirement is that it must not cover the Dealer's actual projected left shoulder.
- Added a live-camera projection assertion at 640×360: rail end must be at least 4 logical pixels left of the Dealer left-shoulder point. The rail remains left-aligned and ≤280px; the expanded N MORE overlay is intentionally transient.
- Commit 129822ac9d31ac7b5a2275aa889dc4e0769b1270; exact-head CI pending.
