# Student's Own AI

An AI-powered education platform for **Android** and **Web** supporting **English**, **Hindi**, and carefully separated **Pahadi dialects** (`shimla_pahari`, `mandeali`, `kangri`, `kullui`, and `sirmauri`).

Built with **Flutter (Material 3 + Riverpod)** on the frontend and **Python + FastAPI + PostgreSQL (`pgvector`) + Alembic** on the backend.

> **Documentation:**
> - [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) — Current phase, verified checks, and next steps
> - [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — System, frontend, and backend architecture
> - [docs/API_CLIENT_SETUP.md](docs/API_CLIENT_SETUP.md) — Backend endpoints, `AppConfig`, `ApiClient`, and wire-code contracts
> - [docs/ANDROID_AND_GIT_SETUP.md](docs/ANDROID_AND_GIT_SETUP.md) — Android SDK & Git safety workflow

---

## Planned & Implemented Modules

1. **AI Study Tutor** — Step-by-step academic explanations in simple English or Hindi
2. **PDF Learning Studio** — Upload textbooks, summarize chapters, and answer with page citations
3. **AI Question Generator** — MCQs, short/long answers, true/false, fill-in-the-blanks, and explanations
4. **Smart Notes Maker** — Summaries, definitions, comparison tables, text flowcharts, and PDF export
5. **Voice Teacher** — Speech-to-text input, text-to-speech playback, and speed controls
6. **Exam Preparation** — Previous-year paper analysis, mark-based answers, mock tests, and timetables
7. **Language Translator** — Hindi ↔ English and distinct Himachali/Pahadi dialect support
8. **Photo Question Solver** — Image OCR with manual text correction and step-by-step solutions
9. **Student Progress Tracker** — Study goals, completed chapters, quiz scores, and weak topics
10. **Personalized Learning** — Course, subjects, preferred language, difficulty, and study plan

---

## Project Structure

```text
c:\app.dv\
├── frontend/                     # Flutter (Android + Web) feature-first application
│   ├── lib/
│   │   ├── app/                  # StudentsOwnAiApp + AppShell (PopScope + responsive nav)
│   │   ├── core/                 # AppConfig, ApiClient, apiClientProvider, AppStrings, theme
│   │   ├── shared/widgets/       # Reusable UI components (EmptyStateCard)
│   │   └── features/             # home, modules, navigation, settings, tutor
│   ├── android/                  # Android config + debug-only cleartext network security config
│   ├── web/                      # Web manifest & PWA entry
│   └── test/                     # Network & feature unit/widget tests
├── backend/                      # Python + FastAPI + PostgreSQL/pgvector API
│   ├── app/                      # api/, core/, db/, schemas/, services/
│   ├── alembic/                  # Database migrations (0001_initial_schema -> 0002_schema_hardening_and_hnsw)
│   ├── tests/                    # pytest health & contract tests
│   ├── Dockerfile                # Hardened non-root (appuser) container image
│   ├── docker-compose.yml        # PostgreSQL 16 + pgvector service (students_own_ai_db)
│   ├── requirements.txt          # Runtime dependencies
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

## Prerequisites (Windows 11)

- **Git** (`git --version`)
- **Python 3.12+** (`python --version`)
- **Flutter SDK 3.50+ & Dart 3.14+** (`flutter --version`, `dart --version`)
- **Android Studio & Android SDK** (`cmdline-tools`, `platform-tools`, `platforms/android-36`, `build-tools/36.1.0`)
- **Google Chrome** (for Flutter Web testing)
- **Docker Desktop** (for local PostgreSQL 16 + `pgvector`)

---

## Setup & Installation

### 1. Automated Android SDK Setup (Non-Admin PowerShell)
```powershell
powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\setup_android_sdk.ps1 -AcceptLicenses
```
Verify afterward:
```powershell
flutter doctor -v
```

### 2. Backend Environment Setup (`c:\app.dv\backend`)
```powershell
cd c:\app.dv\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt -r requirements-dev.txt
Copy-Item .env.example .env
```
Edit `backend\.env` locally and replace any `CHANGE_ME` values (`POSTGRES_PASSWORD`, `DATABASE_URL`, `GEMINI_API_KEY`, `FIREBASE_PROJECT_ID`, `GOOGLE_APPLICATION_CREDENTIALS`).

### 3. Automated Database, Migration & Readiness Setup
With Docker Desktop installed, run from `c:\app.dv`:
```powershell
powershell -ExecutionPolicy Bypass -File c:\app.dv\scripts\complete_setup.ps1
```
This checks `backend\.env` (without overwriting existing secrets), starts `students_own_ai_db`, runs `alembic upgrade head`, verifies `GET http://127.0.0.1:8000/health/ready`, updates `backend\requirements.lock.txt`, checks `flutter doctor -v`, and scans `git status` for exposed secrets.

---

## Running the Application

### Running the Backend (`c:\app.dv\backend`)
```powershell
cd c:\app.dv\backend
docker compose up -d db
.\.venv\Scripts\Activate.ps1
alembic upgrade head
uvicorn app.main:app --host 127.0.0.1 --port 8000
```
- Liveness check: `http://127.0.0.1:8000/health`
- Readiness check (PostgreSQL + `pgvector`): `http://127.0.0.1:8000/health/ready`
- Interactive API docs: `http://127.0.0.1:8000/docs`

### Running the Frontend (`c:\app.dv\frontend`)
- **Web (Chrome):**
  ```powershell
  cd c:\app.dv\frontend
  flutter run -d chrome
  ```
- **Android Emulator:**
  ```powershell
  cd c:\app.dv\frontend
  flutter run
  ```
  *(On Android, `AppConfig.apiBaseUrl` automatically defaults to `http://10.0.2.2:8000` to reach your host PC's backend, while Web/desktop defaults to `http://127.0.0.1:8000`.)*
- **Physical Android Device (over Wi-Fi):**
  ```powershell
  cd c:\app.dv\frontend
  flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000
  ```
- **Production Web Build:**
  ```powershell
  cd c:\app.dv\frontend
  flutter build web
  ```

---

## Running Automated Checks & Tests

### Frontend (`c:\app.dv\frontend`)
```powershell
flutter pub get
dart format lib test
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -r expanded
```

### Backend (`c:\app.dv\backend`)
```powershell
.\.venv\Scripts\Activate.ps1
python -m compileall app tests alembic
ruff check app tests alembic
pytest -v
```

---

## Security Rules

- Never place `GEMINI_API_KEY`, database passwords, or Firebase service-account JSONs inside `frontend/` or Git.
- Only `backend\.env.example` is tracked in Git; `backend\.env`, `backend\.venv/`, `uploads/`, `*.pem`, `*.key`, `*.jks`, `*.keystore`, `google-services.json`, `GoogleService-Info.plist`, and `*firebase-adminsdk*.json` are excluded in `.gitignore`.
- Debug Android cleartext HTTP is restricted strictly to `10.0.2.2`, `127.0.0.1`, and `localhost` inside `frontend/android/app/src/debug/`; release builds enforce HTTPS.

---

## Troubleshooting

- **`python`, `flutter`, or `adb` not recognized after installation:** Close and reopen PowerShell or VS Code so the updated Windows User `PATH` reloads.
- **Docker Desktop pipe not found (`dockerDesktopLinuxEngine`):** Open Docker Desktop and wait until it shows running, or run `scripts\complete_setup.ps1` which attempts to start Docker Desktop automatically.
- **`GET /api/v1/auth/me` returns `503`:** `FIREBASE_PROJECT_ID` or `GOOGLE_APPLICATION_CREDENTIALS` in `backend\.env` is still `CHANGE_ME` or points to a missing JSON file.
- **Android Emulator cannot reach `localhost:8000`:** Use `10.0.2.2:8000` (already the Android default in `AppConfig.apiBaseUrl`), and verify `uvicorn` is running on your PC.
- **Physical phone cannot reach backend:** Start `uvicorn` with `--host 0.0.0.0 --port 8000`, allow port `8000` in Windows Firewall on your local private network, and pass `--dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000`.
