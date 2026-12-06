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
    answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1) || status=$?
    if [[ $status == 0 ]]; then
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
    count=$(awk 'END {print NR}' "$output/входы.jsonl")
    {
        printf '    .quad %s\n' "$count"
        while IFS= read -r input; do
            record "$graph" "$input"
        done < "$output/входы.jsonl"
    } > "$output/входы.S"
    "$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
        "-DFUMA_RV64_GRAPH=\"$output/граф.S\"" "-DFUMA_RV64_CASES=\"$output/входы.S\"" \
        -c "$own/загрузка.S" -o "$output/гость.o"
    relocations=$("$llvm/llvm-readelf" --relocations "$output/гость.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/гость.o" "$output/гость.bin"
    if $run_guest; then
        /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
            -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
            -bios none -kernel "$output/гость.bin" </dev/null | cmp <(printf 'FUMA:OK\n') -
        printf '%s: RV64 и интерпретатор совпали на %s входах\n' "$name" "$count"
    else
        printf '%s: собрано RV64 без релокаций, входов интерпретатора: %s\n' "$name" "$count"
    fi
done
