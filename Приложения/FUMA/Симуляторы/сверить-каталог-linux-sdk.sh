#!/bin/bash
# Сопоставляет точные ключи из графов с живым каталогом рантайма.
set -euo pipefail

generator=${1:?Укажите путь к фум-привязки}
work=${2:?Укажите новый каталог отчёта}
shift 2
graphs=()
selection=
if [[ ${1:-} == --сохранённый-отбор ]]; then
    selection=${2:?Укажите каталог сохранённого отбора}
    shift 2
    [[ -s "$selection/отбор.jsonl" && -s "$selection/графы.jsonl" ]]
else
    while [[ $# -gt 0 && $1 != -- ]]; do
        graphs+=("$1")
        shift
    done
    [[ ${#graphs[@]} -gt 0 && -x "$generator" ]]
fi
[[ $# -ge 2 && $1 == -- ]]
shift
runner=("$@")
mkdir "$work"

request() {
    jq -nc --arg start "$1" '
      {id:$start, "операция":"каталог-функций",
       "аргументы":{"начало":$start,"эффекты":"да"}}'
}

total=$(request 0 | "${runner[@]}" | jq -ser '
    if length == 1 and .[0].id == "0" and (.[0]|has("ошибка")|not) then
      .[0]["результат"] | fromjson | .["всего"] | select(type=="number" and .>0 and floor==.)
    else empty end')
for ((start=0; start<total; start+=32)); do
    request "$start"
done | "${runner[@]}" > "$work/ответы.jsonl"

jq -seS --argjson total "$total" '
    if length != (($total + 31) / 32 | floor) then error("Неполный каталог") else . end |
    to_entries | map(
      (.key * 32) as $start |
      if .value.id != ($start|tostring) or (.value|has("ошибка")) then
        error("Отказ или нарушение порядка страниц")
      else .value["результат"] | fromjson end |
      ([32, ($total - $start)]|min) as $count |
      if .["всего"] != $total or (.["функции"]|length) != $count or
         .["далее"] != (if $start+$count<$total then $start+$count else null end)
      then error("Границы каталога изменились") else .["функции"][] end
    ) |
    if length != ([.[]."операция"]|unique|length) or any(.[]; (.["операция"]|type)!="string")
    then error("Дубли или неверные ключи в каталоге") else sort_by(.["операция"]) end
' "$work/ответы.jsonl" > "$work/каталог.json"
if [[ -n $selection ]]; then
    cp "$selection/отбор.jsonl" "$selection/графы.jsonl" "$work/"
else
    : > "$work/графы.jsonl"
    : > "$work/отбор.jsonl"
    for graph in "${graphs[@]}"; do
        digest=$(shasum -a 256 "$graph" | awk '{print $1}')
        jq -ce --arg file "${graph##*/}" --arg sha "$digest" '
           select(.module.platform.architecture=="aarch64" and
                  .module.platform.operatingSystem.name=="linux") |
           {"файл":$file, "sha256":$sha, "модуль":.module.name, "объявления":(.symbols|length)}
        ' "$graph" >> "$work/графы.jsonl"
        "$generator" --охват "$graph" >> "$work/отбор.jsonl"
    done
fi

jq -nS --slurpfile selection "$work/отбор.jsonl" --slurpfile graphs "$work/графы.jsonl" \
       --slurpfile catalog "$work/каталог.json" '
    if ($selection|length) < ($graphs|map(.["объявления"])|add) or
       ($selection|any(.[]; has("кандидат")==has("пропуск")))
    then error("Неполный или неоднозначный отбор кандидатов") else . end |
    ($catalog[0] | INDEX(.["операция"])) as $registered |
    ($selection | map(select(has("кандидат")))) as $candidates |
    ($candidates | map(.["кандидат"]) | unique) as $keys |
    ($keys | map(select($registered[.] != null))) as $match |
    ($keys | map(select($registered[.] == null))) as $missing |
    {"схема":"fum.сверка-кандидатов-и-каталога-linux.1",
     "графы":($graphs|sort_by(.["модуль"],.["файл"],.sha256)),
     "каталог":($registered|length),
     "каталогБезКлассификации":($catalog[0]|map(select(.["эффекты"]["чистота"]=="неизвестно"))|length),
     "строкиОтбора":($selection|length),
     "кандидаты":($keys|length),
     "кандидатыВКаталоге":($match|length),
     "кандидатыВнеКаталога":($missing|length),
     "записиКаталогаВнеОтбора":(($registered|length)-($match|length)),
     "совпалиБезЭффекта":($match|map(select($registered[.]["эффекты"]["чистота"]=="неизвестно"))|length),
     "причиныПропусков":($selection | map(select(has("пропуск"))) |
       group_by(.["пропуск"]) | map({key:.[0]["пропуск"],value:length}) | from_entries),
     "кандидатыПоМодулям":($candidates|group_by(.["модуль"])|map(
       .[0]["модуль"] as $module | (map(.["кандидат"])|unique) as $moduleKeys |
       {"модуль":$module, "кандидаты":($moduleKeys|length),
        "совпали":($moduleKeys|map(select($registered[.] != null))|length)}
     ))}
' > "$work/итог.json"
cat "$work/итог.json"
