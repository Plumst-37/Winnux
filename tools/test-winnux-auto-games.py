#!/usr/bin/env python3
"""Verifica el primer inicio sin abrir ventanas ni ejecutar juegos."""
import os
import runpy
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

REGISTER = Path(__file__).resolve().parents[1] / "bin/winnux-win-register"


class ManualDialog(Exception):
    pass


class AutoGamesTests(unittest.TestCase):
    def start_patch(self, patcher):
        patcher.start()
        self.addCleanup(patcher.stop)

    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.home = Path(directory.name)
        self.target = self.home / "RocketLeague.exe"
        self.target.touch()
        self.db = self.home / ".local/share/winnux/winapps.db"
        self.main = runpy.run_path(str(REGISTER))["main"]
        self.start_patch(patch.dict(os.environ, HOME=directory.name, DISPLAY=":test"))
        self.start_patch(patch.object(self.main.__globals__["tk"], "Tk", side_effect=ManualDialog))
        self.start_patch(patch.dict(self.main.__globals__, analyze_exe=lambda *_: {
            "winver": "win10", "category": "programa", "architecture": "", "api": "d3d11",
        }))

    def launch(self, *args):
        with patch.object(sys, "argv", [str(REGISTER), *args, str(self.target)]):
            self.main()

    def test_first_launch_selects_available_renderer_and_reuses_profile(self):
        with patch("subprocess.run") as check, patch("shutil.which", return_value="/usr/bin/wine"):
            check.return_value.returncode = 0
            for vulkan, expected in ((True, "dxvk"), (False, "wined3d")):
                with self.subTest(vulkan=vulkan), patch.dict(self.main.__globals__, has_dxvk_vulkan_adapter=lambda: vulkan):
                    self.launch()
                    fields = self.db.read_text().strip().split("|")
                    self.assertEqual(fields[5:8], ["juego", expected, "dedicated"])
                    fields[9] = "45"
                    saved = "|".join(fields) + "\n"
                    self.db.write_text(saved)
                    with self.assertRaises(SystemExit) as outcome:
                        self.launch()
                    self.assertEqual(outcome.exception.code, 0)
                    self.assertEqual(self.db.read_text(), saved)
                    self.db.unlink()

    def test_anticheat_and_reconfigure_keep_the_dialog(self):
        with patch("subprocess.run") as check:
            check.return_value.returncode = 1
            with self.assertRaises(ManualDialog):
                self.launch("--reconfigure")
            self.target = self.home / "Valorant.exe"
            self.target.touch()
            with self.assertRaises(ManualDialog):
                self.launch()
        self.assertFalse(self.db.exists())


if __name__ == "__main__":
    unittest.main()
