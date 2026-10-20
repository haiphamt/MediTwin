"""Compatibility entrypoint for the current isolated pytest suite."""
from pathlib import Path
import subprocess
import sys

if __name__ == "__main__":
    raise SystemExit(subprocess.call([
        sys.executable, "-m", "pytest", str(Path(__file__).resolve().parent), *sys.argv[1:]
    ]))
