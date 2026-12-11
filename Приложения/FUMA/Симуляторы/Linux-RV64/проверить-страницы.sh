#!/bin/bash
set -euo pipefail

[[ $# -ge 3 && $# -le 4 && $1 == /* && -d $1 && $2 == /* && -f $2 &&
    $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
pages=$1
kernel=$2
output=$3
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
rv64="$own/../../../../fuma/packages/три-исполнителя/RISC-V"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
fixtures="$pages/входы-страниц"
architecture=${4:-rv64}
case $architecture in
    rv64)
        qemu=${FUMA_QEMU_RISCV64:-qemu-system-riscv64}
        machine=(-machine virt -cpu rv64 -bios default)
        kernel_sha=${FUMA_RV64_BUILT_KERNEL_SHA256:-6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127}
        refusal=FUMA:LINUX:RV64:PAGE:NO ;;
    x86_64)
        qemu=${FUMA_QEMU_X86_64:-qemu-system-x86_64}
        machine=(-machine pc -accel tcg)
        kernel_sha=14159c607ad9762133db41e479dafecde1d6a5fe715a8d65d292a3262e4b6bed
        refusal=FUMA:LINUX:X86:PAGE:NO ;;
    *) exit 2 ;;
esac
digest=$(shasum -a 256 < "$kernel")
[[ ${digest%% *} == "$kernel_sha" ]]
mkdir -- "$output"
if [[ $architecture == x86_64 ]]; then
    source_graph="$rv64/../ARM64/перестановка.json"
    graph_sha=$(shasum -a 256 < "$source_graph")
    jq -e --arg sha "${graph_sha%% *}" 'all(."рецепты"[]; ."графSHA256" == $sha)' \
        "${FUMA_PAGE_PROFILE:-"$own/../ARM64/рецепты-страницы.json"}" >/dev/null
    node "$own/../ARM64/выпустить-граф-json-a64.mjs" "$source_graph" --рецепт-страницы > "$output/graph.c"
fi
: > "$output/наблюдения.tsv"
for address in 4120 8280; do
    IFS=$'\t' read -r key recipe_crc page_crc page_sha < "$fixtures/$address/рецепт.tsv"
    [[ $key == "$address" && $recipe_crc =~ ^0x[0-9a-f]{8}$ &&
        $page_crc =~ ^0x[0-9a-f]{8}$ && $page_sha =~ ^[0-9a-f]{64}$ ]]
    builds="$output/$address"
    mkdir -- "$builds"
    recipe=("-DRECIPE_ADDRESS=$address" "-DRECIPE_CRC=$recipe_crc" "-DPAGE_CRC=$page_crc")
    if [[ $architecture == rv64 ]]; then
        "$llvm/clang" --target=riscv64-linux-gnu -march=rv64im -mabi=lp64 -mno-relax \
            -DFUMA_LINUX_PAGE -DDISK_BYTES=8704 "-DFUMA_RV64_GRAPH=\"$fixtures/граф.S\"" \
            "${recipe[@]}" -c "$rv64/пересчитать-страницу.S" -o "$builds/start.o"
        "$lld" -m elf64lriscv -static -e _start "$builds/start.o" -o "$builds/init"
    else
        "$llvm/clang" --target=x86_64-linux-gnu -O2 -ffreestanding -fno-builtin \
            -fno-stack-protector -fno-pic -Wall -Wextra -Werror -Wno-unused-function \
            -I "$own/../ARM64" -I "$own/../Ubuntu-x86_64" "${recipe[@]}" \
            -c "$output/graph.c" -o "$builds/start.o"
        "$lld" -m elf_x86_64 -static -e _start "$builds/start.o" -o "$builds/init"
    fi
    [[ -z $("$llvm/llvm-nm" --undefined-only "$builds/init") ]]
    for disk in hit journal bad-cache wrong-key corrupt missing; do
        [[ $(wc -c < "$fixtures/$address/$disk.raw") -eq 8704 ]]
        cp -- "$fixtures/$address/$disk.raw" "$builds/page.raw"
        (cd "$builds" && printf '%s\n' init page.raw | cpio -o -H newc) |
            gzip -n > "$builds/$disk.cpio.gz"
        /usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
            -no-reboot "${machine[@]}" -smp 1 -m 256M -display none -monitor none -serial stdio \
            -kernel "$kernel" -initrd "$builds/$disk.cpio.gz" \
            -append 'console=ttyS0 rdinit=/init loglevel=0 panic=1' </dev/null > "$builds/$disk.console"
        tr -d '\r' < "$builds/$disk.console" > "$builds/$disk.log"
        case $disk in
            corrupt|missing)
                grep -Fx "$refusal" "$builds/$disk.log" >/dev/null
                continue ;;
            hit) marker=H0; observation=hit ;;
            journal) marker=R8; observation=absent ;;
            bad-cache) marker=R8; observation=corrupt ;;
            *) marker=R8; observation= ;;
        esac
        perl -ne 'if (/^([a-f0-9]{8192})(4830|5238)$/) { print pack("H*", $1); print pack("H*", $2) }' \
            "$builds/$disk.log" > "$builds/$disk.reply"
        [[ $(wc -c < "$builds/$disk.reply") -eq 4098 ]]
        mode=$(tail -c 2 "$builds/$disk.reply")
        [[ $mode == "$marker" ]]
        dd if="$builds/$disk.reply" of="$builds/$disk.bin" bs=4096 count=1 2>/dev/null
        cmp "$builds/$disk.bin" "$pages/rv64-page-$address.bin"
        printf '%s  %s\n' "$page_sha" "$builds/$disk.bin" | shasum -a 256 -c -
        if [[ -n $observation ]]; then
            printf '%s\t%s\t%s\n' "$address" "$observation" "${mode:1}" >> "$output/наблюдения.tsv"
        fi
    done
done
cmp "$output/наблюдения.tsv" "$pages/наблюдения.tsv"
