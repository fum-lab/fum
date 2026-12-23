#!/bin/bash
# Печатает инвентарь выражений JSON-графа и охват эталонов ARM64.
set -euo pipefail
[[ ( $# == 1 || ( $# == 2 && $2 == --квитанции ) ) && -x $1 ]] || exit 2
here=$(cd "$(dirname "$0")" && pwd -P)
graphs="$here/../../../../fuma/packages/три-исполнителя"
catalog=$("$1" операции-json)
manifest=$(jq -esc '
  if length != 1 then error("Нужен один перечень эталонов") else .[0] end |
  if type == "array" and length > 0 and
    all(.[]; (."граф" | test("^[^/[:space:]]+$")) and
      (has("быстрыйОтвет") or has("режим")) and
      (if has("быстрыйОтвет") then (."быстрыйОтвет"|type)=="number" else true end) and
      (if has("режим") then (."режим"|test("^--[^[:space:]]+$")) else true end)) and
    (map(."граф") | unique | length) == length and
    ([.[] | select(has("режим")) | ."режим"] | length == (unique | length))
  then . else error("Неверный перечень эталонов ARM64") end' "$graphs/ARM64/эталоны.json")
names=$(jq -r '.[]."граф"' <<< "$manifest")
files=()
while IFS= read -r name; do
    if [[ $name == программа ]]; then
        files+=("$graphs/$name.json")
    else
        files+=("$graphs/ARM64/$name.json")
    fi
done <<< "$names"
report=$(jq -en --argjson catalog "$catalog" --argjson manifest "$manifest" '
  [inputs | {name: (input_filename | split("/")[-1]), graph: .}] |
  if map(.name) != ($manifest | map(."граф" + ".json")) then
    error("Нужен один граф из каждого файла перечня ARM64")
  elif any(.[].graph; (."шаги"|type) != "array" or (."шаги"|length) == 0 or
    any(."шаги"[]; ."оператор" != "вычислить-JSON" or (."аргументы"."граф"|type) != "object")) then
    error("Нет вычисляемого графа ARM64")
  else map(.graph) end |
  def forms: [.[] | ."шаги"[]."аргументы"."граф" | .. | arrays | .[0] | strings] | unique - ["переменная"];
  . as $graphs |
  def group($key):
    [$manifest | to_entries[] | select(.value | has($key))] as $rows |
    {"графы": [$rows[].value."граф"], "выражения": ([$rows[] | $graphs[.key]] | forms)};
  forms as $forms |
  if ($catalog | type) != "array" or ($catalog | length) == 0 or
     ($catalog | unique | length) != ($catalog | length) or
     any($catalog[]; type != "string" or length == 0) then
    error("Неверный каталог выражений JSON-графа")
  elif ($forms - $catalog) != [] then
    error("Неопознанные выражения в эталонах ARM64")
  else {
    "схема": "fum.arm64-json-graph-coverage.2",
    "быстрые": group("быстрыйОтвет"),
    "граничные": group("режим"),
    "допустимыеВыражения": $catalog,
    "вЭталонахARM64": $forms,
    "внеЭталоновARM64": ($catalog - $forms)
  } end
' "${files[@]}")
if [[ $# == 1 ]]; then
    printf '%s\n' "$report"
    exit 0
fi
printf '%s\n' "$report" | cmp "$here/охват-графов.json" - >&2
# Квитанции читаются из stdin. Число входов берём из исходных примеров.
expected=$(
    for file in "${files[@]}"; do
        name=${file##*/}
        name=${name%.json}
        digest=$(shasum -a 256 < "$file" | cut -d' ' -f1)
        cases=0
        if jq -e --arg name "$name" 'any(.[]; ."граф"==$name and has("режим"))' <<< "$manifest" >/dev/null; then
            inputs="${file%.json}-входы.json"
            if [[ $name == программа ]]; then inputs="$graphs/входы.json"; fi
            cases=$(jq -er 'select(type=="array" and length>0) | length' "$inputs")
        fi
        jq -c --arg name "$name" --arg digest "$digest" --argjson n "$cases" '
            .[] | select(."граф"==$name) |
            (if has("быстрыйОтвет") then [$name,"--графы",$digest,1,null] else empty end),
            (if has("режим") then [$name,."режим",$digest,$n,true] else empty end)' <<< "$manifest"
    done | jq -s sort
)
jq -es --argjson expected "$expected" '
  if all(.[]; has("подменаОтклонена") and (."слова"|type=="array" and length>0)
      and (."образSHA256"|test("^[0-9a-f]{64}$")) and (.sha256.arm64|test("^[0-9a-f]{64}$")))
    and (map([."граф",."сценарий",.sha256."граф",."входов",."подменаОтклонена"]) | sort) == $expected
  then {"графов": (map(."граф")|unique|length), "квитанций": length,
        "входов": (map(."входов")|add), "подменОтклонено": (map(select(."подменаОтклонена"))|length)}
  else error("Квитанции Apple VM не совпали с перечнем графов ARM64") end'
