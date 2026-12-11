#!/bin/bash
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../../.." && pwd -P)
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
echo "Проверка дисплея: $scratch"
build=(swift build --jobs 3 --package-path "$root/Прототипы/память-структурирующих-операторов" --scratch-path "$scratch/build")
"${build[@]}" --target FUMStructuringOperatorMemory
bin=$("${build[@]}" --show-bin-path)
archive=(swift build --jobs 3 --package-path "$root/Приложения/FUMA/Packages/КонтейнерНаблюдений" --scratch-path "$scratch/archive")
"${archive[@]}" --target КонтейнерНаблюдений
ab=$("${archive[@]}" --show-bin-path)
map=$(find "$scratch/archive" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
[[ -f $map ]]
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" -I "$ab" -Xcc "-fmodule-map-file=$map" \
    "$dir/Сверить.swift" \
    "$root/Приложения/FUMA/macOS/Sources/FUMTextWindow/ОбластиВнимания/"{НавигацияСнимка,ОбластьДисплея,СнимокДисплея,СнимокОбластейВнимания,СценаДляУвеличения,ПросмотрОбластейВнимания}.swift \
    "$root/Приложения/FUMA/macOS/Sources/FUMTextWindow/"{СнимокСлояСцены,ГеометрияКнопкиСцены,ЦветКнопкиСцены}.swift \
    "$bin/"{FUMStructuringOperatorMemory,МодельГлифа}.o "$ab/"{КонтейнерНаблюдений,CFUMArchivePOSIX}.o -o "$scratch/сверка"
mkdir "$scratch/растр"
"$scratch/сверка" "$dir/определение.json" "$scratch/растр" "$root/fuma/packages/растр-metal/определение.json"
