// Prueba de la migración 046: jugadores de relleno ("ghosts") en los rankings.
//
// Lo que se verifica:
//   1. El alta crea el número pedido POR IDIOMA, con los nombres del roster de
//      1v1, y enlaza cada bot con su identidad pública.
//   2. Es idempotente (reaplicar no duplica) y ampliable (subir el número añade
//      los que faltan sin tocar los que ya estaban).
//   3. El tick suma puntos del ranking global y aparece en la vista.
//   4. El reto diario suma UNA vez al día por muchos pases que haya.
//   5. El ELO se mueve en los dos sentidos y NUNCA se escapa (techo por nivel),
//      con la liga siguiéndolo.
//   6. La limpieza de inactivos no se lleva a los ghosts ni con meses de
//      abandono, y `anon` no puede ejecutar nada de esto.
import EmbeddedPostgres from 'embedded-postgres';
import { readFileSync } from 'fs';

const MIG = '/mnt/c/Users/manul/Documents/_proyectos_personales/Letrixa/LETRIXA/supabase/migrations';

const pg = new EmbeddedPostgres({
  // Igual que en los otros tests: en WSL hay que sacar PGDATA de /mnt/c.
  databaseDir: process.env.PGDATA_GHOST_DIR ?? './pgdata-ghosts',
  user: 'postgres',
  password: 'postgres',
  port: 54996,
  persistent: false,
});

let failures = 0;
const ok  = (m) => console.log(`✅ ${m}`);
const bad = (m) => { failures++; console.log(`❌ ${m}`); };
const eq  = (actual, expected, m) =>
  String(actual) === String(expected) ? ok(m) : bad(`${m} (esperado ${expected}, obtenido ${actual})`);
const assert = (cond, m) => cond ? ok(m) : bad(m);

await pg.initialise();
await pg.start();
await pg.createDatabase('letrixa');
const db = pg.getPgClient('letrixa');
await db.connect();

try {
  // ── Esquema previo, copiado de las migraciones ya en producción ────────────
  await db.query(`
    CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;

    -- public_players (009 + 032 + 036 + 043)
    CREATE TABLE public_players (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      display_name TEXT NOT NULL UNIQUE,
      account_type TEXT NOT NULL DEFAULT 'free'
        CHECK (account_type IN ('free', 'premium')),
      device_id TEXT,
      avatar TEXT NOT NULL DEFAULT 'Avatar_1',
      language TEXT NOT NULL DEFAULT 'es',
      last_played_at TIMESTAMPTZ DEFAULT NOW(),
      global_score BIGINT DEFAULT 0,
      season_score BIGINT DEFAULT 0,
      current_league SMALLINT DEFAULT 1,
      elo INT NOT NULL DEFAULT 1000,
      elo_matches INT NOT NULL DEFAULT 0,
      elo_peak INT NOT NULL DEFAULT 1000,
      created_at TIMESTAMPTZ DEFAULT NOW()
    );

    -- bot_profiles (033)
    CREATE TABLE bot_profiles (
      id TEXT PRIMARY KEY,
      language TEXT NOT NULL,
      display_name TEXT NOT NULL,
      avatar TEXT NOT NULL,
      level TEXT NOT NULL CHECK (level IN ('easy','medium','hard','expert'))
    );

    -- seasons + league_history (013)
    CREATE TABLE seasons (
      id SERIAL PRIMARY KEY,
      name TEXT NOT NULL,
      started_at DATE NOT NULL,
      ends_at DATE NOT NULL,
      is_active BOOLEAN DEFAULT TRUE,
      created_at TIMESTAMPTZ DEFAULT NOW()
    );
    CREATE TABLE league_history (
      id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
      player_id UUID NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
      season_id INT NOT NULL REFERENCES seasons(id),
      final_league SMALLINT NOT NULL,
      final_rank INT,
      badge TEXT,
      season_score BIGINT DEFAULT 0,
      created_at TIMESTAMPTZ DEFAULT NOW(),
      UNIQUE(player_id, season_id)
    );

    -- daily_scores + update_updated_at (011)
    CREATE FUNCTION update_updated_at() RETURNS TRIGGER AS $$
    BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
    $$ LANGUAGE plpgsql;

    CREATE TABLE daily_scores (
      id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
      player_id UUID NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
      date DATE NOT NULL DEFAULT CURRENT_DATE,
      language TEXT NOT NULL DEFAULT 'es',
      challenge_pts INTEGER DEFAULT 0,
      challenge_attempt SMALLINT,
      challenge_time_s INTEGER,
      solo_pts INTEGER DEFAULT 0,
      multi_pts INTEGER DEFAULT 0,
      multi_wins SMALLINT DEFAULT 0,
      total_pts INTEGER GENERATED ALWAYS AS
        (COALESCE(challenge_pts,0) + COALESCE(solo_pts,0) + COALESCE(multi_pts,0)) STORED,
      created_at TIMESTAMPTZ DEFAULT NOW(),
      updated_at TIMESTAMPTZ DEFAULT NOW(),
      UNIQUE(player_id, date, language)
    );

    -- increment_player_scores (011)
    CREATE FUNCTION increment_player_scores(p_player_id UUID, p_delta BIGINT)
    RETURNS VOID AS $$
    BEGIN
      UPDATE public_players
         SET global_score = global_score + p_delta,
             season_score = season_score + p_delta
       WHERE id = p_player_id;
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    -- get_league_floor (024)
    CREATE FUNCTION get_league_floor(p_league SMALLINT) RETURNS BIGINT AS $$
    BEGIN
      RETURN CASE p_league
        WHEN 6 THEN 50000 WHEN 5 THEN 20000 WHEN 4 THEN 8000
        WHEN 3 THEN 3000  WHEN 2 THEN 800   ELSE 0 END;
    END;
    $$ LANGUAGE plpgsql IMMUTABLE;

    -- elo_floor (032) + liga derivada del ELO (036)
    CREATE FUNCTION elo_floor() RETURNS INT AS $$ SELECT 100; $$ LANGUAGE sql IMMUTABLE;

    CREATE FUNCTION elo_to_league(p_elo INT) RETURNS SMALLINT AS $$
    BEGIN
      RETURN CASE
        WHEN p_elo >= 5000 THEN 11 WHEN p_elo >= 3500 THEN 10
        WHEN p_elo >= 2700 THEN 9  WHEN p_elo >= 2200 THEN 8
        WHEN p_elo >= 1800 THEN 7  WHEN p_elo >= 1500 THEN 6
        WHEN p_elo >= 1300 THEN 5  WHEN p_elo >= 1150 THEN 4
        WHEN p_elo >= 1000 THEN 3  WHEN p_elo >=  900 THEN 2
        ELSE 1 END;
    END;
    $$ LANGUAGE plpgsql IMMUTABLE;

    CREATE FUNCTION sync_league_from_elo() RETURNS TRIGGER AS $$
    BEGIN NEW.current_league := elo_to_league(NEW.elo); RETURN NEW; END;
    $$ LANGUAGE plpgsql;

    CREATE TRIGGER trg_sync_league_from_elo
      BEFORE INSERT OR UPDATE OF elo ON public_players
      FOR EACH ROW EXECUTE FUNCTION sync_league_from_elo();

    -- ranking_global (038)
    CREATE VIEW ranking_global AS
    SELECT pp.id AS player_id, pp.display_name, pp.current_league, pp.elo,
           pp.elo_peak, pp.elo_matches, pp.season_score, pp.language,
           pp.account_type,
           ROW_NUMBER() OVER (
             PARTITION BY pp.language
             ORDER BY pp.season_score DESC, pp.elo DESC, pp.display_name
           ) AS rank_in_language
      FROM public_players pp
     WHERE pp.season_score > 0;

    -- cleanup_inactive_free_players (017, versión previa a la 046)
    CREATE FUNCTION cleanup_inactive_free_players(p_days INT DEFAULT 90)
    RETURNS INT LANGUAGE plpgsql SECURITY DEFINER AS $$
    DECLARE affected INT;
    BEGIN
      WITH deleted AS (
        DELETE FROM public_players
         WHERE account_type = 'free'
           AND (last_played_at IS NULL OR last_played_at < NOW() - (p_days || ' days')::INTERVAL)
        RETURNING id
      ) SELECT count(*) INTO affected FROM deleted;
      RETURN COALESCE(affected, 0);
    END;
    $$;
  `);
  ok('Esquema base creado');

  await db.query(`
    INSERT INTO seasons (name, started_at, ends_at, is_active)
    VALUES ('Temporada 1', CURRENT_DATE - 20, CURRENT_DATE + 70, TRUE)
  `);

  // Roster real de bots (534 filas) y las migraciones bajo prueba.
  await db.query(readFileSync(`${MIG}/034_bot_roster.sql`, 'utf8'));
  await db.query(readFileSync(`${MIG}/045_challenge_season_ranking.sql`, 'utf8'));
  ok('Roster de bots (034) y ranking del reto (045) aplicados');

  // Un humano que se llama IGUAL que un bot del roster: la migración no puede
  // pisarle el nombre (display_name es UNIQUE).
  await db.query(
    `INSERT INTO public_players (display_name, language, season_score, elo)
     VALUES ('LUCIA-TZ4', 'es', 10, 1000)`);

  await db.query(readFileSync(`${MIG}/046_ghost_players.sql`, 'utf8'));
  ok('Migración 046 aplicada');

  await db.query(readFileSync(`${MIG}/047_ghost_rookies.sql`, 'utf8'));
  ok('Migración 047 aplicada (novatos)');

  await db.query(readFileSync(`${MIG}/048_bot_names_like_real_players.sql`, 'utf8'));
  ok('Migración 048 aplicada (nombres con formato de jugador real)');

  // El nombre de un ghost tiene que ser tecleable por una cuenta free: base de
  // 4-8 caracteres y sufijo de 2 dígitos + 1 letra (sin I ni O). Es el detalle
  // que delata el decorado si se descuida.
  const PLAYER_RE =
    /^[A-Z][A-Z0-9]{3,7}-(?:[0-9]{2}[A-HJ-NP-Z]|[0-9][A-HJ-NP-Z][0-9]|[A-HJ-NP-Z][0-9]{2})$/;
  const { rows: names } = await db.query(
    `SELECT display_name FROM public_players WHERE is_synthetic`);
  const badNames = names.filter((r) => !PLAYER_RE.test(r.display_name));
  eq(badNames.length, 0,
     `Todos los ghosts tienen nombre posible para una cuenta free${
       badNames.length ? ` (p.ej. ${badNames.slice(0, 3).map((r) => r.display_name)})` : ''}`);

  const { rows: botNames } = await db.query(`SELECT display_name FROM bot_profiles`);
  eq(botNames.filter((r) => !PLAYER_RE.test(r.display_name)).length, 0,
     'Y los 540 bots del 1v1 también');

  // El ghost y su bot de 1v1 siguen siendo la misma persona tras el renombrado.
  const { rows: sync } = await db.query(`
    SELECT COUNT(*)::INT n FROM bot_profiles b
      JOIN public_players pp ON pp.id = b.player_id
     WHERE pp.display_name <> b.display_name`);
  eq(sync[0].n, 0, 'El renombrado no desparejó a ningún ghost de su bot');

  // El CHECK impide que vuelva a colarse un nombre imposible.
  try {
    await db.query(
      `INSERT INTO bot_profiles (id, language, display_name, avatar, level)
       VALUES ('bot_zz_99', 'es', 'LEO-TZ4', 'Avatar_1', 'easy')`);
    bad('El CHECK debería rechazar LEO-TZ4');
  } catch {
    ok('El CHECK rechaza un nombre imposible (LEO-TZ4)');
  }

  // ── 1. Alta: número variable por idioma, nombres del roster 1v1 ───────────
  const countByLang = async (lang) => (await db.query(
    `SELECT COUNT(*)::INT n FROM public_players WHERE is_synthetic AND language = $1`,
    [lang])).rows[0].n;

  // OJO: en public_players el idioma va en el formato de la app ('enUS'), no en
  // el del roster de bots ('en_US'). Guardarlo mal deja al ghost invisible.
  eq(await countByLang('en_US'), 0, 'NINGÚN ghost se guarda como en_US (formato roster)');
  eq(await countByLang('enUS'), 11, 'enUS recibe 11 ghosts (formato app)');
  eq(await countByLang('ptBR'), 10, 'ptBR recibe 10 ghosts (formato app)');
  eq(await countByLang('de'), 9, 'de recibe 9 ghosts');
  eq(await countByLang('it'), 6, 'it recibe 6 ghosts');
  // 'es' pide 8 pero uno de los nombres lo tiene un humano → 7.
  eq(await countByLang('es'), 7,
     'es se queda en 7: el nombre ocupado por un humano se salta');

  const { rows: langs } = await db.query(
    `SELECT COUNT(DISTINCT language)::INT n FROM public_players WHERE is_synthetic`);
  eq(langs[0].n, 12, 'Hay ghosts en los 12 idiomas');

  const { rows: linked } = await db.query(
    `SELECT COUNT(*)::INT n FROM bot_profiles b
       JOIN public_players pp ON pp.id = b.player_id
      WHERE pp.display_name = b.display_name
        AND pp.language = ghost_app_language(b.language)`);
  const { rows: totalGhosts } = await db.query(
    `SELECT COUNT(*)::INT n FROM public_players WHERE is_synthetic`);
  eq(linked[0].n, totalGhosts[0].n,
     'Cada ghost es un bot del 1v1 con el mismo nombre e idioma');

  const { rows: mixed } = await db.query(
    `SELECT COUNT(DISTINCT b.level)::INT n FROM bot_profiles b
      WHERE b.player_id IS NOT NULL AND b.language = 'en_US'`);
  eq(mixed[0].n, 4, 'La mezcla incluye los cuatro niveles (tabla no plana)');

  // Salen ya en los dos rankings: nada de esperar días para que se vea gente.
  const { rows: inGlobal } = await db.query(
    `SELECT COUNT(*)::INT n FROM ranking_global rg
       JOIN public_players pp ON pp.id = rg.player_id WHERE pp.is_synthetic`);
  eq(inGlobal[0].n, totalGhosts[0].n, 'Todos los ghosts aparecen en el ranking global');

  const { rows: inChallenge } = await db.query(
    `SELECT COUNT(*)::INT n FROM ranking_challenge_season rc
       JOIN public_players pp ON pp.id = rc.player_id WHERE pp.is_synthetic`);
  eq(inChallenge[0].n, totalGhosts[0].n, 'Todos aparecen en el ranking del reto');

  // ── 1b. Novatos: el suelo de la tabla (047) ───────────────────────────────
  const { rows: rookiesByLang } = await db.query(`
    SELECT language,
           COUNT(*) FILTER (WHERE ghost_tier = 'rookie')::INT AS rookies,
           ghost_rookie_count(language) AS target
      FROM public_players WHERE is_synthetic GROUP BY language`);
  eq(rookiesByLang.filter((r) => r.rookies !== r.target).length, 0,
     'Cada idioma tiene sus 3-4 novatos');
  assert(new Set(rookiesByLang.map((r) => r.target)).size === 2,
         'El número de novatos NO es el mismo en todos los idiomas (3 en unos, 4 en otros)');

  const { rows: rookieState } = await db.query(`
    SELECT MAX(elo)::INT max_elo, MAX(season_score)::BIGINT max_score,
           MAX(current_league)::INT max_league
      FROM public_players WHERE is_synthetic AND ghost_tier = 'rookie'`);
  assert(rookieState[0].max_elo < 900,
         `Ningún novato llega a Aprendiz (máx ${rookieState[0].max_elo})`);
  eq(rookieState[0].max_league, 1, 'Todos los novatos están en liga 1 (Iniciado)');
  assert(Number(rookieState[0].max_score) <= 350,
         `Los novatos arrancan con cientos de puntos, no miles (máx ${rookieState[0].max_score})`);

  const { rows: rookieChallenge } = await db.query(`
    SELECT MAX(c.days_played)::INT d, MAX(c.total_pts)::INT p
      FROM challenge_season_scores c JOIN public_players pp ON pp.id = c.player_id
     WHERE pp.ghost_tier = 'rookie'`);
  assert(rookieChallenge[0].d <= 3 && rookieChallenge[0].p <= 180,
         'En el reto los novatos llevan 1-3 días y pocos puntos');

  // Reaplicar no puede reiniciarle el progreso a un novato que ya jugó.
  await db.query(
    `UPDATE public_players SET season_score = 9999 WHERE ghost_tier = 'rookie'`);
  await db.query(`SELECT apply_ghost_rookies()`);
  const { rows: untouched } = await db.query(
    `SELECT MIN(season_score)::BIGINT s FROM public_players WHERE ghost_tier = 'rookie'`);
  eq(untouched[0].s, 9999, 'Reaplicar el reparto no le borra el avance a los novatos');
  await db.query(
    `UPDATE public_players SET season_score = 200 WHERE ghost_tier = 'rookie'`);

  // ── 2. Idempotencia y ampliación ──────────────────────────────────────────
  // Ojo: la 048 le cambió el sufijo al bot cuyo nombre tenía cogido el humano,
  // así que ese hueco vuelve a estar libre y un resembrado SÍ puede llenarlo
  // (es lo correcto). Se siembra una vez para cerrar eso y ese total es la
  // base contra la que se mide la idempotencia de verdad.
  const ghostCount = async () => Number((await db.query(
    `SELECT COUNT(*)::INT n FROM public_players WHERE is_synthetic`)).rows[0].n);

  await db.query(`SELECT seed_ghost_players()`);
  const baseline = await ghostCount();
  await db.query(`SELECT seed_ghost_players()`);
  eq(await ghostCount(), baseline, 'Volver a sembrar no duplica a nadie');

  const itBefore = (await db.query(
    `SELECT array_agg(display_name ORDER BY display_name) a FROM public_players
      WHERE is_synthetic AND language = 'it'`)).rows[0].a;
  await db.query(`SELECT seed_ghost_players('{"it": 10}'::jsonb)`);
  eq(await countByLang('it'), 10, 'Ampliar it de 6 a 10 añade los que faltan');
  const itAfter = (await db.query(
    `SELECT array_agg(display_name ORDER BY display_name) a FROM public_players
      WHERE is_synthetic AND language = 'it'`)).rows[0].a;
  assert(itBefore.every((n) => itAfter.includes(n)),
         'Ampliar respeta los ghosts que ya existían');
  const { rows: itRookies } = await db.query(
    `SELECT COUNT(*) FILTER (WHERE ghost_tier = 'rookie')::INT r,
            COUNT(*) FILTER (WHERE ghost_tier IS NULL)::INT sin_tier
       FROM public_players WHERE is_synthetic AND language = 'it'`);
  eq(itRookies[0].sin_tier, 0, 'Los ghosts nuevos nacen con tier asignado');
  assert(itRookies[0].r >= 3, 'it sigue teniendo su cuota de novatos tras ampliar');

  // ── 3. El tick suma puntos ────────────────────────────────────────────────
  // Foto del reto ANTES de ningún pase: al final comprobamos contra ella que
  // ningún ghost ha sumado más de un reto en el día por muchos pases que haya.
  const challengeSnapshot = new Map((await db.query(
    `SELECT player_id, days_played, total_pts FROM challenge_season_scores`
  )).rows.map((r) => [r.player_id, r]));

  const sumScores = async () => (await db.query(
    `SELECT COALESCE(SUM(season_score),0)::BIGINT s FROM public_players WHERE is_synthetic`
  )).rows[0].s;

  const before = await sumScores();
  const { rows: tick1 } = await db.query(
    `SELECT simulate_ghost_activity(1.0) AS r`);   // 1.0 = juegan todos
  const r1 = tick1[0].r;
  eq(r1.played, await ghostCount(), 'Con play_chance=1 juegan todos los ghosts');
  assert(BigInt(await sumScores()) > BigInt(before), 'El tick suma puntos de ranking global');
  assert(r1.points_awarded > 0, 'El tick reporta los puntos repartidos');

  const { rows: ds } = await db.query(
    `SELECT COUNT(*)::INT n FROM daily_scores WHERE date = CURRENT_DATE`);
  eq(ds[0].n, r1.played, 'Cada ghost que juega deja su fila del día en daily_scores');

  // Ningún ghost se pasa del tope del reto.
  const { rows: capped } = await db.query(
    `SELECT COUNT(*)::INT n FROM daily_scores WHERE challenge_pts > 135`);
  eq(capped[0].n, 0, 'Ningún reto supera los 135 puntos');

  // ── 4. El segundo pase del día ────────────────────────────────────────────
  // Sigue repartiendo puntos globales (es otra "sesión"), y en el reto solo
  // atiende a quien no lo jugó por la mañana: el que ya lo hizo NO repite.
  assert(r1.challenges > 0, 'El primer pase del día reparte retos');

  const beforeSecondPass = await sumScores();
  const { rows: tick2 } = await db.query(`SELECT simulate_ghost_activity(1.0) AS r`);
  assert(tick2[0].r.challenges < r1.challenges,
         'El segundo pase solo da reto a los que se lo saltaron por la mañana');
  assert(BigInt(await sumScores()) > BigInt(beforeSecondPass),
         'El segundo pase sí sigue sumando puntos del ranking global');

  // ── 5. ELO: sube, baja y no se escapa ─────────────────────────────────────
  let up = 0, down = 0;
  for (let i = 0; i < 30; i++) {
    const { rows } = await db.query(`SELECT simulate_ghost_activity(1.0) AS r`);
    up   += rows[0].r.elo_up;
    down += rows[0].r.elo_down;
  }
  assert(up > 0,   'Hay ghosts que suben ELO');
  assert(down > 0, 'Hay ghosts que bajan ELO');

  const { rows: runaway } = await db.query(`
    SELECT COUNT(*)::INT n FROM public_players pp
      JOIN bot_profiles b ON b.player_id = pp.id
     WHERE pp.is_synthetic
       AND (pp.elo > ghost_target_elo(b.level, pp.ghost_tier) + 200
            OR pp.elo < elo_floor())`);
  eq(runaway[0].n, 0, 'Tras 30 pases ningún ELO se sale de su horquilla');

  const { rows: ceiling } = await db.query(
    `SELECT MAX(elo)::INT m FROM public_players WHERE is_synthetic`);
  assert(ceiling[0].m <= 1660, `Ningún ghost pasa de Zafiro (máx ${ceiling[0].m})`);

  const { rows: league } = await db.query(`
    SELECT COUNT(*)::INT n FROM public_players
     WHERE is_synthetic AND current_league IS DISTINCT FROM elo_to_league(elo)`);
  eq(league[0].n, 0, 'La liga de cada ghost sigue a su ELO');

  // Invariante del reto tras 32 pases EN EL MISMO DÍA: como mucho un reto por
  // ghost y día, y ese reto nunca pasa de 135 puntos.
  const { rows: after } = await db.query(
    `SELECT player_id, days_played, total_pts FROM challenge_season_scores`);
  const cheated = after.filter((r) => {
    const b = challengeSnapshot.get(r.player_id) ?? { days_played: 0, total_pts: 0 };
    return (r.days_played - b.days_played) > 1 || (r.total_pts - b.total_pts) > 135;
  });
  eq(cheated.length, 0, 'Ningún ghost suma más de un reto (ni más de 135 pts) en el día');
  assert(after.some((r) => {
    const b = challengeSnapshot.get(r.player_id) ?? { days_played: 0 };
    return r.days_played - b.days_played === 1;
  }), 'Pero el reto del día sí se contabiliza');

  // ── 6. Limpieza y permisos ────────────────────────────────────────────────
  const beforeCleanup = await ghostCount();
  await db.query(`UPDATE public_players SET last_played_at = NOW() - INTERVAL '400 days'`);
  const { rows: cleaned } = await db.query(`SELECT cleanup_inactive_free_players(100) AS n`);
  eq(cleaned[0].n, 1, 'La limpieza se lleva al humano abandonado…');
  eq(await ghostCount(), beforeCleanup, '…y no toca a ningún ghost');

  await db.query(`SET ROLE anon`);
  for (const sql of [`SELECT simulate_ghost_activity()`, `SELECT seed_ghost_players()`]) {
    try {
      await db.query(sql);
      bad(`anon NO debería poder ejecutar: ${sql}`);
    } catch {
      ok(`anon no puede ejecutar: ${sql}`);
    }
  }
  await db.query(`RESET ROLE`);

} catch (e) {
  bad(`Excepción: ${e.message}`);
  console.error(e);
} finally {
  await db.end();
  await pg.stop();
}

console.log(failures === 0 ? '\n✅ Todo OK' : `\n❌ ${failures} fallo(s)`);
process.exit(failures === 0 ? 0 : 1);
