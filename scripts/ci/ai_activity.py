#!/usr/bin/env python3
"""Render AI activity status from explicit Git commit trailers."""
from __future__ import annotations
import argparse, re, subprocess
from datetime import datetime, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

ACTORS = ("ChatGPT", "LMArena")
INACTIVITY_MINUTES = 40
MANILA = ZoneInfo("Asia/Manila")

def parse_git_log(raw: str):
    latest = {actor: None for actor in ACTORS}
    for record in raw.split("\x1e"):
        record = record.strip()
        if not record: continue
        parts = record.split("\x1f", 2)
        if len(parts) != 3: continue
        _, timestamp, message = parts
        match = re.search(r"(?im)^AI-Actor:\s*(ChatGPT|LMArena)\s*$", message)
        if not match: continue
        try:
            stamp = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
            if stamp.tzinfo is None: stamp = stamp.replace(tzinfo=timezone.utc)
        except ValueError:
            continue
        actor = match.group(1)
        stamp = stamp.astimezone(timezone.utc)
        if latest[actor] is None or stamp > latest[actor]: latest[actor] = stamp
    return latest

def render_status(latest, now):
    now = now.astimezone(timezone.utc)
    lines = [
        "# AI Activity Status — BLACKJACK REQUIEM", "",
        "**Inactivity threshold:** 40 minutes.",
        "**Meaning:** ACTIVE means a recognized AI-Actor commit was recorded within the last 40 minutes. INACTIVE means no recognized activity was recorded within that window; it does not prove the AI is unavailable or not working elsewhere.",
        "", f"**Last refreshed:** {now.isoformat(timespec='seconds')}", "",
        "| AI | Status | Last recorded activity (UTC) | Philippines time (UTC+8) | Elapsed |",
        "|---|---|---|---|---|",
    ]
    for actor in ACTORS:
        stamp = latest.get(actor)
        if stamp is None:
            lines.append(f"| {actor} | INACTIVE | No activity record | — | — |")
            continue
        seconds = max(0, int((now - stamp).total_seconds()))
        status = "ACTIVE" if seconds <= 40 * 60 else "INACTIVE"
        lines.append(f"| {actor} | {status} | {stamp.isoformat(timespec='seconds')} | {stamp.astimezone(MANILA).isoformat(timespec='seconds')} | {seconds // 60} min |")
    lines += [
        "", "## Activity recording rule", "",
        "Every AI-authored repository commit must include exactly one commit-message trailer identifying its authoring AI:",
        "", "    AI-Actor: ChatGPT", "    AI-Actor: LMArena", "",
        "Use the matching single line, not both. Commits without a recognized trailer do not refresh either AI's activity. GitHub Actions recalculates this file every five minutes and after pushes to main.",
        "", "This is a GitHub commit-activity heartbeat, not a live presence detector. It cannot see private reasoning, external work, or activity that was not committed to this repository.", ""
    ]
    return "\n".join(lines)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo", default=".")
    parser.add_argument("--output", default="AI_ACTIVITY.md")
    parser.add_argument("--now")
    args = parser.parse_args()
    raw = subprocess.check_output(["git", "-C", args.repo, "log", "--all", "--format=%H%x1f%cI%x1f%B%x1e"], text=True)
    now = datetime.fromisoformat(args.now.replace("Z", "+00:00")) if args.now else datetime.now(timezone.utc)
    Path(args.output).write_text(render_status(parse_git_log(raw), now), encoding="utf-8")

if __name__ == "__main__": main()
