#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
core="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
swiftc=${FUMA_SWIFTC:?Укажите путь к swiftc из проверенного комплекта Embedded Swift}
swift_bin=$(cd "$(dirname "$swiftc")" && pwd -P)
lld=${FUMA_LLD:-"$swift_bin/ld.lld"}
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
catalog="$own/../ARM64/эталоны.json"
names=$(jq -er '
    if type == "array" and length > 0
       and all(.[]; (."граф" | strings | test("^[a-zа-яё][a-zа-яё0-9-]*$")) == true)
       and length == (unique_by(."граф") | length)
    then .[]."граф"
    else error("Неверный перечень эталонов")
    end' "$catalog")

record() {
    local input=$1 answer expected status=0
    if answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1); then
        expected=$(jq -er '."результат"."значение" | strings' <<< "$answer")
    else
        [[ $? == 1 ]]
        status=1
        expected=$(jq -er '."код" | strings' <<< "$answer")
    fi
    printf '%s' "$input" > "$output/вход-$index"
    printf '%s' "$expected" > "$output/ответ-$index"
    printf '    .quad .Lgraph_fixture_%d\n' "$graph_index"
    printf '    .word %d, %d, %d, %d\n' "$graph_size" "${#input}" "$status" "$(wc -c < "$output/ответ-$index")"
    printf '    .incbin "%s"\n    .incbin "%s"\n    .balign 8\n' "$output/вход-$index" "$output/ответ-$index"
    index=$((index + 1))
}

index=0
graph_index=0
while IFS= read -r name; do
    graph="$own/../ARM64/$name.json"
    cases="$own/../ARM64/$name-входы.json"
    case $name in
        программа) graph="$own/../программа.json"; cases="$own/../входы.json" ;;
        произведение|перестановка) cases="$own/../входы.json" ;;
    esac
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
        print JSON::PP->new->utf8->canonical->encode(decode_json($_)->{"шаги"}[0]{"аргументы"}{"граф"});
    ' "$graph" > "$output/граф-$graph_index"
    graph_size=$(wc -c < "$output/граф-$graph_index")
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
        my $cases = decode_json($_);
        ref($cases) eq "ARRAY" && @$cases > 0 or die "empty fixture";
        for my $case (@$cases) {
            my $input = $case->{"вход"};
            ref($input) eq "ARRAY" && @$input == 3 && !grep { !defined || !/\A-?[0-9]+\z/ } @$input
                or die "expected three signed integers";
            print "[", join(",", @$input), "]\n";
        }
    ' "$cases" > "$output/входы.jsonl"
    IFS=, read -r a b c < "$output/входы.jsonl"
    a=${a#\[}
    c=${c%\]}
    while IFS= read -r input; do
        record "$input"
    done < "$output/входы.jsonl"
    for edge in -1000001 1000001 -9223372036854775808 9223372036854775807; do
        record "[$edge,$b,$c]"
        record "[$a,$edge,$c]"
        record "[$a,$b,$edge]"
    done
    graph_index=$((graph_index + 1))
done <<< "$names" > "$output/эталоны.S"
[[ $index -gt 0 ]]
for ((i = 0; i < graph_index; i++)); do
    printf '.Lgraph_fixture_%d:\n    .incbin "%s"\n' "$i" "$output/граф-$i"
done >> "$output/эталоны.S"

"$swiftc" -enable-experimental-feature Embedded -enable-experimental-feature Extern -wmo \
    -target "$target" -parse-as-library -package-name FUM \
    -Osize -Xfrontend -function-sections -emit-object -o "$output/разбор.o" \
    "$core/ЗакрытыйРазбор.swift" "$core/ПределыИсполнения.swift" "$core/ГрафJSON.swift" \
    "$core/КодированиеУзлаJSON.swift" "$core/ВычислениеГрафаJSON.swift" "$core/ПоискГрафем.swift" \
    "$own/ПробаРазбора.swift" "$own/../ВычислительГостя.swift"
clang_flags=(--target=riscv64-none-elf -march=rv64imafdc -mabi=lp64 -ffreestanding
    -fno-builtin -O2 -Wall -Wextra -Werror)
"$llvm/clang" "${clang_flags[@]}" -c "$own/../среда-гостя.c" -o "$output/общая-среда.o"
for source in среда-гостя арифметика-среды; do
    "$llvm/clang" "${clang_flags[@]}" -c "$own/$source.c" -o "$output/$source.o"
done
"$llvm/clang" --target=riscv64-none-elf -march=rv64imafdc_zicsr_zifencei -mabi=lp64 -mno-relax \
    "-DFUMA_GUEST_CASES=\"$output/эталоны.S\"" \
    "-DFUMA_GUEST_COUNT=$index" \
    -c "$own/загрузка-интерпретатора.S" -o "$output/загрузка.o"
"$lld" -m elf64lriscv -T "$own/размещение-интерпретатора.ld" --gc-sections \
    -o "$output/гость.elf" "$output/загрузка.o" "$output/разбор.o" "$output/среда-гостя.o" \
    "$output/общая-среда.o" "$output/арифметика-среды.o" "$lib/libswiftEmbeddedPlatformPOSIX.a" \
    "$lib/libswiftUnicodeDataTables.a" "$lib/libswiftCore.a"

# Таймер остаётся у родителя, поскольку QEMU переустанавливает обработчики.
/usr/bin/perl -e '
    my $pid = fork(); defined $pid or die "fork: $!";
    unless ($pid) { exec @ARGV or die "exec: $!"; }
    $SIG{ALRM} = sub { kill 9, $pid; waitpid($pid, 0); die "QEMU: истекло время пробы\n"; };
    alarm 15;
    waitpid($pid, 0) == $pid or die "waitpid: $!";
    exit(($? & 127) ? 128 + ($? & 127) : $? >> 8);
' "$qemu" -no-user-config -nodefaults -machine virt -cpu rv64 -smp 1 -m 128M \
    -display none -monitor none -serial stdio -bios none -kernel "$output/гость.elf" </dev/null |
    cmp <(printf 'FUMA:OK\n') -
printf 'RV64: прошли разбор, проверка графа и сверка %d графов на %d входах\n' "$graph_index" "$index"
