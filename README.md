# Nurani

Aplikasi Islami Android offline-first dibangun dengan Flutter 3.50+ (Dart 3, null safety): Al-Quran 30 juz, jadwal sholat standar Kemenag RI, arah kiblat, bacaan tahlil, dan kumpulan doa.

## Status Milestone

- [x] **M0 — Fondasi**: proyek Flutter, struktur folder feature-first, tema terang/gelap Material 3 (`#1B5E20` + aksen emas lembut), `go_router`, Riverpod (`flutter_riverpod` + `riverpod_generator`), lokalisasi Bahasa Indonesia (`lib/l10n/app_id.arb`), bottom navigation 5 tab, dan CI lokal.
- [x] **M1 — Pipeline data Quran**: skrip `tool/build_quran_db.py` mengunduh/membaca Tanzil Uthmani v1.1 + Terjemahan Kemenag RI (`id.indonesian`) + Metadata Tanzil v1.0, membangun `assets/data/quran.db` + indeks FTS5, mencatat SHA-256 di `assets/data/SOURCES.md`, lapisan Drift (`QuranDatabase` read-only + `UserDatabase` terpisah) dan penyalinan aset saat install pertama.
- [x] **M2 — Baca Quran**: Daftar Surah (Q-01), Daftar Juz dari DB (Q-02), Layar Baca per Ayat RTL dengan font `AmiriQuran` berlisensi SIL OFL 1.1 (Q-03), Lompat ke Ayat + sorotan 2 detik (Q-04), Terakhir Dibaca debounce 1 detik (Q-07), kontrol 5 tingkat ukuran huruf persisten (`shared_preferences`), salin/bagikan byte-for-byte (`share_plus`), dan golden test Al-Fatihah, 2:255 (terang & gelap), serta ayat sajdah 7:206.
- [x] **M3 — Cari dan bookmark**: Pencarian offline SQLite FTS5 (Q-05) untuk terjemahan Indonesia, nama surah, dan teks Arab tanpa harakat (< 300 ms, batas 200 hasil + jumlah total, sorotan kata cocok), Tab Bookmark terbaru-dulu dengan geser-hapus + opsi Batal & persistensi restart (Q-06), serta kartu *Lanjut baca* di Beranda.
- [x] **M4 — Jadwal sholat**: Lokasi GPS coarse & pemilih 62 kota/kabupaten offline `cities.json` (S-01), jadwal harian 8 waktu standar Kemenag RI (Subuh -20°, Isya -18°, ihtiyath +2/-2 mnt, Imsak -10 mnt, Dhuha +15 mnt) via `adhan` versi terkunci `2.0.0+1` (S-02), jadwal bulanan (S-03), koreksi manual `-10..+10` menit & madzhab Ashar + koreksi Hijriah `-2..+2` hari (S-06), serta Beranda lengkap (B-01).
- [x] **M5 — Pengingat dan adzan**: Penjadwalan 7 hari ke depan (`flutter_local_notifications`, `timezone`, `flutter_timezone`) dengan 4 channel terpisah (`silent`, `default`, `adzan`, `adzan_subuh`), mode per waktu & pengingat `0/5/10/15` menit, tombol Stop, tombol Tes notifikasi 10 detik, banner izin Android 12+/13+ & fallback alarm tidak-tepat, panduan optimasi baterai, boot receiver, serta jadwal ulang otomatis saat lokasi/pengaturan/zona waktu berubah (S-04).
- [x] **M5b — Menu Khusus Ramadhan**: Kartu & pintasan Ramadhan di Beranda (navigasi bawah tetap 5 tab), hitung mundur menuju Ramadhan serta Imsak/Buka Puasa (Maghrib), tabel Imsakiyah 30 hari standar Kemenag RI, pengingat Sahur & Berbuka 7 hari ke depan terhubung notifikasi M5 (ID 200..269), serta tab Niat & Doa Ramadhan bervalidasi ketat `source` & `reviewed_by` (`assets/data/ramadhan_doa.json` berstatus `DATA BELUM DIISI` hingga diisi manusia).
- [x] **M6 — Kiblat**: Kompas besar (`QiblaCompassDial`) dengan penanda Utara (`U/T/S/B`) dan arah Kiblat offline via `Qibla` di `adhan` + sensor `flutter_compass`, sudut derajat dari Utara sejati, indikator akurasi + petunjuk kalibrasi angka 8, serta fallback statis elegan tanpa crash pada HP tanpa magnetometer (S-05).
- [x] **M7 — Tahlil, doa, pengaturan**: Layar Tahlil dengan daftar isi cepat, input nama almarhum/almarhumah lokal (`{almarhum}`), Mode Baca Bersama (huruf Arab 42pt + `wakelock_plus`), serta rujukan ayat Al-Quran langsung dari `quran.db` (`quran_refs`) (T-01); Layar Doa Harian 12 kategori (termasuk **Ziarah Kubur**), pencarian offline judul & arti, tab Favorit (`user.db`), salin/bagikan beserta sumber, dan validasi ketat `source` & `reviewed_by` (D-01); serta Pengaturan lengkap P-01..P-04 (pratinjau ukuran huruf langsung, hapus bookmark/favorit doa/unduhan audio dengan konfirmasi, serta halaman Tentang lengkap dengan atribusi Tanzil, Kemenag RI, Amiri Quran, tashih LPMQ, kontak, dan kebijakan privasi).
- [x] **M8 — Siap rilis**: Onboarding 3 layar singkat saat pertama buka (masing-masing bisa dilewati), audit aksesibilitas TalkBack + dukungan skala font sistem 1,5× tanpa overflow di seluruh layar, ikon adaptif Android + Play Store 512×512 & splash screen terang/gelap/Android 12+, halaman lengkap Kebijakan Privasi in-app + `docs/privacy.html`, `docs/REVIEW.md` & `docs/RELEASE_CHECKLIST.md`, konfigurasi R8 minify + resource shrinking + `proguard-rules.pro`, serta konfigurasi penandatanganan rilis via `android/key.properties` (tidak pernah di-commit).
- [x] **M9 — Audio murottal**: Backend Cloudflare Worker mandiri di `backend/` (`GET /recitations/{qariId}/surah/{n}`) yang menyimpan kredensial OAuth2 Quran Foundation (`QF_CLIENT_ID`, `QF_CLIENT_SECRET`) hanya di server; antarmuka `AudioSource`, cache manifest JSON lokal, unduhan per surah privat non-ekspor dengan progres & batal, opsi "Unduh hanya lewat Wi-Fi" nyala bawaan, pemutar per ayat otomatis lanjut & tersorot dengan mode hafalan (ulang 1/3/5/7× & rentang ayat), 4 qari pilihan (bawaan Mishary Rashid Alafasy lewat 1 konstanta), jeda otomatis saat notifikasi adzan/interupsi/earphone dicabut, layar Kelola Unduhan, serta atribusi Quran Foundation & nama qari di pemutar dan Tentang (Q-08).

## Menjalankan CI Lokal

```bash
./tool/ci_local.sh
```

Atau jalankan manual:

```bash
flutter gen-l10n
flutter analyze
flutter test
```

Jika mengubah file provider `@riverpod`, jalankan:

```bash
dart run build_runner build
```

## Rilis APK via GitHub Releases

Distribusi awal Nurani memakai **APK di GitHub Releases** (belum rilis ke Play Store). Workflow otomatis tersedia di `.github/workflows/release-apk.yml` — cukup dorong tag `v*` (misalnya `git tag v1.0.0 && git push origin v1.0.0`) untuk membangun APK rilis per-ABI + universal beserta `SHA256SUMS.txt` secara otomatis di runner `x86_64`. Lihat panduan lengkap di `docs/RELEASE_CHECKLIST.md`.

## Dokumentasi

- Keputusan teknis & asumsi: `docs/DECISIONS.md`
- Sumber data & checksum: `assets/data/SOURCES.md`
- Panduan rilis APK GitHub: `docs/RELEASE_CHECKLIST.md`
- Catatan pemeriksaan konten keagamaan: `docs/REVIEW.md`
