# TokenGate

TokenGate is a token-aware local LLM gateway. The backend records routing decisions, model calls, cache behavior, costs, quality, RAG metadata, tool calls, and background sync events.

## Stack

- Django
- Django REST Framework
- PostgreSQL

## Setup

```bash
docker compose up -d
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

The local Docker Postgres is exposed on host port `5433` to avoid colliding with an existing Postgres running on `5432`.

If `python manage.py migrate` fails to connect to the database, Postgres is not running yet. From the project root, check:

```bash
docker --version
docker compose version
docker info
docker compose ps
```

On macOS, make sure Docker Desktop or another Docker daemon such as Colima is running before starting the backend. Installing only the Docker CLI is not enough.

If your Docker install does not include Compose, either install the Compose plugin or start the database directly:

```bash
docker run --name tokengate-postgres \
  -e POSTGRES_USER=tokengate \
  -e POSTGRES_PASSWORD=tokengate \
  -e POSTGRES_DB=tokengate \
  -p 5433:5432 \
  -d postgres:16-alpine
```

Health check:

```bash
curl http://localhost:8000/health
```

## API

The REST API is served under `/api/` and browsable via DRF's web UI. Registered resources include `users`, `workspaces`, `conversations`, `messages`, `request-runs`, `routing-decisions`, `model-calls`, `tool-calls`, `documents`, `document-chunks`, `cache-entries`, `cache-events`, `cost-events`, `quality-events`, `outbox-events`, and `model-catalog`.

## Database Shape

The central model is `RequestRun`. Each user prompt creates a run, and the run links to routing decisions, model calls, tool calls, cache events, cost events, quality events, and sync outbox events.

Keep raw prompt/response fields nullable so the app can support local-only privacy modes and Postgres telemetry sync without storing sensitive content.

## Layout

```text
backend/                 Django project (tokengate) and gateway app
schema/                   SQL schema reference generated from Django migrations
docker-compose.yml        Local Postgres
```
