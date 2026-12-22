-- Лаба 5: проверка производительности запросов.

-- Временно удаляем индексы для замера планов до их создания.
DROP INDEX IF EXISTS memes_viral_idx;
DROP INDEX IF EXISTS memes_created_at_idx;
DROP INDEX IF EXISTS memes_author_viral_idx;
DROP INDEX IF EXISTS memes_viral_popular_idx;
DROP INDEX IF EXISTS memes_author_covering_idx;

-- 1. Поиск популярных мемов.
-- До индекса: ожидается Seq Scan.
EXPLAIN ANALYZE
SELECT id, title, viral_index
FROM memes
WHERE viral_index >= 990
ORDER BY viral_index DESC;
-- expect: plan seq

-- 2. Поиск мемов за определённый период.
-- До индекса: ожидается Seq Scan.
EXPLAIN ANALYZE
SELECT id, title, created_at
FROM memes
WHERE created_at >= TIMESTAMPTZ '2026-10-01'
  AND created_at < TIMESTAMPTZ '2026-10-02'
ORDER BY created_at;
-- expect: plan seq

-- 3. Поиск популярных мемов конкретного автора.
-- До индекса: ожидается Seq Scan.
EXPLAIN ANALYZE
SELECT id, title, viral_index
FROM memes
WHERE author_id = 5
  AND viral_index >= 990
ORDER BY viral_index DESC;
-- expect: plan seq

-- Создаём индексы повторно для проверки планов после.
CREATE INDEX memes_viral_idx
ON memes (viral_index DESC);

CREATE INDEX memes_created_at_idx
ON memes (created_at);

CREATE INDEX memes_author_viral_idx
ON memes (author_id, viral_index DESC);

-- Возвращаем индексы для дополнительных заданий.
CREATE INDEX memes_viral_popular_idx
ON memes (viral_index DESC)
WHERE viral_index >= 990;

CREATE INDEX memes_author_covering_idx
ON memes (author_id)
INCLUDE (id, title, viral_index);

ANALYZE memes;

-- 4. Те же запросы после создания индексов.
EXPLAIN ANALYZE
SELECT id, title, viral_index
FROM memes
WHERE viral_index >= 990
ORDER BY viral_index DESC;
-- expect: plan index

EXPLAIN ANALYZE
SELECT id, title, created_at
FROM memes
WHERE created_at >= TIMESTAMPTZ '2026-10-01'
  AND created_at < TIMESTAMPTZ '2026-10-02'
ORDER BY created_at;
-- expect: plan index

EXPLAIN ANALYZE
SELECT id, title, viral_index
FROM memes
WHERE author_id = 5
  AND viral_index >= 990
ORDER BY viral_index DESC;
-- expect: plan index

-- 5. Случай, когда индекс не используется.
EXPLAIN ANALYZE
SELECT id, title
FROM memes
WHERE title LIKE '%meme%';
-- expect: plan seq

-- 6. Размер таблицы и индексов.
SELECT
    pg_size_pretty(pg_relation_size('memes')) AS table_size,
    pg_size_pretty(pg_indexes_size('memes')) AS indexes_size,
    pg_size_pretty(pg_total_relation_size('memes')) AS total_size;


    -- 7. Полнотекстовый поиск с использованием GIN-индекса.
EXPLAIN ANALYZE
SELECT id, title
FROM memes
WHERE to_tsvector('russian', title || ' ' || COALESCE(description, ''))
      @@ plainto_tsquery('russian', 'Monday');
-- expect: plan index


-- 8. Проверка покрывающего индекса (Index Only Scan).
EXPLAIN ANALYZE
SELECT id, title, viral_index
FROM memes
WHERE author_id = 5;
-- expect: plan only