// Genera la migración con el roster de bots (45 por idioma).
// Los nombres imitan el formato de un jugador real: NOMBRE-XXX.
import { writeFileSync } from 'fs';

const POOLS = {
  es: ['LUCIA','MATEO','SOFIA','HUGO','MARTINA','LEO','PAULA','DANIEL','CARMEN','ALVARO','NEREA','IKER','ELENA','BRUNO','LARA','ADRIAN','CLAUDIA','PABLO','IRENE','SERGIO','NOA','MARCOS','JULIA','IVAN','ROCIO','GONZALO','ALBA','RUBEN','MARTA','JORGE','AITANA','DIEGO','VEGA','TOMAS','LOLA','RAUL','ANDREA','NICO','SARA','VICTOR','OLIVIA','ISMAEL','TERESA','JAVI','CANDELA'],
  en: ['OLIVER','EMMA','JACK','AVA','HARRY','MIA','GEORGE','LILY','NOAH','CHLOE','LEO','GRACE','OSCAR','RUBY','ARCHIE','EVIE','HENRY','POPPY','ALFIE','ISLA','JACOB','FREYA','CHARLIE','ELLA','THOMAS','DAISY','JAMES','ROSIE','WILLIAM','HOLLY','MASON','ZOEY','LOGAN','HAZEL','ETHAN','NORA','LUCAS','IVY','DYLAN','MAYA','FINN','WREN','MILO','SADIE','TOBY'],
  fr: ['LUCAS','EMMA','GABRIEL','JADE','RAPHAEL','LOUISE','ARTHUR','ALICE','LOUIS','CHLOE','JULES','LINA','ADAM','ROSE','MAEL','ANNA','HUGO','MILA','NOLAN','JULIA','ETHAN','LEA','TIMEO','ZOE','SACHA','INES','NOAH','AMBRE','THEO','CLARA','ENZO','MANON','MATHIS','ELISE','LEON','CAMILLE','ELIOTT','LOU','AXEL','NINA','MARIUS','ELSA','VICTOR','JEANNE','PAUL'],
  de: ['LUKAS','MIA','FELIX','EMMA','JONAS','HANNA','LEON','LENA','PAUL','SOFIA','ELIAS','LINA','NOAH','MARIE','MAX','LEONIE','MORITZ','CLARA','JAKOB','GRETA','TIM','JOHANNA','DAVID','LUISA','SIMON','FRIEDA','JULIAN','THEA','ANTON','NELE','OSKAR','ELLA','LEVI','MATHILDA','HENRI','ROMY','JANNIK','PIA','TOBIAS','SVENJA','MALTE','KATJA','FABIAN','NORA','SILAS'],
  pt: ['MIGUEL','MARIA','ARTUR','ALICE','GABRIEL','LAURA','BERNARDO','BEATRIZ','MATEUS','MANUELA','RAFAEL','SOFIA','TOMAS','CLARA','LUCAS','LIVIA','DAVI','HELENA','GUSTAVO','LUISA','JOAO','MARIANA','PEDRO','CATARINA','DUARTE','MATILDE','SANTIAGO','VALENTINA','NUNO','INES','RUI','LEONOR','TIAGO','CAROLINA','VICENTE','BENedita','AFONSO','MARGARIDA','SALVADOR','ANA','GONCALO','RITA','DINIS','LARA','FILIPE'],
  it: ['LEONARDO','SOFIA','FRANCESCO','GIULIA','ALESSANDRO','AURORA','LORENZO','GINEVRA','MATTIA','ALICE','TOMMASO','EMMA','GABRIELE','GIORGIA','RICCARDO','MARTINA','EDOARDO','CHIARA','ANDREA','BEATRICE','MATTEO','ANNA','DIEGO','ELENA','NICOLO','VIOLA','SAMUELE','NICOLE','PIETRO','GAIA','FILIPPO','LUDOVICA','ANTONIO','NOEMI','GIOELE','CAMILLA','MARCO','SARA','LUCA','ELISA','DAVIDE','VITTORIA','SIMONE','ARIANNA','JACOPO'],
  nl: ['DAAN','EMMA','SEM','JULIA','LUCAS','MILA','FINN','TESS','LEVI','SOPHIE','BRAM','ANNA','MILAN','LOTTE','JESSE','SAAR','THIJS','NOOR','LARS','FLEUR','TIM','EVA','RUBEN','SANNE','JORIS','ISA','SVEN','MAAIKE','KOEN','ELINE','GIJS','FEMKE','BOAZ','LIEKE','TEUN','MERel','STIJN','ROOS','JOEP','ANOUK','WOUTER','SIEN','HUGO','JASMIJN','CAS'],
  id: ['BUDI','SITI','AGUS','DEWI','RIZKI','AYU','ANDI','PUTRI','BAYU','INTAN','DIMAS','RATNA','FAJAR','MAYA','GILANG','LESTARI','HENDRA','NOVI','IRFAN','SARI','JOKO','WULAN','KURNIA','ANGGI','LUKMAN','FITRI','NANDA','RANI','OKTA','TARI','PRASETYO','YULI','RAMA','ZAHRA','SATRIO','KIRANA','TEGUH','ANIS','WAHYU','MELATI','YOGA','SEKAR','DANU','CITRA','ARIF'],
  tr: ['YUSUF','ZEYNEP','MEHMET','ELIF','MUSTAFA','AYSE','AHMET','FATMA','EMIR','HIRA','ALI','ZARA','OMER','DEFNE','BERAT','ECRIN','ARDA','ASYA','KEREM','MERYEM','CINAR','NEHIR','MIRAC','AZRA','KAAN','EYLUL','EMIN','IREM','BURAK','SELIN','ONUR','DERYA','BARIS','CEREN','KEMAL','SEDA','SERKAN','GAMZE','TOLGA','PINAR','UMUT','EBRU','VOLKAN','SEVDA','OZAN'],
  pl: ['JAKUB','ZUZANNA','ANTONI','JULIA','JAN','MAJA','SZYMON','HANNA','ALEKSANDER','LENA','FRANCISZEK','ALICJA','FILIP','AMELIA','MIKOLAJ','OLIWIA','WOJCIECH','NATALIA','KACPER','WIKTORIA','MICHAL','EMILIA','ADAM','POLA','LEON','LILIANA','MARCEL','NADIA','IGOR','KORNELIA','TOMASZ','IGA','BARTOSZ','ROKSANA','PAWEL','SANDRA','MATEUSZ','KINGA','PIOTR','MARTYNA','KRZYSZTOF','WERONIKA','DAWID','AGATA','RAFAL'],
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

// Sufijo determinista (no aleatorio: la migración debe ser reproducible).
const CH = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
function suffix(seed) {
  let s = '';
  let x = seed * 2654435761 % 2147483647;
  for (let i = 0; i < 3; i++) {
    x = (x * 48271) % 2147483647;
    s += CH[x % CH.length];
  }
  return s;
}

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
console.log(dup.length === 0
  ? '✅ display_name únicos'
  : `❌ ${dup.length} display_name duplicados: ${[...new Set(dup)].slice(0, 5)}`);
const byLevel = rows.reduce((m, r) => {
  const l = r.split("', '")[4].replace("')", '');
  m[l] = (m[l] || 0) + 1; return m;
}, {});
console.log('   niveles:', JSON.stringify(byLevel));
