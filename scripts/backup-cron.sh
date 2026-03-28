#!/bin/bash
set -e

# Load wal-g config
source /etc/wal-g/env.sh

RETENTION_DAYS="${SIMPLEBASE_BACKUP_RETENTION_DAYS:-7}"

echo "$(date): Starting base backup..."
wal-g backup-push /var/lib/postgresql/data

echo "$(date): Cleaning backups older than ${RETENTION_DAYS} days..."
wal-g delete retain FULL "${RETENTION_DAYS}" --confirm

echo "$(date): Base backup complete."
