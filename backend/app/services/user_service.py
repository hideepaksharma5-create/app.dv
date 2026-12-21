"""Shared user lookup and concurrency-safe creation helpers."""

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import AuthenticatedUser
from app.db.models import User


async def get_user_by_uid(
    db: AsyncSession, firebase_uid: str
) -> User | None:
    """Fetch an existing user by external UID without mutating the database."""
    result = await db.execute(
        select(User).where(User.firebase_uid == firebase_uid)
    )
    return result.scalar_one_or_none()


async def get_or_create_user(
    db: AsyncSession, auth_user: AuthenticatedUser
) -> User:
    """Fetch or insert the authenticated user safely across concurrent requests."""
    existing = await get_user_by_uid(db, auth_user.uid)
    if existing is not None:
        return existing

    user = User(
        firebase_uid=auth_user.uid,
        email=auth_user.email,
        display_name=auth_user.name,
    )
    try:
        async with db.begin_nested():
            db.add(user)
            await db.flush()
        return user
    except IntegrityError:
        result = await db.execute(
            select(User).where(User.firebase_uid == auth_user.uid)
        )
        return result.scalar_one()
