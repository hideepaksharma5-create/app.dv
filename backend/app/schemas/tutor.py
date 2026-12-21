"""Pydantic v2 request and response schemas for AI Study Tutor."""

import uuid
from datetime import datetime

from pydantic import BaseModel, Field, field_validator

from app.core.constants import (
    SUPPORTED_EXPLANATION_DIFFICULTIES,
    SUPPORTED_LANGUAGES,
)


class TutorCitationSchema(BaseModel):
    source_title: str
    page_number: int | None = None
    excerpt: str | None = None


class TutorMessageSchema(BaseModel):
    id: uuid.UUID
    role: str
    content: str
    citations: list[TutorCitationSchema] = Field(default_factory=list)
    created_at: datetime


class TutorConversationSchema(BaseModel):
    id: uuid.UUID
    title: str
    subject: str | None = None
    language: str
    difficulty: str
    created_at: datetime
    updated_at: datetime


class TutorConversationDetailResponse(BaseModel):
    conversation: TutorConversationSchema
    messages: list[TutorMessageSchema]


class TutorUsageSchema(BaseModel):
    prompt_tokens: int = 0
    completion_tokens: int = 0
    latency_ms: int = 0


class TutorChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    conversation_id: uuid.UUID | None = None
    subject: str | None = Field(default=None, max_length=120)
    language: str = "en"
    difficulty: str = "beginner"

    @field_validator("message")
    @classmethod
    def validate_non_blank_message(cls, value: str) -> str:
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Question message must not be empty.")
        return trimmed

    @field_validator("language")
    @classmethod
    def validate_language(cls, value: str) -> str:
        if value not in SUPPORTED_LANGUAGES:
            raise ValueError(
                f"Unsupported language '{value}'. Allowed: {', '.join(SUPPORTED_LANGUAGES)}."
            )
        return value

    @field_validator("difficulty")
    @classmethod
    def validate_difficulty(cls, value: str) -> str:
        if value not in SUPPORTED_EXPLANATION_DIFFICULTIES:
            raise ValueError(
                "Unsupported difficulty. Allowed: "
                f"{', '.join(SUPPORTED_EXPLANATION_DIFFICULTIES)}."
            )
        return value


class TutorChatResponse(BaseModel):
    conversation_id: uuid.UUID
    user_message: TutorMessageSchema
    assistant_message: TutorMessageSchema
    usage: TutorUsageSchema


class TutorDeleteResponse(BaseModel):
    deleted: bool
    conversation_id: uuid.UUID
