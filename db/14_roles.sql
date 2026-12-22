-- Лаба 4: роли приложения.

\getenv reader_password APP_READER_PASSWORD
\getenv writer_password APP_WRITER_PASSWORD

CREATE ROLE app_reader LOGIN PASSWORD :'reader_password';
CREATE ROLE app_writer LOGIN PASSWORD :'writer_password';

-- Убираем доступ к функциям по умолчанию для всех пользователей.
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA public FROM PUBLIC;

-- Роль читателя может читать только представления.
GRANT USAGE ON SCHEMA public TO app_reader;
GRANT SELECT ON v_meme_cards, v_meme_engagement TO app_reader;

-- Роль писателя может вызывать бизнес-функцию.
GRANT USAGE ON SCHEMA public TO app_writer;

GRANT EXECUTE ON FUNCTION register_repost(integer, text) TO app_writer;