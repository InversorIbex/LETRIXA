import type { Translations } from '../types'

export const it: Translations = {
  daily: {
    nameLabel: 'Il tuo nome',
    nameHint: 'Salvato solo su questo dispositivo.',
    navCta: 'Gioca alla sfida quotidiana web',
    loading: 'Caricamento tabellone…',
    timeLabel: 'Tempo',
    pointsLabel: 'Punti',
    wordsLabel: 'Parole',
    tap: 'Tocca',
    drag: 'Trascina',
    sound: 'Audio',
    muted: 'Muto',
    themeLight: 'Modalità chiara',
    themeDark: 'Modalità scura',
    home: '← Home',
    hiddenLabel: 'Parola nascosta · 7 lettere',
    hiddenBonusNow: 'bonus attuale {b}',
    hiddenNextIn: 'Un’altra lettera tra {s}s (il bonus scenderà a {b}).',
    hiddenNoMore: 'Non ci sono altre lettere da scoprire.',
    submit: 'Invia',
    clear: 'Cancella',
    finishNow: 'Termina ora',
    restart: 'Ricomincia (solo prototipo)',
    msgMin3: 'Minimo 3 lettere.',
    msgAlready: '{w} ce l’avevi già.',
    msgNotInDict: '{w} non è nel dizionario.',
    msgHidden: 'La parola nascosta! +{p} e +{b} di bonus.',
    msgSevenNotHidden: '{w}: 7 lettere, ma non è quella nascosta. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Tocca lettere adiacenti e premi Invia (o ritocca l’ultima).',
    helpDrag: 'Trascina su lettere adiacenti e rilascia.',
    foundTitle: 'Trovate · {n} di {total}',
    foundNone: 'Ancora nessuna.',
    endSummary: '{n} parole su {total} · massimo possibile {max}',
    endHiddenYes: 'parola nascosta trovata',
    endHiddenNo: 'non hai trovato {w}',
    endMissed: 'Le migliori che ti sono sfuggite',
    endPitch: 'Nell’app trovi 1 vs 1 in tempo reale, tabelloni da 4×4 a 6×6, serie giornaliera, ELO e leghe private.',
    boardTitle: 'Classifica di oggi',
    boardPlayer: 'Giocatore',
    boardPoints: 'Pt',
    boardYou: 'Tu',
    boardSample: 'Dati di esempio: la classifica reale richiede un server.',
  },
  nav: { privacy: 'Privacy', terms: 'Termini', download: 'Scarica' },
  footer: { privacy: 'Informativa sulla privacy', terms: 'Termini', contact: 'Contatto' },
  notFound: {
    title: 'Pagina non trovata',
    desc: 'Sembra che questa pagina si sia persa sul tabellone...',
    button: 'Torna alla home →',
  },
  duel: {
    title: 'Ti hanno sfidato su LETRIXA',
    descAndroid: 'Apertura della sfida… Se non hai LETRIXA installata, ti portiamo su Google Play.',
    descDesktop: 'Apri questa sfida dall’app LETRIXA sul tuo telefono Android per giocare lo stesso tabellone.',
    download: 'Scarica LETRIXA',
    challengeLabel: 'Sfida:',
  },
  join: {
    title: 'Sei stato invitato a una partita di LETRIXA',
    descAndroid: 'Apertura della partita… Se LETRIXA non è installata, ti portiamo su Google Play.',
    descDesktop: 'Unisciti dall’app LETRIXA sul tuo telefono Android inserendo questo codice.',
    download: 'Scarica LETRIXA',
    codeLabel: 'Codice:',
  },
  friend: {
    title: 'Una richiesta di amicizia su LETRIXA',
    descAndroid: 'Apertura di LETRIXA… Accetta la richiesta nell’app per diventare amici. Se non ce l’hai, ti portiamo su Google Play.',
    descDesktop: 'Qualcuno vuole essere tuo amico su LETRIXA. Apri questo link sul tuo telefono Android con LETRIXA installata per accettare.',
    download: 'Scarica LETRIXA',
    codeLabel: 'Codice:',
  },
  legal: {
    back: '← Torna alla home',
    lastUpdated: 'Ultimo aggiornamento: 1 gennaio 2026 · Versione 1.0.0',
    deleteAccount: {
      title: `Elimina account`,
      sections: [
        { title: `Dall'app (consigliato)`, body: `Apri LETRIXA → Impostazioni → Elimina account e conferma. L'eliminazione è immediata e irreversibile.` },
        { title: `Via e-mail (se hai già disinstallato l'app)`, body: `Scrivi a letrixagame@gmail.com dal tuo indirizzo, indicando il tuo nome giocatore (es. «MANU-3K7»). Elaboreremo la richiesta entro 30 giorni.` },
        { title: `Cosa viene eliminato`, body: `- Il tuo profilo (nome, avatar, identificatore del dispositivo e, per gli utenti premium, il tuo account di accesso).
- Statistiche, obiettivi, cronologia delle partite ed ELO.
- Amici, leghe private, duelli e dati di matchmaking.
- Il tuo stato premium e i dispositivi associati.` },
        { title: `Conservazione`, body: `L'eliminazione è permanente e non può essere annullata. I backup che potrebbero contenere questi dati vengono eliminati entro 90 giorni. I dati che la legge ci obbliga a conservare (es. ricevute d'acquisto) vengono conservati solo per il periodo legalmente richiesto.` },
      ],
    },
    privacy: {
      title: 'Informativa sulla privacy',
      sections: [
        {
          title: '1. Informazioni che raccogliamo',
          body: `LETRIXA è un gioco di parole che rispetta la tua privacy. Raccogliamo solo le informazioni minime necessarie al corretto funzionamento del gioco.

Informazioni memorizzate localmente sul tuo dispositivo:
- Nome del giocatore e avatar selezionato
- Statistiche di gioco (parole trovate, punteggi, serie)
- Obiettivi sbloccati
- Preferenze di lingua, audio e configurazione
- Progressi del tutorial
- Risultati della sfida quotidiana

Informazioni elaborate sul server (Supabase):
- ID del giocatore e nome pubblico (necessari per multigiocatore e classifica)
- Appartenenza a stanze e leghe attive
- Punteggi giornalieri e per stagione
- Se colleghi un account premium: email associata a Google Sign-In e stato dell'acquisto premium

NON raccogliamo:
- Numero di telefono
- Posizione GPS
- Dati dei contatti
- Altre informazioni personali identificabili`,
        },
        {
          title: '2. Come usiamo le tue informazioni',
          body: `Usiamo le informazioni raccolte esclusivamente per:
- Fornire le funzionalità del gioco (salvare progressi, statistiche)
- Consentire partite multigiocatore in tempo reale
- Calcolare classifica, stagioni e leghe personalizzate
- Convalidare l'abbonamento premium tramite Google Play Billing
- Mostrare annunci non personalizzati (Google AdMob) agli utenti non premium

NON usiamo le tue informazioni per:
- Pubblicità personalizzata senza il tuo consenso esplicito
- Vendita a terzi
- Profilazione comportamentale al di fuori del gioco
- Marketing via email`,
        },
        {
          title: '3. Conservazione dei dati',
          body: `Archiviazione locale: nome, avatar, statistiche, obiettivi e preferenze sono memorizzati sul tuo dispositivo. Se disinstalli l'app, questi dati vengono eliminati.

Archiviazione sul server (Supabase, UE/US):
- Stanze e round attivi: eliminati dopo 24 ore di inattività
- Giocatori free: se non giocano per 100 giorni consecutivi, vengono eliminati
- Giocatori premium: conservati finché l'abbonamento è attivo
- Punteggi giornalieri/stagionali: aggregati; il tuo nome pubblico è visibile nella classifica`,
        },
        {
          title: '4. Condivisione delle informazioni',
          body: `NON vendiamo né affittiamo le tue informazioni personali a terzi.

Il nome pubblico che hai scelto è visibile agli altri giocatori in:
- Stanze multigiocatore a cui partecipi
- Classifica globale e stagionale
- Leghe personalizzate a cui sei iscritto

Condividere i risultati sui social (pulsante "Condividi") è volontario e controllato da te.`,
        },
        {
          title: '5. Servizi di terze parti',
          body: `LETRIXA utilizza i seguenti servizi:

Supabase (backend, autenticazione premium, multigiocatore, classifica):
- https://supabase.com/privacy

Google Sign-In (solo per collegare un account premium):
- https://policies.google.com/privacy

Google Play Billing (acquisti premium):
- https://policies.google.com/privacy

Google AdMob (annunci non personalizzati per utenti non premium):
- https://policies.google.com/privacy

Google Firebase (analisi d'uso e report di arresti anomali/Crashlytics, solo se accetti l'analisi; può trattare un identificatore di installazione e il tuo indirizzo IP):
- https://firebase.google.com/support/privacy

Puoi reimpostare o limitare l'identificatore pubblicitario (AD_ID) nelle Impostazioni del tuo dispositivo Android.

Notifiche locali: generate sul tuo dispositivo, non inviamo dati a server esterni.`,
        },
        {
          title: '6. Diritti dell’utente (GDPR)',
          body: `Se ti trovi nell'Unione Europea, hai i seguenti diritti:
- Accesso: visualizzare i tuoi dati nella sezione Profilo
- Rettifica: modificare nome/avatar nel Profilo
- Cancellazione: elimina il tuo account e TUTTI i tuoi dati (profilo, statistiche, partite, ELO, amici, leghe, premium) da Impostazioni → Elimina account, o su https://www.letrixa.app/delete-account se hai già disinstallato l'app
- Portabilità: esportare le statistiche dal Profilo
- Opposizione: disattivare le notifiche in Impostazioni; rifiutare la pubblicità personalizzata nella finestra GDPR

Fuori dall'UE hai diritti equivalenti: California (CCPA/CPRA), Turchia (KVKK) e Indonesia (Legge sulla protezione dei dati n. 27/2022).

Per esercitare questi diritti: letrixagame@gmail.com`,
        },
        {
          title: '7. Sicurezza',
          body: `Adottiamo misure ragionevoli per proteggere le tue informazioni:
- Connessione HTTPS con tutti i servizi
- Dati locali protetti dal sistema di sicurezza del tuo dispositivo
- Token di sessione ruotati regolarmente
- Tabelle con Row Level Security (RLS) su Supabase`,
        },
        {
          title: '8. Utenti minorenni',
          body: `LETRIXA è adatto a tutte le età. Non raccogliamo intenzionalmente informazioni personali da minori di 13 anni (16 in alcuni Paesi UE).

Se sei un genitore/tutore e ritieni che tuo figlio ci abbia fornito informazioni personali, contattaci a letrixagame@gmail.com per eliminarle.`,
        },
        {
          title: '9. Modifiche a questa informativa',
          body: `Possiamo aggiornare occasionalmente questa Informativa sulla privacy. Ti informeremo di modifiche importanti tramite un avviso nell'app e, se riguardano i tuoi diritti, una nuova richiesta di consenso.`,
        },
        {
          title: '10. Contatto',
          body: `Se hai domande su questa Informativa sulla privacy o su come gestiamo i tuoi dati:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Sviluppatore: Manuel López
Sede: Ponferrada, Spagna`,
        },
      ],
    },
    terms: {
      title: 'Termini e condizioni',
      sections: [
        {
          title: '1. Accettazione dei termini',
          body: `Scaricando, installando o usando LETRIXA, accetti questi Termini e condizioni. Se non sei d'accordo, non usare l'applicazione.

Questi termini costituiscono un accordo legale tra te (l'"Utente") e LETRIXA (l'"Applicazione").`,
        },
        {
          title: '2. Descrizione del servizio',
          body: `LETRIXA è un gioco di parole gratuito (con acquisti premium opzionali) che offre:
- Modalità Allenamento singolo
- Modalità Multigiocatore in tempo reale
- Modalità Duello (sfida asincrona 1v1)
- Modalità contro i Bot (un giocatore, 17 avversari)
- Sfida quotidiana
- Classifica globale e stagioni
- Leghe personalizzate (premium)
- Sistema di obiettivi e statistiche
- Supporto per 12 lingue

L'applicazione è fornita "così com'è" e ci riserviamo il diritto di modificare, sospendere o interrompere qualsiasi aspetto del servizio in qualsiasi momento.`,
        },
        {
          title: '3. Uso consentito',
          body: `È consentito:
- Giocare da soli o con gli amici
- Condividere i tuoi risultati sui social
- Usare l'app su più dispositivi
- Partecipare alla sfida quotidiana e alla classifica globale

NON è consentito:
- Usare bot o strumenti automatici
- Tentare di hackerare o sfruttare vulnerabilità
- Condividere contenuti offensivi
- Impersonare altri giocatori
- Vendere o trasferire il tuo account o i tuoi dati`,
        },
        {
          title: '4. Acquisti premium',
          body: `LETRIXA offre un acquisto premium tramite Google Play Billing:
- Senza pubblicità
- Accesso alla creazione di leghe personalizzate
- Altre funzioni premium annunciate nell'app

Gli acquisti sono gestiti da Google Play e regolati dai termini di Google Play. I rimborsi seguono la politica di Google Play.`,
        },
        {
          title: '5. Proprietà intellettuale',
          body: `Tutti i diritti di LETRIXA — design, codice, loghi, grafica, nome e meccaniche — appartengono allo sviluppatore (Manuel López) e sono protetti dalle leggi sulla proprietà intellettuale.

Dizionari di parole: provengono da fonti pubbliche e open source.`,
        },
        {
          title: '6. Contenuti dell’utente',
          body: `Risultati condivisi: condividendo il tuo risultato della Sfida quotidiana mantieni tutti i diritti sul tuo contenuto e ci concedi il permesso di mostrare statistiche anonime. Sei responsabile dei contenuti che condividi.

Non siamo responsabili di come i social network usano i tuoi contenuti condivisi.`,
        },
        {
          title: '7. Modalità multigiocatore e leghe',
          body: `Sii rispettoso con gli altri giocatori. Non usare nomi offensivi. Le stanze scadono dopo 24 ore di inattività. Non garantiamo una disponibilità del server al 100%.

Condotta vietata: linguaggio offensivo, tentativi di interrompere le partite, uso di exploit o hack. La violazione può comportare la rimozione del tuo accesso al multigiocatore.`,
        },
        {
          title: '8. Limitazione di responsabilità',
          body: `LETRIXA è fornito "COSÌ COM'È" senza garanzie di alcun tipo.

NON siamo responsabili della perdita di dati dovuta alla disinstallazione, di interruzioni del servizio multigiocatore, di incompatibilità con i dispositivi, della perdita di serie o statistiche per errori tecnici, né di danni indiretti o consequenziali.`,
        },
        {
          title: '9. Privacy',
          body: `La tua privacy è importante. Leggi la nostra Informativa sulla privacy per capire quali dati raccogliamo, come li usiamo e i tuoi diritti ai sensi del GDPR. L'Informativa sulla privacy è parte integrante di questi Termini: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Modifiche',
          body: `Ci riserviamo il diritto di modificare questi Termini in qualsiasi momento. Ti informeremo di modifiche importanti tramite avviso nell'app e aggiornamento della data "Ultimo aggiornamento". L'uso continuato dopo le modifiche costituisce accettazione dei nuovi termini.`,
        },
        {
          title: '11. Risoluzione',
          body: `Puoi smettere di usare LETRIXA in qualsiasi momento disinstallando l'app. Possiamo sospendere il tuo accesso se violi questi termini, o interrompere il servizio con preavviso.

La disinstallazione elimina tutti i tuoi dati locali. Per eliminare anche i dati associati sul server scrivi a letrixagame@gmail.com.`,
        },
        {
          title: '12. Risoluzione delle controversie',
          body: `Questi termini sono regolati dalle leggi della Spagna. Qualsiasi controversia sarà risolta presso i tribunali di Ponferrada, Spagna. Prima di ricorrere ai tribunali, cercheremo di risolvere le controversie tramite mediazione in buona fede.`,
        },
        {
          title: '13. Separabilità',
          body: `Se una parte di questi Termini è ritenuta non valida o inapplicabile, il resto rimane pienamente valido ed efficace.`,
        },
        {
          title: '14. Contatto',
          body: `Per domande su questi Termini e condizioni:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Sviluppatore: Manuel López
Sede: Ponferrada, Spagna`,
        },
      ],
    },
  },
}
