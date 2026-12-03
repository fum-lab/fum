#!/bin/bash
set -euo pipefail
server=${1:?Абсолютный путь к fum-mcp}
writer=${2:?Абсолютный путь к писателю контейнера}
fixture=${3:?Абсолютный путь к отдельному пустому каталогу}
[[ $# == 3 && $server = /* && $writer = /* && $fixture = /* && -d $fixture && ! -e $fixture/сегмент.fumobs ]] || exit 2
event=$(uuidgen | tr '[:upper:]' '[:lower:]')
set -C
printf '%s' fum.программа-события-сцены.1 > "$fixture/профиль.DATA"
jq -n --arg id "$event" '{
  "событие": $id, "элемент": "surface", "источник": "pointer", "поля": {"xFraction":"0.5"},
  "программа": [{"операция":"Swift.Double./(Double,Double)","аргументы":{"1":"$событие:xFraction","2":"2"}}]
}' > "$fixture/вход.json"
jq -n --arg id "$event" '{"событие":$id,"ответы":[{"байтов":3,"результат":"0.4"}]}' > "$fixture/исход.json"
"$writer" добавить "$fixture" "$event:вход" fum.вход-сцены "$fixture/вход.json" "$fixture/профиль.DATA" >/dev/null
"$writer" добавить "$fixture" "$event:исход" fum.исход-сцены "$fixture/исход.json" "$fixture/профиль.DATA" >/dev/null

hash_segment() { /usr/bin/shasum -a 256 "$fixture/сегмент.fumobs"; }
before=$(hash_segment)
code=0
report=$("$server" --сверить-событие-сцены "$fixture" "$event") || code=$?
[[ $code == 3 && $before == "$(hash_segment)" ]]
jq -e '."состояние"=="расхождение" and (."шаги"|length)==1 and
  ."шаги"[0]."сохранённыйОтвет"."результат"=="0.4" and ."шаги"[0]."текущийОтвет"."результат"=="0.25"' <<<"$report" >/dev/null
printf '%s\n' "$report"
