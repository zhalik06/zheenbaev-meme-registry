-- Лаба 5: индексы для ускорения запросов.

-- Индекс для поиска популярных мемов.
CREATE INDEX memes_viral_idx
ON memes (viral_index DESC);

-- Индекс для поиска мемов за период.
CREATE INDEX memes_created_at_idx
ON memes (created_at);

-- Составной индекс для поиска мемов автора по популярности.
CREATE INDEX memes_author_viral_idx
ON memes (author_id, viral_index DESC);

-- Индексы для внешних ключей.
CREATE INDEX memes_template_idx
ON memes (template_id);

CREATE INDEX reposts_meme_idx
ON reposts (meme_id);

CREATE INDEX reactions_meme_idx
ON reactions (meme_id);

CREATE INDEX meme_tags_tag_idx
ON meme_tags (tag_id);

-- Обновляем статистику после создания индексов.
ANALYZE memes;
ANALYZE reposts;
ANALYZE reactions;
ANALYZE meme_tags;

-- Частичный индекс для популярных мемов.
CREATE INDEX memes_viral_popular_idx
ON memes (viral_index DESC)
WHERE viral_index >= 990;

-- Покрывающий индекс для поиска мемов по автору.
CREATE INDEX memes_author_covering_idx
ON memes (author_id)
INCLUDE (id, title, viral_index);

-- GIN-индекс для полнотекстового поиска по русскому тексту мемов.
CREATE INDEX memes_search_gin_idx
ON memes
USING GIN (to_tsvector('russian', title || ' ' || COALESCE(description, '')));