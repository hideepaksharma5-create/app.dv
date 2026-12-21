"""Tests preventing .env.example drift and enforcing startup config invariants."""

from pathlib import Path

import pytest

from app.core.config import Settings
from app.services.ai_provider import AIGenerationRequest, AIProviderUnavailableError
from app.services.gemini_provider import GeminiAIProvider


def test_env_example_matches_settings_fields() -> None:
    backend_root = Path(__file__).resolve().parents[1]
    env_example = (backend_root / ".env.example").read_text(encoding="utf-8")

    example_keys: set[str] = set()
    for line in env_example.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or "=" not in stripped:
            continue
        key = stripped.split("=", 1)[0].strip()
        example_keys.add(key)

    internal_only = {"api_v1_prefix"}
    settings_env_keys = {
        name.upper() for name in Settings.model_fields if name not in internal_only
    }

    missing_in_example = settings_env_keys - example_keys
    extra_in_example = example_keys - settings_env_keys

    assert missing_in_example == set(), (
        f"Keys in Settings missing from .env.example: {sorted(missing_in_example)}"
    )
    assert extra_in_example == set(), (
        f"Keys in .env.example missing from Settings: {sorted(extra_in_example)}"
    )


def test_production_blocks_dev_auth_and_change_me_database_url() -> None:
    with pytest.raises(ValueError, match="ALLOW_DEV_AUTH"):
        Settings(
            app_env="production",
            allow_dev_auth=True,
            database_url="postgresql+asyncpg://postgres:secret@db:5432/app",
        )

    with pytest.raises(ValueError, match="DATABASE_URL"):
        Settings(
            app_env="production",
            allow_dev_auth=False,
            database_url="postgresql+asyncpg://postgres:CHANGE_ME@db:5432/app",
        )


@pytest.mark.asyncio
async def test_gemini_provider_blocks_change_me_key() -> None:
    provider = GeminiAIProvider(Settings(gemini_api_key="CHANGE_ME"))
    with pytest.raises(AIProviderUnavailableError):
        await provider.generate_reply(AIGenerationRequest(prompt="What is RAM?"))
