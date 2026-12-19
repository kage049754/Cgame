# Test Matrix — BLACKJACK REQUIEM

Use this matrix to distinguish automated checks from actual platform/runtime validation. Update evidence only after inspecting the result.

| Area | Automated / CI coverage | Android emulator | Physical Android | Windows headless | Windows interactive |
|---|---|---|---|---|---|
| Import / startup | Record workflow and commit | Open | Open | Open | Open |
| Core blackjack / combat | Record suite and run | Open | Open | Open | Open |
| Survival / Dungeon flow | Exact-head Run 50438890963 on e028e69 passed all game-flow assertions, including Survival/Dungeon routing, split resume, save/continue and responsive layout | Emulator launch/capture passed; rendered flow not manually inspected | Open | Headless launch passed | Open |
| Save / continue / recovery | Exact-head Run 50438890963 passed active-run store tests and marker-gated Windows save/replace/Continue smoke | QA-021 Android default-path save/replace/Continue smoke is implemented in the active worktree; exact-head CI/runtime evidence pending. Separate PR #34 Run 50444962279 reports success, but its artifact `17292711183` returned EOF and is not independently inspected | Open | Save/replace/Continue marker passed on Run 50438890963; payload not inspected | Open |
| Touch / keyboard / controller | Automated where practical | Open | Open | Open | Open |
| Safe areas / aspect ratios | Geometry tests | Open | Open | N/A | Open |
| Audio / settings | Record integration tests | Open | Open | Open | Open |
| Accessibility | Record settings tests | Open | Open | Open | Open |
| Performance / memory | Run #608 emulator telemetry; raw/summary matched | Emulator-only baseline recorded (API 34 x86_64) | Open | Open | Open |
| Card-art / court portraits | Run #607 card-art suite; 12 unique J/Q/K SVG mappings; 256×320 imports; gallery screenshot | Emulator gallery inspected (Run #607) | Open | Headless load | Open |
| Class-selector icon artwork | ART-015: XML/dimension/source-render review; game-flow verifies all three menu icons load | Post-change normal-menu screenshot pending | Open | CI headless/game-flow pending | Open |
| Package / export integrity | Record artifact and checks | APK checks | APK checks | Export checks | Export checks |
| Long-session / stability | Automated soak where practical | Open | Open | Open | Open |

## QA-016 — Active-run save replacement and restore-state integrity

- **Scope:** staged same-directory replacement, readback validation, invalid-replacement preservation, temporary-file cleanup, card identity/duplicate rejection, split-state validation and split-hand resume/advance.
- **Source state:** staged-save/card integrity/split-resume implementation and regressions are present at tested branch SHA `e028e69165c69ca1a9eb8134b49d526bef209490` on `arena/899f04b2-cgame`.
- **Static checks:** GDScript parser checks passed for `scripts/active_run_store.gd`, `scripts/main.gd`, `tests/test_active_run_store.gd`, and `tests/test_game_flow.gd`; `git diff --check` passed.
- **Engine / platform evidence:** Exact-head Run `50438890963` passed all tests/exports on `e028e69`, plus Windows marker-gated save/replace/Continue and Android emulator install/launch/capture. Artifacts include Android runtime evidence `17289427482`, Windows runtime evidence `17289991171`, and diagnostics `17289462797`; payloads are not inspected. Physical storage interruption and Android replacement remain separate.
- **Status:** In progress. Automated gates passed on exact source; keep evidence-payload review and platform-specific replacement/durability semantics open.

### Current QA-017 safety follow-up — 19 December 2026

- Runtime smoke preflight now refuses to run when `user://active_run.json` or its `.tmp` sibling exists; it no longer deletes the default save before startup.
- Added `ActiveRunStore.has_run_artifacts()` and regression cases for an empty slot, existing primary file, existing staged file, and content preservation.
- Exact-head Run `50438890963` on `e028e69` passed active-run/game-flow tests, Android and Windows exports, Android emulator install/launch/capture, and the marker-gated Windows runtime smoke; all three jobs succeeded.
- Artifact payload/log inspection is not claimed. Keep QA-017 In progress for evidence review and distinguish emulator/Windows CI from physical-device, process-restart, Android replacement and durability acceptance.

## QA-021 — Android active-run save/replace/Continue runtime smoke (in progress)

- **Scope:** Use an Android x86_64 export with `--blackjack-runtime-smoke` to create a default-path Survival save, Continue/restore it, replace its existing snapshot with distinguishable state, Continue/restore the replacement, delete the artifacts created by the smoke, and verify graceful AudioDirector shutdown and Android process exit.
- **Safety boundary:** The app refuses to run if the default save or staged `.tmp` exists. `pm clear` is used only by the disposable emulator harness after install; never clear a user's device data. This test does not simulate storage interruption or guarantee power-loss durability.
- **Implementation state:** Added in the current Arena worktree at local HEAD `481b9c5c30095edc92cad480561679bdc4691193` (uncommitted); static `gdparse`, YAML, Bash, preset/wiring and whitespace checks pass; adb mock confirms non-emulator targets are rejected before app-data clearing. Godot engine execution and exact-head CI are pending.
- **External comparison only:** PR #34 on `android-only-release`, Run `50444962279`, reports the smoke and Android job passed at head `dbaf3bfc040fbd84bd1dd439d6b1224b382cdb5c`. Its runtime artifact `17292711183` was not inspectable here (EOF); do not count it as verification of this Arena worktree.
- **Acceptance evidence required:** Exact-source import/test/game-flow; APK package/signature/x86_64 ABI/ZIP; Android runtime log with save, cleanup, and post-shutdown markers, no fatal/Godot/script/ANR diagnostics, and process exit; preserve Windows runtime regression. Inspect artifact payloads where available. Physical-device, process-restart, and power-loss tests remain separately open.
- **Status:** In progress; no Android save replacement claim yet.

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


## ART-015 — Class-selector icon polish (verification pending)

- Only the existing Dealer, Knight and Rogue SVGs are in scope. Verify each remains valid XML at 128×128 with unchanged `viewBox`; source renders have been visually inspected at native and enlarged size.
- Godot 4.4.1 import and the existing game-flow assertion for all three assigned OptionButton icons must pass.
- Require exact-commit Android normal-menu screenshot/runtime review and Windows headless result before task completion. Physical-device and human usability review remain open.


## QA-017 — Windows exported-host active-run save smoke

- **Scenario:** Run the existing `--blackjack-runtime-smoke` entry point in the exported Windows executable. Start a Survival run, save to the production default `user://` path, reload via Continue Run, replace the existing save with a different health value, and continue again to verify the replacement is what restores.
- **Acceptance marker:** The process must emit `ACTIVE_RUN_RUNTIME_SMOKE: PASS` only after every assertion. The Windows workflow fails if the marker is absent, the process exits nonzero, or fatal/leak diagnostics appear.
- **Limitations:** This tests Windows host semantics in CI, not interactive UI usability, Android rename semantics, power-loss durability, or a physical device. Inspect the exact-run log/artifact before declaring the runtime evidence reviewed.
- **Status:** Branch Run [50359391195](https://github.com/kage049754/Cgame/actions/runs/50359391195) passed; Windows job enforces the success marker. ChatGPT inspected artifact `17254137990` and reports ZIP/log checks passed. Treat as branch-only evidence; it used the old direct-rename ActiveRunStore and does not verify current main. Mainline smoke port remains with ChatGPT. Android and durability gates remain open.
