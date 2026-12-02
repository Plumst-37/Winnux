#!/usr/bin/env python3
"""Pruebas unitarias para el catálogo de perfiles y diagnóstico Winnux."""
import importlib.machinery
import importlib.util
import os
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
        self.assertGreaterEqual(len(profiles), 25)

    def test_match_known_game_profile(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        p = compat.match_profile("/tmp/Games/RocketLeague.exe", profiles=profiles)
        self.assertIsNotNone(p)
        self.assertEqual(p["id"], "rocket-league")
        self.assertEqual(p["renderer"], "dxvk")
        self.assertEqual(p["verdict"], "platino")
        self.assertIn("d3dx9", p["deps"])

    def test_anticheat_warning_before_install(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        summary = compat.preinstall_summary("/tmp/Downloads/Valorant.exe", profiles=profiles)
        self.assertEqual(summary["verdict"], "bloqueado_anticheat")
        self.assertIsNotNone(summary["profile"])

    def test_match_fallback_heuristic_game(self):
        profiles = compat.load_profiles(PROFILES_PATH)
        p = compat.match_profile(
            "/tmp/UnknownIndie.exe",
            exe_info={"category": "juego", "winver": "win10"},
            profiles=profiles,
        )
        self.assertIsNotNone(p)
        self.assertEqual(p["confidence"], "estimado")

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
