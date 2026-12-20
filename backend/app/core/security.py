"""Authentication and bearer token verification helpers."""

from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import Settings, get_settings

_bearer_scheme = HTTPBearer(auto_error=False)


@dataclass(frozen=True)
class AuthenticatedUser:
    """Verified identity extracted from a Firebase ID token."""

    uid: str
    email: str | None = None
    name: str | None = None


def verify_firebase_token(token: str, settings: Settings) -> AuthenticatedUser:
    """Verify a Firebase ID token or raise a clean HTTP error."""
    if not settings.is_firebase_configured:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication provider is not configured on the server.",
        )

    try:
        import firebase_admin
        from firebase_admin import auth, credentials

        if not firebase_admin._apps:
            cred = (
                credentials.Certificate(settings.google_application_credentials)
                if settings.google_application_credentials
                and settings.google_application_credentials != "CHANGE_ME"
                else None
            )
            options = {"projectId": settings.firebase_project_id}
            firebase_admin.initialize_app(credential=cred, options=options)

        decoded = auth.verify_id_token(token)
        return AuthenticatedUser(
            uid=str(decoded["uid"]),
            email=decoded.get("email"),
            name=decoded.get("name"),
        )
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token.",
        ) from exc


def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer_scheme)],
    settings: Annotated[Settings, Depends(get_settings)],
) -> AuthenticatedUser:
    """FastAPI dependency enforcing authenticated access on protected endpoints."""
    if credentials is None or not credentials.credentials:
        if not settings.is_firebase_configured:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Authentication provider is not configured on the server.",
            )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing bearer authentication token.",
        )

    return verify_firebase_token(credentials.credentials, settings)
