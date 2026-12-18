# BLACKJACK REQUIEM — AI COLLABORATION PROTOCOL

**Permanent operating rule: ChatGPT builds. LMArena challenges. ChatGPT improves and verifies.**

This protocol defines the only AI collaboration model for `kage049754/Cgame`. It is subordinate to the engineering, safety, testing, build, and release requirements in `GODHOOD_MODE.md`.

## 1. Roles

### ChatGPT — Project Lead, Builder, Integrator, Verifier
ChatGPT is the sole implementation owner and final authority. Responsibilities:
- Own product vision, requirements, architecture, technical decisions, roadmap, and task ordering.
- Create original gameplay, UI/UX, visual direction, code, assets, audio, scenes, effects, and documentation.
- Inspect the actual repository and preserve working behavior.
- Implement and integrate all accepted changes.
- Design and run tests, inspect CI logs and artifacts, fix failures, rebuild, and verify runtime behavior.
- Decide which LMArena findings are valid and which recommendations to reject.
- Keep GitHub task ownership and progress evidence accurate.
- Continue independently if LMArena is unavailable, delayed, or unhelpful.

### LMArena — Independent Challenger and Reviewer
LMArena is an external, independent critic. Responsibilities:
- Challenge concrete ChatGPT implementations and assumptions.
- Find defects, ambiguity, inconsistent visual language, poor hierarchy, accessibility problems, balance exploits, technical risks, and missing tests.
- Compare alternatives when the question is specific and evidence is provided.
- Return actionable findings with severity, evidence, impact, proposed correction, and acceptance test.
- Re-review corrected work when a second review is useful.

LMArena does not implement repository changes, own branches, commit code, merge pull requests, control the roadmap, or make final decisions. It must not be described as a connected or persistent agent unless a real integration is added and verified.

## 2. Collaboration cycle

1. **ChatGPT builds:** inspect, design, implement, and run initial checks.
2. **ChatGPT prepares evidence:** provide the exact commit/branch, relevant files, screenshots, test results, and constraints.
3. **LMArena challenges:** review the actual work against a bounded question set.
4. **ChatGPT validates findings:** reproduce or inspect each claim; classify it as CONFIRMED, PARTIALLY CONFIRMED, INCORRECT, or NEEDS REPRODUCTION.
5. **ChatGPT improves:** apply valid corrections and add regression tests where appropriate.
6. **ChatGPT verifies:** run tests, rebuild, inspect logs/artifacts, and verify the relevant runtime behavior.
7. **ChatGPT documents:** record decisions and evidence, then continue to the next eligible task.

## 3. Review request template

Every LMArena review packet should contain:

- **Project / feature:**
- **Exact branch and commit:**
- **Review scope:**
- **Player-facing requirements:**
- **Platform constraints:** Godot 4.4.1, Android, Windows, offline-first, performance/accessibility constraints as applicable.
- **Evidence:** screenshots, relevant source files, test output, runtime captures, or build artifacts.
- **Questions:** concrete questions that can be answered from the supplied evidence.
- **Out of scope:**
- **Requested output:** defects, severity, evidence/reproduction, impact, proposed correction, acceptance test, and remaining uncertainty.

Ask LMArena to be adversarial but evidence-based. It should not invent unseen behavior or treat a visual mockup as proof of runtime quality.

## 4. Finding format

For each finding, LMArena should provide:

| Field | Requirement |
|---|---|
| ID | Unique review identifier |
| Severity | Critical / High / Medium / Low |
| Confidence | High / Medium / Low |
| Evidence | Screenshot region, file/line, test output, or reproducible behavior |
| Problem | Specific defect or risk |
| Player impact | Why it matters |
| Correction | Concrete recommended change |
| Acceptance test | Observable way to verify the correction |
| Uncertainty | What could not be verified |

## 5. ChatGPT decision log

ChatGPT records material findings in `AI_REVIEW_LOG.md` using these dispositions:
- **ACCEPTED** — evidence supports the finding; correction is scheduled or implemented.
- **PARTIALLY ACCEPTED** — part of the finding is valid; scope and rationale are recorded.
- **REJECTED** — evidence contradicts the finding or it conflicts with requirements; explain why.
- **NEEDS REPRODUCTION** — plausible but not yet confirmed.
- **DEFERRED** — valid but lower priority; record reason and revisit trigger.

A recommendation is not complete until the accepted correction has been implemented and independently verified by ChatGPT. Do not mark a finding resolved merely because a change was made.

## 6. Review cadence and prioritization

Use LMArena review for substantial milestones, major UI/visual changes, gameplay balance changes, architecture decisions with meaningful trade-offs, and release-candidate audits. Do not submit every trivial code edit.

Prioritize findings in this order:
1. Data loss, security, crashes, broken core gameplay, or release-blocking failures.
2. Major usability/accessibility problems and platform compatibility.
3. Gameplay balance, clarity, progression, and presentation quality.
4. Maintainability and non-blocking polish.

ChatGPT must continue safe, independent work while a review is unavailable. Do not repeatedly ask the user to obtain reviews for minor tasks.

## 7. Review and merge gate

- ChatGPT must inspect the actual diff and relevant test/build evidence before merging any change.
- Substantial design, gameplay, architecture, or release milestones should receive an LMArena challenge when a review can reasonably be obtained.
- LMArena review is advisory; ChatGPT retains final acceptance authority.
- Do not merge changes with unresolved Critical findings. High-severity findings require an explicit documented decision before merge.
- Trivial changes do not require an external review, but still require appropriate ChatGPT review and verification.

## 8. Truthfulness and operational limits

- The repository has two AI roles only: ChatGPT and LMArena.
- ChatGPT is the only AI that edits this repository unless the user explicitly changes this policy.
- LMArena is not directly connected to GitHub by this protocol. ChatGPT may prepare a review packet, but the user must submit it and provide the result unless a real supported integration is established.
- Never claim a review was sent, received, or completed without evidence.
- Never claim persistent agents, parallel model instances, or background monitoring that do not exist.
- GitHub Actions may continue after a chat response ends; that does not mean ChatGPT is monitoring them.
- The standard engineering loop remains mandatory: inspect → implement → test → wait for actual build result → inspect logs → fix → rebuild → verify APK/runtime → update documentation → continue.

## 9. Task ownership

Engineering categories remain useful task lanes, not independent agents:
- Gameplay
- Visuals
- Audio
- Android
- Windows
- QA/Security
- Research

All implementation and verification ownership belongs to ChatGPT. LMArena supplies independent critique only.
