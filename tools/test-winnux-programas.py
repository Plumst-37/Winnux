#!/usr/bin/env python3
import os
import runpy
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

programs = runpy.run_path(str(Path(__file__).resolve().parents[1] / "bin/winnux-programas"))["programs"]


class LibraryTests(unittest.TestCase):
    def test_available_entries_and_document_handlers(self):
        with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, HOME=tmp, WINEPREFIX=""):
            data = Path(tmp) / ".local/share/winnux"
            menu = data / "wineprefix/drive_c/ProgramData/Microsoft/Windows/Start Menu/Programs"
            menu.mkdir(parents=True)
            link = menu / "Editor.LNK"
            link.touch()
            app = Path(tmp) / "Mi editor.exe"
            game = Path(tmp) / "Juego.exe"
            app.touch()
            game.touch()
            (data / "winapps.db").write_text(
                f"Mi editor|{app}|compartido|win10|off|programa\n"
                f"Juego|{game}|compartido|win10|off|juego\n"
                "Antiguo|/missing.exe|compartido|win10|off|programa\n"
            )
            self.assertEqual(set(dict(programs(False))), {app, game, link})
            self.assertEqual(programs(True), [(app, "Mi editor")])


if __name__ == "__main__":
    unittest.main()
