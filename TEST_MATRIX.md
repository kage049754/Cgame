# Test Matrix — BLACKJACK REQUIEM

Use this matrix to distinguish automated checks from actual platform/runtime validation. Update evidence only after inspecting the result.

| Area | Automated / CI coverage | Android emulator | Physical Android | Windows headless | Windows interactive |
|---|---|---|---|---|---|
| Import / startup | Record workflow and commit | Open | Open | Open | Open |
| Core blackjack / combat | Record suite and run | Open | Open | Open | Open |
| Survival / Dungeon flow | Record game-flow evidence | Open | Open | Open | Open |
| Save / continue / recovery | QA-016 suites and QA-017 default-path app smoke passed in Run #745; Windows store suite passed 10 suites | Five-path emulator install/launch smoke passed; emulator interaction with real save/continue remains unclaimed | Open | QA-017 exported-app save/replace/Continue passed in Run #745 | Open |
| Touch / keyboard / controller | Automated where practical | Open | Open | Open | Open |
| Safe areas / aspect ratios | Geometry tests | Open | Open | N/A | Open |
| Audio / settings | Record integration tests | Open | Open | Open | Open |
| Accessibility | Record settings tests | Open | Open | Open | Open |
| Performance / memory | Run #608 emulator telemetry; raw/summary matched | Emulator-only baseline recorded (API 34 x86_64) | Open | Open | Open |
| Card-art / court portraits | Run #607 card-art suite; 12 unique J/Q/K SVG mappings; 256×320 imports; gallery screenshot | Emulator gallery inspected (Run #607) | Open | Headless load | Open |
| Package / export integrity | Record artifact and checks | APK checks | APK checks | Export checks | Export checks |
| Long-session / stability | Automated soak where practical | Open | Open | Open | Open |

## Evidence record template
- **Date / commit / game version:**
- **Platform / device / OS / hardware:**
- **Workflow, job, artifact, or manual test reference:**
- **Test scenario and steps:**
- **Measured results:** FPS/frame time, memory, loading, package size, battery/thermal observations when available.
- **Pass / fail / blocked:**
- **Defects filed:**
- **Tester and limitations:**

Do not invent target performance budgets. Establish provisional targets only with an explicit rationale, then replace them with measured device results. Emulator evidence never substitutes for physical-device evidence. Windows headless startup never substitutes for interactive gameplay.


## ART-012-R1 evidence — 18 December 2026
- **Commit / workflow:** `affc20d8f9f5e1f59354fc34a311aa58a151a33e`, Run #607 (`50238592927`). Main build/export, Windows runtime and Android emulator jobs all passed.
- **Android artifacts:** debug `17201052067`, x86_64 `17201210975`, card-art preview `17201540835`; five emulator smoke paths passed. Runtime evidence `17201875235` contains 2400×1080 screenshots; the court portrait gallery was inspected.
- **Windows:** executable artifact `17201615774`; headless runtime evidence `17201550930`, exit 0, 2.09 seconds.
- **Limitations:** Android emulator is not physical-device validation; Windows headless is not interactive gameplay. Both remain open.


## AND-012 emulator telemetry baseline — Run #608
**Scope:** Android 14 / API 34 x86_64 CI emulator (`emu64x`), 1080×2400, density 420, landscape. These are emulator-only diagnostic samples, not physical-device measurements or release performance budgets.

| Smoke path | PSS KB | RSS KB | Launch→ready ms | Frames | p50 ms | p95 ms | Max ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Normal | 189135 | 299312 | 6605 | 8 | 300.136 | 556.077 | 556.077 |
| Card art | 195755 | 306036 | 8551 | 7 | 395.681 | 568.826 | 568.826 |
| Dealer | 192365 | 302404 | 8744 | 9 | 333.463 | 639.430 | 639.430 |
| Shark | 193438 | 303468 | 8918 | 7 | 399.888 | 573.440 | 573.440 |
| Reaper | 192782 | 302804 | 8900 | 7 | 286.002 | 700.290 | 700.290 |

- Evidence artifact `17200998500` ZIP integrity passed. Raw memory, launch timing and gfxinfo frame samples were independently compared against each `runtime-metrics.json`; all matched.
- Seven parser tests passed. Five Android emulator smoke paths and Windows headless runtime passed.
- Frame sample counts (7–9) cover only the startup capture window; do not infer sustained FPS or set budgets from these values. Physical Android remains open.

## Combined-branch verification gate — pending
- Run #611 was green but is not accepted as clean because the card-art log contained an ObjectDB audio playback leak. The new CI step now rejects this condition; verify a fresh run on the fix commit.
- AUD-002 source evidence Run #568 is isolated branch evidence only. The combined branch must regenerate six WAVs twice with identical SHA-256 manifests and pass the AudioDirector/game-flow suites.
- Keep Android emulator evidence separate from physical-device validation; keep Windows headless startup separate from interactive gameplay/audio listening.


## ART-012-ANIM verification gate — pending
- Game-flow assertions cover alternating initial tilt, active tween, cancellation on removal, neutral settle, active dealer reveal tween, fully face-up reveal completion, and reduced-motion immediate entrance/reveal.
- Combined CI must show no Godot ERROR/SCRIPT ERROR/ObjectDB leak/target-freed warnings. Android emulator and Windows headless checks remain separate from physical-device and interactive desktop validation.


## ART-013 — Opponent PBR surface shader integration gate
- Verify all imported opponent core and Reaper weapon surfaces receive cached ShaderMaterial overrides with the expected per-opponent palettes.
- Verify shared spatial shader compiles, UV vertex format is present, and no MTL fallback remains on covered surfaces.
- Inspect Dealer/Shark/Reaper Android preview screenshots for palette identity, visible silhouette, emission clipping, and first-use shader-cache behavior. Keep physical-device profiling open.


## AND-013 — gfxinfo timestamp validity regression
- Parser must validate FrameCompleted against SwapBuffers (fallback IntendedVsync if absent) before calculating frame duration percentiles.
- Exact Run #618 Shark outlier row is a required regression fixture; report invalid sample count/reason separately from valid frame count and p50/p95/max.
- The 60-second threshold is solely a clock-domain sanity check, not a device performance budget. Do not discard ordinary slow frames.
- Verify all five Android runtime summaries on Run #619 and inspect raw rows, including the Shark case.


## AND-013 — gfxinfo timestamp validity regression
- **Run #623 (`50271032337`) passed:** all 8 parser unit tests, including exact malformed-row fixture; five emulator runtime summaries report valid frame counts and invalid sample counts/reasons.
- Invalid sample totals by path: normal 0, card-art 0, Dealer 0, Shark 0, Reaper 1 (`invalid_or_reversed_vsync`). No mixed-clock outlier recurred in these five runs.
- Five emulator paths passed install/launch/scene-ready/resumed-activity/PID-after-screenshot/no-ANR checks. Emulator only; frame samples (7–8 per path) are startup diagnostics, not performance benchmarks.
- Windows headless runtime passed, exit code 0; interactive desktop testing remains open.


## ART-014 — opponent arena environment regression (pending)
- Every opponent must include a grounded CylinderMesh arena floor with shadow casting disabled and an outer trim ring.
- Dealer clockwork arch/columns, Shark pressure gate/reef pylons, and Reaper crypt pillars/obelisk/lintel must exist as named meshes behind the opponent (`z < -1`), with at least five arena meshes total.
- Switching opponents must remove previous arena architecture; existing ring, accent-light, shader palette and rig tests remain intact.
- CI must pass full opponent/game-flow/card/audio suites, Android five-path install/launch/screenshot/no-ANR checks, and Windows headless runtime. Inspect all three opponent screenshots for clipping and readability; CI screenshots do not replace human art review or physical-device profiling.

## QA-016 — Active-run save integrity regression
- Automated save-store coverage must verify staged write/readback, overwrite of an existing save, invalid replacement preserving the prior valid snapshot, stale `.tmp` cleanup, missing-primary `.bak` recovery, corrupt-primary `.bak` recovery and backup cleanup after successful replacement.
- Run the save suite and full game-flow on the exact main commit. Inspect Android emulator install/launch and Windows headless runtime separately; verify Android/Windows package artifacts from that same successful workflow.
- **Status:** Verified for the current source/workflow tree in Run #730; physical storage interruption/power-loss and physical-device validation remain open. Physical storage interruption, abrupt process termination on a real device, and power-loss durability remain open. Godot `FileAccess.flush()` is not represented as a hardware fsync guarantee.


## QA-016 verification record — Run #730

- **Tested source commit:** c9dc11eae7206515e7dac64262080d2a34ad1dd0; current main HEAD differs only by generated AI_ACTIVITY.md.
- **Main job:** all Godot import, rules, progression, active-run store, game-flow, visual, audio, and scene suites passed; Android ARM64/x86_64 and Windows exports passed.
- **Windows filesystem:** active-run store suite passed 10 suites; exported executable loaded the main scene and exited with code 0.
- **Android emulator:** API 34 / Android 14, landscape 2400×1080; main game and card-art/Dealer/Shark/Reaper preview packages all installed, launched, reached scene-ready markers, retained resumed activity, produced screenshots, and passed fatal-error/ANR checks.
- **Artifacts:** Android debug 17255275641; Android emulator runtime evidence 17254772140; Windows x64 17255475791; Windows runtime evidence 17254626484.
- **Measurements:** emulator launch-to-scene-ready 8.9–14.1 s; PSS approximately 191,922–198,473 KB. Only 6–7 frame samples per run, with invalid samples in some previews; no sustained FPS or physical-device performance conclusion.
- **Still open:** physical Android gameplay/performance, interactive Windows gameplay, physical storage interruption/power-loss durability, and human art/audio approval.


## QA-017 — Windows exported-app default-path save smoke (pending)

- **Scenario:** Run --blackjack-runtime-smoke in the exported Windows executable. Use ActiveRunStore.DEFAULT_PATH (user://active_run.json), show the menu and assert Continue Run is visible, restore the first snapshot, replace it with a distinct health value, show the menu again, and restore the replacement.
- **Success requirements:** No .tmp/.bak residue after successful replacement; cleanup the default save; emit ACTIVE_RUN_RUNTIME_SMOKE: PASS only after all assertions; exit nonzero on failure.
- **Workflow gate:** The Windows runtime job must require the marker and exit code 0 and reject fatal/script/resource-leak diagnostics.
- **Limitations:** Same-process app-level restore only; not process restart, interactive UI, Android device, or power-loss coverage.
- **Verification record — Run #745 (`50366971402`), source commit `7337f69e3004e954c09869d49e89806cb063780b`:** four-case preflight regression passed; all Godot suites and game-flow passed; Android/Windows exports passed; Windows runtime emitted `ACTIVE_RUN_RUNTIME_SMOKE: PASS`, exited 0, and Windows active-run store tests passed 10 suites. Android emulator five-path install/launch/screenshot/PID/no-fatal/no-ANR checks passed. Artifacts: Android debug `17258481907`, Android emulator runtime evidence `17257913081`, Windows x64 `17258921467`, Windows runtime evidence `17258980831`. APK v1/v2/v3 signing verification and ZIP integrity checks passed.
- **Status:** Verified for automated and CI runtime scope. Same-process Windows save/replace/Continue only; process restart, physical storage interruption/power loss, interactive Windows gameplay, and physical Android gameplay remain open.


## Android-only platform matrix (19 December 2026)

| Area | Required evidence | Status rule |
|---|---|---|
| Godot source/import and rules | Headless import plus all engine/rules/game-flow/save tests | Must pass on exact release SHA |
| Android ARM64 package | APK ZIP integrity, package ID, signature, ARM64 libraries | Must pass; release APK |
| Android emulator package | x86_64 APK integrity and package checks | Must pass |
| Emulator runtime | Install, launch, process survival, logcat, gameplay markers and screenshots | Must pass; emulator only |
| Physical Android | Install, launch, touch play, lifecycle, visual/performance review | Separate mandatory release sign-off; never infer from emulator |
| Windows | No supported package or runtime | Out of scope |
