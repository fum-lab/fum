#!/bin/bash
# Малые независимые примеры. Изменение принятого вызова должно остановить сверку.
set -euo pipefail
cd "$(dirname "$0")"
old='{"a":{"вызов":"f","исход":{"статус":"проверено"}},"b":{"вызов":"g","исход":{"статус":"отклонено","причина":"отказ"}}}'
kept='{"a":{"вызов":"f","исход":{"статус":"проверено"}}}'
excluded='[{"ключ":"a","объявление":"1","слева":"Int","справа":"Float"},{"ключ":"b","объявление":"2","слева":"Int","справа":"Double"}]'
compare() {
  printf '%s\n' "$old" "$1" "$2" | jq -es -f сравнить.jq
}
compare "$kept" "$excluded" | jq -e '."принято" == 1 and ."снятоКлючей" == 1 and ."осталисьСДругимОбъявлением" == 1' >/dev/null
reject() {
  local status=0
  compare "$1" "$2" >/dev/null 2>&1 || status=$?
  [[ $status == 5 ]] || { echo "Ожидался отказ сравнения, код $status" >&2; exit 1; }
}
reject '{}' "$excluded"
reject "${kept/\"f\"/\"g\"}" "$excluded"
reject "$kept" '[]'
reject "$kept" "${excluded/Double/Int}"
reject "$kept" "${excluded/\"b\"/\"c\"}"
reject "$old" "$excluded"$'\n[]'
reject "$kept" "${excluded/Float/Int}"
reject "${old/отклонено/неизвестно}" "$excluded"
protocol='[{"ключ":"b","объявление":"2","слева":"Int","справа":"FloatingPoint","протокол":"s:SF"}]'
compare "$kept" "$protocol" >/dev/null
reject "$kept" "${protocol/s:SF/foreign}"
reject "$kept" "${protocol/Int/Double}"
reject "$kept" "${protocol/FloatingPoint/FixedWidthInteger}"
echo 'Сравнение результатов SIL проверено'
