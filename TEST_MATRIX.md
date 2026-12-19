# Test Matrix — BLACKJACK REQUIEM

Use this matrix to distinguish automated checks from actual Android runtime validation. Update evidence only after inspecting the result.

| Area | Automated / CI coverage | Android emulator | Physical Android | Status |
|---|---|---|---|---|
| Import / startup | Godot headless import and scene-ready tests | Install, launch, process survival and scene-ready marker | Open | In progress |
| Core blackjack / combat | Rules, effects, class, progression and game-flow suites | Deterministic gameplay HUD and normal launch paths | Open | In progress |
| Survival / Dungeon flow | Full game-flow and Dungeon route suites | Emulator gameplay path; inspect both modes | Open | In progress |
| Save / continue / recovery | ActiveRunStore suite; QA-019 Android default-path app smoke pending | QA-019 must verify save, replacement, Continue Run and cleanup | Open | In progress |
| Touch / keyboard / controller | Layout and input tests where practical | Android touch targets, thumb reach and supported input paths | Open | Open |
| Safe areas / aspect ratios | Geometry and safe-area tests | Landscape phone plus tablet/large-aspect screenshot checks | Open | In progress |
| Audio / settings | AudioDirector, state-routing and settings tests | Emulator playback/state checks; listening review remains open | Open | In progress |
| Accessibility | Accessibility settings and touch-target tests | Android text scaling, contrast, reduced motion and navigation | Open | Open |
| Performance / memory | Android runtime telemetry parser and diagnostic summaries | Emulator-only baseline; not a physical-device budget | Open | Open |
| Card art / court portraits | Card-art suite; unique J/Q/K mappings and import checks | Emulator gallery screenshot review | Open | In progress |
| Package / export integrity | Android ARM64 and x86_64 APK structure, signature, ABI and ZIP checks | Install the x86_64 APK | Install ARM64 APK separately | In progress |
| Long-session / stability | Automated soak where practical | Emulator lifecycle and stability checks | Open | Open |

**Platform scope:** Android only. Any Windows references in legacy evidence records below describe retired historical checks only; they are not active test, export, runtime, or release gates. QA-019 replaces the old Windows-only app-level save smoke with Android emulator coverage.

## Evidence record template
- **Date / commit / game version:**
- **Platform / device / OS / hardware:**
- **Workflow, job, artifact, or manual test reference:**
- **Test scenario and steps:**
- **Measured results:** FPS/frame time, memory, loading, package size, battery/thermal observations when available.
- **Pass / fail / blocked:**
- **Defects filed:**
- **Tester and limitations:**

Do not invent target performance budgets. Establish provisional targets only with an explicit rationale, then replace them with measured device results. Emulator evidence never substitutes for physical-device evidence.


## Archived historical record — ART-012-R1 evidence (18 December 2026; Windows checks retired)
- **Commit / workflow:** `affc20d8f9f5e1f59354fc34a311aa58a151a33e`, Run #607 (`50238592927`). Main build/export, Windows runtime and Android emulator jobs all passed.
- **Android artifacts:** debug `17201052067`, x86_64 `17201210975`, card-art preview `17201540835`; five emulator smoke paths passed. Runtime evidence `17201875235` contains 2400×1080 screenshots; the court portrait gallery was inspected.
- **Windows:** executable artifact `17201615774`; headless runtime evidence `17201550930`, exit 0, 2.09 seconds.
- **Limitations:** Android emulator is not physical-device validation; physical Android gameplay remains open. Windows headless/desktop validation is historical only and is not a release gate.


## Archived historical record — AND-012 emulator telemetry baseline — Run #608
**Scope:** Android 14 / API 34 x86_64 CI emulator (`emu64x`), 1080×2400, density 420, landscape. These are emulator-only diagnostic samples, not physical-device measurements or release performance budgets.

| Smoke path | PSS KB | RSS KB | Launch→ready ms | Frames | p50 ms | p95 ms | Max ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Normal | 189135 | 299312 | 6605 | 8 | 300.136 | 556.077 | 556.077 |
| Card art | 195755 | 306036 | 8551 | 7 | 395.681 | 568.826 | 568.826 |
| Dealer | 192365 | 302404 | 8744 | 9 | 333.463 | 639.430 | 639.430 |
| Shark | 193438 | 303468 | 8918 | 7 | 399.888 | 573.440 | 573.440 |
| Reaper | 192782 | 302804 | 8900 | 7 | 286.002 | 700.290 | 700.290 |

- Evidence artifact `17200998500` ZIP integrity passed. Raw memory, launch timing and gfxinfo frame samples were independently compared against each `runtime-metrics.json`; all matched.
- Seven parser tests passed. Five Android emulator smoke paths and the historical Windows headless runtime passed.
- Frame sample counts (7–9) cover only the startup capture window; do not infer sustained FPS or set budgets from these values. Physical Android remains open.

## Archived historical gate — combined-branch verification (superseded by Android-only matrix)
- Run #611 was green but is not accepted as clean because the card-art log contained an ObjectDB audio playback leak. The new CI step now rejects this condition; verify a fresh run on the fix commit.
- AUD-002 source evidence Run #568 is isolated branch evidence only. The combined branch must regenerate six WAVs twice with identical SHA-256 manifests and pass the AudioDirector/game-flow suites.
- Keep Android emulator evidence separate from physical-device validation and human audio/gameplay review.


## ART-012-ANIM verification gate — Android-only
- Game-flow assertions cover alternating initial tilt, active tween, cancellation on removal, neutral settle, active dealer reveal tween, fully face-up reveal completion, and reduced-motion immediate entrance/reveal.
- Combined Android CI must show no Godot ERROR/SCRIPT ERROR/ObjectDB leak/target-freed warnings. Emulator checks remain separate from physical-device validation.


## ART-013 — Opponent PBR surface shader integration gate
- Verify all imported opponent core and Reaper weapon surfaces receive cached ShaderMaterial overrides with the expected per-opponent palettes.
- Verify shared spatial shader compiles, UV vertex format is present, and no MTL fallback remains on covered surfaces.
- Inspect Dealer/Shark/Reaper Android preview screenshots for palette identity, visible silhouette, emission clipping, and first-use shader-cache behavior. Keep physical-device profiling open.


## AND-013 — gfxinfo timestamp validity regression (Android-only)
- Parser must validate FrameCompleted against SwapBuffers (fallback IntendedVsync if absent) before calculating frame duration percentiles.
- Exact Run #618 Shark outlier row is a required regression fixture; report invalid sample count/reason separately from valid frame count and p50/p95/max.
- The 60-second threshold is solely a clock-domain sanity check, not a device performance budget. Do not discard ordinary slow frames.
- Verify all five Android runtime summaries on Run #619 and inspect raw rows, including the Shark case.


## AND-013 — gfxinfo timestamp validity regression
- **Run #623 (`50271032337`) passed:** all 8 parser unit tests, including exact malformed-row fixture; five emulator runtime summaries report valid frame counts and invalid sample counts/reasons.
- Invalid sample totals by path: normal 0, card-art 0, Dealer 0, Shark 0, Reaper 1 (`invalid_or_reversed_vsync`). No mixed-clock outlier recurred in these five runs.
- Five emulator paths passed install/launch/scene-ready/resumed-activity/PID-after-screenshot/no-ANR checks. Emulator only; frame samples (7–8 per path) are startup diagnostics, not performance benchmarks.
- Historical Windows headless runtime passed, exit code 0; interactive desktop validation is retired and not a release gate.


## ART-014 — opponent arena environment regression (pending)
- Every opponent must include a grounded CylinderMesh arena floor with shadow casting disabled and an outer trim ring.
- Dealer clockwork arch/columns, Shark pressure gate/reef pylons, and Reaper crypt pillars/obelisk/lintel must exist as named meshes behind the opponent (`z < -1`), with at least five arena meshes total.
- Switching opponents must remove previous arena architecture; existing ring, accent-light, shader palette and rig tests remain intact.
- CI must pass full opponent/game-flow/card/audio suites and Android install/launch/screenshot/no-ANR checks. Inspect all three opponent screenshots for clipping and readability; CI screenshots do not replace human art review or physical-device profiling.

## QA-016 — Active-run save integrity regression (platform-neutral source coverage)
- Automated save-store coverage must verify staged write/readback, overwrite of an existing save, invalid replacement preserving the prior valid snapshot, stale `.tmp` cleanup, missing-primary `.bak` recovery, corrupt-primary `.bak` recovery and backup cleanup after successful replacement.
- Run the save suite and full game-flow on the exact Android release commit. Inspect Android emulator install/launch and verify Android package artifacts from that same successful workflow.
- **Status:** Verified for the current source/workflow tree in Run #730; physical storage interruption/power-loss and physical-device validation remain open. Physical storage interruption, abrupt process termination on a real device, and power-loss durability remain open. Godot `FileAccess.flush()` is not represented as a hardware fsync guarantee.


## Historical QA-016 verification record — Run #730 (Windows artifacts retired)

- **Tested source commit:** c9dc11eae7206515e7dac64262080d2a34ad1dd0; current main HEAD differs only by generated AI_ACTIVITY.md.
- **Main job:** all Godot import, rules, progression, active-run store, game-flow, visual, audio, and scene suites passed; Android ARM64/x86_64 and Windows exports passed.
- **Windows filesystem:** active-run store suite passed 10 suites; exported executable loaded the main scene and exited with code 0.
- **Android emulator:** API 34 / Android 14, landscape 2400×1080; main game and card-art/Dealer/Shark/Reaper preview packages all installed, launched, reached scene-ready markers, retained resumed activity, produced screenshots, and passed fatal-error/ANR checks.
- **Artifacts:** Android debug 17255275641; Android emulator runtime evidence 17254772140; Windows x64 17255475791; Windows runtime evidence 17254626484.
- **Measurements:** emulator launch-to-scene-ready 8.9–14.1 s; PSS approximately 191,922–198,473 KB. Only 6–7 frame samples per run, with invalid samples in some previews; no sustained FPS or physical-device performance conclusion.
- **Still open:** physical Android gameplay/performance, physical storage interruption/power-loss durability, and human art/audio approval. Interactive Windows gameplay is retired and not a release gate.


## Retired QA-017 — Windows exported-app default-path save smoke (historical only; not a release gate)

- **Scenario:** Run --blackjack-runtime-smoke in the exported Windows executable. Use ActiveRunStore.DEFAULT_PATH (user://active_run.json), show the menu and assert Continue Run is visible, restore the first snapshot, replace it with a distinct health value, show the menu again, and restore the replacement.
- **Success requirements:** No .tmp/.bak residue after successful replacement; cleanup the default save; emit ACTIVE_RUN_RUNTIME_SMOKE: PASS only after all assertions; exit nonzero on failure.
- **Workflow gate:** The Windows runtime job must require the marker and exit code 0 and reject fatal/script/resource-leak diagnostics.
- **Limitations:** Same-process app-level restore only; not process restart, interactive UI, Android device, or power-loss coverage.
- **Verification record — Run #745 (`50366971402`), source commit `7337f69e3004e954c09869d49e89806cb063780b`:** four-case preflight regression passed; all Godot suites and game-flow passed; Android/Windows exports passed; Windows runtime emitted `ACTIVE_RUN_RUNTIME_SMOKE: PASS`, exited 0, and Windows active-run store tests passed 10 suites. Android emulator five-path install/launch/screenshot/PID/no-fatal/no-ANR checks passed. Artifacts: Android debug `17258481907`, Android emulator runtime evidence `17257913081`, Windows x64 `17258921467`, Windows runtime evidence `17258980831`. APK v1/v2/v3 signing verification and ZIP integrity checks passed.
- **Status:** Historical verification only. Windows is retired and this result is not part of Android release acceptance. Android exported-app save/continue coverage is tracked by QA-019; physical storage interruption/power loss and physical Android gameplay remain open.


## Android-only platform matrix (19 December 2026)

| Area | Required evidence | Status rule |
|---|---|---|
| Godot source/import and rules | Headless import plus all engine/rules/game-flow/save tests | Must pass on exact release SHA |
| Android ARM64 package | APK ZIP integrity, package ID, signature, ARM64 libraries | Must pass; release APK |
| Android emulator package | x86_64 APK integrity and package checks | Must pass |
| Emulator runtime | Install, launch, process survival, logcat, gameplay markers and screenshots | Must pass; emulator only |
| Physical Android | Install, launch, touch play, lifecycle, visual/performance review | Separate mandatory release sign-off; never infer from emulator |
| Windows | No supported package or runtime | Out of scope |


## UI-REDESIGN-005 — Gameplay opponent visibility and responsive hand panels

- **Automated coverage:** `tests/test_game_flow.gd` asserts two distinct hand panels, responsive maximum width and horizontal centering, restrained panel fill/border alpha, visible opponent model, projected Dealer-face position above the dealer panel, five-card visual bounds, split-hand status/active-hand rendering, 1280×720 and 1920×720 landscape width behavior, and long effect/status text without vertical scrolling.
- **Required runtime evidence:** Exact-head Android 14/API 34 emulator gameplay screenshot at 2400×1080 (1600×720 logical). Visually confirm the Dealer face/upper silhouette is unobstructed, the table remains visible around the centered hand panels, and no header/effects/card/action overlap occurs.
- **Separate manual evidence:** Physical Android touch reachability, safe-area/cutout behavior and real-device performance remain open; emulator screenshot does not satisfy these checks.
- **Current status:** Merged into `android-only-release` as PR #33 commit `a417d0b508c86664ba32705d2a13e0fc463e04c3`; Run #811 (`50399722264`) is pending on base head `7b0d4bbd1c814d9beb6c0e95ef2d5d21737fdf1d`. Automated CI and exact screenshot review are pending; physical Android touch/safe-area checks remain manual.

## UI-REDESIGN-006 — semantic effect chips and dark-fantasy table felt

- **Automated coverage:** Empty effects produce a `CLEAR` chip; positive/harmful/neutral effects use `+`/`!`/`•` markers; measured chip widths remain 72–144px; the rail is left-aligned, capped at 280px at widths ≤720px and 520px/usable safe width on wider displays; visible count is width-driven with an eight-chip ceiling and accurate N MORE count; visible labels truncate while preserving full text; 48dp overflow/close controls open/close an overlay containing every omitted effect; 640×360 at 100% and 130% text scale verifies a left-aligned rail ≤280px ending before the 320px center line, two-row limit, rail/overlay containment, Dealer left-shoulder clearance and scaled overflow labels; 1280×720, 1600×720 and 1920×720 verify two-row/no-clipping/no-scroll behavior; table surface material uses the approved plum-charcoal range and roughness; actual palette text/fill contrast is at least 7:1 and marker/fill contrast at least 4.5:1 for beneficial, harmful and neutral states.
- **Required runtime evidence:** Android 14/API 34 emulator screenshot at 2400×1080. Inspect the table felt under actual lighting, gold rim and card contrast, chip legibility, overlay placement/touch size, no collision with Dealer/cards/actions, and no HUD overflow.
- **Separate manual evidence:** Physical Android tap/close behavior, safe-area/cutout placement, and sustained performance remain open; emulator screenshots do not satisfy these checks.
- **Current status:** Partial source implementation and regression tests are present on `ui006-effects-table`, including measured chip widths, dynamic two-row packing, overflow overlay, 640×360/130% scaling and palette contrast checks. Exact-head CI has not run; branch must be ported/rebased after UI-005 screenshot and QA-019 save gates pass.
- Compact effects rail overlap gate: at 640×360, left edge remains in the safe area, rail width ≤280px, rail end ≤301px and at least 4px before the Dealer's projected left shoulder.
