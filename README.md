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
│   │   ├── core/                 # AppConfig, ApiClient, AppStrings, AppColors, AppTheme
│   │   ├── shared/widgets/       # Shared UI components
│   │   └── features/             # home, modules, navigation, settings, tutor
│   └── test/                     # Feature & network unit/widget tests
├── backend/                      # Python + FastAPI + PostgreSQL/pgvector API
│   ├── app/                      # api/, core/, db/, schemas/, services/
│   ├── alembic/                  # Database migrations (0001 + 0002)
│   ├── tests/                    # pytest health & contract tests
│   ├── Dockerfile                # Non-root container image
│   └── docker-compose.yml        # PostgreSQL 16 + pgvector service
├── scripts/                      # Windows PowerShell setup automation
├── docs/                         # Architecture, API client, Android/Git, and Status docs
├── .github/workflows/ci.yml      # Automated Flutter + Python CI checks
├── .editorconfig
├── .gitignore
├── LICENSE
└── README.md
```

---

## Automated Windows 11 Setup Scripts

- **Android SDK (`cmdline-tools`, `platform-tools`, `platforms/android-36`, `build-tools`):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\setup_android_sdk.ps1 -AcceptLicenses
  ```
- **Local DB, Migrations, Readiness Check & Lockfile:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\complete_setup.ps1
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

> `AppConfig.apiBaseUrl` defaults to `http://10.0.2.2:8000` on Android and `http://127.0.0.1:8000` on Web/desktop. Override with `--dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000` when testing on a physical device.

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
