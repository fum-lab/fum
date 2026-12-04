#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к исполняемому FUMA}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$swiftc" && -x "$fum" ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/даты.jq" > "$out/примеры.jsonl"
jq -c 'del(."результат")' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map({id, "результат"})' "$out/примеры.jsonl" > "$out/ожидание.json"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
  jq -csS 'map(del(."процесс"))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done

# Узкие префиксы сохраняют проверку независимо от размера страницы каталога.
jq -cs 'map(."операция") | unique[]' "$out/вход.jsonl" |
  jq -c '{id:., "операция":"каталог-функций","аргументы":{"префикс":.,"эффекты":"да"}}' > "$out/запросы.jsonl"
printf '%s\n' '{"id":"clock","операция":"каталог-функций","аргументы":{"префикс":"Foundation.Date.init()","эффекты":"да"}}' >> "$out/запросы.jsonl"
"$fum" --поток-нативных-вызовов < "$out/запросы.jsonl" |
  jq -se '
    length == 9 and all(.[]; . as $row |
      (."результат" | fromjson | ."функции") as $functions |
      ($functions|length) == 1 and
      ($functions[0] | if $row.id == "clock" then
         ."операция" == "Foundation.Date.init()" and ."эффекты"."вводВывод" == "чтение-часов"
       else
         ."операция" == $row.id and ."эффекты"."чистота" == "чистая" and
         ."эффекты"."вводВывод" == "нет" and ."эффекты"."основание" == "явный-интервал-Date"
       end))' >/dev/null
wc -l < "$out/вход.jsonl"
