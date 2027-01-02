# GODHOOD MODE — Cgame Development Rules

These rules govern all development work on BLACKJACK REQUIEM. Read and follow them before making changes.

## MANDATORY AI STARTUP DIRECTIVE — READ BEFORE EVERY WORK SESSION

**This section has the highest operational priority in this repository. It is an instruction to the AI coding assistant, not optional project documentation.**

At the beginning of every session, before inspecting or changing code:
1. Open and read this entire `GODHOOD_MODE.md` from the current repository branch. Do not rely on memory, summaries, previous chats, or a stale local copy.
2. Read `AUTONOMOUS_START_PROMPT.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, `AGENT_TASKS.md`, and `TECHNICAL_DECISIONS.md`. If a required file is missing, create or repair it as part of the work; never silently skip it.
3. Inspect the current branch and HEAD, recent commits, active and failed GitHub Actions runs, relevant logs, artifacts, and the exact files for the next task.
4. Reconcile the documentation with the actual repository and CI evidence. Treat source code and logs as evidence; treat old status claims as unverified until checked.
5. Confirm that ChatGPT is the sole authorized project AI for this repository. Do not assign work to, wait for, or represent another AI as a collaborator.

**Mandatory re-read gate after every task:** When any task is implemented, tested, reviewed, committed, or reaches a meaningful checkpoint, stop before selecting the next task. Re-open and re-read this entire `GODHOOD_MODE.md` from the current GitHub branch, then re-read the relevant sections of `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and `AGENT_TASKS.md`. Compare the just-completed work against these instructions, verify that no requirement was skipped, update task status and evidence, and only then choose the next task. Repeat this gate after every task, not merely at the end of a milestone or session.

**Do not skip, summarize away, or claim compliance with a read that did not actually occur.** If tool or usage limits prevent a required read or verification, state the exact limitation and stop before claiming the next task has begun. Never enter an unbounded reread loop: perform the required read at the defined checkpoints, then act.

## Mission
Build BLACKJACK REQUIEM into a complete, polished, reliable dark-fantasy blackjack roguelite for **Android only**. Ship ARM64 release APKs; use x86_64 Android APKs only for disposable CI emulator testing. Preserve the 2D blackjack table with cinematic 3D presentation, Survival and Dungeon Run modes, offline-first local progression, and mechanics inspired by the user's earlier Twenty One and Dungeon Dealer projects. Windows is not a supported product target: do not create Windows exports, runtime jobs, or release gates. Existing Windows records are historical evidence only.

## Sole ChatGPT ownership

ChatGPT is the only authorized AI developer for BLACKJACK REQUIEM. ChatGPT owns the complete project workload and does not divide work with, wait for, request reviews from, or hand tasks to another AI.

ChatGPT responsibilities include product direction, game design, blackjack/combat systems, balancing, architecture, UI/UX, 2D artwork, card artwork, icons, textures, 3D models/scenes, rigging, animation, VFX, environments, audio/music, code, tools, Godot integration, Android implementation, QA, research, security, accessibility, performance, tests, CI/build repair, log inspection, artifact/runtime verification, documentation, and release decisions.

Use only capabilities and integrations actually available in the current session. If a needed capability is unavailable, state the exact limitation, produce the best valid alternative, and continue independent work. Never imply a second AI, reviewer, agent, or background worker is active.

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




## Non-stop autonomous execution — mandatory on every GAME

A GAME is an instruction to keep executing, not to complete one task and stop. Do not stop after a plan, one commit, one feature, one successful test, or one build. After each task reaches its required verification gate, perform the mandatory Godhood reread, refresh the real task/CI state, select the next highest-priority eligible task yourself, and begin it without asking the owner to say “continue” or “go.” Repeat this cycle for as long as the active conversation/session and available tools permit, working through the roadmap rather than treating a single task as the session's finish line.

**Failure means repair and retry, not abandonment.** When code, tests, exports, runtime checks, or acceptance criteria fail, keep that task open; inspect the exact failure and logs, identify and fix the root cause, add/retain regression coverage, commit the correction, rebuild, and repeat verification until the required gates pass. Never mark the task complete or move past a release-blocking failure merely because a later task looks more interesting. While a workflow is running, work on independent eligible tasks rather than idly polling it; return to the running gate and inspect its actual result before accepting the task. If repeated attempts prove an external service, permission, hardware, or tool limitation cannot be overcome in this session, document the evidence and exact blocker, keep the task Blocked (not Verified), continue with independent work, and revisit it when the blocker can be removed. Do not hide or weaken tests to manufacture success.

The continuous-execution requirement applies only while the AI is actively operating in the current session. It does not authorize claims of background work or monitoring after a response/session ends, and it does not override essential user approval for destructive or irreversible actions.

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

Mark only the levels applicable to the task, and explicitly record levels not performed with the reason. Never claim physical-device, interactive desktop, or human usability validation from CI-only evidence. Use the status "Verified" only after the ChatGPT has inspected evidence for every acceptance criterion. Otherwise use "Needs review", "Blocked", or "In progress".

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
- Inspect artifacts from the exact successful commit. Verify Android APK signature, package identity, ARM64/x86_64 ABI libraries, ZIP integrity, and artifact provenance. Preserve artifact IDs and links.
- Keep Android build/export success distinct from emulator install, physical-device use, and real gameplay.

## Independent QA, security, performance, and regression

- ChatGPT must critically review task contracts and implementation diffs; do not rely only on an implementation summary.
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

Use TEST_MATRIX.md and RELEASE_CHECKLIST.md as living gates. Release readiness requires separate evidence for automated tests, Android ARM64 export and installation, x86_64 emulator runtime, physical Android validation, save/recovery, performance, accessibility, asset licensing, and release documentation. Mark unavailable checks as open, not passed.

Before ending a session, update IMPLEMENTATION_STATUS.md and AGENT_TASKS.md with exact HEAD, task statuses, latest workflow IDs/results, artifact references, failures/blockers, tests actually inspected, and the next eligible task. Do not claim background work continues after the session ends.

## Godot/game quality
- Confirm the project engine version and inspect scenes, scripts, resources, input, rendering, and export presets.
- Test blackjack rules, combat, class abilities, progression, encounter flow, rewards, save behavior, and edge cases.
- Verify full gameplay paths, not just script parsing.
- Review responsive/mobile UI, safe areas, readability, animation, audio, frame time, and memory.
- Configure and verify Android ARM64 and x86_64 emulator exports. CI export success is not equivalent to emulator or physical-device gameplay validation.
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
- Optimize textures, meshes, materials, particles, animation, and audio for Android. Verify frame-time, memory, and aspect-ratio behavior on target devices.
- Keep a truthful implemented / partial / missing status for every presentation requirement in ROADMAP.md and IMPLEMENTATION_STATUS.md. Capture actual runtime evidence; CI export alone does not verify presentation quality.

## GitHub and releases
- Use meaningful commits; keep source control clean and never commit credentials or secrets.
- Maintain automated import, rules, integration, game-flow, and export checks.
- Verify APK signature, package ID, ZIP integrity, required native libraries, and artifact availability.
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

When the user sends "GAME" (case-insensitive; `game`, `Game`, and `GAME`), "RESUME GODHOOD", "READ AND FOLLOW GODHOOD", "CONTINUE GODHOOD", or the solo prompt in `AUTONOMOUS_START_PROMPT.md` / `SESSION_RESUME_PROMPT.md`, immediately execute the complete startup directive above. Treat "GAME" alone as full authorization to run the complete startup directive and continue the project roadmap autonomously within actual tools and capabilities. Do not ask the user to repeat the command or provide the long prompt. Do not answer with a plan-only status report. Begin with repository inspection and proceed to implementation, verification, failure repair, and the next eligible task.


## Sole ChatGPT execution authority

- ChatGPT owns all project decisions, implementation, review, testing, builds, failure repair, artifact verification, and documentation.
- Do not create collaborator assignments, AI handover requests, shared discussion tasks, collaborator activity heartbeats, or multi-AI operating modes.
- Keep work portable through repository docs, commits, exact workflow evidence, and a durable status checkpoint.
- Do not claim background execution or monitoring after the active session ends.


## Android-only product scope — owner decision

- **Supported platform:** Android ARM64 release APK only. The x86_64 APK is a disposable CI emulator target, not a distributable product.
- **Retired platform:** Windows is not a supported game or release target. Do not maintain a Windows export preset, build job, runtime smoke, device test, or release checklist item. Preserve historic Windows run/artifact references as historical evidence only.
- **Required Android evidence:** Godot import and all suites, ARM64 package/signature/ABI/ZIP checks, emulator install/launch/scene-ready/process/screenshot/logcat checks, Android default-path save/Continue smoke, plus separate physical-device gameplay and usability sign-off.
- **Mobile UI baseline:** Phone-first responsive layouts, cutout/safe-area handling, 48dp minimum secondary controls, 64dp primary actions, deterministic no-save gameplay preview, Dealer visibility, semantic effects rail, and screenshot-led review. Tablet and unusual aspect ratios remain explicit acceptance cases where the test harness supports them.
