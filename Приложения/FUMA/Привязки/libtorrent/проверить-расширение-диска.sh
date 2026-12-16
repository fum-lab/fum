#!/bin/bash
set -euo pipefail
# Отдельные Git и копии дисков. Аргументы — стенд истории, два комплекта и каталог сборки.
check=${1:?Исполняемая проверка истории цикла}
old=${2:?Исходный комплект}
current=${3:?Расширенный комплект}
out=$(mktemp -d "${4:?Каталог сборки}/history.XXXXXXXX")
git -C "$out" init -q --bare base.git
for src in "$old" "$current"; do
    key=$("$check" "$out/base.git" event "$src/исправление-диск.Image" "$src/occupied.raw" "$src/choice.fuma" "$src/repaired.raw")
    "$check" "$out/base.git" replay "$key" "$current/vz"
done
bytes=$(wc -c < "$current/occupied.raw")
[[ $(wc -c < "$old/occupied.raw") -eq 1048576 && $bytes -gt 1048576 ]]
cp "$current/occupied.raw" "$out/short.raw"
truncate -s "$((bytes - 1))" "$out/short.raw"
code=0
"$check" "$out/base.git" event "$current/исправление-диск.Image" "$out/short.raw" "$current/choice.fuma" "$out/short.raw" || code=$?
[[ $code == 42 ]]
echo 'Оба события воспроизведены своим кодом. Неполная страница отклонена.'
