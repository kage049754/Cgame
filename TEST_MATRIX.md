# Test Matrix — BLACKJACK REQUIEM

Use this matrix to distinguish automated checks from actual platform/runtime validation. Update evidence only after inspecting the result.

## Current verification matrix — 19 December 2026

This table supersedes stale Open labels in older chronological evidence notes below. “Pass” always names its scope; player validation remains a separate gate.

| Area | Automated / CI | Android emulator | Physical Android | Windows headless | Windows interactive |
| --- | --- | --- | --- | --- | --- |
| Import / startup | **Pass — Run #644**, Godot 4.4.1 import | **Pass** — five preview paths reached scene-ready | Open | **Pass** — main scene startup/shutdown | Open |
| Core blackjack / combat | **Pass — Run #644** rule/system suites and game-flow | Menu/scene startup only; full play not tested | Open | Main scene only | Open |
| Survival / Dungeon flow | **Pass — Run #644** simulated game-flow coverage, route/reward tests | Full player-driven mode progression not tested | Open | Full gameplay not tested | Open |
| Save / Continue / recovery | **Pass — automated save/recovery suites** | Force-stop/relaunch play path not accepted as player test | Open | Headless only | Open |
| Touch / keyboard / controller | Partial automated coverage | App installs and renders; touch-driven gameplay not exercised | Open | N/A | Open |
| Safe areas / aspect ratios | Geometry/layout tests pass | One 2400×1080 landscape preview inspected | Open | Window resizing not tested | Open |
| Audio / settings | **Pass — AudioDirector 4 suites**, state/mute/teardown tests | Startup only; no human listening | Open | Graceful audio shutdown | Open |
| Accessibility | **Pass — settings/accessibility suites** | No human touch/focus audit | Open | No interactive focus audit | Open |
| Performance / memory | Parser tests and Run #608 telemetry checks | Run #644 startup samples only; diagnostic, not sustained FPS | Open | No interactive profile | Open |
| Card art / opponent presentation | **Pass — card-art/opponent visual/scene suites** | Five screenshots inspected; art remains prototype-quality | Readability review open | Headless resource load only | Human art review open |
| Package / export integrity | **Pass — Run #644** APK signatures/package and Windows export checks | ARM64 + x86_64 APK exported; archive integrity passed | Actual installation open | Windows x64 archive integrity passed | Actual user launch/gameplay open |
| Long-session / stability | Automated shutdown/leak checks pass | Five short smoke sessions; no soak test | Open | 2.16 s headless smoke only | Open |

### Run #644 — current Android startup diagnostic sample

Scope: Android 14 / API 34 x86_64 CI emulator, landscape, density 420. These values are startup capture windows only. Each path yielded 7–8 frame samples and must not be interpreted as steady-state FPS or used to create a release budget.

| Smoke path | Launch→ready ms | PSS KB | RSS KB | Frames | p50 ms | p95 ms | Max ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | 8,982 | 192,043 | 302,596 | 8 | 476.606 | 837.962 | 837.962 |
| Card art | 11,275 | 197,548 | 308,124 | 8 | 467.140 | 734.753 | 734.753 |
| Dealer | 13,501 | 195,924 | 306,408 | 8 | 419.185 | 783.538 | 783.538 |
| Shark | 10,975 | 196,026 | 306,504 | 8 | 385.441 | 850.321 | 850.321 |
| Reaper | 11,231 | 196,048 | 306,516 | 7 | 630.421 | 1,001.808 | 1,001.808 |

**Interpretation:** startup frame capture is sparse and affected by initialization/emulator renderer behaviour. It highlights a need for sustained on-device profiling; it does not prove a specific FPS or gameplay performance defect. Do not invent performance budgets from these values.

### UX-015 regression added — verification pending
- Source branch `godhood-roadmap-refresh`: Continue Run is now inserted immediately after class selection and before Survival/Dungeon actions when a valid saved run exists.
- The full game-flow test asserts the button's parent/order as well as its visibility. Exact-head CI is pending. Physical Android reachability and Windows interactive menu use remain open.

### Run #644 evidence
- Source SHA `7905a9f7487005294bfb0a6b5c25fd471015b713`; Run #644 [50338455638](https://github.com/kage049754/Cgame/actions/runs/50338455638) passed all three jobs; PR #23 merged to main as `481b9c5c30095edc92cad480561679bdc4691193`.
- Main test/export job `155284370172`; Android emulator job `155287562440`; Windows runtime job `155287562811`.
- Android runtime evidence artifact `17244794287` contains five screenshots, app logcats, package/activity/readiness and runtime metrics. Five app-scoped logs were checked; no fatal/script/ANR/leak markers found.
- Windows runtime evidence artifact `17246870170`: main scene loaded, graceful audio shutdown, exit code 0, duration 2.16 seconds. This is headless-only.
- Android export artifacts: debug `17246815115`, emulator x86_64 `17245463819`; Windows x64 `17245492186`. Preview APKs: card art `17245092780`, Dealer `17245817914`, Shark `17244339538`, Reaper `17246232127`.
- Post-merge main workflow Run #645 [50340870744](https://github.com/kage049754/Cgame/actions/runs/50340870744) was still running at snapshot time; inspect it before claiming the merge commit's post-merge validation complete.




### Exact-main post-merge validation — Run #645
- Main source SHA `481b9c5c30095edc92cad480561679bdc4691193`; [Run #645](https://github.com/kage049754/Cgame/actions/runs/50340870744) completed successfully with all three jobs: main import/tests/exports `155292774198`, Windows runtime `155295922099`, Android emulator runtime `155295922269`.
- Main log confirms `AUDIO DIRECTOR TESTS: PASS (4 suites)`, full game-flow pass and Android APK v1/v2/v3 signing. Android five-path evidence artifact `17246193782`: all normal/card-art/Dealer/Shark/Reaper packages installed, scene-ready markers appeared, app PID remained stable after screenshot, and app-scoped logs had no fatal/script/ANR/leak markers. Each screenshot is 2400×1080.
- Windows runtime artifact `17246956431`: main scene loaded, graceful audio shutdown, exit code 0, 2.13 seconds. Windows archive `17246907661` passed ZIP integrity and contains a PE32+ x64 executable.
- Android debug archive `17247650339` and inner APK both pass ZIP integrity; package manifest and required ARM64 Godot/C++ libraries are present. CI signature verification passed v1/v2/v3.
- Scope remains emulator smoke + Windows headless startup. It does not validate physical-device gameplay or interactive desktop play.

### QA-016 — Staged save replacement
- **Exact test commit:** `bf45ed79a14f01b20d8b42cf848b333fd231ce7a`; Run #648 / `50342549750` was cancelled after subsequent documentation commits superseded its head; Run #651 / `50343124741` was queued on an intermediate documentation head and will be superseded by this final documentation refresh. The final PR head must pass its full save and platform jobs before QA-016 is verified. See AGENT_TASKS.md for source/test commit references.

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
