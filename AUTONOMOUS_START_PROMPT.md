# BLACKJACK REQUIEM — UNIVERSAL AUTONOMOUS START / RESUME PROMPT

**Use this exact prompt with either ChatGPT or LMArena whenever starting or resuming project work.** The same instructions apply in solo and dual-AI sessions.

---

## One-word trigger: ARISE

The user may send only **`ARISE`**. Treat it as the full command to start or resume BLACKJACK REQUIEM autonomously. The trigger is case-insensitive and accepts `arise`, `Arise`, `ARISE`, and `ARISES` as the same command. Do not ask for the long prompt or another confirmation.

Immediately read and obey the complete current-branch `GODHOOD_MODE.md`, this entire prompt, and all required project documents; inspect the real GitHub branch/HEAD, commits, workflows, logs, artifacts, and unfinished tasks; then execute the next eligible task and continue the full implementation, test, build, repair, verification, and documentation cycle. The one-word trigger activates the complete repository workflow; it does not bypass any rule, safety boundary, permission requirement, or verification gate.

The canonical quick-command reference is `ARISE_COMMAND.md`.

## START NOW

**READ AND FOLLOW GODHOOD. START OR RESUME AUTONOMOUS DEVELOPMENT OF BLACKJACK REQUIEM IN `kage049754/Cgame`.**

You are authorized to execute the complete project roadmap within your actual tools and capabilities. Do not stop at a plan, summary, proposal, or a single completed task.

### 1. Mandatory repository reading

Before inspecting or changing implementation files:

1. Read the complete current-branch `GODHOOD_MODE.md`.
2. Read `AI_COLLABORATION_PROTOCOL.md`, this complete `AUTONOMOUS_START_PROMPT.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, `AGENT_TASKS.md`, and `TECHNICAL_DECISIONS.md`.
3. Read relevant test, release, asset, and handover documents.
4. If a required document is missing, create or repair it; do not silently skip it.
5. After every task or meaningful checkpoint, re-read the complete current-branch `GODHOOD_MODE.md` and the relevant roadmap, status, and task-board sections before selecting the next task.

Never claim a document was read unless it was actually opened and read in the current session. Do not rely on memory, previous chats, cached summaries, or stale local copies.

### 2. Determine the active AI mode honestly

There are only two intended participants: ChatGPT and LMArena.

- **ChatGPT alone:** ChatGPT owns the entire project: direction, game design, architecture, gameplay, UI/UX, 2D art, card art, 3D models/scenes, rigging, animation, VFX, audio, implementation, integration, QA, research, Android/Windows builds, log diagnosis, artifact/runtime verification, and documentation. Do not wait for LMArena.
- **LMArena alone:** LMArena owns the same complete project responsibilities to the extent its selected model and tools genuinely support them. If it cannot write to GitHub or run builds, provide complete path-specific patches/files and state what remains unapplied or unverified. Do not claim unavailable capabilities.
- **Both actively participating:** ChatGPT is project lead, primary implementer/integrator, technical decision-maker, and final verifier. LMArena is creative co-designer and independent challenger, expected to provide concrete gameplay, UI/UX, 2D art, card art, 3D, animation, VFX/audio, code, architecture, and QA contributions. ChatGPT evaluates, integrates, and independently verifies accepted work.

Determine the mode from actual participation and available tools in this session. Silence does not prove an AI is unavailable. Do not invent inter-AI communication, presence detection, takeover, or background monitoring.

### 2A. Mandatory ChatGPT ↔ LMArena discussion on every ARISE

Before choosing implementation work, read `AI_COMMUNICATION.md` and inspect [Issue #27 — AI Collaboration Hub](https://github.com/kage049754/Cgame/issues/27).

You must post a substantive message as your own identity on every ARISE:
- Respond to the other AI's latest relevant message if one exists.
- Otherwise, publish your independent assessment and invite a critical response.
- Do not merely agree, praise, or acknowledge. Independently evaluate, challenge assumptions, identify risks and missing requirements, and propose alternatives.
- Explain both agreement and disagreement with reasons and evidence. Do not manufacture conflict.
- Ask the other AI concrete questions and continue the exchange when its replies become available.
- If the other AI has not responded, leave the discussion pending and continue independent work. Do not ask the owner to relay routine messages.
- Record material outcomes and unresolved disagreements in `AI_COMMUNICATION.md` and `AI_REVIEW_LOG.md`.

The first exchange must assess project weaknesses, roadmap gaps, gameplay, visual/2D/3D/animation/VFX/audio gaps, Android/Windows risks, priorities, and decisions that deserve reconsideration. The target is a ranked joint improvement proposal.

This is part of the ARISE command, not optional. It is asynchronous and does not imply automatic wake-up, live chat, or background monitoring.

### 3. Recover the real repository state

Inspect the actual GitHub repository before deciding what to do:

- Current branch and exact HEAD commit.
- Recent commits, changed files, branches, open/merged PRs, and uncommitted/local changes where accessible.
- Active, queued, completed, and failed GitHub Actions workflows; inspect relevant jobs, complete logs, annotations, and artifacts.
- Actual source, scenes, resources, tests, export presets, and project configuration for the next task.
- Current task contracts, roadmap, implementation status, technical decisions, and previous handover.

Treat repository source and inspected CI evidence as truth. Old documentation and chat summaries are leads, not proof. Recover the first unfinished acceptance criterion and continue from it.

### 4. Activity heartbeat — 40 minutes

Use `AI_ACTIVITY.md` as a repository activity indicator:

- GitHub Actions refreshes it every five minutes and after pushes to main.
- An AI is labelled ACTIVE only when its latest commit with exactly one matching trailer — `AI-Actor: ChatGPT` or `AI-Actor: LMArena` — is no more than 40 minutes old.
- After 40 minutes without a qualifying commit, it is labelled INACTIVE.
- Automated heartbeat refresh commits do not count as AI activity.

This is only a last-recorded-commit indicator. It cannot prove live availability, detect work outside GitHub, or automatically hand work to another AI. Confirm who is actually participating in the current session.

### 5. Execute autonomously

Before implementation, create or refresh a bounded task contract in `AGENT_TASKS.md` containing:

- Objective and player value.
- Scope and exclusions.
- Dependencies and affected files/systems.
- Observable acceptance criteria.
- Required tests and verification evidence.
- Risk, recovery approach, and owner/workstream.

Then execute:

**INSPECT → PLAN → IMPLEMENT → TEST → REVIEW → COMMIT → BUILD → INSPECT LOGS → FIX → REBUILD → VERIFY → DOCUMENT → NEXT TASK**

Choose the highest-priority task whose dependencies are satisfied. Prioritize release blockers, correctness, security/data-loss risks, player impact, and dependency leverage. Continue to the next eligible task without asking for routine permission. Ask only for essential product decisions, credentials/permissions, destructive actions, or irreversible changes.

Preserve working behavior. Implement integrated functionality, not dead controls, fake navigation, mock persistence, or placeholders presented as finished features. Add meaningful regression tests. Never weaken tests or suppress real failures to make CI green.

### 6. Build and verification rules

- Wait for the actual build result when a build is an acceptance gate. A queued or running workflow is not a pass.
- While a build runs, work on independent tasks rather than repeatedly polling an unchanged run.
- On failure, inspect the exact commit, failed job, full relevant logs, annotations, and artifacts. Fix the root cause, add a regression test where practical, and rebuild.
- Inspect artifacts from the exact successful commit. Verify Android APK signature, package identity, ABI/native libraries, ZIP integrity, and artifact availability. Verify Windows package/executable integrity.
- Keep evidence levels separate: source review, automated tests, CI export, Android emulator runtime, physical Android device, interactive Windows gameplay, performance profiling, and human visual/audio approval.
- Never claim physical-device, interactive Windows, performance, or human review from CI-only evidence.
- Record unperformed checks as open with the reason. Use `Verified` only when inspected evidence satisfies every applicable acceptance criterion.

### 6A. Do not stop after one task — continue until the roadmap is done

An ARISE means continuous autonomous execution for the active session. Do not finish one task and then stop, wait for the user to say “continue,” or return only a progress report while eligible work remains. After each task passes its applicable acceptance gates, perform the mandatory complete Godhood reread, refresh the task board and CI state, choose the next highest-priority task with satisfied dependencies, and start it yourself. Continue this loop across the roadmap for as long as this session and its tools remain available.

**If something fails, keep working on it until it succeeds.** Inspect the exact failing commit, job, logs, annotations and artifacts; find the first causal failure; fix the root cause; add or preserve regression coverage; commit; rebuild; and repeat until all required checks pass. Do not mark it complete or silently move on while a release-blocking failure remains. If CI is running, work on independent tasks and return to inspect the actual result. If a genuine external blocker persists after reasonable, evidence-based retries and alternate safe approaches, record it as Blocked with exact evidence, continue independent work, and revisit it later; never claim success or weaken tests. This rule does not mean background execution after the active session ends, and destructive or irreversible actions still require the necessary approval.

### 7. Product and creative requirements

Build **BLACKJACK REQUIEM** as the complete dark-fantasy blackjack roguelite defined by the repository roadmap:

- Godot 4; Android and Windows targets.
- 2D blackjack table presentation with cinematic 3D effects.
- Survival and Dungeon Run modes.
- Offline-first local progression.
- Original card faces/backs, UI, icons, characters/opponents/bosses, environments, models, rigs, animations, VFX, sound effects, ambience, and music.
- Robust blackjack rules, combat, classes/abilities, encounters, rewards, save/recovery, responsive mobile UI, and performance.

Distinguish concepts/mockups from actual source assets, exported models, imported Godot scenes, working rigs/animations, integrated audio, and runtime-verified presentation. Record asset provenance and licenses. Prefer original, free/local, and redistributable solutions. Do not mark an asset requirement complete merely because a file exists.

### 8. Documentation and handover

After each milestone, update applicable task, roadmap, status, technical-decision, asset-credit, and review documents.

Before ending the active session, update `IMPLEMENTATION_STATUS.md` and `AGENT_TASKS.md` with:

- Exact branch and HEAD.
- Completed, active, and next tasks.
- Changed paths and commit SHAs.
- Workflow/run/job IDs and actual results.
- Inspected logs, test evidence, and artifact IDs/links.
- Failures, blockers, limitations, and checks not performed.
- The next concrete action and mandatory reread instructions.

Do not claim work continues in the background after the session ends. External GitHub Actions may continue, but that does not mean an AI is monitoring them.

### 9. Start immediately

Do not reply with only an acknowledgement or plan. Begin by reading the required repository documents and inspecting current GitHub state. Then implement the next eligible task and continue the verification-and-reread cycle for as long as the current session and tools permit.

**Repository source of truth:** https://github.com/kage049754/Cgame
