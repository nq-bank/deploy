# deploy tasks (requires just + docker compose)

# Скачать образ и поднять сервис в фоне
up:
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
