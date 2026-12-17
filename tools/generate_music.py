#!/usr/bin/env python3
"""Generate original BLACKJACK REQUIEM adaptive music loops.

Pure Python standard library; no third-party recordings or sample libraries.
Run before Godot import/export: python3 tools/generate_music.py
All arrangements are deterministic and share a short descending motif.
"""
from __future__ import annotations

import hashlib
import math
import wave
from array import array
from pathlib import Path

SAMPLE_RATE = 22050
BPM = 80
BEAT_SECONDS = 60.0 / BPM
BAR_SECONDS = BEAT_SECONDS * 4.0
BARS = 4
DURATION = BAR_SECONDS * BARS
OUTPUT = Path("assets/audio/music")
STATES = ("menu", "survival", "dungeon", "boss", "victory", "defeat")
# Four-bar harmonic plans. Frequencies are authored from equal-tempered notes.
CHORDS = {
    "menu":    ((48, 51, 55, 58), (44, 48, 51, 55), (46, 50, 53, 56), (43, 46, 50, 53)),
    "survival":((45, 48, 52, 55), (41, 45, 48, 52), (43, 47, 50, 53), (40, 43, 47, 50)),
    "dungeon": ((43, 46, 50, 53), (39, 43, 46, 50), (41, 45, 48, 51), (38, 41, 45, 48)),
    "boss":    ((38, 41, 45, 48), (34, 38, 41, 45), (36, 40, 43, 46), (33, 36, 40, 43)),
    "victory": ((55, 59, 62, 65), (50, 53, 57, 60), (52, 55, 59, 62), (48, 52, 55, 59)),
    "defeat":  ((41, 44, 48, 51), (37, 41, 44, 48), (38, 41, 45, 48), (34, 38, 41, 45)),
}
MELODIES = {
    "menu": (72, 70, 67, 65, 67, 70, 65, 62),
    "survival": (69, 72, 76, 74, 72, 69, 67, 64),
    "dungeon": (67, 70, 74, 72, 70, 67, 65, 62),
    "boss": (62, 65, 69, 67, 65, 62, 60, 57),
    "victory": (79, 83, 86, 88, 86, 83, 79, 74),
    "defeat": (65, 62, 60, 57, 60, 62, 57, 53),
}


def midi_hz(note: int) -> float:
    return 440.0 * (2.0 ** ((note - 69) / 12.0))


def _envelope(position: float, attack: float, decay: float, sustain: float, release: float) -> float:
    if position < 0.0:
        return 0.0
    if position < attack:
        return position / max(attack, 1e-6)
    if position < attack + decay:
        return 1.0 - (1.0 - sustain) * ((position - attack) / max(decay, 1e-6))
    if position < release:
        return sustain * max(0.0, 1.0 - (position - attack - decay) / max(release - attack - decay, 1e-6))
    return 0.0


def render(state: str) -> bytes:
    if state not in STATES:
        raise ValueError(f"Unknown soundtrack state: {state}")
    frames = round(SAMPLE_RATE * DURATION)
    chords = CHORDS[state]
    melody = MELODIES[state]
    samples = array("h")
    raw: list[float] = []
    peak = 0.0
    for frame in range(frames):
        t = frame / SAMPLE_RATE
        bar = min(BARS - 1, int(t / BAR_SECONDS))
        beat_position = (t % BEAT_SECONDS) / BEAT_SECONDS
        chord_notes = chords[bar]
        # Slow bowed/pad layer: detuned partials create a restrained ensemble.
        pad = 0.0
        for index, note in enumerate(chord_notes):
            frequency = midi_hz(note)
            pad += math.sin(math.tau * frequency * t + index * 0.19) * (0.19 if index == 0 else 0.105)
            pad += math.sin(math.tau * frequency * 2.003 * t + index * 0.11) * 0.018
        pad *= 0.72 + 0.28 * math.sin(math.tau * (0.075 + bar * 0.006) * t)

        # Low pulse on the first and third beats, with a soft transient.
        beat = int(t / BEAT_SECONDS) % 4
        bass_note = chord_notes[0] - 12
        bass_frequency = midi_hz(bass_note)
        bass_env = math.exp(-((beat_position) * 5.5))
        bass = (math.sin(math.tau * bass_frequency * t) * 0.19
                + math.sin(math.tau * bass_frequency * 0.5 * t) * 0.08) * bass_env
        if beat in (0, 2):
            bass *= 1.0
        else:
            bass *= 0.42

        # A plucked eight-note motif, varied by the game state.
        step = int(t / (BEAT_SECONDS * 0.5)) % len(melody)
        step_position = t % (BEAT_SECONDS * 0.5)
        note_frequency = midi_hz(melody[step])
        pluck_env = math.exp(-step_position * 5.2) * min(1.0, step_position / 0.012)
        pluck = (math.sin(math.tau * note_frequency * t)
                 + 0.22 * math.sin(math.tau * note_frequency * 2.0 * t)
                 + 0.08 * math.sin(math.tau * note_frequency * 3.0 * t)) * pluck_env * 0.17

        # Quiet frame drum / metallic tick pattern; victory is brighter, defeat sparse.
        percussion = 0.0
        if state != "defeat" and beat in (1, 3):
            tick = math.exp(-step_position * 48.0) * math.sin(math.tau * (1850.0 if state == "victory" else 1320.0) * step_position)
            percussion += tick * (0.035 if state != "boss" else 0.055)
        if beat == 0:
            thump = math.sin(math.tau * (58.0 - 12.0 * step_position) * step_position)
            percussion += thump * math.exp(-step_position * 17.0) * (0.055 if state in ("boss", "survival") else 0.028)

        # State-specific orchestration balance.
        pad_gain = 0.58 if state in ("menu", "dungeon") else 0.46
        pluck_gain = 0.78 if state in ("menu", "victory") else 0.62
        bass_gain = 1.15 if state in ("boss", "survival") else 0.82
        value = pad * pad_gain + pluck * pluck_gain + bass * bass_gain + percussion
        # A short seam fade prevents discontinuities at the loop boundary.
        seam = min(1.0, t / 0.035, (DURATION - t) / 0.035)
        value *= max(0.0, seam)
        raw.append(value)
        peak = max(peak, abs(value))
    gain = 0.70 / peak if peak > 0.0 else 1.0
    for value in raw:
        samples.append(max(-32767, min(32767, round(value * gain * 32767.0))))
    if samples.itemsize != 2:
        raise RuntimeError("Generator requires 16-bit array('h') samples.")
    return samples.tobytes()


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for state in STATES:
        pcm = render(state)
        path = OUTPUT / f"{state}.wav"
        with wave.open(str(path), "wb") as wav:
            wav.setnchannels(1)
            wav.setsampwidth(2)
            wav.setframerate(SAMPLE_RATE)
            wav.writeframes(pcm)
        digest = hashlib.sha256(pcm).hexdigest()[:16]
        print(f"Generated {path}: {len(pcm)} bytes, {DURATION:.2f}s, sha256={digest}")


if __name__ == "__main__":
    main()
