# Bug Tracker — BLACKJACK REQUIEM

Track reproducible defects, regressions, and unresolved runtime failures. Do not use this file as a substitute for GitHub Issues when an issue is actively tracked there; link the issue.

## Bug record template
- **ID / title:**
- **Status / severity:** Open, Investigating, Fix in progress, Fixed pending verification, Verified, Deferred.
- **Affected version / commit / platform:**
- **Steps to reproduce:**
- **Expected / actual result:**
- **Evidence:** workflow/run, job, log excerpt, screenshot, crash report.
- **Root cause:** confirmed or still hypothetical.
- **Fix / files changed:**
- **Regression test:**
- **Verification commit and result:**
- **Remaining risk / workaround:**

Prioritize crashes, data loss, security defects, and core gameplay blockers. Never mark a bug Verified until the fix is tested on the affected path. Preserve failed-run evidence.

## QA-002 — Android smoke test flags unrelated system crashes
- **Status / severity:** Fix in progress / Medium (test infrastructure false positive; game crash not established).
- **Affected version / commit / platform:** Run #306, commit e5c2934f, Android API 35 Google APIs x86_64 emulator.
- **Steps to reproduce:** Run the API 35 emulator smoke workflow after the emulator's `system_server` restart; the script scans the entire emulator log for `FATAL EXCEPTION`.
- **Expected / actual result:** Expected: only game-process fatal errors fail the game smoke test. Actual: global scan failed on `DeadSystemException` from Android system processes even though the game package installed, game PID survived the observation interval, and game activity became top-resumed.
- **Evidence:** Run #306 (49631171566), job 152854348753; runtime artifact 16924432927. `activities.txt` shows top-resumed `org.kage049754.blackjackrequiem/com.godot.game.GodotApp`; `app-pid.txt` records 3751; global logcat identifies the fatal system processes as `com.android.phone`, `com.android.systemui`, and `com.google.android.bluetooth`.
- **Root cause:** Confirmed: smoke script applied fatal-error grep to global emulator logcat rather than the game's PID-scoped log.
- **Fix / files changed:** Commit df7658d59a352127b9c8a2ac95ca02d7f45cf5c3 changes `scripts/ci/android_emulator_smoke.sh` to capture `app-logcat.txt` with `adb logcat --pid="$APP_PID"` and apply fatal checks only to the game process.
- **Regression test:** Run #307 (49659424790), main validation and Windows runtime passed; Android emulator job is still running. Screenshot and app-logcat evidence are pending.
- **Verification commit and result:** Pending.
- **Remaining risk / workaround:** Emulator image itself showed system_server restart and high system-service ANRs. This is an emulator-host/image stability issue, not yet attributed to the game. Do not ignore app-scoped fatal errors; inspect screenshot to confirm the rendered menu rather than relying on PID survival alone.
