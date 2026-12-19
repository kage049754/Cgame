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

## Retired platform
Windows is not a supported target. Do not export, test, or release a Windows package. Historical Windows evidence in older records is not part of current release acceptance.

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
- **Outstanding limitations:**
- **Evidence reviewed by coordinator:**
- **Decision:** Not ready / Ready with documented limitations / Ready


## Android-only release scope (19 December 2026)

- [ ] Confirm exact release commit and passing Godot/game-flow/save/recovery suites.
- [ ] Export Android ARM64 APK from that exact commit.
- [ ] Verify APK ZIP integrity, package ID, signature, version, and ARM64 native libraries.
- [ ] Export and verify Android x86_64 emulator APK.
- [ ] Install and launch on Android emulator; verify game flow, process survival, logcat, and screenshots.
- [ ] Review visual quality on phone-sized portrait and landscape layouts, plus tablet/large aspect ratios.
- [ ] Verify safe areas, notch/cutout handling, readable text, minimum touch targets, audio, accessibility, performance, and memory.
- [ ] Install and play on a physical Android device; record device model, Android version, APK SHA-256, and test evidence. Do not substitute emulator evidence.
- [ ] Verify Survival and Dungeon Run end-to-end, save/continue/recovery, rewards, settings, and app lifecycle.
- [ ] Verify Android exported-app default-path save/Continue smoke on a fresh emulator namespace, including replacement, cleanup, save/cleanup/shutdown markers, process termination/exit-info, and clean fatal/Godot/script/ANR logs (EGL teardown warnings separately captured).
- [ ] Record artifact IDs, checksums, workflow URL, commit SHA, known limitations, and release decision.

**Windows:** Not a supported target. No Windows executable or Windows release gate is required.
