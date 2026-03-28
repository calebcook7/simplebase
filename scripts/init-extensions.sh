#!/bin/bash
set -e

echo "SimpleBase: Initializing core extensions..."

# Core extensions — always enabled
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
    CREATE EXTENSION IF NOT EXISTS pg_cron;
    CREATE EXTENSION IF NOT EXISTS pg_net;
    CREATE EXTENSION IF NOT EXISTS citext;
    CREATE EXTENSION IF NOT EXISTS hstore;
    CREATE EXTENSION IF NOT EXISTS pg_trgm;
    CREATE EXTENSION IF NOT EXISTS btree_gist;
    CREATE EXTENSION IF NOT EXISTS btree_gin;
EOSQL

echo "SimpleBase: Core extensions installed."

# Optional extensions — toggled via env vars
if [ "${SIMPLEBASE_EXT_PGVECTOR}" = "true" ]; then
    echo "SimpleBase: Enabling pgvector..."
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
        -c "CREATE EXTENSION IF NOT EXISTS vector;"
fi

if [ "${SIMPLEBASE_EXT_TIMESCALEDB}" = "true" ]; then
    echo "SimpleBase: Enabling TimescaleDB..."
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
        -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"
fi

if [ "${SIMPLEBASE_EXT_POSTGIS}" = "true" ]; then
    echo "SimpleBase: Enabling PostGIS..."
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
        -c "CREATE EXTENSION IF NOT EXISTS postgis;"
fi

echo "SimpleBase: Extension initialization complete."
