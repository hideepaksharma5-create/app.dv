"""End-to-end integration tests for Auth, Tutor chat, SSE streaming, isolation, and rate limits."""

import json
from collections.abc import AsyncIterator

import httpx
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import delete, text
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import Settings, get_settings
from app.core.rate_limit import ai_rate_limiter
from app.db.models import User
from app.db.session import dispose_engine, get_engine, get_session_factory
from app.main import app
from app.services.ai_provider import (
    AICitation,
    AIGenerationRequest,
    AIGenerationResponse,
    AIStreamChunk,
)
from app.services.tutor_service import get_ai_provider


class FakeAIProvider:
    provider_name = "fake"
    model_name = "fake-tutor-v1"

    async def generate_reply(
        self, request: AIGenerationRequest
    ) -> AIGenerationResponse:
        return AIGenerationResponse(
            text=f"[{request.language}/{request.difficulty}] Explanation for: {request.prompt}",
            provider=self.provider_name,
            model_name=self.model_name,
            prompt_tokens=15,
            completion_tokens=25,
            citations=(
                AICitation(
                    source_title="Study Reference",
                    page_number=None,
                    excerpt="General tutor explanation without textbook PDF.",
                ),
            ),
        )

    async def stream_reply(
        self, request: AIGenerationRequest
    ) -> AsyncIterator[AIStreamChunk]:
        yield AIStreamChunk(text="Step 1: ", is_final=False)
        yield AIStreamChunk(text=f"Answer for {request.prompt}.", is_final=False)
        yield AIStreamChunk(
            text="",
            is_final=True,
            provider=self.provider_name,
            model_name=self.model_name,
            prompt_tokens=10,
            completion_tokens=12,
            citations=(),
        )


async def _is_postgres_available() -> bool:
    try:
        engine = get_engine()
        async with engine.connect() as conn:
            await conn.execute(text("SELECT 1"))
        return True
    except (SQLAlchemyError, OSError):
        return False


def test_dev_token_and_rate_limit_without_db() -> None:
    ai_rate_limiter.reset()
    client = TestClient(app)

    dev_res = client.post(
        "/api/v1/auth/dev-token",
        json={"email": "student@example.com", "display_name": "Asha"},
    )
    assert dev_res.status_code == 200
    token = dev_res.json()["access_token"]

    me_res = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert me_res.status_code == 200
    assert me_res.json()["email"] == "student@example.com"
    assert me_res.json()["auth_provider"] == "dev"


def test_dev_token_rejected_when_disabled() -> None:
    app.dependency_overrides[get_settings] = lambda: Settings(
        app_env="development",
        allow_dev_auth=False,
    )
    try:
        client = TestClient(app)
        res = client.post(
            "/api/v1/auth/dev-token",
            json={"email": "student@example.com"},
        )
        assert res.status_code == 403
    finally:
        app.dependency_overrides.clear()


@pytest.mark.asyncio
async def test_database_backed_tutor_flow_isolation_and_streaming() -> None:
    await dispose_engine()
    if not await _is_postgres_available():
        await dispose_engine()
        pytest.skip("PostgreSQL is not running locally.")

    ai_rate_limiter.reset()
    app.dependency_overrides[get_ai_provider] = lambda: FakeAIProvider()

    created_uids: list[str] = []
    transport = httpx.ASGITransport(app=app)

    try:
        async with httpx.AsyncClient(
            transport=transport, base_url="http://testserver"
        ) as client:
            # 1. Authenticate two distinct students
            res_a = await client.post(
                "/api/v1/auth/dev-token",
                json={
                    "email": "pytest.student.a@example.com",
                    "display_name": "Student A",
                },
            )
            res_b = await client.post(
                "/api/v1/auth/dev-token",
                json={
                    "email": "pytest.student.b@example.com",
                    "display_name": "Student B",
                },
            )
            assert res_a.status_code == 200
            assert res_b.status_code == 200
            token_a = res_a.json()["access_token"]
            token_b = res_b.json()["access_token"]
            created_uids.extend([res_a.json()["uid"], res_b.json()["uid"]])

            headers_a = {"Authorization": f"Bearer {token_a}"}
            headers_b = {"Authorization": f"Bearer {token_b}"}

            # 2. Student A creates a conversation via /tutor/chat
            chat_res = await client.post(
                "/api/v1/tutor/chat",
                headers=headers_a,
                json={
                    "message": "What is CPU scheduling?",
                    "subject": "Operating Systems",
                    "language": "en",
                    "difficulty": "beginner",
                },
            )
            assert chat_res.status_code == 200
            chat_data = chat_res.json()
            conv_id = chat_data["conversation_id"]
            assert (
                "Explanation for: What is CPU scheduling?"
                in chat_data["assistant_message"]["content"]
            )
            assert len(chat_data["assistant_message"]["citations"]) == 1
            assert chat_data["usage"]["prompt_tokens"] == 15

            # 3. Student A streams a follow-up via /tutor/chat/stream
            async with client.stream(
                "POST",
                "/api/v1/tutor/chat/stream",
                headers=headers_a,
                json={
                    "message": "Give a simple example",
                    "conversation_id": conv_id,
                    "language": "en",
                    "difficulty": "beginner",
                },
            ) as stream_res:
                assert stream_res.status_code == 200
                events = []
                async for line in stream_res.aiter_lines():
                    if line.startswith("data: "):
                        events.append(json.loads(line[6:]))

            event_types = [e["type"] for e in events]
            assert "meta" in event_types
            assert "delta" in event_types
            assert event_types[-1] == "done"

            # 4. Student A sees 4 persisted messages in conversation history
            hist_res = await client.get(
                f"/api/v1/tutor/conversations/{conv_id}/messages",
                headers=headers_a,
            )
            assert hist_res.status_code == 200
            assert len(hist_res.json()["messages"]) == 4

            # 5. Student B cannot read or delete Student A's conversation (404 isolation)
            iso_get = await client.get(
                f"/api/v1/tutor/conversations/{conv_id}/messages",
                headers=headers_b,
            )
            iso_del = await client.delete(
                f"/api/v1/tutor/conversations/{conv_id}",
                headers=headers_b,
            )
            assert iso_get.status_code == 404
            assert iso_del.status_code == 404

            # 6. Student profile PUT + GET persistence
            put_prof = await client.put(
                "/api/v1/student/profile",
                headers=headers_a,
                json={
                    "preferred_language": "hi",
                    "pahadi_dialect": "mandeali",
                    "explanation_difficulty": "beginner",
                    "course_or_class": "BCA",
                },
            )
            assert put_prof.status_code == 200
            assert put_prof.json()["pahadi_dialect"] == "mandeali"

            get_prof = await client.get("/api/v1/student/profile", headers=headers_a)
            assert get_prof.status_code == 200
            assert get_prof.json()["course_or_class"] == "BCA"

            # 7. Rate limit enforces 429
            app.dependency_overrides[get_settings] = lambda: Settings(
                ai_rate_limit_requests=2,
                ai_rate_limit_window_seconds=60,
            )
            ai_rate_limiter.reset()
            assert (
                await client.post(
                    "/api/v1/tutor/chat", headers=headers_a, json={"message": "Q1"}
                )
            ).status_code == 200
            assert (
                await client.post(
                    "/api/v1/tutor/chat", headers=headers_a, json={"message": "Q2"}
                )
            ).status_code == 200
            rate_limited = await client.post(
                "/api/v1/tutor/chat", headers=headers_a, json={"message": "Q3"}
            )
            assert rate_limited.status_code == 429
    finally:
        app.dependency_overrides.clear()
        ai_rate_limiter.reset()
        if created_uids:
            factory = get_session_factory()
            async with factory() as session:
                await session.execute(
                    delete(User).where(User.firebase_uid.in_(created_uids))
                )
                await session.commit()
        await dispose_engine()
