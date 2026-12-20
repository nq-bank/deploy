# deploy

Оркестрация сервисов организации (`users-service`, `frontend`, `landing`): compose тянет готовые образы из GHCR по тегам и поднимает сервисы (`users-service` на `:50051` и HTTP `:8081`, `frontend` на http://localhost:8080, `landing` на http://localhost:8082).

## Быстрый старт

```bash
git clone https://github.com/nq-bank/deploy.git
cd deploy
just up   # синхронизирует USERS_TAG из .env.example в .env, тянет публичный образ с GHCR и поднимает сервис
```

Пакеты `ghcr.io/nq-bank/users-service` и `ghcr.io/nq-bank/frontend` публичные — `docker login ghcr.io` не нужен, образы подтягиваются по ссылкам из `docker-compose.yml`.

Желаемые версии сервисов задаются `USERS_TAG`, `FRONTEND_TAG` и `LANDING_TAG` в `.env.example` (трекается в git, теги в `docker-compose.yml` не захардкожены). Локальный `.env` синхронизируется автоматически в `just up` и в git не коммитится.

## Автодеплой (CI)

Цепочка для каждого микросервиса: тег `v*` в его репозитории (`nq-bank/users-service` / `nq-bank/frontend` / `nq-bank/landing`) → CI собирает Dockerfile и пушит образ в GHCR (`:<tag>` и `:latest`) → `repository_dispatch` в этот репозиторий (`users-service-released` / `frontend-released` / `landing-released`) → workflow `.github/workflows/deploy.yml` (GitHub-hosted runner) smoke-тестит образы (`docker compose pull` + `up` + `grpcurl list :50051` + HTTP-проверка `frontend` на `:8080` и `landing` на `:8082`) и фиксирует новые теги в `.env.example` коммитом `deploy: bump ...`.

На хосте обновление: `git pull && just up` — `just up` сам подтянет новые теги из `.env.example`, скачает образы и пересоздаст контейнеры.

Ручной запуск деплоя без dispatch: Actions → `deploy` → `Run workflow` (можно указать произвольные теги).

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
