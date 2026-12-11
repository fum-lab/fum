#!/bin/bash
set -euo pipefail

pose_dir=$(cd "$(dirname "$0")" && pwd -P)
repo_dir=$(cd "$pose_dir/../../../../.." && pwd -P)
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
echo "Память и отчёт: $scratch"
runtime=(swift build --jobs 3 --package-path "$repo_dir/Прототипы/память-структурирующих-операторов" --scratch-path "$scratch/runtime")
archive=(swift build --jobs 3 --package-path "$repo_dir/Приложения/FUMA/Packages/КонтейнерНаблюдений" --scratch-path "$scratch/archive")
"${runtime[@]}" --target FUMStructuringOperatorMemory
"${archive[@]}" --target КонтейнерНаблюдений
r=$("${runtime[@]}" --show-bin-path)
a=$("${archive[@]}" --show-bin-path)
map=$(find "$scratch/archive" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
[[ -f $map ]]
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -I "$r" -I "$a" -Xcc "-fmodule-map-file=$map" \
    "$pose_dir/"{НаблюдениеПозы,ПамятьПозыСцены,СверитьПамять}.swift \
    "$r/"{FUMStructuringOperatorMemory,МодельГлифа}.o \
    "$a/"{КонтейнерНаблюдений,CFUMArchivePOSIX}.o -o "$scratch/сверка"
mkdir "$scratch/сегмент"
"$scratch/сверка" запись "$scratch/сегмент" "$pose_dir/переход.json" "$pose_dir/позы.jsonl"
hash=$(shasum -a 256 < "$scratch/сегмент/сегмент.fumobs")
"$scratch/сверка" повтор "$scratch/сегмент"
[[ $(shasum -a 256 < "$scratch/сегмент/сегмент.fumobs") == "$hash" ]]
echo "SHA-256 сегмента: $hash"
