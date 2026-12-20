"""Authentication schemas."""

from pydantic import BaseModel


class AuthUserResponse(BaseModel):
    uid: str
    email: str | None = None
    name: str | None = None
    verified: bool = True
