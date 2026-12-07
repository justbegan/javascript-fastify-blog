# Образ для разработки. Код в него не копируется: docker-compose.override.yml
# монтирует каталог проекта в /app, а зависимости ставятся уже в контейнере.
FROM node:26

# corepack из образов Node 26 убран, поэтому pnpm ставится напрямую. Версия
# берётся из поля packageManager, чтобы образ и разработка совпадали.
RUN npm install -g pnpm@12.6.0

WORKDIR /app
