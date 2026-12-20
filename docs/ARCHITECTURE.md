# Student's Own AI – System Architecture

## Overview

**Student's Own AI** is a cross-platform education platform targeting **Android** and **Web** from a unified Flutter frontend connected over HTTPS to a Python FastAPI backend backed by PostgreSQL + `pgvector`.

```text
Flutter (Android & Web)
        │
        │ HTTPS REST API (/api/v1) + Bearer Auth Token
        ▼
Python FastAPI Backend
        ├── API Layer (app/api/)
        ├── Schemas Layer (app/schemas/ - Pydantic v2)
        ├── Service Layer (app/services/ - business logic & AI orchestration)
        └── Data Layer (app/db/ - lazy async SQLAlchemy + Alembic)
        │
        ▼
PostgreSQL + pgvector
```

---

## Frontend Architecture (`frontend/lib/`)

Feature-first architecture with strict separation between pure domain, data, and UI/presentation:

- `app/` — Root `StudentsOwnAiApp` (`app.dart`) and adaptive navigation `AppShell` (`app_shell.dart`, `PopScope` Android back-button handling, `NavigationBar` < 720px / `NavigationRail` >= 720px).
- `core/` — Cross-feature `AppConfig`, `ApiClient`, `apiClientProvider`, `AppStrings` localization (`en`, `hi`), `AppColors`, and Material 3 `AppTheme`.
- `shared/widgets/` — Reusable UI components (`EmptyStateCard`).
- `features/`
  - `home/` — Responsive dashboard (`HomeDashboardScreen`, `BrandHeader`, `AskAiBar`, `ProgressSummaryCard`).
  - `modules/` — Pure `domain/learning_module.dart` (no Flutter/Material imports), `data/module_catalog.dart`, `presentation/module_visuals.dart`, and `presentation/module_workspace_screen.dart`.
  - `navigation/` — Pure `domain/dashboard_tab.dart` and `presentation/navigation_provider.dart`.
  - `settings/` — Pure `domain/app_settings.dart` (`AppLanguage`, `PahadiDialect`, `AppThemePreference`) and `presentation/` state + screen.
  - `tutor/` — Ephemeral `tutorDraftProvider` separated from persistent preferences.

---

## Backend Architecture (`backend/app/`)

- **Thin API Routers (`app/api/`)**: Request validation and explicit Pydantic v2 `response_model` declarations; `/api/v1` routers are registered centrally in `app/api/router.py`.
- **Service Layer (`app/services/`)**: Business logic, database readiness checks, and external SDK integration.
- **Core (`app/core/`)**: Settings (`config.py`), Firebase bearer verification (`security.py`), and wire-code constants (`constants.py`).
- **Database (`app/db/`)**: Lazy async engine creation via `get_engine()` and `CheckConstraint`s enforcing exact parity with frontend language/dialect wire codes.
- **Containerization**: Non-root `appuser` in `backend/Dockerfile`, excluding `.env`, `.venv`, tests, and uploads via `.dockerignore`.
