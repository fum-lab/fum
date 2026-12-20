#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
compiler="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
[[ $# == 2 ]] || exit 2
combined=$(cd "$1" && pwd -P)
split=$(cd "$2" && pwd -P)
[[ -f $combined/FUMStructuringOperatorMemory.o && -f $split/FUMStructuringOperatorMemory.build/output-file-map.json ]]
work=$(mktemp -d "$root/.build/компоновка.XXXXXXXX")
for mode in combined split; do
    modules=${!mode}
    bash "$here/проверить.sh" "$modules/FUMStructuringOperatorMemoryProbe" --исправить-журнал \
        "$work/$mode" "$here/продолжить-журнал.json"
done
cmp "$work/combined/итог.json" "$work/split/итог.json"

# Отдельная неполная карта без изменения рабочей сборки.
missing="$work/нет объекта"
for target in FUMStructuringOperatorMemory МодельГлифа; do
    mkdir -p "$missing/Modules" "$missing/$target.build"
    cp "$split/Modules/$target.swiftmodule" "$missing/Modules/"
    object="$missing/$target.build/sample.o"
    jq -n --arg path "$object" '{source:{object:$path}}' > "$missing/$target.build/output-file-map.json"
    if [[ $target == МодельГлифа ]]; then
        cp "$(jq -r '[.[]|.object // empty][0]' "$split/$target.build/output-file-map.json")" "$object"
    fi
done
if bash "$compiler" "$missing" "$work/отказ" "$here/продолжить-журнал.json"; then exit 1; fi
[[ ! -e "$work/отказ/перевод.swift" ]]
echo 'FUMA: обе компоновки совпали, неполная сборка отклонена'
