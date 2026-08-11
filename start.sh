#!/bin/bash
set -e

# 1. Set default values if the user didn't provide environment variables
export PGBOUNCER_AUTH_TYPE=${PGBOUNCER_AUTH_TYPE:-scram-sha-256}
export PGBOUNCER_POOL_MODE=${PGBOUNCER_POOL_MODE:-session}
export PGBOUNCER_MAX_CLIENT_CONN=${PGBOUNCER_MAX_CLIENT_CONN:-500}
export PGBOUNCER_DEFAULT_POOL_SIZE=${PGBOUNCER_DEFAULT_POOL_SIZE:-50}
export POSTGRES_MAX_CONNECTIONS=${POSTGRES_MAX_CONNECTIONS:-300}

# 2. Dynamically generate the userlist.txt for PgBouncer
if [ ! -z "$PGBOUNCER_USER" ] && [ ! -z "$PGBOUNCER_PASSWORD" ]; then
    echo "\"$PGBOUNCER_USER\" \"$PGBOUNCER_PASSWORD\"" > /etc/pgbouncer/userlist.txt
else
    # Create an empty file to prevent crashes if variables are missing
    touch /etc/pgbouncer/userlist.txt
fi

chown postgres:postgres /etc/pgbouncer/userlist.txt
chmod 600 /etc/pgbouncer/userlist.txt

# 3. Inject variables into the PgBouncer configuration template
envsubst < /etc/pgbouncer/pgbouncer.ini.template > /etc/pgbouncer/pgbouncer.ini
chown postgres:postgres /etc/pgbouncer/pgbouncer.ini

# 4. Hand over control to Supervisord to start the databases
exec /usr/bin/supervisord -c /etc/supervisord.conf
