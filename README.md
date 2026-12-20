# Student's Own AI

An AI-powered education platform for **Android** and **Web** supporting **Hindi**, **English**, and carefully separated **Pahadi dialects** (`shimla_pahari`, `mandeali`, `kangri`, `kullui`, and `sirmauri`).

> See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for current verification status and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for system design.

---

## Project Structure

```text
c:\app.dv\
├── frontend/                     # Flutter (Android + Web) feature-first app
│   ├── lib/
│   │   ├── app/                  # StudentsOwnAiApp + AppShell (PopScope + responsive nav)
│   │   ├── core/                 # AppStrings, AppColors, AppTheme
│   │   ├── shared/widgets/       # Shared UI components
│   │   └── features/             # home, modules, navigation, settings, tutor
│   └── test/features/            # Feature-organized Flutter widget tests
├── backend/                      # Python + FastAPI + PostgreSQL/pgvector API
│   ├── app/                      # api/, core/, db/, schemas/, services/
│   ├── alembic/                  # Database migrations (0001_initial_schema.py)
│   ├── tests/                    # pytest health & contract tests
│   ├── Dockerfile                # Non-root container image
│   └── docker-compose.yml        # PostgreSQL 16 + pgvector service
├── docs/                         # Architecture, API client, Android/Git, and Status docs
├── .github/workflows/ci.yml      # Automated Flutter + Python CI checks
├── .editorconfig
├── .gitignore
├── LICENSE
└── README.md
```

---

## Quick Verification Commands (Windows 11 PowerShell)

### Frontend (`c:\app.dv\frontend`)
```powershell
flutter pub get
dart format lib test
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
```

### Backend (`c:\app.dv\backend`)
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt -r requirements-dev.txt
Copy-Item .env.example .env
python -m compileall app tests alembic
ruff check app tests alembic
pytest
```

### Database & Local API (`c:\app.dv\backend`, requires Docker Desktop running)
```powershell
docker compose up -d db
alembic upgrade head
uvicorn app.main:app --host 127.0.0.1 --port 8000
```
