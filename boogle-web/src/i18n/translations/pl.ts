import type { Translations } from '../types'

export const pl: Translations = {
  seo: {
    title: 'LETRIXA — Gry słowne za darmo, online po polsku',
    description: 'Gry słowne za darmo po polsku: łącz litery w słowa, graj online ze znajomymi, pojedynki 1v1, codzienne wyzwanie i ligi. Bez reklam w wersji premium. 12 języków.',
    keywords: 'gry słowne, gry słowne online, gry słowne online za darmo, gra w słowa, gra w słowa po polsku, gry słowne po polsku, gry słowne dla dorosłych, darmowa gra słowna, gra słowna dla wielu graczy, gra w słowa na 5 liter, literaki, boggle',
  },
  daily: {
    nameLabel: 'Twoja nazwa',
    nameHint: 'Zapisane tylko na tym urządzeniu.',
    navCta: 'Zagraj w codzienne wyzwanie web',
    loading: 'Ładowanie planszy…',
    timeLabel: 'Czas',
    pointsLabel: 'Punkty',
    wordsLabel: 'Słowa',
    tap: 'Dotyk',
    drag: 'Przeciąganie',
    sound: 'Dźwięk',
    muted: 'Wyciszone',
    themeLight: 'Tryb jasny',
    themeDark: 'Tryb ciemny',
    home: '← Start',
    hiddenLabel: 'Ukryte słowo · 7 liter',
    hiddenBonusNow: 'obecny bonus {b}',
    hiddenNextIn: 'Kolejna litera za {s}s (bonus spadnie do {b}).',
    hiddenNoMore: 'Nie ma już liter do odkrycia.',
    submit: 'Wyślij',
    clear: 'Wyczyść',
    finishNow: 'Zakończ teraz',
    restart: 'Zacznij od nowa (tylko prototyp)',
    msgMin3: 'Minimum 3 litery.',
    msgAlready: '{w} już masz.',
    msgNotInDict: '{w} nie ma w słowniku.',
    msgHidden: 'Ukryte słowo! +{p} i +{b} bonusu.',
    msgSevenNotHidden: '{w}: 7 liter, ale to nie ukryte słowo. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Dotykaj sąsiednich liter i naciśnij Wyślij (albo dotknij ponownie ostatniej).',
    helpDrag: 'Przeciągnij po sąsiednich literach i puść.',
    foundTitle: 'Znalezione · {n} z {total}',
    foundNone: 'Jeszcze żadnego.',
    endSummary: '{n} z {total} słów · maksimum {max}',
    endHiddenYes: 'ukryte słowo znalezione',
    endHiddenNo: 'nie znalazłeś {w}',
    endMissed: 'Najlepsze, które przegapiłeś',
    endPitch: 'W aplikacji masz 1 vs 1 na żywo, plansze 4×4 do 6×6, codzienną passę, ELO i ligi prywatne.',
    boardTitle: 'Dzisiejszy ranking',
    boardPlayer: 'Gracz',
    boardPoints: 'Pkt',
    boardYou: 'Ty',
    boardSample: 'Dane przykładowe: prawdziwy ranking wymaga serwera.',
  },
  nav: { privacy: 'Prywatność', terms: 'Regulamin', download: 'Pobierz' },
  footer: { privacy: 'Polityka prywatności', terms: 'Regulamin', contact: 'Kontakt' },
  hero: {
    badge: 'Dostępne w Google Play',
    titleLine1: 'Gry słowne za darmo.',
    titleLine2: 'Graj ze znajomymi.',
    desc: 'Gra w słowa w stylu Boggle, w której łączysz litery na planszy w słowa: tryb wieloosobowy online w czasie rzeczywistym, pojedynki 1v1, tryb przeciw botom, codzienne wyzwanie i ligi prywatne. 12 języków, 100 osiągnięć, globalny ranking.',
    ctaSecondary: 'Dowiedz się więcej',
    scrollCue: 'Przewiń',
  },
  playStore: { label: 'POBIERZ Z', googlePlay: 'Google Play' },
  stats: { languages: 'języków', achievements: 'osiągnięć', levels: 'poziomów', words: 'słów' },
  modes: {
    kicker: 'Tryby gry',
    titleStart: 'Sześć sposobów ',
    titleHighlight: 'na grę',
    lead: 'Solo, przeciw botom, na czas albo przeciw przyjaciołom. To ty wybierasz, jak rywalizować.',
    list: [
      {
        tag: 'Przeciw nieznajomym · ELO',
        title: '1 na 1 na żywo',
        desc: 'Od razu łączymy Cię z przeciwnikiem na Twoim poziomie — na żywo. Każda partia podnosi lub obniża Twoje ELO i rangę.',
        features: ['Matchmaking ELO', 'Gra na żywo', 'Od Brązu do Legendy'],
      },
      {
        tag: 'Do 8 graczy',
        title: 'Tryb wieloosobowy',
        desc: 'Utwórz pokój z kodem QR. Udostępnij go znajomym i rywalizujcie w 5 rundach na wspólnej planszy z rankingiem na żywo.',
        features: ['Prywatne pokoje z QR', '5 zsynchronizowanych rund', 'Ranking w czasie rzeczywistym'],
      },
      {
        tag: 'Asynchroniczne wyzwanie 1v1',
        title: 'Pojedynek',
        desc: 'Rzuć wyzwanie znajomemu: udostępnij link, zagrajcie tę samą planszę, kiedy chcecie, a wyniki zostaną porównane.',
        features: ['Udostępnij przez link', 'Ta sama plansza', 'Do 6 dni na odpowiedź'],
      },
      {
        tag: '17 rywali · 4 poziomy',
        title: 'Tryb Bot',
        desc: 'Graj solo przeciw 17 przeciwnikom z własną osobowością, od Łatwego do Eksperta. Awansuj na poziomy (1 do 100), zdobywając punkty przeciw każdemu botowi.',
        features: ['Od Łatwego do Eksperta', 'Progresja poziomów', 'Gwiazdki i osiągnięcia'],
      },
      {
        tag: 'Jedno słowo dziennie',
        title: 'Codzienne wyzwanie',
        desc: 'Jedno ukryte 7-literowe słowo. 5 prób, by je odgadnąć. Utrzymaj swoją codzienną serię i podziel się wynikiem.',
        features: ['To samo globalne wyzwanie', 'Codzienna seria', 'Udostępnij wynik'],
      },
      {
        tag: 'Ćwicz solo',
        title: 'Tryb solo',
        desc: 'Plansze 4×4, 5×5 i 6×6 w trybie klasycznym, nieskończonym lub odkrywcy. We własnym tempie poprawiaj statystyki.',
        features: ['3 tryby · 3 rozmiary', 'Bez presji czasu', 'Podpowiedzi i słowa bonusowe'],
      },
    ],
  },
  showcase: {
    badge: 'Stworzone na telefon',
    titleStart: 'Nowoczesny wygląd, ',
    titleHighlight: 'intuicyjne sterowanie',
    desc: 'Przeciągaj, aby łączyć litery, lub dotykaj je pojedynczo. Własna maskotka, efekty dźwiękowe, wibracje, dopracowane animacje. Dopracowane doświadczenie, które szanuje twój czas.',
    items: [
      'Błyskawiczne czasy ładowania',
      'Bez obowiązkowego logowania — zacznij od razu',
      'Opcjonalna jednorazowa płatność premium (nie subskrypcja)',
    ],
  },
  features: {
    kicker: 'Funkcje',
    titleLine1: 'Wszystko, czego potrzebujesz',
    titleLine2: 'i nic zbędnego',
    lead: 'Bez bzdur. Bez sztuczek. Tylko słowa, rywalizacja i zabawa.',
    list: [
      { title: 'Globalny ranking', desc: 'Każda partia zmienia Twoje ELO. Wspinaj się w rangach od Brązu do Legendy, sezon po sezonie.' },
      { title: 'Znajomi', desc: 'Dodawaj znajomych, sprawdzaj ich ELO i wyzywaj ich, kiedy chcesz.' },
      { title: 'Ligi prywatne', desc: 'Utwórz swoją ligę (premium) na 7, 14 lub 30 dni. Udostępnij kod swojej grupie.' },
      { title: '12 języków', desc: 'Hiszpański, angielski (US/UK), francuski, niemiecki, włoski, portugalski (BR/PT), niderlandzki, indonezyjski, turecki i polski. Prawdziwe słowniki.' },
      { title: '100 osiągnięć · 15 poz.', desc: 'System progresji nagradzający każde znalezione słowo.' },
      { title: 'Bez wymuszonego logowania', desc: 'Zacznij grać od razu. Załóż konto tylko, jeśli chcesz synchronizować.' },
      { title: 'Premium jednorazowo', desc: 'To nie subskrypcja. Jedna płatność usuwa reklamy i odblokowuje ligi prywatne.' },
    ],
  },
  premium: {
    badge: 'Płatność jednorazowa · Nie subskrypcja',
    titleLine1: 'Bez reklam.',
    titleLine2: 'Twórz własne ligi.',
    desc: 'Jedna płatność usuwa reklamy na zawsze i odblokowuje tworzenie prywatnych lig na 7, 14 lub 30 dni, aby rzucić wyzwanie grupie znajomych.',
  },
  faq: {
    kicker: 'Pytania',
    title: 'Najczęstsze pytania',
    lead: 'Jeśli masz więcej, napisz do nas.',
    items: [
      { q: 'Czy jest darmowa?', a: 'Tak. Aplikacja jest darmowa z reklamami. Plan premium to jednorazowa płatność (nie subskrypcja) i usuwa reklamy + odblokowuje ligi prywatne.' },
      { q: 'Czy potrzebuję konta?', a: 'Nie. Zacznij grać od razu. Jeśli chcesz synchronizować statystyki między urządzeniami lub piąć się w globalnym rankingu, możesz się zarejestrować.' },
      { q: 'W jakich językach jest dostępna?', a: 'Hiszpański, angielski (US i UK), francuski, niemiecki, włoski, portugalski (Brazylia i Portugalia), niderlandzki, indonezyjski, turecki i polski. Każdy język ma własny słownik.' },
      { q: 'Czy działa offline?', a: 'Tryb treningu, codzienne wyzwanie i tryb przeciw botom działają offline po pobraniu słownika. Tryb wieloosobowy w czasie rzeczywistym i pojedynki wymagają połączenia.' },
      { q: 'Czy będzie wersja na iPhone’a?', a: 'Na razie tylko Android. iOS jest rozważany w przyszłych wersjach.' },
      { q: 'Jak liczona jest punktacja?', a: 'Każde słowo daje punkty według długości: 3 litery = 1 pkt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 i 8 lub więcej = 15 pkt. Im dłuższe słowo, tym więcej punktów.' },
    ],
  },
  finalCta: {
    titleStart: 'Gotów ',
    titleHighlight: 'znajdować słowa?',
    desc: 'Pobierz LETRIXA za darmo na swój Android. Bez logowania, bez czekania, bez bzdur.',
    releaseNote: 'Już dostępne w Google Play.',
  },
  notFound: {
    title: 'Nie znaleziono strony',
    desc: 'Wygląda na to, że ta strona zgubiła się na planszy...',
    button: 'Powrót na stronę główną →',
  },
  duel: {
    title: 'Rzucono ci wyzwanie w LETRIXA',
    descAndroid: 'Otwieranie wyzwania… Jeśli nie masz zainstalowanej LETRIXA, przeniesiemy cię do Google Play.',
    descDesktop: 'Otwórz to wyzwanie w aplikacji LETRIXA na telefonie z Androidem, aby zagrać tę samą planszę.',
    download: 'Pobierz LETRIXA',
    challengeLabel: 'Wyzwanie:',
  },
  join: {
    title: 'Zaproszono Cię do gry LETRIXA',
    descAndroid: 'Otwieranie gry… Jeśli nie masz LETRIXA, przeniesiemy Cię do Google Play.',
    descDesktop: 'Dołącz z aplikacji LETRIXA na telefonie z Androidem, wpisując ten kod.',
    download: 'Pobierz LETRIXA',
    codeLabel: 'Kod:',
  },
  friend: {
    title: 'Zaproszenie do znajomych w LETRIXA',
    descAndroid: 'Otwieranie LETRIXA… Zaakceptuj zaproszenie w aplikacji, aby zostać znajomymi. Jeśli jej nie masz, zabierzemy Cię do Google Play.',
    descDesktop: 'Ktoś chce zostać Twoim znajomym w LETRIXA. Otwórz ten link na telefonie z Androidem z zainstalowaną LETRIXA, aby zaakceptować.',
    download: 'Pobierz LETRIXA',
    codeLabel: 'Kod:',
  },
  legal: {
    back: '← Powrót na stronę główną',
    lastUpdated: 'Ostatnia aktualizacja: 1 stycznia 2026 · Wersja 1.0.0',
    deleteAccount: {
      title: `Usuń konto`,
      sections: [
        { title: `W aplikacji (zalecane)`, body: `Otwórz LETRIXA → Ustawienia → Usuń konto i potwierdź. Usunięcie jest natychmiastowe i nieodwracalne.` },
        { title: `E-mailem (jeśli już odinstalowałeś aplikację)`, body: `Napisz na letrixagame@gmail.com ze swojego adresu, podając swoją nazwę gracza (np. «MANU-3K7»). Rozpatrzymy prośbę w ciągu 30 dni.` },
        { title: `Co zostaje usunięte`, body: `- Twój profil (nazwa, awatar, identyfikator urządzenia oraz, dla użytkowników premium, konto logowania).
- Statystyki, osiągnięcia, historia gier i ELO.
- Znajomi, prywatne ligi, pojedynki i dane matchmakingu.
- Twój status premium i powiązane urządzenia.` },
        { title: `Przechowywanie`, body: `Usunięcie jest trwałe i nieodwracalne. Kopie zapasowe mogące zawierać te dane są usuwane w ciągu 90 dni. Dane, które musimy przechowywać zgodnie z prawem (np. dowody zakupu), są przechowywane tylko przez wymagany prawem okres.` },
      ],
    },
    privacy: {
      title: 'Polityka prywatności',
      sections: [
        {
          title: '1. Informacje, które zbieramy',
          body: `LETRIXA to gra słowna, która szanuje twoją prywatność. Zbieramy tylko minimum informacji niezbędnych do prawidłowego działania gry.

Informacje przechowywane lokalnie na twoim urządzeniu:
- Nazwa gracza i wybrany awatar
- Statystyki gry (znalezione słowa, wyniki, serie)
- Odblokowane osiągnięcia
- Preferencje języka, dźwięku i konfiguracji
- Postęp samouczka
- Wyniki codziennego wyzwania

Informacje przetwarzane na serwerze (Supabase):
- Identyfikator gracza i nazwa publiczna (potrzebne do trybu wieloosobowego i rankingu)
- Przynależność do aktywnych pokoi i lig
- Wyniki dzienne i sezonowe
- Jeśli powiążesz konto premium: e-mail powiązany z Google Sign-In i status zakupu premium

NIE zbieramy:
- Numeru telefonu
- Lokalizacji GPS
- Danych kontaktów
- Innych danych pozwalających na identyfikację`,
        },
        {
          title: '2. Jak wykorzystujemy twoje informacje',
          body: `Zebrane informacje wykorzystujemy wyłącznie do:
- Zapewnienia funkcji gry (zapis postępów, statystyk)
- Umożliwienia rozgrywek wieloosobowych w czasie rzeczywistym
- Obliczania rankingu, sezonów i lig niestandardowych
- Weryfikacji subskrypcji premium w Google Play Billing
- Wyświetlania reklam niespersonalizowanych (Google AdMob) użytkownikom bez premium

NIE wykorzystujemy twoich informacji do:
- Reklam spersonalizowanych bez twojej wyraźnej zgody
- Sprzedaży osobom trzecim
- Profilowania behawioralnego poza grą
- Marketingu e-mailowego`,
        },
        {
          title: '3. Przechowywanie danych',
          body: `Przechowywanie lokalne: nazwa, awatar, statystyki, osiągnięcia i preferencje są przechowywane na twoim urządzeniu. Po odinstalowaniu aplikacji te dane są usuwane.

Przechowywanie na serwerze (Supabase, UE/USA):
- Aktywne pokoje i rundy: usuwane po 24 godzinach braku aktywności
- Gracze darmowi: jeśli nie grają przez 100 kolejnych dni, są usuwani
- Gracze premium: zachowywani, dopóki subskrypcja jest aktywna
- Wyniki dzienne/sezonowe: zagregowane; twoja nazwa publiczna jest widoczna w rankingu`,
        },
        {
          title: '4. Udostępnianie informacji',
          body: `NIE sprzedajemy ani nie wynajmujemy twoich danych osobowych osobom trzecim.

Wybrana przez ciebie nazwa publiczna jest widoczna dla innych graczy w:
- Pokojach wieloosobowych, w których uczestniczysz
- Rankingu globalnym i sezonowym
- Ligach niestandardowych, do których jesteś zapisany

Udostępnianie wyników w mediach społecznościowych (przycisk „Udostępnij") jest dobrowolne i kontrolowane przez ciebie.`,
        },
        {
          title: '5. Usługi stron trzecich',
          body: `LETRIXA korzysta z następujących usług:

Supabase (backend, uwierzytelnianie premium, tryb wieloosobowy, ranking):
- https://supabase.com/privacy

Google Sign-In (tylko do powiązania konta premium):
- https://policies.google.com/privacy

Google Play Billing (zakupy premium):
- https://policies.google.com/privacy

Google AdMob (reklamy niespersonalizowane dla użytkowników bez premium):
- https://policies.google.com/privacy

Google Firebase (analiza użytkowania i raporty awarii/Crashlytics, tylko jeśli zaakceptujesz analitykę; może przetwarzać identyfikator instalacji i twój adres IP):
- https://firebase.google.com/support/privacy

Identyfikator reklamowy (AD_ID) możesz zresetować lub ograniczyć w Ustawieniach swojego urządzenia z Androidem.

Powiadomienia lokalne: generowane na twoim urządzeniu, nie wysyłamy danych do serwerów zewnętrznych.`,
        },
        {
          title: '6. Prawa użytkownika (RODO)',
          body: `Jeśli znajdujesz się w Unii Europejskiej, przysługują ci następujące prawa:
- Dostęp: wgląd w swoje dane w sekcji Profil
- Sprostowanie: zmiana nazwy/awatara w Profilu
- Usunięcie: usuń swoje konto i WSZYSTKIE dane (profil, statystyki, gry, ELO, znajomi, ligi, premium) w Ustawienia → Usuń konto lub na https://www.letrixa.app/delete-account, jeśli już odinstalowałeś aplikację
- Przenoszenie: eksport statystyk z Profilu
- Sprzeciw: wyłączenie powiadomień w Ustawieniach; odrzucenie reklam spersonalizowanych w oknie RODO

Poza UE masz równoważne prawa: Kalifornia (CCPA/CPRA), Turcja (KVKK) i Indonezja (ustawa o ochronie danych nr 27/2022).

Aby skorzystać z tych praw: letrixagame@gmail.com`,
        },
        {
          title: '7. Bezpieczeństwo',
          body: `Podejmujemy rozsądne środki, aby chronić twoje informacje:
- Połączenie HTTPS ze wszystkimi usługami
- Dane lokalne chronione przez system bezpieczeństwa twojego urządzenia
- Regularnie rotowane tokeny sesji
- Tabele z Row Level Security (RLS) w Supabase`,
        },
        {
          title: '8. Użytkownicy niepełnoletni',
          body: `LETRIXA jest odpowiednia dla wszystkich grup wiekowych. Nie zbieramy świadomie danych osobowych dzieci poniżej 13 lat (16 w niektórych krajach UE).

Jeśli jesteś rodzicem/opiekunem i uważasz, że twoje dziecko przekazało nam dane osobowe, skontaktuj się z nami pod letrixagame@gmail.com w celu ich usunięcia.`,
        },
        {
          title: '9. Zmiany w niniejszej polityce',
          body: `Od czasu do czasu możemy aktualizować niniejszą Politykę prywatności. O istotnych zmianach poinformujemy cię komunikatem w aplikacji, a jeśli wpłyną one na twoje prawa — nową prośbą o zgodę.`,
        },
        {
          title: '10. Kontakt',
          body: `Jeśli masz pytania dotyczące niniejszej Polityki prywatności lub sposobu przetwarzania twoich danych:

E-mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Deweloper: Manuel López
Lokalizacja: Ponferrada, Hiszpania`,
        },
      ],
    },
    terms: {
      title: 'Regulamin',
      sections: [
        {
          title: '1. Akceptacja warunków',
          body: `Pobierając, instalując lub korzystając z LETRIXA, akceptujesz niniejszy Regulamin. Jeśli się nie zgadzasz, nie korzystaj z aplikacji.

Niniejszy regulamin stanowi umowę prawną między tobą („Użytkownikiem") a LETRIXA („Aplikacją").`,
        },
        {
          title: '2. Opis usługi',
          body: `LETRIXA to darmowa gra słowna (z opcjonalnymi zakupami premium), która oferuje:
- Tryb Trening solo
- Tryb Wieloosobowy w czasie rzeczywistym
- Tryb Pojedynek (asynchroniczne wyzwanie 1v1)
- Tryb przeciw Botom (jeden gracz, 17 przeciwników)
- Codzienne wyzwanie
- Ranking globalny i sezony
- Ligi niestandardowe (premium)
- System osiągnięć i statystyk
- Obsługę 12 języków

Aplikacja jest dostarczana „tak jak jest" i zastrzegamy sobie prawo do modyfikacji, zawieszenia lub zaprzestania dowolnego aspektu usługi w dowolnym momencie.`,
        },
        {
          title: '3. Dozwolone użycie',
          body: `Dozwolone jest:
- Granie solo lub ze znajomymi
- Udostępnianie wyników w mediach społecznościowych
- Korzystanie z aplikacji na wielu urządzeniach
- Udział w codziennym wyzwaniu i rankingu globalnym

NIE jest dozwolone:
- Używanie botów lub narzędzi automatycznych
- Próby hakowania lub wykorzystywania luk
- Udostępnianie treści obraźliwych
- Podszywanie się pod innych graczy
- Sprzedaż lub przekazywanie konta albo danych`,
        },
        {
          title: '4. Zakupy premium',
          body: `LETRIXA oferuje zakup premium za pośrednictwem Google Play Billing:
- Bez reklam
- Dostęp do tworzenia lig niestandardowych
- Inne funkcje premium ogłaszane w aplikacji

Zakupy są przetwarzane przez Google Play i podlegają warunkom Google Play. Zwroty odbywają się zgodnie z polityką Google Play.`,
        },
        {
          title: '5. Własność intelektualna',
          body: `Wszelkie prawa do LETRIXA — projekt, kod, logo, grafika, nazwa i mechanika — należą do dewelopera (Manuel López) i są chronione prawem własności intelektualnej.

Słowniki słów: pochodzą ze źródeł publicznych i open source.`,
        },
        {
          title: '6. Treści użytkownika',
          body: `Udostępniane wyniki: udostępniając wynik Codziennego wyzwania, zachowujesz wszelkie prawa do swojej treści i udzielasz nam zgody na wyświetlanie anonimowych statystyk. Jesteś odpowiedzialny za udostępniane treści.

Nie odpowiadamy za sposób, w jaki sieci społecznościowe wykorzystują twoją udostępnioną treść.`,
        },
        {
          title: '7. Tryb wieloosobowy i ligi',
          body: `Szanuj innych graczy. Nie używaj obraźliwych nazw. Pokoje wygasają po 24 godzinach braku aktywności. Nie gwarantujemy 100% dostępności serwera.

Zabronione zachowania: obraźliwy język, próby zakłócania rozgrywek, używanie exploitów lub hacków. Naruszenie może skutkować odebraniem dostępu do trybu wieloosobowego.`,
        },
        {
          title: '8. Ograniczenie odpowiedzialności',
          body: `LETRIXA jest dostarczana „TAK JAK JEST", bez gwarancji jakiegokolwiek rodzaju.

NIE odpowiadamy za utratę danych w wyniku odinstalowania, przerwy w usłudze wieloosobowej, niezgodności z urządzeniami, utratę serii lub statystyk z powodu błędów technicznych ani za szkody pośrednie lub wtórne.`,
        },
        {
          title: '9. Prywatność',
          body: `Twoja prywatność jest ważna. Przeczytaj naszą Politykę prywatności, aby zrozumieć, jakie dane zbieramy, jak je wykorzystujemy i jakie masz prawa na mocy RODO. Polityka prywatności stanowi integralną część niniejszego Regulaminu: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Zmiany',
          body: `Zastrzegamy sobie prawo do zmiany niniejszego Regulaminu w dowolnym momencie. O istotnych zmianach poinformujemy cię komunikatem w aplikacji oraz aktualizacją daty „Ostatnia aktualizacja". Dalsze korzystanie po zmianach oznacza akceptację nowych warunków.`,
        },
        {
          title: '11. Zakończenie',
          body: `Możesz przestać korzystać z LETRIXA w dowolnym momencie, odinstalowując aplikację. Możemy zawiesić twój dostęp, jeśli naruszysz niniejszy regulamin, lub zakończyć usługę z wcześniejszym powiadomieniem.

Odinstalowanie usuwa wszystkie twoje dane lokalne. Aby usunąć również powiązane dane na serwerze, napisz na letrixagame@gmail.com.`,
        },
        {
          title: '12. Rozstrzyganie sporów',
          body: `Niniejszy regulamin podlega prawu hiszpańskiemu. Wszelkie spory będą rozstrzygane przez sądy w Ponferrada, Hiszpania. Przed skierowaniem sprawy do sądu spróbujemy rozwiązać spory w drodze mediacji w dobrej wierze.`,
        },
        {
          title: '13. Rozdzielność postanowień',
          body: `Jeśli jakakolwiek część niniejszego Regulaminu zostanie uznana za nieważną lub niewykonalną, pozostała część pozostaje w pełni obowiązująca.`,
        },
        {
          title: '14. Kontakt',
          body: `W sprawie pytań dotyczących niniejszego Regulaminu:

E-mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Deweloper: Manuel López
Lokalizacja: Ponferrada, Hiszpania`,
        },
      ],
    },
  },
}
