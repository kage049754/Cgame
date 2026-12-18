#!/usr/bin/env python3
"""Fixture tests for Android emulator runtime telemetry parsing."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts" / "ci"))
from summarize_android_runtime import parse_gfxinfo, parse_meminfo, summarize


class AndroidRuntimeTelemetryTests(unittest.TestCase):
    def test_meminfo_extracts_pss_and_rss(self):
        result = parse_meminfo("Native Heap 100 90 80\nTOTAL PSS: 12,345 TOTAL RSS: 23,456")
        self.assertEqual(result["total_pss_kb"], 12345)
        self.assertEqual(result["total_rss_kb"], 23456)

    def test_meminfo_requires_pss(self):
        with self.assertRaisesRegex(ValueError, "TOTAL PSS"):
            parse_meminfo("No process found")

    def test_gfxinfo_parses_frame_durations(self):
        fixture = (
            "Profile data in ms:\n"
            "Flags,IntendedVsync,FrameCompleted,FrameStartTime\n"
            "0,1000000000,1016000000,1001000000\n"
            "0,2000000000,2033000000,2001000000\n"
        )
        result = parse_gfxinfo(fixture)
        self.assertTrue(result["supported"])
        self.assertEqual(result["frame_count"], 2)
        self.assertEqual(result["frame_duration_ms_p50"], 16.0)
        self.assertEqual(result["frame_duration_ms_p95"], 33.0)

    def test_gfxinfo_parses_android_profiledata_header_variant(self):
        fixture = (
            "Applications Graphics Acceleration Info:\n"
            "---PROFILEDATA---\n"
            "Flags,FrameTimelineVsyncId,IntendedVsync,Vsync,FrameCompleted,DequeueBufferDuration\n"
            "0,6346,1000000000,1000000000,1016000000,1000\n"
            "0,6457,2000000000,2000000000,2033000000,1000\n"
            "---PROFILEDATA---\n"
        )
        result = parse_gfxinfo(fixture)
        self.assertTrue(result["supported"])
        self.assertEqual(result["frame_count"], 2)
        self.assertEqual(result["frame_duration_ms_p50"], 16.0)
        self.assertEqual(result["frame_duration_ms_p95"], 33.0)

    def test_gfxinfo_discards_cross_clock_domain_completion_outlier(self):
        fixture = (
            "Flags,IntendedVsync,SwapBuffers,FrameCompleted\n"
            "0,1000000000,1015000000,1016000000\n"
            "0,2000000000,2030000000,2033000000\n"
            # Exact timestamp-domain shape observed in Run #618 Shark preview.
            "0,106226299400,106299317102,30378303691651\n"
        )
        result = parse_gfxinfo(fixture)
        self.assertTrue(result["supported"])
        self.assertEqual(result["frame_count"], 2)
        self.assertEqual(result["frame_duration_ms_p50"], 16.0)
        self.assertEqual(result["frame_duration_ms_p95"], 33.0)
        self.assertEqual(result["invalid_sample_count"], 1)
        self.assertEqual(result["invalid_sample_reasons"]["completion_timestamp_domain_mismatch"], 1)
        self.assertLess(result["frame_duration_ms_max"], 1000.0)

    def test_gfxinfo_preserves_aggregate_counters_without_frame_timing(self):
        result = parse_gfxinfo("Total frames rendered: 9\nJanky frames: 7 (77.78%)")
        self.assertFalse(result["supported"])
        self.assertEqual(result["total_frames_rendered"], 9)
        self.assertEqual(result["janky_frames"], 7)
        self.assertEqual(result["janky_percentage"], 77.78)

    def test_gfxinfo_marks_unavailable_instead_of_fabricating(self):
        result = parse_gfxinfo("No process found for: org.kage049754.blackjackrequiem")
        self.assertFalse(result["supported"])
        self.assertEqual(result["frame_count"], 0)

    def test_summary_labels_emulator_only_and_computes_launch_duration(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory)
            (path / "meminfo.txt").write_text("TOTAL PSS: 10,240 TOTAL RSS: 20,480")
            (path / "launch-timing.txt").write_text("LAUNCH_STARTED_EPOCH_MS=1000\nSCENE_READY_EPOCH_MS=4250\n")
            (path / "runtime-device.txt").write_text("ANDROID_EMULATOR_ONLY=true\nAPP_PID=1234\nANDROID_API_LEVEL=35\n")
            (path / "gfxinfo-framestats.txt").write_text("No frame stats")
            result = summarize(path)
            self.assertEqual(result["launch_to_scene_ready_ms"], 3250)
            self.assertEqual(result["memory"]["total_pss_kb"], 10240)
            self.assertEqual(result["evidence_scope"], "android_emulator_only_not_physical_device")


if __name__ == "__main__":
    unittest.main(verbosity=2)
