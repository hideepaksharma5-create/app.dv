"""Authentication schemas."""

from pydantic import BaseModel, Field


class AuthUserResponse(BaseModel):
    uid: str
    email: str | None = None
    name: str | None = None
    auth_provider: str = "firebase"
    verified: bool = True


class DevLoginRequest(BaseModel):
    email: str = Field(min_length=3, max_length=255)
    display_name: str | None = Field(default=None, max_length=120)


class DevTokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    uid: str
    email: str | None = None
    name: str | None = None
    auth_provider: str = "dev"
