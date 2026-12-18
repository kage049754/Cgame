#!/usr/bin/env python3
"""Generate original, deterministic BLACKJACK REQUIEM ambience loops.

Pure Python standard library. No third-party samples, recordings, or network access.
Run before Godot import/export: python3 tools/generate_ambience.py
"""
from __future__ import annotations

import hashlib
import math
import wave
from array import array
from pathlib import Path

SAMPLE_RATE = 22050
DURATION = 8.0
FRAMES = round(SAMPLE_RATE * DURATION)
OUTPUT = Path("assets/audio/ambience")
STATES = ("menu", "table", "survival", "dungeon", "boss", "victory", "defeat")
# Base frequencies and texture balances are intentionally quiet beneath music/SFX.
PROFILES = {
    "menu":    {"drone": (41.20, 61.74, 82.41), "air": 0.24, "detail": 0.035, "rate": 0.22, "tone": 164.81, "seed": 17},
    "table":   {"drone": (55.00, 82.41, 110.00), "air": 0.12, "detail": 0.024, "rate": 0.38, "tone": 220.00, "seed": 29},
    "survival":{"drone": (36.71, 55.00, 73.42), "air": 0.34, "detail": 0.020, "rate": 0.13, "tone": 146.83, "seed": 41},
    "dungeon": {"drone": (32.70, 49.00, 65.41), "air": 0.26, "detail": 0.045, "rate": 0.31, "tone": 196.00, "seed": 53},
    "boss":    {"drone": (27.50, 41.20, 55.00), "air": 0.18, "detail": 0.060, "rate": 0.52, "tone": 138.59, "seed": 67},
    "victory": {"drone": (55.00, 82.41, 110.00), "air": 0.10, "detail": 0.050, "rate": 0.18, "tone": 329.63, "seed": 79},
    "defeat":  {"drone": (29.14, 43.65, 58.27), "air": 0.30, "detail": 0.015, "rate": 0.09, "tone": 123.47, "seed": 97},
}


def _noise(seed: int) -> float:
    # Explicit LCG keeps the output deterministic across Python implementations.
    _noise.state = (1664525 * _noise.state + 1013904223) & 0xFFFFFFFF
    return ((_noise.state / 4294967295.0) * 2.0) - 1.0


_noise.state = 1


def render(state: str) -> bytes:
    if state not in STATES:
        raise ValueError(f"Unknown ambience state: {state}")
    profile = PROFILES[state]
    _noise.state = int(profile["seed"])
    frequencies = profile["drone"]
    air_gain = float(profile["air"])
    detail_gain = float(profile["detail"])
    pulse_rate = float(profile["rate"])
    detail_tone = float(profile["tone"])
    filtered_noise = 0.0
    raw: list[float] = []
    peak = 0.0
    for frame in range(FRAMES):
        t = frame / SAMPLE_RATE
        # A quiet, detuned room-tone bed with a slow breathing envelope.
        drone = (
            math.sin(math.tau * frequencies[0] * t) * 0.38
            + math.sin(math.tau * frequencies[1] * t + 0.31) * 0.22
            + math.sin(math.tau * frequencies[2] * t + 0.73) * 0.12
        )
        breath = 0.72 + 0.28 * math.sin(math.tau * (0.055 + pulse_rate * 0.08) * t)
        drone *= breath

        # Deterministic low-passed noise produces distant air/room texture, not hiss.
        filtered_noise += (_noise(0) - filtered_noise) * 0.0038
        wind = filtered_noise * air_gain

        # Each room gets one restrained identity cue with a slow envelope.
        phase = (t * pulse_rate) % 1.0
        pulse = math.exp(-phase * (3.8 if state == "boss" else 2.8))
        shimmer = math.sin(math.tau * detail_tone * t) * pulse * detail_gain
        if state == "dungeon":
            # Sparse water-like resonances, kept tonal and soft.
            shimmer += math.sin(math.tau * 392.0 * t) * math.exp(-phase * 9.0) * 0.018
        elif state == "menu":
            # A subdued clockwork overtone, not a foreground click.
            shimmer += math.sin(math.tau * 246.94 * t) * pulse * 0.012
        elif state == "boss":
            shimmer += math.sin(math.tau * (detail_tone * 2.01) * t) * pulse * 0.018
        elif state == "victory":
            shimmer += math.sin(math.tau * 493.88 * t) * pulse * 0.014
        elif state == "defeat":
            shimmer += math.sin(math.tau * (detail_tone * (1.0 - 0.08 * t / DURATION)) * t) * 0.012

        value = drone * 0.20 + wind * 0.13 + shimmer
        # Fade the first/last 80 ms to exact silence for a click-free loop boundary.
        seam = min(1.0, t / 0.08, (DURATION - t) / 0.08)
        value *= max(0.0, seam)
        raw.append(value)
        peak = max(peak, abs(value))
    gain = 0.16 / peak if peak > 0.0 else 1.0
    samples = array("h", (max(-32767, min(32767, round(value * gain * 32767.0))) for value in raw))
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
