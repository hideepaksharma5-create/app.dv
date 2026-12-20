"""Authentication verification endpoints."""

from typing import Annotated

from fastapi import APIRouter, Depends

from app.core.security import AuthenticatedUser, get_current_user
from app.schemas.auth import AuthUserResponse
from app.services.auth_service import to_auth_user_response

router = APIRouter(prefix="/auth", tags=["auth"])


@router.get("/me", response_model=AuthUserResponse)
async def read_authenticated_user(
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> AuthUserResponse:
    """Return verified identity for the active bearer token."""
    return to_auth_user_response(current_user)


@router.post("/verify", response_model=AuthUserResponse)
async def verify_token(
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> AuthUserResponse:
    """Verify a client Firebase bearer token."""
    return to_auth_user_response(current_user)
