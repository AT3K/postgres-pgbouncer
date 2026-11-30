FROM postgres:19

# Install PgBouncer, Supervisor, and gettext-base (for envsubst templating)
RUN apt-get update && apt-get install -y pgbouncer supervisor gettext-base && rm -rf /var/lib/apt/lists/*

# Create directories and set permissions
RUN mkdir -p /var/log/pgbouncer /var/run/pgbouncer /etc/pgbouncer \
    && chown -R postgres:postgres /var/log/pgbouncer /var/run/pgbouncer /etc/pgbouncer

# Copy templates and scripts
COPY supervisord.conf /etc/supervisord.conf
COPY pgbouncer.ini.template /etc/pgbouncer/pgbouncer.ini.template
COPY start.sh /start.sh

# Make the startup script executable
RUN chmod +x /start.sh

# Expose Postgres (5432) and PgBouncer (6432)
EXPOSE 5432 6432

# Boot via our dynamic template script
CMD ["/start.sh"]
