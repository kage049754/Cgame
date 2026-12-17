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
| Audio / settings | Six generated WAV checks; deterministic generator; AudioDirector cache/loop/crossfade/mute/shutdown tests (Run #568) | Five app launches pass; no speaker output/listening validation | Open — physical speaker/mix test | Headless graceful shutdown passes; no audible mix validation | Open — interactive audio/gameplay test |
| Accessibility | Record settings tests | Open | Open | Open | Open |
| Performance / memory | Record measured metrics | Open | Open | Open | Open |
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

## AUD-002 evidence — 18 December 2026
- Commit/workflow: a4d068d1b414ad1fbc39e7428e028650c32ce453, Run #568 / 50130506130 (main job 154576242875, Windows runtime 154579528390, Android emulator 154579528608).
- Automated audio: Six 12-second WAVs passed RIFF/PCM format, sample rate, bit depth, peak/RMS, duration and uniqueness checks. Two generator runs produced matching SHA-256 manifests. AudioDirector tests verified resource cache, loop bounds, state crossfades, muted state changes and shutdown.
- Android: Normal app and card-art/Dealer/Shark/Reaper previews all installed/launched; five readiness markers observed; PIDs survived screenshots; landscape/immersive checks passed; app-scoped logs clean. Evidence artifact 17150619321. This is emulator launch evidence, not speaker output or physical-device validation.
- Windows: Package artifact 17150139597 is ZIP-valid and contains a PE32+ x86-64 executable. Headless runtime evidence 17151602556 confirms scene readiness and graceful shutdown, exit 0 in 2.15s. Interactive Windows audio listening remains open.
- Known limitation: Procedural generated loops are not human-mastered; advanced adaptive stems, ambience redesign, physical Android listening, interactive Windows listening and measured audio performance remain open.