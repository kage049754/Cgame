# Test Matrix — BLACKJACK REQUIEM

Use this matrix to distinguish automated checks from actual platform/runtime validation. Update evidence only after inspecting the result.

| Area | Automated / CI coverage | Android emulator | Physical Android | Windows headless | Windows interactive |
|---|---|---|---|---|---|
| Import / startup | Record workflow and commit | Open | Open | Open | Open |
| Core blackjack / combat | Record suite and run | Open | Open | Open | Open |
| Survival / Dungeon flow | Record game-flow evidence | Open | Open | Open | Open |
| Save / continue / recovery | Record tests and corruption cases | Open | Open | Open | Open |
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


## ART-014 — opponent arena environment regression (verified)
- Every opponent includes a grounded bounded arena platform, rear backdrop, and distinct readable architecture: Dealer clockwork arch/brass columns; Shark cyan pressure gate/reef pylons; Reaper crypt pillars/crimson obelisk/lintel.
- Backdrop must be visible, behind the architecture and palette-emissive; mesh count cap 11. Switching opponents removes prior arena architecture; existing rig/shader/ring tests remain intact.
- Run #637 (`50332434573`) passed all main, Android five-path and Windows runtime jobs. Dealer/Shark/Reaper 2400×1080 screenshots were independently inspected and show the distinct silhouettes without covering the models. Physical device and human review remain open.

## AUD-003 — state-aware ambience regression (pending)
- CI must run `tools/generate_ambience.py` twice and compare SHA-256 manifests for seven generated state loops.
- Verify each WAV RIFF/WAVE mono 22050-Hz 16-bit PCM, 7.9–8.1-second duration, peak 0.14–0.17, RMS 0.035–0.08, mean/DC offset <=0.01 and endpoint difference <=8 PCM units; all seven PCM buffers must be distinct.
- AudioDirector must cache all seven loops and configure forward loop bounds; `set_music_state` must crossfade matching ambience. Verify interruption replacement, independent ambience mute/re-enable, latest-state restoration and graceful release of both Ambience-bus players.
- Full import, all audio/game-flow tests, Android five-path install/scene-ready/no-ANR runtime and Windows headless runtime are required. Human mastering and physical speaker/mix review remain open.


## AUD-003 test implementation status
- Added deterministic generator/CI hash checks and Godot resource assertions for all seven states, WAV format/duration, peak/RMS/DC offset, loop seam, distinct PCM, import format and forward loop bounds.
- Added AudioDirector tests for bus routing, state crossfade, mute/re-enable, interrupted transitions, repeated music-state resynchronization and shutdown of both Ambience players.
- Exact-head CI and Android/Windows runtime evidence are pending; human mix/physical speaker review remains open.

- Game-flow must verify active non-Reaper hands select `table` ambience, resolved hands/intermissions return to `survival`/`dungeon`, Reaper remains on `boss`, and Continue Run restores both music and context-specific ambience (active hand, route/reward/intermission) for Survival and Dungeon.


## AUD-003 — failure regression gate
- Run #640 pre-fix failed to parse `tests/test_game_flow.gd` because its test-only use of `EncounterDirectorScript` lacked a local preload. Commit `5caa26afb5c515fe05f98306903edaa606e29243` adds that preload; no test assertions were weakened.
- Corrected-head full Godot import/audio/game-flow, Android five-path smoke and Windows headless runtime are required before marking AUD-003 verified.


## AUD-003 corrected-head regression
- Test script must locally preload `EncounterDirectorScript`; verify the final Dungeon encounter resolves to `THE REAPER` before asserting boss ambience dispatch. Corrected-head full CI, five Android emulator paths and Windows headless runtime are pending.
