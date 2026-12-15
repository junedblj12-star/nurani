#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Verifying quran.db and SOURCES.md checksums..."
python3 tool/build_quran_db.py --verify-only

echo "==> Validating religious JSON content files (source & reviewed_by)..."
python3 tool/validate_content_data.py

echo "==> Running Cloudflare Worker backend tests..."
node --test backend/test/worker.test.mjs

echo "==> Generating l10n..."
flutter gen-l10n

echo "==> Running flutter analyze..."
flutter analyze

echo "==> Running flutter test..."
flutter test

echo "==> Local CI passed!"
