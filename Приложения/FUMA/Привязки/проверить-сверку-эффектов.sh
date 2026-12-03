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
# Успех, ожидаемый отказ и деление. Успешные ключи входят в группу.
# Проверяем обе стороны разности.
coverage() {
  local value=${1:-0}
  local requests='[{"id":"a","операция":"x"},{"id":"b","операция":"y"}]'
  local answers='[{"id":"a","результат":"1"},{"id":"b","ошибка":"пример"}]'
  jq -e --argjson scalar "$requests" --argjson scalarExpected "$answers" \
    --argjson overflow "$requests" --argjson overflowExpected "$answers" \
    --argjson wide '[{"id":"c","операция":"Swift.Int.quotientAndRemainder(Int,Int)"}]' \
    --argjson exact '[{"id":"d","операция":"z"},{"id":"e","операция":"z"}]' \
    --argjson exactExpected "[{\"id\":\"d\",\"результат\":\"$value\"},{\"id\":\"e\",\"результат\":\"null\"}]" \
    --argjson wideExpected '[{"id":"c","результат":"1"}]' \
    -f "$(dirname "$0")/Swift/Integers/покрытие.jq"
}
sample='{"операции":["Swift.Int.quotientAndRemainder(Int,Int)","x","z"],"группы":[{"основание":"целое-фиксированной-разрядности","чистота":"чистая","вводВывод":"нет","состояние":"нет","количество":3}]}'
printf '%s\n' "$sample" | coverage | jq -e '."покрытоЧистыхЦелых" == 3 and ."точные" == {"сигнатуры":1,"числа":1,"пустые":1}' >/dev/null
if message=$(printf '%s\n' "$sample" | jq '."операции"[1] = "y"' | coverage 2>&1); then
  echo 'Принята подмена ключа при прежнем числе примеров' >&2
  exit 1
fi
[[ "$message" == *'безПримера'*'"y"'* && "$message" == *'безПравила'*'"x"'* ]] || exit 1
if message=$(printf '%s\n' "$sample" | coverage null 2>&1); then
  echo 'Засчитано преобразование без числового примера' >&2
  exit 1
fi
[[ "$message" == *'нет числового примера'* ]] || exit 1
# Сопоставление объявленных отказов с проверенными ответами macOS.
division() {
  jq -en --argjson requests '[{"id":"0","операция":"m"},{"id":"1","операция":"m"}]' \
    --argjson answers '[{"id":"0","результат":"1"},{"id":"1","ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":33}}]' \
    -f "$(dirname "$0")/Swift/FullWidth/отказы.jq"
}
response=$(jq -cn '{id:"m","результат":({"всего":1,"функции":[{"операция":"m",
  "эффекты":{"чистота":"чистая"},"отказы":{"состояние":"проверки-деления","EDOM":"нулевой-делитель"}}]}|tojson)}')
printf '%s\n' "$response" | division | jq -e '."сигнатуры" == 1 and ."EDOM" == 1 and ."ERANGE" == 0' >/dev/null
for change in 'empty' '.,.' '."результат" |= (fromjson | del(."функции"[0]."отказы".EDOM) | tojson)' \
  '."результат" |= (fromjson | ."функции"[0]."отказы".ERANGE = "частное-вне-диапазона" | tojson)'; do
  if printf '%s\n' "$response" | jq -c "$change" | division >/dev/null 2>&1; then
    echo "Не обнаружено расхождение при проверке деления $change" >&2
    exit 1
  fi
done
echo 'Сверены оба режима, десять отказов потока, покрытие ключей и четыре искажения сведений о делении'
