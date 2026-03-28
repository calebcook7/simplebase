# SimpleBase

A lean, self-hosted PostgreSQL infrastructure stack. Production-ready Postgres 16 with connection pooling, caching, automated S3 backups, and a web admin UI — without the overhead of full platforms like Supabase.

## What's Included

| Service | Purpose | Port |
|---------|---------|------|
| **PostgreSQL 16** | Database (source of truth) | 5432 (internal) |
| **PgBouncer** | Connection pooling | 6432 |
| **Dragonfly** | Redis-compatible cache | 6379 |
| **WAL-G** | Automated S3 backups + point-in-time recovery | — |
| **pgweb** | Web admin UI | 8080 |

## Quick Start

```bash
# Clone the repo
git clone https://github.com/calebcook7/simplebase.git
cd simplebase

# Configure
cp .env.example .env
# Edit .env with your credentials

# Start
docker compose up -d
```

Your app connects to:
```
DATABASE_URL=postgresql://simplebase:yourpassword@localhost:6432/simplebase
CACHE_URL=redis://localhost:6379
```

Admin UI available at `http://localhost:8080`

## Extensions

### Core (always enabled)
pgcrypto, uuid-ossp, pg_stat_statements, pg_cron, pg_net, citext, hstore, pg_trgm, btree_gist, btree_gin

### Optional (toggle via env vars)
```bash
SIMPLEBASE_EXT_PGVECTOR=true      # Vector embeddings
SIMPLEBASE_EXT_TIMESCALEDB=true   # Time-series
SIMPLEBASE_EXT_POSTGIS=true       # Geospatial
```

## Backups

Automated via WAL-G to any S3-compatible storage (Cloudflare R2, AWS S3, MinIO).

- **Continuous WAL archiving** — point-in-time recovery to any second
- **Daily base backups** — configurable schedule and retention
- **One-command restore** — `./scripts/restore.sh "2026-03-28 14:30:00"`

Configure S3 in `.env`:
```bash
SIMPLEBASE_S3_ENDPOINT=https://your-account.r2.cloudflarestorage.com
SIMPLEBASE_S3_BUCKET=simplebase-backups
SIMPLEBASE_S3_ACCESS_KEY=your-key
SIMPLEBASE_S3_SECRET_KEY=your-secret
```

## Configuration

See [.env.example](.env.example) for all available options including PgBouncer pool settings, cache memory limits, and extension toggles.

## Using with Existing Projects

Pull the published image in your project's `docker-compose.yml`:

```yaml
services:
  db:
    image: ghcr.io/calebcook7/simplebase:latest
    environment:
      - POSTGRES_USER=myapp
      - POSTGRES_PASSWORD=secret
      - POSTGRES_DB=myapp
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

volumes:
  pgdata:
```

## Restore from Backup

```bash
# Stop postgres
docker compose stop simplebase-postgres

# Restore to a specific point in time
docker compose run --rm simplebase-postgres /scripts/restore.sh "2026-03-28 14:30:00"

# Or restore to latest backup
docker compose run --rm simplebase-postgres /scripts/restore.sh

# Start postgres (recovery happens automatically)
docker compose up -d simplebase-postgres
```

## License

MIT
