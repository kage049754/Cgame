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


## Task contracts and NO FALSE COMPLETION

Every task must be written as a bounded task contract in AGENT_TASKS.md before implementation:
- Objective and player/product value.
- Scope and explicit out-of-scope items.
- Dependencies and affected systems/files.
- Acceptance criteria written as observable outcomes.
- Required automated tests, manual checks, platform checks, and evidence.
- Risk level, rollback/recovery approach, and owner/workstream.

A task is not complete because code was written, a commit exists, one test passes, an export succeeds, or an agent/workstream reports success. Apply the appropriate verification level:
1. Static/source review and import/parse validation.
2. Unit tests for isolated logic.
3. Integration and end-to-end/game-flow tests.
4. Regression tests for affected behavior.
5. Platform build/export and artifact integrity checks.
6. Runtime installation/launch/gameplay checks on the relevant target.
7. Performance, accessibility, security, and usability checks where relevant.

Mark only the levels applicable to the task, and explicitly record levels not performed with the reason. Never claim physical-device, interactive desktop, or human usability validation from CI-only evidence. Use the status "Verified" only after the coordinator has inspected evidence for every acceptance criterion. Otherwise use "Needs review", "Blocked", or "In progress".

## Autonomous task selection and dependency policy

After each verified task and its mandatory reread gate:
- Refresh the task board and repository/CI state.
- Select the highest-priority task whose dependencies are satisfied.
- Prioritize by severity, player impact, security/data-loss risk, release blocking, dependency leverage, and effort.
- Fix release-blocking regressions before adding unrelated features.
- Continue to the next eligible task without asking the user for routine permission. Ask only for essential product decisions, destructive actions, credentials/permissions, or irreversible changes.
- Do not start dependent work before prerequisites are verified. Keep independent tasks moving when safe.

## Build monitoring and failure recovery

- A queued or running workflow is not a pass. Wait for a completed result when the build is the acceptance gate; do useful independent work rather than repeatedly polling unchanged runs.
- On failure, inspect the failed job, complete relevant logs, annotations, artifacts, and the exact commit. Identify the first causal failure rather than only the final cascading error.
- Reproduce locally or in CI when practical; fix the root cause, add a regression test, and rebuild from the corrected commit.
- Never hide errors by weakening assertions, suppressing meaningful warnings, skipping failing steps, or changing a test's expected result without a justified product/spec correction.
- Set a bounded retry policy. If infrastructure failures repeat, gather diagnostics, try a materially different safe configuration, and record the external blocker instead of retrying endlessly.
- Inspect artifacts from the exact successful commit. Verify APK signature/package/ABI/ZIP integrity and Windows executable/package integrity. Preserve artifact IDs and links.
- Keep build/export success distinct from emulator install, physical-device use, and interactive Windows gameplay.

## Independent QA, security, performance, and regression

- QA must review task contracts and implementation diffs independently; do not rely only on implementer summaries.
- Test malformed, missing, stale, duplicated, and interrupted data paths, including save migration and recovery.
- Review input validation, unsafe file access, secret handling, dependency provenance, and unintended network/account requirements. Never commit secrets.
- Add a regression test for each reproducible bug whenever practical. Keep tests meaningful; do not delete or dilute them to obtain a green build.
- Measure before optimizing. Track frame time/FPS, memory, loading, APK/package size, thermal/battery behavior where measurable, and performance in demanding encounters.
- Define target-specific budgets in TEST_MATRIX.md only when supported by actual target requirements or measurements; label proposed budgets as provisional until validated.
- Check accessibility including reduced motion, contrast, text scaling, focus/navigation, touch targets, readable content, and haptics on supported hardware.
- Record known limitations and residual risks; a clean test run does not prove absence of defects.

## Research and technical decisions

For consequential or changing technical choices, consult current authoritative documentation and relevant compatibility notes. Record alternatives, trade-offs, selected approach, evidence/source links, date checked, and revisit triggers in TECHNICAL_DECISIONS.md. Separate confirmed facts, measured results, assumptions, and recommendations. Prefer free/local solutions where practical and avoid introducing paid services without explicit approval.

## Asset provenance and licensing

Before adding third-party assets, record creator/source, exact asset name, license, attribution requirements, source URL, modification details, and redistribution/commercial-use constraints in ASSET_CREDITS.md. Do not use assets with unclear provenance or incompatible terms. Prefer original assets. Keep generated/procedural assets identified as such and do not imply they are human-authored recordings or licensed packs.

## Release gates and continuity

Use TEST_MATRIX.md and RELEASE_CHECKLIST.md as living gates. Release readiness requires separate evidence for automated tests, Android export and installation, physical Android validation, Windows export and interactive runtime, save/recovery, performance, accessibility, asset licensing, and release documentation. Mark unavailable checks as open, not passed.

Before ending a session, update IMPLEMENTATION_STATUS.md and AGENT_TASKS.md with exact HEAD, task statuses, latest workflow IDs/results, artifact references, failures/blockers, tests actually inspected, and the next eligible task. Do not claim background work continues after the session ends.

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
| 3D opponent/boss models and scenes | Partial: original static OBJ/MTL cores for Dealer, Shark, and Reaper are integrated; procedural accessories remain; models are not rigged/skinned or final. | Original, distinct 3D Dealer, Shark, and Reaper models/scenes with integrated lighting, staging, and encounter presentation. |
| Card graphics and custom artwork | Partial: parchment card face, dark-fantasy back, court portraits, class icons, and rank-accurate pips are integrated; original numeric-card illustrations, varied backs, and full environment art remain missing. | Original, legible card faces/backs and cohesive table, class, opponent, and environment artwork; no placeholder art as final content. |
| Card dealing animations | Partial: staggered scale/fade entrances and a 2D horizontal dealer-hole reveal are integrated; deck-to-hand travel, hit/stand/result choreography, and full 3D flips remain open. | Smooth deal, draw, flip/reveal, hit, stand, and result animations with responsive timing. |
| Damage and attack animations | Partial: opponent attack tweens, recoil, impact flash, damage camera shake, status pulses, and boss intro cues exist; complete player-hit/ability/heal choreography and production rigs remain open. | Readable opponent/player attack, hit reaction, damage, shield, healing, and ability feedback. |
| Victory and defeat cinematic effects | Partial: boss-intro and run-summary reveal transitions exist; dedicated staged victory/defeat cinematics and multi-shot boss sequences remain open. | Distinct, polished victory/defeat sequences and boss encounter transitions that remain performant on Android. |
| Basic sound effects | Partial: twelve cached original procedural cue profiles cover core actions; they are not final designed/recorded samples. | Replace/augment placeholder tones with integrated, designed effects that match card, UI, combat, and result actions. |
| Background music | Partial: original procedural state loops for menu, Survival, Dungeon, boss, victory, and defeat with fade transitions; final adaptive compositions remain open. | Original or properly licensed adaptive music for menu, table, Survival, Dungeon, boss, victory, and defeat states. |
| Ambient audio | Partial: an original low-drone loop and independent ambience controls are integrated; contextual state variation and final mix remain open. | Contextual dark-fantasy room/table ambience with appropriate transitions and volume controls. |
| Full sound-effect library | Partial: twelve procedural cues are integrated and cached; a complete cohesive designed/recorded library remains open. | Complete, consistent sound set for cards, buttons, abilities, attacks, impacts, shields, rewards, bosses, transitions, wins, and losses. |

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

## Mandatory wait, queue, and loading checkpoints

This section supplements the startup and post-task reread gates above.

1. **Before every potentially long wait:** Re-open and reread the complete current-branch `GODHOOD_MODE.md`. State internally which task is active, what result is being awaited, and which independent task can proceed safely.
2. **During extended active-session waits:** At approximately two-minute intervals of active tool work/waiting, reread the complete current-branch `GODHOOD_MODE.md` before continuing. Do this at the next available tool boundary; do not pretend a timer or background monitor exists. If a tool call itself blocks for longer than two minutes, reread immediately after it returns.
3. **After every queue/build/log/artifact result:** Inspect the actual result, update the task evidence, reread the complete Godhood file, then select the next eligible task. A queued/running job is not a result and must not be reported as success.
4. **When a wait is not productive:** Do not poll the same unchanged job repeatedly. Move to an independent, non-conflicting task, while preserving the pending build's exact run/job IDs for later inspection.
5. **Before ending or when context/session limits are near:** Write a durable checkpoint to `IMPLEMENTATION_STATUS.md` and `AGENT_TASKS.md`, including exact branch/HEAD, active task, last verified result, pending run/job IDs, artifact IDs, known failure evidence, next command/action, and the requirement to reread this file first on resume.

## Session persistence — truthful operating contract

- The assistant must continue the execution loop across all tasks it can complete in the current active session. It must not voluntarily stop after one task, a commit, a successful export, or a queued workflow.
- The assistant cannot guarantee uninterrupted execution after a response ends, after the app/session closes, when context or usage limits are reached, or when the host requires a new user turn. Do not claim otherwise.
- GitHub Actions and other explicitly configured external workflows may continue independently after the assistant response ends. They do not imply that the assistant is still monitoring them.
- On every resumed session, recover from repository evidence, not conversational assumptions: read this entire file, then `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and `AGENT_TASKS.md`; inspect current HEAD and active/failed workflows; continue from the first unverified acceptance criterion.
- Never ask the user to say "continue" for routine engineering work. If the session has resumed and the repository state is accessible, resume autonomously.
- A user-provided recovery message is a trigger to resume, not a substitute for repository inspection or verification.

## User recovery trigger

When the user sends "RESUME GODHOOD", "READ AND FOLLOW GODHOOD", "CONTINUE GODHOOD", or the recovery prompt in `SESSION_RESUME_PROMPT.md`, immediately execute the complete startup directive above. Do not answer with a plan-only status report. Begin with repository inspection and proceed to implementation, verification, failure repair, and the next eligible task.
