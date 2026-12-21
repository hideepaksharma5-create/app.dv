"""Authentication service helpers."""

from app.core.security import AuthenticatedUser
from app.schemas.auth import AuthUserResponse


def to_auth_user_response(user: AuthenticatedUser) -> AuthUserResponse:
    """Map verified identity into public auth response schema."""
    return AuthUserResponse(
        uid=user.uid,
        email=user.email,
        name=user.name,
        auth_provider=user.auth_provider,
        verified=True,
    )
