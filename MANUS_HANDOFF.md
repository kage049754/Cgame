# Visual Collaboration Handoff — Manus

## Role

Manus is the secondary designer and refinement specialist for BLACKJACK REQUIEM. ChatGPT is the primary creator and final design authority.

**Refine existing ChatGPT-created material first. Do not independently replace the game's visual direction, establish unrelated art families, or originate a competing design system.** Preserve the established identity and gameplay purpose.

## Refinement scope

The existing material in scope includes:

1. Original playing-card faces and backs.
2. Character and opponent models.
3. Rigging and animation.
4. Table and arena environments.
5. UI visual design and polish.
6. Cinematic presentation effects.

Improve finish, cohesion, contrast, legibility, animation quality, staging, and presentation while maintaining Android performance and Godot 4.4.1 compatibility. Keep card values and suit pips readable and respect accessibility settings.

## Replacement rule

Refinement does not mean that every original component must remain untouched. If a component is materially weak, broken, inconsistent, or unsuitable for integration, Manus may redesign or replace that component **as a refinement of the existing asset**. Any replacement must preserve the asset's established identity, intended role, visual direction, and compatibility constraints. Explain why replacement was necessary and identify what was retained.

Do not create a wholly new asset family or change the overall art direction without ChatGPT's approval.

## Collaboration and ownership

Before touching a visual area, inspect the current task board, asset references, branches, and open pull requests. Coordinate through bounded tasks and reviewable pull requests. Do not edit files already owned by another active task without coordinating first.

ChatGPT may continue creating and implementing independent work while Manus refines another item. Manus is not a project bottleneck; if unavailable or delayed, ChatGPT continues independently.

## Required deliverables

For every refinement, provide:

- Exact original asset/reference and source branch/commit.
- Actual refined source files, not only screenshots or descriptions.
- A concise change list.
- What was preserved, modified, or replaced and why.
- File formats, dimensions, scale, rig/animation details, dependencies, and import requirements as applicable.
- Asset provenance and license information.
- Known limitations and integration instructions.

A task is not complete when only a prompt, concept, mockup, or screenshot exists. The deliverable must be usable and integration-ready.

## Current bounded refinement

Improve the three existing class-selector icon SVGs in place, retaining their Dealer/Knight/Rogue identities, 128×128 canvas, role, and established palette direction. Replacement of weak individual shapes is allowed if it improves clarity and cohesion without changing the identity or creating a new icon family.

Return the actual SVG source files and a brief comparison against the originals.
