#!/usr/bin/env python3
"""Pipeline pembuat database Al-Quran offline (assets/data/quran.db).

Mengunduh atau membaca sumber resmi Tanzil (teks Uthmani v1.1, terjemahan
Kemenag RI id.indonesian, dan metadata surah/juz/halaman/sajdah), mencatat
checksum SHA-256 di assets/data/SOURCES.md, membangun quran.db dengan indeks
FTS5, dan menjalankan validasi otomatis (114 surah, 6.236 ayat, 30 juz).

Teks Arab dan terjemahan disimpan utuh byte-for-byte dari sumber resmi.
Normalisasi harakat hanya diterapkan pada kolom indeks pencarian FTS5 terpisah.
"""

from __future__ import annotations

import argparse
import hashlib
import re
import sqlite3
import sys
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
SOURCES_DIR = ROOT_DIR / "tool" / "sources"
ASSETS_DATA_DIR = ROOT_DIR / "assets" / "data"
OUTPUT_DB = ASSETS_DATA_DIR / "quran.db"
OUTPUT_DB_SHA256 = ASSETS_DATA_DIR / "quran.db.sha256"
SOURCES_MD = ASSETS_DATA_DIR / "SOURCES.md"

SOURCE_SPECS = {
    "quran-uthmani.xml": {
        "url": "https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=xml&agree=true",
        "label": "Tanzil Quran Text (Uthmani v1.1)",
        "license": "CC BY 3.0 — wajib atribusi Tanzil Project (tanzil.net), teks tidak boleh diubah",
    },
    "id.indonesian.txt": {
        "url": "https://tanzil.net/trans/id.indonesian",
        "label": "Terjemahan Kementerian Agama RI (`id.indonesian` via Tanzil)",
        "license": "Non-komersial (aplikasi gratis tanpa iklan), atribusi Kemenag RI & Tanzil",
    },
    "quran-data.xml": {
        "url": "https://tanzil.net/res/text/metadata/quran-data.xml",
        "label": "Tanzil Quran Metadata v1.0 (surah, juz, halaman, sajdah)",
        "license": "CC BY 3.0 — ikut syarat Tanzil Project (tanzil.net)",
    },
}

# Rentang harakat, tanda baca, dan tanda waqaf Arab untuk normalisasi pencarian saja.
_ARABIC_DIACRITICS_RE = re.compile(
    r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]"
)
_ALIF_VARIANTS_RE = re.compile(r"[\u0622\u0623\u0625\u0671]")
_WHITESPACE_RE = re.compile(r"\s+")


def normalize_arabic_for_search(text: str) -> str:
    """Normalisasi teks Arab HANYA untuk kolom indeks pencarian FTS5."""
    cleaned = _ARABIC_DIACRITICS_RE.sub("", text)
    cleaned = _ALIF_VARIANTS_RE.sub("\u0627", cleaned)  # -> ا
    cleaned = cleaned.replace("\u0649", "\u064A")  # ى -> ي
    return _WHITESPACE_RE.sub(" ", cleaned).strip()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def download_sources(force: bool = False) -> None:
    SOURCES_DIR.mkdir(parents=True, exist_ok=True)
    for filename, spec in SOURCE_SPECS.items():
        dest = SOURCES_DIR / filename
        if dest.exists() and not force:
            print(f"[skip] {filename} sudah ada ({dest.stat().st_size} bytes)")
            continue
        print(f"[download] {spec['url']} -> {dest}")
        req = urllib.request.Request(
            spec["url"],
            headers={"User-Agent": "NuraniQuranBuilder/1.0 (+offline-quran-app)"},
        )
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = resp.read()
        dest.write_bytes(data)
        print(f"  unduh selesai: {len(data)} bytes")


def parse_metadata(path: Path) -> tuple[list[dict], list[dict], list[dict], dict[tuple[int, int], str]]:
    root = ET.parse(path).getroot()

    surahs = []
    for s in root.find("suras"):
        surahs.append(
            {
                "id": int(s.attrib["index"]),
                "ayah_count": int(s.attrib["ayas"]),
                "start": int(s.attrib["start"]),
                "name_arabic": s.attrib["name"],
                "name_latin": s.attrib["tname"],
                "meaning_en": s.attrib["ename"],
                "revelation_type": s.attrib["type"],
                "revelation_order": int(s.attrib["order"]),
            }
        )

    juzs = []
    for j in root.find("juzs"):
        juzs.append(
            {
                "id": int(j.attrib["index"]),
                "start_surah_id": int(j.attrib["sura"]),
                "start_ayah_number": int(j.attrib["aya"]),
            }
        )

    pages = []
    for p in root.find("pages"):
        pages.append(
            {
                "id": int(p.attrib["index"]),
                "start_surah_id": int(p.attrib["sura"]),
                "start_ayah_number": int(p.attrib["aya"]),
            }
        )

    sajdas: dict[tuple[int, int], str] = {}
    for sj in root.find("sajdas"):
        sajdas[(int(sj.attrib["sura"]), int(sj.attrib["aya"]))] = sj.attrib["type"]

    return surahs, juzs, pages, sajdas


def parse_uthmani_xml(path: Path) -> tuple[dict[int, str | None], dict[tuple[int, int], str]]:
    root = ET.parse(path).getroot()
    bismillah_by_surah: dict[int, str | None] = {}
    arabic_by_ref: dict[tuple[int, int], str] = {}

    for sura_el in root.findall("sura"):
        surah_id = int(sura_el.attrib["index"])
        bismillah_by_surah[surah_id] = None
        for aya_el in sura_el.findall("aya"):
            ayah_num = int(aya_el.attrib["index"])
            if ayah_num == 1 and "bismillah" in aya_el.attrib:
                bismillah_by_surah[surah_id] = aya_el.attrib["bismillah"]
            # Simpan teks Arab apa adanya tanpa modifikasi apa pun.
            arabic_by_ref[(surah_id, ayah_num)] = aya_el.attrib["text"]

    return bismillah_by_surah, arabic_by_ref


def parse_translation_txt(path: Path) -> dict[tuple[int, int], str]:
    translations: dict[tuple[int, int], str] = {}
    with path.open("r", encoding="utf-8") as f:
        for raw_line in f:
            line = raw_line.rstrip("\r\n")
            if not line or line.startswith("#"):
                continue
            parts = line.split("|", 2)
            if len(parts) != 3:
                raise ValueError(f"Format baris terjemahan tidak valid: {line!r}")
            surah_id = int(parts[0])
            ayah_num = int(parts[1])
            translations[(surah_id, ayah_num)] = parts[2]
    return translations


def build_database(
    surahs: list[dict],
    juzs: list[dict],
    pages: list[dict],
    sajdas: dict[tuple[int, int], str],
    bismillah_by_surah: dict[int, str | None],
    arabic_by_ref: dict[tuple[int, int], str],
    translations: dict[tuple[int, int], str],
    source_hashes: dict[str, str],
) -> None:
    if len(surahs) != 114:
        raise ValueError(f"Jumlah surah harus 114, didapat {len(surahs)}")
    if len(juzs) != 30:
        raise ValueError(f"Jumlah juz harus 30, didapat {len(juzs)}")
    if len(arabic_by_ref) != 6236:
        raise ValueError(f"Jumlah ayat Arab harus 6236, didapat {len(arabic_by_ref)}")
    if len(translations) != 6236:
        raise ValueError(f"Jumlah ayat terjemahan harus 6236, didapat {len(translations)}")

    # Pemetaan awal juz & halaman berdasarkan (surah_id, ayah_number).
    juz_starts = {(j["start_surah_id"], j["start_ayah_number"]): j["id"] for j in juzs}
    page_starts = {(p["start_surah_id"], p["start_ayah_number"]): p["id"] for p in pages}

    ASSETS_DATA_DIR.mkdir(parents=True, exist_ok=True)
    tmp_db = OUTPUT_DB.with_suffix(".db.tmp")
    if tmp_db.exists():
        tmp_db.unlink()

    con = sqlite3.connect(tmp_db)
    try:
        con.execute("PRAGMA journal_mode = DELETE;")
        con.execute("PRAGMA page_size = 4096;")
        con.execute("PRAGMA foreign_keys = ON;")
        con.execute("PRAGMA user_version = 1;")

        con.executescript(
            """
            CREATE TABLE meta (
                key TEXT PRIMARY KEY NOT NULL,
                value TEXT NOT NULL
            );

            CREATE TABLE surahs (
                id INTEGER PRIMARY KEY NOT NULL,
                name_arabic TEXT NOT NULL,
                name_latin TEXT NOT NULL,
                meaning_en TEXT NOT NULL,
                meaning_id TEXT,
                revelation_type TEXT NOT NULL,
                ayah_count INTEGER NOT NULL,
                revelation_order INTEGER NOT NULL,
                bismillah TEXT
            );

            CREATE TABLE juzs (
                id INTEGER PRIMARY KEY NOT NULL,
                start_surah_id INTEGER NOT NULL REFERENCES surahs(id),
                start_ayah_number INTEGER NOT NULL,
                end_surah_id INTEGER NOT NULL REFERENCES surahs(id),
                end_ayah_number INTEGER NOT NULL,
                ayah_count INTEGER NOT NULL
            );

            CREATE TABLE ayahs (
                id INTEGER PRIMARY KEY NOT NULL,
                surah_id INTEGER NOT NULL REFERENCES surahs(id),
                ayah_number INTEGER NOT NULL,
                juz_number INTEGER NOT NULL,
                page_number INTEGER NOT NULL,
                text_arabic TEXT NOT NULL,
                text_translation_id TEXT NOT NULL,
                text_transliteration TEXT,
                sajda_type TEXT,
                UNIQUE (surah_id, ayah_number)
            );

            CREATE INDEX idx_ayahs_surah_ayah ON ayahs (surah_id, ayah_number);
            CREATE INDEX idx_ayahs_juz ON ayahs (juz_number, surah_id, ayah_number);
            CREATE INDEX idx_ayahs_page ON ayahs (page_number, surah_id, ayah_number);

            CREATE VIRTUAL TABLE ayahs_fts USING fts5(
                surah_name_latin,
                text_arabic_normalized,
                text_translation_id,
                tokenize='unicode61 remove_diacritics 2'
            );
            """
        )

        # Masukkan surah
        for s in surahs:
            con.execute(
                """
                INSERT INTO surahs (
                    id, name_arabic, name_latin, meaning_en, meaning_id,
                    revelation_type, ayah_count, revelation_order, bismillah
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    s["id"],
                    s["name_arabic"],
                    s["name_latin"],
                    s["meaning_en"],
                    None,
                    s["revelation_type"],
                    s["ayah_count"],
                    s["revelation_order"],
                    bismillah_by_surah.get(s["id"]),
                ),
            )

        # Masukkan ayat & hitung batas akhir juz secara deterministik
        current_juz = 0
        current_page = 0
        global_ayah_id = 0
        juz_ayah_counts: dict[int, int] = {j["id"]: 0 for j in juzs}
        juz_last_ref: dict[int, tuple[int, int]] = {}

        for s in surahs:
            surah_id = s["id"]
            expected_count = s["ayah_count"]
            for ayah_num in range(1, expected_count + 1):
                ref = (surah_id, ayah_num)
                if ref not in arabic_by_ref:
                    raise ValueError(f"Ayat Arab tidak ditemukan untuk {surah_id}:{ayah_num}")
                if ref not in translations:
                    raise ValueError(f"Terjemahan tidak ditemukan untuk {surah_id}:{ayah_num}")

                if ref in juz_starts:
                    current_juz = juz_starts[ref]
                if ref in page_starts:
                    current_page = page_starts[ref]

                if current_juz < 1 or current_juz > 30:
                    raise ValueError(f"Juz tidak valid ({current_juz}) pada {ref}")
                if current_page < 1:
                    raise ValueError(f"Halaman tidak valid ({current_page}) pada {ref}")

                global_ayah_id += 1
                juz_ayah_counts[current_juz] += 1
                juz_last_ref[current_juz] = ref

                text_arabic = arabic_by_ref[ref]
                text_trans = translations[ref]
                sajda_type = sajdas.get(ref)

                con.execute(
                    """
                    INSERT INTO ayahs (
                        id, surah_id, ayah_number, juz_number, page_number,
                        text_arabic, text_translation_id, text_transliteration, sajda_type
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (
                        global_ayah_id,
                        surah_id,
                        ayah_num,
                        current_juz,
                        current_page,
                        text_arabic,
                        text_trans,
                        None,
                        sajda_type,
                    ),
                )

                con.execute(
                    """
                    INSERT INTO ayahs_fts (
                        rowid, surah_name_latin, text_arabic_normalized, text_translation_id
                    ) VALUES (?, ?, ?, ?)
                    """,
                    (
                        global_ayah_id,
                        s["name_latin"],
                        normalize_arabic_for_search(text_arabic),
                        text_trans,
                    ),
                )

        if global_ayah_id != 6236:
            raise ValueError(f"Total ayat tidak cocok: {global_ayah_id} != 6236")

        for j in juzs:
            j_id = j["id"]
            end_surah, end_ayah = juz_last_ref[j_id]
            con.execute(
                """
                INSERT INTO juzs (
                    id, start_surah_id, start_ayah_number,
                    end_surah_id, end_ayah_number, ayah_count
                ) VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    j_id,
                    j["start_surah_id"],
                    j["start_ayah_number"],
                    end_surah,
                    end_ayah,
                    juz_ayah_counts[j_id],
                ),
            )

        meta_rows = [
            ("schema_version", "1"),
            ("quran_source", "Tanzil Project (tanzil.net) — Uthmani v1.1"),
            ("translation_source", "Terjemahan Kementerian Agama RI (id.indonesian via tanzil.net)"),
            ("metadata_source", "Tanzil Quran Metadata v1.0"),
            ("total_surahs", "114"),
            ("total_ayahs", "6236"),
            ("total_juzs", "30"),
            ("sha256_quran_uthmani", source_hashes["quran-uthmani.xml"]),
            ("sha256_id_indonesian", source_hashes["id.indonesian.txt"]),
            ("sha256_quran_data", source_hashes["quran-data.xml"]),
        ]
        con.executemany("INSERT INTO meta (key, value) VALUES (?, ?)", meta_rows)

        # Optimalkan FTS5 dan ukuran file DB
        con.execute("INSERT INTO ayahs_fts(ayahs_fts) VALUES ('optimize');")
        con.commit()
        con.execute("VACUUM;")
        con.execute("ANALYZE;")
        con.commit()
    finally:
        con.close()

    tmp_db.replace(OUTPUT_DB)


def validate_database(db_path: Path) -> None:
    if not db_path.exists():
        raise FileNotFoundError(f"Database tidak ditemukan: {db_path}")

    con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
    try:
        surah_count = con.execute("SELECT COUNT(*) FROM surahs").fetchone()[0]
        ayah_count = con.execute("SELECT COUNT(*) FROM ayahs").fetchone()[0]
        juz_count = con.execute("SELECT COUNT(*) FROM juzs").fetchone()[0]
        fts_count = con.execute("SELECT COUNT(*) FROM ayahs_fts").fetchone()[0]

        assert surah_count == 114, f"Expected 114 surahs, got {surah_count}"
        assert ayah_count == 6236, f"Expected 6236 ayahs, got {ayah_count}"
        assert juz_count == 30, f"Expected 30 juzs, got {juz_count}"
        assert fts_count == 6236, f"Expected 6236 FTS rows, got {fts_count}"

        mismatches = con.execute(
            """
            SELECT s.id, s.ayah_count, COUNT(a.id)
            FROM surahs s
            LEFT JOIN ayahs a ON a.surah_id = s.id
            GROUP BY s.id
            HAVING s.ayah_count != COUNT(a.id)
            """
        ).fetchall()
        assert not mismatches, f"Surah ayah count mismatch: {mismatches}"

        juz_total = con.execute("SELECT SUM(ayah_count) FROM juzs").fetchone()[0]
        assert juz_total == 6236, f"Sum of juz ayah counts != 6236: {juz_total}"

        # Verifikasi aturan basmalah: surah 1 & 9 null, 112 surah lainnya non-null
        bismillah_count = con.execute(
            "SELECT COUNT(*) FROM surahs WHERE bismillah IS NOT NULL"
        ).fetchone()[0]
        assert bismillah_count == 112, f"Expected 112 surahs with bismillah header, got {bismillah_count}"
        bismillah_1_9 = con.execute(
            "SELECT COUNT(*) FROM surahs WHERE id IN (1, 9) AND bismillah IS NOT NULL"
        ).fetchone()[0]
        assert bismillah_1_9 == 0, "Surah 1 and 9 must not have separate bismillah header"

        # Uji cepat FTS5: terjemahan Indonesia, nama surah, dan Arab tanpa harakat
        id_hits = con.execute(
            "SELECT COUNT(*) FROM ayahs_fts WHERE ayahs_fts MATCH 'text_translation_id:kursi'"
        ).fetchone()[0]
        assert id_hits >= 1, "FTS5 Indonesian translation search failed"

        ar_hits = con.execute(
            "SELECT COUNT(*) FROM ayahs_fts WHERE ayahs_fts MATCH 'text_arabic_normalized:الحمد'"
        ).fetchone()[0]
        assert ar_hits >= 1, "FTS5 normalized Arabic search failed"

        surah_hits = con.execute(
            "SELECT COUNT(*) FROM ayahs_fts WHERE ayahs_fts MATCH 'surah_name_latin:Faatiha'"
        ).fetchone()[0]
        assert surah_hits == 7, f"Expected 7 hits for Al-Faatiha, got {surah_hits}"
    finally:
        con.close()


def write_sources_md(source_hashes: dict[str, str], db_hash: str) -> None:
    content = f"""# Sumber Data & Checksum (Nurani)

Dokumen ini mencatat sumber resmi, lisensi, dan hash SHA-256 setiap file data di `assets/data/` serta file mentah pembangunnya.
Semua teks keagamaan hanya boleh berasal dari file sumber yang tercatat di sini — bukan buatan AI.
Test otomatis akan **gagal** jika checksum berubah tanpa pembaruan catatan di file ini.

## Database Al-Quran (`assets/data/quran.db`)

| File | Status | Sumber | Lisensi / Syarat | SHA-256 |
| --- | --- | --- | --- | --- |
| `assets/data/quran.db` | Terbangun (`tool/build_quran_db.py`) | Gabungan 3 sumber Tanzil di bawah (114 surah, 6.236 ayat, 30 juz, FTS5) | Non-komersial, atribusi Tanzil & Kemenag RI | `{db_hash}` |
| `tool/sources/quran-uthmani.xml` | Terverifikasi | {SOURCE_SPECS['quran-uthmani.xml']['label']} (`{SOURCE_SPECS['quran-uthmani.xml']['url']}`) | {SOURCE_SPECS['quran-uthmani.xml']['license']} | `{source_hashes['quran-uthmani.xml']}` |
| `tool/sources/id.indonesian.txt` | Terverifikasi | {SOURCE_SPECS['id.indonesian.txt']['label']} (`{SOURCE_SPECS['id.indonesian.txt']['url']}`) | {SOURCE_SPECS['id.indonesian.txt']['license']} | `{source_hashes['id.indonesian.txt']}` |
| `tool/sources/quran-data.xml` | Terverifikasi | {SOURCE_SPECS['quran-data.xml']['label']} (`{SOURCE_SPECS['quran-data.xml']['url']}`) | {SOURCE_SPECS['quran-data.xml']['license']} | `{source_hashes['quran-data.xml']}` |

## Font & Aset Lain

| File | Status | Sumber | Lisensi / Syarat | SHA-256 |
| --- | --- | --- | --- | --- |
| `assets/fonts/AmiriQuran-Regular.ttf` | Terverifikasi (0 glyph hilang untuk 6.236 ayat) | Amiri Quran (`github.com/google/fonts/tree/main/ofl/amiriquran`, oleh Khaled Hosny / Alif Type) | SIL Open Font License 1.1 (`assets/fonts/OFL-AmiriQuran.txt`) | `e2a47644762d16bdfb6d33e0d8db8c6ff30beae84150ef5a705316bbd829455c` |
| `assets/data/tahlil.json` | DATA BELUM DIISI (disusun manusia, M7) | Master LPMQ / buku Yasin-Tahlil bertanda tashih | Cek izin LPMQ | `-` |
| `assets/data/doa.json` | DATA BELUM DIISI (disusun manusia, M7) | Kitab rujukan (Hisnul Muslim, Al-Adzkar) dengan rujukan hadits | Wajib `source` dan `reviewed_by` | `-` |
| `assets/data/ramadhan_doa.json` | DATA BELUM DIISI (disusun manusia, M5b) | Kitab rujukan hadits & fiqih puasa (niat puasa, doa berbuka, Lailatul Qadar) | Wajib `source` dan `reviewed_by` | `-` |
| `assets/data/cities.json` | Terverifikasi (62 kota/kabupaten, 38 provinsi + 10 kota uji PRD) | Koordinat geografis publik ibu kota provinsi & kota utama Indonesia (WIB/WITA/WIT) | Data geografis publik | `7a7e6016459f66c96159182ac051cc5d76df6124f00497b78af6cc3f626c7347` |
"""
    SOURCES_MD.write_text(content, encoding="utf-8")


def parse_recorded_checksums(sources_md: Path) -> dict[str, str]:
    recorded: dict[str, str] = {}
    pattern = re.compile(r"^\|\s*`([^`]+)`\s*\|.*\|\s*`([0-9a-f]{64})`\s*\|$")
    for line in sources_md.read_text(encoding="utf-8").splitlines():
        m = pattern.match(line.strip())
        if m:
            recorded[m.group(1)] = m.group(2)
    return recorded


def verify_checksums_against_sources_md() -> None:
    recorded = parse_recorded_checksums(SOURCES_MD)
    if "assets/data/quran.db" not in recorded:
        raise ValueError("Checksum assets/data/quran.db tidak ditemukan di SOURCES.md")

    actual_db_hash = sha256_file(OUTPUT_DB)
    expected_db_hash = recorded["assets/data/quran.db"]
    if actual_db_hash != expected_db_hash:
        raise ValueError(
            f"Checksum assets/data/quran.db berubah tanpa catatan!\n"
            f"  Tercatat : {expected_db_hash}\n"
            f"  Aktual   : {actual_db_hash}"
        )

    if not OUTPUT_DB_SHA256.exists():
        raise ValueError(f"File marker checksum tidak ditemukan: {OUTPUT_DB_SHA256}")
    marker_hash = OUTPUT_DB_SHA256.read_text(encoding="utf-8").strip()
    if marker_hash != actual_db_hash:
        raise ValueError(
            f"Marker assets/data/quran.db.sha256 tidak cocok dengan quran.db!\n"
            f"  Marker : {marker_hash}\n"
            f"  Aktual : {actual_db_hash}"
        )

    for filename in SOURCE_SPECS:
        local_file = SOURCES_DIR / filename
        key = f"tool/sources/{filename}"
        if local_file.exists():
            actual = sha256_file(local_file)
            expected = recorded.get(key)
            if actual != expected:
                raise ValueError(
                    f"Checksum {key} berubah tanpa catatan!\n"
                    f"  Tercatat : {expected}\n"
                    f"  Aktual   : {actual}"
                )


def main() -> int:
    parser = argparse.ArgumentParser(description="Build & validasi assets/data/quran.db")
    parser.add_argument(
        "--download",
        action="store_true",
        help="Unduh file sumber dari Tanzil jika belum ada di tool/sources/",
    )
    parser.add_argument(
        "--force-download",
        action="store_true",
        help="Unduh ulang seluruh file sumber dari Tanzil",
    )
    parser.add_argument(
        "--update-sources-md",
        action="store_true",
        help="Tulis ulang checksum SHA-256 ke assets/data/SOURCES.md",
    )
    parser.add_argument(
        "--verify-only",
        action="store_true",
        help="Hanya verifikasi assets/data/quran.db dan checksum terhadap SOURCES.md",
    )
    args = parser.parse_args()

    if args.verify_only:
        validate_database(OUTPUT_DB)
        verify_checksums_against_sources_md()
        print("[OK] Validasi quran.db & checksum SOURCES.md lulus.")
        return 0

    if args.download or args.force_download:
        download_sources(force=args.force_download)

    for filename in SOURCE_SPECS:
        path = SOURCES_DIR / filename
        if not path.exists():
            print(
                f"File sumber tidak ditemukan: {path}. Jalankan dengan --download.",
                file=sys.stderr,
            )
            return 1

    source_hashes = {
        filename: sha256_file(SOURCES_DIR / filename) for filename in SOURCE_SPECS
    }

    surahs, juzs, pages, sajdas = parse_metadata(SOURCES_DIR / "quran-data.xml")
    bismillah_by_surah, arabic_by_ref = parse_uthmani_xml(
        SOURCES_DIR / "quran-uthmani.xml"
    )
    translations = parse_translation_txt(SOURCES_DIR / "id.indonesian.txt")

    build_database(
        surahs=surahs,
        juzs=juzs,
        pages=pages,
        sajdas=sajdas,
        bismillah_by_surah=bismillah_by_surah,
        arabic_by_ref=arabic_by_ref,
        translations=translations,
        source_hashes=source_hashes,
    )
    validate_database(OUTPUT_DB)
    db_hash = sha256_file(OUTPUT_DB)
    OUTPUT_DB_SHA256.write_text(f"{db_hash}\n", encoding="utf-8")

    if args.update_sources_md:
        write_sources_md(source_hashes, db_hash)
        print(f"[updated] {SOURCES_MD}")
    else:
        verify_checksums_against_sources_md()

    size_mb = OUTPUT_DB.stat().st_size / (1024 * 1024)
    print(f"[OK] assets/data/quran.db selesai ({size_mb:.2f} MB, SHA-256: {db_hash})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
