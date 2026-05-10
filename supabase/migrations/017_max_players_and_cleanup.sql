-- ============================================================================
-- 017 — max_players por sala + limpieza de jugadores free inactivos
--
-- 1. Añade game_rooms.max_players (default 4) y un trigger que rechaza
--    inserts en room_players cuando la sala está llena.
-- 2. Función cleanup_inactive_free_players para borrar cuentas free que
--    no han jugado en N días. Útil para purgar instalaciones abandonadas
--    en dispositivos con device_id inestable (Android sin ANDROID_ID
--    persistente, etc.).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Columna max_players + trigger de capacidad
-- ----------------------------------------------------------------------------
ALTER TABLE game_rooms
  ADD COLUMN IF NOT EXISTS max_players INT NOT NULL DEFAULT 4;

ALTER TABLE game_rooms
  ADD CONSTRAINT game_rooms_max_players_range
    CHECK (max_players BETWEEN 2 AND 16);

-- Trigger que rechaza inserts cuando la sala ya está llena.
CREATE OR REPLACE FUNCTION enforce_room_capacity()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
  current_count INT;
  cap           INT;
BEGIN
  SELECT max_players INTO cap
  FROM   game_rooms
  WHERE  code = NEW.room_code;

  IF cap IS NULL THEN
    -- Sala no encontrada — dejar que la FK lance el error original
    RETURN NEW;
  END IF;

  SELECT count(*) INTO current_count
  FROM   room_players
  WHERE  room_code = NEW.room_code;

  IF current_count >= cap THEN
    RAISE EXCEPTION 'room_full' USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS room_players_capacity_check ON room_players;
CREATE TRIGGER room_players_capacity_check
  BEFORE INSERT ON room_players
  FOR EACH ROW EXECUTE FUNCTION enforce_room_capacity();

-- ----------------------------------------------------------------------------
-- 2. Limpieza de jugadores free inactivos
-- Borra del schema todos los rastros (public_players + cascadas).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION cleanup_inactive_free_players(p_days INT DEFAULT 90)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
  affected INT;
BEGIN
  WITH deleted AS (
    DELETE FROM public_players
    WHERE  account_type = 'free'
      AND  (last_played_at IS NULL OR last_played_at < NOW() - (p_days || ' days')::INTERVAL)
    RETURNING id
  )
  SELECT count(*) INTO affected FROM deleted;

  RETURN COALESCE(affected, 0);
END;
$$;

-- ----------------------------------------------------------------------------
-- 3. Limpieza agresiva de salas — versión SQL del _cleanupOldRooms del cliente.
-- Borra game_rooms 'finished' o más viejas de N horas.
-- room_players y player_words caen por ON DELETE CASCADE de la FK.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION cleanup_old_game_rooms(p_hours INT DEFAULT 24)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
  affected INT;
BEGIN
  WITH deleted AS (
    DELETE FROM game_rooms
    WHERE  status = 'finished'
       OR  created_at < NOW() - (p_hours || ' hours')::INTERVAL
    RETURNING code
  )
  SELECT count(*) INTO affected FROM deleted;

  RETURN COALESCE(affected, 0);
END;
$$;

-- ----------------------------------------------------------------------------
-- Programación recomendada (cuando pg_cron esté disponible):
--
-- SELECT cron.schedule(
--   'cleanup-rooms-hourly',
--   '0 * * * *',
--   $$ SELECT cleanup_old_game_rooms(24) $$
-- );
-- SELECT cron.schedule(
--   'cleanup-inactive-players-daily',
--   '0 3 * * *',
--   $$ SELECT cleanup_inactive_free_players(90) $$
-- );
-- ----------------------------------------------------------------------------
