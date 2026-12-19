# Матрица благополучия

Docker Compose-конфигурация для переноса работающего сервиса
`family-wellbeing-matrix` на другую Linux-машину.

## Требования

- Docker Engine с поддержкой Compose v2
- архитектура `linux/amd64`
- доступ к Docker Hub

## Запуск

```bash
./scripts/create-env.sh
```

Отредактируйте `.env`: как минимум задайте внешний адрес в `APP_BASE_URL`,
email администратора и сохраните выведенный начальный пароль. Затем запустите:

```bash
docker compose config --quiet
docker compose build --pull
docker compose up -d
docker compose ps
```

Приложение будет доступно на `http://localhost:3000` (порт меняется через
`APP_PORT`). PostgreSQL доступен только контейнеру приложения и не публикуется
на хост.

Просмотр логов:

```bash
docker compose logs -f app
```

Остановка без удаления данных:

```bash
docker compose down
```

Удаление вместе с базой данных:

```bash
docker compose down --volumes
```

## Резервное копирование базы

Создать дамп:

```bash
docker compose exec -T db sh -c \
  'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB"' > wellbeing.sql
```

Восстановить дамп в пустую базу:

```bash
docker compose exec -T db sh -c \
  'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < wellbeing.sql
```

## Что удалось восстановить с исходного сервера

На исходном сервере нет Git-репозитория и исходных `.ts`/`.tsx` файлов.
Запущенный контейнер содержит только production-сборку Next.js
`.next/standalone`, полученную из публичного образа `avoidd/opros`.

Поэтому `Dockerfile` воспроизводимо собирает локальный образ поверх точного
digest текущего production-образа. Это переносит и запускает приложение, но не
восстанавливает утраченные исходники TypeScript/React. Для разработки нужен
исходный репозиторий автора образа.

Digest приложения и PostgreSQL закреплены в `compose.yaml`. Их можно явно
переопределить через `APP_IMAGE` и `POSTGRES_IMAGE` после проверки обновления.

## Безопасность

- `.env` исключён из Git.
- Не используйте учётные данные со старого сервера: они присутствовали в
  shell history и должны считаться скомпрометированными.
- Не публикуйте порт PostgreSQL в интернет.
- После первого входа смените пароль администратора.
