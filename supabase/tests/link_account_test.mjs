// Prueba de la migración 050: vincular cuenta ya NO concede premium.
//
// Lo que se verifica:
//   1. Vincular un free solo escribe auth_user_id: sigue free y conserva su
//      device_id (las Edge Functions siguen exigiéndole posesión).
//   2. Sin el device_id correcto no se vincula nada.
//   3. Restaurar en un móvil nuevo (misma cuenta) re-ata el jugador al
//      dispositivo nuevo y el jugador de usar y tirar suelta ese device_id.
//   4. Un premium de pago (device_id NULL) vincula desde un dispositivo de
//      premium_devices y sigue premium.
//   5. Una cuenta no puede quedarse con el jugador de otra, y anon no ejecuta.
//   6. (052) La limpieza de inactivos no borra cuentas vinculadas.
import EmbeddedPostgres from 'embedded-postgres';
import { readFileSync } from 'fs';

const MIG = '/mnt/c/Users/manul/Documents/_proyectos_personales/Letrixa/LETRIXA/supabase/migrations';

const pg = new EmbeddedPostgres({
  // En WSL hay que sacar PGDATA de /mnt/c (ver README).
  databaseDir: process.env.PGDATA_LINK_DIR ?? './pgdata-link',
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
const assert = (cond, m) => cond ? ok(m) : bad(m);

await pg.initialise();
await pg.start();
await pg.createDatabase('letrixa');
const db = pg.getPgClient('letrixa');
await db.connect();

const A1 = '00000000-0000-0000-0000-0000000000a1';
const A2 = '00000000-0000-0000-0000-0000000000a2';
const A3 = '00000000-0000-0000-0000-0000000000a3';

const link = async (player, auth, device) =>
  (await db.query('SELECT public.link_player_to_auth($1, $2, $3) AS r', [player, auth, device])).rows[0].r;
const row = async (id) =>
  (await db.query('SELECT account_type, device_id, auth_user_id FROM public_players WHERE id = $1', [id])).rows[0];

try {
  // ── Esquema previo (009 + 014 + 027 + 046) ─────────────────────────────────
  await db.query(`
    CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;

    CREATE TABLE public_players (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      display_name TEXT NOT NULL UNIQUE,
      account_type TEXT NOT NULL DEFAULT 'free'
        CHECK (account_type IN ('free', 'premium')),
      device_id TEXT,
      auth_user_id UUID,
      is_synthetic BOOLEAN NOT NULL DEFAULT false,
      last_played_at TIMESTAMPTZ DEFAULT NOW()
    );
    CREATE TABLE premium_devices (
      order_id TEXT NOT NULL, device_id TEXT NOT NULL, player_id UUID,
      activated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
      PRIMARY KEY (order_id, device_id)
    );
  `);
  await db.query(readFileSync(`${MIG}/014_upgrade_premium.sql`, 'utf8'));
  await db.query(readFileSync(`${MIG}/050_link_account_without_premium.sql`, 'utf8'));
  await db.query(readFileSync(`${MIG}/052_keep_linked_accounts.sql`, 'utf8'));
  ok('Migraciones 014 + 050 + 052 aplicadas');

  const ins = async (name, type, device) =>
    (await db.query(
      `INSERT INTO public_players (display_name, account_type, device_id)
       VALUES ($1, $2, $3) RETURNING id`, [name, type, device])).rows[0].id;

  // 1. Free vincula: sigue free, conserva device_id
  const free = await ins('ANA-1AB', 'free', 'dev-A');
  let r = await link(free, A1, 'dev-A');
  eq(r.ok, true, 'Free vincula con su dispositivo');
  let p = await row(free);
  eq(p.account_type, 'free', 'Vincular NO concede premium');
  eq(p.device_id, 'dev-A', 'Vincular NO borra el device_id');
  eq(p.auth_user_id, A1, 'auth_user_id guardado');

  // 2. Device incorrecto
  const other = await ins('LUIS-2CD', 'free', 'dev-L');
  r = await link(other, A2, 'dev-X');
  eq(r.error, 'player_not_found_or_device_mismatch', 'Device ajeno → rechazo');
  eq((await row(other)).auth_user_id, null, 'Y no se vincula nada');

  // 3. Móvil nuevo: ya existe el jugador de usar y tirar en dev-B
  const throwaway = await ins('ANA-9ZZ', 'free', 'dev-B');
  r = await link(free, A1, 'dev-B');
  eq(r.ok, true, 'Restaurar en móvil nuevo con la misma cuenta');
  eq(r.relinked, true, 'Se marca como re-vinculación');
  eq((await row(free)).device_id, 'dev-B', 'El jugador queda atado al móvil nuevo');
  const t = await row(throwaway);
  assert(t.device_id.startsWith('released:'), 'El de usar y tirar suelta dev-B');
  eq((await db.query(`SELECT count(*) FROM public_players WHERE device_id = 'dev-B'`)).rows[0].count,
     1, 'Solo una fila con dev-B (register-free-player no se lía)');

  // 4. Premium de pago con device en premium_devices
  const prem = await ins('PEPE', 'premium', null);
  await db.query(`INSERT INTO premium_devices VALUES ('GPA.1', 'dev-P', $1)`, [prem]);
  r = await link(prem, A3, 'dev-P');
  eq(r.ok, true, 'Premium de pago vincula desde dispositivo registrado');
  p = await row(prem);
  eq(p.account_type, 'premium', 'Sigue premium');
  eq(p.device_id, null, 'Su device_id sigue NULL');
  r = await link(prem, A3, 'dev-Q');
  eq(r.ok, true, 'Premium re-vincula con su cuenta');
  eq((await row(prem)).device_id, null, 'Re-vincular un premium no le pone device_id');

  // 5. Robos y permisos
  r = await link(other, A1, 'dev-L');
  eq(r.error, 'auth_already_linked', 'Una cuenta no se vincula a dos jugadores');
  r = await link(free, A2, 'dev-B');
  eq(r.error, 'player_already_linked', 'Otra cuenta no se queda con un jugador vinculado');

  // 6. Limpieza: todos inactivos; solo debe caer el anónimo
  await db.query(`UPDATE public_players SET last_played_at = NOW() - INTERVAL '200 days'`);
  const anon = await ins('NADIE-7QQ', 'free', 'dev-N');
  await db.query(`UPDATE public_players SET last_played_at = NOW() - INTERVAL '200 days' WHERE id = $1`, [anon]);
  const del = (await db.query('SELECT public.cleanup_inactive_free_players(100) AS n')).rows[0].n;
  eq(await row(anon), undefined, 'La limpieza borra al anónimo inactivo');
  assert((await row(free)) !== undefined, 'La limpieza NO borra al free con cuenta vinculada');
  assert((await row(prem)) !== undefined, 'Ni al premium de pago');
  assert(del >= 1, `Borrados: ${del}`);

  const grant = (await db.query(`
    SELECT has_function_privilege('anon', 'public.link_player_to_auth(uuid,uuid,text)', 'EXECUTE') AS anon,
           has_function_privilege('authenticated', 'public.link_player_to_auth(uuid,uuid,text)', 'EXECUTE') AS auth`)).rows[0];
  eq(grant.anon, false, 'anon no puede ejecutar link_player_to_auth');
  eq(grant.auth, false, 'authenticated no puede ejecutar link_player_to_auth');
} catch (e) {
  bad(`Excepción: ${e.message}`);
} finally {
  await db.end();
  await pg.stop();
}

console.log(failures === 0 ? '\n🎉 Todo OK' : `\n💥 ${failures} fallo(s)`);
process.exit(failures === 0 ? 0 : 1);
