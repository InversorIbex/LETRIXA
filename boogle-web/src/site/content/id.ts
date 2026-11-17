import type { SiteContent } from '../types'

export const id: SiteContent = {
  promo: {
    badge: 'IKLAN DIHAPUS',
    strip: 'Bergabunglah sebelum 31 Desember dan dapatkan Premium gratis selamanya.',
    title: 'Selamat tinggal, iklan. Dan Premium gratis selamanya.',
    desc: 'LETRIXA kini tanpa iklan: tanpa banner, tanpa iklan di antara pertandingan. Dan semua yang bergabung sebelum 31 Desember — pemain lama maupun baru — mendapat Premium gratis selamanya, tanpa bayar dan tanpa daftar. Yang datang setelahnya harus membelinya.',
    points: ['Liga pribadi', 'Ruang hingga 10 pemain', 'Multiplayer tanpa batas', 'Nama tanpa sufiks', 'Bot eksklusif', 'Cadangan cloud'],
    cta: 'Unduh gratis di Google Play',
  },
  ui: {
    skipToContent: 'Langsung ke konten',
    menu: 'Menu',
    language: 'Bahasa',
    navGames: 'Menu utama',
    navHowToPlay: 'Cara bermain',
    downloadTpl: 'Unduh {app}',
    playBadgeTop: 'Tersedia di',
    discoverTpl: 'Kenali {app}',
    joinWaitlist: 'Gabung daftar tunggu',
    statusFree: 'Gratis di Google Play',
    statusBeta: 'Uji coba tertutup',
    statusNew: 'Baru',
    breadcrumbHome: 'Beranda',
    onThisPage: 'Di halaman ini',
    faqTitle: 'Pertanyaan umum',
    relatedTitle: 'Jelajahi lagi',
    footerTagline: 'Game kata gratis untuk Android: temukan kata, tantang temanmu, dan naik di peringkat.',
    footerGames: 'Game',
    footerGuides: 'Panduan',
    footerLegal: 'Legal',
    browserDemo: 'Coba papan di browser',
    privacy: 'Kebijakan privasi',
    terms: 'Ketentuan',
    deleteAccount: 'Hapus akun',
    contact: 'Kontak',
    legalDesc: {
      privacy: 'Cara LETRIXA mengumpulkan, memakai, dan melindungi datamu: apa yang tetap di ponselmu, apa yang disimpan di server kami, dan hak-hakmu sesuai UU PDP.',
      terms: 'Syarat dan ketentuan penggunaan LETRIXA: penggunaan yang diizinkan, pembelian Premium, aturan multiplayer, dan batasan tanggung jawab.',
      deleteAccount: 'Cara menghapus akun LETRIXA beserta semua datanya, dari aplikasi atau lewat email, dan data apa saja yang dihapus.',
    },
    notFoundTitle: 'Halaman tidak ditemukan',
    notFoundDesc: 'Halaman ini tersesat di suatu tempat di papan. Kembali ke beranda atau pilih bahasamu.',
    notFoundCta: 'Kembali ke beranda',
  },

  home: {
    title: 'Game teka-teki silang & kata gratis | Wexel dan LETRIXA',
    description: 'Game kata gratis untuk Android: Wexel, teka-teki silang dengan roda huruf dan tantangan harian; LETRIXA, papan huruf ala Boggle dengan duel ELO; dan LexiBlitz.',
    eyebrow: 'Permainan kata · Android',
    h1: 'Game teka-teki silang dan kata gratis',
    lead: 'Tiga game, tiga cara bermain dengan kata. Wexel adalah game teka-teki silang kami: hubungkan huruf-huruf di sebuah roda untuk mengisi teka-teki silang, tanpa iklan dan tanpa internet. LETRIXA adalah papan huruf ala Boggle dengan pertandingan 1 lawan 1 secara real-time. LexiBlitz soal kecepatan: huruf wajib, huruf terlarang, dan waktu yang terus berjalan.',
    wexel: {
      kind: 'Teka-teki silang',
      tagline: 'Geser jari di atas roda. Isi teka-teki silangnya.',
      desc: 'Hubungkan huruf-huruf di roda berisi enam atau tujuh huruf untuk membentuk kata dan menyelesaikan teka-teki silang kecil. Tanpa petunjuk tertulis dan tanpa timer: petunjuknya adalah roda itu sendiri. Gratis, tanpa iklan, dan tanpa internet.',
      points: ['Hingga 700 teka-teki silang gratis', 'Tantangan harian: satu kata 7 huruf dalam 5 percobaan', 'Mode roguelike The Forge, duel 1 lawan 1 dengan ELO, dan room bersama teman', 'Dalam bahasa Inggris, Spanyol, Portugis, Prancis, dan Italia'],
    },
    letrixa: {
      tagline: 'Temukan kata di papan. Kalahkan temanmu.',
      desc: 'Hubungkan huruf yang bersebelahan untuk membentuk kata sebelum waktu habis: sendirian, melawan 17 bot, atau melawan pemain sungguhan, dalam 12 versi bahasa.',
      points: ['Pencarian lawan 1 lawan 1 real-time dengan ELO', 'Ruang pribadi dan duel lewat tautan', 'Satu kata 7 huruf setiap hari'],
    },
    lexiblitz: {
      tagline: 'Susun kata dengan cepat. Menangkan ronde.',
      desc: 'Setiap ronde menampilkan huruf yang wajib dipakai berurutan dan huruf yang dilarang. Rangkai kata valid dengan cepat untuk memicu pengganda Vortex.',
      points: ['300 level kampanye', 'Arena real-time dan turnamen harian', '7 bahasa, masing-masing dengan kamusnya sendiri'],
    },
    compareTitle: 'Game kata mana yang cocok untukmu?',
    compareLead: 'Ketiganya gratis dimainkan. Bedanya ada di tempo dan jenis tantangannya.',
    compareRows: [
      { label: 'Cara bermain', letrixa: 'Menghubungkan huruf yang bersebelahan di papan 4×4, 5×5, atau 6×6', lexiblitz: 'Mengetik kata yang mengikuti aturan huruf di setiap ronde', wexel: 'Geser jari di atas roda huruf untuk mengisi teka-teki silang' },
      { label: 'Tempo', letrixa: '1 sampai 2 menit per papan, atau tanpa batas waktu', lexiblitz: 'Ronde beberapa detik; kata yang cepat bernilai ganda', wexel: 'Tanpa timer: setiap teka-teki sesuai ritmemu' },
      { label: 'Bersama orang lain', letrixa: '1 lawan 1 berperingkat, ruang bersama teman, dan duel lewat tautan', lexiblitz: 'Arena real-time, ruang pribadi, dan duel bergiliran', wexel: 'Duel 1 lawan 1 dengan ELO, room hingga 5 orang, dan The Forge live' },
      { label: 'Tantangan harian', letrixa: 'Tebak kata 7 huruf dalam 5 percobaan', lexiblitz: 'Teka-teki yang sama untuk semua, dengan runtunan', wexel: 'Satu kata 7 huruf dalam 5 percobaan, dengan streak' },
      { label: 'Bahasa', letrixa: '12 versi bahasa', lexiblitz: '7 bahasa', wexel: '5 bahasa (belum ada bahasa Indonesia)' },
    ],
    compareAvailability: 'Ketersediaan',
    guidesTitle: 'Pelajari LETRIXA: aturan, mode, dan tips',
    learnTitle: 'Belajar bermain: aturan, mode, dan tips',
    learnLead: 'Panduan untuk ketiga game: teka-teki silang Wexel, tabel poin LETRIXA, dan aturan huruf LexiBlitz.',
    wexelGuides: [
      { title: 'Teka-teki silang gratis di Wexel', desc: 'Cara menyelesaikan teka-teki silang tanpa petunjuk, hanya dengan roda huruf, dan apa itu level emas.' },
      { title: 'Tantangan harian Wexel', desc: 'Satu kata tujuh huruf, lima percobaan, dan teka-teki yang sama untuk semua orang setiap hari.' },
      { title: 'The Forge, mode roguelike', desc: 'Ronde dengan jumlah langkah terbatas, poin per huruf, dan peningkatan yang bisa dipilih di antara ronde.' },
    ],
    lexiGuides: [
      { title: 'Cara bermain LexiBlitz', desc: 'Huruf biru berurutan, huruf merah terlarang, Vortex, dan huruf emas.' },
      { title: 'Mode permainan LexiBlitz', desc: 'Kampanye, Arena real-time, turnamen, tantangan harian, ruang, dan kartu kekuatan.' },
      { title: 'Pertanyaan umum LexiBlitz', desc: 'Harga, bahasa, bermain bersama teman, dan tantangan harian.' },
    ],
    whyTitle: 'Dibuat untuk pencinta kata',
    why: [
      { title: 'Kamus asli di setiap bahasa', desc: 'Setiap bahasa punya daftar kata dan distribusi hurufnya sendiri, jadi kamu selalu bermain dalam bahasa yang benar-benar kamu gunakan.' },
      { title: 'Gratis, tanpa langganan', desc: 'Ketiga game gratis dimainkan. Wexel dan LETRIXA tanpa iklan, dan Premium LETRIXA adalah pembelian sekali bayar — bukan biaya bulanan.' },
      { title: 'Independen, buatan Spanyol', desc: 'Wexel, LETRIXA, dan LexiBlitz dirancang dan dikembangkan oleh pengembang independen dari Ponferrada, Spanyol, dan rutin diperbarui.' },
    ],
    faq: [
      { q: 'Apa itu Wexel?', a: 'Game teka-teki silang dengan roda huruf: kamu menggeser jari di atas enam atau tujuh huruf untuk membentuk kata-kata yang mengisi teka-teki silang kecil. Ada hingga 700 level, tantangan harian, mode The Forge, dan duel 1 lawan 1, dan bisa dimainkan offline. Wexel tersedia dalam bahasa Inggris, Spanyol, Portugis, Prancis, dan Italia, belum dalam bahasa Indonesia.' },
      { q: 'Apakah Wexel, LETRIXA, dan LexiBlitz gratis?', a: 'Ya. Wexel benar-benar gratis: tanpa iklan, tanpa pembelian, dan tanpa langganan. LETRIXA gratis di Google Play dan sudah tidak ada iklannya; selain itu, siapa pun yang bergabung sebelum 31 Desember mendapat Premium gratis selamanya. LexiBlitz juga bisa dimainkan sepenuhnya gratis.' },
      { q: 'Bisakah dimainkan di iPhone atau komputer?', a: 'Belum. Untuk saat ini ketiga game adalah aplikasi Android dan belum ada versi iOS.' },
      { q: 'Sebaiknya mulai dari game yang mana?', a: 'Kalau kamu suka teka-teki silang dan bermain santai, mulailah dengan Wexel. Kalau kamu suka mencari kata tersembunyi di papan, coba [LETRIXA](page:letrixa). Kalau lebih suka refleks cepat dan ronde singkat, pilih LexiBlitz. Dengan ketiganya kamu bisa menantang teman.' },
      { q: 'Dalam bahasa apa saja saya bisa bermain?', a: 'LETRIXA punya 12 versi bahasa: Spanyol, Inggris (AS dan Inggris Raya), Prancis, Jerman, Italia, Portugis (Brasil dan Portugal), Belanda, Indonesia, Turki, dan Polandia. LexiBlitz tersedia dalam bahasa Spanyol, Inggris, Jerman, Prancis, Italia, Portugis, dan Turki. Wexel tersedia dalam bahasa Inggris (AS dan Inggris Raya), Spanyol, Portugis (Brasil dan Portugal), Prancis, dan Italia.' },
    ],
    ctaTitle: 'Pilih game dan mulai bermain',
    ctaDesc: 'Tidak ada yang mewajibkanmu mendaftar untuk bermain. Mulailah dengan teka-teki silang Wexel, atau kenali LETRIXA dan LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: game menyusun kata dari huruf, gratis dan online',
    description: 'Susun kata dari huruf di papan 4×4 sampai 6×6, seperti cari kata melawan waktu. Main 1 lawan 1 dengan ELO, ruang bersama teman, 17 bot, dan kata hari ini.',
    eyebrow: 'Game kata gratis untuk Android',
    h1: 'LETRIXA: permainan kata ala Boggle untuk dimainkan bersama teman',
    lead: 'Hubungkan huruf yang bersebelahan untuk membentuk kata sebelum waktu habis. Berlatih sendiri atau melawan bot, naikkan ELO di pertandingan 1 lawan 1 real-time, dan jaga runtunanmu dengan kata 7 huruf yang baru setiap hari.',
    stats: [
      { value: '12', label: 'bahasa' },
      { value: '100', label: 'pencapaian' },
      { value: '17', label: 'bot' },
      { value: '11', label: 'liga ELO' },
    ],
    howTitle: 'Cara bermain LETRIXA',
    howLead: 'Aturannya cukup tiga langkah. Aturan lengkap, tabel poin, dan tips ada di [panduan game mirip Boggle](page:howToPlay) kami.',
    howSteps: [
      { title: 'Hubungkan huruf', desc: 'Ketuk atau geser jarimu di atas huruf yang saling bersentuhan: mendatar, menurun, atau diagonal. Setiap kotak hanya boleh dipakai sekali per kata.' },
      { title: 'Bentuk kata yang valid', desc: 'Kata minimal terdiri dari tiga huruf dan harus ada di kamus bahasa yang kamu mainkan. Kata yang valid akan menyala hijau.' },
      { title: 'Incar kata yang panjang', desc: 'Kata 3 huruf bernilai 1 poin; kata 8 huruf bernilai 15. Kata panjang sangat menguntungkan, jadi perhatikan awalan dan akhiran.' },
    ],
    modesTitle: 'Enam cara bermain',
    modesLead: 'Sendirian, melawan bot, melawan waktu, atau melawan orang sungguhan. Kamu yang menentukan cara bertanding.',
    modes: [
      { tag: 'Berperingkat · ELO', title: '1 lawan 1 real-time', desc: 'Kami mempertemukanmu dengan pemain selevel dan kalian bermain langsung, ronde demi ronde. Setiap pertandingan menggeser ELO-mu.', guide: 'competitive' },
      { tag: 'Hingga 4 pemain (10 dengan Premium)', title: 'Ruang bersama teman', desc: 'Buat ruang, bagikan kode atau QR, lalu mainkan 1 sampai 5 ronde di papan yang sama dengan papan skor langsung.', guide: 'friends' },
      { tag: '1 lawan 1 asinkron', title: 'Duel', desc: 'Tantang teman lewat tautan. Kalian memainkan papan yang sama kapan saja, dan skor tertinggi yang menang.', guide: 'friends' },
      { tag: '17 lawan', title: 'Mode bot', desc: 'Hadapi 17 bot dengan kepribadian masing-masing, dari mudah sampai ahli, dan raih hingga tiga bintang melawan setiap bot.', guide: 'offline' },
      { tag: 'Satu kata sehari', title: 'Tantangan harian', desc: 'Tebak kata rahasia 7 huruf dalam lima percobaan. Katanya sama untuk semua yang bermain dalam bahasamu.', guide: 'daily' },
      { tag: 'Latihan', title: 'Mode solo', desc: 'Mode Klasik, Tak Terbatas, dan Penjelajah di papan 4×4, 5×5, dan 6×6, sesuai kecepatanmu.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Semua hal di sekitar permainan',
    features: [
      { title: 'Peringkat global dan per bahasa', desc: 'Naik dari Pemula sampai Legenda melalui 11 liga. Musim berlangsung tiga bulan dan 3 besar tiap bahasa mendapat lencana.' },
      { title: 'Daftar teman', desc: 'Tambahkan teman lewat tautan, lihat ELO mereka, dan tantang mereka berduel kapan saja.' },
      { title: 'Liga pribadi', desc: 'Pemain Premium membuat liga, lalu temanmu bergabung dengan kode 6 karakter, meskipun memakai versi gratis.' },
      { title: '100 pencapaian dan 15 level', desc: 'Buka pencapaian untuk kata, runtunan, duel, dan bot, lalu naik level seiring makin banyak kata yang kamu temukan.' },
      { title: 'Tanpa wajib daftar', desc: 'Langsung main. Akun hanya diperlukan untuk membeli Premium dan menyinkronkan progresmu.' },
      { title: 'Ketuk atau geser', desc: 'Pilih cara memilih huruf yang kamu suka, lengkap dengan efek suara, getaran, dan tombol petunjuk saat buntu.' },
    ],
    premiumTitle: 'Premium: sekali bayar, tanpa langganan',
    premiumDesc: 'LETRIXA gratis dan tanpa iklan. Kalau ingin lebih, Premium adalah pembayaran sekali yang berlaku lima tahun. Harga di negaramu tampil di Google Play. Yang bergabung sebelum 31 Desember mendapatkannya gratis selamanya.',
    premiumPoints: ['Multiplayer tanpa batas (gratis: 15 pertandingan per hari)', 'Ruang hingga 10 pemain', 'Buat liga pribadi', 'Bot eksklusif', 'Progres tersimpan di cloud'],
    languagesTitle: 'Main dalam 12 versi bahasa',
    languagesDesc: 'Setiap versi punya kamus dan sebaran huruf sendiri, sehingga papan terasa alami di setiap bahasa. Peringkatnya juga dipisahkan per bahasa.',
    faq: [
      { q: 'Apakah LETRIXA gratis?', a: 'Ya. LETRIXA gratis diunduh dan dimainkan, tanpa iklan. Premium adalah pembayaran sekali yang opsional untuk membuka fitur tambahan selama lima tahun, tetapi yang bergabung sebelum 31 Desember mendapatkannya gratis selamanya.' },
      { q: 'Apakah saya perlu membuat akun?', a: 'Tidak. Kamu bisa langsung bermain. Akun hanya diperlukan untuk membeli Premium dan menyimpan progres di beberapa perangkat.' },
      { q: 'Apakah LETRIXA bisa dimainkan tanpa internet?', a: 'Latihan, mode bot, dan tantangan harian bisa dimainkan offline. Pertandingan 1 lawan 1, ruang, duel, dan peringkat butuh internet. Selengkapnya ada di panduan [game kata offline](page:offline).' },
      { q: 'Apakah ada versi iPhone?', a: 'Belum. Untuk saat ini LETRIXA hanya tersedia untuk Android, lewat Google Play.' },
      { q: 'Bagaimana poin dihitung?', a: 'Setiap kata mendapat poin sesuai panjangnya: 3 huruf = 1 poin, 4 = 3, 5 = 5, 6 = 7, 7 = 10, dan 8 huruf atau lebih = 15.' },
      { q: 'Apakah LETRIXA sama dengan Boggle?', a: 'Tidak. LETRIXA adalah game orisinal yang terinspirasi format klasik kotak huruf, dengan multiplayer online, peringkat ELO, dan kamus dalam 12 versi bahasa. LETRIXA tidak berafiliasi dengan Boggle maupun Hasbro.' },
    ],
    ctaTitle: 'Siap mencari kata?',
    ctaDesc: 'Unduh LETRIXA gratis di Android dan tantang temanmu hari ini.',
  },

  guides: {
    howToPlay: {
      title: 'Game mirip Boggle online: aturan dan tips | LETRIXA',
      description: 'Cara bermain game kata mirip Boggle secara online: aturan, poin, papan 4×4 sampai 6×6, dan tips menemukan lebih banyak kata. Gratis bersama teman di LETRIXA.',
      crumb: 'Aturan dan tips',
      card: { title: 'Cara bermain game kata mirip Boggle', desc: 'Aturan, tabel poin, ukuran papan, dan tips menemukan lebih banyak kata.' },
      eyebrow: 'Aturan · poin · tips',
      h1: 'Cara bermain game kata mirip Boggle secara online',
      lead: 'Kalau pernah memainkan permainan klasik dengan dadu huruf, kamu sudah paham idenya: temukan sebanyak mungkin kata di kotak huruf sebelum waktu habis. Beginilah cara kerjanya di LETRIXA, dengan lawan online dan kamus dalam 12 versi bahasa, termasuk bahasa Indonesia.',
      sections: [
        {
          id: 'apa-itu',
          h2: 'Apa itu game kata mirip Boggle?',
          body: [
            'Ini seperti teka-teki cari kata dengan sedikit perbedaan: kata-katanya tidak tersembunyi dalam garis lurus. Kamu sendiri yang menyusunnya dengan menghubungkan huruf yang saling bersentuhan di papan persegi. Makin banyak kata yang kamu temukan, dan makin panjang katanya, makin besar poinmu.',
            'LETRIXA membawa format ini ke ponselmu. Tidak perlu mengocok dadu, tidak ada jam pasir, dan tidak ada perdebatan soal kata sah atau tidak: game langsung mengecek setiap kata di kamus.',
          ],
        },
        {
          id: 'aturan',
          h2: 'Aturannya',
          body: ['Semua papan mengikuti aturan sederhana yang sama:'],
          list: [
            'Hubungkan huruf yang bersebelahan: mendatar, menurun, atau **diagonal**.',
            'Setiap kotak **hanya boleh dipakai sekali** dalam satu kata.',
            'Kata harus terdiri dari **minimal 3 huruf**.',
            'Hanya kata yang ada di kamus bahasa yang kamu mainkan yang dihitung.',
            'Ketuk huruf satu per satu atau geser jarimu di atasnya, mana saja yang kamu suka.',
          ],
        },
        {
          id: 'poin',
          h2: 'Poin: kenapa kata panjang penting',
          body: ['Poin naik jauh lebih cepat daripada panjang kata, jadi satu kata panjang bisa bernilai lebih besar daripada beberapa kata pendek.'],
          table: {
            head: ['Panjang kata', 'Poin'],
            rows: [['3 huruf', '1'], ['4 huruf', '3'], ['5 huruf', '5'], ['6 huruf', '7'], ['7 huruf', '10'], ['8 huruf atau lebih', '15']],
          },
        },
        {
          id: 'papan',
          h2: 'Ukuran papan dan mode latihan',
          body: [
            'Di mode solo kamu memilih papan 4×4, 5×5, atau 6×6. Di mode Klasik, waktunya bergantung pada ukuran: 1 menit untuk 4×4, 1 menit 30 detik untuk 5×5, dan 2 menit untuk 6×6. Papan yang lebih besar menyimpan lebih banyak kata, dan kata yang lebih panjang.',
          ],
          list: [
            '**Klasik**: waktu terbatas dengan kata bonus.',
            '**Tak Terbatas**: tanpa batas waktu, dan kamu bisa ganti papan kapan saja.',
            '**Penjelajah**: coba temukan semua kata yang mungkin di papan.',
          ],
        },
        {
          id: 'perbedaan',
          h2: 'Apa bedanya dengan permainan papan?',
          body: ['Intinya sama, tetapi bermain online memungkinkan hal-hal yang tidak bisa dilakukan kotak kardus:'],
          list: [
            'Pertandingan 1 lawan 1 real-time melawan pemain selevel, dengan [peringkat ELO](page:competitive).',
            'Ruang pribadi dan duel lewat tautan untuk [bermain bersama teman](page:friends), di mana pun mereka berada.',
            '[Tantangan kata harian](page:daily) dengan runtunan dan peringkat musiman.',
            '17 bot untuk berlatih, bahkan [tanpa koneksi internet](page:offline).',
            'Kamus dalam 12 versi bahasa.',
          ],
        },
        {
          id: 'tips',
          h2: 'Tips menemukan lebih banyak kata',
          list: [
            'Cari imbuhan yang sering muncul dalam bahasa Indonesia, seperti ME-, BER-, DI-, TER-, -AN, dan -KAN, lalu susun kata di sekitarnya.',
            'Jangan lupakan diagonal: itulah sambungan yang paling sering terlewat.',
            'Kalau menemukan kata pendek, coba perpanjang. Kata 4 huruf bisa menyembunyikan kata 6 huruf.',
            'Huruf vokal adalah jembatan di papan. Saat buntu, mulailah dari vokal.',
            'Gunakan tombol petunjuk saat tidak melihat apa-apa lagi: tombol itu menunjukkan satu kata yang ada di papan.',
          ],
        },
      ],
      faq: [
        { q: 'Apakah kata diagonal dihitung?', a: 'Ya. Huruf yang bersentuhan di sudut juga termasuk bersebelahan, jadi sambungan diagonal sah.' },
        { q: 'Bolehkah memakai huruf yang sama dua kali dalam satu kata?', a: 'Hanya jika huruf itu muncul di dua kotak berbeda. Satu kotak tidak boleh dipakai ulang dalam kata yang sama.' },
        { q: 'Apakah gratis?', a: 'Ya, LETRIXA gratis untuk Android. [Lihat semua yang ada di LETRIXA](page:letrixa).' },
      ],
      note: 'Boggle adalah merek dagang terdaftar milik Hasbro. LETRIXA adalah game independen dan tidak berafiliasi dengan maupun didukung oleh Hasbro.',
    },

    friends: {
      title: 'Permainan kata dengan teman secara online | LETRIXA',
      description: 'Permainan kata multiplayer untuk dimainkan bersama teman: ruang pribadi dengan kode atau QR, duel lewat tautan, daftar teman, dan liga pribadi. Gratis di Android.',
      crumb: 'Main bersama teman',
      card: { title: 'Main game kata bersama teman', desc: 'Ruang pribadi, duel lewat tautan, daftar teman, dan liga pribadi.' },
      eyebrow: 'Multiplayer · ruang · duel',
      h1: 'Permainan kata multiplayer untuk dimainkan bersama teman',
      lead: 'Baik duduk di sofa yang sama maupun tinggal di negara berbeda, LETRIXA memberimu tiga cara bermain dengan orang yang kamu kenal: ruang langsung, duel yang dimainkan masing-masing kapan saja, dan liga pribadi.',
      sections: [
        {
          id: 'ruang',
          h2: 'Ruang langsung dengan kode atau QR',
          body: [
            'Buat ruang, pilih jumlah ronde (1 sampai 5), lalu bagikan kodenya. Kalau temanmu ada di sebelahmu, mereka cukup memindai QR di layarmu.',
            'Semua orang memainkan papan yang sama pada waktu yang sama dan peringkat diperbarui secara langsung. Ruang yang dibuat pemain gratis menampung hingga 4 orang; dengan Premium, hingga 10.',
          ],
        },
        {
          id: 'duel',
          h2: 'Duel: main kapan pun sempat',
          body: [
            'Tidak bisa bermain bersamaan? Kirim duel. Kamu membagikan tautan atau kode, masing-masing memainkan papan yang sama saat sempat, dan skor tertinggi yang menang.',
            'Duel tetap terbuka hingga satu minggu, dan duel juga menambah poin musim.',
          ],
        },
        {
          id: 'daftar-teman',
          h2: 'Daftar temanmu',
          body: [
            'Undang teman lewat tautan: begitu mereka membukanya dan menerima, kalian akan muncul di daftar masing-masing. Dari sana kamu bisa melihat ELO mereka, mengecek peringkat antarteman, dan menantang mereka berduel.',
          ],
        },
        {
          id: 'liga',
          h2: 'Liga pribadi untuk kelompokmu',
          body: [
            'Untuk kelompok yang rutin bermain, liga pribadi menghadirkan papan peringkat khusus selama 7, 14, atau 30 hari. Pemain Premium membuatnya dan membagikan kode 6 karakter; siapa pun bisa bergabung, termasuk pengguna versi gratis.',
          ],
        },
        {
          id: 'mulai',
          h2: 'Cara mulai bermain bersama teman',
          ordered: true,
          list: [
            'Pasang LETRIXA di ponsel Android-mu. Gratis.',
            'Buka multiplayer lalu buat ruang, atau mulai duel.',
            'Kirim kode, QR, atau tautannya ke temanmu.',
            'Mainkan papan yang sama dan bandingkan skor kalian.',
          ],
        },
      ],
      faq: [
        { q: 'Apakah temanku perlu aplikasinya?', a: 'Ya, semua pemain bermain di aplikasi LETRIXA untuk Android. Jika temanmu membuka tautan undangan tanpa aplikasi terpasang, ia akan diarahkan ke Google Play untuk mengunduhnya.' },
        { q: 'Bisakah kami bermain dalam bahasa berbeda?', a: 'Setiap ruang dimainkan dalam bahasanya sendiri. Jika aplikasimu memakai bahasa lain, LETRIXA akan memberi tahu sebelum kamu bergabung dan pertandingan memakai bahasa ruang.' },
        { q: 'Apakah ada batas jumlah pertandingan?', a: 'Pemain gratis bisa bermain 15 pertandingan multiplayer per hari. Premium menghapus batas itu. Ingin persaingan lebih seru? Coba [pertandingan 1 lawan 1 dengan ELO](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Permainan kata kompetitif: 1 lawan 1 dengan ELO | LETRIXA',
      description: 'Pertandingan kata 1 lawan 1 berperingkat secara real-time: lawan dicari berdasarkan ELO, 11 liga dari Pemula sampai Legenda, dan peringkat per bahasa.',
      crumb: '1 lawan 1 dan ELO',
      card: { title: 'Pertandingan kata 1 lawan 1 dengan ELO', desc: 'Pencarian lawan, nilai ELO, 11 liga, dan musim.' },
      eyebrow: 'Berperingkat · real-time',
      h1: 'Permainan kata kompetitif: 1 lawan 1 online dengan ELO',
      lead: 'Mencari lebih dari sekadar main santai? Di mode berperingkat LETRIXA, kamu melawan orang sungguhan yang selevel, setiap pertandingan berarti, dan nilaimu menentukan liga tempatmu bermain.',
      sections: [
        {
          id: 'pencarian-lawan',
          h2: 'Pencarian lawan 1 lawan 1 real-time',
          body: [
            'Pilih format pertandingan, lalu LETRIXA mempertemukanmu dengan pemain berlevel mirip yang mencari hal yang sama. Kalian memainkan papan yang sama secara langsung, ronde demi ronde, dengan kedua skor di layar, dan kamu bisa mengirim reaksi ke lawan.',
          ],
        },
        {
          id: 'elo',
          h2: 'Cara kerja nilai ELO',
          body: [
            'Semua pemain mulai dari 1000 ELO. Menang melawan pemain yang lebih kuat memberi poin lebih banyak daripada menang melawan yang lebih lemah, dan kalah dari lawan dengan nilai lebih rendah membuatmu kehilangan lebih banyak. Jumlah ronde dalam pertandingan juga memengaruhi seberapa besar nilaimu berubah.',
            'Hanya pertandingan multiplayer yang mengubah ELO-mu. Jika koneksi terputus saat pertandingan berakhir, hasilnya dicatat begitu kamu tersambung kembali.',
          ],
        },
        {
          id: 'liga',
          h2: '11 liga, dari Pemula sampai Legenda',
          body: ['ELO-mu menempatkanmu di salah satu dari sebelas liga berikut, dari terendah hingga tertinggi:'],
          ordered: true,
          list: ['Pemula', 'Pemagang', 'Perunggu', 'Perak', 'Emas', 'Safir', 'Rubi', 'Berlian', 'Master', 'Maha Guru', 'Legenda'],
        },
        {
          id: 'musim',
          h2: 'Musim tiga bulan dan lencana',
          body: [
            'Peringkat berjalan dalam musim selama tiga bulan. Saat musim berakhir, tiga pemain terbaik di setiap bahasa mendapat lencana eksklusif.',
          ],
        },
        {
          id: 'peringkat',
          h2: 'Peringkat global dan per bahasa',
          body: [
            'Ada peringkat global dan peringkat untuk setiap bahasa, jadi kamu bersaing dengan orang yang memakai kamus yang sama. [Tantangan harian](page:daily) juga punya peringkat musimnya sendiri.',
          ],
        },
        {
          id: 'bot',
          h2: 'Pemanasan melawan bot',
          body: [
            'Sebelum pertandingan berperingkat, asah kemampuanmu melawan 17 bot dengan kepribadian masing-masing, dari mudah sampai ahli. Pertandingan melawan bot tidak mengubah ELO, tetapi menambah poin musim, dan bisa dimainkan [tanpa internet](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'Apakah 1 lawan 1 berperingkat gratis?', a: 'Ya. Pemain gratis bisa bermain 15 pertandingan multiplayer per hari; dengan Premium tanpa batas.' },
        { q: 'Apakah saya akan melawan pemain selevel?', a: 'Pencarian lawan memprioritaskan pemain dengan ELO mirip yang memilih format yang sama.' },
        { q: 'Bisakah saya juga bermain dengan orang yang saya kenal?', a: 'Tentu. Ruang pribadi dan duel tidak lewat pencarian lawan: lihat cara [bermain bersama teman](page:friends).' },
      ],
    },

    daily: {
      title: 'Kata hari ini 7 huruf, tantangan ala Wordle | LETRIXA',
      description: 'Tebak kata hari ini yang terdiri dari 7 huruf dalam lima percobaan, ala Wordle. Kata yang sama untuk semua pemain bahasamu, dengan runtunan dan peringkat musim.',
      crumb: 'Tantangan harian',
      card: { title: 'Tantangan kata harian', desc: 'Satu kata 7 huruf sehari, lima percobaan, dan peringkat musim.' },
      eyebrow: 'Satu kata sehari',
      h1: 'Kata hari ini: tebak kata 7 huruf ala Wordle',
      lead: 'Setiap hari LETRIXA menyembunyikan satu kata 7 huruf. Kamu punya lima percobaan untuk menemukannya, dan makin cepat, makin banyak poin yang kamu dapat. Hanya butuh beberapa menit, dan katanya sama untuk semua pemain dalam bahasamu.',
      sections: [
        {
          id: 'cara-kerja',
          h2: 'Cara kerja tantangan harian',
          body: [
            'Bentuk kata 7 huruf lalu kirim. Setelah setiap percobaan, huruf-hurufnya menunjukkan apakah sudah di posisi yang benar atau ada di dalam kata tetapi di posisi lain, jadi setiap percobaan membawamu makin dekat. Kamu punya lima percobaan.',
            'Kata berganti tengah malam dan sama untuk semua yang bermain dalam bahasamu, sehingga mudah membandingkan hasil dengan teman.',
          ],
        },
        {
          id: 'poin',
          h2: 'Cara menghitung poin',
          body: [
            'Skormu bergantung pada percobaan keberapa kamu berhasil menebak, ditambah bonus waktu hingga 35 poin yang berkurang 7 setiap menit dan habis setelah lima menit. Skor maksimal 135 poin.',
          ],
          table: {
            head: ['Berhasil pada', 'Poin dasar'],
            rows: [['Percobaan ke-1', '100'], ['Percobaan ke-2', '80'], ['Percobaan ke-3', '60'], ['Percobaan ke-4', '40'], ['Percobaan ke-5', '20']],
          },
        },
        {
          id: 'runtunan',
          h2: 'Runtunan dan pengingat',
          body: [
            'Main setiap hari untuk memperpanjang runtunanmu. Ada pencapaian untuk runtunan 3 sampai 180 hari, dan kamu bisa memasang pengingat harian agar tidak melewatkan satu kata pun.',
          ],
        },
        {
          id: 'peringkat',
          h2: 'Peringkat musim untuk tantangan',
          body: [
            'Poin tantangan harian dijumlahkan sepanjang musim. Di akhir musim, tiga pemain terbaik di setiap bahasa mendapat lencana, jadi konsistensi lebih penting daripada satu hari yang beruntung. Musimnya berjalan sama seperti di [1 lawan 1 berperingkat](page:competitive).',
          ],
        },
        {
          id: 'bagikan',
          h2: 'Bagikan hasil tanpa membocorkan jawaban',
          body: [
            'Setelah selesai, kamu bisa membagikan kotak-kotak berwarna yang menunjukkan berapa percobaan yang kamu perlukan, tanpa membocorkan katanya.',
          ],
        },
        {
          id: 'kata',
          h2: 'Kata yang dipilih dengan cermat',
          body: [
            'Kata harian diambil dari daftar yang sudah dikurasi untuk setiap bahasa, bukan dari entri kamus acak, jadi kamu tidak akan mendapat singkatan yang aneh. Urutannya tetap, sehingga tidak ada kata yang terulang selama bertahun-tahun.',
          ],
        },
      ],
      faq: [
        { q: 'Jam berapa katanya berganti?', a: 'Tengah malam, sesuai tanggal di ponselmu.' },
        { q: 'Bisakah tantangan harian dimainkan offline?', a: 'Bisa. Daftar katanya sudah ada di dalam aplikasi, jadi tantangan tetap berjalan tanpa koneksi. Lihat apa lagi yang bisa kamu [mainkan tanpa internet](page:offline).' },
        { q: 'Bisakah saya mengulang tantangan hari ini?', a: 'Tidak. Setiap tantangan harian hanya bisa dimainkan sekali, agar semua pemain bersaing secara adil.' },
      ],
      note: 'Wordle adalah merek dagang terdaftar milik The New York Times Company. LETRIXA adalah game independen dan tidak berafiliasi dengannya.',
    },

    offline: {
      title: 'Game kata offline: main tanpa internet | LETRIXA',
      description: 'Game kata yang bisa dimainkan tanpa internet: latihan di papan 4×4 sampai 6×6, 17 bot dari mudah sampai ahli, dan tantangan harian. Gratis untuk Android.',
      crumb: 'Main tanpa internet',
      card: { title: 'Main game kata offline', desc: 'Mode latihan, 17 bot, dan tantangan harian tanpa koneksi.' },
      eyebrow: 'Solo · tanpa koneksi',
      h1: 'Game kata offline untuk saat tidak ada sinyal',
      lead: 'Di pesawat, di kereta, atau sekadar menghemat kuota: kamus LETRIXA sudah ada di dalam aplikasi, jadi kamu tetap bisa mencari kata tanpa koneksi internet.',
      sections: [
        {
          id: 'bisa-offline',
          h2: 'Apa saja yang bisa dimainkan offline',
          body: ['Semua yang tidak melibatkan pemain lain bisa dimainkan tanpa internet:'],
          list: [
            '**Latihan solo**, dalam mode Klasik, Tak Terbatas, atau Penjelajah.',
            '**Mode bot**, melawan 17 lawan.',
            '**[Tantangan harian](page:daily)**, dengan kata 7 hurufnya.',
          ],
        },
        {
          id: 'latihan',
          h2: 'Berlatih sesuai kecepatanmu',
          body: [
            'Pilih papan 4×4, 5×5, atau 6×6 dan sebuah mode. Klasik menambahkan batas waktu dan kata bonus; Tak Terbatas tidak punya batas waktu dan membiarkanmu ganti papan sesukamu; Penjelajah menantangmu menemukan semua kata di papan.',
            'Ini cara terbaik mempelajari kombinasi huruf yang umum sebelum melawan orang sungguhan. Aturannya dijelaskan di [panduan game mirip Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'bot',
          h2: '17 bot dengan kepribadian masing-masing',
          body: [
            'Bot-bot ini mencakup empat tingkat kesulitan, dari mudah sampai ahli. Kalahkan mereka untuk meraih hingga tiga bintang per bot, naik level, dan membuka pencapaian. Beberapa bot khusus untuk pemain Premium.',
          ],
        },
        {
          id: 'butuh-koneksi',
          h2: 'Yang membutuhkan koneksi',
          body: [
            'Semua yang melibatkan pemain lain butuh internet: 1 lawan 1 real-time, ruang, duel, teman, dan peringkat. Begitu kembali online, kamu bisa langsung [bermain bersama teman](page:friends) atau ikut [1 lawan 1 berperingkat](page:competitive).',
          ],
        },
        {
          id: 'tips',
          h2: 'Memaksimalkan permainan offline',
          list: [
            'Pakai mode Penjelajah untuk melihat kata apa saja yang terlewat di setiap papan.',
            'Berlatih di papan 6×6 untuk menemukan kata panjang, yang bernilai hingga 15 poin.',
            'Tantang ulang bot yang kamu kalahkan dengan satu bintang dan kejar ketiganya.',
          ],
        },
      ],
      faq: [
        { q: 'Apakah saya perlu mengunduh tambahan?', a: 'Tidak. Kamusnya sudah termasuk di aplikasi sejak dipasang.' },
        { q: 'Apakah progres tersimpan saat main offline?', a: 'Ya. Statistik dan pencapaianmu tersimpan di ponsel. Dengan Premium, semuanya juga dicadangkan ke cloud.' },
        { q: 'Apakah main offline gratis?', a: 'Ya. Latihan, bot, dan tantangan harian gratis; hanya beberapa bot eksklusif yang membutuhkan Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Teka-teki silang, roda huruf, dan anagram: game gratis',
      description: 'Teka-teki silang dengan roda huruf, anagram, cari kata, dan kata hari ini: game kata gratis mana yang cocok di Android, tanpa iklan dan tanpa internet.',
      crumb: 'Teka-teki silang dan roda huruf',
      card: { title: 'Teka-teki silang, roda huruf, dan anagram', desc: 'Game mana yang dipilih kalau kamu suka teka-teki silang, cari kata, anagram, atau kata hari ini.' },
      eyebrow: 'Game kata gratis',
      h1: 'Teka-teki silang, roda huruf, dan game kata gratis lainnya',
      lead: 'Suka teka-teki silang, cari kata, atau menebak kata hari ini? Di sini kamu bisa lihat game kami yang paling cocok untuk masing-masing. Semuanya gratis di Android, dan Wexel serta LETRIXA bisa dimainkan tanpa internet.',
      sections: [
        {
          id: 'teka-teki-silang',
          h2: 'Teka-teki silang gratis dengan roda huruf',
          body: [
            'Di [Wexel](wexel:crosswords) setiap level adalah teka-teki silang kecil berisi lima sampai delapan kata yang saling bersilangan. Tidak ada pertanyaan: petunjuknya adalah roda berisi enam atau tujuh huruf, dan semua kata di teka-teki dibentuk dari huruf-huruf itu. Geser jari dari huruf ke huruf, dan jika katanya ada di kotak, kata itu langsung terisi.',
            'Ada **hingga 700 teka-teki silang** (450 dalam bahasa Inggris), tanpa timer dan tanpa iklan. Wexel tersedia dalam bahasa Inggris, Spanyol, Portugis, Prancis, dan Italia — belum dalam bahasa Indonesia.',
          ],
        },
        {
          id: 'roda-huruf',
          h2: 'Game roda huruf: lebih dari teka-teki silang',
          body: [
            'Rodanya bisa lebih dari itu. Wexel juga punya **roda yang tumbuh**, yang dimulai dengan empat huruf dan bertambah satu setiap kali kamu menemukan semua katanya, serta [The Forge](wexel:forge), roda roguelike tempat kamu memilih huruf sendiri dan setiap kata mendapat poin dari hurufnya.',
          ],
        },
        {
          id: 'cari-kata',
          h2: 'Suka cari kata? Temukan kata di papan huruf',
          body: [
            'Di permainan cari kata, kata-katanya tersembunyi dalam garis lurus. Di [LETRIXA](page:letrixa) papannya 4×4 sampai 6×6 dan kata dibentuk dengan menghubungkan huruf yang bersebelahan ke segala arah, termasuk diagonal dan berbelok, jadi selalu ada lebih banyak kata dari yang kamu kira. Ini [game kata mirip Boggle](page:howToPlay), melawan waktu dan melawan pemain lain, dan bisa dimainkan dalam bahasa Indonesia.',
          ],
        },
        {
          id: 'anagram',
          h2: 'Anagram: menyusun kata dari huruf',
          body: [
            'Kalau kamu suka mencari semua kata yang mungkin dari beberapa huruf, kedua game cocok untukmu. Di LETRIXA kata panjang bernilai jauh lebih tinggi daripada kata pendek, jadi carilah awalan dan akhiran. Di Wexel setiap roda menyembunyikan beberapa kata sekaligus.',
          ],
        },
        {
          id: 'kata-hari-ini',
          h2: 'Kata hari ini 7 huruf, ala Wordle',
          body: [
            'Keduanya punya tantangan harian dengan ide yang sama: satu kata tujuh huruf dan lima percobaan, dengan petunjuk warna yang menunjukkan huruf mana yang sudah di tempatnya. Di [LETRIXA](page:daily) katanya sama untuk semua pemain dalam bahasamu dan dihitung untuk peringkat musim; di [Wexel](wexel:daily) kamu mencarinya di roda berisi dua belas huruf.',
          ],
        },
        {
          id: 'pilih-yang-mana',
          h2: 'Game mana yang cocok untukku?',
          table: {
            head: ['Kalau kamu suka…', 'Coba'],
            rows: [
              ['Teka-teki silang', 'Wexel (bahasa Inggris)'],
              ['Roda huruf dan anagram', 'Wexel'],
              ['Cari kata', 'LETRIXA'],
              ['Duel 1 lawan 1 real-time', 'LETRIXA'],
              ['Kata hari ini dalam bahasa Indonesia', 'LETRIXA'],
              ['Ronde cepat yang menguji refleks', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Apakah teka-teki silangnya pakai pertanyaan?', a: 'Tidak. Di Wexel satu-satunya petunjuk adalah roda huruf: semua kata di teka-teki dibentuk dari hurufnya. Karena itu setiap level hanya butuh beberapa menit.' },
        { q: 'Apakah Wexel ada dalam bahasa Indonesia?', a: 'Belum. Wexel tersedia dalam bahasa Inggris, Spanyol, Portugis, Prancis, dan Italia. Kalau ingin bermain dalam bahasa Indonesia, pilih [LETRIXA](page:letrixa) yang punya kamus bahasa Indonesia.' },
        { q: 'Apakah gratis dan tanpa iklan?', a: 'Ya. Wexel tanpa iklan dan tanpa pembelian, dan LETRIXA sudah tidak ada iklannya. Keduanya gratis diunduh di Google Play.' },
        { q: 'Bisakah dimainkan offline?', a: 'Bisa. Teka-teki silang dan tantangan harian Wexel, serta mode solo, bot, dan tantangan harian LETRIXA berjalan tanpa koneksi. Lihat apa lagi yang bisa kamu [mainkan offline](page:offline).' },
      ],
      note: 'Boggle adalah merek dagang terdaftar milik Hasbro dan Wordle milik The New York Times Company. Wexel dan LETRIXA adalah game independen yang tidak terkait dengan keduanya.',
    },
  },
}
