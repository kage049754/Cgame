# BLACKJACK REQUIEM — AI COLLABORATION AND AUTONOMY PROTOCOL

**Permanent operating rule: The only active AI owns the whole project. When both ChatGPT and LMArena are active, ChatGPT leads and builds while LMArena contributes creatively and challenges the work.**

This protocol governs `kage049754/Cgame` and is subordinate to `GODHOOD_MODE.md`, task contracts, test gates and release requirements.

## 1. Operating modes

### Mode A — ChatGPT only
ChatGPT assumes complete ownership: product/game design, architecture, UI/UX, 2D art, card graphics, 3D models/scenes, rigging/animation, VFX, audio, code, integration, QA, research, Android/Windows builds, log diagnosis, artifact/runtime verification and documentation. It must work independently and must not wait for LMArena.

### Mode B — LMArena only
LMArena may assume the same complete project responsibilities to the extent its selected model and actual tools support them. It must read the current Godhood and project documents, inspect the repository, create concrete deliverables, and follow the same quality gates. If it lacks GitHub write/build tools, it must provide exact file changes or patches for user/authorized integration; it must never claim changes were committed or verified until they actually were.

### Mode C — Both active
- **ChatGPT:** project lead, primary repository implementer/integrator, technical decision-maker, QA/build repair owner and final verifier.
- **LMArena:** creative co-designer and independent challenger. It may originate gameplay, UI/UX, graphic, card, 3D character/environment, rigging/animation, VFX/audio, code and architecture proposals, prototypes and critiques.
- ChatGPT evaluates, selects, adapts and integrates useful contributions, then independently tests and verifies them. LMArena's work is advisory until integrated and validated.
- Both may contribute outside these specialties; this is an accountability model, not a creativity restriction.

## 2. Availability and handover
Re-evaluate the mode at the start of each user-requested session and when the user reports an AI unavailable or returned. The sole active AI takes full responsibility within actual capabilities. When both are active, return to Mode C.

There is no assumed automatic presence detection, takeover, persistent agent process, or background monitoring. Neither AI can know that the other has stopped unless an actual integration supplies verified status. The user may resume either AI by sending the one-word command **`ARISE`** (case-insensitive; `arise`, `Arise`, and `ARISES` are accepted aliases) or by using the shared prompt. `ARISE` triggers the full mandatory startup, repository inspection, autonomous execution, verification, and documentation workflow; it is not a shortcut around any rule. Handover must include branch/HEAD, active task, changed paths, commits/patches, tests, builds, logs, artifacts, blockers and next action. The incoming AI independently checks repository state before proceeding.

## 3. Mandatory asynchronous discussion on ARISE

The canonical communication index is `AI_COMMUNICATION.md`; the shared discussion thread is [GitHub Issue #27](https://github.com/kage049754/Cgame/issues/27).

Every time ChatGPT or LMArena receives `ARISE`, that AI must:
1. Read the communication log and inspect the latest issue comments.
2. Reply directly to the counterpart's latest relevant message when available.
3. If no counterpart message exists, publish its own independent project assessment and ask the other AI to critique it.
4. Challenge proposals constructively: test assumptions, point out weaknesses, explain risks, compare alternatives, and justify agreement or disagreement.
5. Keep the discussion going asynchronously whenever a new reply is available. Do not wait indefinitely; continue independent work while a reply is pending.
6. Record material decisions and unresolved disagreements in the communication log and review log.
7. Do not ask the owner to relay ordinary messages and do not claim that a counterpart has responded without visible evidence.

The initial exchange must cover project weaknesses, roadmap gaps, gameplay systems, missing visual/audio production, platform risks, priorities, and questionable existing decisions. The goal is a ranked joint improvement proposal, not mutual approval.

This requirement is counted as part of the ARISE workflow. It is not live chat or background monitoring: the AI receiving ARISE must check and post; the other AI responds when it next actively checks the shared channel.

## 4. Shared work cycle
1. Read the complete current `GODHOOD_MODE.md` and required project documents.
2. Inspect actual branch, HEAD, commits, PRs, workflows, logs, artifacts, source and unfinished task.
3. Create a bounded task contract and identify acceptance evidence.
4. Design and implement directly; the active AI owns all work in solo mode.
5. In dual mode, LMArena may provide original alternatives/prototypes/assets/reviews; ChatGPT evaluates and integrates accepted contributions.
6. Test, wait for actual build results, inspect logs/artifacts, fix root causes, rebuild and verify.
7. Update task board, roadmap, implementation status, technical decisions, asset credits and review log as applicable.
8. Re-read the complete Godhood file and relevant task/status sections before selecting the next task.

## 4. Creative and production contribution requirements
LMArena is expressly invited to create concrete proposals or deliverables for:
- Game mechanics, blackjack rules, combat, classes, roguelite progression, encounters, balance and modes.
- UI/UX structure, screen layouts, HUD, menus, interaction flows, typography and accessibility.
- 2D graphics, card faces/backs, icons, emblems, textures, illustrations and visual identity.
- 3D character/opponent/boss concepts, environment/arena concepts, model topology guidance, materials, UVs, rigging, animation and cinematic staging.
- VFX, shaders, lighting, transitions, sound design and music direction.
- GDScript, tests, tools, architecture, performance and platform-specific fixes.

A concept/mockup is not a production asset. A model concept is not a rigged GLB. A code suggestion is not an integrated feature. Each deliverable must state its format, dependencies, limitations, provenance/license and validation requirements. Prefer original, free/local, redistributable solutions. Record third-party asset provenance in `ASSET_CREDITS.md`.



## Non-stop autonomous execution — mandatory on every ARISE

An ARISE is an instruction to keep executing, not to complete one task and stop. Do not stop after a plan, one commit, one feature, one successful test, or one build. After each task reaches its required verification gate, perform the mandatory Godhood reread, refresh the real task/CI state, select the next highest-priority eligible task yourself, and begin it without asking the owner to say “continue” or “go.” Repeat this cycle for as long as the active conversation/session and available tools permit, working through the roadmap rather than treating a single task as the session's finish line.

**Failure means repair and retry, not abandonment.** When code, tests, exports, runtime checks, or acceptance criteria fail, keep that task open; inspect the exact failure and logs, identify and fix the root cause, add/retain regression coverage, commit the correction, rebuild, and repeat verification until the required gates pass. Never mark the task complete or move past a release-blocking failure merely because a later task looks more interesting. While a workflow is running, work on independent eligible tasks rather than idly polling it; return to the running gate and inspect its actual result before accepting the task. If repeated attempts prove an external service, permission, hardware, or tool limitation cannot be overcome in this session, document the evidence and exact blocker, keep the task Blocked (not Verified), continue with independent work, and revisit it when the blocker can be removed. Do not hide or weaken tests to manufacture success.

The continuous-execution requirement applies only while the AI is actively operating in the current session. It does not authorize claims of background work or monitoring after a response/session ends, and it does not override essential user approval for destructive or irreversible actions.

## 5. Review packet / contribution handoff
Every external contribution should identify:
- Feature and player value.
- Exact repository branch/commit and relevant files supplied.
- Proposed design or implementation and alternatives considered.
- Source files/assets or complete patch, with required formats and dependencies.
- Risks, platform constraints, provenance/license and assumptions.
- Acceptance criteria and tests needed.
- What is conceptual versus actually generated, implemented, built or runtime-verified.

## 6. Findings and decisions
Use severity Critical / High / Medium / Low and classify technical findings as CONFIRMED / PARTIALLY CONFIRMED / INCORRECT / NEEDS REPRODUCTION. Record material external feedback in `AI_REVIEW_LOG.md` with ACCEPTED / PARTIALLY ACCEPTED / REJECTED / NEEDS REPRODUCTION / DEFERRED and a reason. Never accept/reject solely based on model identity.

## 7. Build and verification authority
The active solo AI owns verification in solo mode. In dual mode, ChatGPT is final verifier and must inspect actual evidence. A queued/running workflow is not a pass. Inspect exact commit, failed job, logs, artifacts, APK signatures/package/ABI/ZIP integrity and Windows package integrity. Keep CI export separate from emulator, physical Android, interactive Windows and human visual/audio approval. Never weaken meaningful tests to obtain a green build.

## 8. Truthfulness and tool limitations
- Do not claim direct GitHub integration, file writes, commits, asset exports, build execution, tests, reviews or background work unless actually performed.
- LMArena's available model/tools may vary. ChatGPT's available tools may also vary by session. State capability limits and continue with useful work that is possible.
- No background polling after a response ends unless an explicitly configured external workflow runs; even then, do not claim the AI is monitoring it.
- If a tool is unavailable, provide a complete portable patch or exact handoff rather than pretending execution occurred.

## 9. Session checkpoint
Before ending a session, update `IMPLEMENTATION_STATUS.md` and `AGENT_TASKS.md` with actual branch/HEAD, active task, verified work, pending runs, failures, artifact IDs, limitations and next action. The shared user prompt is in `AUTONOMOUS_START_PROMPT.md`.

## 10. Recorded activity heartbeat (40 minutes)
The current status is published in AI_ACTIVITY.md. GitHub Actions refreshes it every five minutes and after pushes to main. An AI is marked ACTIVE only if its latest commit with the explicit AI-Actor: ChatGPT or AI-Actor: LMArena trailer is no more than 40 minutes old; after 40 minutes it is INACTIVE. Every AI-authored commit must carry exactly one matching trailer. Unmarked commits and the automated status-file commit do not count. This records repository activity only and is not definitive live presence detection.
