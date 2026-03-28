#!/bin/bash
set -e

# =============================================================================
# SimpleBase Point-in-Time Restore
#
# Usage:
#   ./restore.sh                          # Restore to latest backup
#   ./restore.sh "2026-03-28 14:30:00"    # Restore to specific timestamp
#
# Prerequisites:
#   - S3 env vars must be set (or source /etc/wal-g/env.sh)
#   - Postgres must be stopped
# =============================================================================

TARGET_TIME="${1:-}"
PGDATA="/var/lib/postgresql/data"

# Load wal-g config
if [ -f /etc/wal-g/env.sh ]; then
    source /etc/wal-g/env.sh
fi

# Verify S3 is configured
if [ -z "$WALG_S3_PREFIX" ]; then
    echo "ERROR: S3 not configured. Set SIMPLEBASE_S3_* env vars or source /etc/wal-g/env.sh"
    exit 1
fi

echo "=== SimpleBase Restore ==="

# Verify Postgres is not running
if [ -f "$PGDATA/postmaster.pid" ]; then
    echo "ERROR: Postgres appears to be running (postmaster.pid exists)."
    echo "Stop Postgres before restoring: docker compose stop simplebase-postgres"
    exit 1
fi

# Clear existing data
if [ -d "$PGDATA" ]; then
    echo "Clearing existing data directory..."
    rm -rf "${PGDATA:?}"/*
fi

# Fetch the base backup
if [ -n "$TARGET_TIME" ]; then
    echo "Restoring to timestamp: $TARGET_TIME"
    wal-g backup-fetch "$PGDATA" LATEST

    # Configure recovery target
    cat > "$PGDATA/recovery.signal" <<EOF
EOF
    cat >> "$PGDATA/postgresql.auto.conf" <<EOF
recovery_target_time = '${TARGET_TIME}'
recovery_target_action = 'promote'
restore_command = 'wal-g wal-fetch %f %p'
EOF
else
    echo "Restoring to latest backup..."
    wal-g backup-fetch "$PGDATA" LATEST

    cat > "$PGDATA/recovery.signal" <<EOF
EOF
    cat >> "$PGDATA/postgresql.auto.conf" <<EOF
recovery_target_action = 'promote'
restore_command = 'wal-g wal-fetch %f %p'
EOF
fi

echo "Restore prepared. Start Postgres to begin recovery."
echo "  docker compose up simplebase-postgres"
