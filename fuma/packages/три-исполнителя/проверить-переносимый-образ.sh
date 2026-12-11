#!/bin/bash
set -euo pipefail

[[ $# -ge 1 && $# -le 2 && $1 == /* && -x $1 ]] || exit 2
if [[ $# == 2 ]]; then
    [[ $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
fi
probe=$1
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$here/../../.." && pwd -P)
arm="$repo/Приложения/FUMA/Симуляторы/ARM64"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT

bash "$here/собрать-переносимый-образ.sh" "$probe" "$temp/first"
bash "$here/собрать-переносимый-образ.sh" "$probe" "$temp/second"
diff -qr "$temp/first" "$temp/second"
digest=$(shasum -a 256 < "$temp/first/образ.json")
index="sha256:${digest%% *}"
emitter="$here/выпустить-машинную-страницу.sh"
for arch in aarch64 rv64 x86_64; do
    cp -R "$temp/first" "$temp/$arch"
    page=$(jq -er --arg arch "$arch" '."варианты"[]|select(."профиль"."архитектура"==$arch)|."страница"' "$temp/$arch/образ.json")
    mv "$temp/$arch/objects/$page" "$temp/$arch.original"
done
a64='{"архитектура":"aarch64","abi":"aapcs64","возможности":["a64"]}'
rv64='{"архитектура":"rv64","abi":"lp64","возможности":["i","m"]}'
x86_64='{"архитектура":"x86_64","abi":"sysv","возможности":["x86-64"]}'
"$probe" открыть-страницу-образа "$temp/aarch64" "$index" "$a64" 4120 "$emitter" "$temp/aarch64.bin"
"$probe" открыть-страницу-образа "$temp/rv64" "$index" "$rv64" 4120 "$emitter" "$temp/rv64.bin"
"$probe" открыть-страницу-образа "$temp/x86_64" "$index" "$x86_64" 4120 "$emitter" "$temp/x86_64.bin"
cmp "$temp/aarch64.bin" "$temp/aarch64.original"
cmp "$temp/rv64.bin" "$temp/rv64.original"
cmp "$temp/x86_64.bin" "$temp/x86_64.original"

if "$probe" открыть-страницу-образа "$temp/rv64" "$index" \
    '{"архитектура":"rv64","abi":"lp64","возможности":["i"]}' 4120 "$emitter" "$temp/непригодный.bin" \
    > "$temp/отказ.stdout" 2> "$temp/отказ.stderr"; then exit 1; fi
[[ ! -e "$temp/непригодный.bin" && ! -s "$temp/отказ.stdout" ]]
grep -Fx 'error: несовместимыйПрофиль' "$temp/отказ.stderr" >/dev/null

# Общая закреплённая таблица значений и признаков отказа.
fixtures=$(jq -er '."варианты"[0]."входы"[-1]' "$temp/first/образ.json")
jq -e --arg fixtures "$fixtures" 'all(."варианты"[]; ."входы"[-1] == $fixtures)' "$temp/first/образ.json" >/dev/null
digest=$(shasum -a 256 < "$temp/first/objects/$fixtures")
[[ $fixtures == "sha256:${digest%% *}" ]]
/usr/bin/perl "$here/таблица-переносимого-образа.pl" < "$temp/first/objects/$fixtures" > "$temp/cases-a64.S"
rows=$(wc -l < "$temp/cases-a64.S" | tr -d '[:space:]')
[[ $rows -gt 0 ]]
{
    printf '.quad %s\n' "$rows"
    cat "$temp/cases-a64.S"
} > "$temp/cases-rv64.S"

"$llvm/clang" --target=aarch64-none-elf -c "$arm/загрузка.S" -I "$arm" \
    -DFUMA_VZ -DFUMA_EXPECTED=0 "-DFUMA_CASES=\"$temp/cases-a64.S\"" \
    "-DFUMA_GRAPH_MACHINE=\"$temp/aarch64.bin\"" -o "$temp/apple.o"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$temp/apple.o" "$temp/apple.bin"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    "$arm/../VZ/Машина.swift" -o "$temp/vz"
codesign --force --sign - --entitlements "$arm/../vz.plist" "$temp/vz"
"$temp/vz" --проверить-arm64 "$temp/apple.bin" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -

"$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
    "-DFUMA_RV64_GRAPH_MACHINE=\"$temp/rv64.bin\"" "-DFUMA_RV64_CASES=\"$temp/cases-rv64.S\"" \
    "-DFUMA_RV64_ROW_COUNT=$rows" -c "$here/RISC-V/загрузка.S" -o "$temp/qemu.o"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$temp/qemu.o" "$temp/qemu.bin"
/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
    -bios none -kernel "$temp/qemu.bin" </dev/null | cmp <(printf 'FUMA:OK\n') -
printf 'Один индекс %s, восстановленные 4096 байт на узел, по %s случаев в Apple VM и QEMU\n' "$index" "$rows"
if [[ $# == 2 ]]; then
    mkdir -- "$2"
    cp -- "$temp/first/образ.json" "$temp/rv64.bin" "$temp/x86_64.bin" "$temp/first/objects/$fixtures" "$2/"
    printf '%s\n' "$index" > "$2/индекс"
fi
