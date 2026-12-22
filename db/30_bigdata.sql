-- Лаба 5: генерация 100 000 мемов.

SELECT setseed(0.5);

BEGIN;

-- Временно отключаем только пользовательские триггеры таблицы memes.
ALTER TABLE memes DISABLE TRIGGER trg_memes_audit;
ALTER TABLE memes DISABLE TRIGGER trg_memes_updated_at;

-- Добавляем недостающие мемы до 100 000.
INSERT INTO memes (
    title,
    description,
    media_url,
    author_id,
    template_id,
    viral_index,
    created_at
)
SELECT
    'Generated meme ' || g,
    'Описание сгенерированного мема ' || g,
    'https://example.com/memes/' || g || '.jpg',
    1 + ((g - 1) % 10),
    1 + ((g - 1) % 10),
    (random() * 1000)::integer,
    CURRENT_TIMESTAMP - random() * interval '365 days'
FROM generate_series(
    (SELECT COALESCE(MAX(id), 0) + 1 FROM memes),
    100000
) AS g
WHERE (SELECT COUNT(*) FROM memes) < 100000;

-- Включаем триггеры обратно.
ALTER TABLE memes ENABLE TRIGGER trg_memes_audit;
ALTER TABLE memes ENABLE TRIGGER trg_memes_updated_at;

COMMIT;

-- Обновляем статистику таблицы.
VACUUM ANALYZE memes;