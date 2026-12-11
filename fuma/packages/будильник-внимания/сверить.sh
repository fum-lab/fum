#!/bin/bash
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
echo "Журнал проверки: $scratch"
product=(swift build --jobs 3 --package-path "$dir" --scratch-path "$scratch/product")
"${product[@]}" --product fum-будильник -Xswiftc -warnings-as-errors
bin=$("${product[@]}" --show-bin-path)
map=$(find "$scratch/product" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
[[ -f $map ]]
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -I "$bin" -Xcc "-fmodule-map-file=$map" \
    "$dir/"{БудильникВнимания,Сверить}.swift \
    "$bin/"{FUMStructuringOperatorMemory,МодельГлифа,КонтейнерНаблюдений,CFUMArchivePOSIX}.o -o "$scratch/сверка"
"$scratch/сверка" запись "$scratch" "$dir/определение.json"
shasum -a 256 "$scratch/"{живой,одноразовый,управление,чужая-загрузка}/сегмент.fumobs > "$scratch/отпечатки"
"$scratch/сверка" восстановить "$scratch"
shasum -a 256 -c "$scratch/отпечатки"
shasum -a 256 "$scratch/"{срок-после-перезапуска,пауза-после-перезапуска}/сегмент.fumobs >> "$scratch/отпечатки"
"$scratch/сверка" повтор "$scratch"
shasum -a 256 -c "$scratch/отпечатки"

cli="$bin/fum-будильник"
mkdir "$scratch/источник" "$scratch/потребитель"
"$scratch/сверка" источник "$scratch/источник"
printf '%s\n' '{"наблюдение":{"тип":"составное","адрес":"сцена","части":[{"тип":"число","адрес":"температура","части":[]},{"тип":"текст","адрес":"место","части":[]}]},"задержкаМС":10,"периодМС":100}' |
    "$cli" начать "$scratch/потребитель" "$scratch/источник" "$dir/определение.json" > "$scratch/проверено.json"
jq -e '."части" | length == 2 and .[0]."значение"."число" == 21 and .[1]."значение"."текст" == "лист-7"' "$scratch/проверено.json" >/dev/null
"$cli" отменить "$scratch/потребитель"
"$cli" ждать "$scratch/потребитель" "$scratch/источник" > "$scratch/после-отмены.json"
test "$(cat "$scratch/после-отмены.json")" = null
shasum -a 256 "$scratch/"{потребитель,источник}/сегмент.fumobs > "$scratch/отпечатки-потребителя"
"$cli" повтор "$scratch/потребитель" "$scratch/источник" > "$scratch/повтор-потребителя.json"
jq -es '.[1] == [.[0]]' "$scratch/проверено.json" "$scratch/повтор-потребителя.json" >/dev/null
shasum -a 256 -c "$scratch/отпечатки-потребителя"
echo "Потребитель: два проверенных параметра, отмена и повтор совпали"
mkdir "$scratch/ожидание"
printf '%s\n' '{"наблюдение":{"тип":"число","адрес":"температура","части":[]},"задержкаМС":1000,"периодМС":0}' |
    "$cli" начать "$scratch/ожидание" "$scratch/источник" "$dir/определение.json" > "$scratch/отмена-в-ожидании.json" &
waiter=$!
pending="$scratch/ожидание/сегмент.fumobs"
for ((attempt = 0; attempt < 100; attempt++)); do
    if [[ -f $pending && $(stat -f %z "$pending") -gt 8 ]]; then break; fi
    sleep 0.01
done
"$cli" отменить "$scratch/ожидание"
wait "$waiter"
test "$(cat "$scratch/отмена-в-ожидании.json")" = null
"$cli" повтор "$scratch/ожидание" "$scratch/источник" | jq -e '. == []' >/dev/null
echo "Потребитель: отдельный процесс отменил ожидающий срок"
