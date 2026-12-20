"""Cross-layer contract, auth, and wire-code parity tests."""

import re
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from app.core.config import Settings, get_settings
from app.core.constants import SUPPORTED_LANGUAGES, SUPPORTED_PAHADI_DIALECTS
from app.db.models import StudentProfile
from app.main import app
from app.schemas.student import StudentProfileUpdateRequest

client = TestClient(app)


def test_auth_me_returns_503_when_firebase_unconfigured() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        firebase_project_id="CHANGE_ME"
    )
    try:
        response = client.get("/api/v1/auth/me")
        assert response.status_code == 503
    finally:
        app.dependency_overrides.clear()


def test_auth_me_returns_401_when_token_missing() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        firebase_project_id="demo-project-id"
    )
    try:
        response = client.get("/api/v1/auth/me")
        assert response.status_code == 401
    finally:
        app.dependency_overrides.clear()


def test_student_profile_schema_enforces_supported_codes() -> None:
    valid = StudentProfileUpdateRequest(
        preferred_language="hi",
        pahadi_dialect="mandeali",
        explanation_difficulty="beginner",
    )
    assert valid.preferred_language == "hi"
    assert valid.pahadi_dialect == "mandeali"

    with pytest.raises(ValidationError):
        StudentProfileUpdateRequest(preferred_language="fr")  # type: ignore[arg-type]

    with pytest.raises(ValidationError):
        StudentProfileUpdateRequest(pahadi_dialect="generic_pahadi")  # type: ignore[arg-type]


def test_wire_codes_match_flutter_and_db_constraints() -> None:
    repo_root = Path(__file__).resolve().parents[2]
    dart_settings = (
        repo_root
        / "frontend"
        / "lib"
        / "features"
        / "settings"
        / "domain"
        / "app_settings.dart"
    ).read_text(encoding="utf-8")

    for lang in SUPPORTED_LANGUAGES:
        assert f"'{lang}'" in dart_settings

    for dialect in SUPPORTED_PAHADI_DIALECTS:
        assert f"'{dialect}'" in dart_settings

    constraints_sql = " ".join(
        str(c.sqltext)
        for c in StudentProfile.__table__.constraints
        if getattr(c, "sqltext", None) is not None
    )
    for lang in SUPPORTED_LANGUAGES:
        assert f"'{lang}'" in constraints_sql
    for dialect in SUPPORTED_PAHADI_DIALECTS:
        assert f"'{dialect}'" in constraints_sql

    migration_text = (
        repo_root
        / "backend"
        / "alembic"
        / "versions"
        / "0001_initial_schema.py"
    ).read_text(encoding="utf-8")
    for lang in SUPPORTED_LANGUAGES:
        assert re.search(rf"'{re.escape(lang)}'", migration_text)
    for dialect in SUPPORTED_PAHADI_DIALECTS:
        assert re.search(rf"'{re.escape(dialect)}'", migration_text)
