"""Liveness, database/provider readiness, and metrics endpoints."""

from typing import Annotated

from fastapi import APIRouter, Depends, Response, status

from app.core.config import Settings, get_settings
from app.schemas.health import HealthResponse, MetricsResponse, ReadinessResponse
from app.services.health_service import (
    check_database_readiness,
    get_liveness_status,
    get_metrics_snapshot,
)

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse)
async def health_check(
    settings: Annotated[Settings, Depends(get_settings)],
) -> HealthResponse:
    """Return service liveness without requiring a database connection."""
    return get_liveness_status(settings)


@router.get("/health/ready", response_model=ReadinessResponse)
async def readiness_check(
    response: Response,
    settings: Annotated[Settings, Depends(get_settings)],
) -> ReadinessResponse:
    """Distinguish PostgreSQL + pgvector readiness from auth and AI readiness."""
    readiness = await check_database_readiness(settings)
    if not (readiness.database_connected and readiness.pgvector_enabled):
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    return readiness


@router.get("/health/metrics", response_model=MetricsResponse)
async def metrics_check() -> MetricsResponse:
    """Expose non-sensitive request and AI usage metrics."""
    return get_metrics_snapshot()
