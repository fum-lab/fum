#!/bin/bash
set -euo pipefail
umask 077
dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(mktemp -d "${1:?Каталог сборки}/repeat.XXXXXXXX")
echo "$root"
items=(решение-диска.Image правила-диска.Image meter-start.raw meter-six.raw next-reference.raw)
for run in a b; do
    mkdir "$root/$run"
    bash "$dir/проверить-цикл-выпуска.sh" "$root/$run" > "$root/$run/log" 2> "$root/$run/err" || {
        tail -5 "$root/$run/log" "$root/$run/err" >&2
        exit 1
    }
    paths=("$root/$run"/cycle.????????)
    [[ ${#paths[@]} == 1 && -d ${paths[0]} ]]
    out=${paths[0]}
    [[ ! -e "$out/modules" ]]
    find "$out" -type f \( -name граф -o -name перевод \) > "$root/$run/остаток"
    [[ ! -s "$root/$run/остаток" ]]
    for item in "${items[@]}"; do
        [[ -s "$out/$item" && -f "$out/$item" && ! -L "$out/$item" ]]
        if [[ $run == b ]]; then
            cmp "$first/$item" "$out/$item"
            shasum -a 256 "$out/$item"
        fi
    done
    if [[ $run == a ]]; then first=$out; fi
    du -sh "$out"
done
