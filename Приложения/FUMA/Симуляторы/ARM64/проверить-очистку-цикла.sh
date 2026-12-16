#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
[[ -f "$dir/сборка-цикла.sh" ]] || exit 32
root=$(mktemp -d "${1:?Каталог проверки}/проверка.XXXXXXXX")
trap 'rm -rf -- "$root"' EXIT
for status in 0 17; do
    run="$root/$status"
    mkdir "$run"
    if bash -eu -c '
        source "$1/сборка-цикла.sh"
        begin_cycle_build "$2"
        mkdir -p "$output/modules/out" "$output/оператор" "$output/чужой"
        touch "$output/modules/out/cache" "$output/оператор/"{граф,перевод,Граф.swift}
        touch "$output/чужой/граф" "$output/цикл.raw" "$output/гость.Image" "$output/swift-build.log"
        register_cycle_graph "$output/оператор"
        ln -s "$output/чужой" "$output/ссылка"
        if register_cycle_graph "$output/ссылка"; then exit 31; fi
        # Дочерние сборки меняют каталог вывода, но не корень очистки.
        for profile in mask load-program; do (
            output="$output/$profile"
            mkdir -p "$output/modules"
            touch "$output/modules/keep"
            if register_cycle_graph "$output/modules"; then exit 36; fi
        ); done
        output="$output/load-program"
        exit "$3"
    ' bash "$dir" "$run" "$status"; then actual=0; else actual=$?; fi
    [[ $actual == "$status" ]] || exit 33
    paths=("$run"/cycle.????????)
    result=${paths[0]}
    [[ ! -e "$result/modules" && ! -e "$result/оператор/граф" && ! -e "$result/оператор/перевод" ]] || exit 34
    for item in mask/modules/keep load-program/modules/keep оператор/Граф.swift чужой/граф цикл.raw гость.Image swift-build.log; do
        [[ -f "$result/$item" ]] || exit 35
    done
done
echo 'Сохранены результаты и коды завершения 0 и 17'
