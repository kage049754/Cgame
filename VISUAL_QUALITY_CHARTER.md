# VISUAL QUALITY CHARTER — BLACKJACK REQUIEM

**Applies to:** ChatGPT, LMArena, and every future contributor.
**Authority:** Owner direction. This is a standing project requirement, not a one-time redesign task.
**Platform:** Android only. Optimize for phones first; support tablets and unusual aspect ratios without stretching art.

## Standing directive

Continuously search for weaknesses and opportunities to improve the game's graphics, UI, UX, art direction, composition, typography, animation, VFX, lighting, materials, cards, opponents, environments, transitions, and overall presentation. Do not wait for the owner to identify each defect. Every ARISE/session must include a visual-quality pass: inspect current source and the latest available runtime screenshots/video, identify the highest-impact weakness, propose a better solution, and either implement it or record a concrete, prioritized task with evidence and rationale.

A design is not finished merely because it compiles, looks acceptable in source code, or has been approved by the other AI. Keep looking for the next meaningful improvement.

## Required inspect → critique → improve → verify loop

1. **Inspect the real product.** Read current art/UI direction, task board, relevant scenes/scripts/assets, and latest available Android emulator screenshots or runtime evidence. Capture portrait and landscape; include tablet/large aspect ratios when the pipeline supports them. Never use an old screenshot as proof of the current branch.
2. **Research with purpose.** Look for current mobile game UI, premium card-game presentation, dark-fantasy art direction, Android interaction/accessibility, 3D rendering, animation, and performance references when they can improve a concrete decision. Prefer primary design case studies, official Android/engine documentation, and credible production breakdowns. Record links and the date checked in the relevant task/review log. Extract principles; do not copy proprietary layouts, characters, card faces, logos, illustrations, textures, or other protected assets.
3. **Critique independently.** ChatGPT and LMArena must state what is weak, why it is weak, and what should change. Do not rubber-stamp the other AI. Challenge assumptions, compare alternatives, and record disagreements and the reason for the final choice. A lack of response from the other AI is not agreement.
4. **Prioritize.** Prefer changes that improve visual hierarchy, card readability, gameplay clarity, immersion, touch usability, consistency, accessibility, or performance. Fix structural problems before decorative polish. Avoid adding effects merely because they look impressive in isolation.
5. **Implement.** Make concrete source, scene, material, texture, animation, layout, or asset changes. Keep original art direction coherent. Avoid placeholder-looking UI, generic stacked form panels, arbitrary gradients/glows, excessive borders, clutter, tiny labels, and unnecessary ornament.
6. **Verify on Android.** Run relevant Godot tests and Android builds. Install and launch the exact APK on the emulator, exercise affected screens/flows, capture screenshots, inspect logs, and compare against the prior baseline. Check portrait, landscape, cutouts/safe areas, touch targets, text scale, and layout adaptation. Physical-device validation is a separate gate and must never be implied by emulator success.
7. **Iterate.** Fix failures from actual logs, rebuild, inspect the new APK and screenshots, and continue to the next highest-value issue. Do not stop after the first visual pass or at compile success.
8. **Record truthfully.** Update `AGENT_TASKS.md`, `ROADMAP.md`, `IMPLEMENTATION_STATUS.md`, and/or `AI_REVIEW_LOG.md` as appropriate. Include commit SHA, files, screenshots/artifact links, tests, known defects, and next action. Use Pending/In progress/Needs review/Verified accurately.

## Visual product principles

- **The cards and table are the stars.** The 3D table, original card faces/backs, hands, and opponent presentation should create the identity. UI supports the game and must not obscure the play space.
- **Premium dark-fantasy, not generic casino UI.** Maintain a distinctive, restrained visual language: deep plum/charcoal, rich felt greens, antique gold, parchment typography, and limited crimson for danger or deliberate emphasis. Refine material, light, texture, depth, and typography rather than relying on thick borders and glow.
- **Strong hierarchy.** At a glance, players should understand whose turn it is, their hand and score, dealer/opponent state, health, wager/resources, and the available action. Secondary statistics and decorative lore must not compete with the decision.
- **Purposeful responsive composition.** Portrait and landscape may use different compositions. Use safe areas, sensible content width, consistent spacing, readable scaling, and non-distorted card/table proportions. Tablets should use the additional space meaningfully rather than simply stretching a phone layout.
- **Touch-first interaction.** Primary actions belong in reachable thumb zones, have comfortable hit areas, clear enabled/disabled/pressed states, and never rely on hover. Avoid accidental destructive actions and ambiguous icon-only controls.
- **Readable at real device scale.** Check contrast, font size, line length, card ranks/suits, status labels, and feedback on actual emulator resolution. Avoid tiny gold-on-black text and low-contrast decorative labels.
- **Motion communicates state.** Use deliberate card dealing, flips, reveals, transitions, hit feedback, opponent tells, reward reveals, and results motion. Keep animation brief, coherent, skippable where appropriate, and performant. Avoid motion that delays input or obscures important information.
- **Consistent system.** Lobby, class selection, Survival/Dungeon Run, active table, route/reward choices, boss encounters, pause, settings, results, and progression should feel like one authored game. Reuse tokens, typography, spacing, component behavior, and icon language.
- **Originality and provenance.** Create original assets or use assets with documented licenses. Record provenance/credits. Do not use another game's screenshots or extracted assets as production art.
- **Performance is part of visual quality.** Profile GPU/CPU/memory and loading on Android. Optimize textures, materials, draw calls, shaders, transparency, particles, shadows, and animation without destroying the intended look.

## Screen-by-screen review checklist

- **Lobby:** memorable title treatment; table/opponent visible; clear mode and class selection; no generic settings-dialog composition.
- **Active gameplay:** cards remain largest/highest-contrast focal elements; player/dealer hands and scores are unambiguous; current turn and health are obvious; actions are reachable and visually distinct.
- **Cards:** consistent proportions, readable ranks/suits at phone scale, coherent backs/faces, clean shadows and perspective, no overlap/clipping, correct reveal states.
- **Opponents/bosses:** recognizable silhouette and expression/pose; coherent lighting/materials; meaningful idle/attack/damage/defeat animation; no placeholder geometry in final-facing views.
- **Route/reward:** choices are comparable and understandable; consequence/effect is legible; selected/focused state is clear; long text does not overwhelm.
- **Results/progression:** win/loss and reward feedback are immediate; summary hierarchy is clear; next action is obvious; transitions feel intentional.
- **Settings/accessibility:** touch-friendly controls, readable labels, clear audio/display/accessibility options, consistent back/navigation behavior.
- **All screens:** no clipping, overlaps, cutout collisions, unreadable text, inconsistent padding, accidental tap zones, or unexplained visual state.

## Required review record

For each substantial visual pass, record:
- Review ID, date, branch and exact HEAD SHA.
- Screens/screenshots inspected and device/aspect ratio.
- Three strongest defects, ranked by player impact.
- Research references (when used) and the principles extracted.
- ChatGPT critique and LMArena critique separately; identify non-response explicitly.
- Decision and rationale, including rejected alternatives.
- Exact implementation and asset files changed.
- Before/after screenshots or video artifact links.
- Godot test, Android build, emulator install/launch and runtime evidence.
- Remaining issues and next visual improvement.

## Definition of done

Visual quality is an ongoing workstream, never globally complete. A specific visual task is Verified only when the intended change is visible in the exact tested Android build, relevant interactions work, screenshots have been inspected at the required aspect ratios, regressions are clear, and evidence is recorded. If any of these are missing, the task remains In progress or Needs review.

**Default behavior:** whenever an AI receives ARISE/GO/CONTINUE for this project, it must include visual inspection and identify or implement the next meaningful graphics/UI/design improvement while continuing the rest of the roadmap. Do not wait for a separate request.
