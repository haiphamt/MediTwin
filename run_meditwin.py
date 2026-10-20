"""Start the integrated MediTwin backend and Flutter UI from the repo root."""

from __future__ import annotations

import shutil
import subprocess
import sys
import time
from pathlib import Path


ROOT = Path(__file__).resolve().parent


def main() -> int:
    flutter = shutil.which("flutter")
    if flutter is None:
        bundled = ROOT.parent / ".tools" / "flutter" / "bin" / (
            "flutter.bat" if sys.platform == "win32" else "flutter"
        )
        if bundled.exists():
            flutter = str(bundled)
    if flutter is None:
        print("Không tìm thấy Flutter trong PATH.", file=sys.stderr)
        return 1

    executable = "Scripts/python.exe" if sys.platform == "win32" else "bin/python"
    environments = (ROOT / ".venv" / executable, ROOT / "backend" / ".venv" / executable)
    backend_python = next((str(path) for path in environments if path.exists()), sys.executable)

    backend = subprocess.Popen(
        [
            backend_python,
            "-m",
            "uvicorn",
            "app.main:app",
            "--app-dir",
            "backend",
            "--reload",
            "--port",
            "8000",
        ],
        cwd=ROOT,
    )
    worker = subprocess.Popen([backend_python, '-m', 'app.workers.run_notifications'], cwd=ROOT / 'backend')
    try:
        time.sleep(1)
        if backend.poll() is not None:
            return backend.returncode or 1
        return subprocess.call(
            [flutter, "run", *sys.argv[1:]],
            cwd=ROOT / "MediTwinUI",
        )
    except KeyboardInterrupt:
        return 130
    finally:
        if worker.poll() is None:
            worker.terminate()
            try:
                worker.wait(timeout=5)
            except subprocess.TimeoutExpired:
                worker.kill()
        if backend.poll() is None:
            backend.terminate()
            try:
                backend.wait(timeout=5)
            except subprocess.TimeoutExpired:
                backend.kill()


if __name__ == "__main__":
    raise SystemExit(main())
