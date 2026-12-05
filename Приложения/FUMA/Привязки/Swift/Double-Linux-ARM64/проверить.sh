#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к рантайму Linux}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$swiftc" && -x "$fum" ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -se 'length > 0 and length == (map(.id) | unique | length)' "$out/примеры.jsonl" >/dev/null
jq -c 'del(.["результат"], .["ошибка"])' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(.["операция"], .["аргументы"]))' "$out/примеры.jsonl" > "$out/ожидание.json"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
  jq -csS 'map(del(.["процесс"]))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done
jq -sc 'unique_by(.["операция"])[] | {id,"операция":"каталог-функций","аргументы":{"префикс":.["операция"],"эффекты":"да"}}' \
  "$out/примеры.jsonl" |
  "$fum" --поток-нативных-вызовов > "$out/каталог.jsonl"
jq -es --slurpfile cases "$out/примеры.jsonl" '
  map({id,functions:(.["результат"] | fromjson | .["функции"])}) as $actual |
  ($cases | unique_by(.["операция"])) as $operations |
  ($actual | map(.id)) == ($operations | map(.id)) and
  all(range(0; $operations | length); . as $i |
    ($operations[$i]["операция"] | split(".")[1]) as $type |
    ($operations[$i]["операция"] | endswith(" mutating")) as $mutating |
    (if $mutating then "Void" elif $operations[$i]["результат"] == "true" or $operations[$i]["результат"] == "false" then "Bool" else $type end) as $result |
    (if $mutating then "изменение-вещественного" elif $type == "FloatingPointRoundingRule" then "явное-правило-округления" else "скалярная-арифметика-" + $type end) as $basis |
    $actual[$i].functions | length == 1 and (
    .[0] | .["операция"] == $operations[$i]["операция"] and
      .["возвращает"] == $result and
      (.["требуетСохранения"] != true) and
      .["эффекты"]["основание"] == $basis and
      .["эффекты"]["вводВывод"] == "нет" and
      (if $mutating then .["ссылки"] == [1] and .["эффекты"]["чистота"] == "нечистая"
         and .["эффекты"]["состояние"] == "изменение-первого-аргумента"
       else .["эффекты"]["чистота"] == "чистая" end)))
' "$out/каталог.jsonl" >/dev/null
wc -l < "$out/вход.jsonl"
