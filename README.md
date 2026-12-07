# JS Fastify Blog

[![Node CI](https://github.com/hexlet-components/js-fastify-blog/actions/workflows/nodeci.yml/badge.svg)](https://github.com/hexlet-components/js-fastify-blog/actions/workflows/nodeci.yml)
[![Push](https://github.com/justbegan/javascript-fastify-blog/actions/workflows/push.yml/badge.svg)](https://github.com/justbegan/javascript-fastify-blog/actions/workflows/push.yml)

## Зачем это нужно

Блог на [Fastify](https://fastify.dev/): статьи, формы, серверный рендеринг шаблонов, база через ORM, локализация.

Служит примером приложения, которое больше одного файла с маршрутами, и используется курсами про докер, Vagrant и деплой как то, что нужно упаковать и развернуть. База одна, PostgreSQL. В Docker Compose её поднимает сервис `db`. Без `DATABASE_HOST` и `DATABASE_URL` процесс запускает PGlite, тот же postgres в WebAssembly.

## Требования

- Docker
- Docker Compose версии 2. Команда называется `docker compose`. Утилита `docker-compose` с дефисом не используется
- Node.js на хост ставить не нужно: зависимости ставятся внутри контейнера

## Запуск приложения

```bash
make prepare
make up
```

`make prepare` создаёт `.env` с параметрами PostgreSQL. В нём нет `DATABASE_URL`: эта переменная перекрывает остальные и уводила бы приложение на `localhost` внутри контейнера. `make up` тоже вызывает подготовку, если `.env` ещё нет, собирает образы и запускает Caddy, приложение и базу.

Откройте [https://localhost](https://localhost). `http://localhost` перенаправляется на HTTPS. Сертификат самоподписной, его выпускает Caddy.

## Тесты

```bash
make ci
```

Подготовка и тесты идут внутри Docker, в отдельном проекте Compose `blog-test` со своим томом базы. Записи в базе разработки от этого не меняются. Код завершения `make ci` равен коду тестов: упавший тест останавливает публикацию образа.

## Образ

Образ на Docker Hub: [`burning31burning31/javascript-fastify-blog`](https://hub.docker.com/r/burning31burning31/javascript-fastify-blog).

Workflow Push после успешных тестов публикует два тега одного образа: `latest` и полный SHA коммита. Тег-коммит и есть коммит, из которого собран образ. Digest тега совпадает со строкой в сводке этого запуска:

```bash
docker buildx imagetools inspect burning31burning31/javascript-fastify-blog:<полный SHA коммита>
```

## Requirement

- Docker и Docker Compose 2 — чтобы открыть блог на https://localhost
- NodeJS v26 — только для запуска без Docker

## Commands

Без Docker, с зависимостями на хосте:

```bash
make install
make dev
```

## Database

`make up` пишет `.env` для Docker Compose: хост `db`, пользователь `postgres`, пароль `password`. Файла `.env.example` для этого не копируйте: в нём задан `DATABASE_URL` на `localhost`, и он перекрывает остальные переменные.

Без `DATABASE_HOST` и `DATABASE_URL` приложение поднимает PGlite и пишет данные в `database/`. В Docker Compose этот каталог появляться не должен: данные лежат в томе PostgreSQL.

Чтобы говорить с PostgreSQL на хосте, а не в Compose, создайте `.env` из примера и поправьте адрес:

```bash
make prepare-env    # creates .env from .env.example
```

```dotenv
DATABASE_URL=postgres://postgres:postgres@localhost:5432/postgres

# instead of DATABASE_URL the parts can be given separately
DATABASE_NAME=postgres
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=postgres
DATABASE_PORT=5432
DATABASE_HOST=localhost
```

The dialect is the same either way, so schema (`db/schema/index.js`) and migrations (`db/migrations`) are single.

```bash
make test               # PGlite, in memory
pnpm run db:generate    # generate a migration from the schema
```

## Running an application with Postgres (production)

Set the connection variables, then run

```bash
make build # build assets
make start # Open in browser: http://localhost:8080
```

---

[![Hexlet Ltd. logo](https://raw.githubusercontent.com/Hexlet/assets/master/images/hexlet_logo128.png)](https://hexlet.io?utm_source=github&utm_medium=link&utm_campaign=js-fastify-blog)

This repository is created and maintained by the team and the community of Hexlet, an educational project. [Read more about Hexlet](https://hexlet.io?utm_source=github&utm_medium=link&utm_campaign=js-fastify-blog).
