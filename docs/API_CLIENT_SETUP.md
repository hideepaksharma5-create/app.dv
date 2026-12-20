# API & Client Integration Setup

## Backend Endpoints (Current Foundation)

| Method | Path | Auth Required | Response Schema | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/health` | No | `HealthResponse` | Liveness check (`200 OK`) |
| `GET` | `/health/ready` | No | `ReadinessResponse` | PostgreSQL + `pgvector` readiness (`200` or `503`) |
| `GET` | `/api/v1/auth/me` | Bearer | `AuthUserResponse` | Verify token and return user identity (`401` / `503` if unconfigured) |
| `POST` | `/api/v1/auth/verify` | Bearer | `AuthUserResponse` | Verify client Firebase ID token |
| `GET` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Fetch authenticated student's profile (read-only) |
| `PUT` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Update authenticated student's profile |

---

## Flutter Client Configuration (`AppConfig` & `ApiClient`)

- [frontend/lib/core/config/app_config.dart](../frontend/lib/core/config/app_config.dart) exposes `AppConfig.apiBaseUrl`:
  - Uses `--dart-define=API_BASE_URL=...` (trailing slash trimmed) when provided.
  - Otherwise defaults to `http://10.0.2.2:8000` on Android and `http://127.0.0.1:8000` on Web/desktop.
- [frontend/lib/core/network/api_client.dart](../frontend/lib/core/network/api_client.dart) wraps `http.Client` with a `10s` timeout and `ApiException` error reporting.
- [frontend/lib/core/network/api_client_provider.dart](../frontend/lib/core/network/api_client_provider.dart) provides a Riverpod `apiClientProvider` with automatic `dispose()`.
- Debug builds permit cleartext HTTP to `10.0.2.2`, `127.0.0.1`, and `localhost` via [frontend/android/app/src/debug/res/xml/network_security_config.xml](../frontend/android/app/src/debug/res/xml/network_security_config.xml), while release builds remain HTTPS-only.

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
3. Keep `google_application_credentials` pointing to a real service-account JSON file outside the repo (or ADC in production); invalid paths return `503` rather than masking server misconfiguration as `401`.
