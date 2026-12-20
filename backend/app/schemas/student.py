"""Student profile and language preference schemas."""

from pydantic import BaseModel, Field, field_validator

from app.core.constants import (
    SUPPORTED_EXPLANATION_DIFFICULTIES,
    SUPPORTED_LANGUAGES,
    SUPPORTED_PAHADI_DIALECTS,
)


def _validate_choice(value: str, allowed: tuple[str, ...], field_name: str) -> str:
    if value not in allowed:
        raise ValueError(
            f"Unsupported {field_name} '{value}'. Allowed values: {', '.join(allowed)}."
        )
    return value


class StudentProfileResponse(BaseModel):
    uid: str
    education_level: str | None = None
    course_or_class: str | None = None
    preferred_language: str = "en"
    pahadi_dialect: str | None = None
    explanation_difficulty: str = "beginner"
    learning_goals: str | None = None


class StudentProfileUpdateRequest(BaseModel):
    education_level: str | None = Field(default=None, max_length=80)
    course_or_class: str | None = Field(default=None, max_length=120)
    preferred_language: str = "en"
    pahadi_dialect: str | None = None
    explanation_difficulty: str = "beginner"
    learning_goals: str | None = Field(default=None, max_length=1000)

    @field_validator("preferred_language")
    @classmethod
    def validate_language(cls, value: str) -> str:
        return _validate_choice(value, SUPPORTED_LANGUAGES, "preferred_language")

    @field_validator("pahadi_dialect")
    @classmethod
    def validate_dialect(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return _validate_choice(value, SUPPORTED_PAHADI_DIALECTS, "pahadi_dialect")

    @field_validator("explanation_difficulty")
    @classmethod
    def validate_difficulty(cls, value: str) -> str:
        return _validate_choice(
            value, SUPPORTED_EXPLANATION_DIFFICULTIES, "explanation_difficulty"
        )
