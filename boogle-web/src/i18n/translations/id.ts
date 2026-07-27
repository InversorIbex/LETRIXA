import type { Translations } from '../types'

export const id: Translations = {
  seo: {
    title: 'LETRIXA — Game Kata Gratis, Susun Kata Online Multiplayer',
    description: 'Game kata gratis bahasa Indonesia: sambungkan huruf jadi kata, main online bareng teman, duel 1v1, tantangan harian, dan liga. Tanpa iklan dengan premium. 12 bahasa.',
    keywords: 'game kata, game kata online, permainan kata, game susun kata, game susun kata online, game tebak kata, game tebak kata online bahasa indonesia, game susun kata indonesia, game kata gratis, permainan kata online, game kata multiplayer, boggle',
  },
  daily: {
    nameLabel: 'Namamu',
    nameHint: 'Disimpan hanya di perangkat ini.',
    navCta: 'Main tantangan harian web',
    loading: 'Memuat papan…',
    timeLabel: 'Waktu',
    pointsLabel: 'Poin',
    wordsLabel: 'Kata',
    tap: 'Ketuk',
    drag: 'Geser',
    sound: 'Suara',
    muted: 'Bisu',
    themeLight: 'Mode terang',
    themeDark: 'Mode gelap',
    home: '← Beranda',
    hiddenLabel: 'Kata tersembunyi · 7 huruf',
    hiddenBonusNow: 'bonus saat ini {b}',
    hiddenNextIn: 'Huruf lain muncul dalam {s}s (bonus turun jadi {b}).',
    hiddenNoMore: 'Tidak ada huruf lagi untuk dibuka.',
    submit: 'Kirim',
    clear: 'Hapus',
    finishNow: 'Selesai sekarang',
    restart: 'Ulangi (hanya prototipe)',
    msgMin3: 'Minimal 3 huruf.',
    msgAlready: '{w} sudah kamu dapat.',
    msgNotInDict: '{w} tidak ada di kamus.',
    msgHidden: 'Kata tersembunyi! +{p} dan bonus +{b}.',
    msgSevenNotHidden: '{w}: 7 huruf, tapi bukan yang tersembunyi. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Ketuk huruf yang bersebelahan lalu tekan Kirim (atau ketuk lagi yang terakhir).',
    helpDrag: 'Geser melewati huruf yang bersebelahan lalu lepas.',
    foundTitle: 'Ditemukan · {n} dari {total}',
    foundNone: 'Belum ada.',
    endSummary: '{n} dari {total} kata · maksimal {max}',
    endHiddenYes: 'kata tersembunyi ditemukan',
    endHiddenNo: 'kamu tidak menemukan {w}',
    endMissed: 'Yang terbaik yang terlewat',
    endPitch: 'Di aplikasi ada 1 vs 1 waktu nyata, papan 4×4 sampai 6×6, rentetan harian, ELO, dan liga privat.',
    boardTitle: 'Peringkat hari ini',
    boardPlayer: 'Pemain',
    boardPoints: 'Poin',
    boardYou: 'Kamu',
    boardSample: 'Data contoh: peringkat asli butuh server.',
  },
  nav: { privacy: 'Privasi', terms: 'Ketentuan', download: 'Unduh' },
  footer: { privacy: 'Kebijakan privasi', terms: 'Ketentuan', contact: 'Kontak' },
  hero: {
    badge: 'Tersedia di Google Play',
    titleLine1: 'Game kata gratis.',
    titleLine2: 'Main bareng teman.',
    desc: 'Game susun kata bergaya Boggle: sambungkan huruf di papan jadi kata, multipemain online waktu nyata, duel 1v1, mode lawan bot, tantangan harian, dan liga privat. 12 bahasa, 100 pencapaian, peringkat global.',
    ctaSecondary: 'Selengkapnya',
    scrollCue: 'Geser',
  },
  playStore: { label: 'DAPATKAN DI', googlePlay: 'Google Play' },
  stats: { languages: 'bahasa', achievements: 'pencapaian', levels: 'level', words: 'kata' },
  modes: {
    kicker: 'Mode permainan',
    titleStart: 'Enam cara ',
    titleHighlight: 'bermain',
    lead: 'Sendiri, melawan bot, melawan waktu, atau melawan temanmu. Kamu yang memilih cara bersaing.',
    list: [
      {
        tag: 'Lawan orang asing · ELO',
        title: '1 lawan 1 langsung',
        desc: 'Kami langsung mencocokkanmu dengan lawan selevel dan main secara langsung. Setiap pertandingan menambah atau mengurangi ELO dan peringkatmu.',
        features: ['Pencocokan ELO', 'Main langsung', 'Dari Perunggu ke Legenda'],
      },
      {
        tag: 'Hingga 8 pemain',
        title: 'Multipemain',
        desc: 'Buat ruangan dengan kode QR. Bagikan ke temanmu dan bersainglah dalam 5 ronde dengan papan bersama dan peringkat langsung.',
        features: ['Ruangan privat dengan QR', '5 ronde tersinkron', 'Peringkat waktu nyata'],
      },
      {
        tag: 'Tantangan asinkron 1v1',
        title: 'Duel',
        desc: 'Tantang seorang teman: bagikan tautan, mainkan papan yang sama kapan pun kalian mau, dan skor dibandingkan.',
        features: ['Bagikan lewat tautan', 'Papan yang sama', 'Hingga 6 hari untuk membalas'],
      },
      {
        tag: '17 lawan · 4 level',
        title: 'Mode Bot',
        desc: 'Main sendiri melawan 17 lawan berkepribadian sendiri, dari Mudah hingga Ahli. Naik level (1 sampai 100) dengan mengumpulkan poin melawan tiap bot.',
        features: ['Dari Mudah hingga Ahli', 'Progres per level', 'Bintang dan pencapaian'],
      },
      {
        tag: 'Satu kata per hari',
        title: 'Tantangan harian',
        desc: 'Satu kata tersembunyi 7 huruf. 5 percobaan untuk menebaknya. Pertahankan rentetan harianmu dan bagikan hasilmu.',
        features: ['Tantangan global yang sama', 'Rentetan harian', 'Bagikan hasil'],
      },
      {
        tag: 'Berlatih sendiri',
        title: 'Mode solo',
        desc: 'Papan 4×4, 5×5, dan 6×6 dalam mode klasik, tak terbatas, atau penjelajah. Sesuai kecepatanmu, tingkatkan statistikmu.',
        features: ['3 mode · 3 ukuran', 'Tanpa tekanan waktu', 'Petunjuk dan kata bonus'],
      },
    ],
  },
  showcase: {
    badge: 'Dirancang untuk ponsel',
    titleStart: 'Desain modern, ',
    titleHighlight: 'kontrol intuitif',
    desc: 'Seret untuk menghubungkan huruf atau ketuk satu per satu. Maskot khusus, efek suara, haptik, animasi yang rapi. Pengalaman yang halus dan menghargai waktumu.',
    items: [
      'Waktu muat sangat cepat',
      'Tanpa login wajib — langsung mulai',
      'Pembayaran sekali premium opsional (bukan langganan)',
    ],
  },
  features: {
    kicker: 'Fitur',
    titleLine1: 'Semua yang kamu butuhkan',
    titleLine2: 'tanpa yang berlebihan',
    lead: 'Tanpa basa-basi. Tanpa trik. Hanya kata, kompetisi, dan keseruan.',
    list: [
      { title: 'Peringkat global', desc: 'Setiap pertandingan menggerakkan ELO-mu. Naik peringkat dari Perunggu ke Legenda tiap musim.' },
      { title: 'Teman', desc: 'Tambahkan teman, lihat ELO mereka, dan tantang kapan saja.' },
      { title: 'Liga privat', desc: 'Buat ligamu (premium) selama 7, 14, atau 30 hari. Bagikan kodenya ke grupmu.' },
      { title: '12 bahasa', desc: 'Spanyol, Inggris (US/UK), Prancis, Jerman, Italia, Portugis (BR/PT), Belanda, Indonesia, Turki, dan Polandia. Kamus asli.' },
      { title: '100 pencapaian · 15 lvl', desc: 'Sistem progres yang menghargai tiap kata yang kamu temukan.' },
      { title: 'Tanpa login paksa', desc: 'Langsung main. Buat akun hanya jika ingin sinkronisasi.' },
      { title: 'Premium bayar sekali', desc: 'Bukan langganan. Satu pembayaran menghapus iklan dan membuka liga privat.' },
    ],
  },
  premium: {
    badge: 'Bayar sekali · Bukan langganan',
    titleLine1: 'Tanpa iklan.',
    titleLine2: 'Buat ligamu sendiri.',
    desc: 'Satu pembayaran menghapus iklan selamanya dan membuka pembuatan liga privat 7, 14, atau 30 hari untuk menantang grup temanmu.',
  },
  faq: {
    kicker: 'Pertanyaan',
    title: 'Pertanyaan umum',
    lead: 'Kalau ada lagi, tulis ke kami.',
    items: [
      { q: 'Apakah gratis?', a: 'Ya. Aplikasinya gratis dengan iklan. Paket premium adalah pembayaran sekali (bukan langganan) dan menghapus iklan + membuka liga privat.' },
      { q: 'Perlu buat akun?', a: 'Tidak. Langsung main. Jika ingin menyinkronkan statistik antarperangkat atau naik di peringkat global, kamu bisa mendaftar.' },
      { q: 'Tersedia dalam bahasa apa?', a: 'Spanyol, Inggris (US dan UK), Prancis, Jerman, Italia, Portugis (Brasil dan Portugal), Belanda, Indonesia, Turki, dan Polandia. Tiap bahasa punya kamus sendiri.' },
      { q: 'Apakah berfungsi tanpa internet?', a: 'Mode latihan, tantangan harian, dan mode lawan bot berfungsi offline setelah kamus diunduh. Multipemain waktu nyata dan duel membutuhkan koneksi.' },
      { q: 'Akan ada versi iPhone?', a: 'Untuk saat ini hanya Android. iOS sedang dievaluasi untuk versi mendatang.' },
      { q: 'Bagaimana skor dihitung?', a: 'Tiap kata memberi poin sesuai panjangnya: 3 huruf = 1 poin, 4 = 3, 5 = 5, 6 = 7, 7 = 10, dan 8 atau lebih = 15 poin. Makin panjang katanya, makin banyak poinnya.' },
    ],
  },
  finalCta: {
    titleStart: 'Siap ',
    titleHighlight: 'menemukan kata?',
    desc: 'Unduh LETRIXA gratis di Android-mu. Tanpa login, tanpa menunggu, tanpa basa-basi.',
    releaseNote: 'Sudah tersedia di Google Play.',
  },
  notFound: {
    title: 'Halaman tidak ditemukan',
    desc: 'Sepertinya halaman ini tersesat di papan...',
    button: 'Kembali ke beranda →',
  },
  duel: {
    title: 'Kamu ditantang di LETRIXA',
    descAndroid: 'Membuka tantangan… Jika LETRIXA belum terpasang, kami arahkan kamu ke Google Play.',
    descDesktop: 'Buka tantangan ini dari aplikasi LETRIXA di ponsel Android-mu untuk memainkan papan yang sama.',
    download: 'Unduh LETRIXA',
    challengeLabel: 'Tantangan:',
  },
  join: {
    title: 'Kamu diundang ke permainan LETRIXA',
    descAndroid: 'Membuka permainan… Jika LETRIXA belum terpasang, kami akan membawamu ke Google Play.',
    descDesktop: 'Gabung lewat aplikasi LETRIXA di ponsel Android-mu dengan memasukkan kode ini.',
    download: 'Unduh LETRIXA',
    codeLabel: 'Kode:',
  },
  friend: {
    title: 'Permintaan pertemanan di LETRIXA',
    descAndroid: 'Membuka LETRIXA… Terima permintaannya di aplikasi untuk berteman. Kalau belum terpasang, kami arahkan ke Google Play.',
    descDesktop: 'Seseorang ingin berteman denganmu di LETRIXA. Buka tautan ini di ponsel Android dengan LETRIXA terpasang untuk menerima.',
    download: 'Unduh LETRIXA',
    codeLabel: 'Kode:',
  },
  legal: {
    back: '← Kembali ke beranda',
    lastUpdated: 'Terakhir diperbarui: 1 Januari 2026 · Versi 1.0.0',
    deleteAccount: {
      title: `Hapus akun`,
      sections: [
        { title: `Di aplikasi (disarankan)`, body: `Buka LETRIXA → Pengaturan → Hapus akun dan konfirmasi. Penghapusan bersifat langsung dan tidak dapat dibatalkan.` },
        { title: `Melalui email (jika kamu sudah menghapus aplikasi)`, body: `Kirim email ke letrixagame@gmail.com dari alamatmu, sebutkan nama pemainmu (mis. «MANU-3K7»). Kami akan memproses permintaan dalam maksimal 30 hari.` },
        { title: `Apa yang dihapus`, body: `- Profilmu (nama, avatar, pengenal perangkat, dan untuk pengguna premium, akun masukmu).
- Statistik, pencapaian, riwayat permainan, dan ELO.
- Teman, liga privat, duel, dan data matchmaking.
- Status premium dan perangkat terkait.` },
        { title: `Penyimpanan`, body: `Penghapusan bersifat permanen dan tidak dapat dibatalkan. Cadangan yang mungkin berisi data ini dihapus dalam maksimal 90 hari. Catatan yang wajib kami simpan menurut hukum (mis. bukti pembelian) hanya disimpan selama periode yang diwajibkan hukum.` },
      ],
    },
    privacy: {
      title: 'Kebijakan Privasi',
      sections: [
        {
          title: '1. Informasi yang kami kumpulkan',
          body: `LETRIXA adalah game kata yang menghormati privasimu. Kami hanya mengumpulkan informasi minimum yang diperlukan agar game berfungsi dengan baik.

Informasi yang disimpan secara lokal di perangkatmu:
- Nama pemain dan avatar yang dipilih
- Statistik permainan (kata ditemukan, skor, rentetan)
- Pencapaian yang terbuka
- Preferensi bahasa, audio, dan konfigurasi
- Progres tutorial
- Hasil tantangan harian

Informasi yang diproses di server (Supabase):
- ID pemain dan nama publik (diperlukan untuk multipemain dan peringkat)
- Keanggotaan di ruangan dan liga aktif
- Skor harian dan per musim
- Jika kamu menautkan akun premium: email yang terkait dengan Google Sign-In dan status pembelian premium

Kami TIDAK mengumpulkan:
- Nomor telepon
- Lokasi GPS
- Data kontak
- Informasi pengenal pribadi lainnya`,
        },
        {
          title: '2. Cara kami menggunakan informasimu',
          body: `Kami menggunakan informasi yang dikumpulkan hanya untuk:
- Menyediakan fungsi game (menyimpan progres, statistik)
- Memungkinkan pertandingan multipemain waktu nyata
- Menghitung peringkat, musim, dan liga khusus
- Memvalidasi langganan premium melalui Google Play Billing
- Menampilkan iklan non-personal (Google AdMob) kepada pengguna non-premium

Kami TIDAK menggunakan informasimu untuk:
- Iklan personal tanpa persetujuan eksplisitmu
- Penjualan ke pihak ketiga
- Pembuatan profil perilaku di luar game
- Pemasaran lewat email`,
        },
        {
          title: '3. Penyimpanan data',
          body: `Penyimpanan lokal: nama, avatar, statistik, pencapaian, dan preferensi disimpan di perangkatmu. Jika kamu menghapus aplikasi, data itu dihapus.

Penyimpanan server (Supabase, UE/AS):
- Ruangan dan ronde aktif: dihapus setelah 24 jam tidak aktif
- Pemain gratis: jika tidak bermain selama 100 hari berturut-turut, dihapus
- Pemain premium: disimpan selama langganan aktif
- Skor harian/musim: diagregasi; nama publikmu terlihat di peringkat`,
        },
        {
          title: '4. Berbagi informasi',
          body: `Kami TIDAK menjual atau menyewakan informasi pribadimu ke pihak ketiga.

Nama publik yang kamu pilih memang terlihat oleh pemain lain di:
- Ruangan multipemain yang kamu ikuti
- Peringkat global dan per musim
- Liga khusus tempat kamu terdaftar

Membagikan hasil ke media sosial (tombol "Bagikan") bersifat sukarela dan dikendalikan olehmu.`,
        },
        {
          title: '5. Layanan pihak ketiga',
          body: `LETRIXA menggunakan layanan berikut:

Supabase (backend, autentikasi premium, multipemain, peringkat):
- https://supabase.com/privacy

Google Sign-In (hanya untuk menautkan akun premium):
- https://policies.google.com/privacy

Google Play Billing (pembelian premium):
- https://policies.google.com/privacy

Google AdMob (iklan non-personal untuk pengguna non-premium):
- https://policies.google.com/privacy

Google Firebase (analitik penggunaan dan laporan kerusakan/Crashlytics, hanya jika kamu menerima analitik; dapat memproses pengenal instalasi dan alamat IP-mu):
- https://firebase.google.com/support/privacy

Kamu dapat mengatur ulang atau membatasi pengenal iklan (AD_ID) di Pengaturan perangkat Android-mu.

Notifikasi lokal: dibuat di perangkatmu, kami tidak mengirim data ke server eksternal.`,
        },
        {
          title: '6. Hak pengguna (GDPR)',
          body: `Jika kamu berada di Uni Eropa, kamu memiliki hak berikut:
- Akses: melihat datamu di bagian Profil
- Perbaikan: mengubah nama/avatar di Profil
- Penghapusan: hapus akunmu dan SEMUA datamu (profil, statistik, permainan, ELO, teman, liga, premium) dari Pengaturan → Hapus akun, atau di https://www.letrixa.app/delete-account jika kamu sudah menghapus aplikasi
- Portabilitas: mengekspor statistik dari Profil
- Keberatan: menonaktifkan notifikasi di Pengaturan; menolak iklan personal di dialog GDPR

Di luar UE kamu memiliki hak yang setara: California (CCPA/CPRA), Turki (KVKK), dan Indonesia (UU Pelindungan Data Pribadi No. 27/2022).

Untuk menggunakan hak ini: letrixagame@gmail.com`,
        },
        {
          title: '7. Keamanan',
          body: `Kami mengambil langkah wajar untuk melindungi informasimu:
- Koneksi HTTPS dengan semua layanan
- Data lokal dilindungi sistem keamanan perangkatmu
- Token sesi dirotasi secara berkala
- Tabel dengan Row Level Security (RLS) di Supabase`,
        },
        {
          title: '8. Pengguna di bawah umur',
          body: `LETRIXA cocok untuk semua usia. Kami tidak sengaja mengumpulkan informasi pribadi dari anak di bawah 13 tahun (16 di beberapa negara UE).

Jika kamu orang tua/wali dan yakin anakmu memberi kami informasi pribadi, hubungi kami di letrixagame@gmail.com untuk menghapusnya.`,
        },
        {
          title: '9. Perubahan kebijakan ini',
          body: `Kami dapat memperbarui Kebijakan Privasi ini sesekali. Kami akan memberi tahu perubahan penting melalui pemberitahuan di aplikasi dan, jika memengaruhi hakmu, permintaan persetujuan baru.`,
        },
        {
          title: '10. Kontak',
          body: `Jika ada pertanyaan tentang Kebijakan Privasi ini atau cara kami menangani datamu:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Pengembang: Manuel López
Lokasi: Ponferrada, Spanyol`,
        },
      ],
    },
    terms: {
      title: 'Syarat dan Ketentuan',
      sections: [
        {
          title: '1. Penerimaan ketentuan',
          body: `Dengan mengunduh, memasang, atau menggunakan LETRIXA, kamu menerima Syarat dan Ketentuan ini. Jika tidak setuju, jangan gunakan aplikasi.

Ketentuan ini merupakan perjanjian hukum antara kamu ("Pengguna") dan LETRIXA ("Aplikasi").`,
        },
        {
          title: '2. Deskripsi layanan',
          body: `LETRIXA adalah game kata gratis (dengan pembelian premium opsional) yang menawarkan:
- Mode Latihan solo
- Mode Multipemain waktu nyata
- Mode Duel (tantangan asinkron 1v1)
- Mode lawan Bot (satu pemain, 17 lawan)
- Tantangan Harian
- Peringkat global dan musim
- Liga khusus (premium)
- Sistem pencapaian dan statistik
- Dukungan untuk 12 bahasa

Aplikasi disediakan "apa adanya" dan kami berhak mengubah, menangguhkan, atau menghentikan aspek apa pun dari layanan kapan saja.`,
        },
        {
          title: '3. Penggunaan yang diizinkan',
          body: `Diizinkan:
- Bermain sendiri atau dengan teman
- Membagikan hasilmu ke media sosial
- Menggunakan aplikasi di beberapa perangkat
- Mengikuti tantangan harian dan peringkat global

TIDAK diizinkan:
- Menggunakan bot atau alat otomatis
- Mencoba meretas atau mengeksploitasi kerentanan
- Membagikan konten ofensif
- Menyamar sebagai pemain lain
- Menjual atau mengalihkan akun atau datamu`,
        },
        {
          title: '4. Pembelian premium',
          body: `LETRIXA menawarkan pembelian premium melalui Google Play Billing:
- Tanpa iklan
- Akses membuat liga khusus
- Fitur premium lain yang diumumkan di aplikasi

Pembelian diproses oleh Google Play dan diatur oleh ketentuan Google Play. Pengembalian dana mengikuti kebijakan Google Play.`,
        },
        {
          title: '5. Kekayaan intelektual',
          body: `Semua hak atas LETRIXA — desain, kode, logo, grafik, nama, dan mekanik — milik pengembang (Manuel López) dan dilindungi undang-undang kekayaan intelektual.

Kamus kata: berasal dari sumber publik dan sumber terbuka.`,
        },
        {
          title: '6. Konten pengguna',
          body: `Hasil yang dibagikan: dengan membagikan hasil Tantangan Harianmu, kamu tetap memiliki semua hak atas kontenmu dan memberi kami izin menampilkan statistik anonim. Kamu bertanggung jawab atas konten yang kamu bagikan.

Kami tidak bertanggung jawab atas cara jejaring sosial menggunakan kontenmu yang dibagikan.`,
        },
        {
          title: '7. Mode Multipemain dan liga',
          body: `Hormati pemain lain. Jangan gunakan nama ofensif. Ruangan kedaluwarsa setelah 24 jam tidak aktif. Kami tidak menjamin ketersediaan server 100%.

Perilaku terlarang: bahasa ofensif, upaya mengganggu pertandingan, penggunaan eksploit atau peretasan. Pelanggaran dapat berakibat pencabutan akses multipemainmu.`,
        },
        {
          title: '8. Pembatasan tanggung jawab',
          body: `LETRIXA disediakan "APA ADANYA" tanpa jaminan apa pun.

Kami TIDAK bertanggung jawab atas kehilangan data akibat penghapusan aplikasi, gangguan layanan multipemain, ketidakcocokan perangkat, kehilangan rentetan atau statistik karena kesalahan teknis, maupun kerugian tidak langsung atau konsekuensial.`,
        },
        {
          title: '9. Privasi',
          body: `Privasimu penting. Baca Kebijakan Privasi kami untuk memahami data apa yang kami kumpulkan, cara kami menggunakannya, dan hakmu di bawah GDPR. Kebijakan Privasi adalah bagian tak terpisahkan dari Ketentuan ini: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Perubahan',
          body: `Kami berhak mengubah Ketentuan ini kapan saja. Kami akan memberi tahu perubahan penting melalui pemberitahuan di aplikasi dan pembaruan tanggal "Terakhir diperbarui". Penggunaan berkelanjutan setelah perubahan merupakan penerimaan ketentuan baru.`,
        },
        {
          title: '11. Pengakhiran',
          body: `Kamu dapat berhenti menggunakan LETRIXA kapan saja dengan menghapus aplikasi. Kami dapat menangguhkan aksesmu jika kamu melanggar ketentuan ini, atau menghentikan layanan dengan pemberitahuan sebelumnya.

Penghapusan aplikasi akan menghapus semua data lokalmu. Untuk menghapus juga data terkait di server, tulis ke letrixagame@gmail.com.`,
        },
        {
          title: '12. Penyelesaian sengketa',
          body: `Ketentuan ini diatur oleh hukum Spanyol. Setiap sengketa diselesaikan di pengadilan Ponferrada, Spanyol. Sebelum ke pengadilan, kami akan berupaya menyelesaikan sengketa melalui mediasi dengan iktikad baik.`,
        },
        {
          title: '13. Keterpisahan',
          body: `Jika ada bagian Ketentuan ini yang dianggap tidak sah atau tidak dapat dilaksanakan, sisanya tetap berlaku sepenuhnya.`,
        },
        {
          title: '14. Kontak',
          body: `Untuk pertanyaan tentang Syarat dan Ketentuan ini:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Pengembang: Manuel López
Lokasi: Ponferrada, Spanyol`,
        },
      ],
    },
  },
}
