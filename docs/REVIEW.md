# Catatan Pemeriksaan Konten Keagamaan (`docs/REVIEW.md`)

Sesuai PRD Nurani (bagian *Akurasi konten keagamaan*), sebelum rilis publik ke Google Play Store, seorang **ustadz atau hafidz** perlu memeriksa teks yang tampil di layar HP fisik:

1. Sampel acak **1 halaman per juz (30 juz)** pada layar Baca Quran.
2. Seluruh susunan bacaan **Tahlil** (`assets/data/tahlil.json`).
3. Seluruh entri **Doa Harian & Ziarah Kubur** (`assets/data/doa.json`) serta **Doa Ramadhan** (`assets/data/ramadhan_doa.json`).

---

## Ringkasan Status

| Modul | Status Pemeriksaan | Pemeriksa | Tanggal | Catatan |
| --- | --- | --- | --- | --- |
| Al-Quran (30 juz, Tanzil Uthmani + Kemenag RI) | Belum diperiksa di HP fisik | `-` | `-` | 6.236 ayat tervalidasi otomatis & 0 glyph hilang di `AmiriQuran` |
| Tahlil (`assets/data/tahlil.json`) | `DATA BELUM DIISI` | `-` | `-` | Menunggu data terverifikasi manusia |
| Doa Harian & Ziarah Kubur (`assets/data/doa.json`) | `DATA BELUM DIISI` | `-` | `-` | Menunggu data terverifikasi manusia |
| Doa Ramadhan (`assets/data/ramadhan_doa.json`) | `DATA BELUM DIISI` | `-` | `-` | Menunggu data terverifikasi manusia |
| Jadwal Sholat (`test/fixtures/kemenag_jadwal.json`) | `DATA BELUM DIISI` | `-` | `-` | Isi 10 kota uji × 4 tanggal dari Bimas Islam Kemenag RI |

---

## Daftar Periksa 30 Juz (1 Halaman Acak per Juz)

| Juz | Surah & Ayat Sampel | Teks Arab & Harakat | Tanda Waqaf/Sajdah | Terjemahan | Status |
| --- | --- | --- | --- | --- | --- |
| 1–10 | _(isi saat pemeriksaan)_ | [ ] | [ ] | [ ] | Menunggu |
| 11–20 | _(isi saat pemeriksaan)_ | [ ] | [ ] | [ ] | Menunggu |
| 21–30 | _(isi saat pemeriksaan)_ | [ ] | [ ] | [ ] | Menunggu |
