"""Structured logging, request ID correlation, size limits, and metrics."""

import json
import logging
import time
import uuid
from contextvars import ContextVar
from dataclasses import dataclass, field
from threading import Lock

from fastapi import Request, Response, status
from fastapi.responses import JSONResponse
from starlette.middleware.base import BaseHTTPMiddleware, RequestResponseEndpoint

request_id_ctx: ContextVar[str] = ContextVar("request_id", default="-")


class JsonLogFormatter(logging.Formatter):
    """Formats log records as single-line structured JSON with request_id."""

    def format(self, record: logging.LogRecord) -> str:
        payload: dict[str, object] = {
            "timestamp": self.formatTime(record, self.datefmt),
            "level": record.levelname,
            "logger": record.name,
            "request_id": request_id_ctx.get(),
            "message": record.getMessage(),
        }
        if record.exc_info:
            payload["exception"] = self.formatException(record.exc_info)
        return json.dumps(payload, ensure_ascii=False)


def configure_logging() -> None:
    """Configure root logger with structured JSON formatting."""
    root = logging.getLogger()
    root.setLevel(logging.INFO)
    handler = logging.StreamHandler()
    handler.setFormatter(JsonLogFormatter())
    root.handlers = [handler]


@dataclass
class MetricsRegistry:
    """Thread-safe in-memory counters for HTTP requests and AI workload usage."""

    _lock: Lock = field(default_factory=Lock, repr=False)
    http_requests_total: int = 0
    http_errors_total: int = 0
    ai_requests_total: int = 0
    ai_errors_total: int = 0
    ai_prompt_tokens_total: int = 0
    ai_completion_tokens_total: int = 0
    ai_latency_ms_total: int = 0

    def record_http(self, status_code: int) -> None:
        with self._lock:
            self.http_requests_total += 1
            if status_code >= 500:
                self.http_errors_total += 1

    def record_ai(
        self,
        *,
        success: bool,
        prompt_tokens: int = 0,
        completion_tokens: int = 0,
        latency_ms: int = 0,
    ) -> None:
        with self._lock:
            self.ai_requests_total += 1
            if not success:
                self.ai_errors_total += 1
            self.ai_prompt_tokens_total += max(0, prompt_tokens)
            self.ai_completion_tokens_total += max(0, completion_tokens)
            self.ai_latency_ms_total += max(0, latency_ms)

    def snapshot(self) -> dict[str, int | float]:
        with self._lock:
            avg_latency = (
                round(self.ai_latency_ms_total / self.ai_requests_total, 2)
                if self.ai_requests_total > 0
                else 0.0
            )
            return {
                "http_requests_total": self.http_requests_total,
                "http_errors_total": self.http_errors_total,
                "ai_requests_total": self.ai_requests_total,
                "ai_errors_total": self.ai_errors_total,
                "ai_prompt_tokens_total": self.ai_prompt_tokens_total,
                "ai_completion_tokens_total": self.ai_completion_tokens_total,
                "ai_avg_latency_ms": avg_latency,
            }


metrics_registry = MetricsRegistry()
_http_logger = logging.getLogger("app.http")


class RequestContextMiddleware(BaseHTTPMiddleware):
    """Assigns X-Request-ID, enforces request body limits, and logs latency."""

    def __init__(self, app, max_request_body_bytes: int) -> None:  # type: ignore[no-untyped-def]
        super().__init__(app)
        self._max_bytes = max_request_body_bytes

    async def dispatch(
        self, request: Request, call_next: RequestResponseEndpoint
    ) -> Response:
        req_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
        token = request_id_ctx.set(req_id)
        started = time.perf_counter()

        content_length = request.headers.get("content-length")
        if content_length is not None:
            try:
                if int(content_length) > self._max_bytes:
                    metrics_registry.record_http(status.HTTP_413_CONTENT_TOO_LARGE)
                    request_id_ctx.reset(token)
                    return JSONResponse(
                        status_code=status.HTTP_413_CONTENT_TOO_LARGE,
                        content={
                            "detail": (
                                f"Request body exceeds maximum size of "
                                f"{self._max_bytes} bytes."
                            ),
                            "request_id": req_id,
                        },
                        headers={"X-Request-ID": req_id},
                    )
            except ValueError:
                pass

        try:
            response = await call_next(request)
            duration_ms = round((time.perf_counter() - started) * 1000, 2)
            metrics_registry.record_http(response.status_code)
            response.headers["X-Request-ID"] = req_id
            _http_logger.info(
                "method=%s path=%s status=%s duration_ms=%s",
                request.method,
                request.url.path,
                response.status_code,
                duration_ms,
            )
            return response
        finally:
            request_id_ctx.reset(token)
