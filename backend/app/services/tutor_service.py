"""AI Study Tutor persistence, streaming, and usage tracking service."""

import asyncio
import json
import time
import uuid
from collections.abc import AsyncIterator, Awaitable, Callable
from typing import Annotated

from fastapi import Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.observability import metrics_registry, request_id_ctx
from app.core.security import AuthenticatedUser
from app.db.models import AIUsageLog, Conversation, Message
from app.schemas.tutor import (
    TutorChatRequest,
    TutorChatResponse,
    TutorCitationSchema,
    TutorConversationDetailResponse,
    TutorConversationSchema,
    TutorDeleteResponse,
    TutorMessageSchema,
    TutorUsageSchema,
)
from app.services.ai_provider import (
    AIGenerationRequest,
    AIMessageTurn,
    AIProvider,
    AIProviderExecutionError,
    AIProviderTimeoutError,
    AIProviderUnavailableError,
)
from app.services.gemini_provider import GeminiAIProvider
from app.services.user_service import get_or_create_user, get_user_by_uid


def get_ai_provider(
    settings: Annotated[Settings, Depends(get_settings)],
) -> AIProvider:
    """Resolve the active AI provider implementation."""
    return GeminiAIProvider(settings)


def _to_citation_list(raw: object) -> list[TutorCitationSchema]:
    if not isinstance(raw, list):
        return []
    items: list[TutorCitationSchema] = []
    for entry in raw:
        if isinstance(entry, dict) and "source_title" in entry:
            items.append(TutorCitationSchema(**entry))
    return items


def _to_message_schema(msg: Message) -> TutorMessageSchema:
    return TutorMessageSchema(
        id=msg.id,
        role=msg.role,
        content=msg.content,
        citations=_to_citation_list(msg.citations),
        created_at=msg.created_at,
    )


def _to_conversation_schema(conv: Conversation) -> TutorConversationSchema:
    return TutorConversationSchema(
        id=conv.id,
        title=conv.title,
        subject=conv.subject,
        language=conv.language,
        difficulty=conv.difficulty,
        created_at=conv.created_at,
        updated_at=conv.updated_at,
    )


def _derive_title(prompt: str) -> str:
    compact = " ".join(prompt.split())
    return compact[:77] + "..." if len(compact) > 80 else compact


async def list_conversations(
    db: AsyncSession, auth_user: AuthenticatedUser
) -> list[TutorConversationSchema]:
    """List all conversations belonging strictly to the authenticated student."""
    user = await get_user_by_uid(db, auth_user.uid)
    if user is None:
        return []

    result = await db.execute(
        select(Conversation)
        .where(Conversation.user_id == user.id)
        .order_by(Conversation.updated_at.desc())
    )
    return [_to_conversation_schema(conv) for conv in result.scalars().all()]


async def _load_owned_conversation(
    db: AsyncSession, user_id: uuid.UUID, conversation_id: uuid.UUID
) -> Conversation:
    result = await db.execute(
        select(Conversation).where(
            Conversation.id == conversation_id,
            Conversation.user_id == user_id,
        )
    )
    conv = result.scalar_one_or_none()
    if conv is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Conversation not found.",
        )
    return conv


async def get_conversation_detail(
    db: AsyncSession, auth_user: AuthenticatedUser, conversation_id: uuid.UUID
) -> TutorConversationDetailResponse:
    """Return a single owned conversation and its ordered message history."""
    user = await get_user_by_uid(db, auth_user.uid)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Conversation not found.",
        )

    conv = await _load_owned_conversation(db, user.id, conversation_id)
    messages_result = await db.execute(
        select(Message)
        .where(
            Message.conversation_id == conv.id,
            Message.user_id == user.id,
        )
        .order_by(Message.created_at.asc())
    )
    return TutorConversationDetailResponse(
        conversation=_to_conversation_schema(conv),
        messages=[_to_message_schema(m) for m in messages_result.scalars().all()],
    )


async def delete_conversation(
    db: AsyncSession, auth_user: AuthenticatedUser, conversation_id: uuid.UUID
) -> TutorDeleteResponse:
    """Delete an owned conversation and its messages."""
    user = await get_user_by_uid(db, auth_user.uid)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Conversation not found.",
        )
    conv = await _load_owned_conversation(db, user.id, conversation_id)
    await db.delete(conv)
    await db.commit()
    return TutorDeleteResponse(deleted=True, conversation_id=conversation_id)


async def _prepare_turn(
    db: AsyncSession,
    auth_user: AuthenticatedUser,
    payload: TutorChatRequest,
    settings: Settings,
) -> tuple[uuid.UUID, Conversation, Message, tuple[AIMessageTurn, ...]]:
    if len(payload.message) > settings.ai_max_prompt_chars:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail=(
                f"Question exceeds maximum allowed length of "
                f"{settings.ai_max_prompt_chars} characters."
            ),
        )

    user = await get_or_create_user(db, auth_user)
    if payload.conversation_id is not None:
        conv = await _load_owned_conversation(db, user.id, payload.conversation_id)
        history_result = await db.execute(
            select(Message)
            .where(Message.conversation_id == conv.id)
            .order_by(Message.created_at.asc())
        )
        history = tuple(
            AIMessageTurn(role=m.role, content=m.content)
            for m in history_result.scalars().all()
        )
    else:
        conv = Conversation(
            user_id=user.id,
            title=_derive_title(payload.message),
            subject=payload.subject,
            language=payload.language,
            difficulty=payload.difficulty,
        )
        db.add(conv)
        await db.flush()
        history = ()

    user_msg = Message(
        user_id=user.id,
        conversation_id=conv.id,
        role="user",
        content=payload.message,
    )
    db.add(user_msg)
    await db.commit()
    await db.refresh(conv)
    await db.refresh(user_msg)
    return user.id, conv, user_msg, history


async def _record_usage(
    db: AsyncSession,
    *,
    user_id: uuid.UUID,
    conversation_id: uuid.UUID,
    provider: str,
    model_name: str,
    prompt_tokens: int,
    completion_tokens: int,
    latency_ms: int,
    usage_status: str,
) -> None:
    usage = AIUsageLog(
        user_id=user_id,
        conversation_id=conversation_id,
        request_id=request_id_ctx.get(),
        provider=provider,
        model_name=model_name,
        prompt_tokens=prompt_tokens,
        completion_tokens=completion_tokens,
        latency_ms=latency_ms,
        status=usage_status,
    )
    db.add(usage)
    await db.commit()


async def send_tutor_message(
    db: AsyncSession,
    auth_user: AuthenticatedUser,
    payload: TutorChatRequest,
    ai_provider: AIProvider,
    settings: Settings,
) -> TutorChatResponse:
    """Persist user question, call AIProvider, and store assistant reply + usage."""
    user_id, conv, user_msg, history = await _prepare_turn(
        db, auth_user, payload, settings
    )

    ai_req = AIGenerationRequest(
        prompt=payload.message,
        language=payload.language,
        difficulty=payload.difficulty,
        subject=payload.subject or conv.subject,
        history=history,
        timeout_seconds=settings.ai_timeout_seconds,
    )

    started = time.perf_counter()
    try:
        ai_res = await ai_provider.generate_reply(ai_req)
    except AIProviderUnavailableError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=ai_provider.provider_name,
            model_name=ai_provider.model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="error",
        )
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from exc
    except AIProviderTimeoutError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=ai_provider.provider_name,
            model_name=ai_provider.model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="timeout",
        )
        raise HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail=str(exc),
        ) from exc
    except AIProviderExecutionError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=ai_provider.provider_name,
            model_name=ai_provider.model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="error",
        )
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=str(exc),
        ) from exc

    latency_ms = int((time.perf_counter() - started) * 1000)
    citations_payload = [c.to_dict() for c in ai_res.citations]
    assistant_msg = Message(
        user_id=user_id,
        conversation_id=conv.id,
        role="assistant",
        content=ai_res.text,
        citations=citations_payload,
    )
    db.add(assistant_msg)
    await db.flush()

    metrics_registry.record_ai(
        success=True,
        prompt_tokens=ai_res.prompt_tokens,
        completion_tokens=ai_res.completion_tokens,
        latency_ms=latency_ms,
    )
    await _record_usage(
        db,
        user_id=user_id,
        conversation_id=conv.id,
        provider=ai_res.provider,
        model_name=ai_res.model_name,
        prompt_tokens=ai_res.prompt_tokens,
        completion_tokens=ai_res.completion_tokens,
        latency_ms=latency_ms,
        usage_status="success",
    )
    await db.refresh(assistant_msg)

    return TutorChatResponse(
        conversation_id=conv.id,
        user_message=_to_message_schema(user_msg),
        assistant_message=_to_message_schema(assistant_msg),
        usage=TutorUsageSchema(
            prompt_tokens=ai_res.prompt_tokens,
            completion_tokens=ai_res.completion_tokens,
            latency_ms=latency_ms,
        ),
    )


def _sse_event(payload: dict[str, object]) -> str:
    return f"data: {json.dumps(payload, ensure_ascii=False)}\n\n"


async def stream_tutor_message(
    db: AsyncSession,
    auth_user: AuthenticatedUser,
    payload: TutorChatRequest,
    ai_provider: AIProvider,
    settings: Settings,
    is_disconnected: Callable[[], Awaitable[bool]],
) -> AsyncIterator[str]:
    """Stream AI Tutor response chunks via SSE and persist completed message + usage."""
    user_id, conv, user_msg, history = await _prepare_turn(
        db, auth_user, payload, settings
    )

    ai_req = AIGenerationRequest(
        prompt=payload.message,
        language=payload.language,
        difficulty=payload.difficulty,
        subject=payload.subject or conv.subject,
        history=history,
        timeout_seconds=settings.ai_timeout_seconds,
    )

    yield _sse_event(
        {
            "type": "meta",
            "conversation_id": str(conv.id),
            "user_message_id": str(user_msg.id),
        }
    )

    started = time.perf_counter()
    accumulated: list[str] = []
    prompt_tokens = 0
    completion_tokens = 0
    citations_payload: list[dict[str, object]] = []
    provider_name = ai_provider.provider_name
    model_name = ai_provider.model_name

    try:
        async for chunk in ai_provider.stream_reply(ai_req):
            if await is_disconnected():
                latency_ms = int((time.perf_counter() - started) * 1000)
                metrics_registry.record_ai(success=False, latency_ms=latency_ms)
                await _record_usage(
                    db,
                    user_id=user_id,
                    conversation_id=conv.id,
                    provider=provider_name,
                    model_name=model_name,
                    prompt_tokens=prompt_tokens,
                    completion_tokens=completion_tokens,
                    latency_ms=latency_ms,
                    usage_status="cancelled",
                )
                return

            if chunk.text:
                accumulated.append(chunk.text)
                yield _sse_event({"type": "delta", "text": chunk.text})

            if chunk.is_final:
                prompt_tokens = chunk.prompt_tokens
                completion_tokens = chunk.completion_tokens
                citations_payload = [c.to_dict() for c in chunk.citations]
                if chunk.provider:
                    provider_name = chunk.provider
                if chunk.model_name:
                    model_name = chunk.model_name
    except asyncio.CancelledError:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=provider_name,
            model_name=model_name,
            prompt_tokens=prompt_tokens,
            completion_tokens=completion_tokens,
            latency_ms=latency_ms,
            usage_status="cancelled",
        )
        raise
    except AIProviderUnavailableError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=provider_name,
            model_name=model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="error",
        )
        yield _sse_event({"type": "error", "status": 503, "detail": str(exc)})
        return
    except AIProviderTimeoutError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=provider_name,
            model_name=model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="timeout",
        )
        yield _sse_event({"type": "error", "status": 504, "detail": str(exc)})
        return
    except AIProviderExecutionError as exc:
        latency_ms = int((time.perf_counter() - started) * 1000)
        metrics_registry.record_ai(success=False, latency_ms=latency_ms)
        await _record_usage(
            db,
            user_id=user_id,
            conversation_id=conv.id,
            provider=provider_name,
            model_name=model_name,
            prompt_tokens=0,
            completion_tokens=0,
            latency_ms=latency_ms,
            usage_status="error",
        )
        yield _sse_event({"type": "error", "status": 502, "detail": str(exc)})
        return

    final_text = "".join(accumulated).strip()
    latency_ms = int((time.perf_counter() - started) * 1000)

    assistant_msg = Message(
        user_id=user_id,
        conversation_id=conv.id,
        role="assistant",
        content=final_text,
        citations=citations_payload,
    )
    db.add(assistant_msg)
    await db.flush()

    metrics_registry.record_ai(
        success=True,
        prompt_tokens=prompt_tokens,
        completion_tokens=completion_tokens,
        latency_ms=latency_ms,
    )
    await _record_usage(
        db,
        user_id=user_id,
        conversation_id=conv.id,
        provider=provider_name,
        model_name=model_name,
        prompt_tokens=prompt_tokens,
        completion_tokens=completion_tokens,
        latency_ms=latency_ms,
        usage_status="success",
    )
    await db.refresh(assistant_msg)

    yield _sse_event(
        {
            "type": "done",
            "conversation_id": str(conv.id),
            "assistant_message_id": str(assistant_msg.id),
            "citations": citations_payload,
            "usage": {
                "prompt_tokens": prompt_tokens,
                "completion_tokens": completion_tokens,
                "latency_ms": latency_ms,
            },
        }
    )
