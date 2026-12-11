#!/usr/bin/env python3
"""Pruebas de los lanzadores sin necesitar Steam ni una GPU."""
import os
import runpy
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "bin/winnux-game"
CS2 = ROOT / "bin/winnux-cs2"
STEAM_OPTIMIZER = runpy.run_path(str(ROOT / "bin/winnux-steam-optimize"))


class GameLauncherTests(unittest.TestCase):
    def run_launcher(self, launcher, *arguments):
        with tempfile.TemporaryDirectory() as directory:
            fake_bin = Path(directory) / "bin"
            fake_bin.mkdir()
            # Evita tocar el perfil de energía real durante la prueba.
            for command in ("powerprofilesctl", "nvidia-smi"):
                path = fake_bin / command
                path.write_text("#!/bin/sh\nexit 1\n")
                path.chmod(0o755)
            env = os.environ | {
                "HOME": directory,
                "XDG_CACHE_HOME": str(Path(directory) / "cache"),
                "PATH": f"{fake_bin}:/usr/bin:/bin",
            }
            return subprocess.run(
                [str(launcher), *arguments], env=env, text=True,
                stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
            )

    def test_game_preserves_arguments_with_spaces(self):
        result = self.run_launcher(GAME, "/usr/bin/printf", "%s|%s", "uno dos", "tres")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "uno dos|tres")

    def test_game_propagates_exit_status(self):
        result = self.run_launcher(GAME, "/bin/sh", "-c", "exit 37")
        self.assertEqual(result.returncode, 37)

    def test_game_enables_layered_alpha_for_taskbar_hero(self):
        result = self.run_launcher(
            GAME,
            "/bin/sh",
            "-c",
            "printf '%s|%s|%s|%s' \"$WINE_LAYERED_OVERLAY_ALPHA\" \"$WINE_LAYERED_OVERLAY_DIRECT\" \"$WINE_LAYERED_OVERLAY_INPUT_SHAPE\" \"$SDL_VIDEO_X11_NET_WM_BYPASS_COMPOSITOR\"",
            "TaskBarHero.exe",
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "1|1|1|0")

    def test_cs2_adds_flags_once_and_drops_forced_autoexec(self):
        result = self.run_launcher(CS2, "/usr/bin/printf", "%s\\n", "-novid")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines().count("-novid"), 1)
        self.assertIn("-nojoy", result.stdout.splitlines())
        self.assertNotIn("autoexec.cfg", result.stdout)


class SteamOptimizerTests(unittest.TestCase):
    def test_preserves_existing_launch_options(self):
        merge = STEAM_OPTIMIZER["merge_launch_options"]
        module_globals = merge.__globals__
        previous = module_globals["BIN_DIR"]
        module_globals["BIN_DIR"] = "/home/test/.local/bin"
        self.addCleanup(module_globals.__setitem__, "BIN_DIR", previous)
        result = merge("MANGOHUD=1 %command% -novid", "winnux-cs2")
        self.assertEqual(
            result,
            "MANGOHUD=1 /home/test/.local/bin/winnux-cs2 %command% -novid",
        )

    def test_options_without_command_are_kept(self):
        merge = STEAM_OPTIMIZER["merge_launch_options"]
        result = merge("-fullscreen -novid", "winnux-game")
        self.assertTrue(result.endswith("%command% -fullscreen -novid"))

    def test_vdf_patch_is_idempotent_and_keeps_original_backup(self):
        patch_config = STEAM_OPTIMIZER["patch_localconfig"]
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / "localconfig.vdf"
            original = '''"UserLocalConfigStore"\n{\n\t"Software"\n\t{\n\t\t"730"\n\t\t{\n\t\t\t"LaunchOptions" "MANGOHUD=1 %command% -novid"\n\t\t}\n\t}\n}\n'''
            config.write_text(original)
            self.assertEqual(patch_config(str(config), {"730": "Counter-Strike 2"}), 1)
            first = config.read_text()
            self.assertIn("MANGOHUD=1", first)
            self.assertIn("winnux-cs2 %command% -novid", first)
            self.assertEqual(patch_config(str(config), {"730": "Counter-Strike 2"}), 0)
            self.assertEqual(config.read_text(), first)
            self.assertEqual(Path(str(config) + ".bak").read_text(), original)


if __name__ == "__main__":
    unittest.main()
