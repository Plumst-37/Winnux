#!/usr/bin/env python3
"""Ejecuta todas las pruebas tools/test-*.py y falla si se ejecutan 0 pruebas."""
import importlib.util
import sys
import unittest
from pathlib import Path


def main() -> int:
    tools_dir = Path(__file__).resolve().parent
    test_files = sorted(tools_dir.glob("test-*.py"))
    if not test_files:
        print("ERROR: No se encontraron archivos tools/test-*.py", file=sys.stderr)
        return 1

    loader = unittest.TestLoader()
    suite = unittest.TestSuite()
    for path in test_files:
        spec = importlib.util.spec_from_file_location(path.stem.replace("-", "_"), path)
        if spec is None or spec.loader is None:
            print(f"ERROR: No se pudo cargar {path}", file=sys.stderr)
            return 1
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        suite.addTests(loader.loadTestsFromModule(module))

    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    if result.testsRun == 0:
        print("ERROR: Se ejecutaron 0 pruebas.", file=sys.stderr)
        return 1
    return 0 if result.wasSuccessful() else 1


if __name__ == "__main__":
    raise SystemExit(main())
