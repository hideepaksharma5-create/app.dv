"""Authentication and bearer token verification helpers (Firebase + gated dev auth)."""

import base64
import hashlib
import hmac
import json
import logging
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import Settings, get_settings

logger = logging.getLogger(__name__)
_bearer_scheme = HTTPBearer(auto_error=False)
_DEV_TOKEN_PREFIX = "dev."
_DEV_TOKEN_TTL_SECONDS = 86400 * 7


@dataclass(frozen=True)
class AuthenticatedUser:
    """Verified identity extracted from a Firebase ID token or dev session token."""

    uid: str
    email: str | None = None
    name: str | None = None
    auth_provider: str = "firebase"


def _b64url_encode(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode("ascii")


def _b64url_decode(encoded: str) -> bytes:
    padding = "=" * (-len(encoded) % 4)
    return base64.urlsafe_b64decode(encoded + padding)


def issue_dev_token(
    *,
    email: str,
    display_name: str | None,
    settings: Settings,
) -> tuple[str, AuthenticatedUser]:
    """Issue an HMAC-signed development bearer token (strictly development only)."""
    if not settings.is_dev_auth_enabled:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Development authentication is disabled.",
        )

    normalized_email = email.strip().lower()
    uid_digest = hashlib.sha256(normalized_email.encode("utf-8")).hexdigest()[:20]
    uid = f"dev_{uid_digest}"
    payload = {
        "uid": uid,
        "email": normalized_email,
        "name": (display_name or normalized_email.split("@")[0]).strip(),
        "exp": int(time.time()) + _DEV_TOKEN_TTL_SECONDS,
    }
    payload_b64 = _b64url_encode(
        json.dumps(payload, separators=(",", ":"), sort_keys=True).encode("utf-8")
    )
    sig = hmac.new(
        settings.dev_auth_secret.encode("utf-8"),
        payload_b64.encode("ascii"),
        hashlib.sha256,
    ).digest()
    token = f"{_DEV_TOKEN_PREFIX}{payload_b64}.{_b64url_encode(sig)}"
    return token, AuthenticatedUser(
        uid=uid,
        email=normalized_email,
        name=payload["name"],
        auth_provider="dev",
    )


def _verify_dev_token(token: str, settings: Settings) -> AuthenticatedUser:
    if not settings.is_dev_auth_enabled:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Development authentication tokens are not accepted.",
        )

    body = token[len(_DEV_TOKEN_PREFIX) :]
    parts = body.split(".")
    if len(parts) != 2:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid development authentication token.",
        )

    payload_b64, sig_b64 = parts
    expected_sig = hmac.new(
        settings.dev_auth_secret.encode("utf-8"),
        payload_b64.encode("ascii"),
        hashlib.sha256,
    ).digest()
    try:
        actual_sig = _b64url_decode(sig_b64)
        if not hmac.compare_digest(actual_sig, expected_sig):
            raise ValueError("Signature mismatch")
        payload = json.loads(_b64url_decode(payload_b64).decode("utf-8"))
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid development authentication token.",
        ) from exc

    if int(payload.get("exp", 0)) < int(time.time()):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Development authentication token has expired.",
        )

    return AuthenticatedUser(
        uid=str(payload["uid"]),
        email=payload.get("email"),
        name=payload.get("name"),
        auth_provider="dev",
    )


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


def verify_bearer_token(token: str, settings: Settings) -> AuthenticatedUser:
    """Verify a dev token (in dev mode) or Firebase ID token."""
    if token.startswith(_DEV_TOKEN_PREFIX):
        return _verify_dev_token(token, settings)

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
            auth_provider="firebase",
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
    if credentials is None or not credentials.credentials:
        if not settings.is_firebase_configured and not settings.is_dev_auth_enabled:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Authentication provider is not configured on the server.",
            )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing bearer authentication token.",
        )

    return verify_bearer_token(credentials.credentials, settings)
