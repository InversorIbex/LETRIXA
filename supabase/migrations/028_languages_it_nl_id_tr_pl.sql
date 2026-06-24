-- Migration 028: ampliar el CHECK de game_rooms.language a los 12 idiomas de la app.
-- La migración 005 dejó fuera 'it' (añadido después) y ahora añadimos también
-- 'nl', 'id', 'tr', 'pl'. Sin esto, crear salas multijugador en esos idiomas
-- falla con error de constraint. Los duelos y ligas privadas no tienen CHECK de
-- idioma propio, así que con esto basta para todo el flujo en vivo.

ALTER TABLE game_rooms
  DROP CONSTRAINT IF EXISTS game_rooms_language_check;

ALTER TABLE game_rooms
  ADD CONSTRAINT game_rooms_language_check
  CHECK (language IN (
    'es',
    'en', 'en_US', 'en_GB',
    'fr',
    'de',
    'it',
    'pt_BR', 'pt_PT',
    'nl',
    'id',
    'tr',
    'pl'
  ));
