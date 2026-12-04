#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к рантайму Linux}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$swiftc" && -x "$fum" ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -c '{id,"операция":("FoundationEssentials.UUID."+.key),"аргументы":.args}' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map({id,"результат":.result})' "$out/примеры.jsonl" > "$out/ожидание.json"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
  jq -csS 'map(del(."процесс"))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done

printf '%s\n' '{"id":"uuid","операция":"каталог-функций","аргументы":{"префикс":"FoundationEssentials.UUID.","эффекты":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -e '."результат" | fromjson | ."функции" |
    length == 8 and all(.[]; ."эффекты"."чистота" == "чистая" and
      ."эффекты"."вводВывод" == "нет" and ."эффекты"."основание" == "явное-значение-UUID")' >/dev/null
wc -l < "$out/вход.jsonl"
