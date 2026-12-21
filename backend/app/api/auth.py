"""Authentication verification and gated development login endpoints."""

from typing import Annotated

from fastapi import APIRouter, Depends

from app.core.config import Settings, get_settings
from app.core.security import AuthenticatedUser, get_current_user, issue_dev_token
from app.schemas.auth import AuthUserResponse, DevLoginRequest, DevTokenResponse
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
    """Verify a client Firebase or development bearer token."""
    return to_auth_user_response(current_user)


@router.post("/dev-token", response_model=DevTokenResponse)
async def create_development_token(
    payload: DevLoginRequest,
    settings: Annotated[Settings, Depends(get_settings)],
) -> DevTokenResponse:
    """Issue a signed local token strictly when ALLOW_DEV_AUTH is enabled in development."""
    token, user = issue_dev_token(
        email=payload.email,
        display_name=payload.display_name,
        settings=settings,
    )
    return DevTokenResponse(
        access_token=token,
        uid=user.uid,
        email=user.email,
        name=user.name,
        auth_provider=user.auth_provider,
    )
