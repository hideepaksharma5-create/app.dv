"""Health and readiness response schemas."""

from pydantic import BaseModel


class HealthResponse(BaseModel):
    status: str
    service: str
    environment: str


class ReadinessResponse(BaseModel):
    status: str
    database_connected: bool
    pgvector_enabled: bool
    detail: str | None = None
