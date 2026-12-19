# Release Checklist — BLACKJACK REQUIEM

## Current blocking evidence — 19 December 2026

- **Current patch remains unverified.** Branch HEAD `9ae0adef43e70af0a330758cd33c54a2ec1c9c81` includes the QA-017 non-destructive preflight and tests, which are committed but not covered by CI. Static GDScript/YAML checks pass, but no Godot engine tests, exports, or runtime checks were run for these edits.
- **QA-017 smoke safety correction is pending engine validation.** The runtime smoke refuses to touch an existing default active-run primary or `.tmp` staging file; unit tests cover file-content preservation. Godot 4.4.1 download was blocked by its redirect to `release-assets.githubusercontent.com`, so the corrected code has not run in-engine or in exact-head CI.
- **QA-016 active-run save replacement is in progress, not verified.** Implementation commit `4fb10d750e0c6c0bc4e9f7669e009139c9f26dce` is on `arena/899f04b2-cgame`, based on `481b9c5c30095edc92cad480561679bdc4691193`. Parser and whitespace checks pass. Run `50349243800` passed all three jobs on tested docs HEAD `3acd46ebd27b7cd2d7f06c04cbf1940dc63512f3`, including active-run/game-flow tests, exports, Android emulator install/launch and Windows headless startup. Job logs and runtime artifact payloads could not be downloaded for independent review (EOF/restricted host), and platform-specific save replacement/physical storage interruption remain unverified. Keep release blocked.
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
