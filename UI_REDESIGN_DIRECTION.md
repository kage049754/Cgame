# BLACKJACK REQUIEM — Android UI Redesign Direction

**Status:** Active redesign; first lobby iteration implemented, not yet visually approved.

## Reference research

This direction is informed by mobile card-game and dark-fantasy interface references, especially:
- [WSC Spades mobile game case study](https://www.designstudiouiux.com/case-study/gaming-mobile-app-design/) — restrained dark palette, premium card treatment, coherent lobby-to-match language.
- [Mobile game UI principles](https://sunstrikestudios.com/en/blog/what-is-game-ui/) — readable hierarchy, thumb-friendly controls, safe areas and feedback.
- [Android large-screen game guidance](https://developer.android.com/games/develop/multiplatform/letterboxing) — aspect-aware layout, safe areas and avoiding distorted camera/card proportions.
- [Game UI design for mobile](https://www.floow.design/blog/how-to-make-a-game-app-ui) — gameplay-first screens, portrait/landscape thumb zones, and keeping the central play area clear.
- [Asmodee art and UI guidance](https://doc.asmodee.net/art-and-ui) — define a consistent art direction and map in-game/out-of-game flows before adding decoration.

These references are used for general design principles only. Do not copy protected layouts, art, icons, logos, or branded assets.

## Art direction

**A forbidden high-stakes table hidden inside a ruined gothic casino.**

- Surfaces: near-black plum, charcoal, smoked wood and deep forest green felt.
- Accents: restrained antique gold; parchment/ivory text; crimson reserved for danger, damage and Dungeon Run emphasis.
- Materials: worn brass, dark lacquer, subtle etched borders, tactile cards and low-intensity candlelight.
- Typography: one distinctive display face for game identity, highly legible sans-serif for controls and game state.
- Motion: concise card dealing, hoverless touch feedback, clear result transitions; never delay a player action for decoration.
- Avoid: generic app-like button stacks, flat empty panels, excessive gold borders, unreadable tiny labels, oversized paragraphs, noisy gradients, and random decorative clutter.

## Screen hierarchy

1. **Lobby:** game identity, class choice, two equally clear mode choices, Continue only when a run exists, settings secondary.
2. **Mode details:** concise explanation of the selected mode and what persists between encounters.
3. **Gameplay table:** cards are the visual hero. Keep player hand and primary actions in the lower thumb zone, dealer/opponent above, health and encounter context readable, secondary systems compact.
4. **Decision overlays:** insurance, rewards, builds and route choices use one consistent modal/card grammar and never hide critical state.
5. **Run results:** clear outcome, run summary and next action; distinguish permanent progression from run-only rewards.
6. **Settings:** grouped audio and accessibility controls with consistent back/close behavior.

## Android layout rules

- Android phone-first; adapt to tablets and unusual aspect ratios.
- Respect cutouts, rounded corners, system bars and the existing safe-area layout.
- Do not stretch cards, typography, circular controls or the 3D table. Use responsive composition/camera framing.
- Minimum touch target 48dp where practical; provide comfortable separation between destructive/irreversible actions.
- Test portrait and landscape deliberately; do not assume one orientation fits every screen.
- Support text scaling and high contrast without clipping or hiding controls.
- Keep all core state visible at normal viewing distance; secondary details can be opened on demand.

## Iteration and acceptance

Every screen iteration must be checked in this order:
1. Inspect source and current emulator screenshots.
2. Implement a focused layout/style pass without changing game rules.
3. Run the complete Godot test suite and Android export.
4. Install/launch the exact APK in the Android emulator and capture screenshots.
5. Inspect portrait, landscape and tablet/large-aspect screenshots for clipping, hierarchy, readability and card proportions.
6. Fix issues from actual screenshots/logs, rebuild, and repeat.
7. Keep physical-device validation separate until an actual phone test is performed.

The initial lobby implementation is only a foundation. The active gameplay HUD, hand/card presentation, action controls, route/reward overlays, results and settings still require screenshot-led redesign and regression testing.


## Gameplay HUD evidence gate

The lobby overflow gate is now verified, but lobby screenshots are not evidence of active-gameplay readability. Before changing the HUD, capture the real production gameplay panel on Android with a deterministic fixture: player hand A-spade/7-heart, dealer K-club/6-diamond with the hole card concealed, player 16/20 health, opponent 14/18 health, and visible shield/damage effects. The preview must bypass ActiveRunStore writes. Review card prominence, opponent/health hierarchy, status density, and thumb-reachable primary versus contextual secondary actions from the exact 2400×1080 screenshot. Keep 48 dp minimum action targets and preserve a clear 3D table focal area.


## Gameplay HUD first-screenshot findings

Run #794's 2400×1080 Android screenshot (artifact 17266400638) shows the full-screen gameplay panel at 88% opacity, suppressing the table; two side-by-side hand panels; small 48×70 logical cards; a dense effects line; and nine flat action controls. The next iteration separates primary Hit/Stand/Double from secondary tactical actions, enlarges cards, stacks dealer/player zones, aligns health to opposite edges, and lowers overlay opacity so the table remains visible. Revalidate at 1600×720 logical landscape before acceptance.


## Gameplay HUD layout correction after first no-scroll failure

The first stacked layout overflowed because each hand zone still used a vertical heading/cards/summary/score column. Keep dealer above player, but make each zone a horizontal band with identity and card summary at the left, larger cards centered, and total at the right. This preserves table-oriented hierarchy while reducing the combined hand height. Test the exact 1600×720 landscape viewport for no vertical scrolling.


## Gameplay HUD Run #796 review

The first compact-band screenshot is structurally better: the table is visible, dealer and player hands are stacked, cards are larger, health is split to opposing edges, and primary actions are separated from tactical actions. The card group still sits left of the table center; center the Visuals HFlow by allowing it to be the only expanding child between fixed-width identity and score columns. Reduce hand-band opacity to 42% and shorten effect names to compact chips while preserving the same underlying values. Do not increase vertical content height; the 1600×720 viewport currently fits exactly.


## Final size and contrast refinement

Run #799's 2400×1080 screenshot confirms the centered hand bands and table visibility. The next iteration increases card faces from 76×110 to 88×126 logical, raises Hit/Stand/Double touch targets to 64 logical pixels, keeps tactical controls at 48, and lowers the full-screen and hand-band scrims. Preserve the 1600×720 no-scroll acceptance gate.


## Run #808 exact gameplay screenshot review — 19 December 2026

- Evidence: Android runtime artifact `17269724997`, `gameplay-hud-preview/blackjack-requiem.png`, 2400×1080 (1600×720 logical).
- Technical improvements confirmed: 88×126 logical cards, 64dp primary actions, 48dp secondary actions, distinct primary/tactical rows, centered player cards, and no vertical scrollbar at the landscape target.
- Visual rejection: only a tiny Dealer face/hat sliver is visible between the dealer cards; the upper-body silhouette is not readable. Both hand bands occupy almost the full viewport and visually flatten the table; the effect summary remains a plain ticker. The isolated Dealer rig preview confirms the model is present, so this is a staging/overlay issue.
- The UI-REDESIGN-004 card/action/no-scroll foundation remains in place, but final visual acceptance is withheld until the Dealer and table composition are corrected.

## UI-REDESIGN-005 — opponent staging and compact hand bands

- Keep the table as the hero and give the opponent a readable focal silhouette above the dealer cards. Do not solve an overlay problem by rebuilding the character model.
- Hand panels must be centered, responsive and constrained to the available content width, with a maximum of 1180 logical pixels. Preserve enough room for identity, card flow and score without clipping.
- Reduce panel scrim and border dominance so the table and 3D opponent remain visible behind/around the cards. Keep text/card contrast intact.
- The gameplay camera is adjusted to a steeper top-down angle and the opponent stage is moved slightly farther back and enlarged. Inspect the exact screenshot to ensure the Dealer face/upper silhouette is visible without colliding with the effects line, header, table edge or player hand.
- Automated assertions cover panel width/centering, scrim alpha, projected Dealer-face position, five-card visual bounds, split-hand status/active-hand rendering, alternate landscape widths and long-status no-scroll. Physical safe-area/cutout review remains manual. Screenshot review is mandatory; node visibility alone is not acceptance.
- Preserve 88×126 cards, 64dp primary actions, 48dp secondary actions, safe areas, split-hand behavior, and no-scroll layout. Effects-chip redesign is a separate follow-up task.

## UI-REDESIGN-006 — effects chip rail and plum-charcoal table surface

- Keep the table/cards as the focal point. Move persistent effect data into a compact secondary rail; do not let it compete with the player/dealer hands or primary actions.
- Use an `EFFECTS` header and a wrapping chip row. Shape/text markers communicate meaning (`+` beneficial, `!` harmful, `•` neutral) in addition to color. Use restrained plum/charcoal and antique-gold for beneficial/neutral states; reserve deep crimson for harmful states.
- Left-align the rail to keep the Dealer/table center stage clear. At widths ≤720px cap it at 280px; on wider screens cap it at min(520px, usable viewport width − 32px). Measure text at the current accessibility scale and size chips within 72–144px; calculate the visible count from available width, a two-row maximum, and an eight-chip ceiling. Reserve an accurate touch-activatable `N MORE` button for omitted effects; its compact overlay contains every omitted label and a close control. Keep full text available in the overlay; truncate visible labels to fit their measured chip width.
- Empty effects state is a compact `CLEAR` chip. Pulse the rail only for meaningful shield/ability changes and preserve reduced-motion behavior.
- Shift the table felt from green to near-black plum/charcoal `#1B151F`; retain the existing antique-gold rim and lighting. Do not add external assets, a new shader, or decorative noise in this task.
- Design references inform hierarchy and readability only; no layouts, icons, art, branding or proprietary assets are copied. See `TECHNICAL_DECISIONS.md` for sources and trade-offs.
- Acceptance requires 640×360 at 100%/130% text scale plus 1280×720, 1600×720 and 1920×720 automated layout coverage, and a 2400×1080 Android screenshot review. Physical touch/safe-area checks remain separate.

## External HUD/accessibility research — 19 December 2026

The implementation adapts general mobile-game HUD principles rather than copying another game's layout:

- Airogel's phone-HUD guidance recommends keeping always-on status in a compact top band, short-lived prompts in a separate prompt band, and the center clear for the character/game action. It also recommends flow-based panels so changing text does not overlap separately positioned labels. Adaptation for Requiem: keep the effects rail above the table/card action area, reserve the center for the Dealer/table/hands, and let measured flow layout handle changing effect labels. Source: https://docs.airogeledit.org/docs/mobile-hud (last reviewed 2026-11-09).
- The AEVI/ONCE accessibility white paper identifies HUD customisation (including scale, background, colour and flicker) as an accessibility guideline. Adaptation for Requiem: preserve text scaling, distinct non-colour markers, reduced-motion behavior and a readable overlay; keep the rail's visual tone adjustable through the existing appearance system. Source: https://www.aevi.org.es/web/wp-content/uploads/2023/09/White-Paper-on-Accesibility.pdf#page=73.
- These are design principles, not a pixel-level template. The 640×360 landscape layout, two-row rail, 72–144px chip widths and 520px maximum are Requiem-specific constraints and still require screenshot review.


UI-006 accessibility gate: effect-chip text/fill contrast ≥7:1 and semantic marker/fill contrast ≥4.5:1 for beneficial, harmful and neutral states; marker glyphs remain distinct so meaning never relies on color alone.

- At 640×360, the left-aligned rail must end before the 320px center line; use the N MORE overlay for the full list instead of letting status chips cover the Dealer.

- Compact status rail also requires a geometric clearance check against the Dealer's projected left shoulder at 640×360; center-line clearance alone is not sufficient.
