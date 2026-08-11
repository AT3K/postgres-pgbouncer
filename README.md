# Postgres + PgBouncer (Single Container)

This repository automatically builds a single Docker container running both **PostgreSQL 18** and **PgBouncer**, managed by `supervisord`. It is designed specifically for environments with strict container limits (like Serverless App platforms or Bunny.net Magic Containers) where deploying a separate database and connection pooler is not possible.

This image contains **zero hardcoded secrets or configurations**. Everything is dynamically injected at runtime via Docker Environment Variables, making it fully portable.

## 🚀 How to Use

When deploying this container, you will communicate with the database via PgBouncer on port `6432`. Do not connect directly to port `5432`. 

### Required Environment Variables
These are standard PostgreSQL variables required to initialize the database on first boot.
| Variable | Description |
|----------|-------------|
| `POSTGRES_USER` | The master database username. |
| `POSTGRES_PASSWORD` | The master database password. |
| `PGBOUNCER_USER` | The username PgBouncer expects from your apps (usually same as `POSTGRES_USER`). |
| `PGBOUNCER_PASSWORD` | The SCRAM-SHA-256 hash OR plaintext password for PgBouncer. |

### Optional Configuration Variables
If you do not set these variables, the container will fall back to the safe defaults listed below. You can change these in your Docker host or Bunny.net dashboard, and they will apply immediately upon container restart.

| Variable | Default Value | Description |
|----------|---------------|-------------|
| `PGBOUNCER_POOL_MODE` | `session` | Use `session` for broad compatibility (.NET, PHP apps), or `transaction` for high-throughput enterprise scale. |
| `PGBOUNCER_MAX_CLIENT_CONN` | `100` | The total global number of connections PgBouncer will accept across all applications combined. |
| `PGBOUNCER_DEFAULT_POOL_SIZE` | `20` | The maximum number of backend database connections PgBouncer will allow per individual app/database. |
| `PGBOUNCER_AUTH_TYPE` | `scram-sha-256` | The authentication method PgBouncer uses to verify incoming requests. Can be changed to `md5` or `any`. |
| `POSTGRES_MAX_CONNECTIONS` | `100` | The hard limit of connections the actual Postgres engine will accept from PgBouncer. **Must be higher than default_pool_size × number of apps.** |

## 🏗️ Volumes
To ensure your database survives container restarts, you must mount a persistent volume.
* `/var/lib/postgresql`

## 💡 Example Docker Compose
```yaml
services:
  db:
    image: ghcr.io/your-username/postgres-pgbouncer:latest
    ports:
      - "6432:6432"
    environment:
      - POSTGRES_USER=admin
      - POSTGRES_PASSWORD=my_super_secret
      - PGBOUNCER_USER=admin
      - PGBOUNCER_PASSWORD=my_super_secret
      # Override the default limits for heavy multi-app usage
      - PGBOUNCER_POOL_MODE=session
      - PGBOUNCER_MAX_CLIENT_CONN=500
      - PGBOUNCER_DEFAULT_POOL_SIZE=50
      - POSTGRES_MAX_CONNECTIONS=300
    volumes:
      - pgdata:/var/lib/postgresql

volumes:
  pgdata:
