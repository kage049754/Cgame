# Release Checklist — BLACKJACK REQUIEM

## Current release state — 19 December 2026

The automated baseline is stronger than the older historical checkboxes suggest: Run #644 passed all three CI jobs on the AUD-003 PR source SHA, including five Android emulator smoke paths and Windows headless startup/shutdown. PR #23 is merged as main commit 481b9c5c30095edc92cad480561679bdc4691193. Post-merge Run #645 passed all three jobs on main SHA `481b9c5c30095edc92cad480561679bdc4691193` (main validation, Android emulator runtime and Windows headless runtime). This does **not** make the game release-ready.

**Release decision: Not ready.
- **Current pending verification:** QA-016 staged active-run replacement source/test commit `bf45ed79a14f01b20d8b42cf848b333fd231ce7a`; the initial Run #648 was cancelled by later documentation commits. The final PR-head CI run must pass. Keep release blocked until save regression, all exports and Android/Windows runtime jobs are inspected.
** Physical Android installation/gameplay, interactive Windows gameplay, human playtesting, representative sustained performance/thermal measurements, balance review, and final visual/audio art-direction review remain open. Use PLAYTEST_PROTOCOL.md and TEST_MATRIX.md to record those gates separately. Keep export success, emulator startup and headless desktop startup distinct from player acceptance.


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
