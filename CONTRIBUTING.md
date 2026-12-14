# Contributing — deploy

Спасибо за вклад! Работаем по **GitHub Flow** и **Conventional Commits**.

## GitHub Flow

1. `main` всегда в рабочем состоянии (`docker compose config` валиден, сервис поднимается по тегу из `.env.example`).
2. Отвечаешь ветку от актуального `main`: `feat/<short-name>`, `fix/<short-name>`, `docs/<short-name>`, `chore/<short-name>`.
3. Вносишь изменения небольшими логичными коммитами (см. ниже).
4. Открываешь Pull Request в `main`: что сделано, зачем, как проверено; ссылка на задачу/issue, если есть.
5. PR проверяется ревью (минимум 1 апрув); по возможности — локальный `just up` + `grpcurl` smoke-test.
6. Мерж — squash-merge, ветка удаляется. Прямые пуши в `main` запрещены.

## Conventional Commits

Формат: `<type>[optional scope]: <description>`

Типы: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

Примеры:

```
feat: add USERS_TAG env requirement to compose
fix: drop host port mapping
docs: document grpcurl smoke-test
chore: bump default USERS_TAG to v1.1.0
```

Правила: повелительное наклонение («add», не «added»), ≤ 72 символов, без точки в конце. Тело коммита — подробности и мотивы; ломающие изменения — `BREAKING CHANGE:` в футере или `feat!:`.

## Специфика этого репозитория

- Теги образов не хардкодятся: только `ghcr.io/nq-bank/users-service:${USERS_TAG:?set USERS_TAG}`.
- `.env` не коммитится (только `.env.example`); секретов в git нет.
- Перед PR: `cp .env.example .env` (если нет), `docker compose config`, по возможности `just up` → проверка `grpcurl` → `just down`.
