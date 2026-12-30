#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
core="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
swiftc=${FUMA_SWIFTC:?Укажите путь к swiftc из проверенного комплекта Embedded Swift}
swift_bin=$(cd "$(dirname "$swiftc")" && pwd -P)
source "$own/../компоновщик-elf.sh.inc"
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
target=riscv64-none-none-eabi
lib="$swift_bin/../lib/swift/embedded/$target"
build="$repo/.fum-sdk"
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-проверка-разбора.XXXXXXXX")
host_build="$build/граф-три-исполнителя"
swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
    --scratch-path "$host_build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
probe="$host_build/debug/FUMStructuringOperatorMemoryProbe"
counts=$(bash "$own/../подготовить-гостевые-эталоны.sh" "$probe" "$output")
read -r graph_index index <<< "$counts"

"$swiftc" -enable-experimental-feature Embedded -enable-experimental-feature Extern -wmo \
    -target "$target" -parse-as-library -package-name FUM \
    -Osize -Xfrontend -function-sections -emit-object -o "$output/разбор.o" \
    "$core/ЗакрытыйРазбор.swift" "$core/ПределыИсполнения.swift" "$core/ГрафJSON.swift" \
    "$core/КодированиеУзлаJSON.swift" "$core/ВычислениеГрафаJSON.swift" "$core/ПоискГрафем.swift" "$core/КомпозицияОпределений.swift" \
    "$own/ПробаРазбора.swift" "$own/../ВычислительГостя.swift"
clang_flags=(--target=riscv64-none-elf -march=rv64imafdc -mabi=lp64 -ffreestanding
    -fno-builtin -O2 -Wall -Wextra -Werror)
"$llvm/clang" "${clang_flags[@]}" -c "$own/../среда-гостя.c" -o "$output/общая-среда.o"
for source in среда-гостя арифметика-среды; do
    "$llvm/clang" "${clang_flags[@]}" -c "$own/$source.c" -o "$output/$source.o"
done
embedded_libraries=("$lib/libswiftEmbeddedPlatformPOSIX.a" "$lib/libswiftUnicodeDataTables.a")
if [[ -f "$lib/libswiftCore.a" ]]; then
    embedded_libraries+=("$lib/libswiftCore.a")
fi
run_guest_suite() {
local cases=$1 count=$2 image=$3 seconds=$4
shift 4
"$llvm/clang" --target=riscv64-none-elf -march=rv64imafdc_zicsr_zifencei -mabi=lp64 -mno-relax \
    "-DFUMA_GUEST_CASES=\"$output/$cases.S\"" \
    "-DFUMA_GUEST_COUNT=$count" \
    "$@" -c "$own/загрузка-интерпретатора.S" -o "$output/загрузка.o"
"${fuma_elf_link[@]}" -m elf64lriscv -T "$own/размещение-интерпретатора.ld" --gc-sections \
    -o "$output/$image.elf" "$output/загрузка.o" "$output/разбор.o" "$output/среда-гостя.o" \
    "$output/общая-среда.o" "$output/арифметика-среды.o" "${embedded_libraries[@]}"

# Таймер остаётся у родителя, поскольку QEMU переустанавливает обработчики.
/usr/bin/perl -e '
    my $seconds = shift @ARGV;
    my $pid = fork(); defined $pid or die "fork: $!";
    unless ($pid) { exec @ARGV or die "exec: $!"; }
    $SIG{ALRM} = sub { kill 9, $pid; waitpid($pid, 0); die "QEMU: истекло время пробы\n"; };
    alarm $seconds;
    waitpid($pid, 0) == $pid or die "waitpid: $!";
    exit(($? & 127) ? 128 + ($? & 127) : $? >> 8);
' "$seconds" "$qemu" -no-user-config -nodefaults -machine virt -cpu rv64 -smp 1 -m 128M \
    -display none -monitor none -serial stdio -bios none -kernel "$output/$image.elf" </dev/null |
    cmp <(printf 'FUMA:OK\n') -
}
run_guest_suite эталоны "$index" гость 15
sha="$repo/Зависимости/libgit2/src/util/hash/rfc6234"
"$llvm/clang" "${clang_flags[@]}" -DFUMA_DIGEST_ONLY -I "$sha" -c "$repo/Приложения/FUMA/Симуляторы/ARM64/отпечаток-программы.c" -o "$output/nfc-digest.o"
"$llvm/clang" "${clang_flags[@]}" -I "$sha" -c "$sha/sha224-256.c" -o "$output/nfc-sha.o"
embedded_libraries+=("$output/nfc-digest.o" "$output/nfc-sha.o")
while read -r tag chain_count <&3; do
    run_guest_suite "поиск-$tag" "$chain_count" "поиск-$tag" 45 -DFUMA_GUEST_TRANSFER
    printf 'RV64: проверена передача результата поиска %s\n' "$tag"
done 3< "$output/цепочки-поиска"
printf 'RV64: прошли разбор, проверка графа и сверка %d графов на %d входах\n' "$graph_index" "$index"
