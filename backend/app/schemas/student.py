"""Student profile and language preference schemas."""

from typing import Literal

from pydantic import BaseModel, Field

LanguageCode = Literal["en", "hi"]
PahadiDialectCode = Literal[
    "shimla_pahari",
    "mandeali",
    "kangri",
    "kullui",
    "sirmauri",
]
DifficultyCode = Literal["beginner", "intermediate", "advanced"]


class StudentProfileResponse(BaseModel):
    uid: str
    education_level: str | None = None
    course_or_class: str | None = None
    preferred_language: LanguageCode = "en"
    pahadi_dialect: PahadiDialectCode | None = None
    explanation_difficulty: DifficultyCode = "beginner"
    learning_goals: str | None = None


class StudentProfileUpdateRequest(BaseModel):
    education_level: str | None = Field(default=None, max_length=80)
    course_or_class: str | None = Field(default=None, max_length=120)
    preferred_language: LanguageCode = "en"
    pahadi_dialect: PahadiDialectCode | None = None
    explanation_difficulty: DifficultyCode = "beginner"
    learning_goals: str | None = Field(default=None, max_length=1000)
