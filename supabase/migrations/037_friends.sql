-- ============================================================================
-- 037 — Amigos
-- ----------------------------------------------------------------------------
-- Se añade a un amigo SOLO por enlace de invitación (no hay buscador de
-- usuarios): quien manda el enlace elige a quién se lo manda, y quien lo abre
-- ve claramente de quién viene y tiene que aceptar. Nadie puede aparecer en la
-- lista de otro sin haber hecho un gesto explícito.
--
-- La amistad es SIMÉTRICA y se guarda UNA vez: la fila se ordena (a < b) para
-- que "A es amigo de B" y "B es amigo de A" no puedan divergir nunca. Los dos
-- la ven porque la consulta busca en las dos columnas.
-- ============================================================================

-- ── Amistades ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.friendships (
  player_a   UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  player_b   UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (player_a, player_b),
  -- Orden canónico: garantiza una única fila por pareja (y de paso prohíbe ser
  -- amigo de uno mismo).
  CONSTRAINT friendships_canonical CHECK (player_a < player_b)
);

CREATE INDEX IF NOT EXISTS idx_friendships_b ON public.friendships(player_b);

ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;

-- ── Invitaciones de amistad ─────────────────────────────────────────────────
-- Un código por enlace. Reutilizable (el mismo enlace vale para varias
-- personas: es tu "enlace de amigo"), pero caduca: un enlace eterno filtrado en
-- un foro dentro de dos años seguiría dando acceso a tu lista.
CREATE TABLE IF NOT EXISTS public.friend_invites (
  code       TEXT PRIMARY KEY,
  inviter    UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '30 days',
  uses       INT NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_friend_invites_inviter
  ON public.friend_invites(inviter);

ALTER TABLE public.friend_invites ENABLE ROW LEVEL SECURITY;

-- ── Invitaciones a partida en tiempo real ───────────────────────────────────
-- Sin push (FCM no está montado): el que recibe las ve cuando abre la app o la
-- pantalla de amigos, que la sondea. Por eso caducan pronto — una invitación a
-- jugar "ahora" no tiene sentido media hora después.
CREATE TABLE IF NOT EXISTS public.game_invites (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_player UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  to_player   UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  room_code   TEXT NOT NULL,
  status      TEXT NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending', 'accepted', 'declined')),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at  TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '5 minutes'
);

CREATE INDEX IF NOT EXISTS idx_game_invites_to
  ON public.game_invites(to_player, status);

ALTER TABLE public.game_invites ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- Crear (o recuperar) el enlace de invitación de un jugador.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.friend_invite_code(p_player UUID)
RETURNS TEXT AS $$
DECLARE
  v_code TEXT;
BEGIN
  -- Higiene: purgar los caducados de todo el mundo (es barato y evita un cron).
  DELETE FROM public.friend_invites WHERE expires_at < NOW();

  SELECT code INTO v_code
    FROM public.friend_invites
   WHERE inviter = p_player
   LIMIT 1;

  IF v_code IS NOT NULL THEN
    RETURN v_code;
  END IF;

  -- 8 caracteres de base32 sin vocales: legible y sin palabras accidentales.
  LOOP
    v_code := (
      SELECT string_agg(
        substr('23456789BCDFGHJKLMNPQRSTVWXYZ',
               floor(random() * 29 + 1)::INT, 1), '')
      FROM generate_series(1, 8)
    );
    EXIT WHEN NOT EXISTS (
      SELECT 1 FROM public.friend_invites fi WHERE fi.code = v_code
    );
  END LOOP;

  INSERT INTO public.friend_invites (code, inviter) VALUES (v_code, p_player);
  RETURN v_code;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Aceptar una invitación. Devuelve los datos del nuevo amigo.
--
-- Idempotente: aceptar dos veces el mismo enlace no duplica ni falla, porque la
-- pareja tiene PK. Que la fila sea una sola (ordenada) es lo que garantiza que
-- la amistad aparezca en los DOS dispositivos sin más trabajo.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_friend_invite(p_player UUID, p_code TEXT)
RETURNS TABLE (
  friend_id    UUID,
  display_name TEXT,
  elo          INT,
  league       SMALLINT
) AS $$
DECLARE
  v_inviter UUID;
  v_a       UUID;
  v_b       UUID;
BEGIN
  SELECT inviter INTO v_inviter
    FROM public.friend_invites
   WHERE code = UPPER(p_code)
     AND expires_at > NOW();

  IF v_inviter IS NULL THEN
    RAISE EXCEPTION 'invite_not_found';
  END IF;
  IF v_inviter = p_player THEN
    RAISE EXCEPTION 'invite_self';
  END IF;

  v_a := LEAST(v_inviter, p_player);
  v_b := GREATEST(v_inviter, p_player);

  INSERT INTO public.friendships (player_a, player_b)
  VALUES (v_a, v_b)
  ON CONFLICT DO NOTHING;

  UPDATE public.friend_invites
     SET uses = uses + 1
   WHERE code = UPPER(p_code);

  RETURN QUERY
    SELECT pp.id, pp.display_name, pp.elo, pp.current_league
      FROM public.public_players pp
     WHERE pp.id = v_inviter;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Lista de amigos, ya ordenada por ELO: la lista Y el ranking de amigos son la
-- misma consulta, así que no hace falta una segunda.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.list_friends(p_player UUID)
RETURNS TABLE (
  friend_id      UUID,
  display_name   TEXT,
  elo            INT,
  league         SMALLINT,
  language       TEXT,
  last_played_at TIMESTAMPTZ,
  friends_since  TIMESTAMPTZ
) AS $$
  SELECT pp.id,
         pp.display_name,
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

-- ----------------------------------------------------------------------------
-- Borrar una amistad. La borran los dos a la vez, porque la fila es una.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.remove_friend(p_player UUID, p_friend UUID)
RETURNS VOID AS $$
  DELETE FROM public.friendships
   WHERE (player_a = LEAST(p_player, p_friend)
      AND player_b = GREATEST(p_player, p_friend));
$$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Invitar a un amigo a una sala en tiempo real.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.invite_friend_to_game(
  p_player UUID,
  p_friend UUID,
  p_room   TEXT
)
RETURNS UUID AS $$
DECLARE
  v_id UUID;
BEGIN
  -- Solo se puede invitar a un amigo: si no, esto sería un canal para molestar
  -- a desconocidos.
  IF NOT EXISTS (
    SELECT 1 FROM public.friendships
     WHERE player_a = LEAST(p_player, p_friend)
       AND player_b = GREATEST(p_player, p_friend)
  ) THEN
    RAISE EXCEPTION 'not_friends';
  END IF;

  DELETE FROM public.game_invites WHERE expires_at < NOW();

  INSERT INTO public.game_invites (from_player, to_player, room_code)
  VALUES (p_player, p_friend, p_room)
  RETURNING id INTO v_id;

  RETURN v_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Invitaciones a partida pendientes para un jugador (las sondea la app).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pending_game_invites(p_player UUID)
RETURNS TABLE (
  id           UUID,
  from_player  UUID,
  display_name TEXT,
  room_code    TEXT,
  created_at   TIMESTAMPTZ
) AS $$
  SELECT gi.id, gi.from_player, pp.display_name, gi.room_code, gi.created_at
    FROM public.game_invites gi
    JOIN public.public_players pp ON pp.id = gi.from_player
   WHERE gi.to_player = p_player
     AND gi.status = 'pending'
     AND gi.expires_at > NOW()
   ORDER BY gi.created_at DESC;
$$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp;

CREATE OR REPLACE FUNCTION public.answer_game_invite(
  p_player UUID,
  p_invite UUID,
  p_accept BOOLEAN
)
RETURNS TEXT AS $$
DECLARE
  v_room TEXT;
BEGIN
  UPDATE public.game_invites
     SET status = CASE WHEN p_accept THEN 'accepted' ELSE 'declined' END
   WHERE id = p_invite
     AND to_player = p_player
     AND status = 'pending'
     AND expires_at > NOW()
  RETURNING room_code INTO v_room;

  IF v_room IS NULL THEN
    RAISE EXCEPTION 'invite_not_found';
  END IF;
  RETURN v_room;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ── Permisos ────────────────────────────────────────────────────────────────
-- Todo pasa por la Edge Function `friends` (service_role): el cliente nunca
-- toca estas tablas directamente, igual que en el resto del backend.
REVOKE EXECUTE ON FUNCTION public.friend_invite_code(UUID)              FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.accept_friend_invite(UUID, TEXT)      FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.list_friends(UUID)                    FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.remove_friend(UUID, UUID)             FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.invite_friend_to_game(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.pending_game_invites(UUID)            FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.answer_game_invite(UUID, UUID, BOOLEAN) FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.friend_invite_code(UUID)              TO service_role;
GRANT EXECUTE ON FUNCTION public.accept_friend_invite(UUID, TEXT)      TO service_role;
GRANT EXECUTE ON FUNCTION public.list_friends(UUID)                    TO service_role;
GRANT EXECUTE ON FUNCTION public.remove_friend(UUID, UUID)             TO service_role;
GRANT EXECUTE ON FUNCTION public.invite_friend_to_game(UUID, UUID, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.pending_game_invites(UUID)            TO service_role;
GRANT EXECUTE ON FUNCTION public.answer_game_invite(UUID, UUID, BOOLEAN) TO service_role;
