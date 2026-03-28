-- Migration 006: Esquema profesional para usuarios PREMIUM de LETRIXA
-- Basado en el análisis de stats_service.dart, achievement_service.dart y daily_challenge_service.dart
--
-- Orden: CREATE INDEX → funciones → ALTER TABLE profiles → CREATE TABLE → más índices → RLS

-- ============================================================================
-- 2.1 — Índices en tablas de multijugador para que los DELETE sean rápidos
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_game_rooms_created_at   ON game_rooms(created_at);
CREATE INDEX IF NOT EXISTS idx_game_rounds_started_at  ON game_rounds(started_at);
CREATE INDEX IF NOT EXISTS idx_room_players_joined_at  ON room_players(joined_at);
CREATE INDEX IF NOT EXISTS idx_game_results_created_at ON game_results(created_at);

-- ============================================================================
-- 2.1 — Función de limpieza automática (datos de multijugador > 24h)
-- ============================================================================

CREATE OR REPLACE FUNCTION cleanup_old_multiplayer_data()
RETURNS void AS $$
BEGIN
  -- El orden importa: primero las tablas hijas (FK), luego las padres
  DELETE FROM game_results
    WHERE created_at < NOW() - INTERVAL '24 hours';

  DELETE FROM room_players
    WHERE joined_at < NOW() - INTERVAL '24 hours';

  DELETE FROM game_rounds
    WHERE started_at < NOW() - INTERVAL '24 hours';

  DELETE FROM game_rooms
    WHERE created_at < NOW() - INTERVAL '24 hours';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Intentar programar limpieza horaria si pg_cron está habilitado.
-- Si no lo está, la función se llama desde Edge Function o manualmente.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    -- Eliminar el job si ya existe para evitar duplicados
    PERFORM cron.unschedule('cleanup-multiplayer');
    PERFORM cron.schedule(
      'cleanup-multiplayer',
      '0 * * * *',
      'SELECT cleanup_old_multiplayer_data()'
    );
  END IF;
EXCEPTION WHEN OTHERS THEN
  NULL; -- pg_cron no disponible, continuar sin error
END;
$$;

-- ============================================================================
-- 2.2 — Ampliar tabla `profiles` para usuarios PREMIUM
-- (La tabla tiene: id, name, avatar, country, total_points, wins,
--  created_at, updated_at — NO tocamos las columnas existentes)
-- ============================================================================

-- Cuenta premium
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS is_premium             BOOLEAN     DEFAULT FALSE;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS premium_purchased_at   TIMESTAMPTZ;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS premium_expires_at     TIMESTAMPTZ; -- purchased_at + 5 años
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS premium_transaction_id TEXT;        -- ID pago Google Play

-- Estadísticas globales (espejo de StatsService SharedPreferences)
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS total_words_found        INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS total_games_played       INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS multiplayer_wins         INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS multiplayer_games        INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS daily_challenge_streak   INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS daily_challenge_max_streak INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS daily_challenge_total    INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS achievement_points       INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS achievements_unlocked    INTEGER DEFAULT 0;

-- Estadísticas de práctica por tamaño de tablero (JSONB)
-- Ejemplo: {"4x4": {"gamesPlayed": 10, "totalWords": 150, "averageTime": 45}, ...}
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS practice_stats JSONB DEFAULT '{}';

-- Idioma preferido y metadatos de sincronización
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS language        TEXT        DEFAULT 'es';
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS last_sync_at    TIMESTAMPTZ;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS last_device_id  TEXT;

-- ============================================================================
-- 2.3 — Tabla `user_achievements` (solo PREMIUM)
-- Sincroniza el progreso de todos los logros en la nube
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_achievements (
  id             UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id        UUID        NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  achievement_id TEXT        NOT NULL,          -- Ej: 'word_collector_100'
  category       TEXT        NOT NULL,          -- 'words', 'social', 'dailyChallenge'
  current_value  INTEGER     DEFAULT 0,
  target_value   INTEGER     NOT NULL,
  is_unlocked    BOOLEAN     DEFAULT FALSE,
  unlocked_at    TIMESTAMPTZ,
  points         INTEGER     DEFAULT 0,
  created_at     TIMESTAMPTZ DEFAULT NOW(),
  updated_at     TIMESTAMPTZ DEFAULT NOW(),

  UNIQUE(user_id, achievement_id)
);

CREATE INDEX IF NOT EXISTS idx_user_achievements_user_id
  ON user_achievements(user_id);

CREATE INDEX IF NOT EXISTS idx_user_achievements_unlocked
  ON user_achievements(user_id, is_unlocked);

-- ============================================================================
-- 2.4 — Tabla `user_words_history` (solo PREMIUM)
-- Historial de palabras para calcular logros de palabras largas entre sesiones
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_words_history (
  id          UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id     UUID        NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  word        TEXT        NOT NULL,
  word_length INTEGER     GENERATED ALWAYS AS (length(word)) STORED,
  language    TEXT        NOT NULL DEFAULT 'es',
  game_mode   TEXT        NOT NULL, -- 'classic','infinite','explorer','multiplayer','daily'
  board_size  INTEGER,
  found_at    TIMESTAMPTZ DEFAULT NOW(),

  -- Evitar duplicados exactos en la misma marca de tiempo
  UNIQUE(user_id, word, found_at)
);

CREATE INDEX IF NOT EXISTS idx_user_words_user_id
  ON user_words_history(user_id);

CREATE INDEX IF NOT EXISTS idx_user_words_length
  ON user_words_history(user_id, word_length);

-- ============================================================================
-- 2.5 — Ajustes en `game_results`
-- (La tabla tiene: id, room_code, player_id, points, words_found,
--  longest_word, created_at — solo añadimos columnas nuevas)
-- ============================================================================

ALTER TABLE game_results ADD COLUMN IF NOT EXISTS player_name TEXT;
ALTER TABLE game_results ADD COLUMN IF NOT EXISTS won         BOOLEAN DEFAULT FALSE;

-- ============================================================================
-- 2.6 — Row Level Security (RLS)
--
-- NOTA: El proyecto usa IDs anónimos (no Supabase Auth). Estas políticas
-- funcionan cuando se configura el JWT personalizado con el claim
-- 'app.player_id', o cuando se llama a SET LOCAL "app.player_id" = '...'
-- desde una función con SECURITY DEFINER antes de las consultas.
-- Para el MVP, las políticas están definidas correctamente y se activarán
-- en cuanto se configure la autenticación apropiada.
-- ============================================================================

-- profiles
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can read own profile"   ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;

CREATE POLICY "Users can read own profile" ON profiles
  FOR SELECT USING (id = current_setting('app.player_id', TRUE)::uuid);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (id = current_setting('app.player_id', TRUE)::uuid);

CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (id = current_setting('app.player_id', TRUE)::uuid);

-- user_achievements
ALTER TABLE user_achievements ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage own achievements" ON user_achievements;

CREATE POLICY "Users can manage own achievements" ON user_achievements
  FOR ALL USING (user_id = current_setting('app.player_id', TRUE)::uuid);

-- user_words_history
ALTER TABLE user_words_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage own words" ON user_words_history;

CREATE POLICY "Users can manage own words" ON user_words_history
  FOR ALL USING (user_id = current_setting('app.player_id', TRUE)::uuid);
