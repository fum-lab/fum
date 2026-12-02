#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
base=Приложения/FUMA/Привязки
libs="$base/Библиотеки"
target=arm64-apple-macos27.3
(cd "$libs" && shasum -a256 -c SHA256SUMS >/dev/null)
for module in Swift WebKit; do
  sources=(Приложения/FUMA/macOS/Sources/ИсполнениеОператора/{ПривязкиAPI,КортежиSwift,ДиапазоныТекста}.swift)
  while read -r file; do
    if [[ $file == "$module/"* ]]; then sources+=("$libs/$file"); fi
  done < "$libs/цели/$target.txt"
  test "${#sources[@]}" -gt 1
  expected=$(awk -F'"' -v p="$module." '/^        добавить/ && index($2,p)==1 {print $2}' "${sources[@]}" | sort -u)
  total=$(printf '%s\n' "$expected" | wc -l | tr -d ' ')
  jq -nc --arg p "$module." --argjson n "$total" '
    range(0;$n;32) | {id:tostring, "операция":"каталог-функций","аргументы":{"префикс":$p,"начало":tostring}}' |
    "$fum" --поток-нативных-вызовов |
    jq -er --argjson n "$total" '."результат"|fromjson|if ."всего"!=$n then error("охват") else ."функции"[] ."операция" end' |
    sort | cmp <(printf '%s\n' "$expected") -
  echo "$module $total"
done
exec bash "$base/проверить-перевод.sh" "$fum" WebKit
