-- ============================================================================
-- 043 — Avatar en el perfil público (para la lista de amigos)
-- ----------------------------------------------------------------------------
-- Hasta ahora el avatar solo vivía en local (SharedPreferences) y por-sesión en
-- room_players/matchmaking. La lista de amigos, en cambio, se sirve desde
-- public_players (la identidad duradera), que no tenía avatar: por eso la
-- tarjeta del amigo solo podía enseñar el emoji de liga.
--
-- Guardamos aquí el avatar del jugador. Lo refrescan register-free-player (al
-- crear la cuenta) y update-player-activity (el latido de presencia), así que se
-- mantiene al día sin trabajo extra. El valor puede ser la ruta de asset que usa
-- la app ('assets/images/avatars/Avatar_1.webp') o la forma corta 'Avatar_1'
-- (matchmaking); el cliente normaliza ambas al pintar.
-- ============================================================================

ALTER TABLE public.public_players
  ADD COLUMN IF NOT EXISTS avatar TEXT NOT NULL DEFAULT 'Avatar_1';

-- ----------------------------------------------------------------------------
-- list_friends: ahora incluye el avatar. Misma consulta y orden que en 037;
-- solo se añade la columna.
--
-- Hay que DROP + CREATE (no CREATE OR REPLACE): añadir una columna al RETURNS
-- TABLE cambia el tipo de fila de los parámetros OUT, y Postgres no permite
-- cambiar el tipo de retorno de una función existente con REPLACE (42P13).
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.list_friends(UUID);

CREATE OR REPLACE FUNCTION public.list_friends(p_player UUID)
RETURNS TABLE (
  friend_id      UUID,
  display_name   TEXT,
  avatar         TEXT,
  elo            INT,
  league         SMALLINT,
  language       TEXT,
  last_played_at TIMESTAMPTZ,
  friends_since  TIMESTAMPTZ
) AS $$
  SELECT pp.id,
         pp.display_name,
         pp.avatar,
         pp.elo,
         pp.current_league,
         pp.language,
         pp.last_played_at,
         f.created_at
    FROM public.friendships f
    JOIN public.public_players pp
      ON pp.id = CASE WHEN f.player_a = p_player THEN f.player_b ELSE f.player_a END
   WHERE f.player_a = p_player OR f.player_b = p_player
   ORDER BY pp.elo DESC, pp.display_name;
$$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp;

-- Permisos: igual que el resto de funciones de amigos, solo service_role.
REVOKE EXECUTE ON FUNCTION public.list_friends(UUID) FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.list_friends(UUID) TO service_role;
