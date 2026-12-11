#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -d $1 && $2 == /* && -f $2 &&
    $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
pages=$1
kernel=$2
output=$3
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
rv64="$own/../../../../fuma/packages/три-исполнителя/RISC-V"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_RISCV64:-qemu-system-riscv64}
fixtures="$pages/входы-страниц"
kernel_sha=${FUMA_RV64_BUILT_KERNEL_SHA256:-6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127}
digest=$(shasum -a 256 < "$kernel")
[[ ${digest%% *} == "$kernel_sha" ]]
mkdir -- "$output"
: > "$output/наблюдения.tsv"
for address in 4120 8280; do
    IFS=$'\t' read -r key recipe_crc page_crc page_sha < "$fixtures/$address/рецепт.tsv"
    [[ $key == "$address" && $recipe_crc =~ ^0x[0-9a-f]{8}$ &&
        $page_crc =~ ^0x[0-9a-f]{8}$ && $page_sha =~ ^[0-9a-f]{64}$ ]]
    builds="$output/$address"
    mkdir -- "$builds"
    "$llvm/clang" --target=riscv64-linux-gnu -march=rv64im -mabi=lp64 -mno-relax \
        -DFUMA_LINUX_PAGE -DDISK_BYTES=8704 "-DFUMA_RV64_GRAPH=\"$fixtures/граф.S\"" \
        "-DRECIPE_ADDRESS=$address" "-DRECIPE_CRC=$recipe_crc" "-DPAGE_CRC=$page_crc" \
        -c "$rv64/пересчитать-страницу.S" -o "$builds/start.o"
    "$lld" -m elf64lriscv -static -e _start "$builds/start.o" -o "$builds/init"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$builds/init") ]]
    for disk in hit journal bad-cache wrong-key corrupt missing; do
        [[ $(wc -c < "$fixtures/$address/$disk.raw") -eq 8704 ]]
        cp -- "$fixtures/$address/$disk.raw" "$builds/page.raw"
        (cd "$builds" && printf '%s\n' init page.raw | cpio -o -H newc) |
            gzip -n > "$builds/$disk.cpio.gz"
        /usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
            -no-reboot -machine virt -cpu rv64 -smp 1 -m 256M -display none -monitor none -serial stdio \
            -bios default -kernel "$kernel" -initrd "$builds/$disk.cpio.gz" \
            -append 'console=ttyS0 rdinit=/init loglevel=0 panic=1' </dev/null > "$builds/$disk.console"
        tr -d '\r' < "$builds/$disk.console" > "$builds/$disk.log"
        case $disk in
            corrupt|missing)
                grep -Fx 'FUMA:LINUX:RV64:PAGE:NO' "$builds/$disk.log" >/dev/null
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
