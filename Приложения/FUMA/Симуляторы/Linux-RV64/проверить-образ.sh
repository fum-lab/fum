#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -d $1 && $2 == /* && -f $2 &&
    $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
image=$1
kernel=$2
output=$3
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
backends="$own/../../../../fuma/packages/три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_RISCV64:-qemu-system-riscv64}
sha256() { shasum -a 256 < "$1" | cut -d' ' -f1; }

kernel_sha=${FUMA_RV64_BUILT_KERNEL_SHA256:-6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127}
[[ $(sha256 "$kernel") == "$kernel_sha" ]]
index=$(cat "$image/индекс")
[[ $index == "sha256:$(sha256 "$image/образ.json")" ]]
selection=$(jq -er '
    select(."схема" == "fum.переносимый-образ.1")
    | [."варианты"[] | select(."адрес" == 4120 and ."профиль" ==
        {"архитектура":"rv64","abi":"lp64","возможности":["i","m"]})]
    | select(length == 1) | .[0] | [."страница", ."входы"[-1]] | @tsv
' "$image/образ.json")
IFS=$'\t' read -r page_sha inputs_sha <<< "$selection"
[[ $inputs_sha =~ ^sha256:[0-9a-f]{64}$ && $page_sha == "sha256:$(sha256 "$image/rv64.bin")" &&
    $(wc -c < "$image/rv64.bin") -eq 4096 ]] || {
    printf '%s\n' 'Страница RV64 или ссылка на эталоны не соответствует индексу' >&2
    exit 1
}
[[ $inputs_sha == "sha256:$(sha256 "$image/$inputs_sha")" ]]
rows=$(jq -er 'length | select(. >= 1 and . <= 2047)' "$image/$inputs_sha")
mkdir -- "$output"

for scenario in normal mutation; do
    directory="$output/$scenario"
    mkdir -- "$directory"
    args=()
    expected=FUMA:LINUX:RV64:IMAGE:OK
    if [[ $scenario == mutation ]]; then
        args=(--mutate)
        expected=FUMA:LINUX:RV64:IMAGE:NO
    fi
    {
        printf '.quad %s\n' "$rows"
        /usr/bin/perl "$backends/таблица-переносимого-образа.pl" ${args[@]+"${args[@]}"} < "$image/$inputs_sha"
    } > "$directory/cases.S"
    "$llvm/clang" --target=riscv64-linux-gnu -march=rv64im -mabi=lp64 -mno-relax \
        -DFUMA_RV64_LINUX "-DFUMA_RV64_GRAPH_MACHINE=\"$image/rv64.bin\"" \
        "-DFUMA_RV64_CASES=\"$directory/cases.S\"" "-DFUMA_RV64_ROW_COUNT=$rows" \
        -c "$backends/RISC-V/загрузка.S" -o "$directory/start.o"
    "$lld" -m elf64lriscv -static -e _start "$directory/start.o" -o "$directory/init"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$directory/init") ]]
    "$llvm/llvm-objcopy" --dump-section ".fuma.machine=$directory/машинная-страница.bin" "$directory/init"
    cmp -- "$image/rv64.bin" "$directory/машинная-страница.bin"
    (cd "$directory" && printf '%s\n' init | cpio -o -H newc) |
        gzip -n > "$directory/initramfs.cpio.gz"
    /usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -no-reboot -machine virt -cpu rv64 -smp 1 -m 256M -display none -monitor none -serial stdio \
        -bios default -kernel "$kernel" -initrd "$directory/initramfs.cpio.gz" \
        -append 'console=ttyS0 rdinit=/init loglevel=0 panic=1' </dev/null > "$directory/console"
    tr -d '\r' < "$directory/console" | grep -Ex 'FUMA:LINUX:RV64:IMAGE:(OK|NO)' > "$directory/результат"
    cmp <(printf '%s\n' "$expected") "$directory/результат"
    printf '%s\n' "$expected"
done
printf 'Индекс %s, страница %s, случаев %s\n' "$index" "$page_sha" "$rows"
