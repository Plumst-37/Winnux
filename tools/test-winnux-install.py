#!/usr/bin/env python3
"""Pruebas de regresión para el estado persistente y desinstalación reversible de Winnux."""
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
STATE_BIN = ROOT / "bin/winnux-install-state"
UNINSTALL = ROOT / "uninstall.sh"


class InstallStateTests(unittest.TestCase):
    def test_reinstall_keeps_original_backup_and_preserves_user_edits(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            state_dir = home / ".local/state/winnux"
            manifest = state_dir / "manifest.json"
            b_user = state_dir / "backups/user"

            # Pre-existing user config & protected Wine prefix
            xfce_cfg = home / ".config/xfce4/xfwm4.xml"
            xfce_cfg.parent.mkdir(parents=True)
            xfce_cfg.write_text("ORIGINAL_XFCE")

            user_edited = home / ".config/autostart/winnux-desktop.desktop"
            user_edited.parent.mkdir(parents=True)

            wine_save = home / ".wine/drive_c/save.dat"
            wine_save.parent.mkdir(parents=True)
            wine_save.write_text("KEEP_ME")

            # First install
            subprocess.run(["python3", str(STATE_BIN), "init", str(manifest), "v1"], check=True)
            subprocess.run(["python3", str(STATE_BIN), "backup-user", str(manifest), str(b_user), str(xfce_cfg)], check=True)
            xfce_cfg.write_text("WINNUX_V1")
            subprocess.run(["python3", str(STATE_BIN), "record-user-installed", str(manifest), str(xfce_cfg)], check=True)

            user_edited.write_text("WINNUX_AUTOSTART")
            subprocess.run(["python3", str(STATE_BIN), "record-user-installed", str(manifest), str(user_edited)], check=True)

            # Reinstall (v2) must NOT overwrite ORIGINAL_XFCE backup
            subprocess.run(["python3", str(STATE_BIN), "init", str(manifest), "v2"], check=True)
            subprocess.run(["python3", str(STATE_BIN), "backup-user", str(manifest), str(b_user), str(xfce_cfg)], check=True)
            xfce_cfg.write_text("WINNUX_V2")
            subprocess.run(["python3", str(STATE_BIN), "record-user-installed", str(manifest), str(xfce_cfg)], check=True)

            # User edits autostart file after install
            user_edited.write_text("USER_CUSTOM_AUTOSTART")

            # Restore
            res = subprocess.run(
                ["python3", str(STATE_BIN), "restore", str(manifest), "--user-only"],
                text=True, capture_output=True, check=True,
            )
            self.assertEqual(xfce_cfg.read_text(), "ORIGINAL_XFCE")
            self.assertEqual(user_edited.read_text(), "USER_CUSTOM_AUTOSTART")
            self.assertIn("Conservado", res.stdout)
            self.assertEqual(wine_save.read_text(), "KEEP_ME")

    def test_legacy_uninstall_dry_run_without_manifest(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            env = os.environ | {
                "HOME": str(home),
                "XDG_CONFIG_HOME": str(home / ".config"),
                "XDG_STATE_HOME": str(home / ".local/state"),
                "WINNUX_SKIP_SUDO": "1",
            }
            res = subprocess.run(
                ["bash", str(UNINSTALL), "--dry-run", "--user-only"],
                env=env, text=True, capture_output=True, check=True,
            )
            self.assertIn("No se encontró manifiesto", res.stdout)
            self.assertIn("Protegidos", res.stdout)

    def test_system_tuning_service_and_file_restore_with_shims(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            state_dir = home / ".local/state/winnux"
            manifest = state_dir / "manifest.json"
            b_sys = state_dir / "backups/system"
            fake_bin = home / "bin"
            fake_bin.mkdir()
            svc_log = home / "systemctl.log"

            # Shims for sudo and systemctl (no real root needed)
            (fake_bin / "sudo").write_text("#!/usr/bin/env bash\nexec \"$@\"\n")
            (fake_bin / "sudo").chmod(0o755)
            (fake_bin / "systemctl").write_text(
                f"#!/usr/bin/env bash\necho \"$*\" >> '{svc_log}'\nexit 0\n"
            )
            (fake_bin / "systemctl").chmod(0o755)

            sys_cfg = home / "etc_sysctl.conf"
            sys_cfg.write_text("OLD_SYSCTL")
            created_sys = home / "etc_udev.rules"

            subprocess.run(["python3", str(STATE_BIN), "init", str(manifest), "v1", "--system-tuning"], check=True)
            subprocess.run(["python3", str(STATE_BIN), "backup-system", str(manifest), str(b_sys), str(sys_cfg)], check=True)
            sys_cfg.write_text("WINNUX_SYSCTL")
            subprocess.run(["python3", str(STATE_BIN), "record-system-installed", str(manifest), str(sys_cfg)], check=True)

            created_sys.write_text("WINNUX_UDEV")
            subprocess.run(["python3", str(STATE_BIN), "record-system-installed", str(manifest), str(created_sys)], check=True)
            subprocess.run(["python3", str(STATE_BIN), "record-service", str(manifest), "cups-browsed.service", "enabled", "active", "disabled"], check=True)

            env = os.environ | {"PATH": f"{fake_bin}:/usr/bin:/bin", "WINNUX_SKIP_SUDO": "1"}
            subprocess.run(["python3", str(STATE_BIN), "restore", str(manifest)], env=env, check=True, capture_output=True)

            self.assertEqual(sys_cfg.read_text(), "OLD_SYSCTL")
            self.assertFalse(created_sys.exists())
            log_text = svc_log.read_text()
            self.assertIn("enable cups-browsed.service", log_text)
            self.assertIn("start cups-browsed.service", log_text)


if __name__ == "__main__":
    unittest.main()
