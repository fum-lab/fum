#!/bin/bash
set -euo pipefail

[[ $# -ge 3 && $# -le 4 && $1 == /* && -d $1 && $2 == /* && -f $2 &&
    $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
image=$1
kernel=$2
output=$3
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
backends="$own/../../../../fuma/packages/три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
sha256() { shasum -a 256 < "$1" | cut -d' ' -f1; }

architecture=${4:-rv64}
case $architecture in
    rv64)
        qemu=${FUMA_QEMU_RISCV64:-qemu-system-riscv64}
        machine=(-machine virt -cpu rv64 -bios default)
        kernel_sha=${FUMA_RV64_BUILT_KERNEL_SHA256:-6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127}
        profile='{"архитектура":"rv64","abi":"lp64","возможности":["i","m"]}'
        marker=FUMA:LINUX:RV64:IMAGE ;;
    x86_64)
        qemu=${FUMA_QEMU_X86_64:-qemu-system-x86_64}
        machine=(-machine pc -accel tcg)
        kernel_sha=14159c607ad9762133db41e479dafecde1d6a5fe715a8d65d292a3262e4b6bed
        profile='{"архитектура":"x86_64","abi":"sysv","возможности":["x86-64"]}'
        marker=FUMA:LINUX:X86:IMAGE ;;
    *) exit 2 ;;
esac
page="$image/$architecture.bin"
[[ $(sha256 "$kernel") == "$kernel_sha" ]]
index=$(cat "$image/индекс")
[[ $index == "sha256:$(sha256 "$image/образ.json")" ]]
selection=$(jq -er --argjson profile "$profile" '
    select(."схема" == "fum.переносимый-образ.1")
    | [."варианты"[] | select(."адрес" == 4120 and ."профиль" == $profile)]
    | select(length == 1) | .[0] | [."страница", ."входы"[-1]] | @tsv
' "$image/образ.json")
IFS=$'\t' read -r page_sha inputs_sha <<< "$selection"
[[ $inputs_sha =~ ^sha256:[0-9a-f]{64}$ && $page_sha == "sha256:$(sha256 "$page")" &&
    $(wc -c < "$page") -eq 4096 ]] || {
    printf 'Страница %s или ссылка на эталоны не соответствует индексу\n' "$architecture" >&2
    exit 1
}
inputs="$image/$inputs_sha"
if [[ -d "$image/objects" ]]; then inputs="$image/objects/$inputs_sha"; fi
[[ $inputs_sha == "sha256:$(sha256 "$inputs")" ]]
rows=$(jq -er 'length | select(. >= 1 and . <= 2047)' "$inputs")
mkdir -- "$output"

for scenario in normal mutation; do
    directory="$output/$scenario"
    mkdir -- "$directory"
    args=()
    expected="$marker:OK"
    if [[ $scenario == mutation ]]; then
        args=(--mutate)
        expected="$marker:NO"
    fi
    {
        printf '.quad %s\n' "$rows"
        /usr/bin/perl "$backends/таблица-переносимого-образа.pl" ${args[@]+"${args[@]}"} < "$inputs"
    } > "$directory/cases.S"
    if [[ $architecture == rv64 ]]; then
        "$llvm/clang" --target=riscv64-linux-gnu -march=rv64im -mabi=lp64 -mno-relax \
            -DFUMA_RV64_LINUX "-DFUMA_RV64_GRAPH_MACHINE=\"$page\"" \
            "-DFUMA_RV64_CASES=\"$directory/cases.S\"" "-DFUMA_RV64_ROW_COUNT=$rows" \
            -c "$backends/RISC-V/загрузка.S" -o "$directory/start.o"
        "$lld" -m elf64lriscv -static -e _start "$directory/start.o" -o "$directory/init"
    else
        "$llvm/clang" --target=x86_64-linux-gnu "-DFUMA_GRAPH_MACHINE=\"$page\"" \
            "-DFUMA_CASES=\"$directory/cases.S\"" "-DFUMA_ROW_COUNT=$rows" \
            -c "$own/../Ubuntu-x86_64/init-образ.S" -o "$directory/start.o"
        "$lld" -m elf_x86_64 -static -e _start "$directory/start.o" -o "$directory/init"
    fi
    [[ -z $("$llvm/llvm-nm" --undefined-only "$directory/init") ]]
    "$llvm/llvm-objcopy" --dump-section ".fuma.machine=$directory/машинная-страница.bin" "$directory/init"
    cmp -- "$page" "$directory/машинная-страница.bin"
    (cd "$directory" && printf '%s\n' init | cpio -o -H newc) |
        gzip -n > "$directory/initramfs.cpio.gz"
    /usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -no-reboot "${machine[@]}" -smp 1 -m 256M -display none -monitor none -serial stdio \
        -kernel "$kernel" -initrd "$directory/initramfs.cpio.gz" \
        -append 'console=ttyS0 rdinit=/init loglevel=0 panic=1' </dev/null > "$directory/console"
    tr -d '\r' < "$directory/console" | grep -Ex "$marker:(OK|NO)" > "$directory/результат"
    cmp <(printf '%s\n' "$expected") "$directory/результат"
    printf '%s\n' "$expected"
done
printf 'Индекс %s, страница %s, случаев %s\n' "$index" "$page_sha" "$rows"
