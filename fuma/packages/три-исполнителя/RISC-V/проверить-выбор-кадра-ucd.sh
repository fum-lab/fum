#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
arm64="$repo/Приложения/FUMA/Симуляторы/ARM64"
unicode="$repo/fuma/packages/правила-unicode"
build=${FUMA_RV64_OUTPUT:-"$repo/.fum-sdk"}
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-ucd-catalog.XXXXXXXX")

node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/выбрать-кадр.json" \
    "$unicode/выбрать-кадр-входы.json" > "$output/graph.c"
flags=(--target=riscv64-none-elf -march=rv64im -mabi=lp64 -mcmodel=medlow -mno-relax
    -ffreestanding -fno-builtin -fno-stack-protector -ffunction-sections -fdata-sections -O2)
"$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$arm64" -c "$output/graph.c" -o "$output/graph.o"
"$llvm/clang" "${flags[@]}" -DFUMA_RV64_GRAPH_JSON -c "$own/загрузка-интерпретатора.S" -o "$output/boot.o"
"$llvm/clang" "${flags[@]}" -c "$own/../среда-гостя.c" -o "$output/bytes.o"
"$llvm/clang" "${flags[@]}" -c "$own/среда-гостя.c" -o "$output/platform.o"
"$lld" -m elf64lriscv --gc-sections -T "$own/размещение-интерпретатора.ld" \
    "$output/boot.o" "$output/graph.o" "$output/bytes.o" "$output/platform.o" -o "$output/catalog.elf"
[[ -z $("$llvm/llvm-nm" --undefined-only "$output/catalog.elf") ]]
relocations=$("$llvm/llvm-readelf" --relocations "$output/catalog.elf")
[[ $relocations == *"There are no relocations in this file."* ]]
/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
    -bios none -kernel "$output/catalog.elf" </dev/null | cmp <(printf 'FUMA:OK\n') -
printf 'RV64: общий граф выбора кадра UCD прошёл пять случаев — %s\n' "$output"
