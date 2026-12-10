#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
if [[ $# != 1 || $1 != /* || -e $1 ]]; then
    printf '%s\n' 'Нужен новый абсолютный каталог результата' >&2
    exit 2
fi
output=$1
for tool in node jq curl shasum cpio gzip perl; do
    command -v "$tool" >/dev/null || { printf 'Нужна команда %s\n' "$tool" >&2; exit 2; }
done
llvm=${FUMA_LLVM_BIN:-}
if [[ -z $llvm ]]; then
    if [[ -x /opt/homebrew/opt/llvm/bin/clang ]]; then
        llvm=/opt/homebrew/opt/llvm/bin
    else
        clang=$(command -v clang) || { printf 'Нужен Clang с целью RV64\n' >&2; exit 2; }
        llvm=$(dirname "$clang")
    fi
fi
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_RISCV64:-qemu-system-riscv64}
for tool in "$llvm/clang" "$llvm/llvm-nm" "$lld" "$qemu"; do
    command -v "$tool" >/dev/null || { printf 'Нужна команда %s\n' "$tool" >&2; exit 2; }
done
emitter="$own/../ARM64/выпустить-граф-json-a64.mjs"
unicode="$repo/fuma/packages/правила-unicode"
kernel_url='https://deb.debian.org/debian/dists/trixie/main/installer-riscv64/20250803+deb13u8/images/netboot/debian-installer/riscv64/linux'
kernel_sha='6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127'
mkdir -p "$(dirname "$output")"
mkdir "$output"
if [[ -n ${FUMA_RV64_KERNEL_PATH:-} ]]; then
    cp "$FUMA_RV64_KERNEL_PATH" "$output/Image"
else
    curl -fLSs --retry 2 --max-time 300 "$kernel_url" -o "$output/Image"
fi
(cd "$output" && printf '%s  Image\n' "$kernel_sha" | shasum -a 256 -c -)

flags=(--target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax
    -ffreestanding -fno-builtin -fno-stack-protector -ffunction-sections -fdata-sections -O2)
build_graph() {
    local name=$1 definition=$2 cases=$3
    node "$emitter" "$definition" "$cases" > "$output/$name.c"
    "$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$own/../ARM64" \
        "-Dfuma_check_graph=fuma_check_$name" -c "$output/$name.c" -o "$output/$name.o"
}
build_graph catalog "$unicode/выбрать-кадр.json" "$unicode/выбрать-кадр-входы.json"
normalization="$unicode/поток-нормализации.json"
cases="$unicode/нормализация-гость-входы.json"
build_graph normalization "$normalization" "$cases"
jq '.[0]."ожидание"."выход" = "65,778,"' "$cases" > "$output/altered.json"
build_graph altered "$normalization" "$output/altered.json"
"$llvm/clang" "${flags[@]}" -c "$own/init.S" -o "$output/start.o"
"$llvm/clang" "${flags[@]}" -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$output/bytes.o"
"$lld" -m elf64lriscv -static --gc-sections -e _start \
    "$output/start.o" "$output/catalog.o" "$output/normalization.o" "$output/altered.o" "$output/bytes.o" -o "$output/init"
[[ -z $("$llvm/llvm-nm" --undefined-only "$output/init") ]]
# Canonicalize the single newc file header before compression.
(cd "$output" && printf '%s\n' init | cpio -o -H newc) |
    perl -0777 -pe '
        die "unexpected newc header\n" unless /^070701/ && substr($_, 110, 5) eq "init\0";
        substr($_, 6, 32) = "00000001000081ed0000000000000000"; # inode, mode, uid, gid
        substr($_, 46, 8) = "00000000";                       # mtime
        substr($_, 62, 16) = "0000000000000000";               # host device
    ' | gzip -n > "$output/initramfs.cpio.gz"

/usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -no-reboot -machine virt -cpu rv64 -smp 1 -m 256M -display none -monitor none -serial stdio \
    -bios default -kernel "$output/Image" -initrd "$output/initramfs.cpio.gz" \
    -append 'console=ttyS0 rdinit=/init panic=1' </dev/null > "$output/console"
tr -d '\r' < "$output/console" > "$output/результат.log"
grep -E 'Linux version .*riscv64' "$output/результат.log"
grep -Fx 'FUMA:LINUX:RV64:OK' "$output/результат.log"
