#!/bin/bash
set -e

echo "SimpleBase: Configuring backup system..."

# Skip if S3 not configured
if [ -z "$SIMPLEBASE_S3_ENDPOINT" ] || [ -z "$SIMPLEBASE_S3_BUCKET" ]; then
    echo "SimpleBase: S3 not configured — backups disabled."
    exit 0
fi

# Write wal-g environment config
mkdir -p /etc/wal-g

cat > /etc/wal-g/env.sh <<EOF
export AWS_ENDPOINT=${SIMPLEBASE_S3_ENDPOINT}
export AWS_S3_FORCE_PATH_STYLE=true
export AWS_ACCESS_KEY_ID=${SIMPLEBASE_S3_ACCESS_KEY}
export AWS_SECRET_ACCESS_KEY=${SIMPLEBASE_S3_SECRET_KEY}
export AWS_REGION=${SIMPLEBASE_S3_REGION:-auto}
export WALG_S3_PREFIX=s3://${SIMPLEBASE_S3_BUCKET}/\$(hostname)
export PGHOST=/var/run/postgresql
export PGUSER=${POSTGRES_USER}
export PGDATABASE=${POSTGRES_DB}
EOF

chmod 600 /etc/wal-g/env.sh

# Signal that backup is configured (used by archive_command)
touch /var/lib/postgresql/data/backup_configured

echo "SimpleBase: Backup system configured. WAL archiving active."
