import type { Translations } from '../types'

export const tr: Translations = {
  seo: {
    title: 'LETRIXA — Ücretsiz Kelime Oyunu, Online Oyna ve İndir',
    description: 'Ücretsiz kelime oyunu: harfleri birleştirip kelime bul, arkadaşlarınla online çok oyunculu oyna, 1v1 düello, günlük görev ve ligler. Premium ile reklamsız. 12 dil.',
    keywords: 'kelime oyunu, kelime oyunları ücretsiz, kelime oyunu oyna, kelime oyunu indir, kelime oyunu indir ücretsiz, kelime oyunları oyna, kelime oyunu internetsiz, harf oyunu, çok oyunculu kelime oyunu, kelime bulmaca, reklamsız kelime oyunu, boggle',
  },
  daily: {
    nameLabel: 'Adın',
    nameHint: 'Yalnızca bu cihazda saklanır.',
    navCta: 'Günlük web meydan okumasını oyna',
    loading: 'Tahta yükleniyor…',
    timeLabel: 'Süre',
    pointsLabel: 'Puan',
    wordsLabel: 'Kelime',
    tap: 'Dokun',
    drag: 'Sürükle',
    sound: 'Ses',
    muted: 'Sessiz',
    themeLight: 'Açık mod',
    themeDark: 'Koyu mod',
    home: '← Ana sayfa',
    hiddenLabel: 'Gizli kelime · 7 harf',
    hiddenBonusNow: 'mevcut bonus {b}',
    hiddenNextIn: '{s}sn sonra bir harf daha açılır (bonus {b} olacak).',
    hiddenNoMore: 'Açılacak harf kalmadı.',
    submit: 'Gönder',
    clear: 'Temizle',
    finishNow: 'Şimdi bitir',
    restart: 'Sıfırla (sadece prototip)',
    msgMin3: 'En az 3 harf.',
    msgAlready: '{w} zaten sende vardı.',
    msgNotInDict: '{w} sözlükte yok.',
    msgHidden: 'Gizli kelime! +{p} ve +{b} bonus.',
    msgSevenNotHidden: '{w}: 7 harf ama gizli olan değil. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Bitişik harflere dokun ve Gönder’e bas (ya da sonuncuya tekrar dokun).',
    helpDrag: 'Bitişik harflerin üzerinde sürükle ve bırak.',
    foundTitle: 'Bulunan · {total} kelimeden {n}',
    foundNone: 'Henüz yok.',
    endSummary: '{total} kelimeden {n} · olası en yüksek {max}',
    endHiddenYes: 'gizli kelime bulundu',
    endHiddenNo: '{w} kelimesini bulamadın',
    endMissed: 'Kaçırdığın en iyileri',
    endPitch: 'Uygulamada gerçek zamanlı 1v1, 4×4–6×6 tahtalar, günlük seri, ELO ve özel ligler var.',
    boardTitle: 'Bugünün sıralaması',
    boardPlayer: 'Oyuncu',
    boardPoints: 'Puan',
    boardYou: 'Sen',
    boardSample: 'Örnek veri: gerçek sıralama için sunucu gerekir.',
  },
  nav: { privacy: 'Gizlilik', terms: 'Koşullar', download: 'İndir' },
  footer: { privacy: 'Gizlilik politikası', terms: 'Koşullar', contact: 'İletişim' },
  hero: {
    badge: "Google Play'de mevcut",
    titleLine1: 'Ücretsiz kelime oyunu.',
    titleLine2: 'Arkadaşlarınla oyna.',
    desc: "Harfleri birleştirip kelime bulduğun Boggle tarzı harf oyunu: gerçek zamanlı online çok oyunculu, 1v1 düellolar, bota karşı mod, günlük meydan okuma ve özel ligler. 12 dil, 100 başarım, küresel sıralama.",
    ctaSecondary: 'Daha fazla keşfet',
    scrollCue: 'Kaydır',
  },
  playStore: { label: "ŞURADAN İNDİR:", googlePlay: 'Google Play' },
  stats: { languages: 'dil', achievements: 'başarım', levels: 'seviye', words: 'kelime' },
  modes: {
    kicker: 'Oyun modları',
    titleStart: 'Oynamanın ',
    titleHighlight: 'altı yolu',
    lead: 'Tek başına, botlara karşı, zamana karşı veya arkadaşlarına karşı. Nasıl yarışacağına sen karar ver.',
    list: [
      {
        tag: 'Yabancılara karşı · ELO',
        title: 'Gerçek zamanlı 1v1',
        desc: 'Seni hemen seviyene uygun bir rakiple canlı eşleştiririz. Her maç ELO\'nu ve seviyeni artırır ya da azaltır.',
        features: ['ELO eşleştirme', 'Canlı maç', 'Bronzdan Efsaneye'],
      },
      {
        tag: '8 oyuncuya kadar',
        title: 'Çok oyunculu',
        desc: 'QR kodlu bir oda oluştur. Arkadaşlarınla paylaş ve ortak tahta ile canlı sıralamada 5 turda yarış.',
        features: ['QR ile özel odalar', '5 senkron tur', 'Gerçek zamanlı sıralama'],
      },
      {
        tag: 'Asenkron 1v1 meydan okuma',
        title: 'Düello',
        desc: 'Bir arkadaşına meydan oku: bir bağlantı paylaş, aynı tahtayı istediğiniz zaman oynayın ve puanlar karşılaştırılsın.',
        features: ['Bağlantıyla paylaş', 'Aynı tahta', 'Yanıtlamak için 6 güne kadar'],
      },
      {
        tag: '17 rakip · 4 seviye',
        title: 'Bot Modu',
        desc: 'Kendine özgü kişiliği olan 17 rakibe karşı tek başına oyna, Kolaydan Uzmana. Her bota karşı puan kazanarak seviye atla (1’den 100’e).',
        features: ['Kolaydan Uzmana', 'Seviye ilerlemesi', 'Yıldızlar ve başarımlar'],
      },
      {
        tag: 'Günde bir kelime',
        title: 'Günlük meydan okuma',
        desc: 'Gizli 7 harfli bir kelime. Bulmak için 5 deneme. Günlük serini koru ve sonucunu paylaş.',
        features: ['Aynı küresel görev', 'Günlük seri', 'Sonucu paylaş'],
      },
      {
        tag: 'Tek başına çalış',
        title: 'Tek kişilik mod',
        desc: 'Klasik, sonsuz veya kâşif modunda 4×4, 5×5 ve 6×6 tahtalar. Kendi temponda istatistiklerini geliştir.',
        features: ['3 mod · 3 boyut', 'Zaman baskısı yok', 'İpuçları ve bonus kelimeler'],
      },
    ],
  },
  showcase: {
    badge: 'Mobil için tasarlandı',
    titleStart: 'Modern tasarım, ',
    titleHighlight: 'sezgisel kontroller',
    desc: 'Harfleri birleştirmek için sürükle ya da teker teker dokun. Özel maskot, ses efektleri, dokunsal geri bildirim, özenli animasyonlar. Zamanına saygı duyan rafine bir deneyim.',
    items: [
      'Ultra hızlı yükleme süreleri',
      'Zorunlu giriş yok — hemen başla',
      'İsteğe bağlı tek seferlik premium ödeme (abonelik değil)',
    ],
  },
  features: {
    kicker: 'Özellikler',
    titleLine1: 'İhtiyacın olan her şey',
    titleLine2: 'fazlası yok',
    lead: 'Saçmalık yok. Hile yok. Sadece kelimeler, rekabet ve eğlence.',
    list: [
      { title: 'Küresel sıralama', desc: 'Her maç ELO\'nu değiştirir. Bronzdan Efsaneye, sezon sezon yüksel.' },
      { title: 'Arkadaşlar', desc: 'Arkadaş ekle, ELO\'larını gör ve istediğin zaman meydan oku.' },
      { title: 'Özel ligler', desc: '7, 14 veya 30 günlük ligini (premium) oluştur. Kodu grubunla paylaş.' },
      { title: '12 dil', desc: 'İspanyolca, İngilizce (US/UK), Fransızca, Almanca, İtalyanca, Portekizce (BR/PT), Felemenkçe, Endonezce, Türkçe ve Lehçe. Gerçek sözlükler.' },
      { title: '100 başarım · 15 sv.', desc: 'Bulduğun her kelimeyi ödüllendiren bir ilerleme sistemi.' },
      { title: 'Zorunlu giriş yok', desc: 'Hemen oynamaya başla. Yalnızca senkronizasyon istersen hesap oluştur.' },
      { title: 'Tek seferlik premium', desc: 'Abonelik değil. Tek ödeme reklamları kaldırır ve özel ligleri açar.' },
    ],
  },
  premium: {
    badge: 'Tek seferlik ödeme · Abonelik değil',
    titleLine1: 'Reklam yok.',
    titleLine2: 'Kendi liglerini oluştur.',
    desc: 'Tek bir ödeme reklamları sonsuza dek kaldırır ve arkadaş grubuna meydan okumak için 7, 14 veya 30 günlük özel lig oluşturmayı açar.',
  },
  faq: {
    kicker: 'Sorular',
    title: 'Sıkça sorulan sorular',
    lead: 'Başka sorun varsa bize yaz.',
    items: [
      { q: 'Ücretsiz mi?', a: 'Evet. Uygulama reklamlarla ücretsizdir. Premium plan tek seferlik bir ödemedir (abonelik değil) ve reklamları kaldırır + özel ligleri açar.' },
      { q: 'Hesap oluşturmam gerekir mi?', a: 'Hayır. Hemen oynamaya başla. İstatistiklerini cihazlar arasında senkronlamak veya küresel sıralamada yükselmek istersen kaydolabilirsin.' },
      { q: 'Hangi dillerde?', a: 'İspanyolca, İngilizce (US ve UK), Fransızca, Almanca, İtalyanca, Portekizce (Brezilya ve Portekiz), Felemenkçe, Endonezce, Türkçe ve Lehçe. Her dilin kendi sözlüğü var.' },
      { q: 'İnternetsiz çalışır mı?', a: 'Alıştırma modu, günlük meydan okuma ve bota karşı mod, sözlük indirildikten sonra çevrimdışı çalışır. Gerçek zamanlı çok oyunculu ve düellolar bağlantı gerektirir.' },
      { q: 'iPhone sürümü olacak mı?', a: 'Şimdilik yalnızca Android. iOS gelecekteki sürümler için değerlendiriliyor.' },
      { q: 'Puan nasıl hesaplanır?', a: 'Her kelime uzunluğuna göre puan verir: 3 harf = 1 puan, 4 = 3, 5 = 5, 6 = 7, 7 = 10 ve 8 veya daha fazlası = 15 puan. Kelime ne kadar uzunsa o kadar çok puan.' },
    ],
  },
  finalCta: {
    titleStart: 'Kelimeleri ',
    titleHighlight: 'bulmaya hazır mısın?',
    desc: "LETRIXA'yı Android'ine ücretsiz indir. Giriş yok, bekleme yok, saçmalık yok.",
    releaseNote: "Google Play'de yayında.",
  },
  notFound: {
    title: 'Sayfa bulunamadı',
    desc: 'Görünüşe göre bu sayfa tahtada kaybolmuş...',
    button: 'Ana sayfaya dön →',
  },
  duel: {
    title: "LETRIXA'da sana meydan okundu",
    descAndroid: "Meydan okuma açılıyor… LETRIXA yüklü değilse seni Google Play'e götürürüz.",
    descDesktop: "Aynı tahtayı oynamak için bu meydan okumayı Android telefonundaki LETRIXA uygulamasından aç.",
    download: "LETRIXA'yı indir",
    challengeLabel: 'Meydan okuma:',
  },
  join: {
    title: 'Bir LETRIXA oyununa davet edildin',
    descAndroid: "Oyun açılıyor… LETRIXA yüklü değilse seni Google Play'e götürürüz.",
    descDesktop: 'Bu kodu girerek Android telefonundaki LETRIXA uygulamasından katıl.',
    download: "LETRIXA'yı indir",
    codeLabel: 'Kod:',
  },
  friend: {
    title: 'LETRIXA’da bir arkadaşlık isteği',
    descAndroid: 'LETRIXA açılıyor… Arkadaş olmak için isteği uygulamada kabul et. Yüklü değilse seni Google Play’e götürürüz.',
    descDesktop: 'Biri LETRIXA’da arkadaşın olmak istiyor. Kabul etmek için bu bağlantıyı LETRIXA yüklü Android telefonunda aç.',
    download: 'LETRIXA’yı indir',
    codeLabel: 'Kod:',
  },
  legal: {
    back: '← Ana sayfaya dön',
    lastUpdated: 'Son güncelleme: 1 Ocak 2026 · Sürüm 1.0.0',
    deleteAccount: {
      title: `Hesabı sil`,
      sections: [
        { title: `Uygulamada (önerilir)`, body: `LETRIXA → Ayarlar → Hesabı sil bölümünü aç ve onayla. Silme işlemi anında gerçekleşir ve geri alınamaz.` },
        { title: `E-posta ile (uygulamayı zaten kaldırdıysan)`, body: `Kendi adresinden letrixagame@gmail.com adresine, oyuncu adını belirterek (örn. «MANU-3K7») yaz. Talebi en geç 30 gün içinde işleme alırız.` },
        { title: `Neler silinir`, body: `- Profilin (ad, avatar, cihaz tanımlayıcısı ve premium kullanıcılar için giriş hesabın).
- İstatistikler, başarımlar, maç geçmişi ve ELO.
- Arkadaşlar, özel ligler, düellolar ve eşleştirme verileri.
- Premium durumun ve ilişkili cihazlar.` },
        { title: `Saklama`, body: `Silme kalıcıdır ve geri alınamaz. Bu verileri içerebilecek yedekler en geç 90 gün içinde temizlenir. Yasal olarak saklamak zorunda olduğumuz kayıtlar (örn. satın alma makbuzları) yalnızca yasanın gerektirdiği süre boyunca saklanır.` },
      ],
    },
    privacy: {
      title: 'Gizlilik Politikası',
      sections: [
        {
          title: '1. Topladığımız bilgiler',
          body: `LETRIXA, gizliliğine saygı duyan bir kelime oyunudur. Yalnızca oyunun düzgün çalışması için gereken asgari bilgiyi toplarız.

Cihazında yerel olarak saklanan bilgiler:
- Oyuncu adı ve seçilen avatar
- Oyun istatistikleri (bulunan kelimeler, puanlar, seriler)
- Açılan başarımlar
- Dil, ses ve yapılandırma tercihleri
- Eğitim ilerlemesi
- Günlük meydan okuma sonuçları

Sunucuda (Supabase) işlenen bilgiler:
- Oyuncu kimliği ve genel ad (çok oyunculu ve sıralama için gerekli)
- Aktif odalara ve liglere üyelik
- Günlük ve sezonluk puanlar
- Premium hesap bağlarsan: Google Sign-In ile ilişkili e-posta ve premium satın alma durumu

Şunları toplamıyoruz:
- Telefon numarası
- GPS konumu
- Kişi verileri
- Diğer kişisel tanımlanabilir bilgiler`,
        },
        {
          title: '2. Bilgilerini nasıl kullanıyoruz',
          body: `Toplanan bilgileri yalnızca şunlar için kullanırız:
- Oyun işlevselliği sağlamak (ilerleme, istatistik kaydetmek)
- Gerçek zamanlı çok oyunculu maçları mümkün kılmak
- Sıralama, sezon ve özel ligleri hesaplamak
- Premium aboneliği Google Play Billing ile doğrulamak
- Premium olmayan kullanıcılara kişiselleştirilmemiş reklam (Google AdMob) göstermek

Bilgilerini şunlar için KULLANMAYIZ:
- Açık rızan olmadan kişiselleştirilmiş reklam
- Üçüncü taraflara satış
- Oyun dışında davranışsal profilleme
- E-posta pazarlaması`,
        },
        {
          title: '3. Veri depolama',
          body: `Yerel depolama: ad, avatar, istatistikler, başarımlar ve tercihler cihazında saklanır. Uygulamayı kaldırırsan bu veriler silinir.

Sunucu depolaması (Supabase, AB/ABD):
- Aktif odalar ve turlar: 24 saat hareketsizlikten sonra silinir
- Ücretsiz oyuncular: 100 gün üst üste oynamazsa silinir
- Premium oyuncular: abonelik aktif oldukça saklanır
- Günlük/sezonluk puanlar: toplulaştırılır; genel adın sıralamada görünür`,
        },
        {
          title: '4. Bilgi paylaşımı',
          body: `Kişisel bilgilerini üçüncü taraflara SATMAYIZ veya kiralamayız.

Seçtiğin genel ad, diğer oyunculara şuralarda görünür:
- Katıldığın çok oyunculu odalar
- Küresel ve sezonluk sıralama
- Kayıtlı olduğun özel ligler

Sonuçları sosyal medyada paylaşmak ("Paylaş" düğmesi) gönüllüdür ve senin kontrolündedir.`,
        },
        {
          title: '5. Üçüncü taraf hizmetleri',
          body: `LETRIXA aşağıdaki hizmetleri kullanır:

Supabase (arka uç, premium kimlik doğrulama, çok oyunculu, sıralama):
- https://supabase.com/privacy

Google Sign-In (yalnızca premium hesabı bağlamak için):
- https://policies.google.com/privacy

Google Play Billing (premium satın almalar):
- https://policies.google.com/privacy

Google AdMob (premium olmayan kullanıcılara kişiselleştirilmemiş reklamlar):
- https://policies.google.com/privacy

Google Firebase (kullanım analizi ve çökme raporları/Crashlytics, yalnızca analizi kabul edersen; bir kurulum tanımlayıcısını ve IP adresini işleyebilir):
- https://firebase.google.com/support/privacy

Reklam tanımlayıcısını (AD_ID) Android cihazının Ayarlar bölümünden sıfırlayabilir veya sınırlayabilirsin.

Yerel bildirimler: cihazında oluşturulur, harici sunuculara veri göndermeyiz.`,
        },
        {
          title: '6. Kullanıcı hakları (GDPR)',
          body: `Avrupa Birliği'nde bulunuyorsan aşağıdaki haklara sahipsin:
- Erişim: verilerini Profil bölümünde görüntüleme
- Düzeltme: Profil'de adını/avatarını değiştirme
- Silme: hesabını ve TÜM verilerini (profil, istatistikler, oyunlar, ELO, arkadaşlar, ligler, premium) Ayarlar → Hesabı sil bölümünden veya uygulamayı zaten kaldırdıysan https://www.letrixa.app/delete-account adresinden sil
- Taşınabilirlik: istatistikleri Profil'den dışa aktarma
- İtiraz: Ayarlar'da bildirimleri kapatma; GDPR penceresinde kişiselleştirilmiş reklamı reddetme

AB dışında da eşdeğer haklara sahipsin: Kaliforniya (CCPA/CPRA), Türkiye (KVKK) ve Endonezya (27/2022 sayılı Kişisel Verilerin Korunması Kanunu).

Bu hakları kullanmak için: letrixagame@gmail.com`,
        },
        {
          title: '7. Güvenlik',
          body: `Bilgilerini korumak için makul önlemler alırız:
- Tüm hizmetlerle HTTPS bağlantısı
- Cihazının güvenlik sistemiyle korunan yerel veriler
- Düzenli olarak yenilenen oturum belirteçleri
- Supabase'de Row Level Security (RLS) içeren tablolar`,
        },
        {
          title: '8. Reşit olmayan kullanıcılar',
          body: `LETRIXA her yaş için uygundur. 13 yaşından (bazı AB ülkelerinde 16) küçük çocuklardan bilerek kişisel bilgi toplamayız.

Ebeveyn/veli isen ve çocuğunun bize kişisel bilgi verdiğini düşünüyorsan, silmek için letrixagame@gmail.com adresinden bize ulaş.`,
        },
        {
          title: '9. Bu politikadaki değişiklikler',
          body: `Bu Gizlilik Politikasını zaman zaman güncelleyebiliriz. Önemli değişiklikleri uygulama içi bildirimle ve haklarını etkiliyorsa yeni bir onay talebiyle sana bildiririz.`,
        },
        {
          title: '10. İletişim',
          body: `Bu Gizlilik Politikası veya verilerini nasıl işlediğimiz hakkında sorun varsa:

E-posta: letrixagame@gmail.com
Web: https://www.letrixa.app/

Geliştirici: Manuel López
Konum: Ponferrada, İspanya`,
        },
      ],
    },
    terms: {
      title: 'Şartlar ve Koşullar',
      sections: [
        {
          title: '1. Şartların kabulü',
          body: `LETRIXA'yı indirerek, kurarak veya kullanarak bu Şartlar ve Koşulları kabul edersin. Kabul etmiyorsan uygulamayı kullanma.

Bu şartlar, seninle ("Kullanıcı") LETRIXA ("Uygulama") arasında yasal bir anlaşma oluşturur.`,
        },
        {
          title: '2. Hizmet açıklaması',
          body: `LETRIXA, aşağıdakileri sunan ücretsiz (isteğe bağlı premium satın almalı) bir kelime oyunudur:
- Tek kişilik Alıştırma modu
- Gerçek zamanlı Çok oyunculu mod
- Düello modu (asenkron 1v1)
- Bota karşı mod (tek oyuncu, 17 rakip)
- Günlük meydan okuma
- Küresel sıralama ve sezonlar
- Özel ligler (premium)
- Başarım ve istatistik sistemi
- 12 dil desteği

Uygulama "olduğu gibi" sunulur ve hizmetin herhangi bir yönünü istediğimiz zaman değiştirme, askıya alma veya sonlandırma hakkımızı saklı tutarız.`,
        },
        {
          title: '3. İzin verilen kullanım',
          body: `İzin verilenler:
- Tek başına veya arkadaşlarla oynamak
- Sonuçlarını sosyal medyada paylaşmak
- Uygulamayı birden çok cihazda kullanmak
- Günlük meydan okumaya ve küresel sıralamaya katılmak

İzin VERİLMEYENLER:
- Bot veya otomatik araçlar kullanmak
- Hack'lemeye veya açıkları kötüye kullanmaya çalışmak
- Saldırgan içerik paylaşmak
- Başka oyuncuların kimliğine bürünmek
- Hesabını veya verilerini satmak ya da devretmek`,
        },
        {
          title: '4. Premium satın almalar',
          body: `LETRIXA, Google Play Billing üzerinden premium satın alma sunar:
- Reklamsız
- Özel lig oluşturmaya erişim
- Uygulamada duyurulan diğer premium özellikler

Satın almalar Google Play tarafından işlenir ve Google Play şartlarına tabidir. İadeler Google Play politikasına uyar.`,
        },
        {
          title: '5. Fikri mülkiyet',
          body: `LETRIXA'nın tüm hakları — tasarım, kod, logolar, grafikler, ad ve mekanikler — geliştiriciye (Manuel López) aittir ve fikri mülkiyet yasalarıyla korunur.

Kelime sözlükleri: kamuya açık ve açık kaynak kaynaklardan gelir.`,
        },
        {
          title: '6. Kullanıcı içeriği',
          body: `Paylaşılan sonuçlar: Günlük meydan okuma sonucunu paylaşarak içeriğin üzerindeki tüm hakları korursun ve bize anonim istatistik gösterme izni verirsin. Paylaştığın içerikten sen sorumlusun.

Sosyal ağların paylaştığın içeriği nasıl kullandığından sorumlu değiliz.`,
        },
        {
          title: '7. Çok oyunculu mod ve ligler',
          body: `Diğer oyunculara saygılı ol. Saldırgan adlar kullanma. Odalar 24 saat hareketsizlikten sonra sona erer. %100 sunucu erişilebilirliği garanti etmeyiz.

Yasak davranış: saldırgan dil, maçları aksatma girişimleri, açık veya hack kullanımı. İhlal, çok oyunculu erişiminin kaldırılmasıyla sonuçlanabilir.`,
        },
        {
          title: '8. Sorumluluğun sınırlandırılması',
          body: `LETRIXA hiçbir tür garanti olmaksızın "OLDUĞU GİBİ" sunulur.

Uygulamanın kaldırılması nedeniyle veri kaybından, çok oyunculu hizmet kesintilerinden, cihaz uyumsuzluklarından, teknik hatalar nedeniyle seri veya istatistik kaybından ya da dolaylı veya sonuçsal zararlardan SORUMLU DEĞİLİZ.`,
        },
        {
          title: '9. Gizlilik',
          body: `Gizliliğin önemlidir. Hangi verileri topladığımızı, nasıl kullandığımızı ve GDPR kapsamındaki haklarını anlamak için Gizlilik Politikamızı oku. Gizlilik Politikası bu Şartların ayrılmaz bir parçasıdır: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Değişiklikler',
          body: `Bu Şartları istediğimiz zaman değiştirme hakkımızı saklı tutarız. Önemli değişiklikleri uygulama içi bildirimle ve "Son güncelleme" tarihini güncelleyerek sana bildiririz. Değişikliklerden sonra kullanmaya devam etmen yeni şartları kabul ettiğin anlamına gelir.`,
        },
        {
          title: '11. Fesih',
          body: `LETRIXA'yı kullanmayı istediğin zaman uygulamayı kaldırarak bırakabilirsin. Bu şartları ihlal edersen erişimini askıya alabilir veya hizmeti önceden bildirimle sonlandırabiliriz.

Uygulamayı kaldırmak tüm yerel verilerini siler. Sunucudaki ilişkili verileri de silmek için letrixagame@gmail.com adresine yaz.`,
        },
        {
          title: '12. Anlaşmazlıkların çözümü',
          body: `Bu şartlar İspanya yasalarına tabidir. Her türlü anlaşmazlık Ponferrada, İspanya mahkemelerinde çözülür. Mahkemeye gitmeden önce anlaşmazlıkları iyi niyetli arabuluculukla çözmeye çalışırız.`,
        },
        {
          title: '13. Bölünebilirlik',
          body: `Bu Şartların herhangi bir bölümü geçersiz veya uygulanamaz sayılırsa, geri kalanı tam olarak yürürlükte kalır.`,
        },
        {
          title: '14. İletişim',
          body: `Bu Şartlar ve Koşullar hakkında sorular için:

E-posta: letrixagame@gmail.com
Web: https://www.letrixa.app/

Geliştirici: Manuel López
Konum: Ponferrada, İspanya`,
        },
      ],
    },
  },
}
