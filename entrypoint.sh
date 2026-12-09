#!/bin/sh
set -e

echo "Aguardando PostgreSQL em ${POSTGRES_HOST:-db}:${POSTGRES_PORT:-5432}..."
python - <<'EOF'
import os
import time
import psycopg

host = os.getenv("POSTGRES_HOST", "db")
port = int(os.getenv("POSTGRES_PORT", "5432"))
dbname = os.getenv("POSTGRES_DB", "pydesk")
user = os.getenv("POSTGRES_USER", "pydesk")
password = os.getenv("POSTGRES_PASSWORD", "pydesk_dev")

for _ in range(30):
    try:
        with psycopg.connect(
            host=host,
            port=port,
            dbname=dbname,
            user=user,
            password=password,
        ):
            break
    except Exception:
        time.sleep(1)
else:
    raise RuntimeError("PostgreSQL não ficou disponível a tempo.")
EOF

cd /app/pydesk
python manage.py migrate --noinput
python manage.py seed_usuarios
exec python manage.py runserver 0.0.0.0:8000