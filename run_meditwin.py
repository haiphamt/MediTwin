"""Start the integrated MediTwin backend and Flutter UI from the repo root."""

from __future__ import annotations

import json
import shutil
import signal
import socket
import subprocess
import sys
import time
from pathlib import Path
from urllib.error import URLError
from urllib.request import urlopen


ROOT = Path(__file__).resolve().parent
UI = ROOT / "MediTwinUI"


def find_flutter() -> str | None:
    executable = "flutter.bat" if sys.platform == "win32" else "flutter"
    # Prefer this checkout's SDK over an unrelated Flutter installation in PATH.
    for directory in (ROOT.parent / ".tools", ROOT / ".tools"):
        bundled = directory / "flutter" / "bin" / executable
        if bundled.is_file():
            return str(bundled)
    return shutil.which("flutter")


def prepare_flutter(flutter: str) -> None:
    print("Đang khôi phục dependency và plugin Flutter…", flush=True)
    subprocess.run([flutter, "pub", "get"], cwd=UI, check=True)
    # flutter run reuses a DDC kernel that flutter build web does not rebuild.
    # Discard only this generated cache after resolving the current packages.
    build = UI / "build"
    if build.is_dir():
        for cache in build.glob("*.cache.dill*"):
            if cache.is_file() and cache.resolve().is_relative_to(build.resolve()):
                cache.unlink()


def wait_for_backend(backend: subprocess.Popen, timeout: float = 30) -> None:
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if backend.poll() is not None:
            raise RuntimeError("Backend đã dừng khi khởi động. Xem lỗi phía trên.")
        try:
            with urlopen("http://127.0.0.1:8000/", timeout=1) as response:
                data = json.load(response)
                if response.status == 200 and isinstance(data, dict) and "MediTwin" in data.get("message", ""):
                    return
        except (URLError, TimeoutError, OSError, ValueError):
            pass
        time.sleep(0.2)
    raise RuntimeError("Backend chưa sẵn sàng sau 30 giây. Xem lỗi phía trên.")


def stop_process(process: subprocess.Popen | None) -> None:
    if process is not None and process.poll() is None:
        if sys.platform == "win32":
            subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()


def require_backend_port(port: int = 8000) -> None:
    try:
        with socket.socket() as probe:
            probe.bind(("127.0.0.1", port))
            return
    except OSError:
        pass

    if sys.platform == "win32":
        try:
            cmd = f"Get-NetTCPConnection -LocalPort {port} -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess"
            output = subprocess.check_output(["powershell", "-NoProfile", "-Command", cmd], text=True).strip()
            pids = {int(p) for p in output.split() if p.isdigit() and int(p) > 0}
            for pid in pids:
                print(f"Đang giải phóng cổng {port} từ tiến trình cũ PID {pid}...", flush=True)
                subprocess.run(["taskkill", "/PID", str(pid), "/T", "/F"], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            time.sleep(1)
        except Exception:
            pass

    try:
        with socket.socket() as probe:
            probe.bind(("127.0.0.1", port))
    except OSError as error:
        raise RuntimeError(f"Cổng {port} đang được dùng. Dừng phiên backend cũ trước khi chạy lại.") from error


def flutter_run_args(arguments: list[str]) -> list[str]:
    device = None
    for index, argument in enumerate(arguments):
        if argument in ("-d", "--device-id") and index + 1 < len(arguments):
            device = arguments[index + 1]
        elif argument.startswith("--device-id="):
            device = argument.split("=", 1)[1]
    compatibility = []
    # The new DDC module loader in the bundled SDK can render a disposed view
    # on hot restart (flutter/flutter#182377). The legacy loader restarts cleanly.
    if device in ("chrome", "edge", "web-server") and not any(
        "web-experimental-hot-reload" in argument for argument in arguments
    ):
        compatibility.append("--no-web-experimental-hot-reload")
    return ["run", "--no-pub", *compatibility, *arguments]


def main() -> int:
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    flutter = find_flutter()
    if flutter is None:
        print("Không tìm thấy Flutter trong PATH.", file=sys.stderr)
        return 1

    executable = "Scripts/python.exe" if sys.platform == "win32" else "bin/python"
    environments = (ROOT / ".venv" / executable, ROOT / "backend" / ".venv" / executable)
    backend_python = next((str(path) for path in environments if path.exists()), sys.executable)

    backend = None
    worker = None
    try:
        print(f"Flutter: {flutter}", flush=True)
        print(f"Python backend: {backend_python}", flush=True)
        # Fail before launching services if the selected venv is incomplete.
        subprocess.run([backend_python, "-c", "import app.main"], cwd=ROOT / "backend", check=True)
        require_backend_port()
        prepare_flutter(flutter)
        backend = subprocess.Popen(
            [backend_python, "-m", "uvicorn", "app.main:app", "--app-dir", "backend", "--port", "8000"],
            cwd=ROOT,
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if sys.platform == "win32" else 0,
        )
        wait_for_backend(backend)
        print("Backend đã sẵn sàng: http://127.0.0.1:8000", flush=True)
        worker = subprocess.Popen(
            [backend_python, "-m", "app.workers.run_notifications"], cwd=ROOT / "backend",
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if sys.platform == "win32" else 0,
        )
        return subprocess.call(
            [flutter, *flutter_run_args(sys.argv[1:])],
            cwd=UI,
        )
    except KeyboardInterrupt:
        return 130
    except (RuntimeError, OSError, subprocess.CalledProcessError) as error:
        print(f"Không thể khởi chạy MediTwin: {error}", file=sys.stderr)
        return 1
    finally:
        stop_process(worker)
        stop_process(backend)


if __name__ == "__main__":
    raise SystemExit(main())
