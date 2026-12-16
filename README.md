# deploy

Оркестрация тестового `users-service`: тянет готовый образ из GHCR по тегу и поднимает сервис.

## Быстрый старт

```bash
git clone https://github.com/nq-bank/deploy.git
cd deploy
just up   # синхронизирует USERS_TAG из .env.example в .env, тянет публичный образ с GHCR и поднимает сервис
```

Пакет `ghcr.io/nq-bank/users-service` публичный — `docker login ghcr.io` не нужен, образ подтягивается по ссылке из `docker-compose.yml`.

Желаемая версия сервиса задаётся `USERS_TAG` в `.env.example` (трекается в git, тег в `docker-compose.yml` не захардкожен). Локальный `.env` синхронизируется автоматически в `just up` и в git не коммитится.

## Автодеплой (CI)

Цепочка: тег `v*` в `nq-bank/users-service` → CI собирает Dockerfile и пушит образ в GHCR (`:<tag>` и `:latest`) → `repository_dispatch` в этот репозиторий → workflow `.github/workflows/deploy.yml` (GitHub-hosted runner) smoke-тестит образ (`docker compose pull` + `up` + `grpcurl list :50051`) и фиксирует новый тег в `.env.example` коммитом `deploy: bump USERS_TAG to <tag>`.

На хосте обновление: `git pull && just up` — `just up` сам подтянет новый `USERS_TAG` из `.env.example`, скачает образ и пересоздаст контейнер.

Ручной запуск деплоя без dispatch: Actions → `deploy` → `Run workflow` (можно указать произвольный тег).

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
