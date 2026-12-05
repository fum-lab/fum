#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к исполняемому FUMA}
out=${3:?Укажите новый каталог результата}
[[ ( $# == 3 || $# == 4 ) && -x "$swiftc" && -x "$fum" ]]
extra=${4:-}
expected_keys=8
if [[ -n "$extra" ]]; then
  [[ -f "$extra" ]]
  expected_keys=36
fi
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
if [[ -n "$extra" ]]; then
  {
    jq -cn -f "$dir/даты.jq" |
      jq -c '."операция" |= sub("^Foundation[.]"; "FoundationEssentials.")'
    jq -cn -f "$extra" |
      jq -c '{id,"операция":("FoundationEssentials."+ (if (.key|startswith("DateInterval.")) then .key else "Date."+.key end)),"аргументы":.args} +
        (if has("result") then {"результат":.result} else {"ошибка":.error,"сбой":.failure} end)'
  } > "$out/примеры.jsonl"
else
  jq -cn -f "$dir/даты.jq" > "$out/примеры.jsonl"
fi
jq -c 'del(."результат", ."ошибка", ."сбой")' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(."операция", ."аргументы"))' "$out/примеры.jsonl" > "$out/ожидание.json"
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
  jq -c '{id:., "операция":"каталог-функций","аргументы":{"префикс":.,"эффекты":"да","отказы":"да"}}' > "$out/запросы.jsonl"
printf '%s\n' '{"id":"clock","операция":"каталог-функций","аргументы":{"префикс":"Foundation.Date.init()","эффекты":"да","отказы":"да"}}' >> "$out/запросы.jsonl"
"$fum" --поток-нативных-вызовов < "$out/запросы.jsonl" |
  jq -se --argjson count "$((expected_keys + 1))" '
    length == $count and all(.[]; . as $row |
      (."результат" | fromjson | ."функции") as $functions |
      ($functions|length) == 1 and
      ($functions[0] | if $row.id == "clock" then
         ."операция" == "Foundation.Date.init()" and ."эффекты"."вводВывод" == "чтение-часов"
       elif ($row.id | startswith("FoundationEssentials.DateInterval.") and endswith(" set")) then
         ."операция" == $row.id and ."возвращает" == "Void" and ."эффекты"."чистота" == "нечистая" and
         ."эффекты"."состояние" == "изменение-первого-аргумента" and
         ."эффекты"."вводВывод" == "нет" and ."отказы".ERANGE == "недопустимый-интервал-Date"
       elif ($row.id | startswith("FoundationEssentials.DateInterval.")) then
         ."операция" == $row.id and ."эффекты"."чистота" == "чистая" and
         ."эффекты"."вводВывод" == "нет" and ."отказы".ERANGE == "недопустимый-интервал-Date"
       elif ($row.id | endswith(" mutating")) then
         ."операция" == $row.id and ."возвращает" == "Void" and
         ."эффекты"."чистота" == "нечистая" and ."эффекты"."вводВывод" == "нет" and
         ."эффекты"."состояние" == "изменение-первого-аргумента"
       else
         ."операция" == $row.id and ."эффекты"."чистота" == "чистая" and
         ."эффекты"."вводВывод" == "нет" and ."эффекты"."основание" == "явный-интервал-Date" and
         (if $row.id == "FoundationEssentials.Date.timeIntervalBetween1970AndReferenceDate()"
          then .["возвращает"] == "TimeInterval" else true end)
       end))' >/dev/null
wc -l < "$out/вход.jsonl"
