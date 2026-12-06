#!/usr/bin/env python3
"""Comprueba la selección de motor al jugar con límite de FPS."""
import runpy
import tempfile
import unittest
from pathlib import Path


metrics = runpy.run_path(str(Path(__file__).with_name("winnux-frametimes.py")))


class FramePacingTests(unittest.TestCase):
    def test_similar_fps_favor_consistent_frames(self):
        scores = {"dxvk": (109, 24), "wined3d": (106, 12)}
        self.assertLess(metrics["renderer_ratio"](scores), 1)
        with tempfile.TemporaryDirectory() as tmp:
            winner, count = metrics["learn_renderer"](Path(tmp) / "history.sqlite", "game", scores)
            self.assertEqual((winner, count), ("wined3d", 1))

    def test_large_fps_gap_favors_faster_engine(self):
        scores = {"dxvk": (102, 19), "wined3d": (72, 17)}
        self.assertGreater(metrics["renderer_ratio"](scores), 1)


if __name__ == "__main__":
    unittest.main()
