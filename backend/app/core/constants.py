"""Shared wire-code constants aligned with Flutter frontend and database constraints."""

SUPPORTED_LANGUAGES: tuple[str, ...] = ("en", "hi")

SUPPORTED_PAHADI_DIALECTS: tuple[str, ...] = (
    "shimla_pahari",
    "mandeali",
    "kangri",
    "kullui",
    "sirmauri",
)

SUPPORTED_EXPLANATION_DIFFICULTIES: tuple[str, ...] = (
    "beginner",
    "intermediate",
    "advanced",
)

SUPPORTED_MESSAGE_ROLES: tuple[str, ...] = ("user", "assistant", "system")

SUPPORTED_DOCUMENT_STATUSES: tuple[str, ...] = (
    "uploaded",
    "processing",
    "ready",
    "failed",
)
