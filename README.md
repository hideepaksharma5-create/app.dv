# Student's Own AI

An AI-powered education platform for **Android** and **Web** supporting **English**, **Hindi**, and carefully separated **Pahadi dialects** (`shimla_pahari`, `mandeali`, `kangri`, `kullui`, and `sirmauri`).

Built with **Flutter (Material 3 + Riverpod)** on the frontend and **Python + FastAPI + PostgreSQL (`pgvector`) + Alembic** on the backend.

> **Documentation:**
> - [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) — Current capabilities, known gaps, and verified checks
> - [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — System, frontend, and backend architecture
> - [docs/API_CLIENT_SETUP.md](docs/API_CLIENT_SETUP.md) — Backend endpoints, `AppConfig`, `ApiClient`, and wire-code contracts
> - [docs/ANDROID_AND_GIT_SETUP.md](docs/ANDROID_AND_GIT_SETUP.md) — Android SDK & Git safety workflow

---

## Currently Implemented Capabilities

- **Responsive Android & Web App (`frontend/`):** Material 3 light/dark themes, English/Hindi UI switcher, Pahadi dialect preference selector, `PopScope` back handling, offline/retry banners, accessibility semantics, and focus management.
- **Dual-Mode Authentication:** Firebase ID token verification (`POST /api/v1/auth/verify`, `GET /api/v1/auth/me`) plus a gated development-only token endpoint (`POST /api/v1/auth/dev-token`, strictly disabled outside `APP_ENV=development`).
- **AI Study Tutor (End-to-End):** Database-backed conversations, SSE streaming responses (`POST /api/v1/tutor/chat/stream`), conversation history & deletion (`GET`/`DELETE /api/v1/tutor/conversations`), user isolation, structured citations support, and provider-independent `AIProvider` (`GeminiAIProvider` via `google-genai`).
- **Backend Hardening & Observability:** Startup config validation, `.env.example` drift test, `X-Request-ID` correlation, structured JSON logging, request body size limit (`413`), sliding-window AI rate limiting (`429`), AI token/latency logging (`ai_usage_logs`), `GET /health/ready` (separating DB readiness from provider readiness), and `GET /health/metrics`.

---

## Planned Roadmap (Not Yet Implemented)

1. **Notes & PDF Learning Studio** — Textbook PDF uploads, PyMuPDF + OCR extraction, `pgvector` chunk retrieval, page-cited Q&A, and smart revision notes.
2. **AI Question Generator** — MCQs, short/long answers, true/false, fill-in-the-blanks, and verified explanations.
3. **Progress Tracker & Exam Preparation** — Study goals, completed chapters, quiz scores, weak topics, past-paper pattern analysis, and revision timetables.
4. **Voice Teacher, Pahadi Translator & Photo Question Solver** — Speech input/output, separate Himachali dialect support (`shimla_pahari`, `mandeali`, `kangri`, `kullui`, `sirmauri`), and OCR question solving.

---

## Known Gaps (Current Build)

- Live Gemini answers require a real `GEMINI_API_KEY` in `backend\.env` (`CHANGE_ME` is blocked with `503`).
- Production Firebase login requires real `FIREBASE_PROJECT_ID` + service-account JSON (`GOOGLE_APPLICATION_CREDENTIALS`) and Flutter Firebase client configuration.
- Android debug build has not yet been executed interactively on a running Android Emulator / physical device.

---

## Project Structure

```text
c:\app.dv\
├── frontend/                     # Flutter (Android + Web) feature-first application
│   ├── lib/
│   │   ├── app/                  # StudentsOwnAiApp + AppShell (PopScope + responsive nav)
│   │   ├── core/                 # AppConfig, ApiClient, apiClientProvider, AppStrings, theme
│   │   ├── shared/widgets/       # Reusable UI components (EmptyStateCard)
│   │   └── features/             # auth, home, navigation, settings, tutor
│   ├── android/                  # Android config + debug-only cleartext network security config
│   ├── web/                      # Web manifest & PWA entry
│   └── test/                     # Network, home, navigation, and Tutor flow tests
├── backend/                      # Python + FastAPI + PostgreSQL/pgvector API
│   ├── app/                      # api/, core/, db/, schemas/, services/
│   ├── alembic/                  # Database migrations (0001 -> 0002 -> 0003)
│   ├── tests/                    # pytest health, contract, env-drift, and Tutor DB tests
│   ├── Dockerfile                # Hardened non-root (appuser) container image
│   ├── docker-compose.yml        # PostgreSQL 16 + pgvector service (students_own_ai_db)
│   ├── requirements.txt          # Runtime dependencies (incl. google-genai)
│   ├── requirements-dev.txt      # Lint, test, and YAML validation tools
│   ├── requirements.lock.txt     # Pinned environment snapshot (UTF-8 without BOM)
│   └── .env.example              # Safe environment variable template
├── scripts/                      # Windows 11 PowerShell setup automation
│   ├── setup_android_sdk.ps1     # Installs Android cmdline-tools, platform-tools, android-36, build-tools
│   └── complete_setup.ps1        # Starts DB, runs migrations, probes /health/ready, pins lockfile
├── docs/                         # Project status, architecture, API client, and Android/Git docs
├── .github/workflows/ci.yml      # GitHub Actions CI (Flutter + FastAPI + pgvector migrations)
├── .editorconfig
├── .gitignore
├── LICENSE
└── README.md
```

---

## Setup & Running Locally (Windows 11)

### 1. Android SDK & Local DB Setup
```powershell
powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\setup_android_sdk.ps1 -AcceptLicenses
powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\complete_setup.ps1
```

### 2. Backend (`c:\app.dv\backend`)
```powershell
cd c:\app.dv\backend
docker compose up -d db
.\.venv\Scripts\Activate.ps1
alembic upgrade head
uvicorn app.main:app --host 127.0.0.1 --port 8000
```

### 3. Frontend (`c:\app.dv\frontend`)
```powershell
cd c:\app.dv\frontend
flutter run -d chrome
# Or for Android emulator (AppConfig defaults to http://10.0.2.2:8000):
flutter run
# Or for physical phone over Wi-Fi:
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000
```

---

## Running Automated Checks & Tests

### Frontend (`c:\app.dv\frontend`)
```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -r expanded
flutter build web
```

### Backend (`c:\app.dv\backend`)
```powershell
.\.venv\Scripts\Activate.ps1
python -m compileall app tests alembic
ruff check app tests alembic
pytest -v
```
