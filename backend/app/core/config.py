"""Application settings loaded from environment variables and .env."""

from functools import lru_cache
from pathlib import Path

from pydantic import field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Runtime settings for the FastAPI backend."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_env: str = "development"
    app_name: str = "Student's Own AI API"
    api_v1_prefix: str = "/api/v1"
    backend_cors_origins: str = "http://localhost:8080,http://127.0.0.1:8080"

    postgres_user: str = "postgres"
    postgres_password: str = "CHANGE_ME"
    postgres_db: str = "students_own_ai"
    database_url: str = (
        "postgresql+asyncpg://postgres:CHANGE_ME@localhost:5432/students_own_ai"
    )

    ai_provider: str = "gemini"
    gemini_api_key: str = "CHANGE_ME"
    gemini_model: str = "gemini-2.5-flash"
    ai_timeout_seconds: float = 30.0
    ai_max_prompt_chars: int = 4000
    ai_rate_limit_requests: int = 20
    ai_rate_limit_window_seconds: int = 60
    max_request_body_bytes: int = 1_048_576

    firebase_project_id: str = "CHANGE_ME"
    google_application_credentials: str = "CHANGE_ME"
    allow_dev_auth: bool = True
    dev_auth_secret: str = "dev-only-change-me-local-secret"

    max_pdf_size_mb: int = 20
    upload_dir: str = "./uploads"

    @field_validator("backend_cors_origins", mode="before")
    @classmethod
    def normalize_origins(cls, value: str) -> str:
        return value.strip()

    @model_validator(mode="after")
    def validate_security_invariants(self) -> "Settings":
        if self.app_env != "development":
            if self.allow_dev_auth:
                raise ValueError(
                    "ALLOW_DEV_AUTH must be false outside the development environment."
                )
            if "CHANGE_ME" in self.database_url:
                raise ValueError(
                    "DATABASE_URL must not contain CHANGE_ME outside development."
                )
            if self.dev_auth_secret == "dev-only-change-me-local-secret":
                object.__setattr__(self, "dev_auth_secret", "")
        if self.ai_timeout_seconds <= 0:
            raise ValueError("AI_TIMEOUT_SECONDS must be positive.")
        if self.ai_max_prompt_chars <= 0:
            raise ValueError("AI_MAX_PROMPT_CHARS must be positive.")
        if self.ai_rate_limit_requests <= 0 or self.ai_rate_limit_window_seconds <= 0:
            raise ValueError("AI rate limit settings must be positive.")
        return self

    @property
    def cors_origins_list(self) -> list[str]:
        return [
            origin.strip()
            for origin in self.backend_cors_origins.split(",")
            if origin.strip()
        ]

    @property
    def cors_origin_regex(self) -> str | None:
        if self.app_env == "development":
            return r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"
        return None

    @property
    def is_firebase_configured(self) -> bool:
        if not self.firebase_project_id or self.firebase_project_id == "CHANGE_ME":
            return False
        cred_path = self.google_application_credentials.strip()
        if cred_path and cred_path != "CHANGE_ME":
            return Path(cred_path).is_file()
        return True

    @property
    def is_ai_configured(self) -> bool:
        key = self.gemini_api_key.strip()
        return bool(key) and "CHANGE_ME" not in key

    @property
    def is_dev_auth_enabled(self) -> bool:
        return self.app_env == "development" and self.allow_dev_auth


@lru_cache
def get_settings() -> Settings:
    """Return cached settings instance."""
    return Settings()
