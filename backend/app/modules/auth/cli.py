"""Explicit local setup and server-side administrator provisioning; never seeds data."""
import argparse
import getpass
import importlib
import os
import secrets
import sys
from pathlib import Path

from sqlalchemy import func, select
from pydantic import ValidationError

from app.core.config import settings
from app.core.database import Base, SessionLocal, engine
from app.modules.auth.models import AuthCredential
from app.modules.auth.schemas import RegisterInput
from app.modules.auth.service import password_hash
from app.modules.identity.models import User


def register_models():
    for module in ("identity", "auth", "sharing", "health", "inventory", "medication",
                   "notification", "sync", "community"):
        importlib.import_module(f"app.modules.{module}.models")


def init_secret():
    path = Path(settings.JWT_SECRET_FILE).resolve()
    path.parent.mkdir(parents=True, exist_ok=True)
    try:
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    except FileExistsError:
        print("Khóa đăng nhập đã tồn tại; giữ nguyên khóa hiện tại.")
        return
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(secrets.token_urlsafe(48))
    print("Đã tạo khóa đăng nhập riêng tư. Không đưa file khóa vào Git.")


def init_db():
    if engine.dialect.name != "sqlite":
        raise SystemExit("PostgreSQL phải khởi tạo bằng database/manage.py upgrade system; không dùng create_all.")
    if engine.url.database in (None, "", ":memory:"):
        raise SystemExit("Cần đường dẫn SQLite lưu bền vững, không dùng database trong bộ nhớ.")
    register_models()
    Base.metadata.create_all(bind=engine)
    print("Đã khởi tạo schema SQLite lưu bền vững. Không tạo tài khoản, chủ đề hay nội dung mẫu.")


def create_admin(email, display_name):
    raw = os.environ.pop("MEDITWIN_ADMIN_PASSWORD", None)
    if raw is None:
        raw = getpass.getpass("Mật khẩu quản trị: ")
        if raw != getpass.getpass("Nhập lại mật khẩu: "):
            raise SystemExit("Mật khẩu nhập lại không trùng khớp.")
    # Reuse the same validated email and password policy as account registration.
    try:
        payload = RegisterInput(email=email, password=raw, display_name=display_name)
    except ValidationError:
        raise SystemExit("Email hoặc tên hiển thị không hợp lệ; mật khẩu cần từ 8 đến 1024 ký tự.")
    with SessionLocal() as db:
        existing = db.scalar(select(User).where(func.lower(User.email) == payload.email))
        if existing:
            raise SystemExit("Email đã có tài khoản. Dùng grant-admin để cấp quyền; không tự đặt lại mật khẩu.")
        user = User(email=payload.email, display_name=payload.display_name, role="admin", status="active")
        db.add(user)
        db.flush()
        db.add(AuthCredential(user_id=user.id, password_hash=password_hash(payload.password)))
        db.commit()
    print("Đã tạo tài khoản quản trị thật; mật khẩu được băm trước khi lưu.")


def grant_admin(email):
    email = email.strip().lower()
    with SessionLocal() as db:
        user = db.scalar(select(User).where(func.lower(User.email) == email))
        if not user or user.deleted_at is not None or user.status != "active":
            raise SystemExit("Không tìm thấy tài khoản đang hoạt động.")
        if not db.get(AuthCredential, user.id):
            raise SystemExit("Tài khoản chưa có thông tin đăng nhập; không thể cấp quyền.")
        user.role = "admin"
        db.commit()
    print("Đã cấp quyền quản trị cho tài khoản hiện có.")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("init-secret")
    commands.add_parser("init-db")
    create = commands.add_parser("create-admin")
    create.add_argument("--email", required=True)
    create.add_argument("--display-name", default="Quản trị viên")
    grant = commands.add_parser("grant-admin")
    grant.add_argument("--email", required=True)
    args = parser.parse_args()
    if args.command == "init-secret":
        init_secret()
    elif args.command == "init-db":
        init_db()
    elif args.command == "create-admin":
        create_admin(args.email, args.display_name)
    else:
        grant_admin(args.email)


if __name__ == "__main__":
    main()
