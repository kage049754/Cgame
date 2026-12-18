#!/usr/bin/env python3
"""Generate original BLACKJACK REQUIEM gameplay SFX WAV assets.

Uses only Python's standard library. Run before Godot import/export:
    python3 tools/generate_sfx.py
The output is deterministic and contains no third-party recordings or samples.
"""
from __future__ import annotations

import math
import random
import wave
from array import array
from pathlib import Path

SAMPLE_RATE = 22050
OUTPUT = Path("assets/audio/sfx")
EFFECTS = (
    "card_draw", "select", "win", "lose", "reward", "route",
    "boss_intro", "victory", "defeat", "attack", "shield", "heal",
)


def _filtered_noise(rng: random.Random, previous: float, amount: float = 0.28) -> tuple[float, float]:
    raw = rng.uniform(-1.0, 1.0)
    current = previous + (raw - previous) * amount
    return current, current


def _sample(effect: str, t: float, duration: float, rng: random.Random, state: dict) -> float:
    p = t / duration
    if effect == "card_draw":
        noise, state["noise"] = _filtered_noise(rng, state["noise"], 0.34)
        return (0.52 * noise * math.exp(-t * 14.0)
                + 0.20 * math.sin(2 * math.pi * (1500 - 650 * p) * t) * math.exp(-t * 35.0)
                + 0.10 * math.sin(2 * math.pi * 880 * t) * math.exp(-((t - 0.075) / 0.018) ** 2))
    if effect == "select":
        env = math.exp(-t * 11.0)
        return env * (0.62 * math.sin(2 * math.pi * 1320 * t)
                      + 0.24 * math.sin(2 * math.pi * 1980 * t)
                      + 0.13 * math.sin(2 * math.pi * 2640 * t))
    if effect in ("win", "reward", "route", "victory", "defeat", "heal"):
        patterns = {
            "win": [(523.25, 0.00, .60), (659.25, .055, .48), (783.99, .11, .40), (1046.5, .17, .26)],
            "reward": [(659.25, 0.00, .45), (783.99, .07, .42), (987.77, .14, .38), (1318.51, .21, .34), (1567.98, .29, .23)],
            "route": [(392.0, 0.00, .36), (493.88, .12, .33), (587.33, .24, .30), (783.99, .38, .20)],
            "victory": [(196.0, 0.00, .30), (293.66, 0.00, .34), (392.0, 0.00, .45), (493.88, 0.00, .24), (587.33, 0.00, .20), (783.99, .12, .17), (987.77, .25, .14), (1174.66, .40, .12)],
            "defeat": [(293.66, 0.00, .50), (220.0, .19, .46), (164.81, .39, .40), (110.0, .62, .35)],
            "heal": [(523.25, 0.00, .40), (659.25, .10, .38), (880.0, .20, .32), (1046.5, .31, .25)],
        }
        total = 0.0
        for frequency, delay, amplitude in patterns[effect]:
            q = t - delay
            if q >= 0:
                decay = {"win": 8.0, "reward": 6.0, "route": 5.0, "victory": 2.6, "defeat": 2.7, "heal": 4.8}[effect]
                partial = math.sin(2 * math.pi * frequency * q)
                if effect in ("reward", "defeat", "heal"):
                    partial += 0.16 * math.sin(2 * math.pi * frequency * 2.4 * q)
                total += amplitude * partial * math.exp(-q * decay)
        if effect == "route":
            noise, state["noise"] = _filtered_noise(rng, state["noise"], .22)
            swell = math.sin(math.pi * min(1.0, max(0.0, p))) ** 1.4
            total += .28 * noise * swell
        return total
    if effect == "lose":
        total = 0.0
        for frequency, delay, amplitude in [(220, 0, .60), (174.61, .16, .52), (130.81, .33, .45), (98, .48, .28)]:
            q = t - delay
            if q >= 0:
                total += amplitude * (math.sin(2 * math.pi * frequency * q)
                                      + .18 * math.sin(2 * math.pi * 2 * frequency * q)) * math.exp(-q * 3.8)
        return total
    if effect == "boss_intro":
        noise, state["noise"] = _filtered_noise(rng, state["noise"], .24)
        sub = math.sin(2 * math.pi * (48 - 15 * p) * t) * math.exp(-t * 4)
        rise = math.sin(2 * math.pi * (90 + 500 * p * p) * t) * math.sin(math.pi * p)
        clang = math.sin(2 * math.pi * 164.81 * t) * math.exp(-((t - .2) / .3) ** 2)
        return .9 * sub + .32 * noise * math.exp(-t * 5) + .35 * rise + .2 * clang
    if effect == "attack":
        noise, state["noise"] = _filtered_noise(rng, state["noise"], .20)
        thud = math.sin(2 * math.pi * (90 - 55 * p) * t) * math.exp(-t * 20)
        scrape = math.sin(2 * math.pi * (900 - 600 * p) * t) * math.exp(-t * 18)
        return .55 * noise * math.exp(-t * 18) + .8 * thud + .22 * scrape
    if effect == "shield":
        noise, state["noise"] = _filtered_noise(rng, state["noise"], .28)
        return (math.exp(-t * 5) * (.50 * math.sin(2 * math.pi * 740 * t)
                + .32 * math.sin(2 * math.pi * 1120 * t + .3)
                + .22 * math.sin(2 * math.pi * 1480 * t + .8))
                + .20 * noise * math.exp(-t * 25))
    raise ValueError(f"Unknown effect: {effect}")


def _duration(effect: str) -> float:
    return {
        "card_draw": .24, "select": .16, "win": .62, "lose": .86,
        "reward": .78, "route": .68, "boss_intro": 1.05, "victory": 1.15,
        "defeat": 1.20, "attack": .32, "shield": .58, "heal": .88,
    }[effect]


def render(effect: str) -> bytes:
    duration = _duration(effect)
    frames = round(SAMPLE_RATE * duration)
    rng = random.Random(20261217 + EFFECTS.index(effect) * 997)
    state = {"noise": 0.0}
    samples = array("h")
    peak = 0.0
    raw: list[float] = []
    for frame in range(frames):
        t = frame / SAMPLE_RATE
        value = _sample(effect, t, duration, rng, state)
        fade_in = min(1.0, t / .004)
        fade_out = min(1.0, max(0.0, (duration - t) / .035))
        value *= fade_in * fade_out
        raw.append(value)
        peak = max(peak, abs(value))
    gain = .70 / peak if peak > 0 else 1.0
    for value in raw:
        samples.append(max(-32767, min(32767, round(value * gain * 32767))))
    if samples.itemsize != 2:
        raise RuntimeError("This generator requires a 16-bit array('h') implementation.")
    if samples.tobytes()[0:2] == b"":
        raise RuntimeError("Generated sample buffer is empty.")
    return samples.tobytes()


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for effect in EFFECTS:
        path = OUTPUT / f"{effect}.wav"
        pcm = render(effect)
        with wave.open(str(path), "wb") as wav:
            wav.setnchannels(1)
            wav.setsampwidth(2)
            wav.setframerate(SAMPLE_RATE)
            wav.writeframes(pcm)
        print(f"Generated {path}: {len(pcm)} bytes, {len(pcm) // 2} frames, {SAMPLE_RATE} Hz")


if __name__ == "__main__":
    main()
