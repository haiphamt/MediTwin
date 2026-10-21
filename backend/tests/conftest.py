"""Isolate normal unit tests from the developer's PostgreSQL configuration.

The opt-in PostgreSQL runtime module runs separately against a disposable DB.
"""
import os
import tempfile
from pathlib import Path

if os.getenv("RUN_NOTIFICATION_PG_TESTS") != "1":
    os.environ["SYSTEM_DATABASE_URL"] = "sqlite://"
    os.environ["DATABASE_URL"] = "sqlite://"
    os.environ["AUTH_DATABASE_URL"] = "sqlite://"
    os.environ["GEMINI_API_KEY"] = ""
    # Unit tests must not depend on a local DrugDB; tests that need it stub lookup_drugdb.
    os.environ["DRUGDB_URL"] = "postgresql+psycopg://x:x@127.0.0.1:1/x"
    # Unit tests must never load live Firebase credentials or the developer's
    # encrypted push-token store from .env.
    _runtime = tempfile.TemporaryDirectory(prefix="meditwin-unit-")
    os.environ["FIREBASE_CREDENTIALS_PATH"] = str(Path(_runtime.name) / "no-firebase.json")
    os.environ["PUSH_TOKEN_STORE"] = "file"
    os.environ["PUSH_TOKEN_STORE_PATH"] = str(Path(_runtime.name) / "push.bin")
    os.environ["PUSH_TOKEN_ENCRYPTION_KEY"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
