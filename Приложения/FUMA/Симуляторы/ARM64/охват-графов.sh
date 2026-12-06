#!/bin/bash
# Печатает инвентарь выражений JSON-графа и охват эталонов ARM64.
set -euo pipefail
[[ $# == 1 && -x "$1" ]] || exit 2
graphs=fuma/packages/три-исполнителя
catalog=$("$1" операции-json)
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
' "$graphs/программа.json" "$graphs/ARM64/произведение.json" "$graphs/ARM64/перестановка.json" "$graphs/ARM64/деление.json" "$graphs/ARM64/деление-первое.json" "$graphs/ARM64/деление-вниз.json" "$graphs/ARM64/деление-вниз-первое.json" "$graphs/ARM64/удвоение.json" "$graphs/ARM64/квадрат-суммы.json" "$graphs/ARM64/неиспользуемое-деление.json" "$graphs/ARM64/квадрат-произведения.json" "$graphs/ARM64/двойное-деление.json" "$graphs/ARM64/меньше.json" "$graphs/ARM64/равно.json" "$graphs/ARM64/минимум.json" "$graphs/ARM64/выбор-по-равенству.json" "$graphs/ARM64/разность.json" "$graphs/ARM64/маска-и-или.json" "$graphs/ARM64/маска-или-xor.json" "$graphs/ARM64/маска-xor-и.json"
