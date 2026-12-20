# Android SDK & Git Setup Guide (Windows 11)

## 1. Android Studio & SDK Setup

1. Open **Android Studio** once and complete the Setup Wizard so it installs:
   - Android SDK Command-line Tools (`cmdline-tools`)
   - Android SDK Platform-Tools (`adb`)
   - Android SDK Build-Tools
2. Open a new PowerShell window and accept Android SDK licenses:
   ```powershell
   flutter doctor --android-licenses
   flutter doctor -v
   ```
3. To test on Android:
   - Either create a virtual device in **Android Studio -> Device Manager** and start it, OR connect a physical Android phone with **USB Debugging** enabled.
   - Run from `c:\app.dv\frontend`:
     ```powershell
     flutter run
     ```

---

## 2. Git Safety & Workflow

Before staging or committing changes:
```powershell
git status
```
Verify that none of the following sensitive or generated paths appear as untracked/staged:
- `backend/.env`
- `backend/.venv/`
- `uploads/`
- `*.pem`, `*.key`, `*firebase-adminsdk*.json`, `*.jks`, `*.keystore`
- `frontend/build/`

When reviewed and approved:
```powershell
git add -A
git commit -m "Refactor into feature-first Flutter layout and clean FastAPI architecture"
git push origin main
```
