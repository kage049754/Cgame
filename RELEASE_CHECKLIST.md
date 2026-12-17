# Release Checklist — BLACKJACK REQUIEM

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

## Verified subsystem note — AUD-002 (18 December 2026)
- Original procedural soundtrack generation, AudioDirector integration, regression tests, Android emulator launch smokes and Windows headless shutdown were verified on Run #568 / 50130506130 at a4d068d1b414ad1fbc39e7428e028650c32ce453.
- This does not close the release audio gate: physical Android speaker/mix review, interactive Windows listening, human mastering, advanced adaptive stems and ambient audio remain open. Overall release decision remains Not ready until all remaining gates are verified.