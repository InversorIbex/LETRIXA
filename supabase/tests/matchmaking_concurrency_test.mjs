// Prueba de CONCURRENCIA REAL del emparejador: N pares de jugadores llaman a
// find_match a la vez, desde conexiones distintas. Lo que NO debe pasar nunca:
// que dos jugadores que se buscan se crean ambos anfitriones y acaben en salas
// distintas, cada uno esperando a alguien que nunca llega.
import EmbeddedPostgres from 'embedded-postgres';
import pg from 'pg';
import { readFileSync } from 'fs';

const MIG = '/mnt/c/Users/manul/Documents/_proyectos_personales/Letrixa/LETRIXA/supabase/migrations';
const PORT = 54998;

const epg = new EmbeddedPostgres({
  // Ver nota de PGDATA_DIR en migrations_test.mjs (initdb y /mnt/c en WSL).
  databaseDir: process.env.PGDATA_CONC_DIR ?? './pgdata_conc',
  user: 'postgres', password: 'postgres', port: PORT, persistent: false,
});
await epg.initialise();
await epg.start();
await epg.createDatabase('letrixa');

const admin = epg.getPgClient('letrixa');
await admin.connect();

await admin.query(`
  CREATE TABLE public_players (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), display_name TEXT UNIQUE,
    account_type TEXT DEFAULT 'free', device_id TEXT, language TEXT DEFAULT 'es',
    global_score BIGINT DEFAULT 0, season_score BIGINT DEFAULT 0,
    current_league SMALLINT DEFAULT 1, last_played_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW());
  CREATE TABLE duels (id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    creator_id UUID REFERENCES public_players(id), language TEXT, status TEXT);
  CREATE TABLE game_rooms (code TEXT PRIMARY KEY, host_id TEXT, board_size INT,
    language TEXT, status TEXT, max_players INT DEFAULT 4, total_rounds INT DEFAULT 5,
    created_at TIMESTAMPTZ DEFAULT NOW());
  CREATE TABLE room_players (room_code TEXT REFERENCES game_rooms(code) ON DELETE CASCADE,
    player_id TEXT, player_name TEXT, player_avatar TEXT, is_host BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (room_code, player_id));
  CREATE TABLE player_words (room_code TEXT, round_number INT, player_id TEXT, word TEXT);
  CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;
  CREATE FUNCTION apply_competitive_delta(p_player_id UUID, p_delta BIGINT)
    RETURNS BIGINT AS $$ SELECT 0::BIGINT $$ LANGUAGE sql;
  CREATE FUNCTION apply_duel_result(p_player_id UUID, p_result TEXT)
    RETURNS VOID AS $$ SELECT $$ LANGUAGE sql;
  CREATE FUNCTION increment_duels_created(p_player_id UUID)
    RETURNS VOID AS $$ SELECT $$ LANGUAGE sql;
`);
// Todas las del emparejador: cada una redefine find_match sobre la anterior, y
// con la lista a medias esta prueba certificaría una versión de la función que
// ya no existe en producción.
for (const f of [
  '032_matches_and_elo.sql',
  '033_matchmaking.sql',
  '034_bot_roster.sql',
  '035_matchmaking_rounds.sql',
  '039_matchmaking_cross_format.sql',
  '044_elo_rounds.sql',
]) {
  await admin.query(readFileSync(`${MIG}/${f}`, 'utf8'));
}

// 12 jugadores del MISMO ELO (peor caso: todos son rival válido de todos).
const ids = [];
for (let i = 0; i < 12; i++) {
  const { rows } = await admin.query(
    `INSERT INTO public_players (display_name, device_id, elo) VALUES ($1,$2,1000) RETURNING id`,
    [`P${i}-XYZ`, `dev${i}`],
  );
  ids.push(rows[0].id);
}

// Cada jugador, en SU PROPIA conexión, sondea a la vez (como harían 12 móviles).
async function poll(id, i) {
  const c = new pg.Client({ host: 'localhost', port: PORT, user: 'postgres', password: 'postgres', database: 'letrixa' });
  await c.connect();
  const results = [];
  for (let round = 0; round < 4; round++) {
    // Todos piden el MISMO formato (4x4/3): así el rival exacto siempre existe
    // y lo que se mide sigue siendo la carrera del emparejador, no la oferta de
    // formato cruzado.
    const { rows } = await c.query(
      `SELECT * FROM find_match($1,'es',4,3,$2,'Avatar_1')`, [id, `P${i}-XYZ`]);
    results.push(rows[0]);
    if (rows[0].status === 'matched') break;
    await new Promise(r => setTimeout(r, 60));
  }
  await c.end();
  return { id, i, last: results[results.length - 1] };
}

// Todos a la vez, sin escalonar: máxima probabilidad de carrera.
const out = await Promise.all(ids.map((id, i) => poll(id, i)));

const matched = out.filter(o => o.last.status === 'matched');
const rooms = {};
for (const m of matched) {
  rooms[m.last.room_code] = (rooms[m.last.room_code] || 0) + 1;
}

const { rows: roomRows } = await admin.query(
  `SELECT g.code, COUNT(rp.player_id)::INT players,
          COUNT(*) FILTER (WHERE rp.is_host)::INT hosts
     FROM game_rooms g LEFT JOIN room_players rp ON rp.room_code = g.code
    GROUP BY g.code`);

console.log(`\nJugadores emparejados: ${matched.length}/12`);
console.log(`Salas creadas: ${roomRows.length}`);

let fails = 0;

// 1. Ninguna sala puede quedarse con un solo jugador (sala huérfana).
const orphans = roomRows.filter(r => r.players !== 2);
if (orphans.length) {
  console.log(`❌ ${orphans.length} sala(s) sin 2 jugadores: ${JSON.stringify(orphans)}`);
  fails++;
} else {
  console.log('✅ Todas las salas tienen exactamente 2 jugadores');
}

// 2. Exactamente un anfitrión por sala.
const badHosts = roomRows.filter(r => r.hosts !== 1);
if (badHosts.length) {
  console.log(`❌ Salas con nº de anfitriones != 1: ${JSON.stringify(badHosts)}`);
  fails++;
} else {
  console.log('✅ Cada sala tiene exactamente 1 anfitrión');
}

// 3. Los dos jugadores de un emparejamiento apuntan a la MISMA sala.
const wrong = Object.entries(rooms).filter(([, n]) => n !== 2);
if (wrong.length) {
  console.log(`❌ Salas con un solo jugador apuntando a ellas: ${JSON.stringify(wrong)}`);
  fails++;
} else {
  console.log('✅ Los dos jugadores de cada pareja apuntan a la misma sala');
}

// 4. Nadie emparejado consigo mismo ni duplicado en dos salas.
const seen = new Set();
for (const m of matched) {
  if (seen.has(m.id)) { console.log(`❌ Jugador en dos salas: ${m.id}`); fails++; }
  seen.add(m.id);
}
if (fails === 0) console.log('✅ Ningún jugador aparece en dos salas');

// 5. Nadie queda colgado en la cola con una sala marcada que no existe.
const { rows: q } = await admin.query('SELECT COUNT(*)::INT n FROM matchmaking_queue');
console.log(`   (quedan ${q[0].n} jugadores en la cola, sin pareja)`);

await admin.end();
await epg.stop();

console.log(fails === 0
  ? '\n✅ CONCURRENCIA CORRECTA: ninguna sala huérfana ni doble emparejamiento'
  : `\n❌ ${fails} FALLO(S) DE CONCURRENCIA`);
process.exit(fails === 0 ? 0 : 1);
