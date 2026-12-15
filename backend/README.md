# Nurani Audio Backend (Cloudflare Worker — Quran Foundation API)

Backend ringan ini memegang `QF_CLIENT_ID` dan `QF_CLIENT_SECRET` dari Quran Foundation API secara aman sebagai *environment secret* di Cloudflare Worker — tidak pernah ditanam di kode Flutter, repositori Git, maupun APK/AAB.

## Endpoint

- `GET /health` — cek status layanan.
- `GET /recitations/{qariId}/surah/{surahId}` — mengembalikan daftar URL MP3 per ayat untuk surah `1..114` dan qari terdaftar (`7` Alafasy, `2` Abdul Basit, `6` Al-Husary, `3` As-Sudais).

## Menjalankan Uji Lokal

```bash
cd backend
npm test
```

## Deploy ke Cloudflare Workers

1. Buat aplikasi bertipe **Backend / Server** di Quran Foundation Developer Console untuk mendapatkan `QF_CLIENT_ID` dan `QF_CLIENT_SECRET`.
2. Simpan kredensial sebagai Cloudflare Worker Secrets (bukan di `wrangler.toml`):
   ```bash
   cd backend
   npx wrangler secret put QF_CLIENT_ID
   npx wrangler secret put QF_CLIENT_SECRET
   npx wrangler deploy
   ```
3. Pasang URL Worker hasil deploy saat membangun aplikasi Flutter:
   ```bash
   flutter build appbundle --release \
     --dart-define=NURANI_AUDIO_BACKEND_URL=https://nurani-audio-backend.<subdomain>.workers.dev
   ```
