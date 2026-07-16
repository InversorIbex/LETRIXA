// Añade las claves del emparejamiento a los 12 JSON de l10n, conservando el
// formato (2 espacios) y sin duplicar claves ya presentes.
import { readFileSync, writeFileSync } from 'fs';
import { join } from 'path';

const DIR = process.argv[2];

const KEYS = {
  app_es: {
    mmHubTitle: 'Contra otros jugadores',
    mmHubDesc: 'Te emparejamos con alguien de tu nivel. Suma o resta ELO.',
    mmSearching: 'Buscando rival…',
    mmSearchingHint: 'Priorizamos jugadores de tu nivel',
    mmError: 'No se pudo buscar rival. Inténtalo de nuevo.',
  },
  app_en_US: {
    mmHubTitle: 'Against other players',
    mmHubDesc: 'We match you with someone at your level. Your ELO goes up or down.',
    mmSearching: 'Finding an opponent…',
    mmSearchingHint: 'We prioritise players at your level',
    mmError: "Couldn't find an opponent. Please try again.",
  },
  app_en_GB: {
    mmHubTitle: 'Against other players',
    mmHubDesc: 'We match you with someone at your level. Your ELO goes up or down.',
    mmSearching: 'Finding an opponent…',
    mmSearchingHint: 'We prioritise players at your level',
    mmError: "Couldn't find an opponent. Please try again.",
  },
  app_fr: {
    mmHubTitle: 'Contre d’autres joueurs',
    mmHubDesc: 'On vous associe à un joueur de votre niveau. Votre ELO monte ou descend.',
    mmSearching: 'Recherche d’un adversaire…',
    mmSearchingHint: 'Nous privilégions les joueurs de votre niveau',
    mmError: 'Impossible de trouver un adversaire. Réessayez.',
  },
  app_de: {
    mmHubTitle: 'Gegen andere Spieler',
    mmHubDesc: 'Wir suchen dir jemanden auf deinem Niveau. Dein ELO steigt oder fällt.',
    mmSearching: 'Gegner wird gesucht…',
    mmSearchingHint: 'Wir bevorzugen Spieler auf deinem Niveau',
    mmError: 'Kein Gegner gefunden. Bitte erneut versuchen.',
  },
  app_it: {
    mmHubTitle: 'Contro altri giocatori',
    mmHubDesc: 'Ti abbiniamo a qualcuno del tuo livello. L’ELO sale o scende.',
    mmSearching: 'Ricerca avversario…',
    mmSearchingHint: 'Diamo priorità ai giocatori del tuo livello',
    mmError: 'Impossibile trovare un avversario. Riprova.',
  },
  app_pt_BR: {
    mmHubTitle: 'Contra outros jogadores',
    mmHubDesc: 'Buscamos alguém do seu nível. Seu ELO sobe ou desce.',
    mmSearching: 'Procurando adversário…',
    mmSearchingHint: 'Priorizamos jogadores do seu nível',
    mmError: 'Não foi possível encontrar adversário. Tente de novo.',
  },
  app_pt_PT: {
    mmHubTitle: 'Contra outros jogadores',
    mmHubDesc: 'Procuramos alguém do teu nível. O teu ELO sobe ou desce.',
    mmSearching: 'A procurar adversário…',
    mmSearchingHint: 'Damos prioridade a jogadores do teu nível',
    mmError: 'Não foi possível encontrar adversário. Tenta novamente.',
  },
  app_nl: {
    mmHubTitle: 'Tegen andere spelers',
    mmHubDesc: 'We koppelen je aan iemand van jouw niveau. Je ELO stijgt of daalt.',
    mmSearching: 'Tegenstander zoeken…',
    mmSearchingHint: 'We geven voorrang aan spelers van jouw niveau',
    mmError: 'Geen tegenstander gevonden. Probeer het opnieuw.',
  },
  app_id: {
    mmHubTitle: 'Lawan pemain lain',
    mmHubDesc: 'Kami carikan lawan selevel kamu. ELO kamu naik atau turun.',
    mmSearching: 'Mencari lawan…',
    mmSearchingHint: 'Kami utamakan pemain selevel kamu',
    mmError: 'Tidak menemukan lawan. Coba lagi.',
  },
  app_tr: {
    mmHubTitle: 'Diğer oyunculara karşı',
    mmHubDesc: 'Seni seviyene uygun biriyle eşleştiririz. ELO’n yükselir ya da düşer.',
    mmSearching: 'Rakip aranıyor…',
    mmSearchingHint: 'Seviyene yakın oyunculara öncelik veriyoruz',
    mmError: 'Rakip bulunamadı. Tekrar dene.',
  },
  app_pl: {
    mmHubTitle: 'Przeciw innym graczom',
    mmHubDesc: 'Dobierzemy kogoś na twoim poziomie. Twoje ELO rośnie albo spada.',
    mmSearching: 'Szukanie przeciwnika…',
    mmSearchingHint: 'Priorytet mają gracze na twoim poziomie',
    mmError: 'Nie znaleziono przeciwnika. Spróbuj ponownie.',
  },
};

// Inserción TEXTUAL (antes de la llave final) en vez de reescribir el JSON:
// reserializar reordenaría/reformatearía ficheros de 1000+ líneas y el diff
// sería ilegible.
let added = 0;
for (const [file, keys] of Object.entries(KEYS)) {
  const path = join(DIR, `${file}.json`);
  const raw = readFileSync(path, 'utf8');
  const existing = JSON.parse(raw); // valida que el fichero está sano

  const missing = Object.entries(keys).filter(([k]) => !(k in existing));
  if (missing.length === 0) {
    console.log(`${file}: ya tenía las claves`);
    continue;
  }

  const end = raw.lastIndexOf('}');
  const head = raw.slice(0, end).replace(/\s*$/, '');
  const block = missing
    .map(([k, v]) => `  ${JSON.stringify(k)}: ${JSON.stringify(v)}`)
    .join(',\n');
  const out = `${head},\n${block}\n}\n`;

  JSON.parse(out); // no escribir nunca un JSON roto
  writeFileSync(path, out);
  added += missing.length;
  console.log(`${file}: +${missing.length} claves`);
}
console.log(`\n${added} claves añadidas`);
