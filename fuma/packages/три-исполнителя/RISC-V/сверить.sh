#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
graphs=$(cd "$own/.." && pwd -P)
repo=$(cd "$graphs/../../.." && pwd -P)
build="$repo/.fum-sdk/граф-три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
guest_timer=()
if [[ ${FUMA_RV64_TIMING:-0} == 1 ]]; then
    guest_timer=(/usr/bin/time -p)
fi
api=false
direct=false
corpus=
benchmark=false
page_output=
case "${1:-}" in
    "") [[ $# == 0 ]]; run_guest=true ;;
    --без-qemu) [[ $# == 1 ]]; run_guest=false ;;
    --api-без-qemu) [[ $# == 1 ]]; run_guest=false; api=true ;;
    --граф) [[ $# == 3 && -f $2 && -f $3 ]]; run_guest=true; direct=true ;;
    --граф-без-qemu) [[ $# == 3 && -f $2 && -f $3 ]]; run_guest=false; direct=true ;;
    --корпус) [[ $# == 2 && -f $2 ]]; run_guest=true; corpus=$2 ;;
    --время-графа) [[ $# == 1 ]]; run_guest=true; benchmark=true ;;
    --страницы) [[ $# == 2 && $2 == /* && ! -e $2 && ! -L $2 ]]; run_guest=true; page_output=$2 ;;
    *) exit 2 ;;
esac

if $direct; then
    jq -e -L "$graphs" -f "$own/проверить-форму.jq" "$2" >/dev/null
fi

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
        my ($image, $table, $function, $failure, $report) = @ARGV;
        sub branch_target {
            my ($word, $pc) = @_;
            my $offset = (($word >> 31) << 12) | ((($word >> 7) & 1) << 11)
                | ((($word >> 25) & 0x3f) << 5) | ((($word >> 8) & 0xf) << 1);
            return $pc + $offset - (($offset & 0x1000) ? 0x2000 : 0);
        }

        open my $assembly, "<", $table or die "$table: $!";
        my @rows = <$assembly>;
        my $count = shift @rows;
        defined $count && $count =~ /\A\s*\.quad (\d+)\s*\z/ && $1 == @rows && @rows >= 1 && @rows <= 2047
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
        # От чтения счётчика до перехода на следующую строку.
        read($binary, my $entry, 68) == 68 or die "RV64: incomplete guest entry\n";
        my @entry = unpack("V*", $entry);
        my $jal = $entry[9];
        my $limit = $entry[3] >> 20;
        my $guard_target = branch_target($entry[4], 16);
        for my $slot (4, 12, 13) {
            $failure =~ /\A[0-9a-fA-F]+\z/ && hex($failure) >= 68 && hex($failure) < 1024
                && branch_target($entry[$slot], 4 * $slot) == hex($failure)
                or die "RV64: rejection branch misses failure path\n";
            $entry[$slot] &= 0x01fff07f;
        }
        branch_target($entry[16], 64) == 24 or die "RV64: bad row loop target\n";
        $entry[16] &= 0x01fff07f;
        $entry[9] &= 0xfff;
        my @expected_entry = (
            0x00000417, 0x40040413, 0x00043483, (scalar(@rows) << 20) | 0x393,
            0x00749063, 0x00840413,
            0x00043503, 0x00843583, 0x01043603, 0x000000ef,
            0x01843283, 0x02043303, 0x00551063, 0x00659063,
            0x02840413, 0xfff48493, 0x00049063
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
        my $target = 36 + $offset;
        $function =~ /\A[0-9a-fA-F]+\z/ && $target >= 68 && $target < 1024
            && $target % 4 == 0 && $target == hex($function)
            or die "RV64: guest JAL does not target fum_arithmetic (byte $target)\n";
        # Отказ загружает 0x13333, затем UART и finisher используют заданные MMIO.
        my $io;
        $report =~ /\A[0-9a-fA-F]+\z/ && hex($report) >= hex($failure) + 8 && hex($report) + 44 <= $target
            && seek($binary, hex($report) - 8, 0) && read($binary, $io, 52) == 52
            && $io eq pack("V*", 0x00013eb7, 0x333e8e93, 0x100002b7, 0x0052c383, 0x0203f393, 0xfe038ce3,
                0x00628023, 0x00835313, 0xfe0316e3, 0x001002b7, 0x01d2a023, 0x10500073, 0xffdff06f)
            or die "RV64: unexpected machine I/O boundary\n";
        seek $binary, 1024, 0 or die "$image: $!";
        local $/;
        my $actual = <$binary>;
        defined $actual && length($actual) == length($expected)
            or die "RV64: binary table size mismatch at byte 1024\n";
        unpack("Q<", $actual) == $limit or die "RV64: binary count differs from the entry limit\n";
        $actual eq $expected or die "RV64: binary table contents differ from the fixture\n";
        # Модель проверенной BNE: меняем только слово счётчика, до чтения первой строки.
        for my $invalid (0, $limit + 1, -1) {
            my $header = pack("q<", $invalid);
            my $next_pc = unpack("Q<", $header) != $limit ? $guard_target : 20;
            $next_pc == hex($failure) or die "RV64: invalid count reaches the row loop\n";
        }
    ' "$1" "$2" "$3" "$4" "$5"
}

verify_rejections() {
    local original=$1 table=$2 function=$3 failure=$4 report=$5
    local mutation expected observed
    /usr/bin/perl -e '
        my ($path, $output, $report) = @ARGV;
        open my $source, "<:raw", $path or die "$path: $!";
        local $/;
        my $image = <$source>;
        sub save {
            my ($name, $bytes) = @_;
            my $path = "$output/$name.bin";
            open my $file, ">:raw", $path or die "$path: $!";
            print {$file} $bytes or die "$path: $!";
            close $file or die "$path: $!";
        }
        my $count = $image;
        substr($count, 1024, 8, pack("Q<", 0));
        save("нулевой-счётчик", $count);
        save("усечённая-строка", substr($image, 0, -8));
        my $branch = $image;
        # BNE s1,t2,+4 ведёт дальше независимо от значения счётчика.
        substr($branch, 16, 4, pack("V", 0x00749263));
        save("обход-отказа", $branch);
        my $status = $image;
        # Подменяем значение t4 в ветке отказа на статус успеха 0x5555.
        substr($status, hex($report) - 8, 8, pack("V*", 0x00005eb7, 0x555e8e93));
        save("статус-успеха-в-отказе", $status);
    ' "$original" "$output" "$report"
    while IFS='|' read -r mutation expected; do
        if observed=$(verify_image "$output/$mutation.bin" "$table" "$function" "$failure" "$report" 2>&1) ||
            [[ "$observed" != "$expected" ]]; then
            printf 'RV64: %s: ожидался отказ %s, получено %s\n' "$mutation" "$expected" "$observed" >&2
            return 1
        fi
        printf 'RV64: %s — %s\n' "$mutation" "$observed" >&2
    done <<'REJECTIONS'
нулевой-счётчик|RV64: binary count differs from the entry limit
усечённая-строка|RV64: binary table size mismatch at byte 1024
обход-отказа|RV64: rejection branch misses failure path
статус-успеха-в-отказе|RV64: unexpected machine I/O boundary
REJECTIONS
}

catalog="$graphs/ARM64/эталоны.json"
if $api; then
    names=минимум
    bash "$own/случаи-api.sh" "$repo" "$output" > "$output/api-случаи.json"
elif $direct; then
    names=граф
elif $benchmark; then
    names=программа
elif [[ -n $page_output ]]; then
    names=перестановка
else
    if [[ -n $corpus ]]; then
        translator_sha=$(shasum -a 256 < "$graphs/переводчик.json")
        jq -e --arg sha "${translator_sha%% *}" --slurpfile expected "$catalog" '
            ."схема" == "fuma.arm64.1" and ."переводчикSHA256" == $sha and
            ([."прогоны"[]."граф"] == [$expected[0][]."граф"])
        ' "$corpus" >/dev/null
    fi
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
    if [[ -n $corpus ]]; then
        graph_sha=$(shasum -a 256 < "$graph")
        cases="$output/случаи-корпуса.json"
        quick=
        jq -ce --arg name "$name" --arg sha "${graph_sha%% *}" '
            ."прогоны"[] | select(."граф" == $name and .sha256."граф" == $sha)
            | ."примеры" | map({"вход", "ответ": (if ."ответ" == "отказ" then null else ."ответ" end)})
        ' "$corpus" > "$cases"
    fi
    if ! $direct; then
        jq -e -L "$graphs" -f "$own/проверить-форму.jq" "$graph" >/dev/null
    fi
    "$probe" исполнить --определение "$graphs/переводчик.json" --вход текст < "$graph" |
        jq -ce '
            ."результат"."значение" | fromjson
            | if ."статус" == "неподдерживаемая-программа" then
                {"код":"неподдерживаемая-форма-RV64","причина":"арифметический-шаблон"}
                | tojson + "\n" | halt_error(1)
              else ."машиннаяФорма" | objects end
        ' > "$output/машинная-форма.json"
    translator="$own/переводчик.json"
    if jq -e 'has("узлы")' "$output/машинная-форма.json" >/dev/null; then
        translator="$own/переводчик-цепочки.json"
    fi
    "$probe" исполнить --определение "$translator" --вход текст < "$output/машинная-форма.json" |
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
        "-DFUMA_RV64_ROW_COUNT=$count" \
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
    local_symbols=$("$llvm/llvm-nm" --defined-only --format=posix "$output/гость.o")
    failure_address=$(awk '$1 == "rv64_report_failure" && $2 == "t" {print $3}' <<< "$local_symbols")
    report_address=$(awk '$1 == "rv64_report" && $2 == "t" {print $3}' <<< "$local_symbols")
    verify_image "$output/гость.bin" "$output/входы.S" "$function_address" "$failure_address" "$report_address"
    if $direct; then
        verify_rejections "$output/гость.bin" "$output/входы.S" "$function_address" "$failure_address" "$report_address"
    fi
    image_digest=$(shasum -a 256 < "$output/гость.bin")
    image_digest=${image_digest%% *}
    if $run_guest; then
        trace_args=()
        if [[ ${FUMA_RV64_TRACE:-0} == 1 ]]; then
            : > "$output/trace"

            trace_args=(-accel tcg,one-insn-per-tb=on -d exec,nochain -D "$output/trace")
        fi
        if [[ ${#guest_timer[@]} != 0 ]]; then
            printf 'RV64 QEMU: %s (%s строк)\n' "$name" "$count" >&2
        fi
        guest=(/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults
            -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
            -bios none -kernel)
        ${guest_timer[@]+"${guest_timer[@]}"} "${guest[@]}" "$output/гость.bin" \
            ${trace_args[@]+"${trace_args[@]}"} </dev/null | cmp <(printf 'FUMA:OK\n') -
        if [[ ${#trace_args[@]} != 0 ]]; then
            /usr/bin/perl -e '
                my ($name, $function, $expected, $trace) = @ARGV;
                my $entry = 0x80000000 + hex($function);
                my $limit = 0x80000000 + 1024;
                my ($calls, $total, $steps) = (0, 0, 0);
                my ($min, $max);
                open my $log, "<", $trace or die "$trace: $!";
                while (<$log>) {
                    next if /\AStopped execution of TB chain before /;

                    /\ATrace 0: 0x[0-9a-f]+ \[[0-9a-f]+\/([0-9a-f]+)\//
                        or die "RV64: unexpected QEMU trace record: $_";
                    my $pc = hex($1);
                    if ($pc >= $entry && $pc < $limit) {
                        $steps || $pc == $entry or die "RV64: trace missed graph entry\n";
                        ++$steps;
                    } elsif ($steps) {
                        ++$calls;
                        $total += $steps;
                        $min = $steps if !defined($min) || $steps < $min;
                        $max = $steps if !defined($max) || $steps > $max;
                        $steps = 0;
                    }
                }
                !$steps && $calls == $expected or die "RV64: incomplete graph trace\n";
                printf STDERR "RV64 TCG: %s calls=%d instructions=%d min=%d max=%d\n",
                    $name, $calls, $total, $min, $max;
            ' "$name" "$function_address" "$count" "$output/trace"
        fi
        if $benchmark; then
            "$llvm/clang" --target=riscv64-none-elf -march=rv64im_zicsr -mabi=lp64 -mno-relax \
                "-DFUMA_RV64_GRAPH=\"$output/граф.S\"" -c "$own/замер-графа.S" -o "$output/замер.o"
            relocations=$("$llvm/llvm-readelf" --relocations "$output/замер.o")
            [[ "$relocations" == *"There are no relocations in this file."* ]]
            "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/замер.o" "$output/замер.bin"
            for sample in 1 2 3; do
                "${guest[@]}" "$output/замер.bin" </dev/null | /usr/bin/perl -e '
                    local $/;
                    my $receipt = <STDIN> // "";
                    $receipt =~ /\A([0-9a-f]{16})\n([0-9a-f]{16})\n\z/ && hex($1) && hex($2)
                        or die "RV64: invalid guest timer receipt\n";
                    printf STDERR "RV64 rdtime: sample=%d calls=1200000 graph=%u control=%u\n",
                        $ARGV[0], hex($1), hex($2);
                ' "$sample"
            done
        fi
        if [[ -n $page_output ]]; then
            profile=${FUMA_PAGE_PROFILE:-"$repo/Приложения/FUMA/Симуляторы/ARM64/рецепты-страницы.json"}
            graph_sha=$(shasum -a 256 < "$graph")
            jq -er --arg path "${graph#"$repo/"}" --arg sha "${graph_sha%% *}" '
                select(."схема" == "fum.эталон-восстановления-страницы.1" and ."размерСтраницы" == 4096)
                | ."рецепты"
                | select(map(."адресРезультата") == [4120, 8280])
                | .[]
                | select(."граф" == $path and ."графSHA256" == $sha)
                | [."адресРезультата", ."вход", ."смещение", ."начало", ."страницаSHA256"] | @tsv
            ' "$profile" > "$output/рецепты.tsv"
            [[ $(wc -l < "$output/рецепты.tsv") -eq 2 ]]
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                my $directory = shift;
                my (@entries, @recipes);
                while (<>) {
                    chomp;
                    my ($address, $input, $offset, $start, $sha) = split /\t/, $_, -1;
                    $input =~ /\A[0-9]{1,6}\z/ && $offset =~ /\A[0-9]{1,6}\z/
                        && $start =~ /\A[0-9]{1,3}\z/ && $sha =~ /\A[0-9a-f]{64}\z/
                        or die "RV64: invalid page recipe\n";
                    my $recipe = pack("q<3", $input, $offset, $start);
                    push @entries, pack("Q<4", $address, 0x10000, 80 + @recipes * 24, 24);
                    push @recipes, $recipe;
                    printf "%d\t0x%08x\t%s\n", $address, crc32($recipe), $sha;
                }
                sub save_disk {
                    my ($name, $bytes) = @_;
                    open my $disk, ">:raw", "$directory/$name.raw" or die $!;
                    print {$disk} $bytes, "\0" x (8704 - length($bytes)) or die $!;
                    close $disk or die $!;
                }
                my $header = "FUMJRN01" . pack("Q<", scalar @entries);
                save_disk("page-journal", join("", $header, @entries, @recipes));
                substr($_, 0, 1) = chr(ord(substr($_, 0, 1)) ^ 1) for @recipes;
                save_disk("page-corrupt", join("", $header, @entries, @recipes));
                save_disk("page-missing", "FUMJRN01" . pack("Q<", 0));
            ' "$output" "$output/рецепты.tsv" > "$output/проверки-страниц.tsv"
            profile_digest=$(shasum -a 256 < "$profile")
            mkdir "$output/unix-cache" "$output/входы-страниц"
            : > "$output/наблюдения.tsv"
            while IFS=$'\t' read -r address crc page_sha; do
                "$probe" восстановить-страницу "$repo" "$profile" "${profile_digest%% *}" \
                    "$output/unix-cache" "$address" |
                    jq -e --arg sha "$page_sha" '."страницаSHA256" == $sha and ."вычислений" == 8' >/dev/null
                page_crc=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne \
                    'printf "0x%08x", crc32($_)' "$output/unix-cache/$address.bin")
                /usr/bin/perl -e '
                    my ($directory, $address) = @ARGV;
                    sub read_bytes {
                        open my $stream, "<:raw", shift or die $!;
                        local $/;
                        return <$stream>;
                    }
                    sub save_cache {
                        my ($variant, $journal, $key, $bytes) = @_;
                        open my $disk, ">:raw", "$directory/page-$variant.raw" or die $!;
                        print {$disk} substr($journal, 0, 4096), "FUMRVC01", pack("Q<", $key),
                            "\0" x 496, $bytes or die $!;
                        close $disk or die $!;
                    }
                    my $page = read_bytes("$directory/unix-cache/$address.bin");
                    length($page) == 4096 or die "RV64: invalid cache size\n";
                    my $missing = read_bytes("$directory/page-missing.raw");
                    my $journal = read_bytes("$directory/page-journal.raw");
                    save_cache("hit", $missing, $address, $page);
                    save_cache("wrong-key", $journal, $address + 8, $page);
                    substr($page, 160, 1) = chr(ord(substr($page, 160, 1)) ^ 1);
                    save_cache("bad-cache", $journal, $address, $page);
                ' "$output" "$address"
                "$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
                    "-DFUMA_RV64_GRAPH=\"$output/граф.S\"" "-DRECIPE_ADDRESS=$address" "-DRECIPE_CRC=$crc" "-DPAGE_CRC=$page_crc" \
                    -c "$own/пересчитать-страницу.S" -o "$output/страница.o"
                relocations=$("$llvm/llvm-readelf" --relocations "$output/страница.o")
                [[ "$relocations" == *"There are no relocations in this file."* ]]
                "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/страница.o" "$output/страница.bin"
                mkdir "$output/входы-страниц/$address"
                printf '%s\t%s\t%s\t%s\n' "$address" "$crc" "$page_crc" "$page_sha" \
                    > "$output/входы-страниц/$address/рецепт.tsv"
                for disk in hit journal bad-cache wrong-key corrupt missing; do
                    cp "$output/page-$disk.raw" "$output/входы-страниц/$address/$disk.raw"
                done
                page="$output/rv64-page-$address.bin"
                for disk in hit journal bad-cache wrong-key corrupt missing; do
                    status=0
                    "${guest[@]}" "$output/страница.bin" -global virtio-mmio.force-legacy=false \
                        -drive "if=none,id=pages,format=raw,readonly=on,file=$output/page-$disk.raw" \
                        -device virtio-blk-device,drive=pages </dev/null > "$output/page-reply" || status=$?
                    case $disk in
                        corrupt|missing) [[ $status == 1 && ! -s "$output/page-reply" ]]; continue ;;
                        hit) expected_marker=H0; observation=hit ;;
                        journal) expected_marker=R8; observation=absent ;;
                        bad-cache) expected_marker=R8; observation=corrupt ;;
                        *) expected_marker=R8; observation= ;;
                    esac
                    [[ $status == 0 && $(wc -c < "$output/page-reply") -eq 4098 ]]
                    marker=$(tail -c 2 "$output/page-reply")
                    [[ $marker == "$expected_marker" ]]
                    dd if="$output/page-reply" of="$page" bs=4096 count=1 2>/dev/null
                    cmp "$page" "$output/unix-cache/$address.bin"
                    if [[ -n $observation ]]; then
                        printf '%s\t%s\t%s\n' "$address" "$observation" "${marker:1}" >> "$output/наблюдения.tsv"
                    fi
                done
                digest=$(shasum -a 256 < "$page")
                [[ $(wc -c < "$page") -eq 4096 && ${digest%% *} == "$page_sha" ]]
            done < "$output/проверки-страниц.tsv"
            mkdir -- "$page_output"
            cp -- "$output/rv64-page-4120.bin" "$output/rv64-page-8280.bin" "$output/наблюдения.tsv" "$page_output/"
            cp -R -- "$output/входы-страниц" "$page_output/"
            cp -- "$output/граф.S" "$page_output/входы-страниц/граф.S"
        fi
        printf '%s: RV64 и интерпретатор совпали на %s входах, SHA-256 %s\n' "$name" "$count" "$image_digest"
    else
        printf '%s: образ RV64 без релокаций, сверено строк таблицы: %s, SHA-256 %s\n' "$name" "$count" "$image_digest"
    fi
done <<< "$names"
