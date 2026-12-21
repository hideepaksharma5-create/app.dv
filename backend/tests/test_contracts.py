"""Cross-layer contract, auth, service, and wire-code parity tests."""

import re
from pathlib import Path
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from app.core.config import Settings, get_settings
from app.core.constants import (
    SUPPORTED_DOCUMENT_STATUSES,
    SUPPORTED_EXPLANATION_DIFFICULTIES,
    SUPPORTED_LANGUAGES,
    SUPPORTED_MESSAGE_ROLES,
    SUPPORTED_PAHADI_DIALECTS,
)
from app.core.security import AuthenticatedUser
from app.db.models import (
    Conversation,
    Document,
    GeneratedNote,
    Message,
    Quiz,
    StudentProfile,
)
from app.main import app
from app.schemas.student import StudentProfileUpdateRequest
from app.services.student_service import get_student_profile

client = TestClient(app)


def test_auth_me_returns_503_when_firebase_unconfigured() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        firebase_project_id="CHANGE_ME",
        allow_dev_auth=False,
    )
    try:
        response = client.get("/api/v1/auth/me")
        assert response.status_code == 503
    finally:
        app.dependency_overrides.clear()


def test_auth_me_returns_503_when_credentials_file_missing() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        firebase_project_id="demo-project-id",
        google_application_credentials="/nonexistent/service-account.json",
    )
    try:
        response = client.get(
            "/api/v1/auth/me",
            headers={"Authorization": "Bearer dummy-token"},
        )
        assert response.status_code == 503
    finally:
        app.dependency_overrides.clear()


def test_auth_me_returns_401_when_token_missing() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        firebase_project_id="demo-project-id",
        google_application_credentials="",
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
        StudentProfileUpdateRequest(preferred_language="fr")

    with pytest.raises(ValidationError):
        StudentProfileUpdateRequest(pahadi_dialect="generic_pahadi")

    with pytest.raises(ValidationError):
        StudentProfileUpdateRequest(explanation_difficulty="expert")


@pytest.mark.asyncio
async def test_get_student_profile_is_strictly_read_only_for_new_users() -> None:
    class _FakeDb:
        def __init__(self) -> None:
            self.added: list[object] = []
            self.flushed = False
            self.committed = False

        async def execute(self, _stmt: object) -> object:
            return SimpleNamespace(scalar_one_or_none=lambda: None)

        def add(self, obj: object) -> None:
            self.added.append(obj)

        async def flush(self) -> None:
            self.flushed = True

        async def commit(self) -> None:
            self.committed = True

    fake_db = _FakeDb()
    auth_user = AuthenticatedUser(uid="new-uid-123", email="s@example.com")
    profile = await get_student_profile(fake_db, auth_user)  # type: ignore[arg-type]

    assert profile.uid == "new-uid-123"
    assert profile.preferred_language == "en"
    assert fake_db.added == []
    assert fake_db.flushed is False
    assert fake_db.committed is False


def _constraints_text(model: type) -> str:
    return " ".join(
        str(c.sqltext)
        for c in model.__table__.constraints  # type: ignore[attr-defined]
        if getattr(c, "sqltext", None) is not None
    )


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

    profile_sql = _constraints_text(StudentProfile)
    for lang in SUPPORTED_LANGUAGES:
        assert f"'{lang}'" in profile_sql
    for dialect in SUPPORTED_PAHADI_DIALECTS:
        assert f"'{dialect}'" in profile_sql
    for diff in SUPPORTED_EXPLANATION_DIFFICULTIES:
        assert f"'{diff}'" in profile_sql

    for model in (Conversation, GeneratedNote, Quiz):
        model_sql = _constraints_text(model)
        for lang in SUPPORTED_LANGUAGES:
            assert f"'{lang}'" in model_sql

    quiz_sql = _constraints_text(Quiz)
    for diff in SUPPORTED_EXPLANATION_DIFFICULTIES:
        assert f"'{diff}'" in quiz_sql

    message_sql = _constraints_text(Message)
    for role in SUPPORTED_MESSAGE_ROLES:
        assert f"'{role}'" in message_sql

    doc_sql = _constraints_text(Document)
    for doc_status in SUPPORTED_DOCUMENT_STATUSES:
        assert f"'{doc_status}'" in doc_sql

    migration_0001 = (
        repo_root / "backend" / "alembic" / "versions" / "0001_initial_schema.py"
    ).read_text(encoding="utf-8")
    for lang in SUPPORTED_LANGUAGES:
        assert re.search(rf"'{re.escape(lang)}'", migration_0001)
    for dialect in SUPPORTED_PAHADI_DIALECTS:
        assert re.search(rf"'{re.escape(dialect)}'", migration_0001)

    migration_0002 = (
        repo_root
        / "backend"
        / "alembic"
        / "versions"
        / "0002_schema_hardening_and_hnsw.py"
    ).read_text(encoding="utf-8")
    assert "ix_document_chunks_embedding_hnsw" in migration_0002
    assert "ck_quizzes_difficulty" in migration_0002
