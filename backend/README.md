# Student's Own AI – Backend

FastAPI + PostgreSQL (`pgvector`) + Alembic backend for **Student's Own AI**.

## Setup & Checks

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt -r requirements-dev.txt
Copy-Item .env.example .env
python -m compileall app tests alembic
ruff check app tests alembic
pytest
```

See [../docs/API_CLIENT_SETUP.md](../docs/API_CLIENT_SETUP.md) and [../docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) for endpoint contracts and architecture details.
