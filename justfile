# deploy tasks (requires just + docker compose)

# Синхронизировать теги сервисов из .env.example в .env, скачать образы и поднять сервисы
up:
    #!/usr/bin/env bash
    set -euo pipefail
    [ -f .env ] || cp .env.example .env
    for VAR in USERS_TAG FRONTEND_TAG LANDING_TAG; do
      VAL=$(grep "^$VAR=" .env.example | cut -d= -f2)
      if grep -q "^$VAR=" .env; then
        sed -i "s/^$VAR=.*/$VAR=$VAL/" .env
      else
        echo "$VAR=$VAL" >> .env
      fi
      echo "$VAR=$VAL"
    done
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
