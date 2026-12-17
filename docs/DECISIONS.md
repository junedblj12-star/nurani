# Catatan Keputusan Teknis (Nurani)

Dokumen ini mencatat asumsi dan keputusan teknis yang diambil saat mengimplementasikan PRD Nurani.

## Milestone M0 — Fondasi (2026-12-14)

1. **Lokasi proyek di workspace**: Proyek dibuat di subdirektori `nurani/` agar terpisah dari proyek lain di workspace root dan memiliki repositori Git mandiri.
2. **Android Application ID & Namespace**: Menggunakan `id.nurani.nurani` (dari `flutter create --org id.nurani --project-name nurani`) sebagai nama sementara. Dapat diubah sebelum rilis Play Store setelah nama aplikasi final dan brand diputuskan pemilik proyek.
3. **Android `minSdk` dan `targetSdk`**: `minSdk` dikunci ke `23` (Android 6.0) sesuai PRD; `targetSdk` mengikuti bawaan Flutter SDK terbaru (`flutter.targetSdkVersion`).
4. **Versi Flutter & Material UI**: Menggunakan Flutter stable `3.50.1` (Dart `3.14.0`). Mulai Flutter 3.47+, `package:flutter/material.dart` digantikan oleh `package:material_ui/material_ui.dart`; seluruh kode aplikasi dan test menggunakan `package:material_ui/material_ui.dart`. Berkas hasil generator `lib/l10n/app_localizations*.dart` dan `**/*.g.dart` dikecualikan di `analysis_options.yaml` karena template `flutter gen-l10n` bawaan SDK masih mereferensikan delegate lokal lama.
5. **State management (Riverpod 3 + generator)**: Menggunakan `flutter_riverpod ^3.5.0`, `riverpod_annotation ^4.0.8`, dan `riverpod_generator ^4.0.10` sesuai PRD.
6. **Navigasi 5 tab & layar Pengaturan/Kiblat**:
   - Bottom navigation memakai `NavigationBar` Material 3 dengan `StatefulShellRoute.indexedStack` dari `go_router` untuk 5 tab: Beranda (`/home`), Quran (`/quran`), Sholat (`/prayer`), Tahlil (`/tahlil`), Doa (`/doa`).
   - Layar Pengaturan (`/settings`) diakses dari ikon di AppBar Beranda sesuai PRD ("Pengaturan lewat ikon di app bar Beranda").
   - Layar Kiblat (`/qibla`) disiapkan rutenya dari M0 agar siap dihubungkan dari tab Sholat dan pintasan Beranda pada M4/M6.
7. **Tema Terang & Gelap**:
   - Seed color `#1B5E20` via `ColorScheme.fromSeed`.
   - Aksen emas lembut disediakan lewat `ThemeExtension` (`NuraniColors`) dengan varian terang (`#A67C2E` untuk kontras teks/ikon >= 4.5:1 dan `#F5ECD7` container) serta varian gelap (`#E0BD6E` dan `#3A311A`).
   - Mode gelap menggunakan latar abu gelap (`#121614` / permukaan `#181D1A`), bukan hitam murni (`#000000`), sesuai PRD.
   - Font UI dan font Arab bawaan akan dibundel setelah lisensi font dipilih/diverifikasi (font Quran di M2, font UI OFL di M2/M8); di M0 memakai tipografi Material 3 standar agar tidak membundel aset tanpa lisensi terverifikasi.
8. **Lokalisasi (l10n)**:
   - Template ARB memakai `lib/l10n/app_id.arb` (Bahasa Indonesia) dengan `nullable-getter: false`.
   - Semua teks UI disimpan di ARB; tidak ada string UI yang di-hardcode di widget.
   - `MaterialApp.router` mendaftarkan `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` dari `package:material_ui/material_ui.dart` agar locale `id` dikenali oleh Material, Widgets, dan Cupertino delegates pada Flutter 3.50+.
9. **Data keagamaan & aset**:
   - Sesuai aturan PRD #3, tidak ada teks Al-Quran, terjemahan, tahlil, atau doa yang diketik dari ingatan AI. Folder `assets/data/`, `assets/fonts/`, dan `android/app/src/main/res/raw/` disiapkan kosong/tercatat di `assets/data/SOURCES.md` untuk diisi pada milestone masing-masing (M1, M2, M5, M7).
10. **CI lokal & keterbatasan emulator di mesin build**:
    - Skrip CI lokal disediakan di `tool/ci_local.sh` menjalankan `flutter gen-l10n`, `flutter analyze`, dan `flutter test`.
    - Lingkungan build saat ini adalah Linux aarch64 (headless, tanpa emulator Android terpasang), sehingga verifikasi navigasi, perpindahan 5 tab, dan tema terang/gelap diuji otomatis melalui widget test dan `flutter test`.

## Milestone M1 — Pipeline data Quran (2026-12-14)

1. **Format sumber Tanzil**: Menggunakan `quran-uthmani.xml` (Tanzil Uthmani v1.1) dibandingkan file teks pipaan karena atribut `bismillah` pada `<aya index="1">` sudah terpisah rapi dari teks ayat 1 tanpa mengubah satu karakter pun dari teks Arab. Al-Fatihah (surah 1) dan At-Taubah (surah 9) memiliki `bismillah = NULL`, sedangkan 112 surah lainnya memiliki teks basmalah utuh dari sumber.
2. **Arti nama surah Bahasa Indonesia (`surahs.meaning_id`)**: Metadata resmi Tanzil (`quran-data.xml`) hanya menyertakan arti Bahasa Inggris (`ename`). Sesuai aturan PRD #3 (dilarang mengetik/menerjemahkan konten keagamaan dari ingatan AI), kolom `meaning_id` disiapkan bernilai `NULL` hingga pemilik proyek menyediakan daftar arti nama surah Bahasa Indonesia terverifikasi.
3. **Transliterasi Latin (`ayahs.text_transliteration`)**: Dibiarkan `NULL` di M1 sesuai tabel Sumber Data PRD ("Belum dipilih — boleh ditunda, fitur bisa dimatikan").
4. **Indeks pencarian FTS5**: Dibuat virtual table `ayahs_fts` dengan `tokenize='unicode61 remove_diacritics 2'` yang berisi `surah_name_latin`, `text_arabic_normalized`, dan `text_translation_id`. Normalisasi harakat/alif hanya diterapkan pada `ayahs_fts.text_arabic_normalized`; teks tampilan di `ayahs.text_arabic` disimpan 100% utuh byte-for-byte dari sumber Tanzil.
5. **Penyalinan DB saat install pertama & cold start**: Selain `assets/data/quran.db` (6,36 MB), pipeline menulis file marker 64-byte `assets/data/quran.db.sha256` agar aplikasi tidak perlu memuat 6,36 MB ke RAM setiap cold start hanya untuk memeriksa versi DB. Penyalinan dilakukan secara atomik (`quran.db.tmp` -> `quran.db`) saat install pertama atau ketika checksum berubah karena pembaruan aplikasi.
6. **Database terpisah**: `QuranDatabase` dibuka read-only (`PRAGMA query_only = ON;`), sementara data pengguna (bookmark, terakhir dibaca, favorit doa) disimpan di `UserDatabase` (`user.db`) terpisah dengan `MigrationStrategy`.
7. **Package `sqlite3` + `sqlite3_flutter_libs`**: Di `drift ^2.36.0` + `sqlite3 ^3.9.3`, `sqlite3_flutter_libs` berstatus `0.6.0+eol` karena native library kini ditangani oleh `sqlite3` native assets; keduanya tetap dipasang sesuai tabel package PRD.

## Milestone M2 — Baca Quran (2026-12-14)

1. **Font Al-Quran (`AmiriQuran-Regular.ttf`)**: Dipilih **Amiri Quran** (134 KB, SIL Open Font License 1.1, oleh Khaled Hosny / Alif Type) yang dirancang khusus untuk teks Uthmani Tanzil. Diverifikasi secara otomatis terhadap seluruh 63 kode Unicode unik di 6.236 ayat, 114 nama surah, dan basmalah di `quran.db` dengan hasil **0 glyph hilang**. Lisensi disimpan di `assets/fonts/OFL-AmiriQuran.txt` dan checksum dicatat di `assets/data/SOURCES.md`.
2. **Tinggi baris & tata letak Arab**: Menggunakan `TextDirection.rtl`, `textAlign: TextAlign.right`, dan `height: 2.0` (>= 1,8x ukuran huruf sesuai PRD) dengan 5 tingkat ukuran huruf Arab (`22, 26, 30, 36, 42` pt) dan 5 tingkat terjemahan (`13, 14.5, 16, 18, 21` pt).
3. **Scroll lazy & lompat ayat tanpa package tambahan**: Menggunakan `ListView.builder` bawaan Flutter (lazy rendering untuk 60 fps pada Al-Baqarah 286 ayat) dengan logika lompat iteratif + `Scrollable.ensureVisible` untuk Q-04 (sorotan 2 detik) serta pendeteksi ayat teratas terpasang dengan debounce 1 detik + flush saat keluar layar untuk Q-07.
4. **Menu "Laporkan kesalahan teks"**: Di M2 menyalin rujukan terstruktur (`QS. <surah> (<id>):<ayat>`) tanpa data pribadi pengguna ke papan klip; tautan email langsung ke kontak pengembang dapat ditambahkan setelah alamat email kontak pengembang diputuskan pemilik proyek (M8).
5. **Verifikasi 60 fps profile mode**: Lingkungan build Linux aarch64 headless tidak memiliki perangkat Android/emulator terhubung untuk menjalankan `flutter run --profile`; arsitektur layar baca memakai `ListView.builder` lazy penuh dan tanpa animasi berat agar siap 60 fps pada perangkat nyata.

## Milestone M3 — Cari dan bookmark (2026-12-14)

1. **Keamanan & kecepatan kueri FTS5 (Q-05)**: Input pengguna diparsing oleh `parseQuranSearchQuery` (pure Dart) menjadi token terbungkus kutip ganda dengan prefix wildcard (`"token"*` digabung `AND`), sehingga tanda baca atau kata kunci FTS5 (`OR`, `NOT`, `-`, `:`, `"`) tidak pernah memicu error SQLite. Kueri menjalankan `COUNT(*)` terpisah agar jumlah total selalu akurat meski hasil ditampilkan maksimal 200 baris.
2. **Sorotan teks Arab tanpa harakat**: `buildHighlightedSnippet` memetakan indeks karakter teks Arab ternormalisasi kembali ke indeks karakter teks Arab Uthmani asli (termasuk harakat yang menempel pada huruf terakhir) sehingga kata yang cocok tetap disorot tanpa mengubah teks Arab tampilan.
3. **Bookmark terbaru-dulu & Undo (Q-06)**: `UserQuranRepository.watchAllBookmarks()` mengurutkan `created_at DESC, id DESC`. Saat pengguna menggeser item untuk menghapus (`Dismissible`), SnackBar menampilkan aksi *Batal* yang menyimpan ulang bookmark beserta `createdAt` aslinya.
4. **Kartu Lanjut baca di Beranda**: `HomeScreen` mengamati `lastReadPositionProvider`; kartu *Lanjut baca* otomatis tersembunyi bila belum pernah membaca dan langsung muncul begitu posisi terakhir tersimpan.

## Keputusan Produk — Menu Khusus Ramadhan (2026-12-14)

Disepakati bersama pemilik proyek untuk menambahkan **Menu Khusus Ramadhan** tepat setelah fondasi M4 (Jadwal Sholat + Hijriah) dan M5 (Notifikasi tepat waktu):
- **Cakupan fitur**: (1) Jadwal Imsakiyah 30 hari & hitung mundur Imsak / Buka Puasa (Maghrib), (2) Pengingat Sahur & Berbuka terhubung ke sistem notifikasi M5, (3) Panduan niat & doa Ramadhan dari file data terverifikasi manusia (`source` & `reviewed_by`, tidak dikarang AI).
- **Navigasi**: Diakses melalui kartu/pintasan khusus di Beranda; bottom navigation tetap 5 tab ringkas sesuai PRD (`Beranda, Quran, Sholat, Tahlil, Doa`).

## Milestone M4 — Jadwal sholat (2026-12-14)

1. **Kunci versi `adhan: 2.0.0+1`**: Sesuai PRD, versi `adhan` dikunci eksak dan diuji unit test mandiri (`test/prayer_schedule_test.dart`) memakai parameter Kemenag RI (`CalculationMethod.other`, `fajrAngle = 20`, `ishaAngle = 18`, ihtiyath +2 menit untuk Subuh/Dzuhur/Ashar/Maghrib/Isya, Terbit -2 menit, pembulatan detik ke menit berikutnya, Imsak = Subuh - 10 menit, Dhuha = Terbit + 15 menit).
2. **Definisi "Sholat berikutnya" (B-01 & S-02)**: Sorotan dan hitung mundur memilih waktu sholat fardhu berikutnya (`Subuh, Dzuhur, Ashar, Maghrib, Isya`) dan otomatis berpindah ke `Subuh` hari berikutnya setelah `Isya` lewat.
3. **Nama kota offline untuk GPS (S-01)**: Saat pengguna memakai GPS coarse (`ACCESS_COARSE_LOCATION`, `LocationAccuracy.low`, tanpa pelacakan background), nama kota dicocokkan secara 100% offline dengan kota terdekat di `assets/data/cities.json` menggunakan jarak Haversine — sehingga tidak pernah membutuhkan internet maupun mengirim koordinat keluar perangkat.
4. **Fixture `test/fixtures/kemenag_jadwal.json`**: Sesuai bagian PRD *"Yang dikerjakan manusia, bukan agen"*, template 10 kota uji × 4 tanggal disiapkan dengan status `"DATA BELUM DIISI"` untuk diisi angka resmi dari Bimas Islam Kemenag RI oleh pemilik proyek; test M4 langsung memvalidasi seluruh 40 kombinasi secara kronologis/rumus Kemenag dan otomatis memverifikasi selisih `<= 2 menit` pada setiap entri yang ditandai `"verified": true`.

## Milestone M5 — Pengingat dan adzan (2026-12-14)

1. **4 Channel Android terpisah**: `nurani_prayer_silent_v1`, `nurani_prayer_default_v1`, `nurani_prayer_adzan_v1`, dan `nurani_prayer_adzan_subuh_v1` dibuat terpisah sejak inisialisasi karena suara notification channel Android tidak dapat diubah setelah dibuat.
2. **Rekaman suara adzan (`adzan.ogg`, `adzan_subuh.ogg`)**: Sesuai bagian PRD *"Yang dikerjakan manusia, bukan agen"*, rekaman suara adzan belum dibundel sampai pemilik proyek memilih rekaman berlisensi jelas dan menempatkannya di `android/app/src/main/res/raw/`. Konstanta `PrayerNotificationChannels.hasBundledAdzanRawAudio = false` mencegah crash pada perangkat Android dengan fallback bunyi bawaan dan menampilkan catatan transparan di UI.
3. **Kepatuhan izin Play Store**: `AndroidManifest.xml` memakai `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `WAKE_LOCK`, serta `ScheduledNotificationBootReceiver` & `ActionBroadcastReceiver`. `USE_EXACT_ALARM` dan `ACCESS_BACKGROUND_LOCATION` tidak pernah digunakan dan diverifikasi oleh unit test.
4. **Uji perangkat nyata**: Uji manual di HP Android fisik (notifikasi tepat waktu setelah layar mati 30 menit dan setelah restart HP) perlu dijalankan oleh pemilik proyek pada perangkat nyata karena mesin build ini Linux aarch64 headless. Integration test 10 detik telah disiapkan di `integration_test/notification_test.dart`.

## Milestone M5b — Menu Khusus Ramadhan (2026-12-14)

1. **Penentuan Ramadhan target**: `RamadhanCalculator.resolveTargetRamadhan` otomatis mendeteksi apakah tanggal Hijriah aktif (termasuk koreksi `-2..+2` hari) sedang berada di bulan Ramadhan (menampilkan "Hari ke-X Ramadhan") atau di luar Ramadhan (menampilkan hitung mundur hari menuju 1 Ramadhan terdekat berikutnya + tabel Imsakiyah 1–30 Ramadhan untuk tahun Hijriah target).
2. **Isolasi ID notifikasi**: Pengingat Sahur dan Berbuka memakai rentang ID `200..269` (7 hari × 2 pengingat) sehingga tidak pernah menimpa jadwal sholat 5 waktu (`100..169`) maupun tes notifikasi (`999`), dan otomatis dijadwalkan ulang oleh `PrayerNotificationCoordinator` saat lokasi/pengaturan/zona waktu berubah.
3. **Validasi ketat `assets/data/ramadhan_doa.json`**: Sesuai aturan PRD #3 dan halaman 13 #4, tidak ada teks doa/niat yang dikarang AI. File `assets/data/ramadhan_doa.json` disiapkan berstatus `DATA BELUM DIISI` dengan validator otomatis di `tool/validate_content_data.py` (dijalankan di `ci_local.sh`) dan parser Dart yang menolak setiap entri tanpa `source` dan `reviewed_by`.

## Milestone M6 — Kiblat (2026-12-14)

1. **Perhitungan arah Kiblat offline**: Menggunakan `Qibla(Coordinates(lat, lng)).direction` dari package `adhan: 2.0.0+1` yang diverifikasi terhadap Jakarta (`~295.1°`, Barat Laut) dan Jayapura (`~291.6°`, Barat Laut).
2. **Penanganan HP tanpa sensor magnetometer**: `FlutterCompassSource` menangkap `null` stream, `heading == null`, error platform (`MissingPluginException`/`PlatformException`), serta timeout deteksi sensor (3 detik) dan otomatis beralih ke `CompassSensorStatus.noSensor`. Pada kondisi ini kompas ditampilkan statis (Utara di atas) beserta sudut derajat Kiblat dari Utara sejati dan penjelasan ramah tanpa crash.
3. **Klasifikasi akurasi & kalibrasi**: Deviasi `<= 15°` (tinggi), `<= 35°` (sedang), `> 35°` (rendah), `null` (belum terbaca), selalu disertai petunjuk kalibrasi gerakan angka 8.

## Milestone M7 — Tahlil, doa, pengaturan (2026-12-14)

1. **Penambahan kategori Doa Ziarah Kubur**: Atas permintaan pemilik proyek, kategori `ziarah_kubur` (**Ziarah Kubur**) ditambahkan ke `assets/data/doa.json` (total 12 kategori bersama 11 kategori PRD). Seluruh teks doa ziarah kubur tetap mengikuti aturan PRD #3 (status `DATA BELUM DIISI` hingga teks terverifikasi berkolom `source` & `reviewed_by` dimasukkan manusia).
2. **Integrasi ayat Al-Quran via `quran_refs`**: Baik `assets/data/tahlil.json` maupun `assets/data/doa.json` mendukung kolom `quran_refs` (`[{"surah": 112, "start_ayah": 1, "end_ayah": 4}]`) sehingga ayat-ayat Al-Quran dalam tahlil (seperti Al-Fatihah, Al-Ikhlas, Al-Falaq, An-Nas, Ayat Kursi) maupun kategori *Doa dari Al-Quran* diambil 100% utuh dari `quran.db` tanpa pernah diketik ulang di JSON.
3. **Validasi ketat `source` & `reviewed_by`**: Diterapkan di dua lapis — skrip CI `tool/validate_content_data.py` (dijalankan di `tool/ci_local.sh`) dan parser Dart `TahlilRepository` / `DoaRepository` — sehingga build/test otomatis gagal jika ada satu entri pun tanpa `source` atau `reviewed_by`.
4. **Mode Baca Bersama (`wakelock_plus`)**: Saat aktif di layar Tahlil, huruf Arab otomatis diperbesar ke tingkat maksimum (`42pt`) dan `WakelockService` menyalakan wakelock agar layar tidak mati saat membaca bersama; wakelock otomatis dimatikan saat mode dimatikan atau layar ditutup.
5. **Pratinjau langsung di Pengaturan (P-01) tanpa teks keagamaan hardcoded**: Kartu pratinjau ukuran huruf di `SettingsScreen` mengambil Al-Fatihah ayat 1 langsung dari `quran.db` (`surahDetailProvider(1)`), sehingga perubahan slider Arab/terjemahan terlihat langsung tanpa restart dan tetap mematuhi larangan hardcode teks Arab.
6. **Pembersihan data lokal (P-03) & Tentang (P-04)**: Menambahkan `package_info_plus` untuk versi aplikasi serta `AudioStorageCleaner` untuk menghapus folder unduhan audio lokal (`nurani_audio`) dengan dialog konfirmasi, berdampingan dengan aksi hapus semua bookmark dan hapus semua favorit doa di `user.db`.

## Milestone M8 — Siap rilis (2026-12-14)

1. **Onboarding pertama kali buka (3 layar singkat)**: Ditambahkan `OnboardingScreen` (`/onboarding`) yang hanya muncul pada peluncuran perdana (`enableFirstRunOnboardingProvider` aktif di `main.dart`, menyimpan flag `onboarding_completed` di `SharedPreferences`). Masing-masing dari 3 layar (Selamat datang, Lokasi, Notifikasi) memiliki tombol *Lewati* dan tidak meminta izin OS secara paksa di awal.
2. **Ikon Adaptif & Splash Screen**: Dibuat skrip deterministik `tool/generate_app_icons.py` untuk ikon 512×512 Play Store dan seluruh densitas mipmap Android, dilengkapi Adaptive Icon vector (`mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_foreground.xml`, `ic_launcher_background.xml`) serta splash screen terang/gelap + Android 12+ (`values-v31` & `values-night-v31`).
3. **Aksesibilitas (TalkBack & skala teks sistem)**: Seluruh tombol memiliki tooltip/label TalkBack, kompas kiblat dan kartu pintasan/sholat berikutnya dilengkapi `Semantics`, dan grid Beranda serta Doa menggunakan `mainAxisExtent` yang menyesuaikan skala huruf sistem agar tidak overflow pada font 1,5×–2,0×.
4. **R8 Minify, Resource Shrinking, & Signing Rilis**: `android/app/build.gradle.kts` mengaktifkan `isMinifyEnabled = true`, `isShrinkResources = true`, dan `proguard-rules.pro`. Konfigurasi `signingConfigs.release` membaca `android/key.properties` (terdaftar di `.gitignore`, contoh di `android/key.properties.example`) dengan fallback debug lokal bila file keystore belum dibuat di mesin pengembang.
5. **Batas lingkungan build aarch64**: Saat `flutter build appbundle --release` diuji pada mesin build ini (Linux `arm64`), konfigurasi Gradle, SDK 37, ikon adaptif, splash screen, R8/ProGuard, dan icon tree-shaking (`MaterialIcons` 1,64 MB -> 12,5 KB; `CupertinoIcons` 257 KB -> 848 B; total aset dibundel hanya 6,6 MB) berjalan sukses, namun langkah kompilasi AOT Android berhenti karena Flutter SDK tidak menyediakan biner `linux-arm64/gen_snapshot` untuk target Android. Oleh karena itu, pembangunan final `.aab` rilis tertanda (`flutter build appbundle --release`) serta verifikasi akhir ukuran `< 30 MB` wajib dijalankan di mesin `x86_64` (Linux/Windows/macOS atau CI runner x86_64) menggunakan `android/key.properties` dan SDK resmi Google, bersama uji manual di 3 HP fisik berbeda merek (`docs/RELEASE_CHECKLIST.md`) dan pemeriksaan konten oleh ustadz/hafidz (`docs/REVIEW.md`).

## Milestone M9 — Audio murottal (2026-12-15)

1. **Isolasi rahasia Quran Foundation API (`backend/`)**: Kredensial `QF_CLIENT_ID` dan `QF_CLIENT_SECRET` hanya diletakkan di Cloudflare Worker (`backend/`) sebagai secret environment variable, tidak pernah di kode Flutter, repositori, atau APK. Aplikasi Flutter hanya menerima URL Worker publik melalui `--dart-define=NURANI_AUDIO_BACKEND_URL=...`.
2. **Package pendukung `audio_session` & `connectivity_plus`**: Ditambahkan bersama package PRD (`just_audio`, `audio_service`, `dio`) untuk menangani Android AudioFocus / deteksi cabut earphone (`becomingNoisy`) serta mematuhi syarat PRD Q-08 *"Unduh hanya lewat Wi-Fi nyala secara bawaan"*.
3. **Cache manifest lokal & penyimpanan privat**: Daftar URL per surah di-cache sebagai file JSON di `getApplicationSupportDirectory()/audio_manifests/`, sementara file MP3 unduhan disimpan di `getApplicationSupportDirectory()/audio_downloads/qari_{id}/surah_{id}/` (direktori privat aplikasi yang tidak diekspor ke folder Download dan terhubung dengan tombol *Hapus semua unduhan audio* di Pengaturan P-03).
4. **Satu konstanta qari bawaan**: `kDefaultQariId = 7` (**Mishary Rashid Alafasy**) ditetapkan di `lib/features/audio/domain/audio_models.dart` bersama 3 qari pilihan lain (Abdul Basit, Mahmoud Khalil Al-Husary, Abdurrahman As-Sudais) sehingga mudah diubah sebelum rilis.
5. **Uji perangkat nyata & decompile APK**: Pemutaran penuh Al-Fatihah dengan sorotan ayat, unduh Al-Mulk lalu putar dalam mode pesawat, jeda otomatis saat notifikasi adzan, dan pemeriksaan bahwa `QF_CLIENT_SECRET` tidak ada di kode Flutter/Android dibuktikan melalui unit & widget test otomatis (`test/audio_murottal_test.dart` dan `backend/test/worker.test.mjs`). Verifikasi akhir dengan decompile APK rilis x86_64 tetap disarankan pada checklist rilis.

## Keputusan Distribusi — Rilis APK di GitHub Releases (2026-12-15)

Atas keputusan pemilik proyek, distribusi awal dilakukan lewat **APK di GitHub Releases** (rilis Google Play Store ditunda). Ditambahkan workflow `.github/workflows/release-apk.yml` di runner `ubuntu-latest` (`x86_64`) untuk menjalankan `./tool/ci_local.sh`, membangun APK rilis `--split-per-abi` & universal bertanda tangan keystore dari GitHub Secrets, memverifikasi ukuran APK `< 30 MB` & zero secret, menghasilkan `SHA256SUMS.txt`, dan mempublikasikan GitHub Release otomatis saat tag `v*` didorong.

## Pembaruan v1.0.1 — Pengisian Data Doa, Ziarah Kubur, Ramadhan, & Tahlil dari Sumber Publik (2026-12-15)

Atas permintaan pemilik proyek, ditambahkan skrip pipeline `tool/build_content_data.py` untuk mengisi `assets/data/doa.json` (76 doa di 12 kategori termasuk **Ziarah Kubur**), `assets/data/ramadhan_doa.json` (4 doa Puasa/Ramadhan/Hari Raya), dan `assets/data/tahlil.json` (44 bagian Tahlil & Doa Arwah) secara **verbatim** dari sumber publik Indonesia tepercaya:
- **EQuran.id Doa & Dzikir API** (`https://equran.id/api/doa`, *Hisnul Muslim*)
- **NU Online — Susunan Bacaan Tahlil & Doa Arwah Lengkap** (*Majmu' Syarif*)
- **`assets/data/quran.db`** (Tanzil Uthmani v1.1 + Terjemahan Kemenag RI) melalui `quran_refs` untuk seluruh ayat Al-Quran dalam Tahlil, Doa Orang Tua, Ziarah Kubur, dan Doa dari Al-Quran.

Tidak ada teks Arab atau terjemahan yang diketik ulang dari ingatan AI; seluruh checksum SHA-256 dicatat di `assets/data/SOURCES.md` dan 100% entri lulus validasi ketat `source` + `reviewed_by` di `tool/validate_content_data.py`.

## Pembaruan v1.0.2 — Motion Pembuka Aplikasi & Perluasan Koleksi 247 Doa (2026-12-17)

1. **Motion animasi pembuka (`LaunchMotionOverlay`)**: Ditambahkan overlay pembuka ringan berbasis `CustomPainter` + satu `AnimationController` (`~1,45 dtk`) di `lib/app/widgets/launch_motion_overlay.dart` (diaktifkan lewat `enableLaunchMotionProvider` di `main.dart`). Menampilkan emblem Rub el Hizb + bulan sabit & bintang cahaya emas lembut dengan rotasi geometris halus, wordmark *Nurani*, lalu melarut bersih dan otomatis terlepas dari widget tree. Menghormati pengaturan aksesibilitas sistem (`MediaQuery.disableAnimations`).
2. **Perluasan koleksi doa (`247 doa` di `18 kategori` + `8 doa Ramadhan`)**: `tool/build_content_data.py` kini mencakup seluruh 226 doa lengkap dari EQuran.id (*Hisnul Muslim*) ditambah 24 doa Al-Quran via `quran_refs` (`quran.db`) termasuk kategori baru (*Keluarga & Anak*, *Rezeki, Hutang & Ilmu*, *Saat Sedih & Sulit*, *Ampunan & Kebaikan*, *Perlindungan & Keteguhan*, *Adab, Puasa & Hari Raya*) serta doa Witir & Takbir Hari Raya pada `ramadhan_doa.json`.
