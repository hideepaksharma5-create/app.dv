"""Central API v1 router registry."""

from fastapi import APIRouter

from app.api.auth import router as auth_router
from app.api.student import router as student_router
from app.api.tutor import router as tutor_router

api_v1_router = APIRouter()
api_v1_router.include_router(auth_router)
api_v1_router.include_router(student_router)
api_v1_router.include_router(tutor_router)
