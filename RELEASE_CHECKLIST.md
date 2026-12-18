# Release Checklist — BLACKJACK REQUIEM

## Current release state — 19 December 2026

The established AUD-003 baseline passed Run #645 on main commit `481b9c5c30095edc92cad480561679bdc4691193`. The latest documentation-only main HEAD, `85ecbeb37b1a7668bc7326e70bd5361240b5dc9e`, passed all three jobs in [Run #659](https://github.com/kage049754/Cgame/actions/runs/50347537620): automated tests/exports, Android emulator install/launch, and Windows headless runtime.

PR #24 feature head `b1259b86bf827ef091162db328df1d913338191b` passed [Run #660](https://github.com/kage049754/Cgame/actions/runs/50348498017):
- All 13 reported test suites passed, including `ACTIVE RUN SAVE TESTS: PASS (9 suites)` and `BLACKJACK REQUIEM GAME FLOW: PASS`.
- Android ARM64 and x86_64 APKs and the visual preview APKs exported; ZIP structure and v1/v2/v3 signature verification passed.
- Windows x64 executable exported and inspected as PE32+ x86-64.
- Windows headless runtime evidence artifact `17250341152` reports exit code 0 and a clean main-scene/audio-shutdown smoke test.
- The PR workflow did not run Android emulator runtime for this feature head. A full main workflow on the merged source is still required.

**Release decision: Not ready.**

**Current pending verification:** Merge PR #24 only after its final documentation/CI checkpoint, then inspect the exact post-merge main workflow and Android emulator evidence for the staged-save and Continue Run changes. QA-016/QA-017 must remain open until that evidence is inspected.

Physical Android installation and interactive gameplay, interactive Windows gameplay, human playtesting, representative sustained performance/thermal measurements, balance review, and final visual/audio art-direction review remain open. Use PLAYTEST_PROTOCOL.md and TEST_MATRIX.md to record those gates separately. Keep export success, emulator startup, and headless desktop startup distinct from player acceptance.

A release is ready only when every applicable gate is verified or explicitly documented as blocked/not applicable. Do not infer success from an export alone.

## Source and governance
- [ ] Godhood startup and per-task reread requirements followed.
- [ ] Main branch and release commit identified; working tree/source changes reviewed.
- [ ] Roadmap, implementation status, task board, bug tracker updated.
- [ ] No credentials, secrets, or unintended private data committed.
- [ ] Dependencies and asset licenses/provenance reviewed.

## Automated quality
- [ ] Godot project import succeeds.
- [ ] All unit/system suites pass.
- [ ] Integration and full game-flow tests pass.
- [ ] Regression tests cover fixed release-blocking bugs.
- [ ] No unexplained engine errors, script errors, resource leaks, or fatal warnings.

## Android
- [ ] ARM64 APK exported from the release commit.
- [ ] Signature, package ID, ABI/native libraries, and ZIP integrity verified.
- [ ] Emulator installation, launch, process survival, and gameplay verified.
- [ ] Physical Android installation and gameplay verified separately.
- [ ] Touch controls, safe areas, aspect ratios, readability, audio, accessibility, performance, and memory checked.

## Windows
- [ ] Windows x86-64 package exported from the release commit.
- [ ] Executable and archive integrity verified.
- [ ] Actual Windows launch and interactive gameplay verified (not only headless startup).
- [ ] Controls, display/window behavior, save/recovery, audio, accessibility, performance, and stability checked.

## Product quality and release materials
- [ ] Survival and Dungeon Run end-to-end paths verified.
- [ ] Save, continue, migration, and recovery tested.
- [ ] Final visual/audio assets are integrated and licensed.
- [ ] Known bugs and limitations reviewed; no unresolved release blockers.
- [ ] Version number, release notes, installation instructions, and rollback/recovery notes prepared.
- [ ] Final artifact IDs, checksums where available, workflow links, commit SHA, and test evidence recorded.

## Sign-off record
- **Release version / commit:**
- **Android artifact / workflow:**
- **Windows artifact / workflow:**
- **Outstanding limitations:**
- **Evidence reviewed by coordinator:**
- **Decision:** Not ready / Ready with documented limitations / Ready
