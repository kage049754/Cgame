import importlib.util
import unittest
from datetime import datetime, timezone
from pathlib import Path

MODULE_PATH = Path(__file__).resolve().parents[2] / "scripts" / "ci" / "ai_activity.py"
spec = importlib.util.spec_from_file_location("ai_activity", MODULE_PATH)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class AIActivityTests(unittest.TestCase):
    def test_actor_trailers_and_latest_commit(self):
        raw = (
            "a\x1f2026-12-19T00:00:00+00:00\x1fMessage\n\nAI-Actor: ChatGPT\x1e"
            "b\x1f2026-12-19T00:10:00+00:00\x1fMessage\n\nAI-Actor: LMArena\x1e"
            "c\x1f2026-12-19T00:20:00+00:00\x1fMessage\n\nAI-Actor: ChatGPT\x1e"
        )
        latest = module.parse_git_log(raw)
        self.assertEqual(latest["ChatGPT"], datetime(2026, 12, 19, 0, 20, tzinfo=timezone.utc))
        self.assertEqual(latest["LMArena"], datetime(2026, 12, 19, 0, 10, tzinfo=timezone.utc))

    def test_40_minute_boundary(self):
        now = datetime(2026, 12, 19, 1, 0, tzinfo=timezone.utc)
        latest = {
            "ChatGPT": datetime(2026, 12, 19, 0, 20, tzinfo=timezone.utc),
            "LMArena": datetime(2026, 12, 19, 0, 19, 59, tzinfo=timezone.utc),
        }
        output = module.render_status(latest, now)
        self.assertIn("| ChatGPT | ACTIVE |", output)
        self.assertIn("| LMArena | INACTIVE |", output)

    def test_unmarked_commits_do_not_count(self):
        latest = module.parse_git_log("a\x1f2026-12-19T00:00:00+00:00\x1fPlain commit\x1e")
        self.assertIsNone(latest["ChatGPT"])
        self.assertIsNone(latest["LMArena"])

if __name__ == "__main__": unittest.main()
