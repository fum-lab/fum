#!/bin/bash
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../../.." && pwd -P)
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
echo "Журнал проверки: $scratch"
runtime=(swift build --jobs 3 --package-path "$root/Прототипы/память-структурирующих-операторов" --scratch-path "$scratch/runtime")
archive=(swift build --jobs 3 --package-path "$root/Приложения/FUMA/Packages/КонтейнерНаблюдений" --scratch-path "$scratch/archive")
"${runtime[@]}" --target FUMStructuringOperatorMemory
"${archive[@]}" --target КонтейнерНаблюдений
r=$("${runtime[@]}" --show-bin-path)
a=$("${archive[@]}" --show-bin-path)
map=$(find "$scratch/archive" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
[[ -f $map ]]
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -I "$r" -I "$a" -Xcc "-fmodule-map-file=$map" \
    "$dir/"{БудильникВнимания,Сверить}.swift \
    "$r/"{FUMStructuringOperatorMemory,МодельГлифа}.o \
    "$a/"{КонтейнерНаблюдений,CFUMArchivePOSIX}.o -o "$scratch/сверка"
"$scratch/сверка" запись "$scratch" "$dir/определение.json"
shasum -a 256 "$scratch/"{живой,одноразовый,управление,чужая-загрузка}/сегмент.fumobs > "$scratch/отпечатки"
"$scratch/сверка" восстановить "$scratch"
shasum -a 256 -c "$scratch/отпечатки"
shasum -a 256 "$scratch/"{срок-после-перезапуска,пауза-после-перезапуска}/сегмент.fumobs >> "$scratch/отпечатки"
"$scratch/сверка" повтор "$scratch"
shasum -a 256 -c "$scratch/отпечатки"
