# Homemade Marketplace API

FastAPI backend for the Homemade marketplace mobile app.

## Requirements

- [uv](https://docs.astral.sh/uv/) (installed at `~/.local/bin/uv`)
- Python 3.12 (managed by uv; see `.python-version`)
- Docker + Docker Compose (for PostgreSQL, Redis, MinIO, Mailpit)

## Setup

```bash
uv sync
cp .env.example .env   # adjust secrets and URLs
```

## Run

```bash
uv run uvicorn app.main:app --reload
```

- Swagger UI: http://localhost:8000/docs
- Liveness: http://localhost:8000/healthz
- Readiness: http://localhost:8000/readyz (needs PostgreSQL)
- Version: http://localhost:8000/version

## Infrastructure

```bash
docker compose up -d --build     # api, postgres, redis, minio, mailpit
docker compose ps
docker compose logs -f api
```

| Service | URL |
| --- | --- |
| API | http://localhost:8000 |
| Swagger UI | http://localhost:8000/docs |
| PostgreSQL | `localhost:5432` (homemarketplace / homemarketplace) |
| Redis | `localhost:6379` |
| MinIO API / console | http://localhost:9000 / http://localhost:9001 (`minioadmin` / `minioadmin`) |
| Mailpit UI / SMTP | http://localhost:8025 / `localhost:1025` |

Inside Compose the API connects to `postgres`, `redis` and `minio` by service name; the `.env`
file keeps `localhost` values for running the app directly on the host.

## Database migrations

```bash
uv run alembic revision --autogenerate -m "message"
uv run alembic upgrade head
```

Alembic reads `DATABASE_URL` through `app/core/config.py`, so no URL is stored in
`alembic.ini`. Models are imported in `app/models/__init__.py`, which `alembic/env.py` loads
before reading `Base.metadata`.

## Seed data

The demo catalog mirrors the Flutter app's `AppState` seed lists (5 items, 4 vendors,
6 categories, 5 neighborhoods, 1 service with weekend slots):

```bash
uv run python -m app.seed
```

Seeding is idempotent (upserts by id) and follows dependency order. Product and avatar
images live in `media/` and are served at `/media/...`.

## API

All routes are under `/api/v1`. List endpoints return `{"data": [...], "meta": {...}}`
with `page`, `limit`, `total` and `pages`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/neighborhoods` | `city`, `q`, `lat`, `lng`; sorted by distance when coordinates are given |
| GET | `/categories` | `department` (`food` or `craft`), `q` |
| GET | `/items` | `area`, `radius_km`, `category`, `department`, `q`, `pickup_today`, `delivery`, `sort`, `lat`, `lng`, `page`, `limit` |
| GET | `/items/{id}` | item detail with vendor and category names |
| GET | `/items/{id}/reviews` | paginated reviews |
| GET | `/vendors` | `area`, `radius_km`, `department`, `q`, `sort`, `lat`, `lng` |
| GET | `/vendors/{id}` | vendor profile |
| GET | `/vendors/{id}/items` | vendor catalog |
| GET | `/vendors/{id}/reviews` | paginated reviews |
| GET | `/services` | `area`, `radius_km`, `lat`, `lng` |
| GET | `/services/{id}` | service detail with upcoming slots |
| GET | `/services/{id}/slots` | `from` / `to` ISO timestamps |

`sort` accepts `nearby`, `rating`, `price_asc` or `price_desc`. Distances are computed in
PostgreSQL with the haversine formula; `area` resolves to a neighborhood's coordinates.

## Data model

23 tables are registered, grouped into:

- **Accounts:** `users`, `refresh_tokens`, `otp_codes`, `addresses`
- **Catalog:** `neighborhoods`, `categories`, `vendors`, `vendor_applications`, `items`,
  `item_images`, `services`, `service_slots`
- **Commerce:** `carts`, `cart_entries`, `orders`, `order_items`, `order_events`,
  `payments`, `payouts`
- **Engagement:** `saved_items`, `vendor_follows`, `reviews`, `media_assets`


## Quality checks

```bash
uv run ruff check .
uv run ruff format --check .
uv run mypy app tests
uv run pytest -q
```

API tests create and seed a separate `<database>_test` PostgreSQL database, so they need the
Compose stack running and never touch development data. When PostgreSQL is unreachable those
tests are skipped.

## Layout

```
app/
├── api/v1/         # routers
├── core/           # config, database, security, errors
├── models/         # SQLAlchemy tables
├── schemas/        # Pydantic request/response types
├── services/       # business rules
├── repositories/   # queries
└── seed/           # demo data ported from the Flutter app
alembic/            # migrations
tests/              # unit and API tests
```
