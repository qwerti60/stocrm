#!/usr/bin/env bash
# App Store 6.7" (1290×2796). Исходники: screenshots/*.png с телефона.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/screenshots"
OUT="$ROOT/screenshots/codemagic/ios-6.7"
W=1290
H=2796

mkdir -p "$OUT"
shopt -s nullglob
count=0
for f in "$SRC"/*.png; do
  base="$(basename "$f")"
  case "$base" in
    codemagic*) continue ;;
  esac
  case "$f" in
    "$OUT"/*) continue ;;
  esac
  # Размер 6.7" для App Store Connect (лёгкое ~2% по пропорции к 485×1024).
  sips -z "$H" "$W" "$f" --out "$OUT/$base" >/dev/null
  count=$((count + 1))
done

cat > "$ROOT/screenshots/codemagic/README.txt" <<EOF
Скриншоты для App Store Connect (iPhone 6.7", ${W}×${H} px).

Папка ios-6.7/ — загрузить в ASC → App Store → Screenshots → 6.7" Display.

Порядок для листинга (см. docs/store.html):
  00-shorts, 01-auth, 02-home, 03-garage, 04-book, 08-branches, 07-chat, 06-profile

Пересборка локально:
  bash scripts/build_codemagic_screenshots.sh

Codemagic workflow «Store screenshots» копирует эту папку в артефакты сборки.
Сгенерировано: $(date -u +"%Y-%m-%d %H:%M UTC")
Файлов: $count
EOF

echo "OK: $count → $OUT"