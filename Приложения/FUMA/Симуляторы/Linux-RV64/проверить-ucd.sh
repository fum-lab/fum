#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
if [[ $# -lt 1 || $# -gt 2 || $1 != /* || -e $1 || ${2:---подмена-журнала} != --подмена-журнала ]]; then
    printf '%s\n' 'Нужен новый абсолютный каталог результата и необязательный --подмена-журнала' >&2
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
rv64="$repo/fuma/packages/три-исполнителя/RISC-V"
kernel_url='https://deb.debian.org/debian/dists/trixie/main/installer-riscv64/20250803+deb13u8/images/netboot/debian-installer/riscv64/linux'
kernel_sha='6666d20333fbc37f4ed797cbce0e790abb73abba0c9a6ca8734e676dbbc05127'
kernel_version='6.12.117+deb13-riscv64'
if [[ -n ${FUMA_RV64_BUILT_KERNEL_SHA256:-} ]]; then
    [[ -n ${FUMA_RV64_KERNEL_PATH:-} && $FUMA_RV64_BUILT_KERNEL_SHA256 =~ ^[0-9a-f]{64}$ ]] || {
        printf '%s\n' 'Для собранного ядра нужны путь и SHA-256 из квитанции сборки' >&2
        exit 2
    }
    kernel_sha=$FUMA_RV64_BUILT_KERNEL_SHA256
    kernel_version='6.12.120-fuma'
fi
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
perl "$own/../ARM64/собрать-начальный-журнал.pl" "$output/journal.bin" "$output/queries.inc"
expected='FUMA:LINUX:RV64:OK'
if [[ $# == 2 ]]; then
    perl -0777 -i -pe '
        my $count = unpack("Q<", substr($_,8,8));
        my $journal = $_;
        my @records = grep { unpack("Q<", substr($journal,16+32*$_,8)) == 9 } 0..$count-1;
        die "missing GCB resource\n" unless @records == 1;
        my $offset = unpack("Q<", substr($_,32+32*$records[0],8));
        substr($_, $offset, 1) ^= "\x01";
    ' "$output/journal.bin"
    expected='FUMA:LINUX:RV64:NO'
fi
journal_bytes=$(wc -c < "$output/journal.bin")
node "$emitter" "$unicode/свойства.json" --свойства-ucd-гостя > "$output/properties.c"
"$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$own/../ARM64" \
    -c "$output/properties.c" -o "$output/properties.o"
"$llvm/clang" "${flags[@]}" -I "$rv64" "-DFUMA_INITIAL_QUERIES=\"$output/queries.inc\"" \
    -DFUMA_UCD_JOURNAL_BYTES="$journal_bytes" -c "$own/init.S" -o "$output/start.o"
"$llvm/clang" "${flags[@]}" -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$output/bytes.o"
"$lld" -m elf64lriscv -static --gc-sections -e _start \
    "$output/start.o" "$output/catalog.o" "$output/normalization.o" "$output/altered.o" \
    "$output/properties.o" "$output/bytes.o" -o "$output/init"
[[ -z $("$llvm/llvm-nm" --undefined-only "$output/init") ]]
# Remove host-dependent metadata from newc headers before compression.
(cd "$output" && printf '%s\n' init journal.bin | cpio -o -H newc) |
    perl -0777 -pe '
        my $offset = 0;
        my $inode = 0;
        for my $name ("init\0", "journal.bin\0", "TRAILER!!!\0") {
            die "unexpected newc header\n" unless substr($_, $offset, 6) eq "070701";
            my $size = hex substr($_, $offset+54, 8);
            my $length = hex substr($_, $offset+94, 8);
            die "unexpected newc name\n" unless substr($_, $offset+110, $length) eq $name;
            my $mode = $name eq "init\0" ? 0100755 : $name eq "journal.bin\0" ? 0100644 : 0;
            substr($_, $offset+6, 32) = sprintf "%08x%08x%016x", ++$inode, $mode, 0;
            substr($_, $offset+46, 8) = "00000000";
            substr($_, $offset+62, 16) = "0000000000000000";
            $offset = (($offset + 110 + $length + 3) & ~3) + (($size + 3) & ~3);
        }
    ' | gzip -n > "$output/initramfs.cpio.gz"

/usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -no-reboot -machine virt -cpu rv64 -smp 1 -m 256M -display none -monitor none -serial stdio \
    -bios default -kernel "$output/Image" -initrd "$output/initramfs.cpio.gz" \
    -append 'console=ttyS0 rdinit=/init panic=1' </dev/null > "$output/console"
tr -d '\r' < "$output/console" > "$output/результат.log"
grep -F "Linux version $kernel_version " "$output/результат.log"
grep -Fx "$expected" "$output/результат.log"
