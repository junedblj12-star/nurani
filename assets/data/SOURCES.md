# Sumber Data & Checksum (Nurani)

Dokumen ini mencatat sumber resmi, lisensi, dan hash SHA-256 setiap file data di `assets/data/` serta file mentah pembangunnya.
Semua teks keagamaan hanya boleh berasal dari file sumber yang tercatat di sini — bukan buatan AI.
Test otomatis akan **gagal** jika checksum berubah tanpa pembaruan catatan di file ini.

## Database Al-Quran (`assets/data/quran.db`)

| File | Status | Sumber | Lisensi / Syarat | SHA-256 |
| --- | --- | --- | --- | --- |
| `assets/data/quran.db` | Terbangun (`tool/build_quran_db.py`) | Gabungan 3 sumber Tanzil di bawah (114 surah, 6.236 ayat, 30 juz, FTS5) | Non-komersial, atribusi Tanzil & Kemenag RI | `32844a63c449d2336c74c7fc897206205f2dda16646c140ac6eb92297554ace0` |
| `tool/sources/quran-uthmani.xml` | Terverifikasi | Tanzil Quran Text (Uthmani v1.1) (`https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=xml&agree=true`) | CC BY 3.0 — wajib atribusi Tanzil Project (tanzil.net), teks tidak boleh diubah | `203f0f1bf3158b1e5be4ab9f8f6870e570aab6d9a626fe6192a70b75d4afe0fd` |
| `tool/sources/id.indonesian.txt` | Terverifikasi | Terjemahan Kementerian Agama RI (`id.indonesian` via Tanzil) (`https://tanzil.net/trans/id.indonesian`) | Non-komersial (aplikasi gratis tanpa iklan), atribusi Kemenag RI & Tanzil | `70428e875c50c3c42d3829654d2bd386e146f0fa68cc20c34fdd4ea3b53e21a8` |
| `tool/sources/quran-data.xml` | Terverifikasi | Tanzil Quran Metadata v1.0 (surah, juz, halaman, sajdah) (`https://tanzil.net/res/text/metadata/quran-data.xml`) | CC BY 3.0 — ikut syarat Tanzil Project (tanzil.net) | `8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a` |

## Font & Aset Lain

| File | Status | Sumber | Lisensi / Syarat | SHA-256 |
| --- | --- | --- | --- | --- |
| `assets/fonts/AmiriQuran-Regular.ttf` | Terverifikasi (0 glyph hilang untuk 6.236 ayat) | Amiri Quran (`github.com/google/fonts/tree/main/ofl/amiriquran`, oleh Khaled Hosny / Alif Type) | SIL Open Font License 1.1 (`assets/fonts/OFL-AmiriQuran.txt`) | `e2a47644762d16bdfb6d33e0d8db8c6ff30beae84150ef5a705316bbd829455c` |
| `assets/data/tahlil.json` | Terbangun (`tool/build_content_data.py`, 44 bagian; ayat Al-Quran via `quran_refs` dari `quran.db`) | NU Online — Susunan Bacaan Tahlil & Doa Arwah Lengkap (*Majmu' Syarif*) + `quran.db` | Wajib `source` & `reviewed_by`; perlu review ustadz sebelum Play Store | `701f90ec0d9b9706ba65f52318f628417a6428b48792be757cc9c13a4e783daf` |
| `assets/data/doa.json` | Terbangun (`tool/build_content_data.py`, 247 doa di 18 kategori termasuk **Ziarah Kubur**) | EQuran.id Doa & Dzikir API (*Hisnul Muslim*, `https://equran.id/api/doa`) + `quran.db` (`quran_refs`) | Wajib `source` & `reviewed_by`; perlu review ustadz sebelum Play Store | `2a01582e8363dc8366b7d22179db34d2f8c81fa242aa0a5714ca325be63d46d9` |
| `assets/data/ramadhan_doa.json` | Terbangun (`tool/build_content_data.py`, 8 doa Ramadhan, Puasa, Witir & Hari Raya) | EQuran.id Doa & Dzikir API (`https://equran.id/api/doa` — Doa Berbuka, Lailatul Qadar, Witir, Takbir & Hari Raya) | Wajib `source` & `reviewed_by`; perlu review ustadz sebelum Play Store | `0a57eb741025bdc81fd018c821f60d64a39e5ffcc591fcff0904d9d8f3e9f6b8` |
| `assets/data/cities.json` | Terverifikasi (62 kota/kabupaten, 38 provinsi + 10 kota uji PRD) | Koordinat geografis publik ibu kota provinsi & kota utama Indonesia (WIB/WITA/WIT) | Data geografis publik | `7a7e6016459f66c96159182ac051cc5d76df6124f00497b78af6cc3f626c7347` |
| `android/app/src/main/res/raw/adzan.ogg` | DATA BELUM DIISI (disediakan manusia, cek lisensi) | Rekaman adzan berlisensi bebas / rekaman sendiri | Cek lisensi sebelum rilis | `-` |
| `android/app/src/main/res/raw/adzan_subuh.ogg` | DATA BELUM DIISI (disediakan manusia, cek lisensi) | Rekaman adzan Subuh berlisensi bebas / rekaman sendiri | Cek lisensi sebelum rilis | `-` |
