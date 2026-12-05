#!/bin/bash
set -euo pipefail
fum=${1:?Нужен исполняемый файл FUMA}
shift
family=${1:?Нужно семейство IndexSet, CharacterSet или Decimal}
shift
dir=$(dirname "$0")
case "$family" in
    IndexSet) fixture="$dir/Индексы"; value=значение-множества-индексов; mutation=изменение-множества-индексов ;;
    CharacterSet) fixture="$dir/Наборы-символов"; value=значение-набора-символов; mutation=изменение-набора-символов ;;
    Decimal) fixture="$dir/Десятичные"; value=десятичное-значение; mutation=изменение-десятичного ;;
    *) exit 2 ;;
esac
prefix="Foundation.$family."
keys=$(jq -ces 'map(.["операция"]) | unique' "$fixture/проверка.jsonl")
jq -cn --arg prefix "$prefix" --argjson keys "$keys" 'range(0; $keys | length; 32) | tostring |
  {"id": ., "операция":"каталог-функций",
   "аргументы":{"префикс":$prefix,"начало":.,"эффекты":"да"}}' |
  "$@" "$fum" --поток-нативных-вызовов |
  jq -es --argjson keys "$keys" --arg value "$value" --arg mutation "$mutation" '
    map(.["результат"] | fromjson) as $pages |
    all($pages[]; .["всего"] == ($keys | length)) and
    ($pages | map(.["функции"][]) | (map(.["операция"]) | sort) == $keys and
      all(.[]; .["эффекты"] as $effect |
        if .["операция"] == "Foundation.IndexSet.hashValue(IndexSet)" then
          $effect == {"чистота":"нечистая","вводВывод":"чтение-состояния-процесса",
            "состояние":"нет","основание":"хеш-множества-индексов"}
        elif .["операция"] == "Foundation.Decimal.description(Decimal)" then
          $effect == {"чистота":"неизвестно","вводВывод":"неизвестно",
            "состояние":"неизвестно","основание":"нет-проверенного-правила"}
        elif .["операция"] | endswith(" mutating") then
          $effect == {"чистота":"нечистая","вводВывод":"нет",
            "состояние":"изменение-первого-аргумента","основание":$mutation}
        else
          $effect == {"чистота":"чистая","вводВывод":"нет","состояние":"нет","основание":$value}
        end))' > /dev/null
