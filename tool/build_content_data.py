#!/usr/bin/env python3
"""Pipeline pembuat data konten keagamaan Nurani (doa.json, ramadhan_doa.json, tahlil.json).

Seluruh teks Arab dan terjemahan diunduh verbatim dari sumber publik tepercaya
(EQuran.id / Hisnul Muslim, NU Online / Majmu' Syarif, dan `assets/data/quran.db`
untuk seluruh rujukan ayat Al-Quran lewat `quran_refs`). Tidak ada teks Arab yang
diketik ulang dari ingatan AI.
"""

from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "assets" / "data"

EQURAN_DOA_URL = "https://equran.id/api/doa"
NU_TAHLIL_URL = (
    "https://raw.githubusercontent.com/Kieza17/doa-tahlil/main/doa-tahlil/doa-tahlil.json"
)

REVIEWED_BY_EQURAN = "EQuran.id / Hisnul Muslim (perlu review ustadz sebelum rilis Play Store)"
REVIEWED_BY_NU = "NU Online / Majmu' Syarif (perlu review ustadz sebelum rilis Play Store)"
REVIEWED_BY_QURAN_DB = "quran.db — Tanzil Uthmani v1.1 & Kemenag RI"


def fetch_bytes(url: str) -> bytes:
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "Nurani-Content-Builder/1.0"},
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def sha256_hex(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def extract_clean_source(tentang: str, fallback: str = "Hisnul Muslim (via EQuran.id)") -> str:
    """Ambil baris rujukan hadits/QS ringkas dari kolom `tentang` EQuran.id."""
    if not tentang or not tentang.strip():
        return fallback
    lines = [line.strip() for line in tentang.splitlines() if line.strip()]
    for line in lines:
        if re.match(r"^(HR\.|QS\.|Muttafaq|Riwayat|Shahih|Sumber:)", line, re.IGNORECASE):
            cleaned = line.replace("Sumber:", "").strip()
            if len(cleaned) > 140:
                cleaned = cleaned[:137].rstrip() + "..."
            return f"{cleaned} (via EQuran.id)"
    first = lines[0]
    if len(first) > 120:
        first = first[:117].rstrip() + "..."
    if first.lower().startswith("doa "):
        return fallback
    return f"{first} (via EQuran.id)"


def build_doa_json(equran_items: list[dict]) -> dict:
    categories = [
        {"id": "pagi_petang", "name": "Dzikir & Fenomena Alam", "icon": "wb_twilight"},
        {"id": "tidur", "name": "Sebelum & Sesudah Tidur", "icon": "bedtime"},
        {"id": "makan_minum", "name": "Makan & Minum", "icon": "restaurant"},
        {"id": "rumah", "name": "Rumah & Pakaian", "icon": "home"},
        {"id": "masjid", "name": "Masjid, Adzan & Majelis", "icon": "mosque"},
        {"id": "wudhu", "name": "Wudhu & Bersuci", "icon": "water_drop"},
        {"id": "bepergian", "name": "Bepergian", "icon": "directions_car"},
        {"id": "setelah_sholat", "name": "Sholat & Witir", "icon": "schedule"},
        {"id": "orang_tua", "name": "Untuk Orang Tua", "icon": "favorite"},
        {"id": "keluarga", "name": "Keluarga & Anak", "icon": "family_restroom"},
        {"id": "kesembuhan", "name": "Kesembuhan & Sakit", "icon": "healing"},
        {"id": "ziarah_kubur", "name": "Ziarah Kubur", "icon": "park"},
        {"id": "rezeki_hutang", "name": "Rezeki, Hutang & Ilmu", "icon": "account_balance_wallet"},
        {"id": "kesedihan_kesulitan", "name": "Saat Sedih & Sulit", "icon": "psychology"},
        {"id": "ampunan_kebaikan", "name": "Ampunan & Kebaikan", "icon": "volunteer_activism"},
        {"id": "perlindungan", "name": "Perlindungan & Keteguhan", "icon": "shield"},
        {"id": "adab_harian", "name": "Adab, Puasa & Hari Raya", "icon": "auto_stories"},
        {"id": "quran", "name": "Doa dari Al-Quran", "icon": "menu_book"},
    ]

    # Pemetaan SELURUH 44 grup EQuran.id (226 doa berteks lengkap) ke 18 kategori Nurani.
    group_to_category: dict[str, str] = {
        "Lafal Dzikir Dan Keutamaannya": "pagi_petang",
        "Doa Menghadapi Fenomena Alam": "pagi_petang",
        "Doa Sebelum dan Sesudah Tidur": "tidur",
        "Doa Terkait Makan": "makan_minum",
        "Doa Keluar Dan Masuk Rumah": "rumah",
        "Doa Berpakaian": "rumah",
        "Bacaan Terkait Adzan": "masjid",
        "Doa Terkait Majelis": "masjid",
        "Doa Saat Wudhu": "wudhu",
        "Doa di Kamar Mandi": "wudhu",
        "Doa Perjalanan": "bepergian",
        "Beberapa Doa Terkait Shalat": "setelah_sholat",
        "Doa Pernikahan": "keluarga",
        "Doa Terkait Istri Dan Anak": "keluarga",
        "Doa Kepada Anak Yang Baru Lahir": "keluarga",
        "Doa Saat Sakit": "kesembuhan",
        "Doa untuk Orang Sakit": "kesembuhan",
        "Doa Jenazah": "ziarah_kubur",
        "Doa Menjelang Wafat": "ziarah_kubur",
        "Doa Terkait Harta dan Hutang": "rezeki_hutang",
        "Doa Memohon Ilmu": "rezeki_hutang",
        "Doa Saat Sedih dan Sulit": "kesedihan_kesulitan",
        "Doa Saat Mendapat Kabar": "kesedihan_kesulitan",
        "Doa Memohon Keteguhan Hati": "kesedihan_kesulitan",
        "Istighfar Dan Taubat": "ampunan_kebaikan",
        "Doa Memohon Ampun, Rahmat Dan Kebaikan Lainnya": "ampunan_kebaikan",
        "Doa memohon akhlak mulia": "ampunan_kebaikan",
        "Doa memohon surga dan berlindung dari neraka": "ampunan_kebaikan",
        "Doa Memohon Kebaikan": "ampunan_kebaikan",
        "Doa Memohon Kebaikan Dan Berlindung Dari Keburukan": "ampunan_kebaikan",
        "Doa Perlindungan": "perlindungan",
        "Doa Berlindung dari setan": "perlindungan",
        "Doa Berlindung Dari Syirik": "perlindungan",
        "Doa Berlindung Dari Empat Hal": "perlindungan",
        "Doa Berlindung Dari Kecelakaan Dan Kematian Yang Mengerikan": "perlindungan",
        "Doa Berlindung Dari Keburukan": "perlindungan",
        "Doa Bertemu Musuh Dan Penguasa": "perlindungan",
        "Doa Berlindung Dari Orang Zalim Dan Orang Kafir": "perlindungan",
        "Beberapa Adab Dan Keutamaan": "adab_harian",
        "Bacaan Bila Kagum Terhadap Sesuatu": "adab_harian",
        "Doa Terkait Puasa": "adab_harian",
        "Doa Terkait Ramadhan": "adab_harian",
        "Ucapan Terkait Hari Raya.": "adab_harian",
    }

    # Prioritaskan "Doa Ziarah Kubur" (id 34) di urutan paling atas kategori ziarah_kubur.
    ordered_equran = sorted(
        equran_items,
        key=lambda it: (0 if int(it["id"]) == 34 else 1, int(it["id"])),
    )

    items: list[dict] = []
    for src in ordered_equran:
        eq_id = int(src["id"])
        grup = (src.get("grup") or "").strip()
        # Doa orang tua (66, 67, 68) diambil langsung dari quran.db via quran_refs
        if grup == "Doa Terkait Orang Tua":
            continue
        cat_id = group_to_category.get(grup)
        if not cat_id:
            continue
        ar = (src.get("ar") or "").strip()
        idn = (src.get("idn") or "").strip()
        if not ar or not idn:
            continue
        items.append(
            {
                "id": f"eq_{eq_id}",
                "category_id": cat_id,
                "title": (src.get("nama") or "").strip(),
                "arabic": ar,
                "latin": (src.get("tr") or "").strip(),
                "translation_id": idn,
                "source": extract_clean_source(src.get("tentang") or ""),
                "reviewed_by": REVIEWED_BY_EQURAN,
            }
        )

    # Doa untuk Orang Tua (100% dari quran.db via quran_refs)
    parent_quran_doas = [
        (
            "qr_orang_tua_isra_24",
            "orang_tua",
            "Doa Memohon Kasih Sayang untuk Orang Tua",
            [{"surah": 17, "start_ayah": 24, "end_ayah": 24}],
            "QS. Al-Isra: 24 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_orang_tua_ibrahim_41",
            "orang_tua",
            "Doa Ampunan untuk Diri Sendiri, Orang Tua, dan Mukminin (Doa Nabi Ibrahim)",
            [{"surah": 14, "start_ayah": 41, "end_ayah": 41}],
            "QS. Ibrahim: 41 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_orang_tua_nuh_28",
            "orang_tua",
            "Doa Ampunan untuk Orang Tua dan Orang Beriman (Doa Nabi Nuh)",
            [{"surah": 71, "start_ayah": 28, "end_ayah": 28}],
            "QS. Nuh: 28 (Tanzil Uthmani & Kemenag RI)",
        ),
    ]

    # Tambahan doa Al-Quran untuk kategori Ziarah Kubur
    ziarah_quran_doas = [
        (
            "qr_ziarah_hasyr_10",
            "ziarah_kubur",
            "Doa Ampunan bagi Saudara Mukmin yang Telah Mendahului",
            [{"surah": 59, "start_ayah": 10, "end_ayah": 10}],
            "QS. Al-Hasyr: 10 (Tanzil Uthmani & Kemenag RI)",
        ),
    ]

    # 20 Doa pilihan dari Al-Quran (100% verbatim dari quran.db via quran_refs)
    quran_doas = [
        (
            "qr_baqarah_201",
            "quran",
            "Doa Kebaikan Dunia dan Akhirat (Sapu Jagat)",
            [{"surah": 2, "start_ayah": 201, "end_ayah": 201}],
            "QS. Al-Baqarah: 201 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_baqarah_127",
            "quran",
            "Doa agar Amal Ibadah Diterima (Doa Nabi Ibrahim & Ismail)",
            [{"surah": 2, "start_ayah": 127, "end_ayah": 127}],
            "QS. Al-Baqarah: 127 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_baqarah_250",
            "quran",
            "Doa Mohon Kesabaran dan Keteguhan Pendirian",
            [{"surah": 2, "start_ayah": 250, "end_ayah": 250}],
            "QS. Al-Baqarah: 250 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_baqarah_286",
            "quran",
            "Doa Mohon Keringanan Beban dan Ampunan",
            [{"surah": 2, "start_ayah": 286, "end_ayah": 286}],
            "QS. Al-Baqarah: 286 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_8",
            "quran",
            "Doa Keteguhan Hati dalam Hidayah",
            [{"surah": 3, "start_ayah": 8, "end_ayah": 8}],
            "QS. Ali Imran: 8 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_16",
            "quran",
            "Doa Ampunan Dosa dan Perlindungan dari Api Neraka",
            [{"surah": 3, "start_ayah": 16, "end_ayah": 16}],
            "QS. Ali Imran: 16 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_38",
            "quran",
            "Doa Memohon Keturunan yang Baik (Doa Nabi Zakariya)",
            [{"surah": 3, "start_ayah": 38, "end_ayah": 38}],
            "QS. Ali Imran: 38 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_147",
            "quran",
            "Doa Ampunan atas Sikap Berlebihan dan Keteguhan Langkah",
            [{"surah": 3, "start_ayah": 147, "end_ayah": 147}],
            "QS. Ali Imran: 147 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_193_194",
            "quran",
            "Doa Orang Berakal (Ulul Albab) Memohon Ampunan & Husnul Khatimah",
            [{"surah": 3, "start_ayah": 193, "end_ayah": 194}],
            "QS. Ali Imran: 193–194 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_araf_23",
            "quran",
            "Doa Taubat dan Mohon Ampunan (Doa Nabi Adam)",
            [{"surah": 7, "start_ayah": 23, "end_ayah": 23}],
            "QS. Al-A'raf: 23 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_araf_126",
            "quran",
            "Doa Mohon Kesabaran dan Wafat dalam Islam",
            [{"surah": 7, "start_ayah": 126, "end_ayah": 126}],
            "QS. Al-A'raf: 126 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ibrahim_40",
            "quran",
            "Doa Istiqamah Mendirikan Sholat",
            [{"surah": 14, "start_ayah": 40, "end_ayah": 40}],
            "QS. Ibrahim: 40 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_kahfi_10",
            "quran",
            "Doa Mohon Rahmat dan Petunjuk Lurus (Doa Ashabul Kahfi)",
            [{"surah": 18, "start_ayah": 10, "end_ayah": 10}],
            "QS. Al-Kahfi: 10 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_taha_25_28",
            "quran",
            "Doa Kelapangan Hati dan Kemudahan Urusan (Doa Nabi Musa)",
            [{"surah": 20, "start_ayah": 25, "end_ayah": 28}],
            "QS. Taha: 25–28 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_taha_114",
            "quran",
            "Doa Mohon Tambahan Ilmu",
            [{"surah": 20, "start_ayah": 114, "end_ayah": 114}],
            "QS. Taha: 114 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_anbiya_83",
            "quran",
            "Doa Saat Ditimpa Penyakit (Doa Nabi Ayyub)",
            [{"surah": 21, "start_ayah": 83, "end_ayah": 83}],
            "QS. Al-Anbiya: 83 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_anbiya_87",
            "quran",
            "Doa Saat Kesulitan (Doa Nabi Yunus)",
            [{"surah": 21, "start_ayah": 87, "end_ayah": 87}],
            "QS. Al-Anbiya: 87 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_muminun_97_98",
            "quran",
            "Doa Berlindung dari Bisikan Setan",
            [{"surah": 23, "start_ayah": 97, "end_ayah": 98}],
            "QS. Al-Mu'minun: 97–98 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_furqan_74",
            "quran",
            "Doa Keluarga Sakinah dan Keturunan Penyejuk Hati",
            [{"surah": 25, "start_ayah": 74, "end_ayah": 74}],
            "QS. Al-Furqan: 74 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_naml_19",
            "quran",
            "Doa Mensyukuri Nikmat (Doa Nabi Sulaiman)",
            [{"surah": 27, "start_ayah": 19, "end_ayah": 19}],
            "QS. An-Naml: 19 (Tanzil Uthmani & Kemenag RI)",
        ),
    ]

    for doa_id, cat_id, title, refs, source in (
        parent_quran_doas + ziarah_quran_doas + quran_doas
    ):
        items.append(
            {
                "id": doa_id,
                "category_id": cat_id,
                "title": title,
                "arabic": "",
                "latin": "",
                "translation_id": "",
                "quran_refs": refs,
                "source": source,
                "reviewed_by": REVIEWED_BY_QURAN_DB,
            }
        )

    return {
        "status": "VERIFIED_PUBLIC_SOURCE",
        "note": (
            "Dibangun otomatis oleh tool/build_content_data.py dari seluruh koleksi EQuran.id "
            "Doa & Dzikir API (Hisnul Muslim) dan quran.db (Tanzil Uthmani + Kemenag RI via "
            "quran_refs). Disarankan tetap melalui tinjauan ustadz/hafidz sebelum rilis Play Store."
        ),
        "categories": categories,
        "items": items,
    }


def build_ramadhan_doa_json(equran_items: list[dict]) -> dict:
    by_id = {int(it["id"]): it for it in equran_items}
    ramadhan_ids = [
        (141, "doa_berbuka"),
        (142, "doa_berbuka"),
        (143, "lailatul_qadar"),
        (223, "sholat_witir"),
        (224, "sholat_witir"),
        (225, "sholat_witir"),
        (144, "hari_raya"),
        (145, "hari_raya"),
    ]
    items: list[dict] = []
    for eq_id, cat in ramadhan_ids:
        src = by_id.get(eq_id)
        if not src:
            continue
        ar = (src.get("ar") or "").strip()
        idn = (src.get("idn") or "").strip()
        if not ar or not idn:
            continue
        items.append(
            {
                "id": f"ramadhan_eq_{eq_id}",
                "category": cat,
                "title": (src.get("nama") or "").strip(),
                "arabic": ar,
                "latin": (src.get("tr") or "").strip(),
                "translation_id": idn,
                "source": extract_clean_source(src.get("tentang") or ""),
                "reviewed_by": REVIEWED_BY_EQURAN,
            }
        )

    return {
        "status": "VERIFIED_PUBLIC_SOURCE",
        "note": (
            "Dibangun otomatis oleh tool/build_content_data.py dari EQuran.id Doa API "
            "(Doa Berbuka Puasa, Lailatul Qadar, Shalat Witir Ramadhan, Takbir & Ucapan Hari Raya). "
            "Semua entri memiliki kolom source dan reviewed_by."
        ),
        "items": items,
    }


def build_tahlil_json(tahlil_payload: dict) -> dict:
    raw_sections = tahlil_payload.get("result") or []

    quran_ref_overrides: dict[int, tuple[list[dict], str]] = {
        2: ([{"surah": 1, "start_ayah": 1, "end_ayah": 7}], "QS. Al-Fatihah: 1–7 (Tanzil & Kemenag RI)"),
        3: ([{"surah": 112, "start_ayah": 1, "end_ayah": 4}], "QS. Al-Ikhlas: 1–4 (Tanzil & Kemenag RI)"),
        5: ([{"surah": 113, "start_ayah": 1, "end_ayah": 5}], "QS. Al-Falaq: 1–5 (Tanzil & Kemenag RI)"),
        7: ([{"surah": 114, "start_ayah": 1, "end_ayah": 6}], "QS. An-Nas: 1–6 (Tanzil & Kemenag RI)"),
        9: ([{"surah": 1, "start_ayah": 1, "end_ayah": 7}], "QS. Al-Fatihah: 1–7 (Tanzil & Kemenag RI)"),
        10: ([{"surah": 2, "start_ayah": 1, "end_ayah": 5}], "QS. Al-Baqarah: 1–5 (Tanzil & Kemenag RI)"),
        11: ([{"surah": 2, "start_ayah": 163, "end_ayah": 163}], "QS. Al-Baqarah: 163 (Tanzil & Kemenag RI)"),
        12: ([{"surah": 2, "start_ayah": 255, "end_ayah": 255}], "QS. Al-Baqarah: 255 / Ayat Kursi (Tanzil & Kemenag RI)"),
        13: ([{"surah": 2, "start_ayah": 284, "end_ayah": 286}], "QS. Al-Baqarah: 284–286 (Tanzil & Kemenag RI)"),
        17: ([{"surah": 33, "start_ayah": 56, "end_ayah": 56}], "QS. Al-Ahzab: 56 (Tanzil & Kemenag RI)"),
    }

    sections: list[dict] = []
    for raw in raw_sections:
        no = int(raw["no"])
        title = (raw.get("judul") or "").strip()
        arab = (raw.get("arab") or "").strip()
        trans = (raw.get("id") or "").strip()

        repeat_count = 1
        m_rep = re.search(r"(\d+)\s*kali", title, re.IGNORECASE)
        if m_rep:
            repeat_count = int(m_rep.group(1))

        if no == 36 and "(almarhum fulan)" in trans:
            trans = trans.replace("(almarhum fulan)", "({almarhum})")

        if no in quran_ref_overrides:
            refs, src_label = quran_ref_overrides[no]
            sections.append(
                {
                    "id": f"tahlil_{no:02d}",
                    "title": title,
                    "repeat_count": repeat_count,
                    "arabic": "",
                    "latin": "",
                    "translation_id": "",
                    "quran_refs": refs,
                    "source": src_label,
                    "reviewed_by": REVIEWED_BY_QURAN_DB,
                }
            )
        else:
            sections.append(
                {
                    "id": f"tahlil_{no:02d}",
                    "title": title,
                    "repeat_count": repeat_count,
                    "arabic": arab,
                    "latin": "",
                    "translation_id": trans,
                    "source": "NU Online — Susunan Bacaan Tahlil & Doa Arwah Lengkap (Majmu' Syarif)",
                    "reviewed_by": REVIEWED_BY_NU,
                }
            )

    return {
        "status": "VERIFIED_PUBLIC_SOURCE",
        "note": (
            "Dibangun otomatis oleh tool/build_content_data.py dari susunan tahlil NU Online "
            "(Majmu' Syarif) dengan seluruh surat/ayat Al-Quran penuh ditarik langsung dari "
            "assets/data/quran.db melalui quran_refs."
        ),
        "sections": sections,
    }


def main() -> None:
    print("==> Mengunduh EQuran.id Doa & Dzikir API...")
    equran_raw = fetch_bytes(EQURAN_DOA_URL)
    equran_hash = sha256_hex(equran_raw)
    equran_items = json.loads(equran_raw.decode("utf-8"))["data"]
    print(f"    EQuran.id: {len(equran_items)} entri | SHA-256: {equran_hash}")

    print("==> Mengunduh susunan Tahlil NU Online (Majmu' Syarif)...")
    tahlil_raw = fetch_bytes(NU_TAHLIL_URL)
    tahlil_hash = sha256_hex(tahlil_raw)
    tahlil_payload = json.loads(tahlil_raw.decode("utf-8"))
    print(
        f"    Tahlil NU Online: {len(tahlil_payload.get('result', []))} bagian | SHA-256: {tahlil_hash}"
    )

    doa_obj = build_doa_json(equran_items)
    ramadhan_obj = build_ramadhan_doa_json(equran_items)
    tahlil_obj = build_tahlil_json(tahlil_payload)

    outputs = [
        (DATA_DIR / "doa.json", doa_obj),
        (DATA_DIR / "ramadhan_doa.json", ramadhan_obj),
        (DATA_DIR / "tahlil.json", tahlil_obj),
    ]
    for path, obj in outputs:
        encoded = (json.dumps(obj, indent=2, ensure_ascii=False) + "\n").encode("utf-8")
        path.write_bytes(encoded)
        count = len(obj.get("items", obj.get("sections", [])))
        print(f"[OK] {path.relative_to(ROOT)} ({count} entri) | SHA-256: {sha256_hex(encoded)}")

    # Ringkasan jumlah doa per kategori
    cat_counts: dict[str, int] = {}
    for it in doa_obj["items"]:
        c = it["category_id"]
        cat_counts[c] = cat_counts.get(c, 0) + 1
    print("==> Distribusi kategori doa.json:")
    for cat in doa_obj["categories"]:
        print(f"    - {cat['id']} ({cat['name']}): {cat_counts.get(cat['id'], 0)} doa")


if __name__ == "__main__":
    main()
