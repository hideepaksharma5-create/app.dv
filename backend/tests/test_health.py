"""Health and readiness endpoint tests."""

from fastapi.testclient import TestClient

from app.main import app
from app.schemas.health import ReadinessResponse

client = TestClient(app)


def test_health_liveness_returns_ok() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "ok"
    assert "service" in payload
    assert "environment" in payload


def test_readiness_returns_503_when_database_unavailable(monkeypatch) -> None:
    async def _fake_unavailable() -> ReadinessResponse:
        return ReadinessResponse(
            status="unavailable",
            database_connected=False,
            pgvector_enabled=False,
            detail="Database unreachable",
        )

    monkeypatch.setattr(
        "app.api.health.check_database_readiness", _fake_unavailable
    )
    response = client.get("/health/ready")
    assert response.status_code == 503
    assert response.json()["database_connected"] is False


def test_readiness_returns_200_when_database_and_pgvector_ready(monkeypatch) -> None:
    async def _fake_ready() -> ReadinessResponse:
        return ReadinessResponse(
            status="ready",
            database_connected=True,
            pgvector_enabled=True,
            detail=None,
        )

    monkeypatch.setattr("app.api.health.check_database_readiness", _fake_ready)
    response = client.get("/health/ready")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "ready"
    assert payload["database_connected"] is True
    assert payload["pgvector_enabled"] is True
