# Panduan Rilis APK di GitHub Releases — Nurani

Keputusan pemilik proyek: distribusi awal Nurani dilakukan lewat **APK di GitHub Releases** (belum dipublikasikan ke Google Play Store).

---

## 1. Buat Keystore Rilis (Sekali Saja)

Dengan keystore rilis yang tetap, pengguna bisa memperbarui versi APK di masa depan tanpa harus *uninstall* (bookmark, terakhir dibaca, dan favorit doa tetap aman):

```bash
keytool -genkey -v -keystore ~/nurani-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias nurani
```

Simpan file `nurani-release.jks` dan kata sandinya di tempat aman (**JANGAN pernah commit ke Git**).

---

## 2. Pasang GitHub Secrets (Opsional tapi Sangat Disarankan)

Di repositori GitHub Anda, buka **Settings → Secrets and variables → Actions → Repository secrets**, lalu tambahkan 4 secret berikut:

| Nama Secret | Cara Mengisi |
| --- | --- |
| `NURANI_KEYSTORE_BASE64` | Hasil `base64 -w 0 ~/nurani-release.jks` |
| `NURANI_KEYSTORE_PASSWORD` | Password keystore |
| `NURANI_KEY_PASSWORD` | Password alias key |
| `NURANI_KEY_ALIAS` | Nama alias (mis. `nurani`) |

*(Opsional untuk M9 Audio Murottal)*: di tab **Variables**, tambahkan `NURANI_AUDIO_BACKEND_URL` berisi URL Cloudflare Worker Anda (bukan `QF_CLIENT_SECRET`!).

---

## 3. Rilis APK Otomatis via Git Tag

Workflow `.github/workflows/release-apk.yml` otomatis menjalankan seluruh CI (`./tool/ci_local.sh`), membangun APK rilis (`arm64-v8a`, `armeabi-v7a`, `x86_64`, dan `universal`) dengan R8 minify + resource shrinking, memverifikasi ukuran `< 30 MB` dan zero secret, menghitung `SHA256SUMS.txt`, lalu membuat halaman **GitHub Release** secara otomatis:

```bash
cd nurani
git add .
git commit -m "Rilis perdana Nurani v1.0.0"
git remote add origin https://github.com/<USERNAME>/<REPO>.git
git push -u origin main

# Buat tag untuk memicu build & publikasi GitHub Release APK otomatis:
git tag v1.0.0
git push origin v1.0.0
```

Atau jalankan manual dari tab **Actions → CI & Rilis APK Nurani → Run workflow**.

---

## 4. Memasang APK di HP Android

1. Buka halaman **Releases** di repositori GitHub Anda.
2. Unduh `nurani-v1.0.0-arm64-v8a.apk` (paling ringan untuk mayoritas HP Android modern) atau `nurani-v1.0.0-universal.apk`.
3. Ketuk file APK di HP Android → izinkan *"Install unknown apps / Pasang aplikasi tidak dikenal"* untuk browser/file manager bila diminta.

---

## 5. Checklist Sebelum Merilis Versi Publik (v1.0.0)

- [ ] `./tool/ci_local.sh` lulus penuh (`flutter analyze` 0 issues, seluruh tes hijau).
- [ ] Isi data terverifikasi manusia di `assets/data/tahlil.json`, `assets/data/doa.json` (termasuk kategori Ziarah Kubur), `assets/data/ramadhan_doa.json` (wajib kolom `source` & `reviewed_by`), serta `test/fixtures/kemenag_jadwal.json`.
- [ ] Pasang rekaman suara adzan berlisensi jelas di `android/app/src/main/res/raw/adzan.ogg` dan `adzan_subuh.ogg` (bila ingin suara adzan bawaan).
- [ ] Uji APK hasil rilis di 3 HP fisik berbeda merek (Samsung, Xiaomi, OPPO/Vivo/Realme): cold start `< 2 dtk`, scroll Al-Baqarah 60 fps, notifikasi tepat waktu setelah layar mati 30 menit & restart HP, TalkBack, serta kompas kiblat.
- [ ] Catat hasil pemeriksaan teks oleh ustadz/hafidz di `docs/REVIEW.md`.
- [ ] *(Opsional untuk masa depan)* Jika kelak ingin merilis ke Google Play Store, cukup jalankan `flutter build appbundle --release`, aktifkan GitHub Pages untuk `docs/privacy.html`, dan lengkapi Surat Tanda Tashih LPMQ Kemenag RI.
