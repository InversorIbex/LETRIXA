-- ============================================================
-- 022_duel_drop_board_words.sql — el rival valida con su dict local
-- ============================================================
-- El flujo original guardaba TODAS las palabras válidas del tablero en
-- `duels.board_words` para que el rival no ejecutara DFS y la puntuación
-- coincidiese al 100%. Problema: el creador tarda 10-25s calculándolas
-- (DFS exhaustivo sobre ~635k palabras en español) y se sube un payload
-- de 50-200KB a la BD.
--
-- Nueva decisión: el rival usa su DictionaryService local, igual que en
-- práctica/multijugador. Ambos móviles tienen la misma versión del
-- diccionario (cacheada y versionada), así que el conjunto de palabras
-- válidas es el mismo en la práctica.
--
-- Esta migración hace `board_words` nullable. Los duelos antiguos
-- mantienen su mapa precomputado (el rival se lo seguirá comiendo);
-- los nuevos llegan con NULL y el cliente cae a su dict local.
-- ============================================================

alter table public.duels
  alter column board_words drop not null;
