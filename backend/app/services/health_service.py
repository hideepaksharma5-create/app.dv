"""Database, provider readiness, and metrics checks."""

import logging

from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import Settings
from app.core.observability import metrics_registry
from app.db.session import get_engine
from app.schemas.health import HealthResponse, MetricsResponse, ReadinessResponse

logger = logging.getLogger(__name__)


def get_liveness_status(settings: Settings) -> HealthResponse:
    """Return basic process liveness status."""
    return HealthResponse(
        status="ok",
        service=settings.app_name,
        environment=settings.app_env,
    )


async def check_database_readiness(settings: Settings) -> ReadinessResponse:
    """Verify PostgreSQL + pgvector readiness independently from AI/Auth readiness."""
    try:
        engine = get_engine()
        async with engine.connect() as conn:
            await conn.execute(text("SELECT 1"))
            vector_row = await conn.execute(
                text("SELECT 1 FROM pg_extension WHERE extname = 'vector'")
            )
            pgvector_enabled = vector_row.scalar_one_or_none() == 1
        return ReadinessResponse(
            status="ready" if pgvector_enabled else "degraded",
            database_connected=True,
            pgvector_enabled=pgvector_enabled,
            firebase_configured=settings.is_firebase_configured,
            dev_auth_enabled=settings.is_dev_auth_enabled,
            ai_provider_ready=settings.is_ai_configured,
            detail=None if pgvector_enabled else "pgvector extension is not enabled.",
        )
    except (SQLAlchemyError, OSError) as exc:
        logger.warning("Database readiness check failed: %s", type(exc).__name__)
        detail = (
            str(exc)
            if settings.app_env == "development"
            else "Database connectivity check failed."
        )
        return ReadinessResponse(
            status="unavailable",
            database_connected=False,
            pgvector_enabled=False,
            firebase_configured=settings.is_firebase_configured,
            dev_auth_enabled=settings.is_dev_auth_enabled,
            ai_provider_ready=settings.is_ai_configured,
            detail=detail,
        )


def get_metrics_snapshot() -> MetricsResponse:
    """Return current in-memory request and AI usage counters."""
    return MetricsResponse(**metrics_registry.snapshot())
