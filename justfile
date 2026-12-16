# deploy tasks (requires just + docker compose)

# Синхронизировать USERS_TAG из .env.example в .env, скачать образ и поднять сервис
up:
    #!/usr/bin/env bash
    set -euo pipefail
    [ -f .env ] || cp .env.example .env
    TAG=$(grep '^USERS_TAG=' .env.example | cut -d= -f2)
    sed -i "s/^USERS_TAG=.*/USERS_TAG=$TAG/" .env
    echo "USERS_TAG=$TAG"
    docker compose pull
    docker compose up -d

# Остановить и удалить контейнеры
down:
    docker compose down

# Логи (follow)
logs:
    docker compose logs -f

# Статус сервисов
ps:
    docker compose ps
