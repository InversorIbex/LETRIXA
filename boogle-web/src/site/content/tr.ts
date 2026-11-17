import type { SiteContent } from '../types'

export const tr: SiteContent = {
  promo: {
    badge: 'REKLAMLAR KALDIRILDI',
    strip: '31 Aralık’tan önce katıl, ömür boyu ücretsiz Premium ol.',
    title: 'Elveda reklamlar. Ömür boyu ücretsiz Premium.',
    desc: 'LETRIXA artık reklam göstermiyor: ne banner ne de maçlar arasında reklam. Ve 31 Aralık’tan önce katılan herkes — eski ve yeni oyuncular — ödeme ve kayıt olmadan ömür boyu ücretsiz Premium. Sonra gelenler satın almak zorunda kalacak.',
    points: ['Özel ligler', '10 oyuncuya kadar odalar', 'Sınırsız çok oyunculu', 'Soneksiz isim', 'Özel botlar', 'Bulut yedeği'],
    cta: 'Google Play’den ücretsiz indir',
  },
  ui: {
    skipToContent: 'İçeriğe geç',
    menu: 'Menü',
    language: 'Dil',
    navGames: 'Ana menü',
    navHowToPlay: 'Nasıl oynanır',
    downloadTpl: 'İndir: {app}',
    playBadgeTop: 'Hemen edinin',
    discoverTpl: '{app} hakkında',
    joinWaitlist: 'Bekleme listesine katıl',
    statusFree: 'Google Play’de ücretsiz',
    statusBeta: 'Kapalı test',
    statusNew: 'Yeni',
    breadcrumbHome: 'Ana sayfa',
    onThisPage: 'Bu sayfada',
    faqTitle: 'Sık sorulan sorular',
    relatedTitle: 'Keşfetmeye devam et',
    footerTagline: 'Android için ücretsiz kelime oyunları: kelimeleri bul, arkadaşlarına meydan oku ve sıralamada yüksel.',
    footerGames: 'Oyunlar',
    footerGuides: 'Rehberler',
    footerLegal: 'Yasal',
    browserDemo: 'Tarayıcıda bir tahta dene',
    privacy: 'Gizlilik politikası',
    terms: 'Koşullar',
    deleteAccount: 'Hesabı sil',
    contact: 'İletişim',
    legalDesc: {
      privacy: 'LETRIXA verilerini nasıl topluyor, kullanıyor ve koruyor: telefonunda neler kalıyor, sunucularımızda neler saklanıyor ve KVKK kapsamındaki hakların.',
      terms: 'LETRIXA kullanım koşulları: izin verilen kullanım, Premium satın alımları, çok oyunculu mod kuralları ve sorumluluk sınırlaması.',
      deleteAccount: 'LETRIXA hesabını ve ona bağlı tüm verileri uygulamadan ya da e-postayla nasıl silebileceğin ve tam olarak nelerin silindiği.',
    },
    notFoundTitle: 'Sayfa bulunamadı',
    notFoundDesc: 'Bu sayfa tahtanın bir yerinde kayboldu. Ana sayfaya dön ya da dilini seç.',
    notFoundCta: 'Ana sayfaya dön',
  },

  home: {
    title: 'Ücretsiz bulmaca ve kelime oyunları | Wexel ve LETRIXA',
    description: 'Android için ücretsiz kelime oyunları: harf çarkıyla çözülen bulmacalar ve günlük meydan okumasıyla Wexel; Boggle tarzı, ELO düellolu LETRIXA; ve LexiBlitz.',
    eyebrow: 'Kelime oyunları · Android',
    h1: 'Ücretsiz bulmaca ve kelime oyunları',
    lead: 'Üç oyun, kelimelerle oynamanın üç yolu. Wexel bizim çengel bulmaca oyunumuz: bir çarkın harflerini birleştirip bulmacayı doldur, reklam yok, internet gerekmez. LETRIXA, gerçek zamanlı 1’e 1 maçlarıyla Boggle tarzı bir harf tahtası. LexiBlitz ise saf hız: zorunlu harfler, yasak harfler ve affetmeyen bir saat.',
    wexel: {
      kind: 'Bulmaca',
      tagline: 'Parmağını çarkta gezdir. Bulmacayı doldur.',
      desc: 'Altı ya da yedi harflik bir çarkın harflerini birleştirerek kelimeler oluştur ve küçük çengel bulmacaları tamamla. Soru yok, süre yok: ipucu çarkın kendisi. Ücretsiz, reklamsız ve internetsiz.',
      points: ['700’e kadar ücretsiz bulmaca', 'Günlük meydan okuma: 5 denemede 7 harfli bir kelime', 'Roguelike The Forge, ELO’lu 1’e 1 düellolar ve arkadaşlarla odalar', 'İngilizce, İspanyolca, Portekizce, Fransızca ve İtalyanca'],
    },
    letrixa: {
      tagline: 'Tahtada kelimeleri bul. Arkadaşlarını yen.',
      desc: 'Süre bitmeden yan yana duran harfleri birleştirip kelime oluştur: tek başına, 17 bota karşı ya da gerçek oyunculara karşı, 12 dil sürümünde.',
      points: ['ELO ile gerçek zamanlı 1’e 1 eşleşme', 'Özel odalar ve bağlantıyla düellolar', 'Her gün 7 harfli bir kelime'],
    },
    lexiblitz: {
      tagline: 'Hızla kelime kur. Turu kazan.',
      desc: 'Her tur, sırayla kullanman gereken harfleri ve hiç kullanamayacağın harfleri gösterir. Hızlı ve geçerli kelimeleri art arda dizerek Girdap çarpanını başlat.',
      points: ['300 kampanya seviyesi', 'Gerçek zamanlı Arena ve günlük turnuvalar', 'Her birinin kendi sözlüğü olan 7 dil'],
    },
    compareTitle: 'Hangi kelime oyunu sana göre?',
    compareLead: 'Üçü de ücretsiz. Fark, oyunun temposunda ve meydan okumanın türünde.',
    compareRows: [
      { label: 'Nasıl oynanır', letrixa: '4×4, 5×5 veya 6×6 tahtada yan yana harfleri birleştir', lexiblitz: 'Her turun harf kurallarına uyan kelimeler yaz', wexel: 'Bir harf çarkında parmağını kaydırarak çengel bulmacayı doldurursun' },
      { label: 'Tempo', letrixa: 'Tahta başına 1–2 dakika ya da süresiz', lexiblitz: 'Birkaç saniyelik turlar; hızlı kelimeler çift puan', wexel: 'Süre yok: her bulmaca kendi hızında' },
      { label: 'Başkalarıyla', letrixa: 'Dereceli 1’e 1, arkadaşlarla odalar ve bağlantıyla düellolar', lexiblitz: 'Gerçek zamanlı Arena, özel odalar ve sıra tabanlı düellolar', wexel: 'ELO’lu 1’e 1 düellolar, 5 kişiye kadar odalar ve canlı The Forge' },
      { label: 'Günlük meydan okuma', letrixa: '7 harfli kelimeyi 5 denemede bul', lexiblitz: 'Herkes için aynı bulmaca, seriyle birlikte', wexel: '5 denemede 7 harfli bir kelime, seriyle' },
      { label: 'Diller', letrixa: '12 dil sürümü', lexiblitz: '7 dil', wexel: '5 dil (henüz Türkçe yok)' },
    ],
    compareAvailability: 'Durum',
    guidesTitle: 'LETRIXA’yı öğren: kurallar, modlar ve ipuçları',
    learnTitle: 'Oynamayı öğren: kurallar, modlar ve ipuçları',
    learnLead: 'Üç oyunun rehberleri: Wexel’in bulmacaları, LETRIXA’nın puan tablosu ve LexiBlitz’in harf kuralları.',
    wexelGuides: [
      { title: 'Wexel ile ücretsiz bulmacalar', desc: 'Soru olmadan, yalnızca harf çarkıyla bir bulmaca nasıl çözülür ve altın seviyeler nedir.' },
      { title: 'Wexel’in günlük meydan okuması', desc: 'Yedi harfli bir kelime, beş deneme ve her gün herkes için aynı bulmaca.' },
      { title: 'The Forge: roguelike mod', desc: 'Sınırlı hamleli turlar, harf başına puan ve turlar arasında seçilecek bir geliştirme.' },
    ],
    lexiGuides: [
      { title: 'LexiBlitz nasıl oynanır', desc: 'Sırayla kullanılacak mavi harfler, yasaklı kırmızı harfler, Girdap ve altın harf.' },
      { title: 'LexiBlitz oyun modları', desc: 'Kampanya, gerçek zamanlı Arena, turnuvalar, günlük meydan okuma, odalar ve güç kartları.' },
      { title: 'LexiBlitz hakkında sık sorulanlar', desc: 'Fiyat, diller, arkadaşlarla oynamak ve günlük meydan okuma.' },
    ],
    whyTitle: 'Kelimeleri sevenler için tasarlandı',
    why: [
      { title: 'Her dilde gerçek sözlükler', desc: 'Her dilin kendi kelime listesi ve harf dağılımı var; böylece her zaman gerçekten konuştuğun dilde oynarsın.' },
      { title: 'Ücretsiz ve aboneliksiz', desc: 'Üç oyun da ücretsiz. Wexel ve LETRIXA’da reklam yok; LETRIXA’nın Premium’u ise tek seferlik bir satın alma, asla aylık ücret değil.' },
      { title: 'Bağımsız, İspanya’da yapıldı', desc: 'Wexel, LETRIXA ve LexiBlitz, Ponferrada’dan (İspanya) bağımsız bir geliştirici tarafından tasarlanıp geliştiriliyor ve sık sık güncelleniyor.' },
    ],
    faq: [
      { q: 'Wexel nedir?', a: 'Harf çarkıyla oynanan bir çengel bulmaca oyunu: küçük bir bulmacayı dolduran kelimeleri oluşturmak için altı ya da yedi harfin üzerinde parmağını kaydırırsın. 700’e kadar seviye, günlük meydan okuma, The Forge ve 1’e 1 düellolar var ve internetsiz oynanır. Wexel İngilizce, İspanyolca, Portekizce, Fransızca ve İtalyanca; henüz Türkçe değil.' },
      { q: 'Wexel, LETRIXA ve LexiBlitz ücretsiz mi?', a: 'Evet. Wexel gerçekten ücretsiz: reklam yok, satın alma yok, abonelik yok. LETRIXA Google Play’de ücretsiz ve artık reklam içermiyor; üstelik 31 Aralık’tan önce katılan herkes Premium’u sonsuza kadar ücretsiz alıyor. LexiBlitz de tamamen ücretsiz oynanıyor.' },
      { q: 'iPhone’da veya bilgisayarda oynayabilir miyim?', a: 'Henüz değil. Şimdilik üç oyun da Android uygulaması ve iOS sürümü yok.' },
      { q: 'Hangi oyunla başlamalıyım?', a: 'Bulmacaları ve sakin oynamayı seviyorsan Wexel ile başla. Bir tahtada gizli kelimeler aramayı seviyorsan [LETRIXA](page:letrixa)’yı dene. Hızlı refleksleri ve kısa turları tercih ediyorsan LexiBlitz. Üçünde de arkadaşlarına meydan okuyabilirsin.' },
      { q: 'Hangi dillerde oynayabilirim?', a: 'LETRIXA’nın 12 dil sürümü var: İspanyolca, İngilizce (ABD ve Birleşik Krallık), Fransızca, Almanca, İtalyanca, Portekizce (Brezilya ve Portekiz), Felemenkçe, Endonezce, Türkçe ve Lehçe. LexiBlitz İspanyolca, İngilizce, Almanca, Fransızca, İtalyanca, Portekizce ve Türkçe oynanabiliyor. Wexel ise İngilizce (ABD ve Birleşik Krallık), İspanyolca, Portekizce (Brezilya ve Portekiz), Fransızca ve İtalyanca.' },
    ],
    ctaTitle: 'Bir oyun seç ve oynamaya başla',
    ctaDesc: 'Hiçbiri oynamak için kayıt olmanı istemiyor. Wexel’in bulmacalarıyla başla ya da LETRIXA ve LexiBlitz’i keşfet.',
  },

  letrixa: {
    title: 'LETRIXA: harflerden kelime türetme oyunu, ücretsiz',
    description: 'Harflerden kelime türet: 4×4’ten 6×6’ya tahtalarda, zamana karşı bir kelime avı. ELO’lu 1’e 1 maçlar, arkadaşlarla odalar, 17 bot ve günün kelimesi. Ücretsiz.',
    eyebrow: 'Android için ücretsiz kelime oyunu',
    h1: 'LETRIXA: arkadaşlarınla oynayacağın Boggle tarzı kelime oyunu',
    lead: 'Süre bitmeden yan yana duran harfleri birleştirip kelimeler oluştur. Tek başına ya da botlara karşı antrenman yap, gerçek zamanlı 1’e 1 maçlarla ELO sıralamasında yüksel ve her gün yeni bir 7 harfli kelimeyle serini sürdür.',
    stats: [
      { value: '12', label: 'dil' },
      { value: '100', label: 'başarım' },
      { value: '17', label: 'bot' },
      { value: '11', label: 'ELO ligi' },
    ],
    howTitle: 'LETRIXA nasıl oynanır',
    howLead: 'Kurallar üç adıma sığıyor. Tüm kurallar, puan tablosu ve ipuçları [Boggle benzeri oyun rehberimizde](page:howToPlay).',
    howSteps: [
      { title: 'Harfleri birleştir', desc: 'Birbirine değen harflere dokun ya da parmağını üzerlerinde kaydır: yatay, dikey veya çapraz. Her kare bir kelimede yalnızca bir kez kullanılır.' },
      { title: 'Geçerli kelimeler kur', desc: 'Kelimeler en az üç harfli olmalı ve oynadığın dilin sözlüğünde yer almalı. Geçerli kelimeler yeşil yanar.' },
      { title: 'Uzun kelimelerin peşine düş', desc: '3 harfli bir kelime 1 puan, 8 harfli bir kelime 15 puan değerindedir. Uzun kelimeler kazandırır; ön ve son eklere dikkat et.' },
    ],
    modesTitle: 'Altı farklı oyun modu',
    modesLead: 'Tek başına, botlara karşı, zamana karşı ya da gerçek insanlara karşı. Nasıl yarışacağına sen karar ver.',
    modes: [
      { tag: 'Dereceli · ELO', title: 'Gerçek zamanlı 1’e 1', desc: 'Seni benzer seviyedeki bir oyuncuyla eşleştiririz ve tur tur canlı oynarsınız. Her maç ELO puanını değiştirir.', guide: 'competitive' },
      { tag: '4 oyuncuya kadar (Premium ile 10)', title: 'Arkadaşlarla odalar', desc: 'Bir oda kur, kodu ya da QR’ı paylaş ve aynı tahtada canlı skorla 1 ila 5 tur oynayın.', guide: 'friends' },
      { tag: 'Eşzamansız 1’e 1', title: 'Düellolar', desc: 'Bir arkadaşına bağlantıyla meydan oku. İkiniz de aynı tahtayı istediğiniz zaman oynarsınız, yüksek skor kazanır.', guide: 'friends' },
      { tag: '17 rakip', title: 'Bot modu', desc: 'Kolaydan uzmana, kendi kişiliği olan 17 bota karşı oyna ve her birine karşı üç yıldıza kadar kazan.', guide: 'offline' },
      { tag: 'Günde bir kelime', title: 'Günlük meydan okuma', desc: 'Gizli 7 harfli kelimeyi beş denemede bul. Kelime, senin dilinde oynayan herkes için aynıdır.', guide: 'daily' },
      { tag: 'Antrenman', title: 'Tek oyunculu mod', desc: '4×4, 5×5 ve 6×6 tahtalarda Klasik, Sonsuz ve Kâşif modları, kendi temponda.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Oyunun etrafındaki her şey',
    features: [
      { title: 'Genel ve dile göre sıralama', desc: '11 lig boyunca Acemi’den Efsane’ye yüksel. Sezonlar üç ay sürer ve her dilde ilk 3 oyuncu rozet kazanır.' },
      { title: 'Arkadaş listesi', desc: 'Arkadaşlarını bağlantıyla ekle, ELO’larını gör ve istediğin zaman düelloya davet et.' },
      { title: 'Özel ligler', desc: 'Ligi bir Premium oyuncu kurar, arkadaşların ücretsiz sürümde olsalar bile 6 karakterlik bir kodla katılır.' },
      { title: '100 başarım ve 15 seviye', desc: 'Kelimeler, seriler, düellolar ve botlar için başarımların kilidini aç; buldukça seviye atla.' },
      { title: 'Zorunlu kayıt yok', desc: 'Hemen oynamaya başla. Hesap yalnızca Premium satın almak ve ilerlemeni eşitlemek için gerekir.' },
      { title: 'Dokun ya da kaydır', desc: 'Harfleri nasıl seçeceğini sen belirle; ses efektleri, titreşim ve takıldığında bir ipucu düğmesi seni bekliyor.' },
    ],
    premiumTitle: 'Premium: tek ödeme, abonelik yok',
    premiumDesc: 'LETRIXA ücretsiz ve reklamsızdır. Daha fazlasını istersen Premium, beş yıl geçerli tek seferlik bir ödemedir. Ülkene özel fiyat Google Play’de görünür. 31 Aralık’tan önce katılanlar için ömür boyu ücretsiz.',
    premiumPoints: ['Sınırsız çok oyunculu (ücretsiz: günde 15 maç)', '10 oyuncuya kadar odalar', 'Özel lig kurma', 'Özel botlar', 'Buluta kaydedilen ilerleme'],
    languagesTitle: '12 dil sürümünde oyna',
    languagesDesc: 'Her sürümün kendi sözlüğü ve harf dağılımı vardır; böylece tahtalar her dilde doğal görünür. Sıralamalar da dile göre ayrıdır.',
    faq: [
      { q: 'LETRIXA ücretsiz mi?', a: 'Evet. LETRIXA’yı ücretsiz indirip reklamsız oynayabilirsin. Premium, beş yıl boyunca ekstraların kilidini açan isteğe bağlı tek seferlik bir ödemedir; 31 Aralık’tan önce katılanlar içinse ömür boyu ücretsizdir.' },
      { q: 'Hesap oluşturmam gerekiyor mu?', a: 'Hayır. Hemen oynamaya başlayabilirsin. Hesap yalnızca Premium satın almak ve ilerlemeni cihazlar arasında korumak için gerekir.' },
      { q: 'LETRIXA internetsiz çalışır mı?', a: 'Antrenman, bot modu ve günlük meydan okuma çevrimdışı oynanabilir. 1’e 1, odalar, düellolar ve sıralamalar internet ister. Ayrıntılar [internetsiz kelime oyunu](page:offline) rehberinde.' },
      { q: 'iPhone sürümü var mı?', a: 'Henüz yok. LETRIXA şimdilik yalnızca Android için, Google Play üzerinden sunuluyor.' },
      { q: 'Puanlar nasıl hesaplanır?', a: 'Her kelime uzunluğuna göre puan kazandırır: 3 harf = 1 puan, 4 = 3, 5 = 5, 6 = 7, 7 = 10 ve 8 ya da daha fazla = 15.' },
      { q: 'LETRIXA, Boggle ile aynı mı?', a: 'Hayır. LETRIXA, klasik harf tablosu formatından ilham alan özgün bir oyundur; online çok oyunculu mod, ELO sıralaması ve 12 dil sürümünde sözlükler sunar. Boggle veya Hasbro ile hiçbir bağlantısı yoktur.' },
    ],
    ctaTitle: 'Kelime bulmaya hazır mısın?',
    ctaDesc: 'LETRIXA’yı Android’de ücretsiz indir ve arkadaşlarına bugün meydan oku.',
  },

  guides: {
    howToPlay: {
      title: 'Boggle benzeri kelime oyunu: kurallar ve ipuçları | LETRIXA',
      description: 'Boggle benzeri bir kelime oyunu online nasıl oynanır: kurallar, puanlama, 4×4’ten 6×6’ya tahtalar ve daha çok kelime bulma ipuçları. LETRIXA’da ücretsiz.',
      crumb: 'Kurallar ve ipuçları',
      card: { title: 'Boggle benzeri kelime oyunu nasıl oynanır', desc: 'Kurallar, puan tablosu, tahta boyutları ve daha çok kelime bulmanın yolları.' },
      eyebrow: 'Kurallar · puanlar · ipuçları',
      h1: 'Boggle benzeri kelime oyunu online nasıl oynanır',
      lead: 'Harf zarlarıyla oynanan klasik oyunu bildiysen fikri zaten biliyorsun: süre bitmeden bir harf tablosunda olabildiğince çok kelime bulmak. İşte online rakipler ve Türkçe dahil 12 dil sürümünde sözlüklerle LETRIXA’da nasıl işlediği.',
      sections: [
        {
          id: 'nedir',
          h2: 'Boggle benzeri oyun nedir?',
          body: [
            'Bir kelime avı bulmacası gibi, ama farklı bir yanı var: kelimeler düz çizgiler halinde saklı değil. Kare bir tahtada birbirine değen harfleri birleştirerek kelimeleri sen kurarsın. Ne kadar çok ve ne kadar uzun kelime bulursan o kadar çok puan kazanırsın.',
            'LETRIXA bu formatı telefonuna taşır. Sallanacak zar yok, kum saati yok, bir kelimenin geçerli olup olmadığı üzerine tartışma da yok: oyun her kelimeyi anında sözlükte kontrol eder.',
          ],
        },
        {
          id: 'kurallar',
          h2: 'Kurallar',
          body: ['Her tahta aynı basit kurallara uyar:'],
          list: [
            'Yan yana duran harfleri birleştir: yatay, dikey veya **çapraz**.',
            'Her kareyi aynı kelimede **yalnızca bir kez** kullan.',
            'Kelimeler **en az 3 harfli** olmalı.',
            'Yalnızca oynadığın dilin sözlüğündeki kelimeler sayılır.',
            'Harflere tek tek dokun ya da parmağını üzerlerinde kaydır; hangisi rahatına gelirse.',
          ],
        },
        {
          id: 'puanlama',
          h2: 'Puanlama: uzun kelimeler neden önemli',
          body: ['Puanlar kelime uzunluğundan çok daha hızlı artar; tek bir uzun kelime birkaç kısa kelimeden daha değerli olabilir.'],
          table: {
            head: ['Kelime uzunluğu', 'Puan'],
            rows: [['3 harf', '1'], ['4 harf', '3'], ['5 harf', '5'], ['6 harf', '7'], ['7 harf', '10'], ['8 harf veya fazlası', '15']],
          },
        },
        {
          id: 'tahtalar',
          h2: 'Tahta boyutları ve antrenman modları',
          body: [
            'Tek oyunculu modda 4×4, 5×5 veya 6×6 tahta seçersin. Klasik modda süre boyuta bağlıdır: 4×4 için 1 dakika, 5×5 için 1 dakika 30 saniye ve 6×6 için 2 dakika. Büyük tahtalar daha çok ve daha uzun kelime saklar.',
          ],
          list: [
            '**Klasik**: bonus kelimelerle sınırlı süre.',
            '**Sonsuz**: süre yok, tahtayı istediğin zaman değiştirebilirsin.',
            '**Kâşif**: tahtadaki tüm olası kelimeleri bulmaya çalış.',
          ],
        },
        {
          id: 'farklar',
          h2: 'Masa oyunundan farkı ne?',
          body: ['Temel fikir aynı, ama online oynamak karton bir kutunun yapamayacağı şeyleri mümkün kılar:'],
          list: [
            'Kendi seviyendeki oyunculara karşı [ELO puanlı](page:competitive) gerçek zamanlı 1’e 1 maçlar.',
            'Nerede olurlarsa olsunlar [arkadaşlarınla oynamak](page:friends) için özel odalar ve bağlantıyla düellolar.',
            'Seri ve sezon sıralamasıyla bir [günlük kelime bulmacası](page:daily).',
            'Antrenman için 17 bot, üstelik [internet bağlantısı olmadan](page:offline) bile.',
            '12 dil sürümünde sözlükler.',
          ],
        },
        {
          id: 'ipuclari',
          h2: 'Daha çok kelime bulmak için ipuçları',
          list: [
            'Türkçede sık görülen eklere bak (-LIK, -LI, -SIZ, -CI, -LER) ve kelimeleri bunların etrafında kur.',
            'Çaprazları unutma: oyuncuların en çok kaçırdığı bağlantılar onlardır.',
            'Kısa bir kelime bulduğunda onu uzatmayı dene. 4 harfli bir kelimenin içinde 6 harflisi saklı olabilir.',
            'Ünlüler tahtanın köprüleridir. Takıldığında onlardan başla.',
            'Hiçbir şey göremediğinde ipucu düğmesini kullan: tahtada bulunan bir kelimeyi gösterir.',
          ],
        },
      ],
      faq: [
        { q: 'Çapraz kelimeler sayılır mı?', a: 'Evet. Köşelerden birbirine değen harfler de komşudur, bu yüzden çapraz bağlantılar geçerlidir.' },
        { q: 'Bir kelimede aynı harfi iki kez kullanabilir miyim?', a: 'Yalnızca o harf iki farklı karede varsa. Aynı kare aynı kelimede tekrar kullanılamaz.' },
        { q: 'Ücretsiz mi?', a: 'Evet, LETRIXA Android’de ücretsiz. [LETRIXA’nın sunduğu her şeye göz at](page:letrixa).' },
      ],
      note: 'Boggle, Hasbro’nun tescilli markasıdır. LETRIXA bağımsız bir oyundur ve Hasbro ile bağlantılı değildir, Hasbro tarafından onaylanmamıştır.',
    },

    friends: {
      title: 'Arkadaşlarla online kelime oyunu oyna | LETRIXA',
      description: 'Arkadaşlarınla oynayabileceğin çok oyunculu kelime oyunu: kod veya QR ile özel odalar, bağlantıyla düellolar, arkadaş listesi ve özel ligler. Android’de ücretsiz.',
      crumb: 'Arkadaşlarla oyna',
      card: { title: 'Arkadaşlarla kelime oyunu oyna', desc: 'Özel odalar, bağlantıyla düellolar, arkadaş listesi ve özel ligler.' },
      eyebrow: 'Çok oyunculu · odalar · düellolar',
      h1: 'Arkadaşlarınla oynayabileceğin çok oyunculu kelime oyunu',
      lead: 'Aynı koltukta da olsanız farklı ülkelerde de, LETRIXA tanıdığın kişilerle oynamak için üç yol sunar: canlı odalar, herkesin uygun olduğunda oynadığı düellolar ve özel ligler.',
      sections: [
        {
          id: 'odalar',
          h2: 'Kod veya QR ile canlı odalar',
          body: [
            'Bir oda kur, tur sayısını (1 ile 5 arasında) seç ve kodu paylaş. Arkadaşların yanındaysa ekrandaki QR kodunu okutmaları yeterli.',
            'Herkes aynı anda aynı tahtayı oynar ve sıralama canlı olarak güncellenir. Ücretsiz oyuncuların kurduğu odalar en fazla 4 kişiliktir; Premium ile 10 kişiye kadar çıkar.',
          ],
        },
        {
          id: 'duellolar',
          h2: 'Düellolar: sana uygun olduğunda oyna',
          body: [
            'Aynı anda oynayamıyor musunuz? Bir düello gönder. Bir bağlantı ya da kod paylaşırsın, herkes aynı tahtayı uygun olduğunda oynar ve yüksek skor kazanır.',
            'Bir düello bir haftaya kadar açık kalır ve düellolar da sezon puanı kazandırır.',
          ],
        },
        {
          id: 'arkadas-listesi',
          h2: 'Arkadaş listen',
          body: [
            'Arkadaşlarını bir bağlantıyla davet et: bağlantıyı açıp kabul ettiklerinde birbirinizin listesinde görünürsünüz. Oradan ELO’larını görebilir, arkadaşlar arasındaki sıralamaya bakabilir ve onları düelloya davet edebilirsin.',
          ],
        },
        {
          id: 'ligler',
          h2: 'Grubun için özel ligler',
          body: [
            'Düzenli oynayan gruplar için özel lig, 7, 14 veya 30 günlük size özel bir sıralama sunar. Ligi bir Premium oyuncu kurar ve 6 karakterlik bir kod paylaşır; ücretsiz sürümü kullananlar dahil herkes katılabilir.',
          ],
        },
        {
          id: 'baslangic',
          h2: 'Arkadaşlarınla oynamaya nasıl başlarsın',
          ordered: true,
          list: [
            'LETRIXA’yı Android telefonuna yükle. Ücretsiz.',
            'Çok oyunculu bölümüne gir ve bir oda kur ya da bir düello başlat.',
            'Kodu, QR’ı veya bağlantıyı arkadaşlarına gönder.',
            'Aynı tahtayı oynayın ve skorlarınızı karşılaştırın.',
          ],
        },
      ],
      faq: [
        { q: 'Arkadaşlarımın uygulamaya ihtiyacı var mı?', a: 'Evet, herkes Android için LETRIXA uygulamasında oynar. Uygulama yüklü olmadan davet bağlantını açan kişi, indirmesi için Google Play’e yönlendirilir.' },
        { q: 'Farklı dillerde oynayabilir miyiz?', a: 'Her oda kendi dilinde oynanır. Uygulaman başka bir dile ayarlıysa LETRIXA katılmadan önce seni uyarır ve maç odanın dilinde oynanır.' },
        { q: 'Maç sayısında sınır var mı?', a: 'Ücretsiz oyuncular günde 15 çok oyunculu maç oynayabilir. Premium bu sınırı kaldırır. Daha fazla rekabet mi istiyorsun? [ELO’lu 1’e 1 maçları](page:competitive) dene.' },
      ],
    },

    competitive: {
      title: 'Rekabetçi kelime oyunu: ELO ile 1’e 1 | LETRIXA',
      description: 'Gerçek zamanlı dereceli 1’e 1 kelime maçları: ELO’ya göre eşleşme, Acemi’den Efsane’ye 11 lig, üç aylık sezonlar ve dile göre sıralamalar.',
      crumb: '1’e 1 ve ELO',
      card: { title: 'ELO ile rekabetçi 1’e 1 kelime maçları', desc: 'Eşleşme, ELO puanı, 11 lig ve sezonlar.' },
      eyebrow: 'Dereceli · gerçek zamanlı',
      h1: 'Rekabetçi kelime oyunu: ELO ile online 1’e 1',
      lead: 'Sıradan maçlardan fazlasını mı arıyorsun? LETRIXA’nın dereceli modunda kendi seviyendeki gerçek insanlarla karşılaşırsın, her maç önemlidir ve puanın hangi ligde oynayacağını belirler.',
      sections: [
        {
          id: 'eslesme',
          h2: 'Gerçek zamanlı 1’e 1 eşleşme',
          body: [
            'Maç formatını seç, LETRIXA seni aynı şeyi arayan benzer seviyedeki bir oyuncuyla eşleştirsin. Aynı tahtayı tur tur canlı oynarsınız; iki skor da ekranda görünür ve rakibine hızlı bir tepki gönderebilirsin.',
          ],
        },
        {
          id: 'elo',
          h2: 'ELO puanı nasıl çalışır',
          body: [
            'Herkes 1000 ELO ile başlar. Daha güçlü bir oyuncuyu yenmek, daha zayıf birini yenmekten daha çok puan kazandırır; daha düşük puanlı bir rakibe kaybetmek ise daha çok puan kaybettirir. Maçtaki tur sayısı da puanının ne kadar değişeceğini etkiler.',
            'ELO’nu yalnızca çok oyunculu maçlar değiştirir. Maç biterken bağlantın koparsa sonuç, yeniden bağlandığında kaydedilir.',
          ],
        },
        {
          id: 'ligler',
          h2: 'Acemi’den Efsane’ye 11 lig',
          body: ['ELO’n seni en alttan en üste doğru şu on bir ligden birine yerleştirir:'],
          ordered: true,
          list: ['Acemi', 'Çırak', 'Bronz', 'Gümüş', 'Altın', 'Safir', 'Yakut', 'Elmas', 'Usta', 'Büyük Usta', 'Efsane'],
        },
        {
          id: 'sezonlar',
          h2: 'Üç aylık sezonlar ve rozetler',
          body: [
            'Sıralamalar üç aylık sezonlar halinde işler. Bir sezon kapandığında her dilin ilk üç oyuncusu özel bir rozet kazanır.',
          ],
        },
        {
          id: 'siralamalar',
          h2: 'Genel ve dile göre sıralamalar',
          body: [
            'Bir genel sıralama ve her dil için ayrı bir sıralama vardır; böylece aynı sözlükle oynayan kişilerle karşılaştırılırsın. [Günlük meydan okumanın](page:daily) da kendi sezon sıralaması vardır.',
          ],
        },
        {
          id: 'botlar',
          h2: 'Botlara karşı ısın',
          body: [
            'Dereceli bir maçtan önce, kolaydan uzmana kendi kişiliği olan 17 bota karşı becerilerini geliştir. Bot maçları ELO’nu değiştirmez ama sezon puanı kazandırır ve [internet olmadan](page:offline) da oynanabilir.',
          ],
        },
      ],
      faq: [
        { q: 'Dereceli 1’e 1 ücretsiz mi?', a: 'Evet. Ücretsiz oyuncular günde 15 çok oyunculu maç oynayabilir; Premium ile sınırsızdır.' },
        { q: 'Kendi seviyemde biriyle mi eşleşirim?', a: 'Eşleşme sistemi, benzer ELO’ya sahip ve aynı formatı seçen oyunculara öncelik verir.' },
        { q: 'Tanıdığım kişilerle de oynayabilir miyim?', a: 'Elbette. Özel odalar ve düellolar eşleşme sisteminden geçmez: [arkadaşlarınla nasıl oynayacağına](page:friends) göz at.' },
      ],
    },

    daily: {
      title: 'Günün kelimesi: 7 harfli, Wordle tarzı bulmaca | LETRIXA',
      description: 'Günün 7 harfli kelimesini beş denemede bul, Wordle tarzında. Senin dilindeki herkes için aynı kelime; günlük seri ve sezon sıralaması var. Ücretsiz.',
      crumb: 'Günlük bulmaca',
      card: { title: 'Günlük kelime bulmacası', desc: 'Günde bir 7 harfli kelime, beş deneme ve sezon sıralaması.' },
      eyebrow: 'Günde bir kelime',
      h1: 'Günün kelimesi: 7 harfli kelimeyi Wordle tarzında bul',
      lead: 'LETRIXA her gün 7 harfli bir kelime saklar. Onu bulmak için beş denemen var ve ne kadar hızlı olursan o kadar çok puan kazanırsın. Birkaç dakikanı alır ve senin dilinde oynayan herkes için kelime aynıdır.',
      sections: [
        {
          id: 'nasil-calisir',
          h2: 'Günlük meydan okuma nasıl çalışır',
          body: [
            '7 harfli bir kelime oluştur ve gönder. Her denemeden sonra harfler doğru yerde mi, yoksa kelimede var ama başka bir yerde mi olduklarını gösterir; böylece her deneme seni çözüme yaklaştırır. Beş deneme hakkın var.',
            'Kelime gece yarısı değişir ve senin dilinde oynayan herkes için aynıdır; bu da sonuçlarını arkadaşlarınla karşılaştırmayı kolaylaştırır.',
          ],
        },
        {
          id: 'puanlar',
          h2: 'Puanlar nasıl hesaplanır',
          body: [
            'Skorun, kelimeyi kaçıncı denemede bulduğuna bağlıdır; buna her dakika 7 azalan ve beş dakikada sıfırlanan en fazla 35 puanlık bir süre bonusu eklenir. En yüksek skor 135 puandır.',
          ],
          table: {
            head: ['Bulunduğu deneme', 'Taban puan'],
            rows: [['1. deneme', '100'], ['2. deneme', '80'], ['3. deneme', '60'], ['4. deneme', '40'], ['5. deneme', '20']],
          },
        },
        {
          id: 'seri',
          h2: 'Seriler ve hatırlatıcılar',
          body: [
            'Serini uzatmak için her gün oyna. 3 ile 180 gün arası seriler için başarımlar var ve hiçbir kelimeyi kaçırmamak için günlük bir hatırlatıcı kurabilirsin.',
          ],
        },
        {
          id: 'siralama',
          h2: 'Bulmaca için sezon sıralaması',
          body: [
            'Günlük meydan okuma puanları sezon boyunca toplanır. Sezon bittiğinde her dilin ilk üç oyuncusu rozet alır; yani istikrar, şanslı bir günden daha önemlidir. Sezonlar [dereceli 1’e 1](page:competitive) ile aynı şekilde işler.',
          ],
        },
        {
          id: 'paylas',
          h2: 'Sonucunu kelimeyi ele vermeden paylaş',
          body: [
            'Bitirdiğinde, kaç denemede bulduğunu gösteren renkli karelerden oluşan bir tablo paylaşabilirsin; kelimeyi açık etmeden.',
          ],
        },
        {
          id: 'kelimeler',
          h2: 'Özenle seçilmiş kelimeler',
          body: [
            'Günlük kelimeler, rastgele sözlük maddelerinden değil, her dil için özenle hazırlanmış listelerden gelir; bu yüzden garip kısaltmalarla karşılaşmazsın. Kelimeler sabit bir sırayı izler ve yıllarca tekrar etmez.',
          ],
        },
      ],
      faq: [
        { q: 'Kelime saat kaçta değişir?', a: 'Telefonundaki tarihe göre gece yarısı.' },
        { q: 'Günlük bulmacayı internetsiz oynayabilir miyim?', a: 'Evet. Kelime listeleri uygulamanın içinde olduğu için bulmaca bağlantı olmadan da çalışır. [İnternetsiz oynayabileceğin](page:offline) diğer modlara da göz at.' },
        { q: 'Günün bulmacasını tekrar oynayabilir miyim?', a: 'Hayır. Her günlük bulmaca yalnızca bir kez oynanabilir; böylece herkes eşit şartlarda yarışır.' },
      ],
      note: 'Wordle, The New York Times Company’nin tescilli markasıdır. LETRIXA bağımsız bir oyundur ve bu şirketle bağlantılı değildir.',
    },

    offline: {
      title: 'İnternetsiz kelime oyunu: çevrimdışı oyna | LETRIXA',
      description: 'İnternet olmadan oynanan kelime oyunu: 4×4’ten 6×6’ya tahtalarda antrenman, kolaydan uzmana 17 bot ve günlük bulmaca. Android için ücretsiz.',
      crumb: 'İnternetsiz oyna',
      card: { title: 'İnternetsiz kelime oyunu oyna', desc: 'Bağlantı olmadan antrenman modları, 17 bot ve günlük bulmaca.' },
      eyebrow: 'Tek oyunculu · bağlantısız',
      h1: 'Çekmediği yerlerde oynamak için internetsiz kelime oyunu',
      lead: 'Uçakta, metroda ya da sadece internet paketini korumak için: LETRIXA’nın sözlükleri uygulamanın içindedir, yani internet bağlantısı olmadan da kelime bulmaya devam edebilirsin.',
      sections: [
        {
          id: 'cevrimdisi',
          h2: 'Çevrimdışı neler oynayabilirsin',
          body: ['Başka oyuncuların dahil olmadığı her şey internetsiz çalışır:'],
          list: [
            'Klasik, Sonsuz veya Kâşif modunda **tek başına antrenman**.',
            '17 rakibe karşı **bot modu**.',
            '7 harfli kelimesiyle **[günlük bulmaca](page:daily)**.',
          ],
        },
        {
          id: 'antrenman',
          h2: 'Kendi temponda antrenman yap',
          body: [
            '4×4, 5×5 veya 6×6 bir tahta ve bir mod seç. Klasik, süre ve bonus kelimeler ekler; Sonsuz’un süre sınırı yoktur ve tahtayı dilediğin gibi değiştirmene izin verir; Kâşif ise tahtadaki tüm kelimeleri bulmanı ister.',
            'Gerçek insanlara karşı oynamadan önce yaygın harf kombinasyonlarını öğrenmenin en iyi yolu budur. Kurallar [Boggle benzeri oyun rehberimizde](page:howToPlay) anlatılıyor.',
          ],
        },
        {
          id: 'botlar',
          h2: 'Kendi kişiliği olan 17 bot',
          body: [
            'Botlar, kolaydan uzmana dört zorluk seviyesine yayılır. Her birine karşı üç yıldıza kadar kazanmak, seviye atlamak ve başarımların kilidini açmak için onları yen. Bazı botlar yalnızca Premium oyunculara özeldir.',
          ],
        },
        {
          id: 'baglanti',
          h2: 'Bağlantı gerektirenler',
          body: [
            'Başka oyuncuları içeren her şey internet ister: gerçek zamanlı 1’e 1, odalar, düellolar, arkadaşlar ve sıralamalar. Yeniden bağlandığında hemen bir [arkadaş maçına](page:friends) ya da [dereceli 1’e 1’e](page:competitive) geçebilirsin.',
          ],
        },
        {
          id: 'ipuclari',
          h2: 'Çevrimdışı oyundan en iyi şekilde yararlan',
          list: [
            'Her tahtada kaçırdığın kelimeleri görmek için Kâşif modunu kullan.',
            '15 puana kadar kazandıran uzun kelimeleri görmek için 6×6 tahtalarda antrenman yap.',
            'Tek yıldızla yendiğin botlara geri dön ve üç yıldızın hepsini hedefle.',
          ],
        },
      ],
      faq: [
        { q: 'Ek bir şey indirmem gerekiyor mu?', a: 'Hayır. Sözlükler, uygulamayı yüklediğinde zaten içinde gelir.' },
        { q: 'Çevrimdışı oynarken ilerlemem kaydedilir mi?', a: 'Evet. İstatistiklerin ve başarımların telefonuna kaydedilir. Premium ile ayrıca buluta yedeklenir.' },
        { q: 'Çevrimdışı oynamak ücretsiz mi?', a: 'Evet. Antrenman, botlar ve günlük bulmaca ücretsizdir; yalnızca bazı özel botlar Premium gerektirir.' },
      ],
    },

    wordPuzzles: {
      title: 'Çengel bulmaca, harf çarkı ve anagram: ücretsiz oyunlar',
      description: 'Harf çarkıyla çengel bulmaca, anagram, kelime avı ve günün kelimesi: Android için hangi ücretsiz kelime oyununu seçmeli? Reklamsız ve internetsiz.',
      crumb: 'Çengel bulmaca ve harf çarkı',
      card: { title: 'Çengel bulmaca, harf çarkı ve anagram', desc: 'Çengel bulmaca, kelime avı, anagram ya da günün kelimesini seviyorsan hangi oyunu seçmelisin.' },
      eyebrow: 'Ücretsiz kelime oyunları',
      h1: 'Çengel bulmaca, harf çarkı ve diğer ücretsiz kelime oyunları',
      lead: 'Çengel bulmaca, kelime avı ya da günün kelimesini tahmin etmeyi seviyorsan, hangi oyunumuzun neye uygun olduğunu burada bulabilirsin. Hepsi Android’de ücretsiz; Wexel ve LETRIXA internetsiz de oynanır.',
      sections: [
        {
          id: 'cengel-bulmaca',
          h2: 'Harf çarkıyla ücretsiz çengel bulmaca',
          body: [
            '[Wexel](wexel:crosswords)’de her seviye, birbirini kesen beş ila sekiz kelimelik küçük bir çengel bulmaca. Soru yok: ipucu altı ya da yedi harflik bir çark ve bulmacadaki bütün kelimeler bu harflerle kuruluyor. Parmağını harften harfe kaydır; kelime tablodaysa kendiliğinden yerleşir.',
            '**700’e kadar bulmaca** var (İngilizcede 450), süre ve reklam yok. Wexel İngilizce, İspanyolca, Portekizce, Fransızca ve İtalyanca oynanıyor; henüz Türkçe değil.',
          ],
        },
        {
          id: 'harf-carki',
          h2: 'Harf çarkı oyunları: bulmacadan fazlası',
          body: [
            'Çark bununla bitmiyor. Wexel’de ayrıca dört harfle başlayıp tüm kelimelerini bulduğunda bir harf daha kazanan **büyüyen çark** ve harfleri kendin seçtiğin, her kelimenin harflerine göre puan aldığı roguelike bir çark olan [The Forge](wexel:forge) var.',
          ],
        },
        {
          id: 'kelime-avi',
          h2: 'Kelime avını seviyorsan: tahtada kelime ara',
          body: [
            'Kelime avında kelimeler düz çizgiler halinde saklanır. [LETRIXA](page:letrixa)’da tahta 4×4’ten 6×6’ya kadar ve kelimeler komşu harfleri her yönde, çapraz ve köşe dönerek birleştirerek kurulur; yani her zaman sandığından fazla kelime vardır. Zamana ve başka oyunculara karşı oynanan, Türkçe sözlüklü [Boggle benzeri bir kelime oyunu](page:howToPlay).',
          ],
        },
        {
          id: 'anagram',
          h2: 'Anagram: harflerden kelime türetmek',
          body: [
            'Bir avuç harften çıkabilecek tüm kelimeleri bulmayı seviyorsan iki oyun da sana göre. LETRIXA’da uzun kelimeler kısa olanlardan çok daha fazla puan getirir; bu yüzden ekleri ve kökleri aramak işe yarar. Wexel’de ise her çark aynı anda birkaç kelime saklar.',
          ],
        },
        {
          id: 'gunun-kelimesi',
          h2: 'Wordle tarzında 7 harfli günün kelimesi',
          body: [
            'İkisinde de aynı fikre dayanan bir günlük meydan okuma var: yedi harfli bir kelime ve beş deneme; renkli ipuçları hangi harfin doğru yerde olduğunu gösterir. [LETRIXA](page:daily)’da kelime senin dilinde oynayan herkes için aynıdır ve sezon sıralamasına eklenir; [Wexel](wexel:daily)’de ise onu on iki harflik bir çarkta ararsın.',
          ],
        },
        {
          id: 'hangisi',
          h2: 'Hangi oyunu seçmeliyim?',
          table: {
            head: ['Şunu seviyorsan…', 'Dene'],
            rows: [
              ['Çengel bulmaca', 'Wexel (İngilizce)'],
              ['Harf çarkları ve anagramlar', 'Wexel'],
              ['Kelime avı', 'LETRIXA'],
              ['Gerçek zamanlı 1’e 1 maçlar', 'LETRIXA'],
              ['Türkçe günün kelimesi', 'LETRIXA'],
              ['Refleks isteyen hızlı turlar', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Bulmacalarda soru var mı?', a: 'Hayır. Wexel’de tek ipucu harf çarkı: bulmacadaki bütün kelimeler onun harfleriyle kuruluyor. Bu yüzden her seviye birkaç dakika sürüyor.' },
        { q: 'Wexel Türkçe mi?', a: 'Henüz değil. Wexel İngilizce, İspanyolca, Portekizce, Fransızca ve İtalyanca. Türkçe oynamak istiyorsan Türkçe sözlüklü [LETRIXA](page:letrixa) doğru seçim.' },
        { q: 'Ücretsiz ve reklamsız mı?', a: 'Evet. Wexel’de reklam da satın alma da yok; LETRIXA’da da artık reklam yok. İkisi de Google Play’de ücretsiz.' },
        { q: 'İnternetsiz oynanır mı?', a: 'Evet. Wexel’in bulmacaları ve günlük meydan okuması, LETRIXA’nın tek kişilik modu, botları ve günlük meydan okuması bağlantı olmadan çalışır. Daha fazlası için: [internetsiz kelime oyunu](page:offline).' },
      ],
      note: 'Boggle, Hasbro’nun; Wordle ise The New York Times Company’nin tescilli markasıdır. Wexel ve LETRIXA bağımsız oyunlardır ve ikisiyle de bağlantılı değildir.',
    },
  },
}
