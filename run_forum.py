"""Run the real community API and three web apps without provisioning data."""

from __future__ import annotations

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import os
from pathlib import Path
import shutil
import signal
import socket
import subprocess
import sys
import threading
import time
from urllib.error import URLError
from urllib.request import urlopen


ROOT = Path(__file__).resolve().parent
BACKEND = ROOT / "backend"
APPS = (("Bệnh nhân", ROOT / "MediTwinUI"),
        ("Bác sĩ", ROOT / "AdminDoctorUI"),
        ("Quản trị", ROOT / "AdminDoctorUI" / "admin_web"))

# Validate through the backend's own settings loader; do not print secret values.
PREFLIGHT = """
from pathlib import Path
import importlib.util
from app.core.config import settings
if importlib.util.find_spec('uvicorn') is None:
    raise SystemExit('Thiếu uvicorn. Cài backend/requirements.txt vào backend/.venv.')
if settings.COMMUNITY_ALLOW_DEV_IDENTITY:
    raise SystemExit('Đặt COMMUNITY_ALLOW_DEV_IDENTITY=false trước khi chạy sản phẩm.')
key = settings.JWT_SECRET
if not key:
    try:
        key = Path(settings.JWT_SECRET_FILE).read_text(encoding='utf-8').strip()
    except OSError:
        raise SystemExit('Thiếu khóa JWT. Từ backend chạy: python -m app.modules.auth.cli init-secret')
if len(key.encode('utf-8')) < 32:
    raise SystemExit('Khóa JWT cần ít nhất 32 byte. Giữ bí mật và không đưa khóa vào Git.')
"""


def port_number(value: str) -> int:
    port = int(value)
    if not 1 <= port <= 65535:
        raise argparse.ArgumentTypeError("Cổng phải nằm trong 1–65535.")
    return port


def flutter_command(explicit: str | None) -> str:
    executable = "flutter.bat" if sys.platform == "win32" else "flutter"
    candidate = explicit or shutil.which("flutter") or (
        str(Path(os.environ["FLUTTER_ROOT"]) / "bin" / executable)
        if os.environ.get("FLUTTER_ROOT") else None
    )
    if candidate and Path(candidate).is_file():
        return str(Path(candidate).resolve())
    raise RuntimeError("Không tìm thấy Flutter. Thêm Flutter vào PATH, đặt FLUTTER_ROOT "
                       "hoặc truyền --flutter <đường-dẫn-flutter>. Chạy lại với --build.")


def stop_backend(process: subprocess.Popen | None) -> None:
    if process is None or process.poll() is not None:
        return
    try:
        if sys.platform == "win32":
            process.send_signal(signal.CTRL_BREAK_EVENT)
        else:
            process.terminate()
        process.wait(timeout=8)
    except (OSError, subprocess.TimeoutExpired):
        process.terminate()
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def wait_ready(process: subprocess.Popen, api_url: str) -> None:
    deadline = time.monotonic() + 20
    while time.monotonic() < deadline:
        if process.poll() is not None:
            raise RuntimeError("Backend dừng khi khởi động. Xem lỗi máy chủ ở trên.")
        try:
            with urlopen(api_url, timeout=1) as response:
                if response.status == 200:
                    return
        except (URLError, TimeoutError):
            pass
        time.sleep(0.2)
    raise RuntimeError("Backend chưa sẵn sàng sau 20 giây. Kiểm tra cấu hình và database.")


def main() -> int:
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", action="store_true", help="Build cả ba web app trước khi chạy.")
    parser.add_argument("--flutter", help="Đường dẫn Flutter khi dùng --build; cũng hỗ trợ PATH/FLUTTER_ROOT.")
    parser.add_argument("--api-port", type=port_number, default=8011)
    parser.add_argument("--patient-port", type=port_number, default=8091)
    parser.add_argument("--doctor-port", type=port_number, default=8092)
    parser.add_argument("--admin-port", type=port_number, default=8093)
    args = parser.parse_args()
    web_ports = (args.patient_port, args.doctor_port, args.admin_port)
    ports = (args.api_port, *web_ports)
    backend = None
    servers: list[ThreadingHTTPServer] = []
    started_servers: list[ThreadingHTTPServer] = []
    try:
        if len(set(ports)) != len(ports):
            raise RuntimeError("Mỗi dịch vụ cần một cổng riêng.")
        # Refuse occupied ports before changing files or starting any service.
        for port in ports:
            try:
                with socket.socket() as probe:
                    probe.bind(("127.0.0.1", port))
            except OSError as error:
                raise RuntimeError(f"Cổng {port} đang được dùng hoặc không khả dụng. "
                                   "Dừng dịch vụ cũ hoặc chọn cổng khác; không tự chiếm hay dừng máy chủ đó.") from error
        python = BACKEND / ".venv" / ("Scripts/python.exe" if sys.platform == "win32" else "bin/python")
        if not python.is_file():
            raise RuntimeError("Thiếu backend/.venv. Tạo môi trường và cài backend/requirements.txt theo hướng dẫn.")
        if not (BACKEND / ".env").is_file():
            raise RuntimeError("Thiếu backend/.env. Chuẩn bị cấu hình theo docs/06-quy-trinh/chay-thu-cong-dong.md.")
        subprocess.run([str(python), "-c", PREFLIGHT], cwd=BACKEND, check=True)
        api_url = f"http://localhost:{args.api_port}"
        if args.build:
            flutter = flutter_command(args.flutter)
            for name, directory in APPS:
                print(f"Đang build {name}…", flush=True)
                subprocess.run([flutter, "build", "web", "--release", "--no-wasm-dry-run",
                                f"--dart-define=MEDITWIN_API_URL={api_url}"], cwd=directory, check=True)
        for name, directory in APPS:
            web = directory / "build" / "web"
            if any(not (web / file).is_file() for file in ("index.html", "flutter_bootstrap.js", "main.dart.js")):
                raise RuntimeError(f"Thiếu build web {name}. Chạy: python run_forum.py --build")
            if api_url.encode() not in (web / "main.dart.js").read_bytes():
                raise RuntimeError(f"Build {name} chưa dùng backend {api_url}. Chạy lại với --build.")
        for (_, directory), port in zip(APPS, web_ports):
            servers.append(ThreadingHTTPServer(("127.0.0.1", port),
                partial(SimpleHTTPRequestHandler, directory=str(directory / "build" / "web"))))
        backend = subprocess.Popen([str(python), "-m", "uvicorn", "app.main:app",
                                    "--host", "127.0.0.1", "--port", str(args.api_port)], cwd=BACKEND,
                                   creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if sys.platform == "win32" else 0)
        wait_ready(backend, api_url)
        for server in servers:
            threading.Thread(target=server.serve_forever, daemon=True).start()
            started_servers.append(server)
        print(f"Backend: {api_url}\n" + "\n".join(
            f"{name}: http://localhost:{port}" for (name, _), port in zip(APPS, web_ports)), flush=True)
        print("Nhấn Ctrl+C để dừng các dịch vụ do lệnh này khởi chạy.", flush=True)
        while backend.poll() is None:
            time.sleep(0.5)
        raise RuntimeError("Backend đã dừng; các giao diện cũng sẽ được đóng.")
    except KeyboardInterrupt:
        return 130
    except (RuntimeError, OSError, subprocess.CalledProcessError) as error:
        print(f"Không thể chạy cộng đồng: {error}", file=sys.stderr)
        return 1
    finally:
        for server in started_servers:
            server.shutdown()
        for server in servers:
            server.server_close()
        stop_backend(backend)


if __name__ == "__main__":
    raise SystemExit(main())
