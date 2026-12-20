"""Student profile persistence service."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import AuthenticatedUser
from app.db.models import StudentProfile, User
from app.schemas.student import (
    StudentProfileResponse,
    StudentProfileUpdateRequest,
)


async def _get_or_create_user(
    db: AsyncSession, auth_user: AuthenticatedUser
) -> User:
    result = await db.execute(
        select(User).where(User.firebase_uid == auth_user.uid)
    )
    user = result.scalar_one_or_none()
    if user is None:
        user = User(
            firebase_uid=auth_user.uid,
            email=auth_user.email,
            display_name=auth_user.name,
        )
        db.add(user)
        await db.flush()
    return user


async def get_student_profile(
    db: AsyncSession, auth_user: AuthenticatedUser
) -> StudentProfileResponse:
    """Fetch or return default profile for the authenticated student."""
    user = await _get_or_create_user(db, auth_user)
    result = await db.execute(
        select(StudentProfile).where(StudentProfile.user_id == user.id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        return StudentProfileResponse(uid=auth_user.uid)

    return StudentProfileResponse(
        uid=auth_user.uid,
        education_level=profile.education_level,
        course_or_class=profile.course_or_class,
        preferred_language=profile.preferred_language,  # type: ignore[arg-type]
        pahadi_dialect=profile.pahadi_dialect,  # type: ignore[arg-type]
        explanation_difficulty=profile.explanation_difficulty,  # type: ignore[arg-type]
        learning_goals=profile.learning_goals,
    )


async def upsert_student_profile(
    db: AsyncSession,
    auth_user: AuthenticatedUser,
    payload: StudentProfileUpdateRequest,
) -> StudentProfileResponse:
    """Create or update the authenticated student's profile."""
    user = await _get_or_create_user(db, auth_user)
    result = await db.execute(
        select(StudentProfile).where(StudentProfile.user_id == user.id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        profile = StudentProfile(user_id=user.id)
        db.add(profile)

    profile.education_level = payload.education_level
    profile.course_or_class = payload.course_or_class
    profile.preferred_language = payload.preferred_language
    profile.pahadi_dialect = payload.pahadi_dialect
    profile.explanation_difficulty = payload.explanation_difficulty
    profile.learning_goals = payload.learning_goals
    await db.commit()
    await db.refresh(profile)

    return StudentProfileResponse(
        uid=auth_user.uid,
        education_level=profile.education_level,
        course_or_class=profile.course_or_class,
        preferred_language=profile.preferred_language,  # type: ignore[arg-type]
        pahadi_dialect=profile.pahadi_dialect,  # type: ignore[arg-type]
        explanation_difficulty=profile.explanation_difficulty,  # type: ignore[arg-type]
        learning_goals=profile.learning_goals,
    )
