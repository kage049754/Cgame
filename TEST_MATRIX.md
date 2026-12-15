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
