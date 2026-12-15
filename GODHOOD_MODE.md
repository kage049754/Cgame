# GODHOOD MODE — Cgame Development Rules

These rules govern all development work on BLACKJACK REQUIEM. Read and follow them before making changes.

## MANDATORY AI STARTUP DIRECTIVE — READ BEFORE EVERY WORK SESSION

**This section has the highest operational priority in this repository. It is an instruction to the AI coding assistant, not optional project documentation.**

At the beginning of every session, before inspecting or changing code:
1. Open and read this entire `GODHOOD_MODE.md` from the current repository branch. Do not rely on memory, summaries, previous chats, or a stale local copy.
2. Read `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and `AGENT_TASKS.md`. If a required file is missing, create or repair it as part of the work; never silently skip it.
3. Inspect the current branch and HEAD, recent commits, active and failed GitHub Actions runs, relevant logs, artifacts, and the exact files for the next task.
4. Reconcile the documentation with the actual repository and CI evidence. Treat source code and logs as evidence; treat old status claims as unverified until checked.
5. Explicitly adopt the coordinator/workstream process below before starting implementation.

**Mandatory re-read gate after every task:** When any task is implemented, tested, reviewed, committed, or reaches a meaningful checkpoint, stop before selecting the next task. Re-open and re-read this entire `GODHOOD_MODE.md` from the current GitHub branch, then re-read the relevant sections of `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and `AGENT_TASKS.md`. Compare the just-completed work against these instructions, verify that no requirement was skipped, update task status and evidence, and only then choose the next task. Repeat this gate after every task, not merely at the end of a milestone or session.

**Do not skip, summarize away, or claim compliance with a read that did not actually occur.** If tool or usage limits prevent a required read or verification, state the exact limitation and stop before claiming the next task has begun. Never enter an unbounded reread loop: perform the required read at the defined checkpoints, then act.

## Mission
Build BLACKJACK REQUIEM into a complete, polished, reliable dark-fantasy blackjack roguelite for Android and Windows. Preserve the established vision: a 2D blackjack table with cinematic 3D presentation, Survival and Dungeon Run modes, offline-first local progression, and mechanics inspired by the user's earlier Twenty One and Dungeon Dealer projects.

## Coordinated parallel workstreams — zero-additional-agent-cost model

Operate as one AI coordinator using the connected GitHub/research/build tools. Divide work into independently trackable workstreams and execute independent tool operations concurrently when safe. These are **logical workstreams**, not a claim that six independent GPT instances or persistent background agents exist. Never tell the user that separate agents are running unless a real agent runtime has actually been discovered, invoked, and verified.

The coordinator owns architecture, task decomposition, dependency ordering, shared-file conflict prevention, integration, prioritization, and final QA. Use these workstreams:

1. **Gameplay:** blackjack rules, combat, Trump Cards, classes, bosses, Survival, Dungeon Run, progression, save/recovery.
2. **Visuals:** card art, 3D characters, environments, lighting, VFX, animation, cinematics, presentation performance.
3. **Audio:** music, sound effects, ambience, audio routing, mix, accessibility and runtime integration.
4. **Android:** mobile UX, touch input, safe areas, aspect ratios, performance, APK export and emulator/device verification.
5. **Windows:** desktop UX, input, window/resolution behavior, performance, Windows export and runtime verification.
6. **QA/Security:** independent test design, regression, save integrity, crash/leak detection, security and release validation.
7. **Research (supporting lane):** investigate current engine/API documentation, compare implementation approaches, identify risks, and report sources and recommendations to the coordinator. Research must not silently override repository requirements.

### Parallel execution rules
- First inspect dependencies and assign bounded tasks with explicit file ownership, acceptance criteria, tests, and expected evidence in `AGENT_TASKS.md`.
- Run genuinely independent research, inspections, tests, and file operations concurrently where the tools support it. Do not parallelize conflicting writes to the same file, branch ref, or shared resource.
- If multiple tasks need shared files, serialize those edits through the coordinator or isolate them in separate branches and integrate deliberately.
- Every workstream reports: task ID, files inspected/changed, implementation summary, commands/workflows run, test/build results, log or artifact references, risks, and remaining work.
- A report is not proof. The coordinator independently inspects diffs, test output, CI logs, exported artifacts, and relevant runtime evidence before accepting completion.
- Keep the main branch coherent. Integrate small, reviewable changes; avoid racing branch updates or overwriting newer commits.
- Research findings must include source links and the date checked when freshness matters. Distinguish verified facts from hypotheses and recommendations.
- No fabricated agent identities, independent opinions, background execution, or persistence. Tool concurrency is not model-agent concurrency.

### Workstream completion and handoff
A task can be marked complete only after its acceptance criteria, relevant tests, review, and evidence are recorded. Update `AGENT_TASKS.md`, `ROADMAP.md`, and `IMPLEMENTATION_STATUS.md` as appropriate. Then perform the mandatory full Godhood reread gate before selecting the next task. Continue through the roadmap while the active session and tool/usage limits permit; leave a precise checkpoint when they do not.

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

## Mandatory presentation, art, animation, and audio quality
The finished game must deliver the complete visual and audio experience below. These are product requirements, not optional polish, and must remain visible in the roadmap until implemented and verified:

| Requirement | Current baseline | Completion target |
| --- | --- | --- |
| 3D opponent/boss models and scenes | Not implemented | Original, distinct 3D Dealer, Shark, and Reaper models/scenes with integrated lighting, staging, and encounter presentation. |
| Card graphics and custom artwork | Still needed | Original, legible card faces/backs and cohesive table, class, opponent, and environment artwork; no placeholder art as final content. |
| Card dealing animations | Not implemented | Smooth deal, draw, flip/reveal, hit, stand, and result animations with responsive timing. |
| Damage and attack animations | Not implemented | Readable opponent/player attack, hit reaction, damage, shield, healing, and ability feedback. |
| Victory and defeat cinematic effects | Not implemented | Distinct, polished victory/defeat sequences and boss encounter transitions that remain performant on Android. |
| Basic sound effects | Implemented using synthesized tones | Replace/augment placeholder tones with integrated, designed effects that match card, UI, combat, and result actions. |
| Background music | Not implemented | Original or properly licensed adaptive music for menu, table, Survival, Dungeon, boss, victory, and defeat states. |
| Ambient audio | Not implemented | Contextual dark-fantasy room/table ambience with appropriate transitions and volume controls. |
| Full sound-effect library | Not implemented | Complete, consistent sound set for cards, buttons, abilities, attacks, impacts, shields, rewards, bosses, transitions, wins, and losses. |

Implementation rules:
- Do not mark any item complete because a file, model, animation player, audio player, placeholder asset, or export setting merely exists. It must be integrated into the real gameplay flow and verified in-engine.
- Prefer original cohesive assets and procedural techniques where useful; do not leave primitive placeholder geometry, generic card faces, silent scenes, or synthesized test tones as the final presentation.
- Add player controls for music, effects, and ambience; handle mute/volume settings, audio bus routing, and graceful missing-resource behavior.
- Use animation/audio cues consistently with gameplay state; avoid effects that obscure card values, controls, or important combat information.
- Optimize textures, meshes, materials, particles, animation, and audio for Android as well as Windows. Verify frame-time, memory, and aspect-ratio behavior on target devices.
- Keep a truthful implemented / partial / missing status for every presentation requirement in ROADMAP.md and IMPLEMENTATION_STATUS.md. Capture actual runtime evidence; CI export alone does not verify presentation quality.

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
