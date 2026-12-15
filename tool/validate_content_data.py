#!/usr/bin/env python3
"""Validator otomatis file konten keagamaan JSON (ramadhan_doa.json, doa.json, tahlil.json).

Sesuai aturan PRD: build GAGAL jika ada entri doa/niat/tahlil yang tidak
memiliki kolom `source` (rujukan kitab/hadits) dan `reviewed_by` (nama pemeriksa).
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
ASSETS_DATA_DIR = ROOT_DIR / "assets" / "data"

CONTENT_FILES = [
    "ramadhan_doa.json",
    "doa.json",
    "tahlil.json",
]


def validate_file(path: Path) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError(f"{path.name}: root JSON harus berupa objek")

    items = data.get("items", data.get("sections", []))
    if not isinstance(items, list):
        raise ValueError(f"{path.name}: daftar entri harus berupa array")

    for idx, entry in enumerate(items):
        if not isinstance(entry, dict):
            raise ValueError(f"{path.name}[{idx}]: entri harus berupa objek")
        source = str(entry.get("source", "")).strip()
        reviewed_by = str(entry.get("reviewed_by", "")).strip()
        if not source:
            raise ValueError(
                f"{path.name}[{idx}] (id={entry.get('id')}): wajib memiliki kolom 'source' yang tidak kosong"
            )
        if not reviewed_by:
            raise ValueError(
                f"{path.name}[{idx}] (id={entry.get('id')}): wajib memiliki kolom 'reviewed_by' yang tidak kosong"
            )
        quran_refs = entry.get("quran_refs", [])
        if quran_refs is not None:
            if not isinstance(quran_refs, list):
                raise ValueError(f"{path.name}[{idx}]: 'quran_refs' harus berupa array")
            for ref in quran_refs:
                surah = int(ref["surah"])
                start_ayah = int(ref["start_ayah"])
                end_ayah = int(ref.get("end_ayah", start_ayah))
                if not (1 <= surah <= 114) or start_ayah < 1 or end_ayah < start_ayah:
                    raise ValueError(
                        f"{path.name}[{idx}]: rujukan quran_refs tidak valid: {ref}"
                    )


def main() -> int:
    checked = 0
    for filename in CONTENT_FILES:
        path = ASSETS_DATA_DIR / filename
        if not path.exists():
            continue
        validate_file(path)
        checked += 1
    print(f"[OK] Validasi konten keagamaan JSON lulus ({checked} file diperiksa).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
