#!/usr/bin/env python3
"""Resume el tiempo entre fotogramas en archivos CSV de MangoHud o PresentMon."""
import argparse
import csv
import math
import statistics
import sys
from pathlib import Path


FRAME_TIME_COLUMNS = {"frametime", "msbetweenpresents"}


def read_frame_times(path):
    with path.open(encoding="utf-8-sig", newline="") as source:
        rows = csv.reader(source)
        for row in rows:
            headers = [column.strip().lower() for column in row]
            index = next((i for i, name in enumerate(headers) if name in FRAME_TIME_COLUMNS), None)
            if index is not None:
                break
        else:
            raise ValueError("No se encontró la columna frametime o MsBetweenPresents.")

        for row in rows:
            if index >= len(row):
                continue
            try:
                duration = float(row[index])
            except ValueError:
                continue
            if math.isfinite(duration) and duration > 0:
                yield duration


def summarize(path):
    durations = sorted(read_frame_times(path))
    if not durations:
        raise ValueError("No hay tiempos de fotograma válidos.")

    count = len(durations)
    p95 = durations[math.ceil(count * .95) - 1]
    p99 = durations[math.ceil(count * .99) - 1]
    return (
        f"{path.name} | {count} muestras | {1000 / statistics.mean(durations):.1f} FPS "
        f"| p95 {p95:.2f} ms | p99 {p99:.2f} ms | máximo {durations[-1]:.2f} ms"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", nargs="+", type=Path, help="Un CSV por ejecución y proceso.")
    args = parser.parse_args()
    failed = False
    for path in args.csv:
        try:
            print(summarize(path))
        except (OSError, ValueError, csv.Error) as error:
            print(f"{path.name}: {error}", file=sys.stderr)
            failed = True
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
