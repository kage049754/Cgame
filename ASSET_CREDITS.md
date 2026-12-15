# Asset Credits and Provenance — BLACKJACK REQUIEM

Record every third-party asset before integrating it into a release.

| Asset / file | Creator | Source URL | License | Attribution required | Modifications | Redistribution / commercial-use notes | Status |
|---|---|---|---|---|---|---|---|
| | | | | | | | |

## Rules
- Prefer original assets created for this project.
- Record generated/procedural assets as generated or procedural; do not imply they are recorded performances or third-party licensed packs.
- Verify the exact license and its conditions from the source. A download page or search snippet alone is insufficient.
- Check attribution, redistribution, modification, commercial-use, and share-alike requirements.
- Do not include assets with unknown provenance or incompatible terms in release builds.
- Preserve license files and attribution notices where required.
- Record fonts, sound effects, music, textures, models, plugins, code snippets, and other bundled third-party materials.

## Original procedural audio
- **Assets:** Twelve gameplay sound-effect cue profiles: card draw, selection, win, loss, reward, route, boss intro, victory, defeat, attack, shield, and heal.
- **Source / creator:** Original procedural synthesis implemented in `scripts/audio_director.gd` for BLACKJACK REQUIEM.
- **Format / integration:** Generated as AudioStreamWAV resources once at AudioDirector startup and cached for playback through the SFX bus.
- **Third-party source / license:** None. No external recordings, sample packs, or third-party audio files are used for these cues.
- **Limitations:** These are procedural first-pass effects, not final recorded, commissioned, or licensed production audio. Adaptive music and ambient audio remain separate unfinished requirements.
- **Verification:** Run #300 game-flow checks verify all twelve cue resources, distinct waveforms, cache reuse, and shutdown cleanup.
