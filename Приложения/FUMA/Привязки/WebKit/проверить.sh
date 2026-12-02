#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
base=Приложения/FUMA/Привязки
libs="$base/Библиотеки"
dir="$base/WebKit"
target=arm64-apple-macos27.3
work=".fum-sdk/$target/webkit"
mkdir -p "$work"
(cd "$libs" && shasum -a256 -c SHA256SUMS >/dev/null)
for module in Swift WebKit; do
  sources=(Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиAPI.swift)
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
input="$dir/проверка.jsonl"
"$fum" --перевести-вызовы-в-swift < "$input" | cmp "$dir/перевод.swift" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -target arm64-apple-macos14.0 -module-cache-path "$work/cache" "$dir/перевод.swift" -o "$work/перевод"
"$fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ожидание.jsonl" -
"$work/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ожидание.jsonl" -
echo "Swift и WebKit 8/8"
