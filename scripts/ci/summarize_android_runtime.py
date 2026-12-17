#!/usr/bin/env python3
"""Summarize Android emulator-only runtime diagnostics captured by the smoke test."""
from __future__ import annotations

import argparse
import csv
import datetime as dt
import json
import math
import re
from pathlib import Path


def _number(text: str) -> int | None:
    match = re.search(r"([0-9][0-9,]*)", text)
    return int(match.group(1).replace(",", "")) if match else None


def parse_meminfo(text: str) -> dict:
    pss = re.search(r"^\s*TOTAL PSS:\s*([0-9,]+)", text, re.MULTILINE)
    rss = re.search(r"TOTAL RSS:\s*([0-9,]+)", text)
    if pss is None:
        raise ValueError("dumpsys meminfo is missing TOTAL PSS")
    return {
        "total_pss_kb": int(pss.group(1).replace(",", "")),
        "total_rss_kb": int(rss.group(1).replace(",", "")) if rss else None,
    }


def parse_gfxinfo(text: str) -> dict:
    lines = text.splitlines()
    header_index = next((i for i, line in enumerate(lines) if line.startswith("Flags,") and "IntendedVsync" in line and "FrameCompleted" in line), None)
    if header_index is None:
        total = re.search(r"Total frames rendered:\\s*([0-9,]+)", text)
        janky = re.search(r"Janky frames:\\s*([0-9,]+)(?:\\s*\\(([0-9.]+)%\\))?", text)
        if total is not None:
            return {
                "supported": False,
                "reason": "frame timing CSV unavailable; aggregate gfxinfo counters only",
                "frame_count": 0,
                "total_frames_rendered": int(total.group(1).replace(",", "")),
                "janky_frames": int(janky.group(1).replace(",", "")) if janky else None,
                "janky_percentage": float(janky.group(2)) if janky and janky.group(2) else None,
            }
        return {"supported": False, "reason": "gfxinfo frame timing and aggregate counters unavailable", "frame_count": 0}
    rows = csv.DictReader(lines[header_index:])
    durations_ms = []
    for row in rows:
        try:
            intended = int(row.get("IntendedVsync", ""))
            completed = int(row.get("FrameCompleted", ""))
        except (TypeError, ValueError):
            continue
        if intended > 0 and completed >= intended:
            durations_ms.append((completed - intended) / 1_000_000.0)
    if not durations_ms:
        return {"supported": False, "reason": "no completed frame samples", "frame_count": 0}
    durations_ms.sort()

    def percentile(p: float) -> float:
        index = max(0, math.ceil(p * len(durations_ms)) - 1)
        return round(durations_ms[index], 3)

    return {
        "supported": True,
        "frame_count": len(durations_ms),
        "frame_duration_ms_p50": percentile(0.50),
        "frame_duration_ms_p95": percentile(0.95),
        "frame_duration_ms_max": round(durations_ms[-1], 3),
    }


def parse_key_values(text: str) -> dict[str, str]:
    result = {}
    for line in text.splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            result[key.strip()] = value.strip()
    return result


def summarize(evidence_dir: Path) -> dict:
    meminfo = parse_meminfo((evidence_dir / "meminfo.txt").read_text(encoding="utf-8", errors="replace"))
    timing = parse_key_values((evidence_dir / "launch-timing.txt").read_text())
    device = parse_key_values((evidence_dir / "runtime-device.txt").read_text())
    start = int(timing["LAUNCH_STARTED_EPOCH_MS"])
    ready = int(timing["SCENE_READY_EPOCH_MS"])
    if ready < start:
        raise ValueError("scene-ready timestamp precedes launch timestamp")
    if device.get("ANDROID_EMULATOR_ONLY") != "true" or not device.get("APP_PID"):
        raise ValueError("runtime-device metadata must identify emulator-only evidence and app PID")
    gfx = parse_gfxinfo((evidence_dir / "gfxinfo-framestats.txt").read_text(encoding="utf-8", errors="replace"))
    return {
        "schema_version": 1,
        "captured_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "evidence_scope": "android_emulator_only_not_physical_device",
        "device": device,
        "launch_to_scene_ready_ms": ready - start,
        "memory": meminfo,
        "graphics_frame_stats": gfx,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--evidence-dir", required=True, type=Path)
    args = parser.parse_args()
    summary = summarize(args.evidence_dir)
    out = args.evidence_dir / "runtime-metrics.json"
    out.write_text(json.dumps(summary, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"ANDROID EMULATOR TELEMETRY: PASS ({summary['memory']['total_pss_kb']} KB PSS; {summary['launch_to_scene_ready_ms']} ms launch-to-ready; gfxinfo supported={summary['graphics_frame_stats']['supported']})")


if __name__ == "__main__":
    main()
