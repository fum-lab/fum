#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_ARM64:-/opt/homebrew/bin/qemu-system-aarch64}
output="$repo/.fum-sdk/голая-машина-arm64"
mkdir -p "$output"

"$llvm_bin/clang" --target=aarch64-none-elf \
    -I "$repo/fuma/packages/три-исполнителя/ARM64" \
    -c "$source_dir/загрузка.S" -o "$output/загрузка.o"
relocations=$("$llvm_bin/llvm-readelf" --relocations "$output/загрузка.o")
[[ "$relocations" == *"There are no relocations in this file."* ]]
"$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$output/загрузка.o" "$output/образ"

actual=$(/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" \
    -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
    -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
    -no-reboot -kernel "$output/образ" </dev/null)
if [[ "$actual" != "FUMA:11" ]]; then
    printf 'Ожидалось FUMA:11, получено %q\n' "$actual" >&2
    exit 1
fi
printf '%s\n' "$actual"
