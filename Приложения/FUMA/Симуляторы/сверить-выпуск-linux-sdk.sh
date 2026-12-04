#!/bin/bash
set -euo pipefail
fum=${1:?Укажите путь к штатному рантайму Linux}
candidates=${2:?Укажите каталог кандидатов в JSON}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$fum" && -f "$candidates" ]]
mkdir "$out"

request='{"id":"0","операция":"каталог-функций","аргументы":{"эффекты":"да"}}'
printf '%s\n' "$request" |
  "$fum" --поток-нативных-вызовов > "$out/первая-страница.jsonl"
count=$(jq -er '."результат" | fromjson | ."всего" | select(type == "number" and . > 0 and floor == .)' \
  "$out/первая-страница.jsonl")
jq -cn --argjson count "$count" 'range(0;$count;32) | tostring |
  {id:., "операция":"каталог-функций","аргументы":{"начало":.,"эффекты":"да"}}' |
  "$fum" --поток-нативных-вызовов > "$out/страницы.jsonl"
jq -es --argjson count "$count" '
  map({start:(.id|tonumber), page:(."результат"|fromjson)}) |
  if (map(.start) != [range(0;$count;32)]) or
     any(.[]; .start as $start | .page |
       (."всего" != $count) or
       ((."функции"|length) != ([32, ($count - $start)]|min)) or
       (."далее" != (if $start + 32 < $count then $start + 32 else null end)))
  then error("Нарушена последовательность страниц каталога") else map(.page."функции"[]) end
' "$out/страницы.jsonl" > "$out/штатный.json"

jq -neS --slurpfile candidates "$candidates" --slurpfile runtime "$out/штатный.json" '
  def catalog($label):
    if length != 1 or (.[0]|type) != "array" or (.[0]|length) == 0 then error($label) else .[0] end |
    if any(.[]; (."операция"|type) != "string" or (."возвращает"|type) != "string" or
        (."эффекты"."основание"|type) != "string")
    then error($label) else . end;
  def metadata:
    {
      "возвращает":."возвращает",
      "ссылки":(."ссылки" // []),
      "требуетСохранения":(."требуетСохранения" // false),
      "главныйАктор":(."главныйАктор" // false),
      "начинаяСMacOS":."начинаяСMacOS",
      "эффекты":."эффекты"
    };
  def differences($candidate; $active):
    ($candidate | metadata) as $before |
    ($active | metadata) as $after |
    [$before | keys[] as $field | select($before[$field] != $after[$field]) |
      {"поле":$field,"кандидат":$before[$field],"штатный":$after[$field]}];
  ($runtime | catalog("Некорректный штатный каталог")) as $active |
  ($active | group_by(."операция") | map({key:.[0]."операция", value:.}) | from_entries) as $bykey |
  ($candidates | catalog("Некорректный каталог кандидатов")) |
  if (map(."операция")|unique|length) != length or
     any(.[]; ."операция" | test("^[A-Za-z_][A-Za-z0-9_]*[.]") | not)
  then error("Повторённый ключ или неверный модуль кандидата") else . end |
  map(. as $candidate | $bykey[."операция"] as $current |
    (if ($current|length) == 1 then differences($candidate; $current[0]) else [] end) as $diff |
    {
      key:."операция",
      module:(."операция" | capture("^(?<name>[A-Za-z_][A-Za-z0-9_]*)[.]").name),
      differences:$diff,
      status:(if $current == null then "ключ-отсутствует"
        elif ($current|length) > 1 then "несколько-штатных-записей"
        elif ($diff|length) == 0 then "метаданные-совпали"
        else "метаданные-различаются" end)
    }) |
  def counts: group_by(.status) | map({key:.[0].status,value:length}) | from_entries;
  {
    "схема":"fum.сверка-выпуска-linux.2",
    "штатныхРегистраций":($active|length),
    "штатныхКлючей":($bykey|length),
    "повторённыеШтатныеКлючи":($bykey|to_entries|map(select(.value|length>1)|.key)|sort),
    "кандидатов":length,
    "итог":counts,
        "различияМетаданных":(map(select(.differences|length>0) |
       {"ключ":.key,"поля":.differences}) | sort_by(."ключ")),
    "различияПоПолям":(map(.differences[]."поле") | group_by(.) |
      map({key:.[0],value:length}) | from_entries),
    "модули":(group_by(.module) | map({"имя":.[0].module,"кандидатов":length,"итог":counts}))
  }'
