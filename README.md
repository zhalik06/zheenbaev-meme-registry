# Реестр мемов

Тема №25: **Реестр мемов**. База данных хранит мемы, их авторов и шаблоны, а также теги, репосты и реакции. Эти данные нужны для каталогизации мемов и анализа их распространения.

| Пункт | Описание |
| --- | --- |
| Главная таблица | `memes` — мемы |
| Связь N:M | Мемы и теги через `meme_tags` |
| Бизнес-правило | Индекс вирусности мема автоматически пересчитывается на основе репостов и реакций. |
| СУБД | PostgreSQL 17 в Docker |

## Состав базы данных

- `authors` — авторы мемов.
- `templates` — шаблоны мемов.
- `memes` — мемы, их описания и ссылки на изображения.
- `tags` — теги для классификации мемов.
- `meme_tags` — связующая таблица мемов и тегов.
- `reposts` — репосты мемов на различных платформах.
- `reactions` — реакции на мемы.

В текущей версии репосты и реакции не привязаны к отдельным зарегистрированным пользователям.

## Задания курса

Правила курса, установка и порядок сдачи: [docs/README.md](docs/README.md).

| Лаба | Задание |
| --- | --- |
| 1. Модель данных и схема | [docs/lab-1.md](docs/lab-1.md) |
| 2. Запросы | [docs/lab-2.md](docs/lab-2.md) |
| 3. Логика в базе | [docs/lab-3.md](docs/lab-3.md) |
| 4. Транзакции и доступ | [docs/lab-4.md](docs/lab-4.md) |
| 5. Производительность | [docs/lab-5.md](docs/lab-5.md) |
| Витрина к защите | [docs/showcase.md](docs/showcase.md) |

## Как запустить

В PowerShell из папки проекта:

```powershell
Copy-Item .env.example .env  # если .env ещё не создан
docker compose up -d
```

При первом запуске скрипты из папки `db/` выполняются автоматически.

Проверка лабораторной №1:

```powershell
dbcheck --lab 1
dbcheck --lab 1 --fresh
```

Подключение к базе:

```powershell
docker compose exec db psql -U postgres -d app
```

Сценарий лабораторной можно запустить внутри `psql`:

```sql
\i /demo/lab1.sql
```

Если локальный порт 5432 занят другой программой, в `.env` можно указать свободный порт, например `DB_PORT=5433`.

**Внимание:** команда `docker compose down -v` удаляет Docker-том вместе со всеми данными PostgreSQL. Используйте её только тогда, когда готовы удалить данные и создать базу заново.

## ER-диаграмма

```mermaid
erDiagram
    authors ||--o{ memes : creates
    templates ||--o{ memes : uses
    memes ||--o{ reposts : has
    memes ||--o{ reactions : receives
    memes ||--o{ meme_tags : classified_by
    tags ||--o{ meme_tags : includes

    authors {
        int id PK
        text display_name
        text username UK
        text bio
        timestamptz created_at
    }

    templates {
        int id PK
        text name UK
        text description
        timestamptz created_at
    }

    memes {
        int id PK
        text title
        text description
        text media_url
        int author_id FK
        int template_id FK
        int viral_index
        timestamptz created_at
    }

    tags {
        int id PK
        text name UK
        text description
    }

    meme_tags {
        int meme_id PK, FK
        int tag_id PK, FK
    }

    reposts {
        int id PK
        int meme_id FK
        text platform
        timestamptz reposted_at
    }

    reactions {
        int id PK
        int meme_id FK
        text reaction_type
        timestamptz created_at
    }
```

Таблица `meme_tags` реализует связь N:M: один мем может иметь несколько тегов, а один тег может относиться к нескольким мемам. Составной первичный ключ `(meme_id, tag_id)` не допускает повторения одной пары.

## Ограничения целостности

| Ограничение | Таблица и колонки | Назначение |
| --- | --- | --- |
| `PRIMARY KEY` | Все таблицы | Уникальная идентификация строк |
| `FOREIGN KEY` | Все колонки со ссылками | Защита от ссылок на несуществующие записи |
| `UNIQUE` | `authors.username` | Уникальные имена пользователей |
| `UNIQUE` | `templates.name`, `tags.name` | Уникальные названия шаблонов и тегов |
| `CHECK` | `memes.viral_index >= 0` | Индекс вирусности не может быть отрицательным |
| `CHECK` | `memes.title` | Название не может быть пустым или состоять только из пробелов |
| `CHECK` | `reposts.platform`, `reactions.reaction_type` | Разрешены только заданные значения |
| `NOT NULL` | Обязательные поля таблиц | Запрет отсутствующих обязательных значений |

## Что сделано по лабораторным

| Лаба | Что сделано | Сценарий |
| --- | --- | --- |
| 1 | Созданы 7 таблиц, первичные и внешние ключи, ограничения; добавлены тестовые данные и проверки ошибок. | `demo/lab1.sql` |
| 2 | Добавлены 15 SQL-запросов: JOIN, GROUP BY, HAVING, LEFT JOIN, подзапросы, INSERT, UPDATE, DELETE, CTE, оконные функции и условные подсчёты. | `demo/lab2.sql` |
| 3 | Созданы два представления и материализованный отчёт, функции расчёта вирусности, регистрации репоста и поиска мемов; добавлены триггеры пересчёта индекса, обновления времени изменения и аудита. | `demo/lab3.sql` |
| 4 | Добавлены проверки отката транзакций и разграничения прав ролей `app_reader` и `app_writer`; воспроизведена гонка при регистрации репостов и добавлена защита через `SELECT FOR UPDATE`. | `demo/lab4.sql`, `demo/race.sql`, `demo/race_fixed.sql` |
| 5 | Добавлены 100 000 мемов, индексы для запросов и внешних ключей; проверены планы выполнения, полнотекстовый поиск и размеры таблицы и индексов. | `demo/lab5.sql` |


## Гонка

Для воспроизведения гонки используются два параллельных подключения к PostgreSQL:

1. В окне A начинается транзакция и регистрируется репост мема.
2. В окне B начинается другая транзакция и регистрируется ещё один репост того же мема.
3. Без защиты обе транзакции могут прочитать старое значение индекса вирусности и перезаписать результат друг друга.
4. В исправленном варианте функция `check_meme_activity_target()` выполняет `SELECT ... FOR UPDATE` для строки мема.

Блокировка строки заставляет вторую транзакцию дождаться завершения первой. После этого она продолжает работу с актуальными данными. Поэтому индекс вирусности соответствует фактическому количеству репостов и реакций.


## Резервное копирование и восстановление

Создание резервной копии базы данных:

```powershell
docker compose exec db pg_dump -U postgres -d app -Fc -f /tmp/app_backup.dump
docker compose cp db:/tmp/app_backup.dump .\backups\app_backup.dump
```

Восстановление резервной копии в отдельную чистую базу данных:

```powershell
docker compose exec db createdb -U postgres app_restore_test
docker compose exec db pg_restore -U postgres -d app_restore_test /tmp/app_backup.dump
```

Проверка количества мемов в восстановленной базе:

```powershell
docker compose exec db psql -U postgres -d app_restore_test -c "SELECT count(*) FROM memes;"
```


## Производительность

Для проверки производительности использовались запросы к таблице `memes`, содержащей 100 000 записей. Сравнение проводилось с помощью `EXPLAIN ANALYZE`.

### Время выполнения запросов

| Запрос | До индекса (Seq Scan) | После индекса (Bitmap Index Scan) |
|---|---:|---:|
| Поиск популярных мемов | 27.972 мс | 2.406 мс |
| Поиск мемов за 1 октября 2026 года | 23.461 мс | 0.771 мс |
| Поиск популярных мемов автора №5 | 22.910 мс | 0.346 мс |

После создания индексов PostgreSQL использует `Bitmap Index Scan`, что сокращает время выполнения запросов.

### Размер таблицы и индексов

Размеры получены с помощью функций `pg_size_pretty`, `pg_relation_size`, `pg_indexes_size` и `pg_total_relation_size`.

| Объект | Размер |
|---|---:|
| Таблица `memes` | 18 MB |
| Индексы таблицы `memes` | 18 MB |
| Общий размер | 36 MB |

### Случай, когда индекс не используется

Для запроса `WHERE title LIKE '%meme%'` PostgreSQL использует `Seq Scan`. Обычный B-tree индекс не подходит для поиска по шаблону с символом `%` в начале строки, поэтому последовательное сканирование оказывается подходящим планом.