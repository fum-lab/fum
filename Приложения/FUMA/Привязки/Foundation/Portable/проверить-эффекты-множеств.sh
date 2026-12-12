#!/bin/bash
set -euo pipefail
fum=${1:?Нужен исполняемый файл FUMA}
shift
family=${1:?Нужно семейство IndexSet, CharacterSet, Decimal или IndexPath}
shift
exact=false
if [[ ${1:-} == --по-сигнатурам ]]; then exact=true; shift; fi
dir=$(dirname "$0")
case "$family" in
    IndexSet) fixture="$dir/Индексы"; value=значение-множества-индексов; mutation=изменение-множества-индексов ;;
    CharacterSet) fixture="$dir/Наборы-символов"; value=значение-набора-символов; mutation=изменение-набора-символов ;;
    Decimal) fixture="$dir/Десятичные"; value=десятичное-значение; mutation=изменение-десятичного ;;
    IndexPath) fixture="$dir/Пути-индексов"; value=значение-пути-индексов; mutation=изменение-пути-индексов ;;
    *) exit 2 ;;
esac
prefix="Foundation.$family."
keys=$(jq -ces 'map(.["операция"]) | unique' "$fixture/проверка.jsonl")
jq -cn --arg prefix "$prefix" --argjson keys "$keys" --argjson exact "$exact" '
  (if $exact then $keys[] else range(0; $keys | length; 32) | tostring end) |
  {"id": ., "операция":"каталог-функций",
   "аргументы":{"префикс":(if $exact then . else $prefix end),"начало":(if $exact then "0" else . end),"эффекты":"да"}}' |
  "$@" "$fum" --поток-нативных-вызовов |
  jq -es --argjson keys "$keys" --argjson exact "$exact" --arg value "$value" --arg mutation "$mutation" '
    map(.["результат"] | fromjson) as $pages |
    (if $exact then
      ($pages | length) == ($keys | length) and
      all(range(0; $keys | length); . as $i | $pages[$i]["функции"][0]["операция"] == $keys[$i])
    else all($pages[]; .["всего"] == ($keys | length)) end) and
    ($pages | map(if $exact then .["функции"][0] else .["функции"][] end) | (map(.["операция"]) | sort) == $keys and
      all(.[]; .["эффекты"] as $effect |
        if .["операция"] == "Foundation.IndexSet.hashValue(IndexSet)" then
          $effect == {"чистота":"нечистая","вводВывод":"чтение-состояния-процесса",
            "состояние":"нет","основание":"хеш-множества-индексов"}
        elif .["операция"] == "Foundation.IndexPath.hashValue(IndexPath)" then
          $effect == {"чистота":"нечистая","вводВывод":"чтение-состояния-процесса",
            "состояние":"нет","основание":"хеш-пути-индексов"}
        elif .["операция"] == "Foundation.IndexPath.shuffle(IndexPath) mutating" then
          $effect == {"чистота":"нечистая","вводВывод":"чтение-системной-случайности",
            "состояние":"изменение-первого-аргумента","основание":"перемешивание-пути-индексов"}
        elif .["операция"] | endswith(" mutating") then
          $effect == {"чистота":"нечистая","вводВывод":"нет",
            "состояние":"изменение-первого-аргумента","основание":$mutation}
        else
          $effect == {"чистота":"чистая","вводВывод":"нет","состояние":"нет","основание":$value}
        end))' > /dev/null
