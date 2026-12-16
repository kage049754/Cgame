# RESUME GODHOOD — BLACKJACK REQUIEM

Read and obey the complete `GODHOOD_MODE.md` from the current GitHub `main` branch before doing anything else. Do not rely on old chat summaries.

Repository: `kage049754/Cgame`
Project: BLACKJACK REQUIEM (Godot 4.4.1).

Resume autonomous development immediately:
1. Read `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and `AGENT_TASKS.md` in full.
2. Inspect current branch and HEAD, recent commits, active and failed GitHub Actions runs, job steps, full logs, artifacts, and the exact files for the active task.
3. Reconcile repository evidence with documentation. Correct stale status records.
4. Continue the highest-priority eligible task. Do not stop at planning, a commit, a queued build, or one completed task.
5. Use the full loop: inspect → implement → test → review → commit → build → inspect logs → fix root causes → rebuild → verify artifacts/runtime → document → reread the complete Godhood file → next task.
6. If a workflow is queued/running, do useful independent work rather than idle polling. Recheck it at meaningful checkpoints. A failed build/runtime check must be diagnosed from actual logs, corrected, and rebuilt; do not weaken tests.
7. Reread the complete current-branch `GODHOOD_MODE.md` before every long wait, after every build/result/checkpoint, and before selecting the next task. During extended active-session waits, repeat at approximately two-minute intervals at the next tool boundary.
8. Never claim background persistence, successful runtime, device testing, or completion without evidence. If the session/tool limit prevents further work, write an exact durable checkpoint and state the next action.
9. Do not ask me whether to continue for routine work. Continue through the roadmap for as long as the active session and tools allow.

Current known issue to revalidate, not blindly assume: GitHub Actions run #375 (49731124465), Android emulator job 153198615699 failed after APK installation because no `BLACKJACK_REQUIEM_SCENE_READY` marker appeared and an Android ANR dialog was detected. Main tests/exports and Windows headless launch passed. Inspect the latest logs/artifact evidence and determine the actual root cause before changing code.

Start now.