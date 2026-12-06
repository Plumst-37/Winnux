#!/usr/bin/env python3
"""Pruebas unitarias para el catálogo de perfiles, inspección PE y diagnóstico Winnux."""
import importlib.machinery
import importlib.util
import os
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COMPAT_PATH = os.path.join(ROOT, "bin", "winnux-compat-check")
PROFILES_PATH = os.path.join(ROOT, "config", "winnux-profiles.json")

loader = importlib.machinery.SourceFileLoader("winnux_compat_check", COMPAT_PATH)
spec = importlib.util.spec_from_loader(loader.name, loader)
compat = importlib.util.module_from_spec(spec)
loader.exec_module(compat)


class CompatProfilesTests(unittest.TestCase):
    def test_load_profiles_catalog_size(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        self.assertGreaterEqual(len(profiles), 35)

    def test_match_known_game_profile(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        p = compat.match_profile("/tmp/Games/RocketLeague.exe", profiles=profiles)
        self.assertIsNotNone(p)
        self.assertEqual(p["id"], "rocket-league")
        self.assertEqual(p["renderer"], "dxvk")
        self.assertEqual(p["verdict"], "platino")
        self.assertIn("d3dx9", p["deps"])

    def test_shared_directory_does_not_assign_another_games_profile(self):
        profiles = [{"id": name, "patterns": [name]} for name in ("arena", "arena2")]
        with tempfile.TemporaryDirectory() as directory:
            for name in ("arena", "arena2", "unknown"):
                with open(os.path.join(directory, name + ".exe"), "wb") as target:
                    target.write(b"MZ")
            def match(name):
                return compat.match_profile(os.path.join(directory, name + ".exe"), profiles=profiles)
            self.assertEqual(match("arena2")["id"], "arena2")
            self.assertEqual(match("arena")["id"], "arena")
            self.assertIsNone(match("unknown"))

    def test_anticheat_warning_before_install(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        summary = compat.preinstall_summary("/tmp/Downloads/Valorant.exe", profiles=profiles)
        self.assertEqual(summary["verdict"], "bloqueado_anticheat")
        self.assertIsNotNone(summary["profile"])

    def test_pe_binary_inspection_dx12_and_vcpp(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        with tempfile.TemporaryDirectory() as tmpdir:
            exe = os.path.join(tmpdir, "CustomNextGenTitle.exe")
            with open(exe, "wb") as fh:
                fh.write(b"MZ\x90\x00dummy d3d12.dll vcruntime140.dll")
            p = compat.match_profile(exe, profiles=profiles)
            self.assertIsNotNone(p)
            self.assertEqual(p["renderer"], "wine-d3d12")
            self.assertIn("vcrun2022", p["deps"])

    def test_pe_folder_anticheat_detection(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        with tempfile.TemporaryDirectory() as tmpdir:
            exe = os.path.join(tmpdir, "UnknownOnlineGame.exe")
            with open(exe, "wb") as fh:
                fh.write(b"MZ\x90\x00")
            open(os.path.join(tmpdir, "EasyAntiCheat_x64.dll"), "wb").close()
            p = compat.match_profile(exe, profiles=profiles)
            self.assertIsNotNone(p)
            self.assertEqual(p["verdict"], "bloqueado_anticheat")

    def test_hardware_readiness_structure(self):
        r = compat.hardware_readiness()
        self.assertIn("score", r)
        self.assertGreaterEqual(r["score"], 0)
        self.assertLessEqual(r["score"], 100)
        self.assertIn("wine", r["checks"])
        self.assertIn("dxvk", r["checks"])
        self.assertIn("vulkan", r["checks"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
