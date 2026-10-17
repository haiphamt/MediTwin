import pytest
from pydantic import ValidationError

from app.core.config import Settings


@pytest.mark.parametrize("names", [
    ("SYSTEM_DATABASE_URL",),
    ("DATABASE_URL",),
    ("SYSTEM_DATABASE_URL", "DATABASE_URL"),
])
def test_database_aliases_from_dotenv_point_to_same_database(tmp_path, monkeypatch, names):
    for name in ("SYSTEM_DATABASE_URL", "DATABASE_URL"):
        monkeypatch.delenv(name, raising=False)
    url = "postgresql+psycopg://application:secret@example.invalid/meditwin_system"
    env_file = tmp_path / ".env"
    env_file.write_text("\n".join(f"{name}={url}" for name in names), encoding="utf-8")

    config = Settings(_env_file=env_file)

    assert config.DATABASE_URL == url
    assert config.SYSTEM_DATABASE_URL == url


def test_conflicting_dotenv_aliases_are_rejected_without_disclosing_values(tmp_path, monkeypatch):
    for name in ("SYSTEM_DATABASE_URL", "DATABASE_URL"):
        monkeypatch.delenv(name, raising=False)
    env_file = tmp_path / ".env"
    env_file.write_text(
        "SYSTEM_DATABASE_URL=postgresql+psycopg://application:private-secret@example.invalid/system\n"
        "DATABASE_URL=sqlite:///another.db\nJWT_SECRET=private-signing-secret-never-print\n",
        encoding="utf-8",
    )

    with pytest.raises(ValidationError) as rejected:
        Settings(_env_file=env_file)

    message = str(rejected.value)
    assert "DATABASE_URL" in message and "SYSTEM_DATABASE_URL" in message
    assert "private-secret" not in message
    assert "another.db" not in message
    assert "private-signing-secret" not in message


def test_unconfigured_aliases_share_persistent_local_default(monkeypatch):
    for name in ("SYSTEM_DATABASE_URL", "DATABASE_URL"):
        monkeypatch.delenv(name, raising=False)

    config = Settings(_env_file=None)

    assert config.DATABASE_URL == config.SYSTEM_DATABASE_URL
    assert config.DATABASE_URL.startswith("sqlite:///")
    assert config.DATABASE_URL.endswith("cabinet.db")
