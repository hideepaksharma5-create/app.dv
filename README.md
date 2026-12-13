# Student's Own AI

An AI-powered education platform for **Android** and **Web** supporting **Hindi**, **English**, and carefully separated **Pahadi dialects** (Shimla-region Pahari, Mandeali, Kangri, Kullui, and Sirmauri).

> **Current Status:** Phase 1 — Environment and Project Foundation. See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for full details.

---

## Planned Folder Structure

```text
c:\app.dv\
├── frontend/          # Flutter (Android + Web) application
├── backend/           # Python + FastAPI + PostgreSQL/pgvector API
├── docs/              # Status, architecture, API, database, testing, deployment docs
├── .gitignore
└── README.md
```

---

## Phase 1: Windows 11 Setup Guide (For Beginners)

Run the following commands in a **new PowerShell window** (outside VS Code, or restart VS Code after installing so `PATH` refreshes).

### 1. Install Python 3.12
```powershell
winget install --id Python.Python.3.12 -e --source winget
```
Verify in a **new** PowerShell window:
```powershell
python --version
pip --version
```

### 2. Install Git (Already Installed)
Verify:
```powershell
git --version
```

### 3. Install Flutter SDK (includes Dart)
Option A — Using `winget`:
```powershell
winget install --id Google.Flutter -e --source winget
```
Option B — Manual ZIP install (if preferred):
1. Download the stable Windows Flutter SDK ZIP from https://docs.flutter.dev/get-started/install/windows/mobile
2. Extract it to `C:\flutter` (do not put it inside `C:\Program Files\`).
3. Add `C:\flutter\bin` to your User `PATH` environment variable.

Verify in a **new** PowerShell window:
```powershell
flutter --version
dart --version
```

### 4. Install Android Studio & Android SDK Tools
```powershell
winget install --id Google.AndroidStudio -e --source winget
```
Then open **Android Studio** once and complete the **Setup Wizard** so it installs:
- Android SDK Platform
- Android SDK Platform-Tools (`adb`)
- Android SDK Build-Tools
- Android Emulator (optional if testing on a real Android phone via USB debugging)

Accept Android licenses:
```powershell
flutter doctor --android-licenses
flutter doctor -v
```

### 5. Install VS Code Extensions
Inside VS Code, install:
- **Flutter** (`Dart-Code.flutter`) — automatically installs the Dart extension
- **Python** (`ms-python.python`)
