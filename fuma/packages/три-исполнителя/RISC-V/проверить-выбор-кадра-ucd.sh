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
[[ $# == 0 || ( $# == 1 && $1 == --журнал ) ]] || exit 2
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-ucd-catalog.XXXXXXXX")

if [[ $# == 1 ]]; then
    perl "$arm64/собрать-начальный-журнал.pl" "$output/journal.bin" "$output/queries.inc"
    perl -0777 -pe '
        my $count = unpack("Q<", substr($_,8,8));
        my $journal = $_;
        my @entries = grep { unpack("Q<", substr($journal,16+32*$_,8)) == 9 } 0..$count-1;
        die "expected resource 9" unless @entries == 1;
        my $offset = unpack("Q<", substr($_,32+32*$entries[0],8));
        substr($_,$offset,1) = chr(ord(substr($_,$offset,1)) ^ 1);
    ' "$output/journal.bin" > "$output/changed.bin"
    node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/свойства.json" \
        --свойства-ucd-гостя > "$output/graph.c"
else
    node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/выбрать-кадр.json" \
        "$unicode/выбрать-кадр-входы.json" > "$output/graph.c"
fi

flags=(--target=riscv64-none-elf -march=rv64im -mabi=lp64 -mcmodel=medlow -mno-relax
    -ffreestanding -fno-builtin -fno-stack-protector -ffunction-sections -fdata-sections -O2)
"$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$arm64" -c "$output/graph.c" -o "$output/graph.o"
"$llvm/clang" "${flags[@]}" -c "$own/../среда-гостя.c" -o "$output/bytes.o"
"$llvm/clang" "${flags[@]}" -c "$own/среда-гостя.c" -o "$output/platform.o"

build_guest() {
    local variant=$1 relocations
    shift
    "$llvm/clang" "${flags[@]}" "$@" -c "$own/загрузка-интерпретатора.S" -o "$output/boot.o"
    "$lld" -m elf64lriscv --gc-sections -T "$own/размещение-интерпретатора.ld" \
        "$output/boot.o" "$output/graph.o" "$output/bytes.o" "$output/platform.o" -o "$output/$variant.elf"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$output/$variant.elf") ]]
    relocations=$("$llvm/llvm-readelf" --relocations "$output/$variant.elf")
    [[ $relocations == *"There are no relocations in this file."* ]]
}

run_guest() {
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
        -bios none -kernel "$output/$1.elf" </dev/null > "$output/$1.stdout"
}

if [[ $# == 1 ]]; then
    journal_flags=(-DFUMA_RV64_UCD_JOURNAL "-DFUMA_INITIAL_QUERIES=\"$output/queries.inc\"")
    for variant in journal changed; do
        build_guest "$variant" "${journal_flags[@]}" "-DFUMA_INITIAL_JOURNAL=\"$output/$variant.bin\""
    done
    run_guest journal
    printf 'FUMA:OK\n' | cmp - "$output/journal.stdout"
    status=0
    run_guest changed || status=$?
    [[ $status == 1 ]]
    printf 'FUMA:NO\n' | cmp - "$output/changed.stdout"
    printf 'RV64: сегментация из FUMJRN01, повторы кэша и отказ при подмене байта — %s\n' "$output"
else
    build_guest catalog -DFUMA_RV64_GRAPH_JSON
    run_guest catalog
    printf 'FUMA:OK\n' | cmp - "$output/catalog.stdout"
    printf 'RV64: общий граф выбора кадра UCD прошёл пять случаев — %s\n' "$output"
fi
