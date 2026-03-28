#!/bin/bash
set -e

# Load wal-g config
source /etc/wal-g/env.sh

RETENTION_DAYS="${SIMPLEBASE_BACKUP_RETENTION_DAYS:-7}"

echo "$(date): Starting base backup..."
wal-g backup-push /var/lib/postgresql/data

echo "$(date): Cleaning backups older than ${RETENTION_DAYS} days..."
CUTOFF_DATE=$(date -u -d "${RETENTION_DAYS} days ago" +%Y-%m-%dT%H:%M:%SZ)
wal-g delete before FIND_FULL "${CUTOFF_DATE}" --confirm

echo "$(date): Base backup complete."
