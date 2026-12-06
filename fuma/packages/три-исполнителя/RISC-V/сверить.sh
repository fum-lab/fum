#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
graphs=$(cd "$own/.." && pwd -P)
repo=$(cd "$graphs/../../.." && pwd -P)
build="$repo/.fum-sdk/граф-три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
api=false
direct=false
case "${1:-}" in
    "") [[ $# == 0 ]]; run_guest=true ;;
    --без-qemu) [[ $# == 1 ]]; run_guest=false ;;
    --api-без-qemu) [[ $# == 1 ]]; run_guest=false; api=true ;;
    --граф-без-qemu) [[ $# == 3 && -f $2 && -f $3 ]]; run_guest=false; direct=true ;;
    *) exit 2 ;;
esac

swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
    --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
probe="$build/debug/FUMStructuringOperatorMemoryProbe"
output=$(mktemp -d "$build/rv64.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT

record() {
    local graph=$1 input=$2 operands=${2:1:${#2}-2} expected=$3 expected_error=${4:-}
    local answer result status=0 error success
    answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1) || status=$?
    if [[ $status == 0 ]]; then
        # JSON::PP сохраняет целое Int64 без округления через Double.
        result=$(printf '%s\n' "$answer" | /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
            my $r = decode_json($_)->{"результат"}{"значение"};
            defined $r && $r =~ /\A-?[0-9]+\z/ or die "expected signed integer"; print $r')
        success=1
    elif [[ $status == 1 ]] &&
        error=$(jq -er '."код" | select(. == "диапазон-JSON" or . == "деление-JSON" or . == "переполнение-JSON")' <<< "$answer"); then
        result=null
        success=0
    else
        printf '%s\n' "$answer" >&2
        return 1
    fi
    if [[ -n $expected && $expected != "$result" ]] ||
        [[ -n $expected_error && $expected_error != "${error:-}" ]]; then
        printf '%s: для %s ожидался ответ %s %s, получено %s\n' "$name" "$input" "$expected" "$expected_error" "$answer" >&2
        return 1
    fi
    printf '    .quad %s, %s, %s\n' "$operands" "${result/null/0}" "$success"
}

verify_image() {
    /usr/bin/perl -e '
        my ($image, $table, $function) = @ARGV;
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
        # RV64I: PC + 1024, счётчик, адрес строки, три аргумента, JAL, пара ожиданий.
        read($binary, my $entry, 40) == 40 or die "RV64: incomplete guest entry\n";
        my @entry = unpack("V*", $entry);
        my $jal = $entry[7];
        $entry[7] &= 0xfff;
        my @expected_entry = (
            0x00000417, 0x40040413, 0x00043483, 0x00840413,
            0x00043503, 0x00843583, 0x01043603, 0x000000ef,
            0x01843283, 0x02043303
        );
        for my $i (0..$#expected_entry) {
            $entry[$i] == $expected_entry[$i]
                or die sprintf "RV64: guest entry word at byte %d: %08x, expected %08x\n",
                    4 * $i, $entry[$i], $expected_entry[$i];
        }
        # J-type: imm[20|10:1|11|19:12], смещение относительно PC команды.
        my $offset = (($jal >> 31) << 20) | ((($jal >> 21) & 0x3ff) << 1)
            | ((($jal >> 20) & 1) << 11) | ($jal & 0xff000);
        $offset -= 1 << 21 if $offset & (1 << 20);
        my $target = 28 + $offset;
        $function =~ /\A[0-9a-fA-F]+\z/ && $target >= 40 && $target < 1024
            && $target % 4 == 0 && $target == hex($function)
            or die "RV64: guest JAL does not target fum_arithmetic (byte $target)\n";
        seek $binary, 1024, 0 or die "$image: $!";
        local $/;
        my $actual = <$binary>;
        defined $actual && $actual eq $expected or die "RV64: binary table mismatch at byte 1024\n";
    ' "$1" "$2" "$3"
}

if $api; then
    names=минимум
    bash "$own/случаи-api.sh" "$repo" "$output" > "$output/api-случаи.json"
elif $direct; then
    names=граф
else
    catalog="$graphs/ARM64/эталоны.json"
    names=$(jq -er '
        if type == "array" and length > 0
           and all(.[]; (."граф" | strings | test("^[a-zа-яё][a-zа-яё0-9-]*$")) == true)
           and length == (unique_by(."граф") | length)
        then .[]."граф"
        else error("Неверный перечень эталонов")
        end' "$catalog")
fi
while IFS= read -r name; do
    quick=
    if $api; then
        graph="$output/api-граф.json"
        cases="$output/api-случаи.json"
    elif $direct; then
        graph=$2
        cases=$3
    else
        graph="$graphs/ARM64/$name.json"
        cases="$graphs/ARM64/$name-входы.json"
        case $name in
            программа) graph="$graphs/программа.json"; cases="$graphs/входы.json" ;;
            произведение|перестановка)
                cases="$graphs/входы.json"
                quick=$(jq -er --arg name "$name" '.[] | select(."граф" == $name) | ."быстрыйОтвет" | numbers' "$catalog")
                ;;
        esac
    fi
    "$probe" исполнить --определение "$graphs/переводчик.json" --вход текст < "$graph" |
        jq -ce '."результат"."значение" | fromjson | ."машиннаяФорма" | objects' > "$output/машинная-форма.json"
    "$probe" исполнить --определение "$own/переводчик.json" --вход текст < "$output/машинная-форма.json" |
        jq -ej '."результат"."значение" | fromjson | .rv64 | strings' > "$output/граф.S"
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -e '
        my ($quick, $file) = @ARGV;
        open my $fixture, "<:raw", $file or die "$file: $!";
        local $/;
        my $cases = decode_json(<$fixture>);
        my $quick_seen = 0;
        ref($cases) eq "ARRAY" && @$cases > 0 or die "empty fixture";
        for my $case (@$cases) {
            my $input = $case->{"вход"};
            ref($input) eq "ARRAY" && @$input == 3 && !grep { !defined || !/\A-?[0-9]+\z/ } @$input
                or die "expected three signed integers";
            my $args = join(",", @$input);
            exists $case->{"ответ"} or die "missing expected result";
            my $expected = $case->{"ответ"} // "null";
            $expected =~ /\A(?:-?[0-9]+|null)\z/ or die "expected signed integer or null";
            if (length $quick) {
                $expected = "";
                if ($args eq "2,3,4") {
                    $expected = $quick;
                    $quick_seen = 1;
                }
            }
            print "[$args]\t$expected\n";
        }
        !length($quick) || $quick_seen or die "missing input for quick result";
    ' "$quick" "$cases" > "$output/случаи.tsv"
    # Каждый отказ меняет только один аргумент первой строки исходной фикстуры.
    IFS=$'\t' read -r first _ < "$output/случаи.tsv"
    IFS=, read -r a b c <<< "$first"
    a=${a#\[}
    c=${c%\]}
    {
        while IFS=$'\t' read -r input expected; do
            record "$graph" "$input" "$expected"
        done < "$output/случаи.tsv"
        for edge in -1000001 1000001 -9223372036854775808 9223372036854775807; do
            record "$graph" "[$edge,$b,$c]" null диапазон-JSON
            record "$graph" "[$a,$edge,$c]" null диапазон-JSON
            record "$graph" "[$a,$b,$edge]" null диапазон-JSON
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
    header=$("$llvm/llvm-readelf" --file-header "$output/гость.o")
    [[ "$header" =~ Class:[[:space:]]+ELF64 && "$header" =~ Type:[[:space:]]+REL &&
       "$header" =~ Machine:[[:space:]]+RISC-V ]]
    relocations=$("$llvm/llvm-readelf" --relocations "$output/гость.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    unresolved=$("$llvm/llvm-nm" --undefined-only "$output/гость.o")
    [[ -z $unresolved ]]
    symbols=$("$llvm/llvm-nm" --extern-only --defined-only --format=posix "$output/гость.o")
    [[ $(awk '{print $1, $2}' <<< "$symbols") == 'fum_arithmetic T' ]]
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/гость.o" "$output/гость.bin"
    function_address=$(awk '{print $3}' <<< "$symbols")
    verify_image "$output/гость.bin" "$output/входы.S" "$function_address"
    image_digest=$(shasum -a 256 < "$output/гость.bin")
    image_digest=${image_digest%% *}
    if $run_guest; then
        /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
            -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
            -bios none -kernel "$output/гость.bin" </dev/null | cmp <(printf 'FUMA:OK\n') -
        printf '%s: RV64 и интерпретатор совпали на %s входах, SHA-256 %s\n' "$name" "$count" "$image_digest"
    else
        printf '%s: образ RV64 без релокаций, сверено строк таблицы: %s, SHA-256 %s\n' "$name" "$count" "$image_digest"
    fi
done <<< "$names"
