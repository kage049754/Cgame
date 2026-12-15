# AGENT TASKS — BLACKJACK REQUIEM

**Operating model:** One AI coordinator orchestrates logical workstreams using available GitHub, research, and CI tools. These assignments do not imply separately running GPT agents. Do not claim background execution after the active session ends.

## Coordinator responsibilities
- Read the complete `GODHOOD_MODE.md` at session start and after every task checkpoint.
- Inspect branch/HEAD, roadmap, implementation status, tasks, commits, workflow runs, logs, and artifacts.
- Assign bounded tasks, avoid conflicting edits, integrate changes, independently verify evidence, and update all project records.
- Run independent work concurrently only when tool support and file ownership make it safe.

## Workstream lanes

| Lane | Scope | Completion evidence |
|---|---|---|
| Gameplay | Blackjack, combat, classes, Trump Cards, bosses, modes, progression, save/recovery | Unit + integration + game-flow tests and inspected logs |
| Visuals | Cards, opponents, environments, lighting, VFX, animation, cinematics | In-engine integration, visual regression/runtime evidence, performance checks |
| Audio | Music, SFX, ambience, routing, mix, accessibility | Audio integration tests, state-transition checks, runtime evidence |
| Android | Mobile UX, touch, safe areas, performance, APK, emulator/device | APK signature/package/ABI/integrity checks plus separate install/launch/gameplay evidence |
| Windows | Desktop UX, controls, export, runtime | Export/package checks plus actual executable launch and gameplay evidence |
| QA/Security | Independent regression, save integrity, crash/leak, security, release | Reproducible test results, inspected logs, documented findings |
| Research | Current docs, technical comparisons, risks and recommendations | Source links, date checked where relevant, clear fact/hypothesis distinction |

## Task board

Tasks are added below with IDs and updated as evidence becomes available. Do not mark a task complete based only on a workstream report.

| ID | Lane | Task | Status | Owner / file boundary | Acceptance evidence |
|---|---|---|---|---|---|
| QA-001 | QA/Security | Diagnose current main-branch game-flow failure and ObjectDB/freed-Tween shutdown warnings from Run #272; inspect full logs and reproduce root cause | Pending | Coordinator; inspect tests and shutdown paths before edits | Exact failing assertion/root cause, corrected tests or code, green rerun, clean shutdown evidence |
| AND-001 | Android | Verify latest API 35 emulator job; diagnose package-manager readiness/install failures | Blocked pending QA-001/current workflow inspection | Android lane; workflow/script ownership | Actual install, app launch, surviving process, screenshot/logcat |
| WIN-001 | Windows | Reconfirm strict Windows headless runtime and plan interactive launch/gameplay validation | Pending | Windows lane | Actual runtime logs and documented boundary between headless and interactive checks |
| ART-001 | Visuals | Continue production opponent/card/environment art and complete animation gaps | Pending | Visual lane; assets/scenes ownership | Integrated in-game assets and visual/runtime evidence |
| AUD-001 | Audio | Replace procedural placeholders with cohesive designed/licensed music, ambience, and SFX | Pending | Audio lane; audio assets/director ownership | Integrated audio library, settings/mix tests, runtime evidence |
| REL-001 | QA/Security | Release gate: performance, accessibility, save/recovery edge cases, versioned release packaging | Pending | Coordinator after platform gates | Full test matrix, inspected artifacts, release notes and install instructions |

## Per-task report template

For each task, record:
- **Task ID / status**
- **Repository HEAD before and after**
- **Files inspected and changed**
- **Implementation and design decisions**
- **Tests and workflows actually run**
- **Exact workflow/run IDs, commit SHAs, log evidence, artifact IDs/links**
- **Failures, unresolved risks, and next action**
- **Coordinator review result**

## Status vocabulary
- `Pending`: not started.
- `In progress`: implementation or investigation underway.
- `Blocked`: dependency or external limitation prevents progress; explain why.
- `Needs review`: implementation exists but coordinator verification is incomplete.
- `Verified`: acceptance criteria passed and evidence was inspected.
- `Deferred`: deliberately postponed with a documented reason.

Never convert a failed or skipped check into a pass. CI export is not device/runtime gameplay verification. Physical Android testing is separate from emulator testing. Windows headless startup is separate from interactive Windows gameplay.

## Task contract template

For every new task, record:
- **Objective / player value:**
- **Scope / out of scope:**
- **Dependencies:**
- **Affected files / ownership:**
- **Acceptance criteria:**
- **Required tests and platform checks:**
- **Risk / rollback:**
- **Evidence required:**
- **Status / coordinator review:**

## Prioritization policy

P0: data loss, security exposure, crash, broken core gameplay, release-blocking regression.
P1: major feature gaps, platform compatibility, critical UX/accessibility/performance defects.
P2: quality improvements, presentation polish, maintainability, non-blocking enhancements.
P3: optional experiments and low-impact refinements.

Re-score when new evidence changes severity or dependencies. Do not use priority labels to conceal a blocker.

## Build and failure policy

Never mark running/queued builds as passed. On failure, record the first causal error, inspect full relevant logs, identify root cause, fix it, add regression coverage, and rebuild. Infrastructure failures must be distinguished from code failures. Bound retries and document unresolved external blockers.

## Evidence policy

A workstream report is a claim, not evidence. Coordinator review must inspect diffs, test output, workflow logs, artifact metadata and (where required) runtime evidence. Distinguish source/import checks, automated tests, CI exports, emulator runtime, physical-device runtime, Windows headless runtime, and interactive Windows gameplay.
