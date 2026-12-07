prepare: .env

up: prepare
	docker compose up -d --build

setup: install build

install:
	pnpm install

build:
	pnpm run build

prepare-env:
	cp -n .env.example .env

# .env не копируется из .env.example: там DATABASE_URL указывает на localhost
# и перекрывает DATABASE_HOST, из-за чего контейнер не идёт в сервис db.
.env:
	printf '%s\n' \
		'DATABASE_HOST=db' \
		'DATABASE_NAME=postgres' \
		'DATABASE_USERNAME=postgres' \
		'DATABASE_PASSWORD=password' > $@

start:
	NODE_ENV=production pnpm run start

dev:
	pnpm exec concurrently "make start-frontend" "make start-backend"

start-backend:
	pnpm run start --watch --verbose-watch --ignore-watch='node_modules .git dist database'

start-frontend:
	pnpm exec vite build --watch

lint:
	pnpm --silent run lint
	pnpm --silent run format:check

lint-fix:
	pnpm --silent run lint:fix

test:
	NODE_ENV=test pnpm --silent test

ci: .env
	docker compose -p blog-test -f docker-compose.yml up --build --abort-on-container-exit --exit-code-from app; \
	status=$$?; \
	docker compose -p blog-test -f docker-compose.yml down -v; \
	exit $$status
