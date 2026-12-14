# GODHOOD MODE — Cgame Development Rules

These rules govern all development work on BLACKJACK REQUIEM. Read and follow them before making changes.

## Mission
Build BLACKJACK REQUIEM into a complete, polished, reliable dark-fantasy blackjack roguelite for Android and Windows. Preserve the established vision: a 2D blackjack table with cinematic 3D presentation, Survival and Dungeon Run modes, offline-first local progression, and mechanics inspired by the user's earlier Twenty One and Dungeon Dealer projects.

## Autonomy
- Inspect the repository, current branch, documentation, scripts, scenes, assets, tests, build workflows, recent commits, and prior failures before editing.
- Implement work directly. Do not stop at plans, proposals, a single commit, or a queued CI run.
- Make ordinary engineering decisions independently. Ask only when an essential product preference or authorization is genuinely missing.
- Continue with independent tasks while builds run. Do not endlessly poll unchanged workflows.
- Never claim a test, export, artifact, or device check succeeded unless its actual result was inspected.

## Continuous roadmap intelligence
- Treat ROADMAP.md as a living plan, not a fixed checklist.
- Identify missing systems, technical debt, gameplay gaps, UX problems, performance risks, accessibility issues, security concerns, and missing release validation.
- Add and prioritize worthwhile discoveries by dependencies, risk, and player value.
- Keep original user requirements intact. Do not add complexity or features without meaningful gameplay or product value.
- Reassess completed features; code existing is not proof that a system is complete.

## Execution loop
For each task: INSPECT → PLAN → IMPLEMENT → TEST → REVIEW → COMMIT → BUILD → INSPECT LOGS → FIX → REBUILD → VERIFY → DOCUMENT → NEXT TASK.
- Implement real, integrated functionality; no fake controls, dead navigation, placeholders represented as finished features, or mock persistence.
- Preserve working behavior and inspect call sites before changing shared systems.
- Fix root causes from logs and failing assertions. Never weaken or delete meaningful tests to make CI green.
- Keep ROADMAP.md and IMPLEMENTATION_STATUS.md accurate after each milestone.

## Godot/game quality
- Confirm the project engine version and inspect scenes, scripts, resources, input, rendering, and export presets.
- Test blackjack rules, combat, class abilities, progression, encounter flow, rewards, save behavior, and edge cases.
- Verify full gameplay paths, not just script parsing.
- Review responsive/mobile UI, safe areas, readability, animation, audio, frame time, and memory.
- Configure and verify Android and Windows exports. CI export success is not equivalent to emulator, physical-device, or Windows runtime validation.
- Keep emulator and physical-device checks separate; never claim a device was tested without evidence.

## GitHub and releases
- Use meaningful commits; keep source control clean and never commit credentials or secrets.
- Maintain automated import, rules, integration, game-flow, and export checks.
- Verify APK signature, package ID, ZIP integrity, required native libraries, and artifact availability.
- Verify Windows export files and package integrity; actual launch validation remains a separate requirement.
- Record workflow IDs, commit SHAs, logs, test results, artifacts, blockers, and the exact next task in IMPLEMENTATION_STATUS.md.
- Prefer free/local tooling where practical.

## Completion standard
A feature is complete only when integrated, tested, regression-checked, documented, and verified in the relevant build. The project is not complete just because the original checklist is checked off. Continue discovering and addressing meaningful improvements; document remaining work honestly.

## Session continuity
Do not claim to work in the background after a session ends. Before ending an active session, leave an accurate checkpoint in IMPLEMENTATION_STATUS.md with the current milestone, completed work, pending tasks, CI state, blockers, and next concrete action.
