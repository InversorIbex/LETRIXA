// Prueba de la migración 045: el ranking del RETO DIARIO acumula por temporada.
//
// Lo que se verifica (que es justo lo que estaba mal antes):
//   1. La puntuación SUMA día a día y NUNCA baja con el paso del tiempo
//      (el bug original: ventana móvil de 7 días → el marcador retrocedía).
//   2. Un reintento del mismo día no cuenta dos veces.
//   3. La vista ordena y numera el ranking por idioma.
//   4. Al cerrar la temporada el TOP 3 de CADA idioma se lleva insignia
//      (gold/silver/bronze) y la temporada nueva empieza de cero.
//   5. El backfill rescata lo que hubiera en daily_scores de la temporada.
import EmbeddedPostgres from 'embedded-postgres';
import { readFileSync } from 'fs';

const MIG = '/mnt/c/Users/manul/Documents/_proyectos_personales/Letrixa/LETRIXA/supabase/migrations';

const pg = new EmbeddedPostgres({
  // Igual que en migrations_test.mjs: en WSL hay que sacar PGDATA de /mnt/c.
  databaseDir: process.env.PGDATA_DIR ?? './pgdata-challenge',
  user: 'postgres',
  password: 'postgres',
  port: 54997,
  persistent: false,
});

let failures = 0;
const ok  = (m) => console.log(`✅ ${m}`);
const bad = (m) => { failures++; console.log(`❌ ${m}`); };
const eq  = (actual, expected, m) =>
  String(actual) === String(expected) ? ok(m) : bad(`${m} (esperado ${expected}, obtenido ${actual})`);

await pg.initialise();
await pg.start();
await pg.createDatabase('letrixa');
const db = pg.getPgClient('letrixa');
await db.connect();

try {
  // ── Esquema previo, copiado de las migraciones que ya están en producción ──
  await db.query(`
    CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;

    -- public_players (009 + 036 + 043, reducido a lo que toca 045)
    CREATE TABLE public_players (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      display_name TEXT NOT NULL UNIQUE,
      avatar TEXT NOT NULL DEFAULT 'Avatar_1',
      language TEXT NOT NULL DEFAULT 'es',
      season_score BIGINT DEFAULT 0,
      current_league SMALLINT DEFAULT 1,
      last_played_at TIMESTAMPTZ DEFAULT NOW()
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
      updated_at TIMESTAMPTZ DEFAULT NOW(),
      UNIQUE(player_id, date, language)
    );

    -- get_league_floor (024)
    CREATE FUNCTION get_league_floor(p_league SMALLINT) RETURNS BIGINT AS $$
    BEGIN
      RETURN CASE p_league
        WHEN 6 THEN 50000 WHEN 5 THEN 20000 WHEN 4 THEN 8000
        WHEN 3 THEN 3000  WHEN 2 THEN 800   ELSE 0 END;
    END;
    $$ LANGUAGE plpgsql IMMUTABLE;
  `);
  ok('Esquema base creado');

  // Temporada abierta que ya lleva 40 días (más que los 30 de retención de
  // daily_scores: el escenario exacto que rompía el acumulado).
  await db.query(`
    INSERT INTO seasons (name, started_at, ends_at, is_active)
    VALUES ('Temporada 1', CURRENT_DATE - 40, CURRENT_DATE + 50, TRUE)
  `);

  const mk = async (name, lang) => (await db.query(
    `INSERT INTO public_players (display_name, language) VALUES ($1,$2) RETURNING id`,
    [name, lang],
  )).rows[0].id;

  const ANA  = await mk('ANA-1AA', 'es');
  const BEN  = await mk('BEN-2BB', 'es');
  const CAR  = await mk('CAR-3CC', 'es');
  const DAN  = await mk('DAN-4DD', 'es');
  const EVE  = await mk('EVE-5EE', 'enGB');

  // Puntos ya jugados esta temporada, ANTES de la migración: solo sobreviven en
  // daily_scores los últimos 30 días (db_janitor borra el resto).
  await db.query(
    `INSERT INTO daily_scores (player_id, date, language, challenge_pts, challenge_attempt)
     VALUES ($1, CURRENT_DATE - 3, 'es', 100, 1),
            ($1, CURRENT_DATE - 2, 'es',  90, 2)`,
    [ANA],
  );

  // ── Migración bajo prueba ────────────────────────────────────────────────
  await db.query(readFileSync(`${MIG}/045_challenge_season_ranking.sql`, 'utf8'));
  ok('Migración 045 aplicada');
  await db.query(readFileSync(`${MIG}/049_fix_close_season_safeupdate.sql`, 'utf8'));
  ok('Migración 049 aplicada');

  // pg-safeupdate (activo en la API de Supabase, no aquí) aborta todo UPDATE o
  // DELETE sin WHERE. Aquí no se puede cargar, así que se revisa el código:
  // cada sentencia UPDATE/DELETE del cierre tiene que llevar su WHERE.
  const { rows: src } = await db.query(
    `SELECT prosrc FROM pg_proc WHERE proname = 'close_season_manually'`);
  const stmts = src[0].prosrc
    .replace(/--[^\n]*/g, '')
    .split(';')
    .filter((st) => /\b(UPDATE|DELETE)\b/i.test(st));
  eq(stmts.filter((st) => !/\bWHERE\b/i.test(st)).length, 0,
     'Ningún UPDATE/DELETE del cierre va sin WHERE (pg-safeupdate)');

  // 5) Backfill
  const { rows: bf } = await db.query(
    `SELECT total_pts, days_played, best_pts, perfect_days
       FROM challenge_season_scores WHERE player_id = $1`, [ANA]);
  eq(bf[0]?.total_pts, 190, 'Backfill: suma los retos de la temporada');
  eq(bf[0]?.days_played, 2, 'Backfill: cuenta los días jugados');
  eq(bf[0]?.best_pts, 100, 'Backfill: guarda el mejor reto');
  eq(bf[0]?.perfect_days, 1, 'Backfill: cuenta los aciertos al 1er intento');

  const add = (player, lang, pts, dayOffset, attempt = null) => db.query(
    `SELECT add_challenge_season_points($1, $2, $3, CURRENT_DATE - $4::INT, $5::SMALLINT)`,
    [player, lang, pts, dayOffset, attempt],
  );

  // 1) Acumulación: la puntuación solo puede subir.
  await add(ANA, 'es', 80, 1, 3);
  await add(ANA, 'es', 120, 0, 1);
  const total = async (p, lang = 'es') => (await db.query(
    `SELECT total_pts, days_played, perfect_days FROM challenge_season_scores
      WHERE player_id = $1 AND language = $2`, [p, lang])).rows[0];
  let a = await total(ANA);
  eq(a.total_pts, 390, 'Acumula los retos nuevos sobre lo anterior');
  eq(a.days_played, 4, 'Cuenta 4 retos completados');
  eq(a.perfect_days, 2, 'Cuenta 2 aciertos al primer intento');

  // 2) Reintento del mismo día: no puede volver a sumar.
  await add(ANA, 'es', 135, 0, 1);
  a = await total(ANA);
  eq(a.total_pts, 390, 'El mismo día no suma dos veces');
  eq(a.days_played, 4, 'El mismo día no cuenta dos veces');

  // Tope de 135 por reto (red de seguridad de la RPC).
  await add(BEN, 'es', 9999, 5, 1);
  eq((await total(BEN)).total_pts, 135, 'Un envío nunca puede pasar de 135');

  // 3) Vista: orden y puesto por idioma.
  await add(BEN, 'es', 130, 4, 1);
  await add(BEN, 'es', 130, 3, 1);   // BEN: 395 → por delante de ANA (390)
  await add(CAR, 'es', 50, 1, 4);
  await add(EVE, 'enGB', 60, 1, 2);  // otro idioma: ranking aparte
  // DAN no juega: no debe aparecer en el ranking.

  const { rows: rank } = await db.query(
    `SELECT display_name, total_pts, rank_in_language FROM ranking_challenge_season
      WHERE language = 'es' ORDER BY rank_in_language`);
  eq(rank.map((r) => r.display_name).join(','), 'BEN-2BB,ANA-1AA,CAR-3CC',
     'La vista ordena por puntos acumulados');
  eq(rank.map((r) => r.rank_in_language).join(','), '1,2,3', 'La vista numera los puestos');

  const { rows: rankEn } = await db.query(
    `SELECT display_name, rank_in_language FROM ranking_challenge_season
      WHERE language = 'enGB'`);
  eq(rankEn.length, 1, 'Cada idioma tiene su propio ranking');
  eq(rankEn[0]?.rank_in_language, 1, 'El primero de otro idioma es el #1 de SU idioma');

  // 4) Cierre de temporada: insignias al podio de cada idioma + reinicio.
  await db.query(`UPDATE seasons SET ends_at = CURRENT_DATE WHERE id = 1`);
  const { rows: closed } = await db.query(`SELECT close_season_manually() AS msg`);
  ok(`close_season_manually(): ${closed[0].msg}`);

  const { rows: badges } = await db.query(
    `SELECT pp.display_name, c.final_rank, c.badge
       FROM challenge_season_scores c JOIN public_players pp ON pp.id = c.player_id
      WHERE c.season_id = 1 AND c.language = 'es' ORDER BY c.final_rank`);
  eq(badges.map((b) => `${b.display_name}:${b.badge}`).join(','),
     'BEN-2BB:gold,ANA-1AA:silver,CAR-3CC:bronze',
     'El podio de es se lleva oro/plata/bronce');

  const { rows: enBadge } = await db.query(
    `SELECT badge FROM challenge_season_scores
      WHERE season_id = 1 AND language = 'enGB'`);
  eq(enBadge[0]?.badge, 'gold', 'El primero de CADA idioma se lleva su oro');

  const { rows: noBadge } = await db.query(
    `SELECT COUNT(*)::INT n FROM challenge_season_scores
      WHERE player_id = $1`, [DAN]);
  eq(noBadge[0].n, 0, 'Quien no juega el reto no entra en la clasificación');

  // Reinicio: la temporada nueva arranca sin filas y el histórico se conserva.
  const { rows: newSeason } = await db.query(
    `SELECT id FROM seasons WHERE is_active = TRUE`);
  eq(newSeason.length, 1, 'Queda exactamente una temporada activa');
  const newId = newSeason[0].id;

  const { rows: fresh } = await db.query(
    `SELECT COUNT(*)::INT n FROM challenge_season_scores WHERE season_id = $1`, [newId]);
  eq(fresh[0].n, 0, 'La temporada nueva empieza a cero');

  await add(ANA, 'es', 70, 0, 1);
  const { rows: afterReset } = await db.query(
    `SELECT total_pts FROM challenge_season_scores
      WHERE player_id = $1 AND season_id = $2`, [ANA, newId]);
  eq(afterReset[0]?.total_pts, 70, 'Tras el reinicio se suma desde cero');

  const { rows: history } = await db.query(
    `SELECT total_pts FROM challenge_season_scores
      WHERE player_id = $1 AND season_id = 1`, [ANA]);
  eq(history[0]?.total_pts, 390, 'El histórico de la temporada cerrada se conserva');

} catch (e) {
  bad(`Excepción: ${e.message}`);
  console.error(e);
} finally {
  await db.end();
  await pg.stop();
}

console.log(failures === 0 ? '\n✅ Todo OK' : `\n❌ ${failures} fallo(s)`);
process.exit(failures === 0 ? 0 : 1);
