import type { SiteContent } from '../types'

export const pl: SiteContent = {
  promo: {
    badge: 'REKLAMY USUNIĘTE',
    strip: 'Dołącz przed 31 grudnia, a Premium będzie Twoje za darmo na zawsze.',
    title: 'Żegnajcie, reklamy. I Premium za darmo na zawsze.',
    desc: 'LETRIXA nie wyświetla już reklam: żadnych banerów ani reklam między partiami. A każdy, kto dołączy przed 31 grudnia — dotychczasowi i nowi gracze — ma Premium za darmo na zawsze, bez płacenia i bez rejestracji. Kto przyjdzie później, będzie musiał je kupić.',
    points: ['Prywatne ligi', 'Pokoje do 10 graczy', 'Nielimitowane gry wieloosobowe', 'Nazwa bez sufiksu', 'Ekskluzywne boty', 'Kopia w chmurze'],
    cta: 'Pobierz za darmo z Google Play',
  },
  ui: {
    skipToContent: 'Przejdź do treści',
    menu: 'Menu',
    language: 'Język',
    navGames: 'Menu główne',
    navHowToPlay: 'Jak grać',
    downloadTpl: 'Pobierz {app}',
    playBadgeTop: 'Pobierz z',
    discoverTpl: 'Poznaj {app}',
    joinWaitlist: 'Dołącz do listy oczekujących',
    statusFree: 'Za darmo w Google Play',
    statusBeta: 'Zamknięte testy',
    statusNew: 'Nowość',
    breadcrumbHome: 'Strona główna',
    onThisPage: 'Na tej stronie',
    faqTitle: 'Najczęstsze pytania',
    relatedTitle: 'Odkrywaj dalej',
    footerTagline: 'Darmowe gry słowne na Androida: szukaj słów, rzucaj wyzwania znajomym i wspinaj się w rankingu.',
    footerGames: 'Gry',
    footerGuides: 'Poradniki',
    footerLegal: 'Informacje prawne',
    browserDemo: 'Wypróbuj planszę w przeglądarce',
    privacy: 'Polityka prywatności',
    terms: 'Regulamin',
    deleteAccount: 'Usuń konto',
    contact: 'Kontakt',
    legalDesc: {
      privacy: 'Jak LETRIXA zbiera, wykorzystuje i chroni Twoje dane: co zostaje na telefonie, co przechowujemy na serwerach i jakie masz prawa zgodnie z RODO.',
      terms: 'Regulamin korzystania z LETRIXA: dozwolone użytkowanie, zakupy Premium, zasady trybu wieloosobowego i ograniczenie odpowiedzialności.',
      deleteAccount: 'Jak usunąć konto LETRIXA wraz ze wszystkimi danymi, w aplikacji lub mailowo, i co dokładnie zostaje usunięte.',
    },
    notFoundTitle: 'Nie znaleziono strony',
    notFoundDesc: 'Ta strona zgubiła się gdzieś na planszy. Wróć na stronę główną albo wybierz swój język.',
    notFoundCta: 'Wróć na stronę główną',
  },

  home: {
    title: 'Darmowe krzyżówki i gry słowne | Wexel i LETRIXA',
    description: 'Darmowe gry słowne na Androida: Wexel, krzyżówki z kołem liter i codziennym wyzwaniem; LETRIXA, plansza w stylu Boggle z pojedynkami ELO; oraz LexiBlitz.',
    eyebrow: 'Gry słowne · Android',
    h1: 'Darmowe krzyżówki i gry słowne',
    lead: 'Trzy gry i trzy sposoby na zabawę słowami. Wexel to nasza gra w krzyżówki: łącz litery na kole, żeby wypełnić krzyżówkę – bez reklam i bez internetu. LETRIXA to plansza liter w stylu Boggle z pojedynkami 1 na 1 w czasie rzeczywistym. LexiBlitz to czysta szybkość: litery obowiązkowe, litery zakazane i zegar, który nie wybacza.',
    wexel: {
      kind: 'Krzyżówki',
      tagline: 'Przesuń palcem po kole. Wypełnij krzyżówkę.',
      desc: 'Łącz litery z koła sześciu lub siedmiu liter w słowa i rozwiązuj małe krzyżówki. Bez haseł i bez zegara: podpowiedzią jest samo koło. Za darmo, bez reklam i bez internetu.',
      points: ['Do 700 darmowych krzyżówek', 'Codzienne wyzwanie: jedno słowo z 7 liter w 5 próbach', 'The Forge (roguelike), pojedynki 1 na 1 z ELO i pokoje ze znajomymi', 'Po angielsku, hiszpańsku, portugalsku, francusku i włosku'],
    },
    letrixa: {
      tagline: 'Szukaj słów na planszy. Pokonaj znajomych.',
      desc: 'Łącz sąsiednie litery w słowa, zanim skończy się czas – samodzielnie, przeciwko 17 botom albo prawdziwym graczom, w 12 wersjach językowych.',
      points: ['Dobieranie rywali 1 na 1 w czasie rzeczywistym z ELO', 'Prywatne pokoje i pojedynki przez link', 'Codziennie słowo z 7 liter'],
    },
    lexiblitz: {
      tagline: 'Twórz słowa szybko. Wygraj rundę.',
      desc: 'Każda runda odsłania litery, których musisz użyć w kolejności, i litery, których użyć nie wolno. Układaj szybko poprawne słowa i uruchom mnożnik Wir.',
      points: ['300 poziomów kampanii', 'Arena w czasie rzeczywistym i codzienne turnieje', '7 języków, każdy z własnym słownikiem'],
    },
    compareTitle: 'Która gra słowna jest dla Ciebie?',
    compareLead: 'Wszystkie trzy są darmowe. Różni je tempo i rodzaj wyzwania.',
    compareRows: [
      { label: 'Jak się gra', letrixa: 'Łączysz sąsiednie litery na planszy 4×4, 5×5 lub 6×6', lexiblitz: 'Wpisujesz słowa zgodne z zasadami liter danej rundy', wexel: 'Przesuwasz palcem po kole liter, żeby wypełnić krzyżówkę' },
      { label: 'Tempo', letrixa: 'Od 1 do 2 minut na planszę albo bez limitu czasu', lexiblitz: 'Rundy trwają kilka sekund; szybkie słowa liczą się podwójnie', wexel: 'Bez zegara: każda krzyżówka w Twoim tempie' },
      { label: 'Z innymi', letrixa: 'Rankingowe 1 na 1, pokoje ze znajomymi i pojedynki przez link', lexiblitz: 'Arena na żywo, prywatne pokoje i pojedynki turowe', wexel: 'Pojedynki 1 na 1 z ELO, pokoje do 5 osób i The Forge na żywo' },
      { label: 'Codzienne wyzwanie', letrixa: 'Odgadnij słowo z 7 liter w 5 próbach', lexiblitz: 'Ta sama łamigłówka dla wszystkich, z serią', wexel: 'Jedno słowo z 7 liter w 5 próbach, z serią' },
      { label: 'Języki', letrixa: '12 wersji językowych', lexiblitz: '7 języków', wexel: '5 języków (jeszcze bez polskiego)' },
    ],
    compareAvailability: 'Dostępność',
    guidesTitle: 'Poznaj LETRIXA: zasady, tryby i porady',
    learnTitle: 'Naucz się grać: zasady, tryby i porady',
    learnLead: 'Poradniki do wszystkich trzech gier: krzyżówki Wexel, tabela punktów LETRIXA i zasady liter w LexiBlitz.',
    wexelGuides: [
      { title: 'Darmowe krzyżówki w Wexel', desc: 'Jak rozwiązać krzyżówkę bez haseł, tylko za pomocą koła liter, i czym są złote poziomy.' },
      { title: 'Codzienne wyzwanie Wexel', desc: 'Jedno słowo z siedmiu liter, pięć prób i każdego dnia ta sama zagadka dla wszystkich.' },
      { title: 'The Forge, tryb roguelike', desc: 'Rundy z ograniczoną liczbą ruchów, punkty za litery i ulepszenie do wyboru między rundami.' },
    ],
    lexiGuides: [
      { title: 'Jak grać w LexiBlitz', desc: 'Niebieskie litery po kolei, czerwone zakazane, Wir i złota litera.' },
      { title: 'Tryby gry w LexiBlitz', desc: 'Kampania, Arena na żywo, turnieje, codzienne wyzwanie, pokoje i karty mocy.' },
      { title: 'LexiBlitz: najczęstsze pytania', desc: 'Cena, języki, gra ze znajomymi i codzienne wyzwanie.' },
    ],
    whyTitle: 'Stworzone dla miłośników słów',
    why: [
      { title: 'Prawdziwe słowniki w każdym języku', desc: 'Każdy język ma własną listę słów i rozkład liter, więc zawsze grasz w języku, którym naprawdę mówisz.' },
      { title: 'Za darmo i bez subskrypcji', desc: 'Wszystkie trzy gry są darmowe. Wexel i LETRIXA nie mają reklam, a Premium w LETRIXA to jednorazowy zakup – nigdy miesięczna opłata.' },
      { title: 'Niezależne, tworzone w Hiszpanii', desc: 'Wexel, LETRIXA i LexiBlitz projektuje i rozwija niezależny twórca z Ponferrady (Hiszpania), a gry są regularnie aktualizowane.' },
    ],
    faq: [
      { q: 'Czym jest Wexel?', a: 'To gra w krzyżówki z kołem liter: przesuwasz palcem po sześciu lub siedmiu literach i układasz słowa, które wypełniają małą krzyżówkę. Ma do 700 poziomów, codzienne wyzwanie, The Forge i pojedynki 1 na 1, a do gry nie potrzeba internetu. Wexel jest po angielsku, hiszpańsku, portugalsku, francusku i włosku – jeszcze nie po polsku.' },
      { q: 'Czy Wexel, LETRIXA i LexiBlitz są darmowe?', a: 'Tak. Wexel jest naprawdę darmowy: bez reklam, zakupów i subskrypcji. LETRIXA jest darmowa w Google Play i nie ma już reklam; co więcej, każdy, kto dołączy przed 31 grudnia, dostaje Premium za darmo na zawsze. W LexiBlitz również zagrasz w pełni za darmo.' },
      { q: 'Czy mogę grać na iPhonie lub komputerze?', a: 'Jeszcze nie. Na razie wszystkie trzy gry to aplikacje na Androida i nie ma wersji na iOS.' },
      { q: 'Od której gry zacząć?', a: 'Jeśli lubisz krzyżówki i spokojne tempo, zacznij od Wexel. Jeśli lubisz szukać ukrytych słów na planszy, wypróbuj [LETRIXA](page:letrixa). Jeśli wolisz refleks i krótkie rundy, wybierz LexiBlitz. We wszystkich trzech możesz rzucić wyzwanie znajomym.' },
      { q: 'W jakich językach mogę grać?', a: 'LETRIXA ma 12 wersji językowych: hiszpańską, angielską (USA i Wielka Brytania), francuską, niemiecką, włoską, portugalską (Brazylia i Portugalia), niderlandzką, indonezyjską, turecką i polską. LexiBlitz jest dostępny po hiszpańsku, angielsku, niemiecku, francusku, włosku, portugalsku i turecku. Wexel jest dostępny po angielsku (USA i Wielka Brytania), hiszpańsku, portugalsku (Brazylia i Portugalia), francusku i włosku.' },
    ],
    ctaTitle: 'Wybierz grę i zacznij grać',
    ctaDesc: 'Żadna z nich nie wymaga rejestracji, żeby zagrać. Zacznij od krzyżówek Wexel albo poznaj LETRIXA i LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: gra w układanie słów z liter, za darmo',
    description: 'Układaj słowa z liter na planszach od 4×4 do 6×6, jak wykreślanka na czas. Pojedynki 1 na 1 z ELO, pokoje ze znajomymi, 17 botów i słowo dnia. Za darmo na Androida.',
    eyebrow: 'Darmowa gra słowna na Androida',
    h1: 'LETRIXA: gra słowna w stylu Boggle do grania ze znajomymi',
    lead: 'Łącz sąsiednie litery w słowa, zanim skończy się czas. Trenuj sam lub z botami, wspinaj się w rankingu ELO w pojedynkach 1 na 1 na żywo i utrzymuj serię dzięki nowemu słowu z 7 liter każdego dnia.',
    stats: [
      { value: '12', label: 'języków' },
      { value: '100', label: 'osiągnięć' },
      { value: '17', label: 'botów' },
      { value: '11', label: 'lig ELO' },
    ],
    howTitle: 'Jak grać w LETRIXA',
    howLead: 'Zasady mieszczą się w trzech krokach. Pełne zasady, tabelę punktów i porady znajdziesz w naszym [poradniku gry typu Boggle](page:howToPlay).',
    howSteps: [
      { title: 'Łącz litery', desc: 'Stukaj lub przesuwaj palcem po literach, które się stykają: poziomo, pionowo lub po skosie. Każdego pola można użyć w słowie tylko raz.' },
      { title: 'Twórz poprawne słowa', desc: 'Słowo musi mieć co najmniej trzy litery i znajdować się w słowniku języka, w którym grasz. Poprawne słowa podświetlają się na zielono.' },
      { title: 'Stawiaj na długie słowa', desc: 'Słowo z 3 liter to 1 punkt, a z 8 liter aż 15. Długie słowa się opłacają, więc zwracaj uwagę na przedrostki i końcówki.' },
    ],
    modesTitle: 'Sześć sposobów na grę',
    modesLead: 'Samodzielnie, z botami, na czas albo z prawdziwymi ludźmi. To Ty wybierasz, jak rywalizować.',
    modes: [
      { tag: 'Rankingowy · ELO', title: '1 na 1 w czasie rzeczywistym', desc: 'Dobieramy Ci rywala na Twoim poziomie i gracie na żywo, runda po rundzie. Każda partia zmienia Twoje ELO.', guide: 'competitive' },
      { tag: 'Do 4 graczy (10 z Premium)', title: 'Pokoje ze znajomymi', desc: 'Utwórz pokój, udostępnij kod lub QR i zagrajcie od 1 do 5 rund na tej samej planszy z wynikami na żywo.', guide: 'friends' },
      { tag: 'Asynchroniczne 1 na 1', title: 'Pojedynki', desc: 'Rzuć wyzwanie znajomemu przez link. Gracie na tej samej planszy, kiedy chcecie, a wygrywa wyższy wynik.', guide: 'friends' },
      { tag: '17 przeciwników', title: 'Tryb z botami', desc: 'Zmierz się z 17 botami o własnym charakterze, od łatwych po ekspertów, i zdobądź do trzech gwiazdek z każdym z nich.', guide: 'offline' },
      { tag: 'Jedno słowo dziennie', title: 'Codzienne wyzwanie', desc: 'Odgadnij ukryte słowo z 7 liter w pięciu próbach. Wszyscy grający w Twoim języku mają to samo słowo.', guide: 'daily' },
      { tag: 'Trening', title: 'Tryb solo', desc: 'Tryby Klasyczny, Nieskończony i Odkrywca na planszach 4×4, 5×5 i 6×6, we własnym tempie.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Wszystko wokół gry',
    features: [
      { title: 'Ranking globalny i według języka', desc: 'Awansuj od Nowicjusza do Legendy w 11 ligach. Sezony trwają trzy miesiące, a pierwsza trójka w każdym języku dostaje odznakę.' },
      { title: 'Lista znajomych', desc: 'Dodawaj znajomych przez link, sprawdzaj ich ELO i wyzywaj ich na pojedynek, kiedy chcesz.' },
      { title: 'Prywatne ligi', desc: 'Gracz Premium tworzy ligę, a znajomi dołączają kodem z 6 znaków, nawet w darmowej wersji.' },
      { title: '100 osiągnięć i 15 poziomów', desc: 'Odblokowuj osiągnięcia za słowa, serie, pojedynki i boty, a z każdym znalezionym słowem awansuj na wyższy poziom.' },
      { title: 'Bez obowiązkowej rejestracji', desc: 'Zacznij grać od razu. Konto jest potrzebne tylko do zakupu Premium i synchronizacji postępów.' },
      { title: 'Stukaj lub przesuwaj', desc: 'Wybierz sposób zaznaczania liter, z efektami dźwiękowymi, wibracjami i przyciskiem podpowiedzi, gdy utkniesz.' },
    ],
    premiumTitle: 'Premium: jedna płatność, bez subskrypcji',
    premiumDesc: 'LETRIXA jest darmowa i bez reklam. Jeśli chcesz więcej, Premium to jednorazowa płatność ważna przez pięć lat. Cenę w Twoim kraju zobaczysz w Google Play. Kto dołączy przed 31 grudnia, ma je za darmo na zawsze.',
    premiumPoints: ['Nielimitowane gry wieloosobowe (za darmo: 15 partii dziennie)', 'Pokoje do 10 graczy', 'Tworzenie prywatnych lig', 'Ekskluzywne boty', 'Postępy zapisane w chmurze'],
    languagesTitle: 'Graj w 12 wersjach językowych',
    languagesDesc: 'Każda wersja ma własny słownik i rozkład liter, dzięki czemu plansze wyglądają naturalnie w każdym języku. Rankingi również są podzielone według języka.',
    faq: [
      { q: 'Czy LETRIXA jest darmowa?', a: 'Tak. LETRIXA jest darmowa do pobrania i grania, bez reklam. Premium to opcjonalna jednorazowa płatność, która odblokowuje dodatki na pięć lat, ale kto dołączy przed 31 grudnia, ma je za darmo na zawsze.' },
      { q: 'Czy muszę zakładać konto?', a: 'Nie. Możesz zacząć grać od razu. Konto jest potrzebne tylko do zakupu Premium i zachowania postępów na kilku urządzeniach.' },
      { q: 'Czy LETRIXA działa bez internetu?', a: 'Trening, tryb z botami i codzienne wyzwanie działają offline. Pojedynki 1 na 1, pokoje, pojedynki przez link i rankingi wymagają internetu. Więcej w poradniku [gra słowna bez internetu](page:offline).' },
      { q: 'Czy jest wersja na iPhone’a?', a: 'Jeszcze nie. Na razie LETRIXA jest dostępna tylko na Androida, w Google Play.' },
      { q: 'Jak liczone są punkty?', a: 'Każde słowo daje punkty zależnie od długości: 3 litery = 1 punkt, 4 = 3, 5 = 5, 6 = 7, 7 = 10, a 8 i więcej = 15.' },
      { q: 'Czy LETRIXA to to samo co Boggle?', a: 'Nie. LETRIXA to oryginalna gra inspirowana klasyczną siatką liter, z trybem wieloosobowym online, rankingiem ELO i słownikami w 12 wersjach językowych. Nie jest powiązana z Boggle ani z firmą Hasbro.' },
    ],
    ctaTitle: 'Gotowy na szukanie słów?',
    ctaDesc: 'Pobierz LETRIXA za darmo na Androida i rzuć wyzwanie znajomym jeszcze dziś.',
  },

  guides: {
    howToPlay: {
      title: 'Gra typu Boggle online: zasady i porady | LETRIXA',
      description: 'Jak grać w grę słowną typu Boggle online po polsku: zasady, punktacja, plansze od 4×4 do 6×6 i porady, jak znaleźć więcej słów. Za darmo w LETRIXA.',
      crumb: 'Zasady i porady',
      card: { title: 'Jak grać w grę typu Boggle', desc: 'Zasady, tabela punktów, rozmiary planszy i porady, jak znaleźć więcej słów.' },
      eyebrow: 'Zasady · punkty · porady',
      h1: 'Jak grać w grę słowną typu Boggle online',
      lead: 'Jeśli grałeś kiedyś w klasyczną grę z kostkami z literami, znasz już pomysł: znaleźć jak najwięcej słów w siatce liter, zanim skończy się czas. Oto jak działa to w LETRIXA – z rywalami online i słownikami w 12 wersjach językowych, także po polsku.',
      sections: [
        {
          id: 'czym-jest',
          h2: 'Czym jest gra typu Boggle?',
          body: [
            'To coś jak wykreślanka, ale z haczykiem: słowa nie są ukryte w prostych liniach. Budujesz je sam, łącząc litery, które stykają się na kwadratowej planszy. Im więcej słów znajdziesz – i im są dłuższe – tym więcej punktów zdobędziesz.',
            'LETRIXA przenosi ten format na telefon. Nie trzeba potrząsać kostkami, nie ma klepsydry ani kłótni o to, czy słowo się liczy: gra od razu sprawdza każde słowo w słowniku.',
          ],
        },
        {
          id: 'zasady',
          h2: 'Zasady',
          body: ['Na każdej planszy obowiązują te same proste zasady:'],
          list: [
            'Łącz litery, które sąsiadują ze sobą: poziomo, pionowo lub **po skosie**.',
            'Każdego pola możesz użyć **tylko raz** w jednym słowie.',
            'Słowa muszą mieć **co najmniej 3 litery**.',
            'Liczą się tylko słowa ze słownika języka, w którym grasz.',
            'Stukaj litery po kolei albo przesuwaj po nich palcem – jak wolisz.',
          ],
        },
        {
          id: 'punktacja',
          h2: 'Punktacja: dlaczego długie słowa się liczą',
          body: ['Punkty rosną znacznie szybciej niż długość słowa, więc jedno długie słowo może być warte więcej niż kilka krótkich.'],
          table: {
            head: ['Długość słowa', 'Punkty'],
            rows: [['3 litery', '1'], ['4 litery', '3'], ['5 liter', '5'], ['6 liter', '7'], ['7 liter', '10'], ['8 liter i więcej', '15']],
          },
        },
        {
          id: 'plansze',
          h2: 'Rozmiary planszy i tryby treningowe',
          body: [
            'W trybie solo wybierasz planszę 4×4, 5×5 lub 6×6. W trybie Klasycznym czas zależy od rozmiaru: 1 minuta dla 4×4, 1 minuta i 30 sekund dla 5×5 oraz 2 minuty dla 6×6. Większe plansze skrywają więcej słów, i to dłuższych.',
          ],
          list: [
            '**Klasyczny**: ograniczony czas i słowa bonusowe.',
            '**Nieskończony**: bez limitu czasu, a planszę zmieniasz, kiedy chcesz.',
            '**Odkrywca**: spróbuj znaleźć wszystkie możliwe słowa na planszy.',
          ],
        },
        {
          id: 'roznice',
          h2: 'Czym różni się od gry planszowej?',
          body: ['Podstawa jest ta sama, ale gra online pozwala na rzeczy, których nie da się zrobić z pudełkiem z tektury:'],
          list: [
            'Pojedynki 1 na 1 w czasie rzeczywistym z graczami na Twoim poziomie, z [rankingiem ELO](page:competitive).',
            'Prywatne pokoje i pojedynki przez link, żeby [grać ze znajomymi](page:friends), gdziekolwiek są.',
            '[Codzienne wyzwanie słowne](page:daily) z serią i rankingiem sezonowym.',
            '17 botów do treningu, nawet [bez połączenia z internetem](page:offline).',
            'Słowniki w 12 wersjach językowych.',
          ],
        },
        {
          id: 'porady',
          h2: 'Porady, jak znaleźć więcej słów',
          list: [
            'Szukaj częstych przedrostków i końcówek w języku polskim – PRZE-, PO-, NIE-, -OWY, -ANIE, -OŚĆ – i buduj wokół nich.',
            'Nie zapominaj o skosach: to połączenia, które gracze przeoczają najczęściej.',
            'Gdy znajdziesz krótkie słowo, spróbuj je wydłużyć. W słowie z 4 liter może kryć się słowo z 6.',
            'Samogłoski to mosty planszy. Kiedy utkniesz, zacznij od nich.',
            'Użyj przycisku podpowiedzi, gdy nic już nie widzisz: pokaże słowo, które jest na planszy.',
          ],
        },
      ],
      faq: [
        { q: 'Czy słowa po skosie się liczą?', a: 'Tak. Litery stykające się rogami też są sąsiadami, więc połączenia po skosie są poprawne.' },
        { q: 'Czy mogę użyć tej samej litery dwa razy w słowie?', a: 'Tylko jeśli ta litera występuje na dwóch różnych polach. Tego samego pola nie można użyć ponownie w jednym słowie.' },
        { q: 'Czy to jest darmowe?', a: 'Tak, LETRIXA jest darmowa na Androida. [Zobacz wszystko, co oferuje LETRIXA](page:letrixa).' },
      ],
      note: 'Boggle jest zastrzeżonym znakiem towarowym firmy Hasbro. LETRIXA to niezależna gra, niepowiązana z firmą Hasbro ani przez nią nierekomendowana.',
    },

    friends: {
      title: 'Gra słowna ze znajomymi online | LETRIXA',
      description: 'Wieloosobowa gra słowna do grania ze znajomymi: prywatne pokoje z kodem lub QR, pojedynki przez link, lista znajomych i prywatne ligi. Za darmo na Androida.',
      crumb: 'Gra ze znajomymi',
      card: { title: 'Zagraj w grę słowną ze znajomymi', desc: 'Prywatne pokoje, pojedynki przez link, lista znajomych i prywatne ligi.' },
      eyebrow: 'Gra wieloosobowa · pokoje · pojedynki',
      h1: 'Wieloosobowa gra słowna do grania ze znajomymi',
      lead: 'Niezależnie od tego, czy siedzicie na jednej kanapie, czy mieszkacie w różnych krajach, LETRIXA daje Ci trzy sposoby na grę z ludźmi, których znasz: pokoje na żywo, pojedynki rozgrywane w dogodnej chwili i prywatne ligi.',
      sections: [
        {
          id: 'pokoje',
          h2: 'Pokoje na żywo z kodem lub QR',
          body: [
            'Utwórz pokój, wybierz liczbę rund (od 1 do 5) i udostępnij kod. Jeśli znajomi siedzą obok, wystarczy, że zeskanują kod QR z Twojego ekranu.',
            'Wszyscy grają na tej samej planszy w tym samym czasie, a ranking aktualizuje się na żywo. Pokoje darmowych graczy mieszczą do 4 osób; z Premium do 10.',
          ],
        },
        {
          id: 'pojedynki',
          h2: 'Pojedynki: graj, kiedy Ci pasuje',
          body: [
            'Nie możecie zagrać w tym samym czasie? Wyślij pojedynek. Udostępniasz link lub kod, każdy gra na tej samej planszy, kiedy może, a wygrywa wyższy wynik.',
            'Pojedynek pozostaje otwarty nawet przez tydzień, a pojedynki dają też punkty sezonowe.',
          ],
        },
        {
          id: 'lista-znajomych',
          h2: 'Twoja lista znajomych',
          body: [
            'Zaproś znajomych linkiem: gdy go otworzą i zaakceptują, pojawicie się nawzajem na swoich listach. Stamtąd zobaczysz ich ELO, sprawdzisz ranking wśród znajomych i wyzwiesz ich na pojedynek.',
          ],
        },
        {
          id: 'ligi',
          h2: 'Prywatne ligi dla Twojej paczki',
          body: [
            'Dla grup, które grają regularnie, prywatna liga to własny ranking na 7, 14 lub 30 dni. Tworzy ją gracz Premium i udostępnia kod z 6 znaków; dołączyć może każdy, także w darmowej wersji.',
          ],
        },
        {
          id: 'jak-zaczac',
          h2: 'Jak zacząć grać ze znajomymi',
          ordered: true,
          list: [
            'Zainstaluj LETRIXA na telefonie z Androidem. To nic nie kosztuje.',
            'Wejdź w tryb wieloosobowy i utwórz pokój albo rozpocznij pojedynek.',
            'Wyślij znajomym kod, QR lub link.',
            'Zagrajcie na tej samej planszy i porównajcie wyniki.',
          ],
        },
      ],
      faq: [
        { q: 'Czy moi znajomi potrzebują aplikacji?', a: 'Tak, wszyscy grają w aplikacji LETRIXA na Androida. Jeśli ktoś otworzy Twój link z zaproszeniem bez zainstalowanej aplikacji, trafi do Google Play, żeby ją pobrać.' },
        { q: 'Czy możemy grać w różnych językach?', a: 'Każdy pokój ma swój język. Jeśli Twoja aplikacja jest ustawiona na inny, LETRIXA ostrzeże Cię przed dołączeniem, a partia będzie rozgrywana w języku pokoju.' },
        { q: 'Czy jest limit partii?', a: 'Darmowi gracze mogą rozegrać 15 partii wieloosobowych dziennie. Premium znosi limit. Chcesz więcej rywalizacji? Wypróbuj [rankingowe pojedynki 1 na 1](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Gra słowna 1 na 1 online z rankingiem ELO | LETRIXA',
      description: 'Rankingowe pojedynki słowne 1 na 1 w czasie rzeczywistym: dobieranie rywali według ELO, 11 lig od Nowicjusza do Legendy, trzymiesięczne sezony i rankingi według języka.',
      crumb: '1 na 1 i ELO',
      card: { title: 'Rankingowe pojedynki słowne 1 na 1 z ELO', desc: 'Dobieranie rywali, ranking ELO, 11 lig i sezony.' },
      eyebrow: 'Rankingowo · na żywo',
      h1: 'Rywalizacyjna gra słowna: pojedynki 1 na 1 online z ELO',
      lead: 'Szukasz czegoś więcej niż luźnych partii? W trybie rankingowym LETRIXA grasz z prawdziwymi ludźmi na swoim poziomie, każda partia się liczy, a Twój wynik decyduje, w jakiej lidze grasz.',
      sections: [
        {
          id: 'dobieranie',
          h2: 'Dobieranie rywali 1 na 1 na żywo',
          body: [
            'Wybierz format partii, a LETRIXA dobierze Ci gracza o podobnym poziomie, który szuka tego samego. Gracie na żywo na tej samej planszy, runda po rundzie, z oboma wynikami na ekranie, a rywalowi możesz wysłać szybką reakcję.',
          ],
        },
        {
          id: 'elo',
          h2: 'Jak działa ranking ELO',
          body: [
            'Każdy zaczyna z 1000 ELO. Wygrana z silniejszym graczem daje więcej punktów niż wygrana ze słabszym, a porażka z rywalem o niższym rankingu kosztuje więcej. Liczba rund w partii też wpływa na to, jak bardzo zmienia się Twój wynik.',
            'ELO zmieniają tylko partie wieloosobowe. Jeśli pod koniec partii stracisz połączenie, wynik zostanie zapisany po ponownym połączeniu.',
          ],
        },
        {
          id: 'ligi',
          h2: '11 lig: od Nowicjusza do Legendy',
          body: ['Twoje ELO umieszcza Cię w jednej z jedenastu lig, od najniższej do najwyższej:'],
          ordered: true,
          list: ['Nowicjusz', 'Uczeń', 'Brąz', 'Srebro', 'Złoto', 'Szafir', 'Rubin', 'Diament', 'Mistrz', 'Arcymistrz', 'Legenda'],
        },
        {
          id: 'sezony',
          h2: 'Trzymiesięczne sezony i odznaki',
          body: [
            'Rankingi działają w sezonach trwających trzy miesiące. Po zakończeniu sezonu trzej najlepsi gracze w każdym języku otrzymują ekskluzywną odznakę.',
          ],
        },
        {
          id: 'rankingi',
          h2: 'Ranking globalny i według języka',
          body: [
            'Jest ranking globalny i osobny dla każdego języka, więc porównujesz się z osobami grającymi z tym samym słownikiem. Własny ranking sezonowy ma też [codzienne wyzwanie](page:daily).',
          ],
        },
        {
          id: 'boty',
          h2: 'Rozgrzewka z botami',
          body: [
            'Przed partią rankingową potrenuj z 17 botami o własnym charakterze, od łatwych po ekspertów. Partie z botami nie zmieniają ELO, ale dają punkty sezonowe – i możesz grać w nie [bez internetu](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'Czy rankingowe 1 na 1 jest darmowe?', a: 'Tak. Darmowi gracze mogą rozegrać 15 partii wieloosobowych dziennie; z Premium bez limitu.' },
        { q: 'Czy trafię na kogoś na moim poziomie?', a: 'System dobierania daje pierwszeństwo graczom o podobnym ELO, którzy wybrali ten sam format.' },
        { q: 'Czy mogę grać też z osobami, które znam?', a: 'Oczywiście. Prywatne pokoje i pojedynki nie korzystają z dobierania rywali: zobacz, jak [grać ze znajomymi](page:friends).' },
      ],
    },

    daily: {
      title: 'Słowo dnia z 7 liter, wyzwanie w stylu Wordle | LETRIXA',
      description: 'Odgadnij słowo dnia z 7 liter w pięciu próbach, w stylu Wordle. To samo słowo dla wszystkich w Twoim języku, z serią i rankingiem sezonu. Za darmo.',
      crumb: 'Codzienne wyzwanie',
      card: { title: 'Codzienne wyzwanie słowne', desc: 'Jedno słowo z 7 liter dziennie, pięć prób i ranking sezonowy.' },
      eyebrow: 'Jedno słowo dziennie',
      h1: 'Słowo dnia: odgadnij słowo z 7 liter w stylu Wordle',
      lead: 'Każdego dnia LETRIXA ukrywa jedno słowo z 7 liter. Masz pięć prób, żeby je znaleźć, a im szybciej to zrobisz, tym więcej punktów zdobędziesz. Zajmuje to kilka minut i wszyscy grający w Twoim języku mają to samo słowo.',
      sections: [
        {
          id: 'jak-dziala',
          h2: 'Jak działa codzienne wyzwanie',
          body: [
            'Ułóż słowo z 7 liter i zatwierdź je. Po każdej próbie litery pokazują, czy są na właściwym miejscu, czy występują w słowie, ale gdzie indziej, więc każda próba przybliża Cię do rozwiązania. Masz pięć prób.',
            'Słowo zmienia się o północy i jest takie samo dla wszystkich grających w Twoim języku, dzięki czemu łatwo porównać wyniki ze znajomymi.',
          ],
        },
        {
          id: 'punkty',
          h2: 'Jak liczone są punkty',
          body: [
            'Wynik zależy od próby, w której zgadniesz słowo, plus bonus za czas do 35 punktów, który co minutę maleje o 7 i znika po pięciu minutach. Maksymalnie można zdobyć 135 punktów.',
          ],
          table: {
            head: ['Odgadnięte w', 'Punkty bazowe'],
            rows: [['1. próbie', '100'], ['2. próbie', '80'], ['3. próbie', '60'], ['4. próbie', '40'], ['5. próbie', '20']],
          },
        },
        {
          id: 'seria',
          h2: 'Serie i przypomnienia',
          body: [
            'Graj codziennie, żeby wydłużać serię. Są osiągnięcia za serie od 3 do 180 dni, a do tego możesz ustawić codzienne przypomnienie, żeby nie przegapić żadnego słowa.',
          ],
        },
        {
          id: 'ranking',
          h2: 'Ranking sezonowy wyzwania',
          body: [
            'Punkty z codziennego wyzwania sumują się przez cały sezon. Na koniec trzej najlepsi gracze w każdym języku dostają odznakę, więc systematyczność liczy się bardziej niż jeden szczęśliwy dzień. Sezony działają tak samo jak w [rankingowym 1 na 1](page:competitive).',
          ],
        },
        {
          id: 'udostepnij',
          h2: 'Udostępnij wynik bez zdradzania słowa',
          body: [
            'Po zakończeniu możesz udostępnić siatkę kolorowych kwadratów, która pokazuje, ilu prób potrzebowałeś – bez ujawniania słowa.',
          ],
        },
        {
          id: 'slowa',
          h2: 'Starannie dobrane słowa',
          body: [
            'Słowa dnia pochodzą ze sprawdzonych list dla każdego języka, a nie z przypadkowych haseł słownikowych, więc nie trafisz na dziwne skróty. Występują w stałej kolejności, dzięki czemu żadne słowo nie powtórzy się przez lata.',
          ],
        },
      ],
      faq: [
        { q: 'O której zmienia się słowo?', a: 'O północy, według daty w Twoim telefonie.' },
        { q: 'Czy mogę rozwiązać codzienne wyzwanie bez internetu?', a: 'Tak. Listy słów są w aplikacji, więc wyzwanie działa bez połączenia. Sprawdź, w co jeszcze możesz [grać bez internetu](page:offline).' },
        { q: 'Czy mogę powtórzyć dzisiejsze wyzwanie?', a: 'Nie. Każde codzienne wyzwanie można rozegrać tylko raz, żeby wszyscy rywalizowali na równych zasadach.' },
      ],
      note: 'Wordle jest zastrzeżonym znakiem towarowym The New York Times Company. LETRIXA to niezależna gra, niepowiązana z tą firmą.',
    },

    offline: {
      title: 'Gra słowna bez internetu: graj offline | LETRIXA',
      description: 'Gra słowna, w którą zagrasz bez internetu: trening na planszach od 4×4 do 6×6, 17 botów od łatwych po ekspertów i codzienne wyzwanie. Za darmo na Androida.',
      crumb: 'Gra bez internetu',
      card: { title: 'Zagraj w grę słowną bez internetu', desc: 'Tryby treningowe, 17 botów i codzienne wyzwanie bez połączenia.' },
      eyebrow: 'Solo · bez połączenia',
      h1: 'Gra słowna bez internetu na chwile bez zasięgu',
      lead: 'W samolocie, w metrze albo po prostu, żeby oszczędzać dane: słowniki LETRIXA są w aplikacji, więc możesz dalej szukać słów bez połączenia z internetem.',
      sections: [
        {
          id: 'offline',
          h2: 'W co zagrasz offline',
          body: ['Wszystko, w czym nie biorą udziału inni gracze, działa bez internetu:'],
          list: [
            '**Trening solo** w trybie Klasycznym, Nieskończonym lub Odkrywca.',
            '**Tryb z botami** – przeciwko 17 rywalom.',
            '**[Codzienne wyzwanie](page:daily)** ze słowem z 7 liter.',
          ],
        },
        {
          id: 'trening',
          h2: 'Trenuj we własnym tempie',
          body: [
            'Wybierz planszę 4×4, 5×5 lub 6×6 i tryb. Klasyczny dodaje zegar i słowa bonusowe; Nieskończony nie ma limitu czasu i pozwala dowolnie zmieniać plansze; Odkrywca rzuca Ci wyzwanie, by znaleźć wszystkie słowa na planszy.',
            'To najlepszy sposób, by poznać częste połączenia liter, zanim zagrasz z ludźmi. Zasady opisuje nasz [poradnik gry typu Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'boty',
          h2: '17 botów o własnym charakterze',
          body: [
            'Boty obejmują cztery poziomy trudności, od łatwych po ekspertów. Pokonuj je, by zdobyć do trzech gwiazdek z każdym, awansować na wyższy poziom i odblokować osiągnięcia. Niektóre boty są dostępne tylko dla graczy Premium.',
          ],
        },
        {
          id: 'online',
          h2: 'Co wymaga połączenia',
          body: [
            'Wszystko, co wiąże się z innymi graczami, wymaga internetu: 1 na 1 na żywo, pokoje, pojedynki, znajomi i rankingi. Gdy znów będziesz online, możesz od razu zagrać [partię ze znajomymi](page:friends) albo [rankingowe 1 na 1](page:competitive).',
          ],
        },
        {
          id: 'porady',
          h2: 'Jak najlepiej wykorzystać grę offline',
          list: [
            'Korzystaj z trybu Odkrywca, żeby zobaczyć, jakie słowa przegapiłeś na każdej planszy.',
            'Trenuj na planszach 6×6, by wyłapywać długie słowa warte nawet 15 punktów.',
            'Wracaj do botów pokonanych z jedną gwiazdką i walcz o wszystkie trzy.',
          ],
        },
      ],
      faq: [
        { q: 'Czy muszę pobierać coś dodatkowo?', a: 'Nie. Słowniki są w aplikacji od momentu instalacji.' },
        { q: 'Czy postępy zapisują się podczas gry offline?', a: 'Tak. Statystyki i osiągnięcia zapisują się w telefonie. Z Premium są też kopiowane do chmury.' },
        { q: 'Czy gra offline jest darmowa?', a: 'Tak. Trening, boty i codzienne wyzwanie są darmowe; tylko niektóre ekskluzywne boty wymagają Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Krzyżówki, koło liter i anagramy: darmowe gry słowne',
      description: 'Krzyżówki z kołem liter, anagramy, wykreślanki i słowo dnia: którą darmową grę słowną wybrać na Androida – bez reklam i bez internetu.',
      crumb: 'Krzyżówki i koło liter',
      card: { title: 'Krzyżówki, koło liter i anagramy', desc: 'Którą grę wybrać, jeśli lubisz krzyżówki, wykreślanki, anagramy albo słowo dnia.' },
      eyebrow: 'Darmowe gry słowne',
      h1: 'Krzyżówki, koło liter i inne darmowe gry słowne',
      lead: 'Lubisz krzyżówki, wykreślanki albo zgadywanie słowa dnia? Tutaj sprawdzisz, która z naszych gier do czego pasuje. Wszystkie są darmowe na Androida, a w Wexel i LETRIXA zagrasz bez internetu.',
      sections: [
        {
          id: 'krzyzowki',
          h2: 'Darmowe krzyżówki z kołem liter',
          body: [
            'W [Wexel](wexel:crosswords) każdy poziom to mała krzyżówka z pięciu do ośmiu krzyżujących się słów. Nie ma haseł: podpowiedzią jest koło sześciu lub siedmiu liter, a wszystkie słowa krzyżówki układa się właśnie z nich. Przesuwasz palcem od litery do litery i jeśli słowo jest w diagramie, samo się wpisuje.',
            'Jest **do 700 krzyżówek** (450 po angielsku), bez zegara i bez reklam. Wexel jest po angielsku, hiszpańsku, portugalsku, francusku i włosku – jeszcze nie po polsku.',
          ],
        },
        {
          id: 'kolo-liter',
          h2: 'Gry z kołem liter: nie tylko krzyżówki',
          body: [
            'Koło potrafi więcej. W Wexel jest też **rosnące koło**, które zaczyna się od czterech liter i zyskuje jedną za każdym razem, gdy znajdziesz wszystkie słowa, oraz [The Forge](wexel:forge) – koło w stylu roguelike, w którym sam wybierasz litery, a każde słowo punktuje za swoje litery.',
          ],
        },
        {
          id: 'wykreslanka',
          h2: 'Lubisz wykreślanki? Szukaj słów na planszy',
          body: [
            'W wykreślance słowa ukrywają się w prostych liniach. W [LETRIXA](page:letrixa) plansza ma od 4×4 do 6×6 pól, a słowa układa się, łącząc sąsiednie litery w dowolnym kierunku, także po skosie i z zakrętami – zawsze jest ich więcej, niż się wydaje. To [gra typu Boggle](page:howToPlay), na czas i z innymi ludźmi, z polskim słownikiem.',
          ],
        },
        {
          id: 'anagramy',
          h2: 'Anagramy: układanie słów z liter',
          body: [
            'Jeśli lubisz wyciągać wszystkie możliwe słowa z garści liter, obie gry są dla Ciebie. W LETRIXA długie słowa są warte dużo więcej niż krótkie, więc opłaca się szukać przedrostków i końcówek. W Wexel każde koło kryje kilka słów naraz.',
          ],
        },
        {
          id: 'slowo-dnia',
          h2: 'Słowo dnia z 7 liter, w stylu Wordle',
          body: [
            'Obie gry mają codzienne wyzwanie oparte na tym samym pomyśle: jedno słowo z siedmiu liter i pięć prób, z kolorowymi podpowiedziami, które litery są na swoim miejscu. W [LETRIXA](page:daily) to samo słowo dostają wszyscy grający w Twoim języku i liczy się ono do rankingu sezonu; w [Wexel](wexel:daily) szukasz go na kole dwunastu liter.',
          ],
        },
        {
          id: 'ktora-gra',
          h2: 'Którą grę wybrać?',
          table: {
            head: ['Jeśli lubisz…', 'Wypróbuj'],
            rows: [
              ['Krzyżówki', 'Wexel (po angielsku)'],
              ['Koła liter i anagramy', 'Wexel'],
              ['Wykreślanki i szukanie słów', 'LETRIXA'],
              ['Pojedynki 1 na 1 w czasie rzeczywistym', 'LETRIXA'],
              ['Słowo dnia po polsku', 'LETRIXA'],
              ['Szybkie rundy na refleks', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Czy to krzyżówki z hasłami?', a: 'Nie. W Wexel jedyną podpowiedzią jest koło liter: wszystkie słowa krzyżówki układa się z jego liter. Dlatego poziom zajmuje tylko kilka minut.' },
        { q: 'Czy Wexel jest po polsku?', a: 'Jeszcze nie. Wexel jest po angielsku, hiszpańsku, portugalsku, francusku i włosku. Jeśli chcesz grać po polsku, wybierz [LETRIXA](page:letrixa) z polskim słownikiem.' },
        { q: 'Czy są darmowe i bez reklam?', a: 'Tak. Wexel nie ma reklam ani zakupów, a LETRIXA nie ma już reklam. Obie gry pobierzesz za darmo z Google Play.' },
        { q: 'Czy można grać bez internetu?', a: 'Tak. Krzyżówki i codzienne wyzwanie w Wexel oraz tryb solo, boty i codzienne wyzwanie w LETRIXA działają bez połączenia. Zobacz, w co jeszcze możesz [grać bez internetu](page:offline).' },
      ],
      note: 'Boggle jest zastrzeżonym znakiem towarowym firmy Hasbro, a Wordle – The New York Times Company. Wexel i LETRIXA to niezależne gry, niepowiązane z żadną z nich.',
    },
  },
}
