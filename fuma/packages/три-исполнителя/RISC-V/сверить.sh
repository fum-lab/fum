#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
graphs=$(cd "$own/.." && pwd -P)
repo=$(cd "$graphs/../../.." && pwd -P)
build="$repo/.fum-sdk/граф-три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
case "${1:-}" in
    "") [[ $# == 0 ]]; run_guest=true ;;
    --без-qemu) [[ $# == 1 ]]; run_guest=false ;;
    *) exit 2 ;;
esac

swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
    --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
probe="$build/debug/FUMStructuringOperatorMemoryProbe"
output=$(mktemp -d "$build/rv64.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT

record() {
    local graph=$1 input=$2 operands=${2:1:${#2}-2} answer result status=0
    local expected_error=${3:-}
    answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1) || status=$?
    if [[ -n $expected_error ]]; then
        if [[ $status != 1 ]] || ! jq -e --arg code "$expected_error" '."код" == $code' <<< "$answer" >/dev/null; then
            printf '%s: для %s ожидалась ошибка %s, получено %s\n' "$name" "$input" "$expected_error" "$answer" >&2
            return 1
        fi
        printf '    .quad %s, 0, 0\n' "$operands"
    elif [[ $status == 0 ]]; then
        # JSON::PP сохраняет целое Int64 без округления через Double.
        result=$(printf '%s\n' "$answer" | /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
            my $r = decode_json($_)->{"результат"}{"значение"};
            defined $r && $r =~ /\A-?[0-9]+\z/ or die "expected signed integer"; print $r')
        printf '    .quad %s, %s, 1\n' "$operands" "$result"
    elif [[ $status == 1 ]] &&
        jq -e '."код" == "диапазон-JSON" or ."код" == "деление-JSON"' <<< "$answer" >/dev/null; then
        printf '    .quad %s, 0, 0\n' "$operands"
    else
        printf '%s\n' "$answer" >&2
        return 1
    fi
}

verify_table() {
    /usr/bin/perl -e '
        my ($image, $table) = @ARGV;
        open my $assembly, "<", $table or die "$table: $!";
        my @rows = <$assembly>;
        my $count = shift @rows;
        defined $count && $count =~ /\A\s*\.quad (\d+)\s*\z/ && $1 == @rows
            or die "RV64: invalid table count\n";
        my $expected = pack("q<", scalar @rows);
        for my $row (@rows) {
            $row =~ s/\A\s*\.quad // or die "RV64: missing .quad row\n";
            chomp $row;
            my @words = split /,\s*/, $row;
            @words == 5 && !grep { !/\A-?[0-9]+\z/ } @words or die "RV64: invalid table row\n";
            $expected .= pack("q<*", @words);
        }
        open my $binary, "<:raw", $image or die "$image: $!";
        seek $binary, 1024, 0 or die "$image: $!";
        local $/;
        my $actual = <$binary>;
        defined $actual && $actual eq $expected or die "RV64: binary table mismatch at byte 1024\n";
    ' "$1" "$2"
}

for name in программа произведение перестановка деление деление-первое деление-вниз деление-вниз-первое; do
    graph="$graphs/ARM64/$name.json"
    cases="$graphs/входы.json"
    if [[ $name == программа ]]; then graph="$graphs/программа.json"; fi
    if [[ $name == деление* ]]; then cases="$graphs/ARM64/$name-входы.json"; fi
    "$probe" исполнить --определение "$graphs/переводчик.json" --вход текст < "$graph" |
        jq -ej '."результат"."значение" | fromjson | .rv64 | strings' > "$output/граф.S"
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
        my $cases = decode_json($_);
        ref($cases) eq "ARRAY" && @$cases > 0 or die "empty fixture";
        for my $case (@$cases) {
            my $input = $case->{"вход"};
            ref($input) eq "ARRAY" && @$input == 3 && !grep { !defined || !/\A-?[0-9]+\z/ } @$input
                or die "expected three signed integers";
            print "[", join(",", @$input), "]\n";
        }' "$cases" > "$output/входы.jsonl"
    # Каждый отказ меняет только один аргумент первой строки исходной фикстуры.
    IFS=, read -r a b c < "$output/входы.jsonl"
    a=${a#\[}
    c=${c%\]}
    {
        while IFS= read -r input; do
            record "$graph" "$input"
        done < "$output/входы.jsonl"
        for edge in -1000001 1000001 -9223372036854775808 9223372036854775807; do
            record "$graph" "[$edge,$b,$c]" диапазон-JSON
            record "$graph" "[$a,$edge,$c]" диапазон-JSON
            record "$graph" "[$a,$b,$edge]" диапазон-JSON
        done
    } > "$output/строки.S"
    count=$(awk 'END {print NR}' "$output/строки.S")
    {
        printf '    .quad %s\n' "$count"
        cat "$output/строки.S"
    } > "$output/входы.S"
    "$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
        "-DFUMA_RV64_GRAPH=\"$output/граф.S\"" "-DFUMA_RV64_CASES=\"$output/входы.S\"" \
        -c "$own/загрузка.S" -o "$output/гость.o"
    relocations=$("$llvm/llvm-readelf" --relocations "$output/гость.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/гость.o" "$output/гость.bin"
    verify_table "$output/гость.bin" "$output/входы.S"
    if $run_guest; then
        /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
            -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
            -bios none -kernel "$output/гость.bin" </dev/null | cmp <(printf 'FUMA:OK\n') -
        printf '%s: RV64 и интерпретатор совпали на %s входах\n' "$name" "$count"
    else
        printf '%s: образ RV64 без релокаций, сверено строк таблицы: %s\n' "$name" "$count"
    fi
done
