"""Authenticated AI Study Tutor conversation and streaming endpoints."""

import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Request
from fastapi.responses import StreamingResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.rate_limit import ai_rate_limiter
from app.core.security import AuthenticatedUser, get_current_user
from app.db.session import get_db
from app.schemas.tutor import (
    TutorChatRequest,
    TutorChatResponse,
    TutorConversationDetailResponse,
    TutorConversationSchema,
    TutorDeleteResponse,
)
from app.services.ai_provider import AIProvider
from app.services.tutor_service import (
    delete_conversation,
    get_ai_provider,
    get_conversation_detail,
    list_conversations,
    send_tutor_message,
    stream_tutor_message,
)

router = APIRouter(prefix="/tutor", tags=["tutor"])


@router.get("/conversations", response_model=list[TutorConversationSchema])
async def get_tutor_conversations(
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> list[TutorConversationSchema]:
    """List the authenticated student's AI Tutor conversations."""
    return await list_conversations(db, current_user)


@router.get(
    "/conversations/{conversation_id}/messages",
    response_model=TutorConversationDetailResponse,
)
async def get_tutor_conversation_messages(
    conversation_id: uuid.UUID,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> TutorConversationDetailResponse:
    """Fetch conversation metadata and ordered messages for an owned conversation."""
    return await get_conversation_detail(db, current_user, conversation_id)


@router.delete(
    "/conversations/{conversation_id}",
    response_model=TutorDeleteResponse,
)
async def delete_tutor_conversation(
    conversation_id: uuid.UUID,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> TutorDeleteResponse:
    """Delete an owned AI Tutor conversation."""
    return await delete_conversation(db, current_user, conversation_id)


@router.post("/chat", response_model=TutorChatResponse)
async def chat_with_tutor(
    payload: TutorChatRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
    ai_provider: Annotated[AIProvider, Depends(get_ai_provider)],
    settings: Annotated[Settings, Depends(get_settings)],
) -> TutorChatResponse:
    """Submit a student question and receive a stored AI Tutor answer."""
    ai_rate_limiter.check(
        current_user.uid,
        max_requests=settings.ai_rate_limit_requests,
        window_seconds=settings.ai_rate_limit_window_seconds,
    )
    return await send_tutor_message(db, current_user, payload, ai_provider, settings)


@router.post("/chat/stream")
async def stream_chat_with_tutor(
    request: Request,
    payload: TutorChatRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
    ai_provider: Annotated[AIProvider, Depends(get_ai_provider)],
    settings: Annotated[Settings, Depends(get_settings)],
) -> StreamingResponse:
    """Stream an AI Tutor explanation using Server-Sent Events (SSE)."""
    ai_rate_limiter.check(
        current_user.uid,
        max_requests=settings.ai_rate_limit_requests,
        window_seconds=settings.ai_rate_limit_window_seconds,
    )
    return StreamingResponse(
        stream_tutor_message(
            db,
            current_user,
            payload,
            ai_provider,
            settings,
            is_disconnected=request.is_disconnected,
        ),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "X-Accel-Buffering": "no",
        },
    )
