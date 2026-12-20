# API & Client Integration Setup

## Backend Endpoints (Current Foundation)

| Method | Path | Auth Required | Response Schema | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/health` | No | `HealthResponse` | Liveness check (`200 OK`) |
| `GET` | `/health/ready` | No | `ReadinessResponse` | PostgreSQL + `pgvector` readiness (`200` or `503`) |
| `GET` | `/api/v1/auth/me` | Bearer | `AuthUserResponse` | Verify token and return user identity (`401` / `503` if unconfigured) |
| `POST` | `/api/v1/auth/verify` | Bearer | `AuthUserResponse` | Verify client Firebase ID token |
| `GET` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Fetch authenticated student's profile |
| `PUT` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Update authenticated student's profile |

---

## Wire-Code Parity Contract

All clients, schemas, and database constraints must use these exact wire codes:

- **Languages (`SUPPORTED_LANGUAGES`)**: `"en"`, `"hi"`
- **Pahadi Dialects (`SUPPORTED_PAHADI_DIALECTS`)**: `"shimla_pahari"`, `"mandeali"`, `"kangri"`, `"kullui"`, `"sirmauri"`
- **Explanation Difficulty (`SUPPORTED_EXPLANATION_DIFFICULTIES`)**: `"beginner"`, `"intermediate"`, `"advanced"`

---

## Security Guidelines

1. Never store AI API keys, database URLs, or Firebase Admin private keys inside `frontend/`.
2. Keep real secrets strictly in `backend/.env` (never committed to Git).
3. Avoid raw `%` characters in `DATABASE_URL` passwords (or escape them as `%%` for Alembic).
