# Technical Decisions — BLACKJACK REQUIEM

Record consequential architecture and dependency decisions here.

## Decision record template
- **ID / date / status:**
- **Context and problem:**
- **Constraints:** Android, Windows, Godot version, offline-first behavior, free/local preference, performance and accessibility.
- **Options considered:**
- **Evidence and sources:** authoritative links and date checked where freshness matters.
- **Decision and rationale:**
- **Trade-offs / risks:**
- **Implementation references:**
- **Verification evidence:**
- **Revisit triggers:**

Separate confirmed facts, measured results, assumptions, and recommendations. Do not record an unverified proposal as an adopted architecture decision. Update or supersede decisions when evidence changes.

## AUDIO-001 — Wait for AudioServer playback release before shutdown
- **ID / date / status:** AUDIO-001 / 16 December 2026 / Adopted and verified.
- **Context and problem:** Run #285 emitted leaked AudioStreamWAV and AudioStreamPlaybackWAV instances and orphan SFX/Music/Ambience StringNames during game-flow shutdown. The earlier fixed 0.15-second wait and immediate player destruction did not reliably guarantee AudioServer playback references had been released.
- **Constraints:** Godot 4.4.1; Android and Windows; headless CI uses a Dummy audio driver; preserve current SFX/music/ambience behavior and independent volume buses.
- **Options considered:** (1) Fixed delay after stop; (2) stop and detach streams, then poll WeakRefs to active AudioStreamPlayback objects across process frames; (3) remove audio bus routing entirely. Option 3 would regress independent mix controls and was rejected.
- **Evidence and sources:** Godot 4.4 AudioStreamPlayer docs: https://docs.godotengine.org/en/4.4/classes/class_audiostreamplayer.html. Godot AudioServer remove_bus API: https://docs.godotengine.org/en/4.4/classes/class_audioserver.html. Godot issue #76745 documents asynchronous playback-reference release and reports that waiting for WeakRefs to clear across process frames avoids shutdown leaks with the Dummy audio driver: https://github.com/godotengine/godot/issues/76745 (checked 16 December 2026).
- **Decision and rationale:** Kill the music transition tween; capture WeakRefs for active SFX/music/ambience playbacks; stop players and detach streams; wait up to 120 process frames for all playback WeakRefs to clear; free players; wait a frame; remove only audio buses created by this AudioDirector; return failure and push an error if playback references do not clear. Keep a synchronous cleanup fallback for unexpected scene teardown.
- **Trade-offs / risks:** A bounded wait prevents indefinite shutdown. If the audio server cannot release a playback within 120 frames, shutdown reports failure rather than hiding the leak. Runtime-owned bus tracking avoids deleting project-defined buses.
- **Implementation references:** scripts/audio_director.gd, tests/test_game_flow.gd.
- **Verification evidence:** Run #290 (49624273401) on commit 845371d937dd0000a8ff6ff4878dfc13ba8916b6: all automated suites and game-flow passed; game-flow shutdown returned true; no AudioStreamWAV, AudioStreamPlaybackWAV, ObjectDB or SFX/Music/Ambience orphan diagnostics; Android ARM64/x86_64 APK and Windows exports passed; Windows headless runtime exited 0 in 2.33 seconds without resource-leak diagnostics. Android emulator installation remains separately in progress.
- **Revisit triggers:** Godot engine upgrade, changes to audio playback ownership, introduction of AudioEffect/GDExtension audio resources, or a new shutdown leak in platform runtime logs.
