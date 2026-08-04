// Genera la migración con el roster de bots (45 por idioma).
// Los nombres imitan el formato de un jugador real: NOMBRE-XXX.
import { writeFileSync } from 'fs';

const POOLS = {
  es: ['LUCIA','MATEO','SOFIA','HUGO','MARTINA','LEANDRO','PAULA','DANIEL','CARMEN','ALVARO','NEREA','IKER','ELENA','BRUNO','LARA','ADRIAN','CLAUDIA','PABLO','IRENE','SERGIO','NOELIA','MARCOS','JULIA','IVAN','ROCIO','GONZALO','ALBA','RUBEN','MARTA','JORGE','AITANA','DIEGO','VEGA','TOMAS','LOLA','RAUL','ANDREA','NICO','SARA','VICTOR','OLIVIA','ISMAEL','TERESA','JAVI','CANDELA'],
  en: ['OLIVER','EMMA','JACK','AVERY','HARRY','MAISIE','GEORGE','LILY','NOAH','CHLOE','LEWIS','GRACE','OSCAR','RUBY','ARCHIE','EVIE','HENRY','POPPY','ALFIE','ISLA','JACOB','FREYA','CHARLIE','ELLA','THOMAS','DAISY','JAMES','ROSIE','WILLIAM','HOLLY','MASON','ZOEY','LOGAN','HAZEL','ETHAN','NORA','LUCAS','IMOGEN','DYLAN','MAYA','FINN','WREN','MILO','SADIE','TOBY'],
  fr: ['LUCAS','EMMA','GABRIEL','JADE','RAPHAEL','LOUISE','ARTHUR','ALICE','LOUIS','CHLOE','JULES','LINA','ADAM','ROSE','MAEL','ANNA','HUGO','MILA','NOLAN','JULIA','ETHAN','LEANE','TIMEO','ZELIE','SACHA','INES','NOAH','AMBRE','THEO','CLARA','ENZO','MANON','MATHIS','ELISE','LEON','CAMILLE','ELIOTT','LOUANE','AXEL','NINA','MARIUS','ELSA','VICTOR','JEANNE','PAUL'],
  de: ['LUKAS','MAILIN','FELIX','EMMA','JONAS','HANNA','LEON','LENA','PAUL','SOFIA','ELIAS','LINA','NOAH','MARIE','MAXIM','LEONIE','MORITZ','CLARA','JAKOB','GRETA','TIMON','JOHANNA','DAVID','LUISA','SIMON','FRIEDA','JULIAN','THEA','ANTON','NELE','OSKAR','ELLA','LEVI','MATHILDA','HENRI','ROMY','JANNIK','PAULINE','TOBIAS','SVENJA','MALTE','KATJA','FABIAN','NORA','SILAS'],
  pt: ['MIGUEL','MARIA','ARTUR','ALICE','GABRIEL','LAURA','BERNARDO','BEATRIZ','MATEUS','MANUELA','RAFAEL','SOFIA','TOMAS','CLARA','LUCAS','LIVIA','DAVI','HELENA','GUSTAVO','LUISA','JOAO','MARIANA','PEDRO','CATARINA','DUARTE','MATILDE','SANTIAGO','VALEN','NUNO','INES','RODRIGO','LEONOR','TIAGO','CAROLINA','VICENTE','BENedita','AFONSO','MARGA','SALVADOR','ANABELA','GONCALO','RITA','DINIS','LARA','FILIPE'],
  it: ['LEONARDO','SOFIA','FRANCO','GIULIA','SANDRO','AURORA','LORENZO','GINEVRA','MATTIA','ALICE','TOMMASO','EMMA','GABRIELE','GIORGIA','RICCARDO','MARTINA','EDOARDO','CHIARA','ANDREA','BEATRICE','MATTEO','ANNA','DIEGO','ELENA','NICOLO','VIOLA','SAMUELE','NICOLE','PIETRO','GAIA','FILIPPO','LUDOVICA','ANTONIO','NOEMI','GIOELE','CAMILLA','MARCO','SARA','LUCA','ELISA','DAVIDE','VITTORIA','SIMONE','ARIANNA','JACOPO'],
  nl: ['DAAN','EMMA','SANDER','JULIA','LUCAS','MILA','FINN','TESS','LEVI','SOPHIE','BRAM','ANNA','MILAN','LOTTE','JESSE','SAAR','THIJS','NOOR','LARS','FLEUR','TIMON','EVELIEN','RUBEN','SANNE','JORIS','ISABEL','SVEN','MAAIKE','KOEN','ELINE','GIJS','FEMKE','BOAZ','LIEKE','TEUN','MERel','STIJN','ROOS','JOEP','ANOUK','WOUTER','SIEN','HUGO','JASMIJN','CASPER'],
  id: ['BUDI','SITI','AGUS','DEWI','RIZKI','AYUNDA','ANDI','PUTRI','BAYU','INTAN','DIMAS','RATNA','FAJAR','MAYA','GILANG','LESTARI','HENDRA','NOVI','IRFAN','SARI','JOKO','WULAN','KURNIA','ANGGI','LUKMAN','FITRI','NANDA','RANI','OKTA','TARI','PRASETYO','YULI','RAMA','ZAHRA','SATRIO','KIRANA','TEGUH','ANIS','WAHYU','MELATI','YOGA','SEKAR','DANU','CITRA','ARIF'],
  tr: ['YUSUF','ZEYNEP','MEHMET','ELIF','MUSTAFA','AYSE','AHMET','FATMA','EMIR','HIRA','ALICAN','ZARA','OMER','DEFNE','BERAT','ECRIN','ARDA','ASYA','KEREM','MERYEM','CINAR','NEHIR','MIRAC','AZRA','KAAN','EYLUL','EMIN','IREM','BURAK','SELIN','ONUR','DERYA','BARIS','CEREN','KEMAL','SEDA','SERKAN','GAMZE','TOLGA','PINAR','UMUT','EBRU','VOLKAN','SEVDA','OZAN'],
  pl: ['JAKUB','ZUZANNA','ANTONI','JULIA','JANEK','MAJA','SZYMON','HANNA','ALEKS','LENA','FRANEK','ALICJA','FILIP','AMELIA','MIKOLAJ','OLIWIA','WOJCIECH','NATALIA','KACPER','WIKTORIA','MICHAL','EMILIA','ADAM','POLA','LEON','LILIANA','MARCEL','NADIA','IGOR','KORNELIA','TOMASZ','JAGODA','BARTOSZ','ROKSANA','PAWEL','SANDRA','MATEUSZ','KINGA','PIOTR','MARTYNA','KRZYS','WERONIKA','DAWID','AGATA','RAFAL'],
};

// Idioma de juego → pool de nombres. en_US/en_GB comparten pool; pt_BR/pt_PT
// también. Las CLAVES son los códigos que guarda la BD (game_rooms.language,
// GameLanguage.localeCode): 'en_US', no 'enUS'.
const LANGS = {
  es: 'es', en_US: 'en', en_GB: 'en', fr: 'fr', de: 'de', it: 'it',
  pt_BR: 'pt', pt_PT: 'pt', nl: 'nl', id: 'id', tr: 'tr', pl: 'pl',
};

// 45 bots por idioma repartidos por nivel: pirámide (muchos flojos, pocos duros).
const LEVELS = [
  ...Array(14).fill('easy'),
  ...Array(15).fill('medium'),
  ...Array(11).fill('hard'),
  ...Array(5).fill('expert'),
];

// Sufijo determinista (no aleatorio: la migración debe ser reproducible) y con
// el MISMO formato que genera `register-free-player` para una cuenta real: dos
// dígitos y una letra barajados, sin I ni O (se confunden con 1 y 0). El roster
// original usaba un alfabeto de 32 caracteres y sacaba cosas como 'TZ4' o
// 'CRX', que ningún jugador puede tener — ver migración 048.
const LETTERS = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
function suffix(seed) {
  let x = seed * 2654435761 % 2147483647;
  const next = () => (x = (x * 48271) % 2147483647);
  const parts = [
    String(next() % 10),
    String(next() % 10),
    LETTERS[next() % LETTERS.length],
  ];
  // Barajado determinista (Fisher-Yates con la misma secuencia).
  for (let i = parts.length - 1; i > 0; i--) {
    const j = next() % (i + 1);
    [parts[i], parts[j]] = [parts[j], parts[i]];
  }
  return parts.join('');
}

// La regla que aplica el servidor a una cuenta free (register-free-player).
const PLAYER_NAME_RE =
  /^[A-Z][A-Z0-9]{3,7}-(?:[0-9]{2}[A-HJ-NP-Z]|[0-9][A-HJ-NP-Z][0-9]|[A-HJ-NP-Z][0-9]{2})$/;

const rows = [];
let seed = 1;
for (const [lang, pool] of Object.entries(LANGS)) {
  const names = POOLS[pool];
  for (let i = 0; i < 45; i++) {
    const name = names[i % names.length].toUpperCase();
    const id = `bot_${lang}_${String(i + 1).padStart(2, '0')}`;
    const display = `${name}-${suffix(seed++)}`;
    const avatar = `Avatar_${(i % 10) + 1}`;
    rows.push(`  ('${id}', '${lang}', '${display}', '${avatar}', '${LEVELS[i]}')`);
  }
}

const sql = `-- ============================================================================
-- 034 — Roster de bots del matchmaking (45 por idioma × 12 idiomas = ${rows.length})
-- ----------------------------------------------------------------------------
-- GENERADO por scripts/gen_bots.mjs — no editar a mano.
--
-- Los bots son el rival de relleno cuando no aparece nadie en 8 s. Con una base
-- de usuarios pequeña serán la MAYORÍA de las partidas, así que tienen que
-- parecer jugadores: mismo formato de nombre (NOMBRE-XXX) y los mismos avatares
-- que un humano. Viven aquí y NO en public_players, para no aparecer jamás en
-- los rankings.
--
-- Reparto por nivel (pirámide, 45 por idioma): 14 easy · 15 medium · 11 hard ·
-- 5 expert. El nivel que te toca depende de tu ELO (ver pick_bot en la 033) y
-- BotEngine traduce el nivel a ritmo real de juego (palabras/minuto, longitud
-- máxima y cobertura del tablero).
-- ============================================================================

INSERT INTO public.bot_profiles (id, language, display_name, avatar, level) VALUES
${rows.join(',\n')}
ON CONFLICT (id) DO NOTHING;
`;

writeFileSync(process.argv[2], sql);
console.log(`✅ ${rows.length} bots generados`);

// Comprobación: nombres de display únicos (se muestran como si fueran jugadores).
const displays = rows.map(r => r.split("', '")[2]);
const dup = displays.filter((d, i) => displays.indexOf(d) !== i);
const invalid = rows
  .map((r) => r.match(/'([A-Z0-9]+-[A-Z0-9]{3})'/)?.[1])
  .filter((n) => n && !PLAYER_NAME_RE.test(n));
console.log(invalid.length === 0
  ? '✅ todos los nombres son válidos para una cuenta free'
  : `❌ ${invalid.length} nombres imposibles: ${invalid.slice(0, 5)}`);

console.log(dup.length === 0
  ? '✅ display_name únicos'
  : `❌ ${dup.length} display_name duplicados: ${[...new Set(dup)].slice(0, 5)}`);
const byLevel = rows.reduce((m, r) => {
  const l = r.split("', '")[4].replace("')", '');
  m[l] = (m[l] || 0) + 1; return m;
}, {});
console.log('   niveles:', JSON.stringify(byLevel));
