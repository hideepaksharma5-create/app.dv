"""Provider-independent AI interfaces, data models, and exceptions."""

from collections.abc import AsyncIterator
from dataclasses import dataclass, field
from typing import Protocol


class AIProviderError(Exception):
    """Base error for AI provider failures."""


class AIProviderUnavailableError(AIProviderError):
    """Raised when the AI provider is unconfigured or unreachable."""


class AIProviderTimeoutError(AIProviderError):
    """Raised when an AI request exceeds its configured timeout."""


class AIProviderExecutionError(AIProviderError):
    """Raised when an AI provider fails during generation."""


@dataclass(frozen=True)
class AICitation:
    """Structured source citation attached to an AI answer."""

    source_title: str
    page_number: int | None = None
    excerpt: str | None = None

    def to_dict(self) -> dict[str, object]:
        return {
            "source_title": self.source_title,
            "page_number": self.page_number,
            "excerpt": self.excerpt,
        }


@dataclass(frozen=True)
class AIMessageTurn:
    """Single historical conversation turn passed to an AI provider."""

    role: str
    content: str


@dataclass(frozen=True)
class AIGenerationRequest:
    """Normalized request independent of any specific LLM vendor SDK."""

    prompt: str
    language: str = "en"
    difficulty: str = "beginner"
    subject: str | None = None
    history: tuple[AIMessageTurn, ...] = ()
    context_chunks: tuple[str, ...] = ()
    timeout_seconds: float = 30.0


@dataclass(frozen=True)
class AIStreamChunk:
    """Incremental chunk emitted during streamed generation."""

    text: str = ""
    is_final: bool = False
    provider: str = ""
    model_name: str = ""
    prompt_tokens: int = 0
    completion_tokens: int = 0
    citations: tuple[AICitation, ...] = field(default_factory=tuple)


@dataclass(frozen=True)
class AIGenerationResponse:
    """Complete normalized AI response with token usage and citations."""

    text: str
    provider: str
    model_name: str
    prompt_tokens: int = 0
    completion_tokens: int = 0
    citations: tuple[AICitation, ...] = field(default_factory=tuple)


class AIProvider(Protocol):
    """Replaceable AI backend contract."""

    provider_name: str
    model_name: str

    async def generate_reply(
        self, request: AIGenerationRequest
    ) -> AIGenerationResponse:
        """Generate a complete response for a student's question."""
        ...

    def stream_reply(
        self, request: AIGenerationRequest
    ) -> AsyncIterator[AIStreamChunk]:
        """Yield incremental text chunks followed by a final usage chunk."""
        ...
