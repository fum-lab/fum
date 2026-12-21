#!/bin/bash
set -euo pipefail
[[ $(uname -sm) == 'Darwin arm64' ]] || exit 2
here=$(cd "$(dirname "$0")" && pwd -P)
pkg="$here/../../../Приложения/FUMA/Packages/ИсторияВерсий"
swift build --package-path "$pkg" -c release --target ИсторияВерсий
bin=$(swift build --package-path "$pkg" -c release --show-bin-path)
# В объектном файле ARM64 цель прямого вызова задаётся релокацией.
xcrun llvm-objdump -dr "$bin/ИсторияВерсий.o" | xcrun swift-demangle | awk '
/^[[:xdigit:]]+ </ {
    path = 0
    if (/<ИсторияВерсий.РедакторСИсториейFUMA\.выбратьБезНаблюдения\(_:/) path = 1
    if (/<ИсторияВерсий.РедакторСИсториейFUMA\.выбратьУказателем\(_:/) path = 2
    if (path) count[path]++
}
path && /ARM64_RELOC_BRANCH26/ {
    if (/подготовитьВыбор/) prepare[path]++
    if (/сохранитьВыбор/) save[path]++
    if (/открытьВнимание/) opened[path]++
    if (/ИсторияВниманияFUMA.*записать/) written[path]++
    if (/Внимани|СледУказанияFUMA/) observed[path]++
}
END {
    for (i = 1; i <= 2; i++) {
        printf "%s: функций %d, подготовка %d, сохранение %d, открытие %d, запись %d\n",
            (i == 1 ? "Без наблюдения" : "С наблюдением"), count[i], prepare[i], save[i], opened[i], written[i]
        if (count[i] != 1 || !prepare[i] || !save[i]) failed = 1
    }
    if (failed || observed[1] || !opened[2] || !written[2]) exit 1
}'
