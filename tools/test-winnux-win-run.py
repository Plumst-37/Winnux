#!/usr/bin/env python3
"""Pruebas de regresión para winnux-win-run, rutas con espacios, FPS y ausencia de Wine."""
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WIN_RUN = ROOT / "bin/winnux-win-run"


class WinRunTests(unittest.TestCase):
    def test_no_hardcoded_developer_paths_in_core_launchers(self):
        for rel in (
            "bin/winnux-win-run",
            "bin/winnux-game",
            "bin/winnux-cs2",
            "bin/winnux-compat-check",
            "bin/winnux-steam-optimize",
            "bin/winnux-theme",
        ):
            content = (ROOT / rel).read_text(encoding="utf-8", errors="ignore")
            self.assertNotIn("/home/plumst", content, f"Ruta hardcodeada encontrada en {rel}")

    def test_spaces_in_path_and_fps_limit_respected(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            fake_bin = home / "fake_bin"
            fake_bin.mkdir()
            capture = home / "wine_env.txt"

            wine_shim = fake_bin / "wine"
            wine_shim.write_text(
                f"#!/usr/bin/env bash\n"
                f"printf 'ARGS=%s\\nDXVK_FRAME_RATE=%s\\nVKD3D_FRAME_RATE=%s\\n' \"$*\" \"${{DXVK_FRAME_RATE:-}}\" \"${{VKD3D_FRAME_RATE:-}}\" > '{capture}'\n"
                f"exit 0\n"
            )
            wine_shim.chmod(0o755)

            target_dir = home / "My Windows App"
            target_dir.mkdir()
            exe = target_dir / "My App.exe"
            exe.write_bytes(b"MZ" + b"\x00" * 64)

            apps_dir = home / ".local/share/winnux"
            apps_dir.mkdir(parents=True)
            (apps_dir / "winapps.db").write_text(
                f"My App|{exe}||win10||juego|dxvk|auto|auto|60|off|0|performance\n"
            )
            # Mock DXVK DLLs so prepare_dxvk_prefix succeeds without system dxvk package
            for arch in ("x64", "x32"):
                d = apps_dir / "dxvk" / arch
                d.mkdir(parents=True)
                for dll in ("d3d8.dll", "d3d9.dll", "d3d10core.dll", "d3d11.dll", "dxgi.dll"):
                    (d / dll).write_bytes(b"MZ")

            env = {
                "HOME": str(home),
                "XDG_CONFIG_HOME": str(home / ".config"),
                "XDG_DATA_HOME": str(home / ".local/share"),
                "XDG_CACHE_HOME": str(home / ".cache"),
                "PATH": f"{fake_bin}:/usr/bin:/bin",
                "WINNUX_NO_SPLASH": "1",
            }
            res = subprocess.run(
                [str(WIN_RUN), str(exe)],
                env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
            )
            self.assertEqual(res.returncode, 0, res.stderr)
            out = capture.read_text()
            self.assertIn("My App.exe", out)
            self.assertIn("DXVK_FRAME_RATE=60", out)
            self.assertIn("VKD3D_FRAME_RATE=60", out)

    def test_missing_wine_reports_clear_failure_in_log(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            fake_bin = home / "empty_bin"
            fake_bin.mkdir()
            import shutil
            for cmd in (
                "bash", "sh", "python3", "mkdir", "rm", "mktemp", "cat", "grep",
                "awk", "sed", "cut", "tr", "basename", "dirname", "readlink",
                "realpath", "sha256sum", "nproc", "uname", "date", "env",
                "touch", "rmdir", "head", "xargs", "timeout",
            ):
                found = shutil.which(cmd)
                if found:
                    (fake_bin / cmd).symlink_to(found)

            exe = home / "app.exe"
            exe.write_bytes(b"MZ" + b"\x00" * 64)
            apps_dir = home / ".local/share/winnux"
            apps_dir.mkdir(parents=True)
            (apps_dir / "winapps.db").write_text(
                f"App|{exe}||win10||programa|wine|auto|auto|auto|off|0|balanced\n"
            )

            env = {
                "HOME": str(home),
                "XDG_CONFIG_HOME": str(home / ".config"),
                "XDG_DATA_HOME": str(home / ".local/share"),
                "XDG_CACHE_HOME": str(home / ".cache"),
                "PATH": str(fake_bin),
                "WINNUX_NO_SPLASH": "1",
            }
            res = subprocess.run(
                [str(WIN_RUN), str(exe)],
                env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
            )
            self.assertNotEqual(res.returncode, 0)
            logs = list((home / ".cache/winnux/windows").glob("ejecucion.*.log"))
            self.assertTrue(logs, "Debe generarse un log de diagnóstico")
            log_text = logs[0].read_text(errors="ignore")
            self.assertIn("Wine no está disponible en PATH", log_text)


if __name__ == "__main__":
    unittest.main()
