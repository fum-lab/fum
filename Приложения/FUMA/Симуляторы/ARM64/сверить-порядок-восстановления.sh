#!/bin/bash
set -euo pipefail

if [[ $# != 1 || $1 != /* || -e $1 || -L $1 ]]; then
    echo "Использование: $0 /новый/каталог" >&2
    exit 2
fi
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
arm="$root/Приложения/FUMA/Симуляторы/ARM64"
rv="$root/fuma/packages/три-исполнителя/RISC-V"
mkdir "$1"
out=$(cd "$1" && pwd -P)
export FUMA_A64_OUTPUT="$out/vz"
unset FUMA_A64_GRAPH_PROBE

/usr/bin/time -p bash "$rv/сверить.sh" --страницы "$out/rv64" 2>&1 | tee "$out/rv64.log"
/usr/bin/time -p bash "$arm/проверить.sh" --подготовить-vz 2>&1 | tee "$out/подготовка-vz.log"
export FUMA_A64_GRAPH_PROBE="$FUMA_A64_OUTPUT/FUMStructuringOperatorMemoryProbe"
map="$FUMA_A64_OUTPUT/карта-ram.json"
bash "$arm/проверить.sh" --vz-дерево-устройств --квитанция-ram > "$map"
for address in 4120 8280; do
    /usr/bin/time -p bash "$arm/проверить.sh" --vz-подкачка-или-пересчёт --окно-fumos "$map" \
        --квитанция --адрес-результата "$address" > "$FUMA_A64_OUTPUT/receipt-$address.json" \
        2> "$out/vz-$address.log"
done
/usr/bin/time -p bash "$arm/проверить-страницу-unix.sh" "$FUMA_A64_GRAPH_PROBE" \
    --сверить-порядок "$out/rv64" "$FUMA_A64_OUTPUT" 2>&1 | tee "$out/сравнение.log"
