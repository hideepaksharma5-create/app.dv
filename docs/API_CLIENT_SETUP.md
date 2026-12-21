# API & Client Integration Setup

## Backend Endpoints

| Method | Path | Auth Required | Response / Stream | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/health` | No | `HealthResponse` | Liveness check (`200 OK`) |
| `GET` | `/health/ready` | No | `ReadinessResponse` | Distinguishes DB + `pgvector` readiness (`200`/`503`) from Firebase & AI readiness |
| `GET` | `/health/metrics` | No | `MetricsResponse` | Non-sensitive HTTP & AI token/latency counters |
| `POST` | `/api/v1/auth/dev-token` | No (Dev only) | `DevTokenResponse` | Signed local token strictly when `ALLOW_DEV_AUTH=true` in `development` (`403` otherwise) |
| `GET` | `/api/v1/auth/me` | Bearer | `AuthUserResponse` | Verify Firebase or dev token and return identity |
| `POST` | `/api/v1/auth/verify` | Bearer | `AuthUserResponse` | Verify client Firebase or dev token |
| `GET` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Fetch student profile (strictly read-only) |
| `PUT` | `/api/v1/student/profile` | Bearer | `StudentProfileResponse` | Update student profile |
| `GET` | `/api/v1/tutor/conversations` | Bearer | `list[TutorConversationSchema]` | List student's own conversations |
| `GET` | `/api/v1/tutor/conversations/{id}/messages` | Bearer | `TutorConversationDetailResponse` | Fetch owned conversation history (`404` if not owned) |
| `DELETE` | `/api/v1/tutor/conversations/{id}` | Bearer | `TutorDeleteResponse` | Delete owned conversation |
| `POST` | `/api/v1/tutor/chat` | Bearer | `TutorChatResponse` | Send question, persist turn + usage log, return reply |
| `POST` | `/api/v1/tutor/chat/stream` | Bearer | `text/event-stream` (SSE) | Stream incremental `meta`, `delta`, `done`, or `error` events |

---

## Flutter Client Configuration (`AppConfig` & `ApiClient`)

- [frontend/lib/core/config/app_config.dart](../frontend/lib/core/config/app_config.dart) exposes `AppConfig.apiBaseUrl`:
  - Uses `--dart-define=API_BASE_URL=...` (trailing slash trimmed) when provided.
  - Otherwise defaults to `http://10.0.2.2:8000` on Android and `http://127.0.0.1:8000` on Web/desktop.
- [frontend/lib/core/network/api_client.dart](../frontend/lib/core/network/api_client.dart) wraps `http.Client` for JSON and SSE streaming with timeouts, bearer auth headers, and `ApiException` (`isNetworkError`, `isRateLimited`, `isUnauthorized`).
- [frontend/lib/core/network/api_client_provider.dart](../frontend/lib/core/network/api_client_provider.dart) provides `apiClientProvider` with automatic `dispose()`.
- Debug builds permit cleartext HTTP to `10.0.2.2`, `127.0.0.1`, and `localhost` via [frontend/android/app/src/debug/res/xml/network_security_config.xml](../frontend/android/app/src/debug/res/xml/network_security_config.xml); release builds remain HTTPS-only.

---

## Wire-Code Parity Contract

All clients, schemas, and database constraints must use these exact wire codes:

- **Languages (`SUPPORTED_LANGUAGES`)**: `"en"`, `"hi"`
- **Pahadi Dialects (`SUPPORTED_PAHADI_DIALECTS`)**: `"shimla_pahari"`, `"mandeali"`, `"kangri"`, `"kullui"`, `"sirmauri"`
- **Explanation Difficulty (`SUPPORTED_EXPLANATION_DIFFICULTIES`)**: `"beginner"`, `"intermediate"`, `"advanced"`
