#!/usr/bin/env bash
set -euo pipefail

# Garante que a execução parta da pasta onde o script está localizado
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

URL_APP="http://localhost:8000"

echo "Subindo containers do PyDesk (PostgreSQL + Django)..."
docker compose up --build -d

echo "Aguardando aplicação responder em ${URL_APP}..."
PRONTO=0
for _ in $(seq 1 30); do
    if curl -fsS --max-time 2 "$URL_APP" >/dev/null 2>&1; then
        PRONTO=1
        break
    fi
    sleep 1
done

if [ "$PRONTO" -eq 1 ]; then
    echo "Aplicação disponível! Abrindo no navegador padrão..."
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$URL_APP" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        open "$URL_APP" >/dev/null 2>&1 &
    else
        echo "Abra manualmente no navegador: $URL_APP"
    fi
else
    echo "Aviso: o servidor não respondeu em ${URL_APP} no tempo esperado. Verifique os logs com: docker compose logs -f web" >&2
fi