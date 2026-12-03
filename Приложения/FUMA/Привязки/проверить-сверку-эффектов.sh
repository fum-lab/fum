#!/bin/bash
# Две страницы по 32 и 1 записи. Проверяем тот же фильтр, что читает ответы fum.
set -euo pipefail
filter="$(dirname "$0")/сверить-страницы-эффектов.jq"
check() {
  jq -en --argjson n 33 -f "$filter"
}
pages=$(jq -cn '
  [0,32][] as $i | [false,true][] as $extra |
  {"всего":33, "функции":[range($i;([$i+32,33]|min)) |
    {"операция":tostring,"возвращает":"Int"} +
    (if $extra then {"эффекты":{"чистота":"чистая","вводВывод":"нет",
      "состояние":"нет","основание":"пример"}} else {} end)]} +
    (if $i == 0 then {"далее":32} else {} end) |
  {id:(($i|tostring)+(if $extra then "+" else "-" end)), "результат":tojson}')
printf '%s\n' "$pages" | check |
  jq -e '."всего" == 33 and (has("операции") | not) and ."свереноПарСтраниц" == 2 and ."группы"[0]."количество" == 33' >/dev/null

choose() {
  jq -en --argjson n 33 --arg basis пример -f "$filter"
}
printf '%s\n' "$pages" | choose |
  jq -e '."операции" == ([range(0;33)|tostring] | sort)' >/dev/null
duplicates=$(printf '%s\n' "$pages" | jq -c '
  ."результат" |= (fromjson | ."функции"[0]."операция" = "0" | tojson)')
if message=$(printf '%s\n' "$duplicates" | choose 2>&1); then
  echo 'Принят повтор ключа на другой странице' >&2
  exit 1
fi
[[ "$message" == *"повтор операции"* ]] || exit 1

reject() {
  local reason=$1 change=$2 data message
  data=$(printf '%s\n' "$pages" | jq -cs 'map(."результат" |= fromjson) | '"$change"' | .[] | ."результат" |= tojson')
  if message=$(printf '%s\n' "$data" | check 2>&1); then
    echo "Принят испорченный ответ $change" >&2
    exit 1
  fi
  [[ "$message" == *"$reason"* ]] || { echo "$message" >&2; exit 1; }
}
reject 'неполный обход' '.[0:2]'
reject 'неполный обход' '.[0:3]'
reject 'изменились порядок' '.[1]."результат"."функции"[0]."возвращает" = "String"'
reject 'изменились порядок' '.[1]."результат"."функции" |= reverse'
reject 'нарушены границы' '.[0]."результат"."далее" = 31'
reject 'неверная обычная страница' '.[2].id = "0-"'
reject 'неполное или противоречивое' '.[1]."результат"."функции"[0]."эффекты"."вводВывод" = "чтение-часов"'
reject 'неполное или противоречивое' 'del(.[1]."результат"."функции"[0]."эффекты")'
reject 'нарушены границы' '.[0]."результат"."функции" |= map(del(."операция"))'
# Успех, ожидаемый отказ и защищённое деление. Только первый ключ
# обязан входить в группу чистых целых. Проверяем обе стороны разности.
coverage() {
  local requests='[{"id":"a","операция":"x"},{"id":"b","операция":"y"}]'
  local answers='[{"id":"a","результат":"1"},{"id":"b","ошибка":"пример"}]'
  jq -e --argjson scalar "$requests" --argjson scalarExpected "$answers" \
    --argjson overflow "$requests" --argjson overflowExpected "$answers" \
    --argjson wide '[{"id":"c","операция":"Swift.Int.quotientAndRemainder(Int,Int)"}]' \
    --argjson wideExpected '[{"id":"c","результат":"1"}]' \
    -f "$(dirname "$0")/Swift/Integers/покрытие.jq"
}
sample='{"операции":["x"],"группы":[{"основание":"целое-фиксированной-разрядности","чистота":"чистая","вводВывод":"нет","состояние":"нет","количество":1}]}'
printf '%s\n' "$sample" | coverage | jq -e '."покрытоЧистыхЦелых" == 1' >/dev/null
if message=$(printf '%s\n' "$sample" | jq '."операции" = ["y"]' | coverage 2>&1); then
  echo 'Принята подмена ключа при прежнем числе примеров' >&2
  exit 1
fi
[[ "$message" == *'безПримера'*'"y"'* && "$message" == *'безПравила'*'"x"'* ]] || exit 1
echo 'Сверены оба режима, десять отказов потока и точное покрытие ключей'
