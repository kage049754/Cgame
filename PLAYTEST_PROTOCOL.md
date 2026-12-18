# BLACKJACK REQUIEM — Player Playtest Protocol

**Purpose:** Validate the actual player experience, not just code paths or CI exports. Use this protocol for physical Android and interactive Windows sessions. Do not mark a scenario passed unless someone performed it on the named target.

## Test record

- **Build / commit SHA:**
- **Platform / device / OS:**
- **Screen resolution, aspect ratio and display scale:**
- **Input:** Touch / Mouse + keyboard / Controller
- **Tester / date:**
- **Fresh install or upgraded save:**
- **Session duration:**
- **Result:** Pass / Fail / Blocked
- **Evidence:** Screenshot, video, log, save fixture or issue link

Record exact steps, expected result, observed result and severity for every failure. Keep the original save before testing recovery. Use a disposable test profile for destructive/corruption scenarios.

## A. Install, first launch and main menu

1. Install the exported build, launch it from a clean start, and confirm the main scene appears without a network/account requirement.
2. Confirm the first screen explains the game and exposes class selection, Survival, Dungeon Run, audio settings and accessibility settings.
3. Check that all content is reachable at the device's actual resolution. Scroll the menu deliberately; verify the scroll indicator/gesture is discoverable and the last controls are not hidden behind system bars or cutouts.
4. Change class, music/SFX/ambience volume and enable states, high contrast, text scale and reduced motion. Leave and reopen settings; verify persistence.
5. Confirm text is readable at normal and enlarged scale, cards remain legible, and controls do not overlap or become unreachable in landscape.
6. Repeat at available alternate aspect ratios or window sizes. Capture any clipped panel, hidden control, unreachable button, keyboard obstruction or unsafe inset.

## B. Survival — complete core blackjack loop

1. Start a fresh Survival run with each class at least once across the test campaign. Verify the class identity, passive and active ability are understandable and visibly/ mechanically different.
2. Play at least ten hands in total. Record examples of natural blackjack, ordinary win, loss, push, player bust and dealer bust. Verify health/damage/result feedback matches the outcome.
3. Exercise Hit, Stand and Double Down. Where valid hand states occur, exercise Split, Surrender and Insurance. Do not force impossible states; record if an action is not offered when it should be.
4. Use multiple Trump Cards, including a defensive or recovery effect. Verify usage limits, resource costs, result feedback and interaction with class abilities.
5. Confirm opponent scaling, opponent-specific mechanics, health changes and encounter transitions are understandable and do not silently reset hand state.
6. Reach a run end, inspect the summary/personal record, then start another run. Confirm restart does not inherit cards, health or temporary upgrades from the previous run.

## C. Dungeon Run — routes, rewards and boss

1. Start a Dungeon Run and complete the first encounter.
2. Choose a reward and inspect its exact effect. Confirm the selected upgrade persists and is not granted twice after a screen transition.
3. Choose each available route type during separate runs. Verify Sanctuary, Treasure and Elite modifiers change the next room as described.
4. Continue through all three authored encounters and reach the Reaper. Verify the final boss identity, boss mechanics, health scaling, special effects and defeat/victory state.
5. Test a failed run and a successful run. Confirm route, reward and encounter state does not leak into a new run.

## D. Save, Continue Run and recovery

1. Save a Survival run during an active hand, close the app normally, relaunch and use Continue Run. Verify mode, cards, score, health, opponent, class, upgrades and audio state are restored.
2. Repeat with a Dungeon run pending a route choice and with a reward pending.
3. Repeat after the app is backgrounded and resumed. Where safe, force-stop the disposable test session and relaunch to check the documented save boundary.
4. Use a copied/disposable save fixture to test malformed JSON, unsupported version and missing fields. Verify graceful rejection/recovery and never destroy a real user save.
5. Start a clean new run after recovery and confirm no corrupted or stale temporary state remains.

## E. Audio, accessibility and system interruptions

1. Listen to menu, active hand, Survival intermission, Dungeon intermission and Reaper ambience/music transitions. Verify no silence gap, doubled loop, harsh peak or audio that masks card/result cues.
2. Mute music, SFX and ambience independently. Change states while muted, re-enable and verify the latest state resumes.
3. Exercise reduced motion, high contrast, every text scale, haptic toggle and focus/navigation with the available input device.
4. Receive a system interruption, background the app, lock/unlock the device, rotate only if supported, and return to play. Check for layout corruption, duplicate audio, stuck input or lost state.

## F. Sustained play and performance

1. Play for at least 10–15 minutes on a physical Android device and in an interactive Windows session.
2. Record launch-to-menu time, observed frame pacing during ordinary play and demanding encounters, memory trend if available, battery/temperature observations, loading stalls and any crash or freeze.
3. Repeat an opponent transition, boss animation, card dealing sequence and run restart multiple times. Look for accumulated nodes, duplicated audio, visual leftovers or memory growth.
4. Do not turn a small emulator startup-frame sample into an FPS benchmark. Capture sustained measurements on the target.

## G. Windows interactive validation

1. Launch the exported executable normally (not only with `--headless`). Use mouse and keyboard to navigate every menu and complete at least one Survival and one Dungeon segment.
2. Verify focus order, hover/pressed states, keyboard activation, mouse targets, fullscreen/windowed switching, resize behaviour and supported display scaling.
3. Verify save/Continue Run, settings persistence, audio and graceful close/relaunch.
4. Confirm the application remains responsive and no important UI is clipped at the tested window sizes.

## Acceptance rules

- No crash, softlock, lost valid save, duplicated reward, impossible route, stuck overlay or permanently unreachable control.
- Core blackjack actions and displayed result/damage must agree with the game rules.
- Survival and Dungeon Run must each be completable through their intended loops.
- Settings must persist and work independently; reduced motion must not break access to information.
- Performance and usability are judged on the actual target. A CI emulator smoke or Windows headless launch alone is not a player-acceptance pass.
- Every failure becomes a reproducible issue with severity, exact build, target, steps, expected/actual result and supporting evidence.
