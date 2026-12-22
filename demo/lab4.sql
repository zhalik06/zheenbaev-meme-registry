-- Лаба 4: транзакции и роли приложения.

-- 1. Запоминаем количество репостов до начала транзакции.
SELECT count(*) AS reposts_before
FROM reposts
WHERE meme_id = 1;

-- 2. Транзакция завершается ошибкой на второй вставке.
BEGIN;

INSERT INTO reposts (meme_id, platform)
VALUES (1, 'instagram');

INSERT INTO reposts (meme_id, platform)
VALUES (1, 'invalid_platform');

COMMIT;
-- expect: error check

-- 3. Проверяем, что количество репостов не изменилось.
SELECT count(*)
FROM reposts
WHERE meme_id = 1;
-- expect: same 1

-- 4. Проверяем, что app_reader может читать представления.
SET ROLE app_reader;

SELECT * FROM v_meme_cards LIMIT 1;

SELECT * FROM v_meme_engagement LIMIT 1;

RESET ROLE;

-- 5. Проверяем, что app_reader не может изменять данные.
SET ROLE app_reader;

INSERT INTO memes (title, author_id)
VALUES ('forbidden_reader_insert', 1);
-- expect: error

RESET ROLE;

-- 6. Проверяем, что app_writer может вызывать бизнес-функцию.
SET ROLE app_writer;

SELECT register_repost(1, 'instagram');

RESET ROLE;

-- 7. Проверяем, что app_writer не может напрямую изменять таблицы.
SET ROLE app_writer;

UPDATE memes
SET title = 'forbidden_writer_update'
WHERE id = 1;
-- expect: error

RESET ROLE;