"""Authentication and bearer token verification helpers."""

import logging
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import Settings, get_settings

logger = logging.getLogger(__name__)
_bearer_scheme = HTTPBearer(auto_error=False)


@dataclass(frozen=True)
class AuthenticatedUser:
    """Verified identity extracted from a Firebase ID token."""

    uid: str
    email: str | None = None
    name: str | None = None


def _ensure_firebase_initialized(settings: Settings) -> None:
    """Initialize Firebase Admin SDK once, raising 503 on server misconfiguration."""
    import firebase_admin
    from firebase_admin import credentials

    if firebase_admin._apps:
        return

    cred_path = settings.google_application_credentials.strip()
    try:
        cred = None
        if cred_path and cred_path != "CHANGE_ME":
            if not Path(cred_path).is_file():
                raise FileNotFoundError(
                    "Configured GOOGLE_APPLICATION_CREDENTIALS file does not exist."
                )
            cred = credentials.Certificate(cred_path)
        elif settings.app_env == "development":
            raise RuntimeError(
                "GOOGLE_APPLICATION_CREDENTIALS is not set to a service account file."
            )

        firebase_admin.initialize_app(
            credential=cred,
            options={"projectId": settings.firebase_project_id},
        )
    except Exception as exc:
        logger.exception("Firebase Admin SDK initialization failed")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication provider is misconfigured on the server.",
        ) from exc


def verify_firebase_token(token: str, settings: Settings) -> AuthenticatedUser:
    """Verify a Firebase ID token or raise a clean HTTP error."""
    if not settings.is_firebase_configured:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication provider is not configured on the server.",
        )

    _ensure_firebase_initialized(settings)

    try:
        from firebase_admin import auth

        decoded = auth.verify_id_token(token)
        return AuthenticatedUser(
            uid=str(decoded["uid"]),
            email=decoded.get("email"),
            name=decoded.get("name"),
        )
    except HTTPException:
        raise
    except Exception as exc:
        logger.warning("Firebase ID token verification failed: %s", type(exc).__name__)
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token.",
        ) from exc


def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer_scheme)],
    settings: Annotated[Settings, Depends(get_settings)],
) -> AuthenticatedUser:
    """FastAPI dependency enforcing authenticated access on protected endpoints."""
    if not settings.is_firebase_configured:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication provider is not configured on the server.",
        )

    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing bearer authentication token.",
        )

    return verify_firebase_token(credentials.credentials, settings)
