"""Application settings loaded from environment variables and .env."""

from functools import lru_cache
from pathlib import Path

from pydantic import field_validator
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

    database_url: str = (
        "postgresql+asyncpg://postgres:CHANGE_ME@localhost:5432/students_own_ai"
    )
    ai_provider: str = "gemini"
    gemini_api_key: str = "CHANGE_ME"

    firebase_project_id: str = "CHANGE_ME"
    google_application_credentials: str = "CHANGE_ME"

    max_pdf_size_mb: int = 20
    upload_dir: str = "./uploads"

    @field_validator("backend_cors_origins", mode="before")
    @classmethod
    def normalize_origins(cls, value: str) -> str:
        return value.strip()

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


@lru_cache
def get_settings() -> Settings:
    """Return cached settings instance."""
    return Settings()
