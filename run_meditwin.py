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
        print("Không tìm thấy Flutter trong PATH.", file=sys.stderr)
        return 1

    venv_python = ROOT / "backend" / ".venv" / (
        "Scripts/python.exe" if sys.platform == "win32" else "bin/python"
    )
    backend_python = str(venv_python) if venv_python.exists() else sys.executable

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
        if backend.poll() is None:
            backend.terminate()
            try:
                backend.wait(timeout=5)
            except subprocess.TimeoutExpired:
                backend.kill()


if __name__ == "__main__":
    raise SystemExit(main())
