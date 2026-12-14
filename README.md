# deploy

Оркестрация тестового `users-service`: тянет готовый образ из GHCR по тегу и поднимает сервис.

## Быстрый старт

```bash
git clone https://github.com/nq-bank/deploy.git
cd deploy
cp .env.example .env   # при необходимости поменять USERS_TAG
docker login ghcr.io   # нужен, пока пакет ghcr.io/nq-bank/users-service приватный (публичность меняется только в UI GitHub: Packages -> users-service -> Package settings)
just up                # docker compose pull && docker compose up -d
```

В `.env` задаётся `USERS_TAG` (например `v1.0.0`). Хардкода тега в `docker-compose.yml` нет — только переменная окружения. `.env` в git не коммитится.

## Проверка

Нужен `grpcurl` (https://github.com/fullstorydev/grpcurl):

```bash
grpcurl -plaintext localhost:50051 list
# users.v1.UserService

grpcurl -plaintext -d '{"email":"a@b.c","name":"Test"}' localhost:50051 users.v1.UserService/CreateUser
grpcurl -plaintext -d '{"id":"<id из предыдущего ответа>"}' localhost:50051 users.v1.UserService/GetUser
grpcurl -plaintext localhost:50051 users.v1.UserService/ListUsers
```

## Остановка

```bash
just down   # docker compose down
just logs   # docker compose logs -f
```

## Локальная проверка без GHCR

Собрать образ локально в `users-service` (`docker build -t users-service:local .`),
затем временно указать в `.env` `USERS_TAG=local` и в compose `image: users-service:local`.

> Порт `50051:50051` проброшен наружу только для теста; в проде наружу не нужен.
