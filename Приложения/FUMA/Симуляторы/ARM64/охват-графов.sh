#!/bin/bash
# Печатает инвентарь выражений JSON-графа и охват эталонов ARM64.
set -euo pipefail
[[ $# == 1 && -x "$1" ]] || exit 2
graphs=fuma/packages/три-исполнителя
catalog=$("$1" операции-json)
names=$(jq -er '.[]."граф" | strings' "$graphs/ARM64/эталоны.json")
files=()
while IFS= read -r name; do
    if [[ $name == программа ]]; then
        files+=("$graphs/$name.json")
    else
        files+=("$graphs/ARM64/$name.json")
    fi
done <<< "$names"
jq -es --argjson catalog "$catalog" '
  [.[]."шаги"[]."аргументы"."граф" | .. | arrays | .[0] | strings] | unique as $forms |
  if ($catalog | type) != "array" or ($catalog | length) == 0 then
    error("Нет каталога выражений JSON-графа")
  elif ($forms - $catalog - ["переменная"]) != [] then
    error("Неопознанные выражения в эталонах ARM64")
  else {
    "схема": "fum.arm64-json-graph-coverage.1",
    "допустимыеВыражения": $catalog,
    "вЭталонахARM64": ($forms - ["переменная"]),
    "внеЭталоновARM64": ($catalog - $forms)
  } end
' "${files[@]}"
