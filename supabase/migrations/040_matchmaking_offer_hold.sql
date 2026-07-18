-- ============================================================================
-- 040 — Ventana protegida para la oferta de formato cruzado
-- ----------------------------------------------------------------------------
-- BUG que arregla (visto en producción, 2 móviles reales):
--   A pide 6x6/1 y entra en cola. B pide 5x5/3 y entra después. A los pocos
--   segundos find_match le OFRECE A a B (status 'offer'), B lee el diálogo y
--   acepta... pero para entonces A ya está jugando contra un BOT. ¿Por qué?
--   Porque A nunca se enteró de que había una oferta viva sobre él: siguió su
--   propia cuenta atrás y, como entró ANTES, llegó a los 8 s (BOT_FALLBACK) de
--   la Edge Function primero. El servidor lo sacó de la cola y lo mandó con un
--   bot. Cuando B por fin aceptó, la fila de A ya no existía → 'gone' → B también
--   acabó con un bot. Dos humanos, cero partida.
--
-- ARREGLO — "reserva" (hold):
--   Cuando find_match le OFRECE A a B, estampa sobre la fila de A un hold de unos
--   segundos (mm_offer_hold_seconds). Mientras el hold está vivo:
--     • find_match, al responder a A, devuelve on_hold = TRUE. La Edge Function
--       ve ese flag y NO lo manda con un bot aunque haya pasado de los 8 s.
--     • find_match no vuelve a OFRECER a A a un tercero (no se ofrece al mismo
--       reservado a dos deciders a la vez).
--   Un MATCH EXACTO sí puede llevarse a A (un exacto es mejor que una oferta): si
--   eso pasa, B recibe 'gone' al aceptar y sigue buscando, que ya está resuelto.
--
-- AUTOCURACIÓN: si B no acepta, el hold caduca solo (mm_offer_hold_seconds) y A
-- retoma su curso normal, bot incluido. No hace falta que nadie "libere" nada.
--
-- CONCURRENCIA (N jugadores / ELO similar): el resto del emparejamiento no
-- cambia. Cada cliente sondea cada ~1,5 s; find_match empareja con el rival de
-- ELO más cercano dentro de la ventana (mm_elo_window), con bloqueo de la fila
-- propia primero + FOR UPDATE SKIP LOCKED sobre el rival (ver 033): 20 buscando
-- a la vez no crean salas huérfanas, y si todos tienen ELO parecido emparejan
-- por orden de llegada (enqueued_at), sin inanición. La oferta cruzada solo va
-- "hacia atrás" (enqueued_at < mío), una sola dirección → nunca hay intercambio
-- simétrico; con el hold, además, un reservado no se ofrece dos veces.
-- ============================================================================

-- Reserva sobre la fila del que espera: a quién se le ofreció y hasta cuándo.
ALTER TABLE public.matchmaking_queue
  ADD COLUMN IF NOT EXISTS offered_to      UUID;
ALTER TABLE public.matchmaking_queue
  ADD COLUMN IF NOT EXISTS offer_hold_until TIMESTAMPTZ;

-- Duración del hold. Algo MAYOR que la ventana de decisión del cliente (5 s) para
-- que un "sí" tardío + latencia de red siga cayendo dentro de la reserva.
CREATE OR REPLACE FUNCTION public.mm_offer_hold_seconds()
RETURNS INT AS $$
  SELECT 7;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- find_match con hold. Misma firma de ENTRADA que la 039, pero el RETURNS TABLE
-- gana una columna (on_hold) → hay que TIRAR la anterior (si no, PostgreSQL las
-- trata como sobrecargas y la Edge Function podría llamar a la vieja sin darse
-- cuenta; mismo motivo que en 035/039).
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT, UUID[]);

CREATE OR REPLACE FUNCTION public.find_match(
  p_player       UUID,
  p_language     TEXT,
  p_board_size   INT,
  p_rounds       INT,
  p_display_name TEXT,
  p_avatar       TEXT,
  p_exclude      UUID[] DEFAULT '{}'
)
RETURNS TABLE (
  status           TEXT,
  room_code        TEXT,
  is_host          BOOLEAN,
  opponent_id      UUID,
  opponent_name    TEXT,
  opponent_avatar  TEXT,
  opponent_elo     INT,
  waited_seconds   INT,
  offer_board_size INT,
  offer_rounds     INT,
  -- TRUE cuando hay una oferta viva sobre MI fila: alguien está decidiendo si se
  -- pasa a mi partida. La Edge Function no debe mandarme con un bot mientras.
  on_hold          BOOLEAN
) AS $$
DECLARE
  v_elo       INT;
  v_rounds    INT := LEAST(GREATEST(COALESCE(p_rounds, 5), 1), 5);
  v_exclude   UUID[] := COALESCE(p_exclude, '{}');
  v_mine      public.matchmaking_queue%ROWTYPE;
  v_rival     public.matchmaking_queue%ROWTYPE;
  v_offer     public.matchmaking_queue%ROWTYPE;
  v_waited    INT;
  v_window    INT;
  v_room      TEXT;
  v_opp_name  TEXT;
  v_opp_av    TEXT;
  v_on_hold   BOOLEAN;
BEGIN
  SELECT elo INTO v_elo FROM public.public_players WHERE id = p_player;
  IF v_elo IS NULL THEN
    RAISE EXCEPTION 'jugador % no existe', p_player;
  END IF;

  DELETE FROM public.matchmaking_queue
   WHERE enqueued_at < NOW() - INTERVAL '2 minutes';

  INSERT INTO public.matchmaking_queue AS q (
    player_id, language, board_size, total_rounds, elo, display_name, avatar
  )
  VALUES (p_player, p_language, p_board_size, v_rounds, v_elo, p_display_name, p_avatar)
  ON CONFLICT (player_id) DO UPDATE
     SET language     = EXCLUDED.language,
         board_size   = EXCLUDED.board_size,
         total_rounds = EXCLUDED.total_rounds,
         elo          = EXCLUDED.elo
   WHERE q.matched_room_code IS NULL;

  SELECT * INTO v_mine
    FROM public.matchmaking_queue
   WHERE player_id = p_player
     FOR UPDATE;

  -- ¿Nos ha emparejado ya el rival en SU llamada?
  IF v_mine.matched_room_code IS NOT NULL THEN
    SELECT pp.display_name, pp.elo INTO v_opp_name, v_elo
      FROM public.public_players pp WHERE pp.id = v_mine.matched_opponent;

    SELECT rp.player_avatar INTO v_opp_av
      FROM public.room_players rp
     WHERE rp.room_code = v_mine.matched_room_code
       AND rp.player_id::TEXT = v_mine.matched_opponent::TEXT;

    DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

    RETURN QUERY SELECT
      'matched'::TEXT, v_mine.matched_room_code, COALESCE(v_mine.matched_is_host, FALSE),
      v_mine.matched_opponent, COALESCE(v_opp_name, '—'), COALESCE(v_opp_av, 'Avatar_1'),
      v_elo, 0, NULL::INT, NULL::INT, FALSE;
    RETURN;
  END IF;

  v_waited := GREATEST(EXTRACT(EPOCH FROM (NOW() - v_mine.enqueued_at))::INT, 0);
  v_window := public.mm_elo_window(v_waited);

  -- 1) Rival EXACTO (idioma + tablero + rondas). Siempre tiene prioridad; puede
  --    llevarse incluso a alguien reservado para una oferta — un exacto es mejor,
  --    y el que decidía recibirá 'gone' al aceptar y seguirá buscando.
  SELECT * INTO v_rival
    FROM public.matchmaking_queue q
   WHERE q.player_id        <> p_player
     AND q.language          = p_language
     AND q.board_size        = p_board_size
     AND q.total_rounds      = v_rounds
     AND q.matched_room_code IS NULL
     AND ABS(q.elo - v_elo)  <= v_window
   ORDER BY ABS(q.elo - v_elo), q.enqueued_at
   LIMIT 1
     FOR UPDATE SKIP LOCKED;

  IF FOUND THEN
    v_room := public.mm_generate_room_code();

    INSERT INTO public.game_rooms (
      code, host_id, board_size, language, status, max_players, total_rounds, created_at
    ) VALUES (
      v_room, p_player::TEXT, p_board_size, p_language, 'waiting', 2, v_rounds, NOW()
    );

    INSERT INTO public.room_players (room_code, player_id, player_name, player_avatar, is_host)
    VALUES
      (v_room, p_player::TEXT,          p_display_name,       p_avatar,       TRUE),
      (v_room, v_rival.player_id::TEXT, v_rival.display_name, v_rival.avatar, FALSE);

    UPDATE public.matchmaking_queue
       SET matched_room_code = v_room,
           matched_opponent  = p_player,
           matched_is_host   = FALSE
     WHERE player_id = v_rival.player_id;

    DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

    RETURN QUERY SELECT
      'matched'::TEXT, v_room, TRUE,
      v_rival.player_id, v_rival.display_name, v_rival.avatar, v_rival.elo, v_waited,
      NULL::INT, NULL::INT, FALSE;
    RETURN;
  END IF;

  -- 2) Nadie en mi formato. ¿Hay alguien esperando en OTRO formato al que
  --    proponérselo? Solo a partir de mm_cross_offer_after_seconds, solo "hacia
  --    atrás" (el que llegó antes no cambia de formato) y solo si NO está ya
  --    reservado para otra decisión en curso.
  IF v_waited >= public.mm_cross_offer_after_seconds() THEN
    SELECT * INTO v_offer
      FROM public.matchmaking_queue q
     WHERE q.player_id        <> p_player
       AND q.language          = p_language
       AND q.matched_room_code IS NULL
       AND NOT (q.player_id = ANY (v_exclude))
       AND q.enqueued_at       < v_mine.enqueued_at
       AND ABS(q.elo - v_elo)  <= v_window
       AND (q.offer_hold_until IS NULL OR q.offer_hold_until < NOW())
     ORDER BY q.enqueued_at, ABS(q.elo - v_elo)
     LIMIT 1
       FOR UPDATE SKIP LOCKED;

    IF FOUND THEN
      -- Reservar al ofertado: mientras dure el hold no cae a bot ni se le ofrece
      -- a un tercero. Se autolibera al caducar.
      UPDATE public.matchmaking_queue
         SET offered_to       = p_player,
             offer_hold_until  = NOW() + (public.mm_offer_hold_seconds() || ' seconds')::INTERVAL
       WHERE player_id = v_offer.player_id;

      RETURN QUERY SELECT
        'offer'::TEXT, NULL::TEXT, NULL::BOOLEAN,
        v_offer.player_id, v_offer.display_name, v_offer.avatar, v_offer.elo,
        v_waited, v_offer.board_size, v_offer.total_rounds, FALSE;
      RETURN;
    END IF;
  END IF;

  -- 3) Sigo esperando. Si hay una oferta viva sobre MI fila, aviso con on_hold
  --    para que la Edge Function no me mande con un bot mientras me deciden.
  v_on_hold := (v_mine.offer_hold_until IS NOT NULL AND v_mine.offer_hold_until > NOW());

  RETURN QUERY SELECT
    'waiting'::TEXT, NULL::TEXT, NULL::BOOLEAN,
    NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, v_waited,
    NULL::INT, NULL::INT, v_on_hold;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Permisos: solo la Edge Function (service_role). La anon key va dentro del APK.
-- ----------------------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT, UUID[])
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT, UUID[])
  TO service_role;

REVOKE EXECUTE ON FUNCTION public.mm_offer_hold_seconds()
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.mm_offer_hold_seconds() TO service_role;

-- ----------------------------------------------------------------------------
-- accept_cross_format endurecido (mismo cuerpo que 039 + una guarda).
--
-- BUG que cierra: con tres humanos Z<A<B en formatos cruzados, A puede ser a la
-- vez DECISOR (le ofertan a Z) y OBJETIVO (B le oferta a A). Si los dos aceptan
-- con las ventanas solapadas, B empareja a A en la sala R1 y, acto seguido, la
-- aceptación de A montaba una SEGUNDA sala R2 con Z sin mirar su propia fila —
-- A acababa en dos salas y B esperando a un fantasma.
--
-- Arreglo: bloquear la fila del PROPIO aceptante y, si ya nos emparejaron por
-- otra vía (matched_room_code no nulo) o ya no estamos en cola, devolver 'gone'
-- en vez de crear nada. El siguiente sondeo de find_match recogerá la sala que
-- el otro ya montó. El bloqueo va sobre la fila propia PRIMERO y luego sobre la
-- del rival, igual que find_match, así que no hay ciclos de deadlock.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_cross_format(
  p_player       UUID,
  p_rival        UUID,
  p_display_name TEXT,
  p_avatar       TEXT
)
RETURNS TABLE (
  status          TEXT,
  room_code       TEXT,
  is_host         BOOLEAN,
  opponent_id     UUID,
  opponent_name   TEXT,
  opponent_avatar TEXT,
  opponent_elo    INT,
  board_size      INT,
  total_rounds    INT
) AS $$
DECLARE
  v_me    public.matchmaking_queue%ROWTYPE;
  v_rival public.matchmaking_queue%ROWTYPE;
  v_room  TEXT;
BEGIN
  IF p_player = p_rival THEN
    RAISE EXCEPTION 'rival invalido: % es el propio jugador', p_rival;
  END IF;

  -- Fila propia PRIMERO. Si ya nos emparejaron (o ya no estamos en cola), no
  -- montamos una segunda sala: devolvemos 'gone' y que find_match recoja la sala
  -- que el otro ya creó.
  SELECT * INTO v_me
    FROM public.matchmaking_queue q
   WHERE q.player_id = p_player
     FOR UPDATE;

  IF NOT FOUND OR v_me.matched_room_code IS NOT NULL THEN
    RETURN QUERY SELECT
      'gone'::TEXT, NULL::TEXT, NULL::BOOLEAN,
      NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, NULL::INT, NULL::INT;
    RETURN;
  END IF;

  -- Bloqueo real (sin SKIP LOCKED): si otro emparejador está tocando la fila del
  -- rival, esperamos y leemos el resultado en vez de decir "ya no está".
  SELECT * INTO v_rival
    FROM public.matchmaking_queue q
   WHERE q.player_id = p_rival
     FOR UPDATE;

  IF NOT FOUND OR v_rival.matched_room_code IS NOT NULL THEN
    RETURN QUERY SELECT
      'gone'::TEXT, NULL::TEXT, NULL::BOOLEAN,
      NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, NULL::INT, NULL::INT;
    RETURN;
  END IF;

  v_room := public.mm_generate_room_code();

  -- El formato es el DEL RIVAL: es lo que ha aceptado quien acepta.
  INSERT INTO public.game_rooms (
    code, host_id, board_size, language, status, max_players, total_rounds, created_at
  ) VALUES (
    v_room, p_player::TEXT, v_rival.board_size, v_rival.language,
    'waiting', 2, v_rival.total_rounds, NOW()
  );

  INSERT INTO public.room_players (room_code, player_id, player_name, player_avatar, is_host)
  VALUES
    (v_room, p_player::TEXT,          p_display_name,       p_avatar,       TRUE),
    (v_room, v_rival.player_id::TEXT, v_rival.display_name, v_rival.avatar, FALSE);

  UPDATE public.matchmaking_queue
     SET matched_room_code = v_room,
         matched_opponent  = p_player,
         matched_is_host   = FALSE
   WHERE player_id = v_rival.player_id;

  DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

  RETURN QUERY SELECT
    'matched'::TEXT, v_room, TRUE,
    v_rival.player_id, v_rival.display_name, v_rival.avatar, v_rival.elo,
    v_rival.board_size, v_rival.total_rounds;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE EXECUTE ON FUNCTION public.accept_cross_format(UUID, UUID, TEXT, TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.accept_cross_format(UUID, UUID, TEXT, TEXT)
  TO service_role;
