#!/bin/bash
# Читаем только каталог. Не вызываем перечисленные операции.
set -euo pipefail
fum=${1:?Укажите исполняемый файл fum}
[[ -x "$fum" ]] || exit 2
options=(--arg basis '')
if [[ $# == 3 && $2 == --основание && -n $3 ]]; then
  options=(--arg basis "$3")
elif [[ $# == 2 && $2 == --переносимые-типы ]]; then
  options=(--slurpfile manifest "$(dirname "$0")/Foundation/Portable/ключи.json")
elif [[ $# != 1 ]]; then
  exit 2
fi
n=$(printf '%s\n' '{"id":"0","операция":"каталог-функций","аргументы":{"эффекты":"да"}}' |
    "$fum" --поток-нативных-вызовов |
    jq -er 'if (."результат"|type) != "string" then error("каталог не вернул страницу с эффектами") else
      ."результат" | fromjson | select(."функции"[0]."эффекты" != null)
      | ."всего" | select(type == "number" and . > 0 and floor == .) end')
jq -cn --argjson n "$n" '
  range(0;$n;32) as $i | [false,true][] as $extra |
  {id:(($i|tostring) + (if $extra then "+" else "-" end)),
   "операция":"каталог-функций",
   "аргументы":({"начало":($i|tostring)} + (if $extra then {"эффекты":"да"} else {} end))}' |
"$fum" --поток-нативных-вызовов |
jq -en --argjson n "$n" "${options[@]}" -f "$(dirname "$0")/сверить-страницы-эффектов.jq"
