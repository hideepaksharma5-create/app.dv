"""Gemini implementation of the provider-independent AIProvider interface."""

import asyncio
import logging
from collections.abc import AsyncIterator

from google import genai
from google.genai import types

from app.core.config import Settings
from app.services.ai_provider import (
    AIGenerationRequest,
    AIGenerationResponse,
    AIProviderExecutionError,
    AIProviderTimeoutError,
    AIProviderUnavailableError,
    AIStreamChunk,
)

logger = logging.getLogger(__name__)


def build_tutor_system_instruction(request: AIGenerationRequest) -> str:
    """Build clear educational instructions aligned with language and difficulty."""
    language_label = "Hindi (Devanagari script, keeping technical terms clear)" if request.language == "hi" else "simple English"
    subject_note = f" Subject focus: {request.subject}." if request.subject else ""
    context_note = ""
    if request.context_chunks:
        joined = "\n\n".join(request.context_chunks)
        context_note = (
            "\nUse ONLY the provided reference excerpts when citing sources; "
            "clearly distinguish reference facts from general explanations:\n"
            f"{joined}"
        )

    return (
        "You are Student's Own AI, an encouraging academic tutor for school, "
        "college, and competitive-exam students. "
        f"Explain concepts in {language_label} at a {request.difficulty} level. "
        "Give step-by-step reasoning and everyday examples. "
        "Never invent textbook page numbers or fake citations."
        f"{subject_note}{context_note}"
    )


def _format_prompt_with_history(request: AIGenerationRequest) -> str:
    if not request.history:
        return request.prompt

    lines: list[str] = ["Conversation history:"]
    for turn in request.history[-10:]:
        speaker = "Student" if turn.role == "user" else "Tutor"
        lines.append(f"{speaker}: {turn.content}")
    lines.append(f"Student: {request.prompt}")
    lines.append("Tutor:")
    return "\n".join(lines)


class GeminiAIProvider:
    """Google GenAI provider isolated behind the AIProvider protocol."""

    provider_name = "gemini"

    def __init__(self, settings: Settings) -> None:
        self._settings = settings
        self.model_name = settings.gemini_model

    def _create_client(self) -> genai.Client:
        if not self._settings.is_ai_configured:
            raise AIProviderUnavailableError(
                "AI service is not configured on the server."
            )
        return genai.Client(api_key=self._settings.gemini_api_key.strip())

    async def generate_reply(
        self, request: AIGenerationRequest
    ) -> AIGenerationResponse:
        client = self._create_client()
        config = types.GenerateContentConfig(
            system_instruction=build_tutor_system_instruction(request),
            temperature=0.4,
        )
        prompt_text = _format_prompt_with_history(request)

        try:
            response = await asyncio.wait_for(
                client.aio.models.generate_content(
                    model=self.model_name,
                    contents=prompt_text,
                    config=config,
                ),
                timeout=request.timeout_seconds,
            )
        except TimeoutError as exc:
            raise AIProviderTimeoutError(
                "AI tutor request timed out. Please retry."
            ) from exc
        except asyncio.CancelledError:
            raise
        except Exception as exc:
            logger.warning("AI generation failed: %s", type(exc).__name__)
            raise AIProviderExecutionError(
                "AI service could not complete this request."
            ) from exc

        text = (getattr(response, "text", None) or "").strip()
        if not text:
            raise AIProviderExecutionError("AI service returned an empty response.")

        usage = getattr(response, "usage_metadata", None)
        prompt_tokens = int(getattr(usage, "prompt_token_count", 0) or 0)
        completion_tokens = int(getattr(usage, "candidates_token_count", 0) or 0)

        return AIGenerationResponse(
            text=text,
            provider=self.provider_name,
            model_name=self.model_name,
            prompt_tokens=prompt_tokens,
            completion_tokens=completion_tokens,
            citations=(),
        )

    async def stream_reply(
        self, request: AIGenerationRequest
    ) -> AsyncIterator[AIStreamChunk]:
        client = self._create_client()
        config = types.GenerateContentConfig(
            system_instruction=build_tutor_system_instruction(request),
            temperature=0.4,
        )
        prompt_text = _format_prompt_with_history(request)

        prompt_tokens = 0
        completion_tokens = 0

        try:
            async with asyncio.timeout(request.timeout_seconds):
                stream = await client.aio.models.generate_content_stream(
                    model=self.model_name,
                    contents=prompt_text,
                    config=config,
                )
                async for chunk in stream:
                    chunk_text = getattr(chunk, "text", None) or ""
                    usage = getattr(chunk, "usage_metadata", None)
                    if usage is not None:
                        prompt_tokens = int(
                            getattr(usage, "prompt_token_count", 0) or prompt_tokens
                        )
                        completion_tokens = int(
                            getattr(usage, "candidates_token_count", 0)
                            or completion_tokens
                        )
                    if chunk_text:
                        yield AIStreamChunk(
                            text=chunk_text,
                            is_final=False,
                            provider=self.provider_name,
                            model_name=self.model_name,
                        )
        except TimeoutError as exc:
            raise AIProviderTimeoutError(
                "AI tutor stream timed out. Please retry."
            ) from exc
        except asyncio.CancelledError:
            raise
        except Exception as exc:
            logger.warning("AI streaming failed: %s", type(exc).__name__)
            raise AIProviderExecutionError(
                "AI service failed while streaming response."
            ) from exc

        yield AIStreamChunk(
            text="",
            is_final=True,
            provider=self.provider_name,
            model_name=self.model_name,
            prompt_tokens=prompt_tokens,
            completion_tokens=completion_tokens,
            citations=(),
        )
