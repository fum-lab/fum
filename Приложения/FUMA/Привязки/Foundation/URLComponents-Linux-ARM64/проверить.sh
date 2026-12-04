#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к рантайму Linux}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$swiftc" && -x "$fum" ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -c 'del(."результат",."ошибка",."сбой")' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(."операция",."аргументы"))' "$out/примеры.jsonl" > "$out/ожидание.json"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
  jq -csS 'map(del(."процесс"))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done

printf '%s\n' '{"id":"url-components","операция":"каталог-функций","аргументы":{"префикс":"FoundationEssentials.URLComponents.","эффекты":"да","отказы":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -e '."результат" | fromjson | ."функции" |
    def local: ."эффекты"."вводВывод" == "нет";
    (map(select(."операция"|endswith(" set")|not)) |
      length == 20 and all(.[]; local and ."эффекты"."чистота" == "чистая" and
        ."эффекты"."основание" == "явные-компоненты-URL")) and
    (map(select(."операция"|endswith(" set"))) |
      length == 8 and all(.[]; local and ."эффекты"."состояние" == "изменение-первого-аргумента") and
      (map(select(."операция"|contains(".scheme("))) | .[0]."отказы".EINVAL == "неверная-схема-URL") and
      (map(select(."операция"|contains(".port("))) | .[0]."отказы".ERANGE == "отрицательный-порт-URL"))' >/dev/null
wc -l < "$out/вход.jsonl"
