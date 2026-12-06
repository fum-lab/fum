#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
build="$repo/.fum-sdk"
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-abi.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT

"$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
    -c "$own/проба-abi.S" -o "$output/гость.o"
relocations=$("$llvm/llvm-readelf" --relocations "$output/гость.o")
[[ "$relocations" == *"There are no relocations in this file."* ]]
"$llvm/llvm-objcopy" -O binary --only-section=.text "$output/гость.o" "$output/гость.bin"
/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
    -bios none -kernel "$output/гость.bin" </dev/null | cmp <(printf 'FUMA:OK\n') -
printf '%s\n' 'RV64: пары буферов, стек и отказ по размеру проверены'
