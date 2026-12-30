#!/usr/bin/env bash
# Собирает публичные PDF (RU и EN) из index.html через headless Chrome
# и проверяет, что на странице и в PDF нет телефона и почты.
set -euo pipefail
cd "$(dirname "$0")"

for lang in ru en; do
  google-chrome --headless=new --disable-gpu --no-pdf-header-footer \
    --virtual-time-budget=10000 \
    --print-to-pdf="Igor_Marchenko_DevOps_CV_${lang^^}.pdf" \
    "file://$PWD/index.html?lang=${lang}&theme=light" 2>/dev/null
  echo "${lang}: $(pdfinfo "Igor_Marchenko_DevOps_CV_${lang^^}.pdf" | awk '/^Pages/{print $2}') стр."
done

# Защита от утечки контактов: телефон, почта, mailto, t.me
leak='(\+7[ 0-9()-]{9,}|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}|mailto:|t\.me/)'
fail=0
if grep -Eq "$leak" index.html; then echo "УТЕЧКА в index.html:"; grep -Eon "$leak" index.html; fail=1; fi
for f in Igor_Marchenko_DevOps_CV_*.pdf; do
  if pdftotext "$f" - | grep -Eq "$leak"; then echo "УТЕЧКА в $f"; fail=1; fi
done
[ "$fail" = 0 ] && echo "Контактов на странице и в PDF нет."
exit "$fail"
