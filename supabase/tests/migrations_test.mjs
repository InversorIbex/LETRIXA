// Levanta un PostgreSQL real (binario embebido, sin root ni Docker), monta un
// esquema mínimo equivalente al de producción y ejecuta las migraciones nuevas.
// Después ejercita la lógica: emparejamiento concurrente, ELO, topes.
import EmbeddedPostgres from 'embedded-postgres';
import { readFileSync } from 'fs';
import { execSync } from 'child_process';

const MIG = '/mnt/c/Users/manul/Documents/_proyectos_personales/Letrixa/LETRIXA/supabase/migrations';

const pg = new EmbeddedPostgres({
  // PGDATA_DIR permite sacar el directorio de datos fuera del repo. Hace falta
  // en WSL: sobre /mnt/c los permisos se ven siempre 0777 y initdb se niega a
  // arrancar ahí (exige 0700/0750). Apuntarlo a un path del sistema de ficheros
  // de Linux (p.ej. /tmp) y listo.
  databaseDir: process.env.PGDATA_DIR ?? './pgdata',
  user: 'postgres',
  password: 'postgres',
  port: 54999,
  persistent: false,
});

const log = [];
function ok(msg) { log.push(`✅ ${msg}`); console.log(`✅ ${msg}`); }
function bad(msg) { log.push(`❌ ${msg}`); console.log(`❌ ${msg}`); }

await pg.initialise();
await pg.start();
await pg.createDatabase('letrixa');
const db = pg.getPgClient('letrixa');
await db.connect();

try {
  // ── Esquema previo (lo que ya existe en producción, reducido a lo que tocan
  //    las migraciones nuevas) ───────────────────────────────────────────────
  await db.query(`
    CREATE TABLE public_players (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      display_name TEXT NOT NULL UNIQUE,
      account_type TEXT NOT NULL DEFAULT 'free',
      device_id TEXT,
      language TEXT NOT NULL DEFAULT 'es',
      global_score BIGINT DEFAULT 0,
      season_score BIGINT DEFAULT 0,
      current_league SMALLINT DEFAULT 1,
      last_played_at TIMESTAMPTZ DEFAULT NOW(),
      created_at TIMESTAMPTZ DEFAULT NOW()
    );
    CREATE TABLE duels (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      creator_id UUID REFERENCES public_players(id),
      language TEXT NOT NULL,
      status TEXT DEFAULT 'active'
    );
    CREATE TABLE game_rooms (
      code TEXT PRIMARY KEY,
      host_id TEXT NOT NULL,
      board_size INT NOT NULL,
      language TEXT NOT NULL,
      status TEXT NOT NULL,
      max_players INT NOT NULL DEFAULT 4,
      total_rounds INT NOT NULL DEFAULT 5,
      created_at TIMESTAMPTZ DEFAULT NOW()
    );
    CREATE TABLE room_players (
      room_code TEXT REFERENCES game_rooms(code) ON DELETE CASCADE,
      player_id TEXT NOT NULL,
      player_name TEXT,
      player_avatar TEXT,
      is_host BOOLEAN DEFAULT FALSE,
      PRIMARY KEY (room_code, player_id)
    );
    CREATE TABLE player_words (
      room_code TEXT REFERENCES game_rooms(code) ON DELETE CASCADE,
      round_number INT,
      player_id TEXT,
      word TEXT
    );
    -- Roles de Supabase (los REVOKE/GRANT de las migraciones los necesitan).
    CREATE ROLE anon;
    CREATE ROLE authenticated;
    CREATE ROLE service_role;
    -- Funciones previas que la 032 revoca (020/025).
    CREATE FUNCTION apply_competitive_delta(p_player_id UUID, p_delta BIGINT)
      RETURNS BIGINT AS $$ SELECT 0::BIGINT $$ LANGUAGE sql;
    CREATE FUNCTION apply_duel_result(p_player_id UUID, p_result TEXT)
      RETURNS VOID AS $$ SELECT $$ LANGUAGE sql;
    CREATE FUNCTION increment_duels_created(p_player_id UUID)
      RETURNS VOID AS $$ SELECT $$ LANGUAGE sql;
  `);
  ok('Esquema base creado');

  // ── Migraciones nuevas, tal cual están en el repo ─────────────────────────
  // Van TODAS las del emparejador, en orden: cada una redefine find_match sobre
  // la anterior (035 le mete las rondas, 039 la oferta de formato cruzado). Con
  // la lista a medias se probaría una versión de la función que no es la que
  // acaba en producción — que es justo lo que pasaba: la lista se quedó en 034
  // y 035 llevaba desplegada desde entonces sin una sola prueba.
  const MIGRATIONS = [
    '032_matches_and_elo.sql',
    '033_matchmaking.sql',
    '034_bot_roster.sql',
    '035_matchmaking_rounds.sql',
    '039_matchmaking_cross_format.sql',
    '044_elo_rounds.sql',
  ];
  for (const f of MIGRATIONS) {
    await db.query(readFileSync(`${MIG}/${f}`, 'utf8'));
    ok(`Migración aplicada: ${f}`);
  }

  const { rows: bots } = await db.query('SELECT COUNT(*)::INT n FROM bot_profiles');
  bots[0].n === 540 ? ok(`Roster: ${bots[0].n} bots`) : bad(`Roster: ${bots[0].n} bots (esperados 540)`);

  // ── Jugadores de prueba ──────────────────────────────────────────────────
  const mk = async (name) => (await db.query(
    `INSERT INTO public_players (display_name, device_id) VALUES ($1, $2) RETURNING id`,
    [name, `dev_${name}`],
  )).rows[0].id;

  const A = await mk('ANA-1AA');
  const B = await mk('BEN-2BB');
  const C = await mk('CAR-3CC');

  const eloOf = async (id) => (await db.query('SELECT elo FROM public_players WHERE id=$1', [id])).rows[0].elo;
  (await eloOf(A)) === 1000 ? ok('ELO inicial = 1000') : bad('ELO inicial != 1000');

  // ── ELO: victoria entre iguales ──────────────────────────────────────────
  await db.query(
    `SELECT * FROM record_match('realtime', 'es', $1, 50, 30, $2, NULL, NULL, 4, NULL, TRUE, 'ROOM01')`,
    [A, B],
  );
  const [ea, eb] = [await eloOf(A), await eloOf(B)];
  // Novatos: K=40 → ganar a un igual = +20 / -20
  (ea === 1020 && eb === 980)
    ? ok(`Victoria entre iguales (novato K=40): A ${ea} (+20), B ${eb} (−20)`)
    : bad(`ELO inesperado: A=${ea}, B=${eb}`);

  // ── Idempotencia por sala: el 2.º cliente reporta y NO vuelve a puntuar ───
  await db.query(
    `SELECT * FROM record_match('realtime', 'es', $1, 50, 30, $2, NULL, NULL, 4, NULL, TRUE, 'ROOM01')`,
    [A, B],
  );
  const ea2 = await eloOf(A);
  ea2 === 1020
    ? ok('Idempotencia por sala: el segundo reporte no vuelve a aplicar ELO')
    : bad(`Idempotencia rota: A=${ea2} (debería seguir 1020)`);
  const { rows: mcount } = await db.query(`SELECT COUNT(*)::INT n FROM matches WHERE room_code='ROOM01'`);
  mcount[0].n === 1 ? ok('Una sola fila en matches para la sala') : bad(`${mcount[0].n} filas para la misma sala`);

  // ── Anti-farmeo: solo 3 partidas/día con ELO contra el mismo rival ────────
  for (let i = 2; i <= 5; i++) {
    await db.query(
      `SELECT * FROM record_match('realtime', 'es', $1, 50, 30, $2, NULL, NULL, 4, NULL, TRUE, $3)`,
      [A, B, `ROOM0${i}`],
    );
  }
  const { rows: rated } = await db.query(
    `SELECT COUNT(*) FILTER (WHERE elo_applied)::INT y, COUNT(*)::INT n
       FROM matches WHERE player_a=$1 AND player_b=$2`, [A, B]);
  rated[0].y === 3 && rated[0].n === 5
    ? ok(`Anti-farmeo: 5 partidas contra el mismo rival, solo ${rated[0].y} puntúan`)
    : bad(`Anti-farmeo: ${rated[0].y}/${rated[0].n} puntuaron (esperado 3/5)`);

  // ── Techo del bot: no se sube por encima de 1500 ganando a máquinas ───────
  await db.query('UPDATE public_players SET elo=1495, elo_matches=50 WHERE id=$1', [C]);
  await db.query(`SELECT * FROM record_match('bot','es',$1,90,10,NULL,'bot_es_01',1495,4,NULL,TRUE,NULL)`, [C]);
  const c1 = await eloOf(C);
  c1 === 1500 ? ok(`Techo del bot: 1495 + victoria = ${c1} (recortado a 1500)`) : bad(`Techo del bot: ${c1}`);

  await db.query(`SELECT * FROM record_match('bot','es',$1,90,10,NULL,'bot_es_02',1500,4,NULL,TRUE,NULL)`, [C]);
  const c2 = await eloOf(C);
  c2 === 1500 ? ok('En el techo, ganar a un bot ya no sube (partida amistosa)') : bad(`Techo del bot: ${c2}`);

  // ── Suelo del ELO ─────────────────────────────────────────────────────────
  await db.query('UPDATE public_players SET elo=100 WHERE id=$1', [C]);
  await db.query(`SELECT * FROM record_match('bot','es',$1,0,90,NULL,'bot_es_03',100,4,NULL,TRUE,NULL)`, [C]);
  const c3 = await eloOf(C);
  c3 === 100 ? ok('Suelo: perder en 100 no baja de 100') : bad(`Suelo roto: ${c3}`);

  // ── Puntuación en servidor desde player_words ────────────────────────────
  await db.query(`INSERT INTO game_rooms (code, host_id, board_size, language, status)
                  VALUES ('RTROOM', $1, 4, 'es', 'finished')`, [A]);
  await db.query(`INSERT INTO room_players (room_code, player_id, player_name, is_host)
                  VALUES ('RTROOM', $1, 'ANA', TRUE), ('RTROOM', $2, 'BEN', FALSE)`, [A, B]);
  // ANA: CASA(3) + PERRO(5) = 3+5 = 8 ; BEN: SOL(1) = 1
  await db.query(`INSERT INTO player_words (room_code, round_number, player_id, word) VALUES
    ('RTROOM', 1, $1, 'CASA'), ('RTROOM', 1, $1, 'PERRO'), ('RTROOM', 1, $2, 'SOL')`, [A, B]);
  const { rows: rt } = await db.query(`SELECT * FROM record_realtime_match('RTROOM')`);
  const { rows: mrow } = await db.query(`SELECT score_a, score_b, result_a FROM matches WHERE room_code='RTROOM'`);
  (mrow[0]?.score_a === 8 && mrow[0]?.score_b === 1 && mrow[0]?.result_a === 'win')
    ? ok(`Marcador calculado en servidor: anfitrión ${mrow[0].score_a} — rival ${mrow[0].score_b} (${mrow[0].result_a})`)
    : bad(`Marcador servidor incorrecto: ${JSON.stringify(mrow[0])}`);

  // ── ELO escala por rondas (migración 044) ─────────────────────────────────
  // Multiplicador de suelo suave: 1r→0.6 … 5r→1.0. Con novatos (K=40) e iguales,
  // una victoria a 5 rondas = round(40*1.0*0.5)=+20; a 1 ronda = round(40*0.6*0.5)=+12.
  const mult1 = (await db.query('SELECT elo_rounds_multiplier(1) m')).rows[0].m;
  const mult5 = (await db.query('SELECT elo_rounds_multiplier(5) m')).rows[0].m;
  (Number(mult1) === 0.6 && Number(mult5) === 1.0)
    ? ok(`Multiplicador por rondas: 1r=${mult1}, 5r=${mult5}`)
    : bad(`Multiplicador por rondas inesperado: 1r=${mult1}, 5r=${mult5}`);

  const D = await mk('DAN-4DD');
  const E = await mk('EVA-5EE');
  // Partida a 1 RONDA (13.º argumento = p_rounds): victoria de D sobre E.
  await db.query(
    `SELECT * FROM record_match('realtime','es',$1,50,30,$2,NULL,NULL,4,NULL,TRUE,'ROUND1',1)`,
    [D, E]);
  const [ed1, ee1] = [await eloOf(D), await eloOf(E)];
  (ed1 === 1012 && ee1 === 988)
    ? ok(`1 ronda (K=40, mult 0.6): D ${ed1} (+12), E ${ee1} (−12)`)
    : bad(`ELO por rondas inesperado a 1 ronda: D=${ed1}, E=${ee1}`);

  // Misma pareja a 5 RONDAS mueve más. Reiniciamos su ELO/partidas para que la
  // comparación sea limpia (tras la de 1 ronda ya no estaban igualados). 2.ª
  // partida contra el mismo rival, aún dentro del anti-farmeo (3/día).
  await db.query('UPDATE public_players SET elo=1000, elo_matches=0 WHERE id = ANY($1)', [[D, E]]);
  await db.query(
    `SELECT * FROM record_match('realtime','es',$1,50,30,$2,NULL,NULL,4,NULL,TRUE,'ROUND5',5)`,
    [D, E]);
  const [ed2, ee2] = [await eloOf(D), await eloOf(E)];
  (ed2 === 1020 && ee2 === 980)
    ? ok(`5 rondas (K=40, mult 1.0): D ${ed2} (+20) > +12 de 1 ronda`)
    : bad(`ELO por rondas inesperado a 5 rondas: D=${ed2}, E=${ee2}`);

  // record_realtime_match toma las rondas de la sala (total_rounds).
  await db.query(`INSERT INTO game_rooms (code, host_id, board_size, language, status, total_rounds)
                  VALUES ('RTR1', $1, 4, 'es', 'finished', 1)`, [D]);
  await db.query(`INSERT INTO room_players (room_code, player_id, player_name, is_host)
                  VALUES ('RTR1', $1, 'DAN', TRUE), ('RTR1', $2, 'EVA', FALSE)`, [D, E]);
  await db.query(`INSERT INTO player_words (room_code, round_number, player_id, word) VALUES
    ('RTR1', 1, $1, 'PERRO'), ('RTR1', 1, $2, 'SOL')`, [D, E]);
  const edBefore = await eloOf(D);
  await db.query(`SELECT * FROM record_realtime_match('RTR1')`);
  const edAfter = await eloOf(D);
  // 3.ª partida D–E del día: sigue puntuando (límite 3). Gana D; a 1 ronda el
  // delta (positivo) es menor que los 20 de una a 5 rondas.
  const gained = edAfter - edBefore;
  (gained > 0 && gained < 20)
    ? ok(`record_realtime_match usa total_rounds de la sala (1 ronda → +${gained}, < 20)`)
    : bad(`record_realtime_match no escaló por rondas de la sala: +${gained}`);

  // ── Emparejamiento: dos jugadores buscando → UNA sala, no dos ─────────────
  // Estado limpio: los bloques anteriores han movido los ELO y podrían dejar
  // filas en la cola, y el emparejamiento depende de ambas cosas.
  await db.query('DELETE FROM matchmaking_queue');
  await db.query('UPDATE public_players SET elo=1000 WHERE id = ANY($1)', [[A, B, C]]);

  const roomsBefore = (await db.query('SELECT COUNT(*)::INT n FROM game_rooms')).rows[0].n;
  await db.query(`SELECT * FROM find_match($1,'es',4,3,'ANA-1AA','Avatar_1')`, [A]);  // A espera
  const r1 = (await db.query(`SELECT * FROM find_match($1,'es',4,3,'BEN-2BB','Avatar_2')`, [B])).rows[0]; // B empareja
  const r2 = (await db.query(`SELECT * FROM find_match($1,'es',4,3,'ANA-1AA','Avatar_1')`, [A])).rows[0]; // A recoge
  const roomsAfter = (await db.query('SELECT COUNT(*)::INT n FROM game_rooms')).rows[0].n;

  (r1.status === 'matched' && r2.status === 'matched' && r1.room_code === r2.room_code)
    ? ok(`Emparejamiento: ambos en la MISMA sala ${r1.room_code} (anfitrión: ${r1.is_host ? 'BEN' : 'ANA'})`)
    : bad(`Emparejamiento roto: ${JSON.stringify([r1, r2])}`);
  (roomsAfter - roomsBefore === 1) ? ok('Se creó exactamente 1 sala') : bad(`Se crearon ${roomsAfter - roomsBefore} salas`);

  const { rows: rp } = await db.query(`SELECT COUNT(*)::INT n FROM room_players WHERE room_code=$1`, [r1.room_code]);
  rp[0].n === 2 ? ok('La sala tiene los 2 jugadores dentro') : bad(`La sala tiene ${rp[0].n} jugadores`);

  const { rows: q } = await db.query('SELECT COUNT(*)::INT n FROM matchmaking_queue');
  q[0].n === 0 ? ok('La cola queda vacía tras emparejar') : bad(`Quedan ${q[0].n} en la cola`);

  // ── Ventana de ELO: rival lejano NO se empareja al principio ──────────────
  await db.query('DELETE FROM matchmaking_queue');  // sin restos del bloque anterior
  await db.query('UPDATE public_players SET elo=1000 WHERE id=$1', [A]);
  await db.query('UPDATE public_players SET elo=1400 WHERE id=$1', [C]); // 400 de diferencia
  await db.query(`SELECT * FROM find_match($1,'es',4,3,'CAR-3CC','Avatar_3')`, [C]);
  const far = (await db.query(`SELECT * FROM find_match($1,'es',4,3,'ANA-1AA','Avatar_1')`, [A])).rows[0];
  far.status === 'waiting'
    ? ok('Ventana de ELO: con 400 de diferencia no empareja en los primeros segundos')
    : bad(`Emparejó a rivales muy dispares: ${JSON.stringify(far)}`);

  // ...pero pasados 6 s la ventana se abre y sí empareja.
  await db.query(`UPDATE matchmaking_queue SET enqueued_at = NOW() - INTERVAL '7 seconds'`);
  const wide = (await db.query(`SELECT * FROM find_match($1,'es',4,3,'ANA-1AA','Avatar_1')`, [A])).rows[0];
  wide.status === 'matched'
    ? ok('Ventana de ELO: a los 7 s se abre y empareja igualmente')
    : bad(`No emparejó con la ventana abierta: ${JSON.stringify(wide)}`);

  // ── Formato cruzado (039): se propone, no se impone ───────────────────────
  // Reglas que importan: (1) mismo formato SIEMPRE gana a la oferta; (2) la
  // oferta solo se le hace al que llegó DESPUÉS; (3) aceptar crea la sala con
  // el formato del que esperaba; (4) rechazar no repite la propuesta.
  const clean = async () => {
    await db.query('DELETE FROM matchmaking_queue');
    await db.query('UPDATE public_players SET elo=1000 WHERE id = ANY($1)', [[A, B, C]]);
  };
  const fm = (id, name, av, board, rounds, exclude = null) => db.query(
    `SELECT * FROM find_match($1,'es',$2,$3,$4,$5,$6)`,
    [id, board, rounds, name, av, exclude],
  ).then(r => r.rows[0]);

  // Antes de los 4 s no se propone nada: aún puede llegar alguien del formato.
  await clean();
  await fm(A, 'ANA-1AA', 'Avatar_1', 6, 3);            // A espera en 6x6/3
  const early = await fm(B, 'BEN-2BB', 'Avatar_2', 4, 5); // B pide 4x4/5
  early.status === 'waiting'
    ? ok('Cruzado: en los primeros segundos no se propone nada')
    : bad(`Propuso demasiado pronto: ${JSON.stringify(early)}`);

  // Pasados los 4 s, a B (que llegó después) se le propone el formato de A.
  await db.query(`UPDATE matchmaking_queue SET enqueued_at = enqueued_at - INTERVAL '5 seconds'`);
  const offer = await fm(B, 'BEN-2BB', 'Avatar_2', 4, 5);
  (offer.status === 'offer' && offer.opponent_id === A &&
   offer.offer_board_size === 6 && offer.offer_rounds === 3)
    ? ok(`Cruzado: a B se le propone el 6x6/3 de A (${offer.opponent_name})`)
    : bad(`Oferta incorrecta: ${JSON.stringify(offer)}`);

  // ...y a A, que llegó ANTES, no se le propone nada: juega lo que pidió. Es lo
  // que evita que los dos se intercambien el formato y sigan sin coincidir.
  const toEarly = await fm(A, 'ANA-1AA', 'Avatar_1', 6, 3);
  toEarly.status === 'waiting'
    ? ok('Cruzado: al que llegó primero NO se le propone cambiar (sin intercambio simétrico)')
    : bad(`Se le ofreció al que esperaba: ${JSON.stringify(toEarly)}`);

  // Rechazar: con B en la lista de excluidos, no se repite la propuesta.
  const declined = await fm(B, 'BEN-2BB', 'Avatar_2', 4, 5, [A]);
  declined.status === 'waiting'
    ? ok('Cruzado: la oferta rechazada no se repite')
    : bad(`Repitió una oferta rechazada: ${JSON.stringify(declined)}`);

  // Aceptar: sala con el formato de A (6x6/3), no el de B (4x4/5).
  const acc = (await db.query(
    `SELECT * FROM accept_cross_format($1,$2,'BEN-2BB','Avatar_2')`, [B, A])).rows[0];
  (acc.status === 'matched' && acc.board_size === 6 && acc.total_rounds === 3 && acc.is_host)
    ? ok(`Cruzado: aceptar crea sala ${acc.room_code} en el formato de A (6x6/3)`)
    : bad(`accept_cross_format devolvió: ${JSON.stringify(acc)}`);

  const { rows: accRoom } = await db.query(
    `SELECT board_size, total_rounds FROM game_rooms WHERE code=$1`, [acc.room_code]);
  (accRoom[0]?.board_size === 6 && accRoom[0]?.total_rounds === 3)
    ? ok('Cruzado: la sala en BD tiene el formato del que esperaba')
    : bad(`Sala con formato incorrecto: ${JSON.stringify(accRoom[0])}`);

  const { rows: accPlayers } = await db.query(
    `SELECT COUNT(*)::INT n FROM room_players WHERE room_code=$1`, [acc.room_code]);
  accPlayers[0].n === 2 ? ok('Cruzado: la sala tiene los 2 jugadores') : bad(`Sala con ${accPlayers[0].n} jugadores`);

  // A recoge la sala en su siguiente sondeo, sin haberse enterado de nada.
  const aPicks = await fm(A, 'ANA-1AA', 'Avatar_1', 6, 3);
  (aPicks.status === 'matched' && aPicks.room_code === acc.room_code && !aPicks.is_host)
    ? ok('Cruzado: el que esperaba recoge la MISMA sala en su siguiente sondeo')
    : bad(`El que esperaba no recogió la sala: ${JSON.stringify(aPicks)}`);

  const { rows: qAfter } = await db.query('SELECT COUNT(*)::INT n FROM matchmaking_queue');
  qAfter[0].n === 0 ? ok('Cruzado: la cola queda vacía') : bad(`Quedan ${qAfter[0].n} en la cola`);

  // El rival voló entre la oferta y el sí: 'gone', y el cliente sigue buscando.
  await clean();
  const gone = (await db.query(
    `SELECT * FROM accept_cross_format($1,$2,'BEN-2BB','Avatar_2')`, [B, C])).rows[0];
  gone.status === 'gone'
    ? ok('Cruzado: aceptar a un rival que ya no está devuelve "gone"')
    : bad(`Esperaba 'gone', llegó: ${JSON.stringify(gone)}`);

  // Mismo formato disponible ⇒ empareja directo, sin preguntar nada.
  await clean();
  await fm(A, 'ANA-1AA', 'Avatar_1', 5, 2);
  await db.query(`UPDATE matchmaking_queue SET enqueued_at = enqueued_at - INTERVAL '9 seconds'`);
  const exact = await fm(B, 'BEN-2BB', 'Avatar_2', 5, 2);
  exact.status === 'matched'
    ? ok('Cruzado: con alguien en tu MISMO formato empareja directo, sin preguntar')
    : bad(`No emparejó teniendo el mismo formato: ${JSON.stringify(exact)}`);

  // Emparejarse consigo mismo montaría una sala de uno.
  await clean();
  await fm(A, 'ANA-1AA', 'Avatar_1', 4, 3);
  let selfBlocked = false;
  try {
    await db.query(`SELECT * FROM accept_cross_format($1,$1,'ANA-1AA','Avatar_1')`, [A]);
  } catch { selfBlocked = true; }
  selfBlocked
    ? ok('Cruzado: aceptarse a uno mismo está bloqueado')
    : bad('accept_cross_format permitió emparejar a un jugador consigo mismo');

  // ── pick_bot: nivel según ELO ────────────────────────────────────────────
  await db.query('UPDATE public_players SET elo=800 WHERE id=$1', [A]);
  const { rows: bot1 } = await db.query(`SELECT * FROM pick_bot($1,'es')`, [A]);
  bot1[0].level === 'easy' ? ok(`pick_bot: ELO 800 → bot ${bot1[0].level} (${bot1[0].display_name}), ELO ${bot1[0].bot_elo}`) : bad(`pick_bot nivel: ${bot1[0].level}`);
  await db.query('UPDATE public_players SET elo=1500 WHERE id=$1', [A]);
  const { rows: bot2 } = await db.query(`SELECT * FROM pick_bot($1,'es')`, [A]);
  bot2[0].level === 'expert' ? ok(`pick_bot: ELO 1500 → bot ${bot2[0].level} (${bot2[0].display_name})`) : bad(`pick_bot nivel: ${bot2[0].level}`);
  Math.abs(bot2[0].bot_elo - 1500) <= 40 ? ok(`pick_bot: ELO del bot cercano al del jugador (${bot2[0].bot_elo})`) : bad(`ELO del bot lejano: ${bot2[0].bot_elo}`);

  // ── Permisos: anon NO puede ejecutar los RPC de puntuación ────────────────
  const canExec = async (role, fn) => (await db.query(
    `SELECT has_function_privilege($1, $2, 'EXECUTE') AS ok`, [role, fn])).rows[0].ok;
  const checks = [
    ['anon', 'record_match(text,text,uuid,int,int,uuid,text,int,int,uuid,boolean,text,int)'],
    ['anon', 'find_match(uuid,text,int,int,text,text,uuid[])'],
    ['anon', 'apply_competitive_delta(uuid,bigint)'],
    ['authenticated', 'record_match(text,text,uuid,int,int,uuid,text,int,int,uuid,boolean,text,int)'],
  ];
  let allLocked = true;
  for (const [role, fn] of checks) {
    if (await canExec(role, fn)) { allLocked = false; bad(`${role} PUEDE ejecutar ${fn.split('(')[0]}`); }
  }
  if (allLocked) ok('Permisos: anon/authenticated NO pueden ejecutar los RPC de puntuación');
  (await canExec('service_role', 'record_match(text,text,uuid,int,int,uuid,text,int,int,uuid,boolean,text,int)'))
    ? ok('Permisos: service_role sí puede (Edge Functions)')
    : bad('service_role no puede ejecutar record_match');

} catch (e) {
  bad(`EXCEPCIÓN: ${e.message}`);
  console.error(e);
} finally {
  await db.end();
  await pg.stop();
}

const fails = log.filter(l => l.startsWith('❌'));
console.log(`\n${'='.repeat(60)}\n${log.length - fails.length} OK, ${fails.length} FALLOS`);
process.exit(fails.length === 0 ? 0 : 1);
