"""Health, readiness, and CORS endpoint tests."""

import pytest
from fastapi.testclient import TestClient
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import Settings
from app.main import app
from app.schemas.health import ReadinessResponse
from app.services.health_service import check_database_readiness

client = TestClient(app)


def test_health_liveness_returns_ok() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "ok"
    assert "service" in payload
    assert "environment" in payload


def test_readiness_returns_503_when_database_unavailable(monkeypatch) -> None:
    async def _fake_unavailable(_settings: Settings) -> ReadinessResponse:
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


def test_readiness_returns_503_when_pgvector_disabled(monkeypatch) -> None:
    async def _fake_degraded(_settings: Settings) -> ReadinessResponse:
        return ReadinessResponse(
            status="degraded",
            database_connected=True,
            pgvector_enabled=False,
            detail="pgvector extension is not enabled.",
        )

    monkeypatch.setattr("app.api.health.check_database_readiness", _fake_degraded)
    response = client.get("/health/ready")
    assert response.status_code == 503
    payload = response.json()
    assert payload["database_connected"] is True
    assert payload["pgvector_enabled"] is False


def test_readiness_returns_200_when_database_and_pgvector_ready(monkeypatch) -> None:
    async def _fake_ready(_settings: Settings) -> ReadinessResponse:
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


@pytest.mark.asyncio
async def test_health_service_masks_error_detail_outside_development(
    monkeypatch,
) -> None:
    def _boom() -> object:
        raise SQLAlchemyError("secret-host-string")

    monkeypatch.setattr("app.services.health_service.get_engine", _boom)
    res = await check_database_readiness(Settings(app_env="production"))
    assert res.database_connected is False
    assert res.detail == "Database connectivity check failed."
    assert "secret-host-string" not in (res.detail or "")


def test_cors_preflight_allows_dev_localhost_ports() -> None:
    response = client.options(
        "/health",
        headers={
            "Origin": "http://127.0.0.1:54321",
            "Access-Control-Request-Method": "GET",
        },
    )
    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") == "http://127.0.0.1:54321"
