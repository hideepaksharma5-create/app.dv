"""Protected student profile endpoints."""

from typing import Annotated

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import AuthenticatedUser, get_current_user
from app.db.session import get_db
from app.schemas.student import (
    StudentProfileResponse,
    StudentProfileUpdateRequest,
)
from app.services.student_service import (
    get_student_profile,
    upsert_student_profile,
)

router = APIRouter(prefix="/student", tags=["student"])


@router.get("/profile", response_model=StudentProfileResponse)
async def read_student_profile(
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> StudentProfileResponse:
    """Return the authenticated student's learning profile."""
    return await get_student_profile(db, current_user)


@router.put("/profile", response_model=StudentProfileResponse)
async def update_student_profile(
    payload: StudentProfileUpdateRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> StudentProfileResponse:
    """Update the authenticated student's learning profile."""
    return await upsert_student_profile(db, current_user, payload)
