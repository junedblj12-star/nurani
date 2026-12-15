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
    # Jika baris pertama hanya mengulang judul grup, pakai fallback + Hisnul Muslim
    if first.lower().startswith("doa "):
        return fallback
    return f"{first} (via EQuran.id)"


def build_doa_json(equran_items: list[dict]) -> dict:
    by_id = {int(it["id"]): it for it in equran_items}

    categories = [
        {"id": "pagi_petang", "name": "Pagi & Petang", "icon": "wb_twilight"},
        {"id": "tidur", "name": "Sebelum & Sesudah Tidur", "icon": "bedtime"},
        {"id": "makan_minum", "name": "Makan & Minum", "icon": "restaurant"},
        {"id": "rumah", "name": "Keluar & Masuk Rumah", "icon": "home"},
        {"id": "masjid", "name": "Masjid", "icon": "mosque"},
        {"id": "wudhu", "name": "Wudhu", "icon": "water_drop"},
        {"id": "bepergian", "name": "Bepergian", "icon": "directions_car"},
        {"id": "setelah_sholat", "name": "Setelah Sholat", "icon": "schedule"},
        {"id": "orang_tua", "name": "Untuk Orang Tua", "icon": "favorite"},
        {"id": "kesembuhan", "name": "Kesembuhan", "icon": "healing"},
        {"id": "ziarah_kubur", "name": "Ziarah Kubur", "icon": "park"},
        {"id": "quran", "name": "Doa dari Al-Quran", "icon": "menu_book"},
    ]

    # Pemetaan ID terkurasi dari EQuran.id (Hisnul Muslim) ke kategori Nurani.
    category_equran_ids: list[tuple[str, list[int]]] = [
        ("pagi_petang", [15, 16, 17, 204, 205, 206, 207, 208, 209, 210]),
        ("tidur", [1, 2, 3, 4, 5, 6, 7]),
        ("makan_minum", [135, 136, 137, 138, 139, 140]),
        ("rumah", [128, 129, 130, 131]),
        ("masjid", [132, 133, 134, 222, 227]),
        ("wudhu", [10, 11, 8, 9]),
        ("bepergian", [48, 49, 50, 51, 52, 53, 54, 55, 56, 57]),
        ("setelah_sholat", [201, 202, 203, 223, 224, 225, 226]),
        ("kesembuhan", [25, 26, 27]),
        # Ziarah Kubur: Doa Ziarah Kubur [34] ditempatkan pertama diikuti doa jenazah/kubur
        ("ziarah_kubur", [34, 33, 32, 31, 30, 29]),
    ]

    items: list[dict] = []

    for cat_id, ids in category_equran_ids:
        for eq_id in ids:
            src = by_id.get(eq_id)
            if not src:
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

    # Doa untuk Orang Tua (mengambil teks Arab & terjemahan 100% dari quran.db via quran_refs)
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

    # Tambahan doa Al-Quran untuk kategori Ziarah Kubur (mendoakan saudara mukmin terdahulu)
    ziarah_quran_doas = [
        (
            "qr_ziarah_hasyr_10",
            "ziarah_kubur",
            "Doa Ampunan bagi Saudara Mukmin yang Telah Mendahului",
            [{"surah": 59, "start_ayah": 10, "end_ayah": 10}],
            "QS. Al-Hasyr: 10 (Tanzil Uthmani & Kemenag RI)",
        ),
    ]

    # Doa-doa pilihan dari Al-Quran (100% dari quran.db via quran_refs)
    quran_doas = [
        (
            "qr_baqarah_201",
            "quran",
            "Doa Kebaikan Dunia dan Akhirat (Sapu Jagat)",
            [{"surah": 2, "start_ayah": 201, "end_ayah": 201}],
            "QS. Al-Baqarah: 201 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ali_imran_8",
            "quran",
            "Doa Keteguhan Hati dalam Hidayah",
            [{"surah": 3, "start_ayah": 8, "end_ayah": 8}],
            "QS. Ali Imran: 8 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_furqan_74",
            "quran",
            "Doa Keluarga Sakinah dan Keturunan Penyejuk Hati",
            [{"surah": 25, "start_ayah": 74, "end_ayah": 74}],
            "QS. Al-Furqan: 74 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_araf_23",
            "quran",
            "Doa Taubat dan Mohon Ampunan (Doa Nabi Adam)",
            [{"surah": 7, "start_ayah": 23, "end_ayah": 23}],
            "QS. Al-A'raf: 23 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_anbiya_87",
            "quran",
            "Doa Saat Kesulitan (Doa Nabi Yunus)",
            [{"surah": 21, "start_ayah": 87, "end_ayah": 87}],
            "QS. Al-Anbiya: 87 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_taha_25_28",
            "quran",
            "Doa Kelapangan Hati dan Kemudahan Urusan (Doa Nabi Musa)",
            [{"surah": 20, "start_ayah": 25, "end_ayah": 28}],
            "QS. Taha: 25–28 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_baqarah_286",
            "quran",
            "Doa Mohon Keringanan Beban dan Ampunan",
            [{"surah": 2, "start_ayah": 286, "end_ayah": 286}],
            "QS. Al-Baqarah: 286 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_taha_114",
            "quran",
            "Doa Mohon Tambahan Ilmu",
            [{"surah": 20, "start_ayah": 114, "end_ayah": 114}],
            "QS. Taha: 114 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_naml_19",
            "quran",
            "Doa Mensyukuri Nikmat (Doa Nabi Sulaiman)",
            [{"surah": 27, "start_ayah": 19, "end_ayah": 19}],
            "QS. An-Naml: 19 (Tanzil Uthmani & Kemenag RI)",
        ),
        (
            "qr_ibrahim_40",
            "quran",
            "Doa Istiqamah Mendirikan Sholat",
            [{"surah": 14, "start_ayah": 40, "end_ayah": 40}],
            "QS. Ibrahim: 40 (Tanzil Uthmani & Kemenag RI)",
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
            "Dibangun otomatis oleh tool/build_content_data.py dari EQuran.id Doa API "
            "(Hisnul Muslim) dan quran.db (Tanzil Uthmani + Kemenag RI via quran_refs). "
            "Disarankan tetap melalui tinjauan ustadz/hafidz sebelum rilis Play Store."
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
            "(Doa Terkait Puasa, Doa Terkait Ramadhan, Ucapan Hari Raya). "
            "Semua entri memiliki kolom source dan reviewed_by."
        ),
        "items": items,
    }


def build_tahlil_json(tahlil_payload: dict) -> dict:
    raw_sections = tahlil_payload.get("result") or []

    # Pemetaan bagian ayat Al-Quran penuh pada Tahlil agar ditarik 100% dari quran.db
    # (sesuai PRD: satu sumber kebenaran teks Al-Quran).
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

        # Deteksi jumlah pengulangan dari judul (mis. "(3 kali)", "160 kali")
        repeat_count = 1
        m_rep = re.search(r"(\d+)\s*kali", title, re.IGNORECASE)
        if m_rep:
            repeat_count = int(m_rep.group(1))

        # Sisipkan placeholder lokal {almarhum} pada doa ketenteraman ahli kubur (#36)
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


if __name__ == "__main__":
    main()
