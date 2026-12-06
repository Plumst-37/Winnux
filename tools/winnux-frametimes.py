#!/usr/bin/env python3
"""Resume el tiempo entre fotogramas en archivos CSV de MangoHud o PresentMon."""
import argparse
import csv
import math
import os
import sqlite3
import statistics
import sys
from bisect import bisect_right
from pathlib import Path


FRAME_TIME_COLUMNS = {"frametime", "msbetweenpresents"}
PRESENTMON_STREAM_COLUMNS = ("application", "processid", "swapchainaddress")


def read_mangohud_gpu(path):
    with path.open(encoding="utf-8-sig", newline="") as source:
        rows = csv.reader(source)
        headers = [column.strip().lower() for column in next(rows, [])]
        if "gpu" in headers and "frametime" not in headers:
            index = headers.index("gpu")
            values = next(rows, [])
            if index < len(values):
                return values[index].strip()
    return ""


def read_frame_streams(path, expected_column=None):
    with path.open(encoding="utf-8-sig", newline="") as source:
        rows = csv.reader(source)
        for row in rows:
            headers = [column.strip().lower() for column in row]
            index = next((i for i, name in enumerate(headers) if name in FRAME_TIME_COLUMNS), None)
            if index is not None:
                if expected_column and headers[index] != expected_column:
                    raise ValueError(f"Esta posición de la comparación requiere la columna {expected_column}.")
                break
        else:
            raise ValueError("No se encontró frametime o MsBetweenPresents. En PresentMon usa --v1_metrics.")

        stream_columns = (
            [headers.index(name) if name in headers else None for name in PRESENTMON_STREAM_COLUMNS]
            if headers[index] == "msbetweenpresents" else [None] * len(PRESENTMON_STREAM_COLUMNS)
        )
        streams = {}
        for row in rows:
            if index >= len(row):
                continue
            try:
                duration = float(row[index])
            except ValueError:
                continue
            if math.isfinite(duration) and duration > 0:
                stream = tuple(row[col].strip() if col is not None and col < len(row) else "" for col in stream_columns)
                streams.setdefault(stream, []).append(duration)
        return streams


def summarize(path, samples, thresholds=()):
    durations = sorted(samples)
    count = len(durations)
    p95 = durations[math.ceil(count * .95) - 1]
    p99 = durations[math.ceil(count * .99) - 1]
    summary = (
        f"{path.name} | {count} muestras | {1000 / statistics.mean(durations):.1f} FPS "
        f"| p95 {p95:.2f} ms | p99 {p99:.2f} ms | máximo {durations[-1]:.2f} ms"
    )
    for threshold in thresholds:
        slow = count - bisect_right(durations, threshold)
        summary += f" | >{threshold:g} ms: {slow} ({100 * slow / count:.2f} %)"
    return summary


def compare_with_windows(winnux, windows):
    winnux_fps = 1000 / statistics.mean(winnux)
    windows_fps = 1000 / statistics.mean(windows)
    winnux_p99 = sorted(winnux)[math.ceil(len(winnux) * .99) - 1]
    windows_p99 = sorted(windows)[math.ceil(len(windows) * .99) - 1]
    return (
        f"Winnux frente a Windows | FPS medio {(winnux_fps / windows_fps - 1) * 100:+.1f} % "
        f"| p99 {winnux_p99 - windows_p99:+.2f} ms"
    )


def renderer_ratio(scores):
    """Dentro del 5 % de FPS, prioriza el motor con menos fotogramas lentos."""
    dx_fps, dx_p99 = scores["dxvk"]
    gl_fps, gl_p99 = scores["wined3d"]
    if min(dx_fps, gl_fps) >= 0.95 * max(dx_fps, gl_fps) and dx_p99 != gl_p99:
        return gl_p99 / dx_p99
    return dx_fps / gl_fps


def compare_renderers(dxvk_path, wined3d_path):
    if dxvk_path.samefile(wined3d_path):
        raise ValueError("Selecciona una captura distinta para cada motor.")
    scores = {}
    for renderer, path in (("dxvk", dxvk_path), ("wined3d", wined3d_path)):
        streams = read_frame_streams(path)
        if len(streams) != 1:
            raise ValueError(f"{path.name} debe contener una sola cadena de presentación válida.")
        samples = sorted(next(iter(streams.values())))
        scores[renderer] = (1000 / statistics.mean(samples), samples[math.ceil(len(samples) * .99) - 1])
    winner = "dxvk" if renderer_ratio(scores) >= 1 else "wined3d"
    return winner, scores


def learn_renderer(database, profile, scores):
    """Use the median paired performance ratio from the last five guided comparisons."""
    database.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(database, timeout=1)
    try:
        with connection:
            connection.execute(
                "CREATE TABLE IF NOT EXISTS comparisons (id INTEGER PRIMARY KEY, profile TEXT, ratio REAL)"
            )
            connection.execute("CREATE INDEX IF NOT EXISTS comparisons_profile ON comparisons (profile, id)")
            connection.execute(
                "INSERT INTO comparisons (profile, ratio) VALUES (?, ?)",
                (profile, renderer_ratio(scores)),
            )
            connection.execute(
                "DELETE FROM comparisons WHERE profile = ? AND id NOT IN "
                "(SELECT id FROM comparisons WHERE profile = ? ORDER BY id DESC LIMIT 5)",
                (profile, profile),
            )
            rows = connection.execute("SELECT ratio FROM comparisons WHERE profile = ?", (profile,)).fetchall()
    finally:
        connection.close()
    median_ratio = statistics.median(row[0] for row in rows)
    return ("dxvk" if median_ratio > 1 else "wined3d" if median_ratio < 1 else None), len(rows)


def save_play_session(directory, target, renderer):
    capture = completed_mangohud_capture(directory)
    samples = next(iter(read_frame_streams(capture).values()), [])
    if not samples:
        return
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "winnux"
    state.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(state / "renderer-history.sqlite3", timeout=1) as database:
        database.execute(
            "CREATE TABLE IF NOT EXISTS play_sessions "
            "(target TEXT PRIMARY KEY, renderer TEXT, gpu TEXT, fps REAL)"
        )
        database.execute(
            "INSERT OR REPLACE INTO play_sessions VALUES (?, ?, ?, ?)",
            (str(target.resolve()), renderer, read_mangohud_gpu(capture), 1000 / statistics.mean(samples)),
        )


def completed_mangohud_capture(directory):
    captures = []
    for summary in directory.glob("*_summary.csv"):
        path = summary.with_name(summary.name.removesuffix("_summary.csv") + ".csv")
        if not summary.stat().st_size or not path.is_file():
            continue
        with path.open(encoding="utf-8-sig", newline="") as source:
            rows = csv.reader(source)
            for row in rows:
                if "elapsed" in row and "frametime" in row:
                    elapsed = row.index("elapsed")
                    break
            else:
                continue
            # MangoHud records elapsed time in nanoseconds.
            for row in rows:
                if elapsed < len(row) and row[elapsed].isdigit() and int(row[elapsed]) >= 19_500_000_000:
                    captures.append(path)
                    break
    if len(captures) != 1:
        raise ValueError("Se necesita una sola captura completa de 20 segundos.")
    return captures[0]


def describe_stream(stream):
    app, pid, swap_chain = stream
    return f"{app or 'Aplicación desconocida'} | PID {pid or '—'} | cadena {swap_chain or '—'}"


def positive_ms(value):
    try:
        threshold = float(value)
    except ValueError:
        threshold = math.nan
    if not math.isfinite(threshold) or threshold <= 0:
        raise argparse.ArgumentTypeError("El umbral debe ser un número finito mayor que cero.")
    return threshold


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", nargs="+", type=Path, help="Un CSV por ejecución y proceso.")
    parser.add_argument("--list-streams", action="store_true", help="Lista las cadenas de presentación y su número de muestras.")
    parser.add_argument("--process-id", help="Selecciona el ProcessID de PresentMon.")
    parser.add_argument("--swap-chain", help="Selecciona el SwapChainAddress de PresentMon.")
    parser.add_argument("--compare-windows", action="store_true", help="Compara dos CSV ordenados como Winnux y Windows. Los filtros se aplican al CSV de Windows.")
    parser.add_argument(
        "--over-ms", action="append", type=positive_ms, default=[], metavar="MS",
        help="Cuenta las muestras por encima de este umbral. Se puede repetir.",
    )
    args = parser.parse_args()
    if args.compare_windows and (len(args.csv) != 2 or args.list_streams):
        parser.error("--compare-windows requiere dos CSV y no se combina con --list-streams.")
    failed = False
    comparison = []
    for index, path in enumerate(args.csv):
        try:
            apply_filters = not args.compare_windows or index == 1
            expected_column = ("frametime", "msbetweenpresents")[index] if args.compare_windows else None
            streams = {
                stream: samples for stream, samples in read_frame_streams(path, expected_column).items()
                if not apply_filters or (
                    (args.process_id is None or stream[1] == args.process_id)
                    and (args.swap_chain is None or stream[2].casefold() == args.swap_chain.casefold())
                )
            }
            if not streams:
                raise ValueError("No hay tiempos de fotograma válidos para la selección.")
            if args.list_streams:
                for stream, samples in streams.items():
                    print(f"{path.name} | {describe_stream(stream)} | {len(samples)} muestras")
                continue
            if len(streams) > 1:
                raise ValueError("Hay varias cadenas de presentación. Usa --list-streams y selecciona con --process-id y --swap-chain.")
            samples = next(iter(streams.values()))
            print(summarize(path, samples, args.over_ms))
            if args.compare_windows:
                comparison.append(samples)
        except (OSError, ValueError, csv.Error) as error:
            print(f"{path.name}: {error}", file=sys.stderr)
            failed = True
    if args.compare_windows and not failed:
        print(compare_with_windows(*comparison))
    return int(failed)


if __name__ == "__main__":
    if len(sys.argv) == 5 and sys.argv[1] == "--record-session":
        try:
            save_play_session(Path(sys.argv[2]), Path(sys.argv[3]), sys.argv[4])
        except (OSError, ValueError, csv.Error, sqlite3.Error):
            pass
        raise SystemExit(0)
    raise SystemExit(main())
