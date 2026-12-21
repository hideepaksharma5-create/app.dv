"""Health, readiness, metrics, observability, and CORS endpoint tests."""

import pytest
from fastapi.testclient import TestClient
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import Settings
from app.main import app
from app.schemas.health import ReadinessResponse
from app.services.health_service import check_database_readiness

client = TestClient(app)


def test_health_liveness_returns_ok_with_request_id() -> None:
    response = client.get("/health", headers={"X-Request-ID": "req-health-1"})
    assert response.status_code == 200
    assert response.headers.get("x-request-id") == "req-health-1"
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
            firebase_configured=False,
            dev_auth_enabled=True,
            ai_provider_ready=False,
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
            firebase_configured=False,
            dev_auth_enabled=True,
            ai_provider_ready=False,
            detail="pgvector extension is not enabled.",
        )

    monkeypatch.setattr("app.api.health.check_database_readiness", _fake_degraded)
    response = client.get("/health/ready")
    assert response.status_code == 503
    payload = response.json()
    assert payload["database_connected"] is True
    assert payload["pgvector_enabled"] is False


def test_readiness_distinguishes_db_from_provider_readiness(monkeypatch) -> None:
    async def _fake_ready(_settings: Settings) -> ReadinessResponse:
        return ReadinessResponse(
            status="ready",
            database_connected=True,
            pgvector_enabled=True,
            firebase_configured=False,
            dev_auth_enabled=True,
            ai_provider_ready=False,
            detail=None,
        )

    monkeypatch.setattr("app.api.health.check_database_readiness", _fake_ready)
    response = client.get("/health/ready")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "ready"
    assert payload["database_connected"] is True
    assert payload["pgvector_enabled"] is True
    assert payload["ai_provider_ready"] is False


@pytest.mark.asyncio
async def test_health_service_masks_error_detail_outside_development(
    monkeypatch,
) -> None:
    def _boom() -> object:
        raise SQLAlchemyError("secret-host-string")

    monkeypatch.setattr("app.services.health_service.get_engine", _boom)
    res = await check_database_readiness(
        Settings(
            app_env="production",
            allow_dev_auth=False,
            database_url="postgresql+asyncpg://postgres:pw@db:5432/app",
        )
    )
    assert res.database_connected is False
    assert res.detail == "Database connectivity check failed."
    assert "secret-host-string" not in (res.detail or "")


def test_metrics_endpoint_returns_counters() -> None:
    response = client.get("/health/metrics")
    assert response.status_code == 200
    payload = response.json()
    assert "http_requests_total" in payload
    assert "ai_requests_total" in payload
    assert "ai_avg_latency_ms" in payload


def test_oversized_request_body_returns_413() -> None:
    response = client.post(
        "/api/v1/auth/dev-token",
        headers={"Content-Length": "5000000"},
        content=b"{}",
    )
    assert response.status_code == 413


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
