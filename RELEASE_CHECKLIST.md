# Release Checklist — BLACKJACK REQUIEM

## Current blocking evidence — 19 December 2026

- **Current branch verification is pending.** Local preserved patch commit `22b62b8` is being reconciled with same-name remote history through `c1eb4bf`; no exact merged-head build/test has run.
- **Related PR #30 is not a current-branch pass.** Android-only PR head `7b0d4bb` failed Run `50399722264` at scene/mode-flow after every preceding test suite passed; Android exports and emulator job were skipped. The annotation is generic, no artifacts were listed, and full-log retrieval returned EOF. Root cause remains unknown.
- **Current acceptance blockers:** exact-tree game-flow/CI; Android package/export and emulator runtime; screenshot/readability review; physical Android gameplay and touch/safe-area/performance checks. Historical QA-016/017 runs on other SHAs do not verify this current branch. Keep release blocked.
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
