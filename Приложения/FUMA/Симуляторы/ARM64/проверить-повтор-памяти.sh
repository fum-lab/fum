#!/bin/bash
set -euo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd -P)
graph="$here/../../../../fuma/packages/внимание/сверить-повтор.fuma"
llvm=${FUMA_LLVM:-/opt/homebrew/opt/llvm/bin}
ld=${FUMA_LLD:?Укажите абсолютный путь к ld.lld или lld}
[[ "$ld" = /* && -x "$ld" ]] || exit 2
link=("$ld")
if [[ ${ld##*/} == lld ]]; then link+=(-flavor gnu); fi
work=$(mktemp -d "${TMPDIR:-/tmp}/fuma-replay.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
jq -e 'if length == 13 and .[0]."ожидание" == 1 then . else error("Нет положительного примера") end' "$here/повтор-памяти.json" > ok.json
jq '.[0]."ожидание" = 0' ok.json > changed.json
for variant in ok changed; do
    node "$here/выпустить-граф-json-a64.mjs" "$graph" "$variant.json" > graph.c
    "$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -ffreestanding -fno-builtin \
        -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror -I "$here" -c graph.c -o graph.o
    rejection=()
    if [[ $variant == changed ]]; then rejection=(-DFUMA_GRAPH_REJECTION=1); fi
    "$llvm/clang" --target=aarch64-none-elf ${rejection[@]+"${rejection[@]}"} -c "$here/загрузка-графа-json-a64.S" -o boot.o
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o -o graph.elf
    "$llvm/llvm-objcopy" -O binary graph.elf graph.Image
    perl -e 'alarm 12; exec @ARGV or die $!' qemu-system-aarch64 -machine virt -cpu cortex-a72 \
        -accel tcg -m 128M -nodefaults -display none -nic none -monitor none -serial none -kernel graph.Image
    echo "FUMOS ARM64 $variant PASS"
done
