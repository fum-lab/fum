#!/bin/bash
# Сопоставить каталог с теми же примерами, которые проверяет перевод FullWidth.
set -euo pipefail
if [[ $# == 3 && $1 == --симулятор && -x $3 ]]; then
  run=(xcrun simctl spawn -s "$2" "$3")
elif [[ $# == 1 && -x $1 ]]; then
  run=("$1")
else
  exit 2
fi
dir=Приложения/FUMA/Привязки/Swift/FullWidth
methods='^Swift[.]U?Int(8|16|32|64|128)?[.](quotientAndRemainder|dividingFullWidth)[(]'
jq -cs --arg methods "$methods" '
  [.[]."операция" | select(test($methods))] | unique[] |
  {id:., "операция":"каталог-функций","аргументы":{"префикс":.,"эффекты":"да","отказы":"да"}}' "$dir/проверка.jsonl" |
  "${run[@]}" --поток-нативных-вызовов |
  jq -en --arg methods "$methods" --slurpfile requests "$dir/проверка.jsonl" \
    --slurpfile answers "$dir/ожидание.jsonl" -f "$dir/отказы.jq"
