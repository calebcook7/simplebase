FROM postgres:16-bookworm AS base

# Install build dependencies for extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libcurl4-openssl-dev \
    libssl-dev \
    postgresql-server-dev-16 \
    wget \
    && rm -rf /var/lib/apt/lists/*

# --- Core extensions (bundled with postgres, just need enabling) ---
# pgcrypto, uuid-ossp, citext, hstore, pg_trgm, btree_gist, btree_gin,
# pg_stat_statements are all contrib modules already in postgres:16

# --- pg_cron ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-16-cron \
    && rm -rf /var/lib/apt/lists/*

# --- pg_net ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-16-pg-net \
    && rm -rf /var/lib/apt/lists/*

# --- Optional: pgvector ---
RUN cd /tmp \
    && git clone --branch v0.7.4 https://github.com/pgvector/pgvector.git \
    && cd pgvector \
    && make \
    && make install \
    && rm -rf /tmp/pgvector

# --- Optional: PostGIS ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-16-postgis-3 \
    && rm -rf /var/lib/apt/lists/*

# --- Optional: TimescaleDB ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    gnupg \
    && echo "deb https://packagecloud.io/timescale/timescaledb/debian/ bookworm main" \
    > /etc/apt/sources.list.d/timescaledb.list \
    && wget --quiet -O - https://packagecloud.io/timescale/timescaledb/gpgkey | apt-key add - \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    timescaledb-2-postgresql-16 \
    && rm -rf /var/lib/apt/lists/*

# --- Install wal-g for backups ---
RUN wget -q https://github.com/wal-g/wal-g/releases/latest/download/wal-g-pg-ubuntu-20.04-amd64.tar.gz \
    && tar -xzf wal-g-pg-ubuntu-20.04-amd64.tar.gz \
    && mv wal-g-pg-ubuntu-20.04-amd64 /usr/local/bin/wal-g \
    && chmod +x /usr/local/bin/wal-g \
    && rm wal-g-pg-ubuntu-20.04-amd64.tar.gz

# Clean up build dependencies
RUN apt-get purge -y --auto-remove \
    build-essential \
    ca-certificates \
    curl \
    git \
    gnupg \
    libcurl4-openssl-dev \
    libssl-dev \
    postgresql-server-dev-16 \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Copy config files
COPY config/postgresql.conf /etc/postgresql/postgresql.conf
COPY config/pg_hba.conf /etc/postgresql/pg_hba.conf

# Copy init scripts (postgres runs these on first boot)
COPY scripts/init-extensions.sh /docker-entrypoint-initdb.d/10-extensions.sh
COPY scripts/init-backup.sh /docker-entrypoint-initdb.d/20-backup.sh

RUN chmod +x /docker-entrypoint-initdb.d/*.sh

# Copy backup and restore scripts
COPY scripts/backup-cron.sh /scripts/backup-cron.sh
COPY scripts/restore.sh /scripts/restore.sh
RUN chmod +x /scripts/*.sh

# Use custom config
CMD ["postgres", "-c", "config_file=/etc/postgresql/postgresql.conf", "-c", "hba_file=/etc/postgresql/pg_hba.conf"]
