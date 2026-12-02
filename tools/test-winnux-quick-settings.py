#!/usr/bin/env python3
"""Pruebas de humo de los backends de Ajustes rápidos (sin hardware real)."""
import importlib.util
import os
import unittest
from importlib.machinery import SourceFileLoader
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
MODULE_PATH = os.path.join(os.path.dirname(HERE), "bin", "winnux-quick-settings")

loader = SourceFileLoader("winnux_quick_settings", MODULE_PATH)
spec = importlib.util.spec_from_loader("winnux_quick_settings", loader)
qs = importlib.util.module_from_spec(spec)
loader.exec_module(qs)


class WifiBackendTests(unittest.TestCase):
    def test_state_without_nmcli(self):
        with mock.patch.object(qs, "_which", return_value=None):
            state = qs.wifi_state()
        self.assertEqual(state, {"available": False, "enabled": False, "connected": ""})

    def test_state_connected(self):
        def fake_run(cmd, timeout=4.0):
            if cmd[:2] == ["nmcli", "radio"]:
                return "enabled\n"
            return "wifi:connected:Casa\nethernet:disconnected:\n"

        with mock.patch.object(qs, "_which", return_value="/usr/bin/nmcli"), \
                mock.patch.object(qs, "_run", side_effect=fake_run):
            state = qs.wifi_state()
        self.assertTrue(state["available"])
        self.assertTrue(state["enabled"])
        self.assertEqual(state["connected"], "Casa")

    def test_parse_networks_sorted_and_deduplicated(self):
        output = "*:Casa:80:WPA2\n :Casa:60:WPA2\n :Libre:45:\n ::10:WPA2\n"
        networks = qs.parse_wifi_networks(output)
        self.assertEqual([n["ssid"] for n in networks], ["Casa", "Libre"])
        self.assertTrue(networks[0]["active"])
        self.assertEqual(networks[1]["security"], "")

    def test_offline_connect_and_toggle(self):
        with mock.patch.object(qs, "_which", return_value=None):
            self.assertFalse(qs.wifi_set_enabled(True))
            self.assertFalse(qs.wifi_connect("Casa", "secreto"))
            self.assertFalse(qs.wifi_disconnect())


class BluetoothBackendTests(unittest.TestCase):
    def test_state_without_bluetoothctl(self):
        with mock.patch.object(qs, "_which", return_value=None):
            self.assertEqual(qs.bt_state(), {"available": False, "enabled": False})
            self.assertEqual(qs.bt_devices(), [])

    def test_parse_devices(self):
        devices = qs.parse_bt_devices(
            "Device AA:BB:CC:DD:EE:FF Auriculares\nDevice 11:22:33:44:55:66 Teclado\n"
        )
        self.assertEqual(len(devices), 2)
        self.assertEqual(devices[0]["name"], "Auriculares")

    def test_toggle_without_backend(self):
        with mock.patch.object(qs, "_which", return_value=None):
            self.assertFalse(qs.bt_set_enabled(True))
            self.assertFalse(qs.bt_connect("AA:BB"))
            self.assertFalse(qs.bt_disconnect("AA:BB"))


class AudioBackendTests(unittest.TestCase):
    def test_volume_default_without_pactl(self):
        with mock.patch.object(qs, "_run", return_value=""):
            self.assertEqual(qs.get_volume(), 40)
            self.assertFalse(qs.get_mute())

    def test_volume_parsed(self):
        with mock.patch.object(qs, "_run", return_value="Volume: front-left: 32768 / 50% / -18.06 dB"):
            self.assertEqual(qs.get_volume(), 50)

    def test_set_volume_requires_pactl(self):
        with mock.patch.object(qs, "_which", return_value=None):
            self.assertFalse(qs.set_volume(30))
            self.assertFalse(qs.toggle_mute())


class BrightnessBackendTests(unittest.TestCase):
    def test_missing_hardware_returns_safe_defaults(self):
        with mock.patch.object(qs, "_which", return_value=None), \
                mock.patch.object(qs, "_run", return_value=""), \
                mock.patch.object(qs.glob, "glob", return_value=[]):
            self.assertEqual(qs.get_brightness(), 100)
            self.assertEqual(qs.set_brightness(50), "unavailable")

    def test_hardware_backlight(self):
        with mock.patch.object(qs, "_which", return_value="/usr/bin/brightnessctl"), \
                mock.patch.object(qs, "_run", side_effect=["500", "1000", ""]):
            self.assertEqual(qs.get_brightness(), 50)
            self.assertEqual(qs.set_brightness(30), "hardware")

    def test_xrandr_fallback(self):
        def fake_run(cmd, timeout=4.0):
            if cmd[:2] == ["xrandr", "--query"]:
                return "HDMI-1 connected primary 1920x1080+0+0\n"
            return "HDMI-1 connected primary 1920x1080+0+0\n    Brightness: 0.80\n"

        with mock.patch.object(qs, "_which", side_effect=lambda name: "/usr/bin/xrandr" if name == "xrandr" else None), \
                mock.patch.object(qs, "_run", side_effect=fake_run), \
                mock.patch.object(qs.glob, "glob", return_value=[]):
            self.assertEqual(qs.get_brightness(), 80)
            self.assertEqual(qs.set_brightness(40), "xrandr")


if __name__ == "__main__":
    unittest.main(verbosity=2)
