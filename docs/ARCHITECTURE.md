# Student's Own AI – System Architecture

## Overview

**Student's Own AI** is a cross-platform education platform targeting **Android** and **Web** from a unified Flutter frontend connected over HTTPS to a Python FastAPI backend backed by PostgreSQL + `pgvector`.

```text
Flutter (Android & Web)
        │
        │ HTTPS REST / SSE (/api/v1) + Bearer Auth Token + X-Request-ID
        ▼
Python FastAPI Backend
        ├── Observability & Limits (RequestContextMiddleware, SlidingWindowRateLimiter)
        ├── API Layer (app/api/: health, auth, student, tutor)
        ├── Schemas Layer (app/schemas/ - Pydantic v2)
        ├── Service Layer (app/services/: AIProvider, GeminiAIProvider, TutorService)
        └── Data Layer (app/db/ - lazy async SQLAlchemy + Alembic 0001..0003)
        │
        ▼
PostgreSQL + pgvector
```

---

## Frontend Architecture (`frontend/lib/`)

Feature-first architecture with strict separation between pure domain, data, and UI/presentation:

- `app/` — Root `StudentsOwnAiApp` (`app.dart`) and adaptive navigation `AppShell` (`app_shell.dart`, `PopScope` Android back-button handling, `NavigationBar` < 720px / `NavigationRail` >= 720px).
- `core/` — Cross-feature `AppConfig`, `ApiClient`, `apiClientProvider`, `AppStrings` (`en`, `hi`), `AppColors`, and Material 3 `AppTheme`.
- `shared/widgets/` — Reusable UI components (`EmptyStateCard`).
- `features/`
  - `auth/` — Pure `domain/auth_session.dart`, `data/auth_repository.dart`, `presentation/auth_provider.dart`, and `AuthGateCard`.
  - `home/` — Focused active dashboard (`HomeDashboardScreen`, `BrandHeader`, `AskAiBar`) centered on AI Study Tutor + recent conversations + prioritized roadmap.
  - `navigation/` — Pure `domain/dashboard_tab.dart` and `presentation/navigation_provider.dart`.
  - `settings/` — Pure `domain/app_settings.dart` (`AppLanguage`, `PahadiDialect`, `AppThemePreference`) and `presentation/` state + screen.
  - `tutor/` — Pure `domain/tutor_models.dart`, `data/tutor_repository.dart`, `presentation/tutor_provider.dart`, `tutor_draft_provider.dart`, and streaming `TutorScreen`.

---

## Backend Architecture (`backend/app/`)

- **Observability & Guards (`app/core/`)**: `RequestContextMiddleware` (`X-Request-ID`, structured JSON logging, `413` body size limit), `SlidingWindowRateLimiter` (`429`), `MetricsRegistry` (`/health/metrics`), and `Settings` startup invariants.
- **Thin API Routers (`app/api/`)**: Explicit Pydantic v2 `response_model` definitions registered centrally in `app/api/router.py`.
- **Provider-Independent AI (`app/services/ai_provider.py`, `gemini_provider.py`)**: `AIProvider` protocol decouples Tutor logic from `google-genai`, enforcing timeouts, cancellation handling, and `CHANGE_ME` blocking (`503`).
- **Database (`app/db/`)**: Lazy async engine (`get_engine()`), 16 tables including `ai_usage_logs`, `Vector(768)` (`output_dimensionality=768`) + HNSW cosine index, and `CheckConstraint` parity.
