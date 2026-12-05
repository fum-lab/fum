#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
runtime=${2:?Укажите каталог исходников или исполняемый рантайм}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && "$swiftc" == /* && -x "$swiftc" ]]
[[ -d "$runtime" || ( -f "$runtime" && -x "$runtime" ) ]]
target=$("$swiftc" -print-target-info | jq -er '.target.triple')
case "$target" in
  aarch64-unknown-linux-gnu) availability=null ;;
  arm64-apple-macosx*) [[ -f "$runtime" ]] || exit 2; availability='"15.0"' ;;
  *) exit 2 ;;
esac
dir=$(cd "$(dirname "$0")" && pwd)
if [[ -d "$runtime" ]]; then
  expected=$(awk '$2 == "Общие.swift" { print $1 }' "$dir/SHA256SUMS")
  actual=$(sha256sum "$runtime/Общие.swift")
  [[ "${actual%% *}" == "$expected" ]]
fi
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -sS 'map(select(.["штатныйКортеж"] != true and .["операция"] != "освободить-значение") | .["операция"]) | unique' "$out/примеры.jsonl" | cmp "$dir/ключи.json" -
jq -c 'del(.["результат"], .["ошибка"], .["сбой"], .["штатныйКортеж"])' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(.["операция"], .["аргументы"], .["штатныйКортеж"]))' "$out/примеры.jsonl" > "$out/ожидание.json"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
fum=$runtime
if [[ -d "$runtime" ]]; then
  fum="$out/fum"
  "$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE \
    -D FUMA_CHECKED_INTEGERS "$runtime/"*.swift -o "$fum"
fi
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" "${flags[@]}" "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
    jq -csS 'map(del(.["процесс"]))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done
printf '%s\n' '{"id":"magnitude","операция":"каталог-функций","аргументы":{"префикс":"Swift.Int128.magnitude(Int128)","эффекты":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -e --argjson availability "$availability" '."результат" | fromjson | ."функции" |
    length == 1 and .[0]."возвращает" == "UInt128" and .[0]."начинаяСMacOS" == $availability and
    .[0]."эффекты"."основание" == "целое-фиксированной-разрядности"' >/dev/null
jq -c '.[] | select(endswith(" mutating")) |
  {id:., "операция":"каталог-функций","аргументы":{"префикс":.,"эффекты":"да"}}' \
  "$dir/ключи.json" > "$out/запросы-эффектов.jsonl"
"$fum" --поток-нативных-вызовов < "$out/запросы-эффектов.jsonl" > "$out/эффекты.jsonl"
jq -es --slurpfile requests "$out/запросы-эффектов.jsonl" '
  length == 180 and map(.id) == ($requests | map(.id)) and
  all(.[]; .id as $key | (."результат" | fromjson | ."функции") |
    length == 1 and (.[0] |
      ."операция" == $key and ."возвращает" == "Void" and
      ."эффекты"."чистота" == "нечистая" and
      ."эффекты"."вводВывод" == "нет" and
      ."эффекты"."состояние" == "изменение-первого-аргумента"))
' "$out/эффекты.jsonl" >/dev/null
wc -l < "$out/вход.jsonl"
