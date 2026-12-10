#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && ! -e $1 ]]
output=$1
mkdir "$output"
own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
arm64="$repo/Приложения/FUMA/Симуляторы/ARM64"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}

jq -e '."схема" == "fum.a64-рецепт-полей.1" and (."слова"|type)=="array"' "$own/рецепт-слов-aarch64.json" >/dev/null
jq -c '."слова"' "$own/рецепт-слов-aarch64.json" |
    /usr/bin/perl -MJSON::PP -0777 -ne '
        my $words = decode_json($_);
        print pack("V", scalar @$words);
        for my $fields (@$words) {
            print pack("V", scalar @$fields);
            for my $field (@$fields) {
                die "invalid field" unless ref($field) eq "ARRAY" && @$field == 3
                    && !grep { !defined || !/\A[0-9]+\z/ || $_ > 4294967295 } @$field;
                print pack("V3", @$field);
            }
        }
    ' > "$output/рецепт.bin"

assemble() {
    local target=$1 source=$2 name=$3
    shift 3
    "$llvm/clang" --target="$target" "$@" -c "$source" -o "$output/$name.o"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$output/$name.o") ]]
    local relocations
    relocations=$("$llvm/llvm-readelf" --relocations "$output/$name.o")
    [[ "$relocations" == *"There are no relocations"* ]]
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/$name.o" "$output/$name.bin"
}

guest_rv64() {
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults         -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio         -bios none -kernel "$1" </dev/null
}

assemble riscv64-none-elf "$own/сборка-слов-aarch64.S" rv64     -march=rv64im -mabi=lp64 "-DFUMA_AARCH64_RECIPE=\"$output/рецепт.bin\""
guest_rv64 "$output/rv64.bin" > "$output/aarch64.bin"

cat > "$output/эталон.S" <<'ASSEMBLY'
.text
add x0, x0, x1
mul x0, x0, x2
ret
.balign 4096, 0
ASSEMBLY
assemble aarch64-none-elf "$output/эталон.S" эталон
cmp "$output/aarch64.bin" "$output/эталон.bin"

# Подмена затрагивает последнее поле всего рецепта. При отказе UART остаётся пустым.
cp "$output/рецепт.bin" "$output/подмена.bin"
size=$(wc -c < "$output/подмена.bin")
printf '\001' | dd of="$output/подмена.bin" bs=1 seek=$((size - 12)) conv=notrunc 2>/dev/null
reject_recipe() {
    local recipe=$1 name=$2 status=0
    assemble riscv64-none-elf "$own/сборка-слов-aarch64.S" "$name" \
        -march=rv64im -mabi=lp64 "-DFUMA_AARCH64_RECIPE=\"$recipe\""
    guest_rv64 "$output/$name.bin" > "$output/$name.stdout" || status=$?
    [[ $status == 1 && ! -s "$output/$name.stdout" ]]
}
reject_recipe "$output/подмена.bin" rv64-контроль
: > "$output/отсутствующий-рецепт.bin"
reject_recipe "$output/отсутствующий-рецепт.bin" rv64-без-рецепта

cat > "$output/входы.S" <<'ASSEMBLY'
.quad 2, 3, 4, 20, 3
.quad -7, 2, 8, -40, 2
.quad 7, -7, 99, 0, -7
ASSEMBLY
assemble aarch64-none-elf "$arm64/загрузка.S" внешний-код     -I "$arm64" -DFUMA_VZ -DFUMA_EXPECTED=0 "-DFUMA_CASES=\"$output/входы.S\""     "-DFUMA_GRAPH_MACHINE=\"$output/aarch64.bin\""
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors     "$arm64/../VZ/Машина.swift" -o "$output/vz"
codesign --force --sign - --entitlements "$arm64/../vz.plist" "$output/vz"
"$output/vz" --проверить-arm64 "$output/внешний-код.bin" > "$output/исполнение.stdout"
cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$output/исполнение.stdout"
printf 'RV64 выпустил и AArch64 исполнил %s байт, SHA-256 %s\n' \
    "$(wc -c < "$output/aarch64.bin" | tr -d '[:space:]')" \
    "$(shasum -a 256 < "$output/aarch64.bin" | cut -d' ' -f1)"
