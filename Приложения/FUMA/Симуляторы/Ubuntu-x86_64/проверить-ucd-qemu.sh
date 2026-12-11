#!/bin/bash
set -euo pipefail

own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$own/../../../.." && pwd -P)
[[ $# -ge 1 && $# -le 2 && $1 == /* && ! -e $1 && ! -L $1 &&
    ${2:---подмена-журнала} == --подмена-журнала ]] || exit 2
out=$1
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_X86_64:-qemu-system-x86_64}
for tool in "$llvm/clang" "$llvm/llvm-nm" "$lld" "$qemu" jq node cpio gzip curl; do
    command -v "$tool" >/dev/null
done
mkdir -- "$out"
if [[ -n ${FUMA_X86_KERNEL_PATH:-} ]]; then
    cp -- "$FUMA_X86_KERNEL_PATH" "$out/linux"
else
    curl -fLSs --retry 2 --max-time 120 \
        https://deb.debian.org/debian/dists/trixie/main/installer-amd64/current/images/netboot/debian-installer/amd64/linux \
        -o "$out/linux"
fi
(cd "$out" && printf '%s  linux\n' 14159c607ad9762133db41e479dafecde1d6a5fe715a8d65d292a3262e4b6bed |
    shasum -a 256 -c -)
unicode="$repo/fuma/packages/правила-unicode"
arm="$own/../ARM64"
flags=(--target=x86_64-linux-gnu -O2 -ffreestanding -fno-builtin -fno-stack-protector
    -fno-pic -ffunction-sections -fdata-sections)
build_graph() {
    local name=$1 definition=$2 cases=$3
    node "$arm/выпустить-граф-json-a64.mjs" "$definition" "$cases" > "$out/$name.c"
    "$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$arm" \
        "-Dfuma_check_graph=fuma_check_$name" -c "$out/$name.c" -o "$out/$name.o"
}
normalization="$unicode/поток-нормализации.json"
variants="$unicode/нормализация-гость-входы.json"
build_graph catalog "$unicode/выбрать-кадр.json" "$unicode/выбрать-кадр-входы.json"
build_graph normalization "$normalization" "$variants"
jq '.[0]."ожидание"."выход" = "65,778,"' "$variants" > "$out/altered.json"
build_graph altered "$normalization" "$out/altered.json"
bash "$own/../подготовить-журнал-ucd.sh" "$out/journal.bin" "$out/queries.inc"
expected=FUMA:LINUX:X86:OK
if [[ $# == 2 ]]; then
    perl "$own/../подменить-ресурс-ucd.pl" "$out/journal.bin"
    expected=FUMA:LINUX:X86:CRC
fi
journal_bytes=$(wc -c < "$out/journal.bin")
node "$arm/выпустить-граф-json-a64.mjs" "$unicode/свойства.json" --свойства-ucd-гостя > "$out/properties.c"
printf '%s\n' '#include "журнал-ucd.h"' >> "$out/properties.c"
"$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$arm" -I "$own" \
    -c "$out/properties.c" -o "$out/properties.o"
"$llvm/clang" "${flags[@]}" "-DFUMA_INITIAL_QUERIES=\"$out/queries.inc\"" \
    -DFUMA_UCD_JOURNAL_BYTES="$journal_bytes" -c "$own/init-ucd.S" -o "$out/start.o"
"$llvm/clang" "${flags[@]}" -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$out/bytes.o"
"$lld" -m elf_x86_64 --gc-sections -static -e _start "$out/start.o" "$out/catalog.o" \
    "$out/normalization.o" "$out/altered.o" "$out/properties.o" "$out/bytes.o" -o "$out/init"
[[ -z $("$llvm/llvm-nm" --undefined-only "$out/init") ]]
(cd "$out" && printf '%s\n' init journal.bin | cpio -o -H newc) | gzip -n > "$out/initramfs.cpio.gz"

/usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$qemu" -accel tcg \
    -nodefaults -no-reboot -machine pc -smp 1 -m 256M -display none -monitor none -serial stdio \
    -kernel "$out/linux" -initrd "$out/initramfs.cpio.gz" -append 'console=ttyS0 rdinit=/init panic=1' \
    </dev/null > "$out/console"
tr -d '\r' < "$out/console" > "$out/результат.log"
grep -F 'Linux version 6.12.117+deb13-amd64 ' "$out/результат.log"
grep -Fx "$expected" "$out/результат.log"
