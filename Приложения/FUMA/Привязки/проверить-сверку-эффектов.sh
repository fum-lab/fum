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

coverage() {
  jq -en --argjson n 33 --argjson manifest "$1" -f "$filter"
}
sample=$(printf '%s\n' "$pages" | jq -c '
  ."результат" |= (fromjson | ."функции"[] |= (
    ."операция" = ("Foundation.Test." + ."операция") |
    if has("эффекты") and ."операция" == "Foundation.Test.1" then
      ."эффекты" += {"чистота":"нечистая","вводВывод":"неизвестно"}
    elif has("эффекты") and ."операция" == "Foundation.Test.32" then
      ."эффекты" += {"чистота":"неизвестно","вводВывод":"неизвестно","состояние":"неизвестно"}
    else . end) | tojson)')
manifest='[{"ключи":["Foundation.Test.1","Foundation.Test.10","Foundation.Test.32"]}]'
printf '%s\n' "$sample" | coverage "$manifest" |
  jq -e '."охват"."семейства".Test == {"полные":1,"частичные":1,"неизвестные":1,"всего":3}
    and ."охват"."итог" == ."охват"."семейства".Test' >/dev/null
for bad in '[]' '[{"ключи":[]}]' '[{"ключи":["Foundation.Test.1","Foundation.Test.1"]}]' '[{"ключи":["Foundation.Test.33"]}]'; do
  if printf '%s\n' "$sample" | coverage "$bad" >/dev/null 2>&1; then exit 1; fi
done
if printf '%s\n' "$sample" | sed 's/Foundation.Test.32/Foundation.Test.1/g' | coverage "$manifest" >/dev/null 2>&1; then exit 1; fi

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
# Сверка называет первый ошибочный вызов, не выводя содержимое результата.
compare() {
  local requests='[{"id":"a","операция":"первая"},{"id":"b","операция":"вторая"}]'
  jq -cnS --arg backend тест \
    --argjson requests "${1:-$requests}" \
    --argjson expected '[{"id":"a","результат":"1"},{"id":"b","ошибка":"пример","сбой":{"код":5}}]' \
    -f "$(dirname "$0")/сверить-ответы.jq"
}
good='{"id":"a","результат":"1","процесс":42}
{"id":"b","ошибка":"пример","сбой":{"код":5}}'
printf '%s\n' "$good" | compare | jq -es 'length == 2 and all(.[]; has("процесс") | not)' >/dev/null
# Исполнители и эталон могут согласованно вернуть id от прежнего запроса.
if message=$(printf '%s\n' "$good" | compare '[{"id":"a","операция":"первая"},{"id":"c","операция":"вторая"}]' 2>&1); then
  echo 'Сверка приняла чужой идентификатор в ожидании и ответе' >&2
  exit 1
fi
[[ "$message" == *'тест 2 c вторая id ожидания'* ]] || exit 1
mismatch() {
  local reason=$1 change=$2 message
  if message=$(printf '%s\n' "$good" | jq -cs "$change | .[]" | compare 2>&1); then exit 1; fi
  [[ "$message" == *тест*"$reason"* && "$message" != *скрыто* ]] || { echo 'Неверная диагностика ответа' >&2; exit 1; }
}
mismatch '1 a первая результат' '.[0]."результат"="скрыто" | .[1].id="другой"'
mismatch '2 b вторая сбой' '.[1]."сбой"."код"=6'
mismatch '2 b вторая id' '.[1].id="a"'
mismatch '2 b вторая нет ответа' '.[0:1]'
mismatch '3 лишний ответ' '. + [.[0]]'
# Канонически равные строки имеют разные байты и разные границы UTF16.
if message=$(jq -cnS --arg backend UTF16 \
    --argjson requests '[{"id":"63","операция":"отмена"}]' \
    --argjson expected '[{"id":"63","результат":"ё"}]' \
    -f "$(dirname "$0")/сверить-ответы.jq" <<< '{"id":"63","результат":"ё"}' 2>&1); then exit 1; fi
[[ $message == *'UTF16 1 63 отмена результат'* ]] || exit 1
# Успех, ожидаемый отказ и деление. Успешные ключи входят в группу.
# Проверяем обе стороны разности.
coverage() {
  local value=${1:-0} change=${2:-.} triples
  triples=$(jq -cn '["exactly","clamping","truncatingIfNeeded"] | to_entries |
    map({id:(.key|tostring),"операция":("Swift.Int8.init("+.value+":Int16)"),"аргументы":{"1":"1"}}) | '"$change")
  local expected=${3:-'[{"id":"0","результат":"1"},{"id":"1","результат":"1"},{"id":"2","результат":"1"}]'}
  local radix radixExpected
  radix=$(jq -cn '["16","2","37"] | to_entries | map({id:(.key|tostring),"операция":"Swift.Int8.init(String,radix:Int)","аргументы":{"1":("\"f\""),"2":.value}})')
  radixExpected=$(jq -cn '[{"id":"0","результат":"15"},{"id":"1","результат":"null"},
    {"id":"2","ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}}] | '"${4:-.}")
  local requests='[{"id":"a","операция":"x"},{"id":"b","операция":"y"}]'
  local answers='[{"id":"a","результат":"1"},{"id":"b","ошибка":"пример"}]'
  jq -e --argjson scalar "$requests" --argjson scalarExpected "$answers" \
    --argjson overflow "$requests" --argjson overflowExpected "$answers" \
    --argjson wide '[{"id":"c","операция":"Swift.Int.quotientAndRemainder(Int,Int)"}]' \
    --argjson exact '[{"id":"d","операция":"Swift.Int8.init(exactly:Int16)"},{"id":"e","операция":"Swift.Int8.init(exactly:Int16)"}]' \
    --argjson exactExpected "[{\"id\":\"d\",\"результат\":\"$value\"},{\"id\":\"e\",\"результат\":\"null\"}]" \
    --argjson radix "$radix" --argjson radixExpected "$radixExpected" \
    --argjson triples "$triples" \
    --argjson tripleExpected "$expected" \
    --argjson wideExpected '[{"id":"c","результат":"1"}]' \
    -f "$(dirname "$0")/Swift/Integers/покрытие.jq"
}
sample='{"операции":["Swift.Int.quotientAndRemainder(Int,Int)","Swift.Int8.init(String,radix:Int)","Swift.Int8.init(clamping:Int16)","Swift.Int8.init(exactly:Int16)","Swift.Int8.init(truncatingIfNeeded:Int16)","x"],"группы":[{"основание":"целое-фиксированной-разрядности","чистота":"чистая","вводВывод":"нет","состояние":"нет","количество":6}]}'
printf '%s\n' "$sample" | coverage | jq -e '."покрытоЧистыхЦелых" == 6 and ."разбор"."EINVAL" == 1 and ."преобразования"."тройки" == 1 and ."точные" == {"сигнатуры":1,"числа":1,"пустые":1}' >/dev/null
if message=$(printf '%s\n' "$sample" | jq '."операции"[-1] = "y"' | coverage 2>&1); then
  echo 'Принята подмена ключа при прежнем числе примеров' >&2
  exit 1
fi
[[ "$message" == *'безПримера'*'"y"'* && "$message" == *'безПравила'*'"x"'* ]] || exit 1
if message=$(printf '%s\n' "$sample" | coverage null 2>&1); then
  echo 'Засчитано преобразование без числового примера' >&2
  exit 1
fi
[[ "$message" == *'нет числового примера'* ]] || exit 1
# У 383 младший байт равен 127. Оба неточных режима законно дают один ответ.
printf '%s\n' "$sample" | coverage 0 'map(."аргументы"."1"="383")' \
  '[{"id":"0","результат":"null"},{"id":"1","результат":"127"},{"id":"2","результат":"127"}]' |
  jq -e '."преобразования"."внеДиапазона" == 1' >/dev/null
for change in '.[1]."аргументы"."1"="2"' '.[2]."операция"=.[1]."операция"' '.[1]."операция"="Swift.Int8.init(clamping:Int32)"' '.[0:2]'; do
  if message=$(printf '%s\n' "$sample" | coverage 0 "$change" 2>&1); then
    echo "Принята нарушенная тройка $change" >&2
    exit 1
  fi
  [[ "$message" == *"расхождение тройки"* || "$message" == *"разная длина"* ]] || exit 1
done
for change in '.[2]."сбой"."код"=33' '.[0]."результат"="null"' '.[1]."результат"="0"' '.[0].id="2"' '.[2]."результат"="null"'; do
  if message=$(printf '%s\n' "$sample" | coverage 0 . '' "$change" 2>&1); then
    echo "Принят неверный ответ разбора $change" >&2
    exit 1
  fi
  [[ "$message" == *разбор* ]] || exit 1
done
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
# Сравниваем строковые представления больших чисел без перехода через Double.
wide="$(dirname "$0")/Swift/FullWidth"
# Порядок страниц не влияет на набор. Повтор и потеря ключа должны останавливать выпуск.
identity="$wide/../Identity"
methods=$(jq -cs '[.[]."операция" | select(contains(".isTriviallyIdentical("))] | unique' "$identity/проверка.jsonl")
jq 'reverse' <<< "$methods" | jq -c -f "$identity/примеры.jq" | jq -c '."вход"' | cmp "$identity/проверка.jsonl" -
for change in 'del(.[0])' '.[0]=.[1]' '.[0]="Swift.Unknown.isTriviallyIdentical(Int,Int)"'; do
  if jq "$change" <<< "$methods" | jq -c -f "$identity/примеры.jq" >/dev/null 2>&1; then
    echo "Принята подмена списка методов $change" >&2
    exit 1
  fi
done

properties="$wide/../Availability"
bash "$properties/сверить.sh" --условия < "$properties/перевод.swift"
for change in 's/iOS 26\.4/iOS 26.3/g' 's/watchOS 26\.0/watchOS 26.4/g' '/try выполнить(.*\.debugDescription(/d'; do
  if message=$(sed "$change" "$properties/перевод.swift" | bash "$properties/сверить.sh" --условия 2>&1); then
    echo "Принята подмена ограничения $change" >&2
    exit 1
  fi
  [[ $message == *"Различаются условия"* ]] || exit 1
done

pairs() {
  jq -cn --slurpfile direct "$wide/../Radix/проверка.jsonl" --slurpfile expected "$wide/../Radix/ожидание.jsonl" \
    --slurpfile calls "$wide/../RadixFunctions/проверка.jsonl" --slurpfile factory "$wide/../RadixFunctions/ожидание.jsonl" \
    "{direct:\$direct,expected:\$expected,calls:\$calls,factory:\$factory} | $1" |
    jq -e -f "$wide/сопоставить-разбор.jq"
}
pairs '.' | jq -e '."словари" == 2064 and ."совпало" == 1068' >/dev/null
for change in 'del(.factory[-2])' '(.calls[]|select(.id=="1053-Int")|."аргументы"."2")="@other"' \
  '(.calls[]|select(.id=="1053-String")|."аргументы"."1")="{}"' \
  '(.factory[]|select(.id=="1053-Int")|."результат") |= sub("455";"454")' \
  '(.calls[]|select(.id=="1053-String")|."операция")="подмена"'; do
  if pairs "$change" >/dev/null 2>&1; then echo "Принято искажение разбора $change" >&2; exit 1; fi
done

# При исправлении перевода без новых ключей хэш охватывает весь каталог.
unchanged=$(printf '%s\n' '{"операция":"б"}' '{"операция":"а"}' |
  jq -cnS --argjson growth '{"записи":2,"добавлены":[]}' -f "$wide/прежние-записи.jq")
[[ $unchanged == $'{"операция":"б"}\n{"операция":"а"}' ]] || exit 1

# Порядок прежних записей сохраняется. Повтор, пропуск и лишние строки недопустимы.
prior() {
  jq -cn "$1 | .[] | {\"операция\":.}" |
    jq -cnS --argjson growth '{"записи":2,"добавлены":["новая"]}' -f "$wide/прежние-записи.jq"
}
[[ $(prior '["б","новая","а"]') == $'{"операция":"б"}\n{"операция":"а"}' ]] || exit 1
for change in '["б","а"]' '["б","новая","новая","а"]' '["новая","а"]' '["б","новая","а","в"]'; do
  if prior "$change" >/dev/null 2>&1; then echo "Принято искажение каталога $change" >&2; exit 1; fi
done
echo 'Сверены оба режима, десять отказов потока, семь расхождений ответов, покрытие ключей, тройки преобразований, пять искажений разбора и четыре искажения сведений о делении'
echo 'Сверены словари, сохранение порядка и девять отказов при искажении данных'
