"""Health, readiness, and metrics response schemas."""

from pydantic import BaseModel


class HealthResponse(BaseModel):
    status: str
    service: str
    environment: str


class ReadinessResponse(BaseModel):
    status: str
    database_connected: bool
    pgvector_enabled: bool
    firebase_configured: bool
    dev_auth_enabled: bool
    ai_provider_ready: bool
    detail: str | None = None


class MetricsResponse(BaseModel):
    http_requests_total: int
    http_errors_total: int
    ai_requests_total: int
    ai_errors_total: int
    ai_prompt_tokens_total: int
    ai_completion_tokens_total: int
    ai_avg_latency_ms: float
