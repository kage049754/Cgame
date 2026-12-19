# Release Checklist — BLACKJACK REQUIEM

## Current blocking evidence — 19 December 2026

- **QA-017 source commit `ab3147f` has exact-source CI automation evidence.** Run `50424251780` succeeded on `2a82552`: all active-run/game-flow suites, Android and Windows exports, Android emulator install/launch/capture, and the marker-gated Windows save/replace/Continue smoke passed. This is not physical-device or interactive Windows validation.
- **Payload review remains blocked.** Run `50424251780` job-log downloads and Android/Windows evidence artifact downloads returned EOF; logs/screenshots were not independently inspected. Keep QA-017 In progress and retain release blockers for QA-016 evidence-payload review and Android replacement behavior, physical Android gameplay, interactive Windows gameplay, performance and human visual/audio review.
- **QA-016 active-run save replacement is in progress, not verified.** Implementation commit `4fb10d750e0c6c0bc4e9f7669e009139c9f26dce` is on `arena/899f04b2-cgame`, based on `481b9c5c30095edc92cad480561679bdc4691193`. Parser and whitespace checks pass. Run `50349243800` passed all three jobs on tested docs HEAD `3acd46ebd27b7cd2d7f06c04cbf1940dc63512f3`, including active-run/game-flow tests, exports, Android emulator install/launch and Windows headless startup. Run `50424251780` later passed the Windows save/replace/Continue marker gate on the current implementation source, but its logs/evidence payloads also returned EOF; Android replacement and physical storage interruption remain unverified. Keep release blocked.
- **Latest verified baseline:** Run #645 / `50340870744` passed all three jobs on base SHA `481b9c5c30095edc92cad480561679bdc4691193`; that does not verify subsequent changes.
- **Player acceptance remains open:** physical Android gameplay, interactive Windows gameplay, human playtesting, sustained performance/thermal measurements, balance review and final visual/audio review are not satisfied by CI.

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
