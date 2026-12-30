#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_ARM64:-/opt/homebrew/bin/qemu-system-aarch64}
output=${FUMA_A64_OUTPUT:-"$repo/.fum-sdk/голая-машина-arm64"}
[[ "$output" == /* ]] || exit 2
mkdir -p "$output"
source "$source_dir/замеры-vz.sh.inc"

assemble() {
    local name=$1
    shift
    assemble_source "$name" "$source_dir/загрузка.S" "$@"
}

assemble_source() {
    fuma_a64_timed образ "${guest_scenario:-сборка}" "$1" assemble_image "$@"
}

source "$source_dir/собрать-графемы.sh"

assemble_editor_graphemes() {
    local name=$1 scratch=$2 linker=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
    shift 2
    [[ "$linker" == /* && -x "$linker" ]]
    local ucd="$repo/Источники/URL/https/www.unicode.org/Public/17.0.0/ucd"
    local command=("$linker")
    [[ ${linker##*/} != lld ]] || command+=(-flavor gnu)
    if [[ ${FUMA_SHEET_LATN:-0} == 1 ]]; then set -- -DFUMA_SHEET_LATN "$@"; fi
    build_editor_ucd "$scratch"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$source_dir" \
        -DFUMA_A64_EDITOR_GRAPHEMES "-DFUMA_EDITOR_GCB=\"$ucd/auxiliary/GraphemeBreakProperty.txt/response.body.txt\"" \
        "-DFUMA_EDITOR_INCB=\"$ucd/DerivedCoreProperties.txt/response.body.txt\"" \
        "-DFUMA_EDITOR_EMOJI=\"$ucd/emoji/emoji-data.txt/response.body.txt\"" \
        "$@" -c "$source_dir/загрузка.S" -o "$output/$name.o"
    "${command[@]}" -m aarch64elf --gc-sections -T "$source_dir/размещение-интерпретатора-vz.ld" \
        "$output/$name.o" "$scratch/графемы.o" "$scratch/байты.o" -o "$output/$name.elf"
    [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$name.elf") ]]
    local relocations image_size
    relocations=$("$llvm_bin/llvm-objdump" --reloc "$output/$name.elf")
    [[ "$relocations" != *"RELOCATION RECORDS FOR"* ]]
    "$llvm_bin/llvm-objcopy" -O binary "$output/$name.elf" "$output/$name.Image"
    image_size=$(od -An -tu8 -j16 -N8 "$output/$name.Image" | tr -d '[:space:]')
    [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$output/$name.Image") ]]
    truncate -s "$image_size" "$output/$name.Image"
}

assemble_image() {
    local name=$1 source=$2
    shift 2
    "$llvm_bin/clang" --target=aarch64-none-elf \
        -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$source_dir" \
        "$@" -c "$source" -o "$output/$name.o"
    local relocations undefined
    relocations=$("$llvm_bin/llvm-objdump" --reloc "$output/$name.o")
    undefined=$("$llvm_bin/llvm-nm" --undefined-only "$output/$name.o")
    if [[ "$relocations" == *"RELOCATION RECORDS FOR"* || -n "$undefined" ]]; then
        printf 'Сырой образ %s: неразрешённые релокации или внешние символы\n%s\n%s\n' \
            "$name" "$relocations" "$undefined" >&2
        exit 1
    fi
    "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$output/$name.o" "$output/$name.Image"
}

graph_image_offset() {
    local symbol=${2:-_fum_arithmetic}
    "$llvm_bin/llvm-nm" --defined-only --format=posix "$1" |
        awk -v symbol="$symbol" '$1 == symbol { if ($2 !~ /^[Tt]$/ || $3 !~ /^[0-9a-fA-F]+$/) exit 1; value=$3; ++count }
             END { if (count != 1) exit 1; print value }'
}

encode_graph_binary() {
    local translation=$1 stem=$2 reference_object=$3 offset
    offset=$(graph_image_offset "$reference_object")
    jq -ce '."arm64Инструкции" | arrays' <<< "$translation" > "$stem.instructions.json"
    jq -er -L "$source_dir" --argjson pageOffset "$((16#$offset % 4096))" \
        --slurpfile program "$stem.instructions.json" \
        -f "$source_dir/собрать-граф-a64.jq" "$FUMA_A64_GRAPH_FORMS" > "$stem.words"
    /usr/bin/perl -ne 'chomp; die "Invalid A64 word" unless /\A[0-9a-f]{8}\z/; print pack("V", hex($_))' \
        "$stem.words" > "$stem.bin"
}

compare_graph_probe_words() {
    local probe_stem=$1 scenario=$2
    shift 2
    jq -Rn '[inputs | split(" ") | {"операция":.[0], "операнды":.[1:]}]' > "$output/$probe_stem.graph.json"
    jq -er -L "$source_dir" --slurpfile program "$output/$probe_stem.graph.json" \
        -f "$source_dir/собрать-граф-a64.jq" "$FUMA_A64_GRAPH_FORMS" > "$output/$probe_stem.graph.words"
    cmp "$output/$probe_stem.graph.words" <(printf '%s\n' "$@") >&2 || {
        printf 'Выпуск графа не совпал с машинными словами пробы %s\n' "$scenario" >&2
        return 1
    }
}

compare_graph_images() {
    local reference=$1 candidate=$2 expected observed
    expected=$(graph_image_offset "$output/$reference.o")
    observed=$(graph_image_offset "$output/$candidate.o")
    if [[ "$expected" != "$observed" ]]; then
        printf 'Размещение _fum_arithmetic различается: %s и %s\n' "$expected" "$observed" >&2
        return 1
    fi
    cmp "$output/$reference.Image" "$output/$candidate.Image"
}

translate_arithmetic() {
    local source=$1
    local graphs="$repo/fuma/packages/три-исполнителя"
    jq -e -L "$graphs" -f "$graphs/ARM64/проверить-форму.jq" "$source" >/dev/null
    "$probe" исполнить --определение "$graphs/переводчик.json" --вход текст < "$source"
}

emit_sheet_transition() {
    local graph=$1 scratch=$2 stem=${3:-transition}
    local compiler="$source_dir/выпустить-переход-листа-a64.jq"
    if [[ -z ${FUMA_A64_GRAPH_FORMS:-} ]]; then
        jq -er -f "$compiler" "$graph" > "$scratch/$stem.s"
    else
        jq -e --argjson instructions true -f "$compiler" "$graph" > "$scratch/$stem.instructions.json"
        jq -ec -L "$source_dir" --argjson provenance true --slurpfile program "$scratch/$stem.instructions.json" \
            -f "$source_dir/собрать-граф-a64.jq" "$FUMA_A64_GRAPH_FORMS" > "$scratch/$stem.words.jsonl"
        jq -er '."слово"' "$scratch/$stem.words.jsonl" > "$scratch/$stem.words"
        {
            printf '.LsheetTransition:\nfum_sheet_transition:\n'
            awk '{print "    .inst 0x" $0}' "$scratch/$stem.words"
            printf 'fum_sheet_transition_end:\n'
        } > "$scratch/$stem.s"
    fi
}

verify_sheet_image_words() {
    local image=$1 words=$2 offset end
    offset=$(graph_image_offset "$output/$image.o" fum_sheet_transition)
    end=$(graph_image_offset "$output/$image.o" fum_sheet_transition_end)
    /usr/bin/perl -ne 'chomp; die "Неверное слово ARM64\n" unless /\A[0-9a-f]{8}\z/; print pack("V", hex($_))' \
        "$words" > "$words.bin"
    dd if="$output/$image.Image" bs=1 skip="$((16#$offset))" count="$((16#$end - 16#$offset))" 2>/dev/null |
        cmp "$words.bin" - >&2 || return 1
    printf '%d\n' "$((16#$offset))"
}

guest_scenario=${1:-}
exec 9>&2

bounded() {
    local status=0 argument=${3:-}
    local phase=гость
    case "${argument##*/}" in
        *-control*|*-bad*|*FUMA_BAD_*) phase=гость-контроль ;;
    esac
    local rusage=()
    if [[ -n ${FUMA_A64_GUEST_RUSAGE:-} ]]; then
        rusage=(/usr/bin/env LC_ALL=C /usr/bin/time -lp -o "$FUMA_A64_GUEST_RUSAGE")
    fi
    fuma_a64_timed "$phase" "$guest_scenario" "${argument##*/}" \
        "${rusage[@]+"${rusage[@]}"}" /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$@" || status=$?
    if (( status > 128 )); then
        printf 'FUMA: гостевой запуск прерван, сценарий %s, исполняемый файл %s, аргумент %s, код %d\n' \
            "$guest_scenario" "${1##*/}" "${argument##*/}" "$status" >&9
    fi
    return "$status"
}

expect_vz_shutdown() {
    local image=$1 result=$2
    bounded "$output/vz" --проверить-arm64 "$image" > "$result" || return $?
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$result"
}

expect_vz_timeout() {
    local image=$1 result=$2 errors=$3 status=0
    bounded "$output/vz" --проверить-arm64 "$image" > "$result" 2> "$errors" || status=$?
    [[ "$status" == 4 && ! -s "$result" ]] || return 1
    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$errors"
}

build_vz() {
    if [[ -n ${FUMA_A64_GRAPH_PROBE:-} ]]; then
        [[ -x "$output/vz" ]]
        return
    fi
    fuma_a64_timed хостовая-сборка "$guest_scenario" VZ xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        "$source_dir/../VZ/Машина.swift" -o "$output/vz"
    fuma_a64_timed хостовая-сборка "$guest_scenario" подпись-VZ codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz"
}

build_probe() {
    if [[ -n ${FUMA_A64_GRAPH_PROBE:-} ]]; then
        probe=$FUMA_A64_GRAPH_PROBE
        [[ "$probe" == /* && -x "$probe" ]]
        return
    fi
    local build="$repo/.fum-sdk/граф-три-исполнителя"
    fuma_a64_timed хостовая-сборка "$guest_scenario" SwiftPM swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
    probe="$build/debug/FUMStructuringOperatorMemoryProbe"
}

build_native_graph() {
    local scratch=$1 compiler=$2 graph=$3 relocations
    jq -er -f "$compiler" "$graph" > "$scratch/transition.c"
    "$llvm_bin/clang" --target=aarch64-none-elf -ffreestanding -fno-stack-protector -fno-jump-tables \
        -O2 -Wall -Wextra -Werror -c "$scratch/transition.c" -o "$scratch/transition.o"
    relocations=$("$llvm_bin/llvm-objdump" --reloc "$scratch/transition.o")
    if [[ "$relocations" == *"RELOCATION RECORDS FOR"* ]]; then
        printf 'Граф %s: неразрешённые релокации\n%s\n' "$graph" "$relocations" >&2
        return 1
    fi
    [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$scratch/transition.o") ]]
    "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$scratch/transition.o" "$scratch/transition.bin"
}

build_unix_input_replay() {
    local scratch=$1 destination=$2
    xcrun clang -arch arm64 -O2 -Wall -Wextra -Werror \
        "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" \
        "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" \
        "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"" \
        "$source_dir/повтор-ввода-unix.c" "$source_dir/повтор-ввода-unix.S" -o "$destination"
}

build_input_graphs() {
    local scratch=$1
    local text="$repo/fuma/packages/текстовый-буфер"
    emit_sheet_transition "$text/листы-и-холст.json" "$scratch"
    build_native_graph "$scratch" "$source_dir/выпустить-аккорд-a64.jq" "$text/аккорд-переноса-строки.json"
    mkdir "$scratch/canvas"
    build_native_graph "$scratch/canvas" "$source_dir/выпустить-выбор-холста-a64.jq" "$source_dir/выбор-холста.json"
}

build_sheet_frame_probe() {
    local scratch=$1 font
    xcrun swiftc -parse-as-library -swift-version 6 -warnings-as-errors \
        "$source_dir/ПодготовкаШрифта.swift" -o "$scratch/font"
    font="$repo/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf"
    "$scratch/font" "$font" "$scratch/font.bin"
    xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        "$source_dir/ПроверкаКадра.swift" -o "$scratch/frame"
    codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$scratch/frame"
}

build_canvas_replay_inputs() {
    local scratch=$1
    /usr/bin/perl -e '
        my ($scratch) = @ARGV;
        my @steps = (
            ["текст",     pack("Q<V2", 1, 320, 95),      1, 0],
            ["esc",       pack("Q<4", 0, 41 << 16, 0, 0), 0, 0],
            ["карточка",  pack("Q<V2", 1, 320, 95),      0, 2],
            ["промежуток",pack("Q<V2", 1, 320, 115),     0, 2],
            ["следующий", pack("Q<V2", 1, 200, 440),     0, 3],
            ["край",      pack("Q<V2", 1, 240, 440),     0, 3],
            ["цикл",      pack("Q<V2", 1, 200, 440),     0, 1],
            ["return",    pack("Q<4", 0, 40 << 16, 0, 0), 1, 1],
        );
        sub snapshot {
            my ($visible, $selection, $first, $caret) = @_;
            my $bytes = pack("Q<3", 0, 3, $visible);
            $bytes .= pack("Ca60", length($_), $_) for ($first, "DEF", "GHI");
            $bytes .= "\0" x (512 - length($bytes));
            substr($bytes, 468, 2) = pack("CC", $caret, $selection);
            return $bytes;
        }
        my $seed = snapshot(1, 0, "ABC", 2);
        my $reports = "";
        my $index = 0;
        for my $step (@steps) {
            my ($name, $report, $visible, $selection) = @$step;
            my $stem = sprintf "%s/холст-%02d-%s", $scratch, ++$index, $name;
            $reports .= $report;
            my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
            my $prefix = $journal . ("\0" x (512 - length($journal))) . $seed;
            my $result = $name eq "return" ? snapshot($visible, $selection, "A\nBC", 3)
                                         : snapshot($visible, $selection, "ABC", 2);
            my $frame = $name eq "return" ? "перенос-из-отчёта"
                      : $visible ? "сеанс-строка" : "холст-3-выбор-$selection";
            open my $mode, ">:raw", "$stem.кадр" or die $!;
            print {$mode} "$frame\n" or die $!;
            close $mode or die $!;
            for my $pair (["вход", "\0" x 512], ["ожидание", $result]) {
                open my $file, ">:raw", "$stem-$pair->[0].raw" or die $!;
                print {$file} $prefix, $pair->[1], "\0" x 2560 or die $!;
                close $file or die $!;
            }
        }
    ' "$scratch"
}

check_system_accesses() {
    "$llvm_bin/llvm-objdump" -d "$output/$1.o" |
        jq -eRs --arg scenario "$2" --arg variant "$3" \
            --slurpfile evidence "$source_dir/свидетельства-a64.json" \
            -f "$source_dir/сверить-системные-инструкции-a64.jq" >/dev/null
}

graph_receipt() {
    local source=$1 assembly=$2 cases=$3 control=$4 guest=$5
    local name=${source##*/}
    local bounds start size words
    bounds=$("$llvm_bin/llvm-nm" --format=posix "$output/$guest.o" |
        awk '$1 == "_fum_arithmetic" && $2 == "T" {print $3, $4}')
    [[ $bounds =~ ^([0-9a-fA-F]+)\ ([0-9a-fA-F]+)$ ]] || return 1
    start=$((16#${BASH_REMATCH[1]}))
    size=$((16#${BASH_REMATCH[2]}))
    (( start % 4 == 0 && size > 0 && size % 4 == 0 )) || return 1
    # Образ — двоичная секция .text с нулевым адресом ELF. ARM64 хоста и гостя — little-endian.
    words=$(LC_ALL=C od -An -v -j "$start" -N "$size" -tx4 "$output/$guest.Image" |
        jq -eRsc --argjson count "$((size / 4))" '
          [scan("[^[:space:]]+")] |
          select(length == $count and all(.[]; test("^[0-9a-f]{8}$")))')
    jq -cn --arg graph "${name%.json}" --arg mode "$mode" \
        --arg source "$(shasum -a 256 < "$source" | cut -d' ' -f1)" \
        --arg assembly "$(shasum -a 256 < "$assembly" | cut -d' ' -f1)" \
        --arg image "$(shasum -a 256 < "$output/$guest.Image" | cut -d' ' -f1)" \
        --argjson words "$words" --argjson cases "$cases" --argjson control "$control" --argjson pageOffset "$((start % 4096))" \
        '{"граф": $graph, "сценарий": $mode, "sha256": {"граф": $source, "arm64": $assembly},
          "слова": $words, "образSHA256": $image, "смещениеВСтранице": $pageOffset,
          "входов": $cases, "подменаОтклонена": $control}'
}

check_vz_input_stream() {
    local prepared=$1 disk=$2 session="$2.session"
    mkdir "$session"
    seed_single_text "$session/seed.raw"
    printf '\001' | dd of="$session/seed.raw" bs=1 seek=982 conv=notrunc 2>/dev/null
    run_live_vz_session "$session" "$prepared/window" "$prepared/guest.Image" "$prepared/vz" \
        "$prepared/option-keyboard.json" --проверить-поток-ввода >/dev/null
    disk="$session/live.raw"
    dd if="$disk" bs=1 skip=1048 count=61 2>/dev/null |
        cmp <(/usr/bin/perl -e 'print chr(60), "x" x 28, "\n", "y" x 31') -
    /usr/bin/perl -e '
        for my $n (28, 6, 30, 1) {
            read(STDIN, my $frame, 512) == 512 or die;
            substr($frame, 0, 16) eq "FUMAINP2".pack("Q<", $n) or die;
        }
        eof(STDIN) or die;
    ' < "$disk.frames"
    dd if="$disk.frames" of="$disk.short" bs=512 count=3 2>/dev/null
    if verify_vz_frames "$disk.short" "$disk.hid.sha256" >/dev/null 2>&1; then
        printf 'Принят неполный поток ввода.\n' >&2
        return 65
    fi
    mkdir "$session/second"
    cp "$disk" "$session/second/seed.raw"
    run_live_vz_session "$session/second" "$prepared/window" "$prepared/guest.Image" "$prepared/vz" \
        "$prepared/option-keyboard.json" --проверить-поток-ввода >/dev/null
    dd if="$session/second/live.raw" bs=1 skip=1560 count=121 2>/dev/null |
        cmp <(/usr/bin/perl -e 'print chr(120), ("x" x 28 . "\n" . "y" x 31) x 2') -
    mkdir "$session/third"
    cp "$session/second/live.raw" "$session/third/seed.raw"
    run_live_vz_session "$session/third" "$prepared/window" "$prepared/guest.Image" "$prepared/vz" \
        "$prepared/option-keyboard.json" --проверить-паузу-сеанса >/dev/null
    dd if="$session/third/live.raw" bs=1 skip=2072 count=122 2>/dev/null |
        cmp <(/usr/bin/perl -e 'print chr(121), ("x" x 28 . "\n" . "y" x 31) x 2, "\n"') -
}

verify_vz_frames() {
    MIN_REPORTS=${3:-31} /usr/bin/perl -MDigest::SHA -e '
        my $hash = Digest::SHA->new(256);
        my $count = 0;
        while (!eof(STDIN)) {
            read(STDIN, my $frame, 512) == 512 or die;
            my ($magic, $n) = unpack("a8Q<", $frame);
            $magic eq "FUMAINP2" && $n >= 1 && $n <= 30 or die;
            substr($frame, 16 + 16*$n) eq "\0" x (496 - 16*$n) or die;
            $hash->add(substr($frame, 16, 16*$n));
            $count += $n;
        }
        $count >= $ENV{MIN_REPORTS} or die;
        print "$count ", $hash->hexdigest, "\n";
    ' < "$1" | cmp - "$2"
}

replay_vz_frames() {
    local disk=$1 image=$2 runner=$3 i frames source="$1.frames"
    if [[ -e "$source" ]]; then
        dd if="$disk" bs=512 count=1 2>/dev/null | cmp <(/usr/bin/perl -e 'print "FUMAINP3", "\0" x 504') - || return
        verify_vz_frames "$disk.frames" "$disk.hid.sha256" || return
    else
        source=$disk
        dd if="$disk" bs=512 count=1 2>/dev/null | verify_vz_frames /dev/stdin "$disk.hid.sha256" 1 || return
    fi
    frames=$(wc -c < "$source") || return
    if [[ $source == "$disk" ]]; then frames=512; fi
    local original="${disk%/*}/seed.raw" slot
    slot=$(/usr/bin/perl -e '
        read(STDIN, my $seed, 4096) == 4096 && eof(STDIN) or die;
        for my $i (2..7) {
            next if unpack("Q<", substr($seed, 512*$i+8, 8));
            substr($seed, 512*$i) eq "\0" x (512*(8-$i)) or die;
            print $i;
            exit;
        }
        die;
    ' < "$original") || return
    dd if="$original" bs=512 skip=$((slot-1)) count=1 of="$disk.seed" 2>/dev/null || return
    for ((i=0; i<frames/512; i++)); do
        {
            dd if="$source" bs=512 skip="$i" count=1 2>/dev/null || return
            cat "$disk.seed" || return
            dd if=/dev/zero bs=512 count=6 2>/dev/null || return
        } > "$disk.next"
        bounded "$runner" --проверить-arm64 "$image" "$disk.next" --запись-и-графика |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') - || return
        dd if="$disk.next" bs=512 skip=2 count=1 of="$disk.seed" 2>/dev/null || return
    done
    cp "$original" "$disk.expected" || return
    dd if="$disk" of="$disk.expected" bs=512 count=1 conv=notrunc 2>/dev/null || return
    dd if="$disk.seed" of="$disk.expected" bs=512 seek="$slot" count=1 conv=notrunc 2>/dev/null || return
    cmp "$disk.expected" "$disk"
}

run_live_vz_session() {
    local session=$1 window=$2 image=$3 runner=$4 layout=$5
    cp "$session/seed.raw" "$session/live.raw" || return
    printf 'Каталог живого сеанса Apple VM: %s\n' "$session"
    FUMA_A64_OPTION_LAYOUT="$layout" \
        "$window" "$image" "$session/live.raw" --живой-сеанс "${@:6}" |
        cmp <(printf 'FUMA:VZ:HID:OK\n') - || return
    if [[ -e "$session/live.raw.frames" ]]; then
        replay_vz_frames "$session/live.raw" "$image" "$runner" || return
        printf "Поток ввода совпал при повторе в Apple VM.\n"
        return 0
    fi
    if ! cmp -s "$session/seed.raw" "$session/live.raw"; then
        cp "$session/seed.raw" "$session/replay-input.raw" || return
        dd if="$session/live.raw" of="$session/replay-input.raw" bs=512 count=1 conv=notrunc 2>/dev/null || return
        cp "$session/replay-input.raw" "$session/replay.raw" || return
        bounded "$runner" --проверить-arm64 "$image" "$session/replay.raw" --запись-и-графика |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') - || return
        cmp "$session/live.raw" "$session/replay.raw" || return
    fi
}

check_vz_report_fingerprint() {
    local disk=$1 count=$2
    {
        printf '%s ' "$count"
        dd if="$disk" bs=16 skip=1 count="$count" 2>/dev/null | shasum -a 256 | cut -d' ' -f1
    } | cmp -s - "$disk.hid.sha256"
}

live_vz_files=(window vz guest.Image seed.raw option-keyboard.json)

run_scenario() {
case "${1:-}" in
    --vz-проверить-аккорд-сеанса)
        [[ ( $# == 2 || ( $# == 3 && $3 == /* && -f $3 && -r $3 ) ) && $2 == /* && -d $2 ]] || exit 2
        session=$2
        if ! cmp -s "$session/live.raw" "$session/replay.raw" ||
           ! cmp -s "$session/live.raw" "$session/unix.raw"; then
            printf 'Для проверки аккорда нужны три побайтно совпадающих диска.\n' >&2
            exit 65
        fi
        /usr/bin/perl -e '
            sub disk {
                open my $file, "<:raw", shift or die "Не удалось открыть диск\n";
                local $/;
                my $bytes = <$file>;
                die "Неверный размер диска\n" unless length($bytes) == 4096;
                return $bytes;
            }
            my ($seed, $live) = map { disk($_) } @ARGV;
            my $empty = ("\0" x 512) . pack("Q<3", 0, 1, 1) . ("\0" x 3560);
            die "Нужна исходная пустая полоса\n" unless $seed eq $empty;
            my $prefix = "FUMAINP2" . pack("Q<", 7);
            die "Ожидалось семь отчётов аккорда и контрольного символа\n"
                unless substr($live, 0, 16) eq $prefix;

            my %mask_for;
            for my $mask (0 .. 7) {
                my @keys = ((($mask & 4) ? (13) : ()), (($mask & 1) ? (44) : ()));
                my @payload = (($mask & 2) ? 8 : 0, 0, @keys, (0) x (6 - @keys));
                $mask_for{pack("Q<C8", 0, @payload)} = $mask;
            }
            my @masks = map {
                $mask_for{substr($live, 16 + 16 * $_, 16)} // die "Неверный отчёт клавиатуры\n"
            } 0 .. 5;
            die "Отчёты не подтверждают вход в аккорд\n"
                unless $masks[0] == 1 && $masks[1] == 3 && $masks[2] == 7;
            for my $index (3 .. 5) {
                my ($old, $next) = @masks[$index - 1, $index];
                my $removed = $old ^ $next;
                die "Ожидалось отпускание одной клавиши\n"
                    unless ($old & $next) == $next && ($removed == 1 || $removed == 2 || $removed == 4);
            }
            die "Ожидался контрольный символ x\n"
                unless substr($live, 112, 16) eq pack("Q<2", 2, 0x78);

            my $snapshot = pack("Q<3C", 0, 1, 1, 2) . "\nx" . ("\0" x 485);
            substr($snapshot, 468, 1) = pack("C", 3);
            my $expected = substr($live, 0, 128) . ("\0" x 384) . substr($seed, 512, 512)
                         . $snapshot . ("\0" x 2560);
            die "Снимок не совпадает с одним LF и символом x\n" unless $live eq $expected;
        ' "$session/seed.raw" "$session/live.raw" || exit 65
        evidence="$session/live.raw.hid.sha256"
        if [[ -e $evidence || -L $evidence ]]; then
            if ! check_vz_report_fingerprint "$session/live.raw" 7; then
                printf 'Отпечаток отчётов окна Apple VM не совпал с журналом гостя.\n' >&2
                exit 65
            fi
        fi
        if [[ $# == 3 ]]; then
            scratch=$(mktemp -d "$output/повтор-аккорда-rv64.XXXXXXXX")
            cp "$session/seed.raw" "$scratch/rv64.raw"
            dd if="$session/live.raw" of="$scratch/rv64.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            rv64="$repo/fuma/packages/три-исполнителя/RISC-V/повторить-ввод.sh"
            if ! bash "$rv64" "$3" "$scratch/rv64.raw" > "$scratch/rv64.stdout" ||
               ! printf 'FUMA:OK\n' | cmp -s - "$scratch/rv64.stdout"; then
                printf 'Повтор аккорда на RV64 не завершился успешно. %s\n' "$scratch" >&2
                exit 65
            fi
            if ! cmp -s "$session/live.raw" "$scratch/rv64.raw"; then
                printf 'Диск повтора аккорда на RV64 не совпал с живым диском. %s\n' "$scratch" >&2
                exit 65
            fi
        fi
        printf 'FUMA:VZ:CHORD:OK\n'
        ;;
    --vz-запустить-живой-сеанс)
        [[ $# == 2 && $2 == /* && -d $2 ]] || exit 2
        prepared=$(cd "$2" && pwd -P)
        [[ -x $prepared/window && -x $prepared/vz && -f $prepared/SHA256SUMS ]] || exit 2
        if [[ -e $prepared/unix-replay || -L $prepared/unix-replay ]]; then
            [[ -x $prepared/unix-replay && ! -L $prepared/unix-replay ]] || exit 2
            live_vz_files+=(unix-replay)
        fi
        if ! (cd "$prepared" && shasum -a 256 "${live_vz_files[@]}" | cmp - SHA256SUMS); then
            printf 'Отпечатки подготовленного сеанса Apple VM не совпали.\n' >&2
            exit 65
        fi
        session=$(mktemp -d "$prepared/session.XXXXXXXX")
        cp "$prepared/seed.raw" "$session/seed.raw"
        run_live_vz_session "$session" "$prepared/window" "$prepared/guest.Image" "$prepared/vz" \
            "$prepared/option-keyboard.json"
        ;;
    --собрать-повтор-ввода-unix)
        [[ $# == 2 && $2 == /* && ! -e $2 && ! -L $2 ]]
        scratch=$(mktemp -d "$output/unix-input.XXXXXXXX")
        build_input_graphs "$scratch"
        build_unix_input_replay "$scratch" "$2"
        ;;
    "")
        [[ $# == 0 ]]
        assemble qemu
        bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
            -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
            -no-reboot -kernel "$output/qemu.Image" </dev/null > "$output/qemu.stdout"
        printf 'FUMA:11\n' | cmp - "$output/qemu.stdout"
        cat "$output/qemu.stdout"
        ;;
    --vz-граф-адресов)
        mode=$1
        [[ $# == 1 && -r ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        source="$source_dir/проба-адресного-графа.S"
        program="$output/адресный-граф.json"
        jq -n '[
            {"метка":"start"},
            {"операция":"adrp","операнды":["x9","next"]},
            {"метка":"next"},
            {"операция":"adrp","операнды":["x10","start"]},
            {"операция":"sub","операнды":["x0","x9","x10"]},
            {"операция":"movz","операнды":["x1","#1"]},
            {"операция":"ret","операнды":[]}
        ]' > "$program"
        translation=$(jq -c '{"arm64Инструкции":.}' "$program")
        build_address_graph() {
            local name=$1 offset=$2 expected=$3
            shift 3
            assemble_source "$name" "$source" "-DFUMA_GRAPH_OFFSET=$offset" "-DFUMA_EXPECTED=$expected" "$@"
        }
        receipts=()
        for offset in 0 4092; do
            expected=0
            if [[ "$offset" == 4092 ]]; then expected=4096; fi
            guest="vz-address-graph-$offset"
            build_address_graph "$guest-reference" "$offset" "$expected"
            encode_graph_binary "$translation" "$output/$guest" "$output/$guest-reference.o"
            build_address_graph "$guest" "$offset" "$expected" "-DFUMA_GRAPH_MACHINE=\"$output/$guest.bin\""
            compare_graph_images "$guest-reference" "$guest"
            bounded "$output/vz" --проверить-arm64 "$output/$guest.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            receipt=$(graph_receipt "$program" "$source" 1 null "$guest" |
                jq -ce --argjson offset "$offset" --argjson expected "$expected" '
                    select(."смещениеВСтранице" == $offset) | . + {"разностьАдресов":$expected}')
            receipts+=("$receipt")
        done
        build_address_graph vz-address-graph-control 4092 4096 "-DFUMA_GRAPH_MACHINE=\"$output/vz-address-graph-0.bin\""
        expect_vz_timeout "$output/vz-address-graph-control.Image" "$output/vz-address-graph-control.stdout" "$output/vz-address-graph-control.stderr"
        printf '%s\n' "${receipts[@]}" | jq -es '{"размещения":.,"подменаОтклонена":true}'
        ;;
    --подготовить-vz)
        [[ $# == 1 && -n ${FUMA_A64_OUTPUT:-} && -z ${FUMA_A64_GRAPH_PROBE:-} ]] || exit 2
        [[ ! -e "$output/vz" && ! -e "$output/FUMStructuringOperatorMemoryProbe" ]] || exit 2
        build_vz
        build_probe
        bundle=FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle
        [[ -d "$(dirname "$probe")/$bundle" && ! -e "$output/$bundle" ]] || exit 2
        cp -R "$(dirname "$probe")/$bundle" "$output/$bundle"
        cp "$probe" "$output/FUMStructuringOperatorMemoryProbe"
        ;;
    --таймер|--таймер-gicv3|--журнал-таймера)
        [[ $# == 1 || ( $# == 2 && "$1" == --журнал-таймера && ( "$2" == --vz || "$2" == --захват-vz || "$2" == --захват-только-vz ) ) ||
           ( $# == 3 && "$1" == --журнал-таймера && "$2" == --захват-только-vz && "$3" == --квитанция ) ]] || exit 2
        if [[ ${3:-} == --квитанция ]]; then exec 3>&1 1>&2; fi
        graphs="$repo/fuma/packages/три-исполнителя"
        build_probe
        graph="$graphs/ARM64/перестановка.json"
        translation=$(translate_arithmetic "$graph" |
            jq -ce '."результат"."значение" | fromjson')
        jq -ej '.arm64 | strings' <<< "$translation" > "$output/timer-graph.s"
        if [[ "$1" == --журнал-таймера ]]; then
            disk=$(mktemp "$output/timer-journal.XXXXXXXX")
            trap 'rm -f -- "$disk" "$disk.original" "$disk.v1" "$disk.first" "$disk.previous"' EXIT
            /usr/bin/perl -e 'print "\xA5" x 512' > "$disk.first"
            cp "$disk.first" "$disk"
            truncate -s 4096 "$disk"
            assemble timer-journal-REPLAY -DFUMA_BLOCK -DFUMA_TIMER_IRQ=0 -DFUMA_TIMER_EVENTS=2 \
                -DFUMA_TIMER_REPLAY "-DFUMA_GRAPH=\"$output/timer-graph.s\""
            run_journal() {
                bounded "$qemu" -no-user-config -nodefaults -machine virt,gic-version=2 -cpu cortex-a72 \
                    -accel tcg -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
                    -no-reboot -global virtio-mmio.force-legacy=false \
                    -kernel "$output/timer-journal-$1.Image" \
                    -drive "file=$disk,if=none,format=raw,cache=writeback,id=fuma,readonly=$2" \
                    -device virtio-blk-device,drive=fuma </dev/null
            }
            interpret_journal() {
                /usr/bin/perl -MJSON::PP=encode_json -e '
                    open my $f, "<", $ARGV[0] or die $!; binmode $f;
                    seek($f, 512, 0) or die $!;
                    read($f, my $s, 512) == 512 or die "sector";
                    substr($s, 0, 8) =~ /\AFUMIRQ0[12]\z/ or die "signature";
                    my $count = unpack("V", substr($s, 8, 4));
                    $count >= 1 && $count <= 31 or die "count";
                    my @records;
                    for my $i (0 .. $count-1) {
                        my ($irq, $irq_high, $low, $high) = unpack("V4", substr($s, 16+16*$i, 16));
                        $irq_high == 0 or die "IRQ out of range";
                        push @records, [$irq, $high, $low];
                    }
                    print encode_json(\@records);' "$disk" |
                    "$probe" исполнить --определение "$repo/fuma/packages/zhurnal-preryivanij-arm64/определение.json" --вход текст |
                    jq -ce '."результат"."значение" | fromjson'
            }
            timer_direct=false
            if [[ -n ${FUMA_A64_GRAPH_FORMS:-} &&
                  ( ${2:-} == --захват-vz || ${2:-} == --захват-только-vz ) ]]; then
                timer_direct=true
            fi
            assemble_timer_vz() {
                local image=$1
                shift
                local graph_arg="-DFUMA_GRAPH=\"$output/timer-graph.s\""
                if [[ $timer_direct == true ]]; then
                    assemble "$image-clang" "$@" "$graph_arg"
                    encode_graph_binary "$translation" "$output/timer-graph" "$output/$image-clang.o"
                    assemble "$image" "$@" "-DFUMA_GRAPH_MACHINE=\"$output/timer-graph.bin\""
                    compare_graph_images "$image-clang" "$image"
                else
                    assemble "$image" "$@" "$graph_arg"
                fi
            }
            replay_vz() {
                local result=$1
                assemble_timer_vz "timer-journal-vz-$result" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
                    -DFUMA_VZ_BLOCK -DFUMA_TIMER_IRQ=0 -DFUMA_TIMER_EVENTS=2 -DFUMA_TIMER_REPLAY \
                    "-DFUMA_EXPECTED=$result"
                bounded "$output/vz" --проверить-arm64 "$output/timer-journal-vz-$result.Image" "$disk" |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                printf 'VirtIO PCI: журнал → %s\n' "$result"
            }
            if [[ $# -ge 2 ]]; then
                build_vz
            fi
            if [[ ${2:-} == --захват-vz || ${2:-} == --захват-только-vz ]]; then
                assemble_vz_capture() {
                    local image=$1 irq=$2 count=$3 expected=$4
                    shift 4
                    assemble_timer_vz "$image" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
                        -DFUMA_VZ_BLOCK -DFUMA_GIC_VERSION=3 "-DFUMA_TIMER_IRQ=$irq" "-DFUMA_TIMER_EVENTS=$count" \
                        -DFUMA_TIMER_SAVE "-DFUMA_EXPECTED=$expected" "$@"
                }
                capture_vz() {
                    assemble_vz_capture timer-journal-vz-save 1 "$@"
                    check_system_accesses timer-journal-vz-save "--журнал-таймера --захват-только-vz" захват
                    bounded "$output/vz" --проверить-arm64 "$output/timer-journal-vz-save.Image" "$disk" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                }
                for count in 1 2 31; do
                    expected=$(printf '[%s,3,4]' "$count" | "$probe" исполнить --определение "$graph" --вход текст |
                        jq -er '."результат"."значение"')
                    [[ "$expected" == "$((3 + 4 * count))" ]]
                    capture_vz "$count" "$expected"
                    interpret_journal | jq -e --argjson count "$count" \
                        '."статус" == "принят" and ."число" == $count' >/dev/null
                    dd if="$disk" bs=512 count=1 2>/dev/null | cmp "$disk.first" -
                    before=$(shasum -a 256 "$disk")
                    replay_vz "$expected"
                    if [[ "$2" == --захват-vz ]]; then
                        run_journal REPLAY on > "$output/timer-journal-vz-qemu.stdout"
                        printf 'FUMA:%02d\n' "$expected" | cmp - "$output/timer-journal-vz-qemu.stdout"
                        printf 'VirtIO MMIO: журнал Apple VM → %s\n' "$expected"
                    fi
                    [[ "$(shasum -a 256 "$disk")" == "$before" ]]
                    if [[ "$count" == 1 ]]; then
                        dd if="$disk" of="$disk.previous" bs=512 skip=1 count=1 2>/dev/null
                        capture_vz 2 11 -DFUMA_TIMER_STOP_AFTER_BACKUP
                        dd if="$disk" bs=512 skip=1 count=1 2>/dev/null | cmp "$disk.previous" -
                        dd if="$disk" bs=512 skip=2 count=1 2>/dev/null | cmp "$disk.previous" -
                        replay_vz 7
                        printf 'Apple VM: остановка после резерва сохраняет журнал → 7\n'
                    fi
                    if [[ "$count" == 2 ]]; then
                        dd if="$disk" of="$disk.previous" bs=512 skip=1 count=1 2>/dev/null
                    fi
                done
                dd if="$disk" bs=512 skip=2 count=1 2>/dev/null | cmp "$disk.previous" -
                # Меняем младший бит последнего отсчёта, сохраняя заголовок и порядок событий.
                /usr/bin/perl -e '
                    open my $f, "+<", $ARGV[0] or die $!; binmode $f;
                    my $offset = 512 + 16 + 30 * 16 + 8;
                    seek($f, $offset, 0) or die $!;
                    read($f, my $byte, 1) == 1 or die "timestamp";
                    seek($f, $offset, 0) or die $!;
                    print {$f} chr(ord($byte) ^ 1) or die $!;
                    close $f or die $!;' "$disk"
                interpret_journal | jq -e '."статус" == "принят" and ."число" == 31' >/dev/null
                before=$(shasum -a 256 "$disk")
                replay_vz 11
                if [[ "$2" == --захват-vz ]]; then
                    run_journal REPLAY on > "$output/timer-journal-vz-qemu.stdout"
                    printf 'FUMA:11\n' | cmp - "$output/timer-journal-vz-qemu.stdout"
                fi
                [[ "$(shasum -a 256 "$disk")" == "$before" ]]
                printf 'Запасной журнал: 11\n'
                # При закрытой маске тот же таймер не доставляет запись в журнал.
                assemble_vz_capture timer-journal-vz-masked 0 1 7 -DFUMA_TIMER_CHECK_MASKED
                check_system_accesses timer-journal-vz-masked "--журнал-таймера --захват-только-vz" маска-IRQ
                before=$(shasum -a 256 "$disk")
                bounded "$output/vz" --проверить-arm64 "$output/timer-journal-vz-masked.Image" "$disk" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                [[ "$(shasum -a 256 "$disk")" == "$before" ]]
                reject_vz_capture() {
                    local image=$1 flag=$2 status=0
                    assemble_vz_capture "$image" 1 1 7 "$flag"
                    bounded "$output/vz" --проверить-arm64 "$output/$image.Image" "$disk" --запись \
                        > "$output/$image.stdout" 2> "$output/$image.stderr" || status=$?
                    [[ "$status" == 4 && ! -s "$output/$image.stdout" ]]
                    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$image.stderr"
                    [[ "$(shasum -a 256 "$disk")" == "$before" ]]
                }
                reject_vz_capture timer-journal-vz-sre-control -DFUMA_TIMER_EXPECT_SRE_CLEAR
                reject_vz_capture timer-journal-vz-cval-control -DFUMA_TIMER_EXPECT_CVAL_OUTSIDE
                reject_vz_capture timer-journal-vz-daif-clear-control -DFUMA_TIMER_EXPECT_IRQ_MASKED_AFTER_CLEAR
                reject_vz_capture timer-journal-vz-daif-set-control -DFUMA_TIMER_EXPECT_IRQ_UNMASKED_AFTER_SET
                printf 'Apple VM: DAIFClr и DAIFSet подтверждены чтением бита I, подмены ожиданий отклонены\n'
                printf 'Apple VM: запись TVAL обновила CVAL, подмена ожидания отклонена\n'
                printf 'Apple VM: SRE=1 подтверждено чтением после записи, подмена ожидания отклонена\n'
                printf 'Apple VM: таймер сработал, маска IRQ сохранила журнал\n'
                if [[ ${3:-} == --квитанция ]]; then
                    jq -cn --argjson direct "$timer_direct" --arg image "$(shasum -a 256 < "$output/timer-journal-vz-save.Image" | cut -d' ' -f1)" \
                        '{"схема":"fum.arm64-vz-timer.1","сценарий":"--журнал-таймера --захват-только-vz",
                          "уровень":1,"послеНастройки":{"ICC_SRE_EL1":{"SRE":"1"}},
                          "подменаОтклонена":true,"компараторПодтверждён":true,
                          "маскаIRQ":{"послеDAIFClr":"0","послеDAIFSet":"1"},"образSHA256":$image}
                          | if $direct then . + {"прямаяКодировка":true} else . end' >&3
                fi
                exit 0
            fi
            for count in 31 1 2; do
                assemble timer-journal-SAVE -DFUMA_BLOCK -DFUMA_TIMER_IRQ=1 "-DFUMA_TIMER_EVENTS=$count" \
                    -DFUMA_TIMER_SAVE "-DFUMA_GRAPH=\"$output/timer-graph.s\""
                expected=$(printf '[%s,3,4]' "$count" | "$probe" исполнить --определение "$graph" --вход текст |
                    jq -er '."результат"."значение"')
                [[ "$expected" == "$((3 + 4 * count))" ]]
                run_journal SAVE off > "$output/timer-journal-save.stdout"
                printf 'FUMA:%02d\n' "$expected" | cmp - "$output/timer-journal-save.stdout"
                interpret_journal | jq -e --argjson count "$count" \
                    '."статус" == "принят" and ."число" == $count' >/dev/null
                dd if="$disk" bs=512 count=1 2>/dev/null | cmp "$disk.first" -
                before=$(shasum -a 256 "$disk")
                run_journal REPLAY on > "$output/timer-journal-replay.stdout"
                cmp "$output/timer-journal-save.stdout" "$output/timer-journal-replay.stdout"
                if [[ $# == 2 ]]; then
                    replay_vz "$expected"
                fi
                [[ "$(shasum -a 256 "$disk")" == "$before" ]]
                cat "$output/timer-journal-save.stdout" "$output/timer-journal-replay.stdout"
                if [[ "$count" == 1 ]]; then
                    dd if="$disk" of="$disk.previous" bs=512 skip=1 count=1 2>/dev/null
                    assemble timer-journal-STOP -DFUMA_BLOCK -DFUMA_TIMER_IRQ=1 -DFUMA_TIMER_EVENTS=2 \
                        -DFUMA_TIMER_SAVE -DFUMA_TIMER_STOP_AFTER_BACKUP "-DFUMA_GRAPH=\"$output/timer-graph.s\""
                    run_journal STOP off > "$output/timer-journal-stop.stdout"
                    printf 'FUMA:BACKUP\n' | cmp - "$output/timer-journal-stop.stdout"
                    dd if="$disk" bs=512 skip=1 count=1 2>/dev/null | cmp "$disk.previous" -
                    dd if="$disk" bs=512 skip=2 count=1 2>/dev/null | cmp "$disk.previous" -
                    run_journal REPLAY on > "$output/timer-journal-restart.stdout"
                    printf 'FUMA:07\n' | cmp - "$output/timer-journal-restart.stdout"
                fi
            done
            before=$(shasum -a 256 "$disk")
            run_journal SAVE on > "$output/timer-journal-readonly.stdout"
            printf 'FUMA:ERROR\n' | cmp - "$output/timer-journal-readonly.stdout"
            [[ "$(shasum -a 256 "$disk")" == "$before" ]]
            assemble timer-journal-NO-FLUSH -DFUMA_BLOCK -DFUMA_TIMER_IRQ=1 -DFUMA_TIMER_EVENTS=2 \
                -DFUMA_TIMER_SAVE -DFUMA_TEST_MASK_BLOCK_FLUSH "-DFUMA_GRAPH=\"$output/timer-graph.s\""
            run_journal NO-FLUSH off > "$output/timer-journal-no-flush.stdout"
            printf 'FUMA:ERROR\n' | cmp - "$output/timer-journal-no-flush.stdout"
            [[ "$(shasum -a 256 "$disk")" == "$before" ]]
            printf 'QEMU: образ не меняется при отказе записи без FLUSH или на диске только для чтения\n'
            cp "$disk" "$disk.original"
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                open my $f, "<", $ARGV[0] or die $!; binmode $f;
                seek($f, 512, 0) or die $!;
                read($f, my $s, 512) == 512 or die "sector";
                my $crc = unpack("V", substr($s, 12, 4, ""));
                $crc == crc32($s) or die "CRC mismatch";' "$disk.original"
            cp "$disk.original" "$disk.v1"
            dd if=/dev/zero of="$disk.v1" bs=512 count=1 seek=2 conv=notrunc 2>/dev/null
            printf '1' | dd of="$disk.v1" bs=1 seek=519 conv=notrunc 2>/dev/null
            dd if=/dev/zero of="$disk.v1" bs=1 count=4 seek=524 conv=notrunc 2>/dev/null
            cp "$disk.v1" "$disk"
            run_journal REPLAY on > "$output/timer-journal-v1.stdout"
            printf 'FUMA:11\n' | cmp - "$output/timer-journal-v1.stdout"
            reject_journal() {
                cp "$disk.v1" "$disk"
                printf '%b' "$2" | dd of="$disk" bs=1 seek="$1" conv=notrunc 2>/dev/null
                run_journal REPLAY on > "$output/timer-journal-corrupt.stdout"
                printf 'FUMA:ERROR\n' | cmp - "$output/timer-journal-corrupt.stdout"
            }
            reject_journal 512 X
            reject_journal 520 '\040'
            reject_journal 528 '\032'
            interpret_journal | jq -e '."статус" == "отказ" and ."число" == null' >/dev/null
            reject_journal 560 '\001'
            cp "$disk.original" "$disk"
            # Недопустимый IRQ при корректной CRC не должен вытеснить целый снимок.
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                open my $f, "+<", $ARGV[0] or die $!; binmode $f;
                seek($f, 512, 0) or die $!;
                read($f, my $s, 512) == 512 or die "sector";
                substr($s, 16, 8, pack("V2", 26, 0));
                my $crc = crc32(substr($s, 0, 12) . substr($s, 16));
                substr($s, 12, 4, pack("V", $crc));
                seek($f, 512, 0) or die $!;
                print {$f} $s or die $!;
                close $f or die $!;' "$disk"
            run_journal REPLAY on > "$output/timer-journal-invalid.stdout"
            printf 'FUMA:07\n' | cmp - "$output/timer-journal-invalid.stdout"
            run_journal SAVE off > "$output/timer-journal-save.stdout"
            printf 'FUMA:11\n' | cmp - "$output/timer-journal-save.stdout"
            dd if="$disk" bs=512 skip=2 count=1 2>/dev/null | cmp "$disk.previous" -
            cp "$disk.original" "$disk"
            # Изменяем младший бит отсчёта, сохраняя порядок двух событий.
            /usr/bin/perl -e 'open my $f, "+<", $ARGV[0] or die $!; binmode $f;
                seek($f, 536, 0) or die $!; read($f, my $b, 1) == 1 or die "timestamp";
                seek($f, 536, 0) or die $!; print {$f} chr(ord($b) ^ 1) or die $!;
                close $f or die $!;' "$disk"
            # Предыдущий образ записал гость до перезаписи основного.
            dd if="$disk" bs=512 skip=2 count=1 2>/dev/null | cmp "$disk.previous" -
            run_journal REPLAY on > "$output/timer-journal-recovered.stdout"
            printf 'FUMA:07\n' | cmp - "$output/timer-journal-recovered.stdout"
            cat "$output/timer-journal-recovered.stdout"
            if [[ $# == 2 ]]; then
                before=$(shasum -a 256 "$disk")
                replay_vz 7
                [[ "$(shasum -a 256 "$disk")" == "$before" ]]
            fi
            printf X | dd of="$disk" bs=1 seek=1024 conv=notrunc 2>/dev/null
            run_journal REPLAY on > "$output/timer-journal-corrupt.stdout"
            printf 'FUMA:ERROR\n' | cmp - "$output/timer-journal-corrupt.stdout"
            cat "$output/timer-journal-corrupt.stdout"
            exit 0
        fi
        gic_version=2
        if [[ "$1" == --таймер-gicv3 ]]; then
            gic_version=3
        fi
        run_timer() {
            timeout -k 2 5 "$qemu" -no-user-config -nodefaults -machine "virt,gic-version=$gic_version" -cpu cortex-a72 \
                -accel tcg -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
                -no-reboot -kernel "$output/$1.Image" </dev/null
        }
        for count in 1 2; do
            expected=$((3 + 4 * count))
            actual=$(printf '[%s,3,4]' "$count" | "$probe" исполнить --определение "$graph" --вход текст |
                jq -er '."результат"."значение"')
            [[ "$actual" == "$expected" ]]
            assemble qemu-timer "-DFUMA_GIC_VERSION=$gic_version" -DFUMA_TIMER_IRQ=1 "-DFUMA_TIMER_EVENTS=$count" \
                "-DFUMA_GRAPH=\"$output/timer-graph.s\""
            run_timer qemu-timer > "$output/qemu-timer.stdout"
            printf 'FUMA:%02d\n' "$expected" | cmp - "$output/qemu-timer.stdout"
            cat "$output/qemu-timer.stdout"
        done
        assemble qemu-timer-masked "-DFUMA_GIC_VERSION=$gic_version" -DFUMA_TIMER_IRQ=0 -DFUMA_TIMER_EVENTS=1 \
            "-DFUMA_GRAPH=\"$output/timer-graph.s\""
        status=0
        run_timer qemu-timer-masked > "$output/qemu-timer-masked.stdout" \
            2> "$output/qemu-timer-masked.stderr" || status=$?
        [[ "$status" == 124 && ! -s "$output/qemu-timer-masked.stdout" ]]
        ;;
    --графы)
        [[ $# == 1 || ( $# == 2 && "$2" == --vz ) ||
           ( $# == 3 && "$2" == --vz && "$3" == --квитанция ) ]] || exit 2
        mode=$1
        if [[ ${2:-} == --vz ]]; then build_vz; fi
        graphs="$repo/fuma/packages/три-исполнителя"
        build_probe
        bash "$source_dir/охват-графов.sh" "$probe" | cmp "$source_dir/охват-графов.json" -
        quick=$(jq -er '.[] | select(has("быстрыйОтвет")) |
            [."граф", ."быстрыйОтвет"] | @tsv' "$graphs/ARM64/эталоны.json")
        while IFS=$'\t' read -r name expected; do
            if [[ $name == программа ]]; then
                source="$graphs/$name.json"
            else
                source="$graphs/ARM64/$name.json"
            fi
            actual=$(printf '[2,3,4]' | "$probe" исполнить --определение "$source" --вход текст |
                jq -er '."результат"."значение"')
            [[ "$actual" == "$expected" ]]
            translate_arithmetic "$source" |
                jq -ej '."результат"."значение" | fromjson | .arm64 | strings' > "$output/current-graph.s"
            if [[ ${2:-} == --vz ]]; then
                assemble vz-graph -DFUMA_VZ "-DFUMA_EXPECTED=$expected" "-DFUMA_GRAPH=\"$output/current-graph.s\""
                bounded "$output/vz" --проверить-arm64 "$output/vz-graph.Image" |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            else
                assemble qemu-graph "-DFUMA_GRAPH=\"$output/current-graph.s\""
                bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
                    -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
                    -no-reboot -kernel "$output/qemu-graph.Image" </dev/null > "$output/qemu-graph.stdout"
                printf 'FUMA:%02d\n' "$expected" | cmp - "$output/qemu-graph.stdout"
            fi
            if [[ ${3:-} == --квитанция ]]; then
                graph_receipt "$source" "$output/current-graph.s" 1 null vz-graph
            else
                printf '%s → %s\n' "${source#"$graphs/"}" "$actual"
            fi
        done <<< "$quick"
        ;;
    --блок)
        [[ $# == 1 ]]
        assemble qemu-block -DFUMA_BLOCK
        invoke_block() {
            bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
                -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
                -no-reboot -global virtio-mmio.force-legacy=false \
                -kernel "$output/qemu-block.Image" "$@" </dev/null
        }
        for operand in 2 5; do
            # Один сектор, первый байт — значение первого аргумента, остальное равно нулю.
            printf '%s' "$operand" > "$output/сектор"
            truncate -s 512 "$output/сектор"
            invoke_block -drive "file=$output/сектор,if=none,format=raw,readonly=on,id=fuma" \
                -device virtio-blk-device,drive=fuma > "$output/block-$operand.stdout"
            printf 'FUMA:%02d\n' "$((3 + 4 * operand))" | cmp - "$output/block-$operand.stdout"
            cat "$output/block-$operand.stdout"
        done
        printf x > "$output/сектор"
        truncate -s 512 "$output/сектор"
        invoke_block -drive "file=$output/сектор,if=none,format=raw,readonly=on,id=fuma" \
            -device virtio-blk-device,drive=fuma > "$output/block-invalid.stdout"
        printf 'FUMA:ERROR\n' | cmp - "$output/block-invalid.stdout"
        invoke_block > "$output/block-absent.stdout"
        printf 'FUMA:ERROR\n' | cmp - "$output/block-absent.stdout"
        cat "$output/block-absent.stdout"
        ;;
    --vz-привилегии|--vz-sve-недоступен)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        disk=$(mktemp "$output/vz-el.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_EXPECTED=23)
        marker='\241'
        word=d538424b
        message='ARM64 CurrentEL: чтение на EL1, исключение из EL0'
        if [[ $1 == --vz-sve-недоступен ]]; then
            common+=(-march=armv8-a+sve -DFUMA_SVE_ABSENT)
            marker='\242'
            word=2518e3e0
            message='ARM64 SVE: поле признака равно нулю, PTRUE вызвала исключение из EL0'
        fi
        direct=false
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            current_word=$(jq -er -L "$source_dir" --arg scenario --vz-привилегии \
                -f "$source_dir/сверить-привилегии-vz.jq" "$FUMA_A64_GRAPH_FORMS")
            [[ "$current_word" == d538424b ]]
            common+=("-DFUMA_CURRENTEL_WORD=0x$current_word")
            if [[ $1 == --vz-sve-недоступен ]]; then
                sve_word=$(jq -er -L "$source_dir" --arg scenario "$1" \
                    -f "$source_dir/сверить-привилегии-vz.jq" "$FUMA_A64_GRAPH_FORMS")
                [[ "$sve_word" == "$word" ]]
                common+=("-DFUMA_PTRUE_WORD=0x$sve_word")
            fi
            direct=true
        fi
        assemble vz-el0 "${common[@]}" -DFUMA_EL0_TRAP=0
        if [[ $1 == --vz-sve-недоступен ]]; then
            "$llvm_bin/llvm-objdump" -d --mattr=+sve "$output/vz-el0.o" |
                awk '$3 == "ptrue" {print $2}' | cmp <(printf '%s\n' "$word") -
        else
            "$llvm_bin/llvm-objdump" -d "$output/vz-el0.o" |
                awk '$3 == "mrs" && $5 == "CurrentEL" {print $2}' | cmp <(printf '%s\n%s\n' "$word" "$word") -
        fi
        printf 5 > "$disk"
        truncate -s 4096 "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-el0.Image" "$disk" --запись \
            > "$output/vz-el0.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-el0.stdout"
        cmp "$disk" <(printf 5; head -c 511 /dev/zero; printf '%b' "$marker"; head -c 3583 /dev/zero)
        assemble vz-el0-control "${common[@]}" -DFUMA_EL0_TRAP=24
        printf 5 > "$disk"
        truncate -s 4096 "$disk"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-el0-control.Image" "$disk" --запись \
            > "$output/vz-el0-control.stdout" 2> "$output/vz-el0-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-el0-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-el0-control.stderr"
        cmp "$disk" <(printf 5; head -c 4095 /dev/zero)
        if [[ ${2:-} == --квитанция ]]; then
            jq -cn --arg scenario "$1" --arg word "$word" --argjson direct "$direct" \
                --arg image "$(shasum -a 256 < "$output/vz-el0.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/vz-el0-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":$scenario,"слово":$word,"образSHA256":$image,"контрольSHA256":$control,
                  "уровеньЧтенияCurrentEL":1,"уровеньОтказа":0,"классИсключения":0,"подменаОтклонена":true}
                  | if $direct then . + {"прямаяКодировка":true} else . end'
        else
            printf '%s\n' "$message"
        fi
        ;;
    --vz-интерпретатор|--vz-интерпретатор-эталоны|--vz-память-листов|--vz-память-вызовов)
        [[ $# == 1 ]]
        swiftc=${FUMA_SWIFTC:?Укажите путь к swiftc из проверенного комплекта Embedded Swift}
        swift_bin=$(cd "$(dirname "$swiftc")" && pwd -P)
        source "$repo/fuma/packages/три-исполнителя/компоновщик-elf.sh.inc"
        target=aarch64-none-none-elf
        lib="$swift_bin/../lib/swift/embedded/$target"
        core="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory"
        shared="$repo/fuma/packages/три-исполнителя"
        build_vz
        build_probe

        # Этот профиль также подключается вне функции при сборке цикла Apple VM.
        declare -a call_flags=()
        if [[ ${1:-} == --vz-память-вызовов ]]; then call_flags=(-DFUMA_CALL_STORE); fi
        "$swiftc" ${call_flags[@]+"${call_flags[@]}"} -enable-experimental-feature Embedded -enable-experimental-feature Extern -wmo \
            -target "$target" -parse-as-library -package-name FUM -Osize -emit-object \
            "$core/ЗакрытыйРазбор.swift" "$core/ПределыИсполнения.swift" "$core/ГрафJSON.swift" \
            "$core/КодированиеУзлаJSON.swift" "$core/ВычислениеГрафаJSON.swift" "$core/ПоискГрафем.swift" "$core/КомпозицияОпределений.swift" \
            "$shared/ВычислительГостя.swift" -o "$output/vz-evaluator-core.o"
        flags=(--target=aarch64-none-elf -ffreestanding -fno-builtin -O2 -Wall -Wextra -Werror)
        "$llvm_bin/clang" "${flags[@]}" -c "$shared/среда-гостя.c" -o "$output/vz-evaluator-common.o"
        "$llvm_bin/clang" "${flags[@]}" -c "$source_dir/среда-интерпретатора-vz.c" -o "$output/vz-evaluator-platform.o"
        guest_args=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK
            -DFUMA_VZ_EVALUATOR -DFUMA_VZ_WRITE -DFUMA_EXPECTED=0)
        if [[ $1 == --vz-интерпретатор-эталоны || $1 == --vz-память-вызовов ]]; then
            sha="$repo/Зависимости/libgit2/src/util/hash/rfc6234"
            "$llvm_bin/clang" "${flags[@]}" -DFUMA_DIGEST_ONLY -I "$sha" -c "$source_dir/отпечаток-программы.c" -o "$output/call-digest.o"
            "$llvm_bin/clang" "${flags[@]}" -c "$sha/sha224-256.c" -o "$output/call-sha.o"
        fi
        if [[ $1 == --vz-интерпретатор-эталоны ]]; then
            counts=$(bash "$shared/подготовить-гостевые-эталоны.sh" "$probe" "$output")
            read -r graph_count case_count <<< "$counts"
            base_suite_args=("${guest_args[@]}")
            guest_args+=(-DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$case_count"
                "-DFUMA_GUEST_CASES=\"$output/эталоны.S\"")
        fi
        if [[ $1 == --vz-память-листов || $1 == --vz-память-вызовов ]]; then
            if [[ $1 == --vz-память-вызовов ]]; then
                graph="$repo/fuma/packages/vyidelyatj-proceduryi/привязать.json"
                local stored rule sha
                stored=$(mktemp -d "$output/call.XXXXXXXX")
                save_call() {
                    printf '%s' "$2" | "$probe" сохранить-вызов "$graph" "$stored/$1" > "$stored/$1.address"
                    jq -ce . "$stored/$1.address"
                }
                local first second
                first=$(save_call first '{"версия":1,"тело":["сложить",["?",0],2],"входы":[7]}')
                second=$(save_call second '{"версия":1,"тело":["вычесть",["?",0],3],"входы":[9]}')
                rule=$(jq -er '."проверка"' <<< "$first")
                local slots=${FUMA_CALL_SLOTS:-5}
                [[ $slots =~ ^[2-5]$ ]] || return 1
                guest_args+=(-DFUMA_CALL_STORE -DFUMA_CALL_SLOTS="$slots" -DFUMA_VZ_STATE_CAPACITY)
                jq -ce --arg rule "$rule" --slurpfile reply "$repo/fuma/packages/vyidelyatj-proceduryi/снимок-вызова.json" --slurpfile lookup "$repo/fuma/packages/vyidelyatj-proceduryi/выбрать-запись.json" '
                  select(."версия"==3) | ."шаги"[0]."аргументы"."граф" |
                  ."переменные" = ([{"имя":"редакция","значение":$rule}] + ."переменные") |
                  ."переменные" = [."переменные"[] | if ."имя"=="эталон" then $lookup[0][] else . end] |
                  (."переменные"[] | select(."имя"=="вызов")."значение") = ["переменная","эталон"] |
                  ."результат" as $binding |
                  ."переменные" += ($reply[0]."переменные" | walk(if . == ["переменная","проверить-вызов"] then $binding else . end)) |
                  ."результат" = $reply[0]."результат"
                ' "$graph" > "$output/граф-памяти.json"
            else
                graph="$repo/fuma/packages/текстовый-буфер/листы-и-холст.json"
                jq -ce '."шаги"[0]."аргументы"."граф"' "$graph" > "$output/граф-памяти.json"
            fi
            guest_args+=("-DFUMA_VZ_STATE_PROGRAM=\"$output/граф-памяти.json\"")
        fi
        link_evaluator_image() {
        "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
            "${guest_args[@]}" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
        elf="$output/vz-evaluator.elf"
        image="$output/vz-evaluator.Image"
        if [[ ${call_flags[0]:-} == -DFUMA_GUEST_TRANSFER ]]; then
            elf="$output/vz-$tag.elf"
            image="$output/vz-$tag.Image"
        fi
        embedded_libraries=()
        # При отдельной линковке аргументы вызывающей функции уже другие.
        if [[ -n ${call_flags[0]:-} ]]; then embedded_libraries+=("$output/call-digest.o" "$output/call-sha.o"); fi
        if [[ -f "$lib/libswiftCore.a" ]]; then
            embedded_libraries+=("$lib/libswiftCore.a")
        fi
        embedded_libraries+=("$lib/libswiftUnicodeDataTables.a" "$lib/libswiftEmbeddedPlatformPOSIX.a")
        "${fuma_elf_link[@]}" -m aarch64elf -pie --no-dynamic-linker -z notext -T "$source_dir/размещение-интерпретатора-vz.ld" \
            "$output/vz-evaluator-boot.o" "$output/vz-evaluator-common.o" "$output/vz-evaluator-platform.o" \
            "$output/vz-evaluator-core.o" "${embedded_libraries[@]}" -o "$elf"
        "$llvm_bin/llvm-readelf" -r "$elf" |
            awk '/R_AARCH64_/ {++n; if ($3!="R_AARCH64_RELATIVE") bad=1} END {exit (n==0 || bad)}'
        "$llvm_bin/llvm-objcopy" -O binary "$elf" "$image"
        image_size=$(od -An -tu8 -j16 -N8 "$image" | tr -d '[:space:]')
        [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$image") ]]
        truncate -s "$image_size" "$image"
        }
        link_evaluator_image

        if [[ $1 == --vz-интерпретатор-эталоны ]]; then
            bounded "$output/vz" --проверить-arm64 "$image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            call_flags=(-DFUMA_GUEST_TRANSFER)
            while read -r tag chain_count <&3; do
                guest_args=("${base_suite_args[@]}" "${call_flags[@]}" -DFUMA_VZ_EVALUATOR_SUITE
                    -DFUMA_SUITE_WORK_MIB=8 "-DFUMA_GUEST_COUNT=$chain_count" "-DFUMA_GUEST_CASES=\"$output/поиск-$tag.S\"")
                link_evaluator_image
                bounded "$output/vz" --проверить-arm64 "$image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                printf 'Apple VM: проверена передача результата поиска %s\n' "$tag"
            done 3< "$output/цепочки-поиска"
            printf 'Apple VM: общий интерпретатор сверил %s графов на %s входах\n' "$graph_count" "$case_count"
            exit 0
        fi

        if [[ $1 == --vz-память-листов || $1 == --vz-память-вызовов ]]; then
            disk=$(mktemp "$output/vz-state.XXXXXXXX")
            trap 'rm -f -- "$disk"' EXIT
            initial='{"лист":0,"листы":["Первый лист"],"текст":true}'
            write_sector() {
                /usr/bin/perl -e '
                    my $payload = $ARGV[0];
                    die "Сектор не вмещает запись" unless length($payload) <= 504;
                    print pack("V2", length($payload), 0), $payload, "\0" x (504 - length($payload));
                ' -- "$1"
            }
            apply_event() {
                local event=$1 previous=$2 expected=$3 input host
                input=$(jq -ce --argjson event "$event" '. + {"событие":$event}' <<< "$previous")
                host=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст |
                    jq -er '."результат"."значение" | strings')
                [[ "$host" == "$expected" ]]

                verify_state_sector "$event" "$expected"
            }
            local state_mode=$1
            verify_state_sector() {
                local event=$1 expected=$2
                if [[ $state_mode == --vz-память-вызовов ]]; then
                    printf "%s" "$event" | "$probe" сохранить-запрос "$stored" > /dev/null
                    expected=$(jq -ceS --argjson address "$event" '{"отказ":null,"адрес":$address} + .' <<< "$expected")
                fi
                write_sector "$event" > "$output/vz-state-event.raw"
                dd if="$output/vz-state-event.raw" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$output/vz-state-expected.raw"
                write_sector "$expected" > "$output/vz-state-next.raw"
                dd if="$output/vz-state-next.raw" of="$output/vz-state-expected.raw" \
                    bs=512 count=1 seek="$next_sector" conv=notrunc 2>/dev/null
                verify_state_shutdown
                next_sector=$((next_sector + 1))
            }
            verify_state_shutdown() {
                bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$output/vz-state-expected.raw" "$disk"
            }
            if [[ $1 == --vz-память-вызовов ]]; then
                next_sector=$((slots + 2))
                truncate -s 8192 "$disk"
                write_sector "$(cat "$stored/first")" > "$output/vz-state-seed.raw"
                truncate -s "$(((slots - 1) * 512))" "$output/vz-state-seed.raw"
                write_sector "$(cat "$stored/second")" >> "$output/vz-state-seed.raw"
                write_sector '{"номер":0}' >> "$output/vz-state-seed.raw"
                dd if="$output/vz-state-seed.raw" of="$disk" bs=512 count="$((slots + 1))" seek=1 conv=notrunc 2>/dev/null
                verify_state_sector "$second" '{"номер":1,"ответ":[["вычесть",["?",0],3],[9]]}'
                verify_state_sector "$first" '{"номер":2,"ответ":[["сложить",["?",0],2],[7]]}'
                verify_state_sector "$(jq -c '."запись"="нет"' <<< "$first")" '{"номер":3,"ответ":null,"отказ":"запись"}'
                verify_state_sector "$(jq -c '."проверка"="нет"' <<< "$first")" '{"номер":4,"ответ":null,"отказ":"редакция"}'
                write_sector "$(cat "$stored/first") " > "$output/call-changed.raw"
                dd if="$output/call-changed.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                verify_state_sector "$first" '{"номер":5,"ответ":null,"отказ":"запись"}'
                verify_state_sector "$second" '{"номер":6,"ответ":[["вычесть",["?",0],3],[9]]}'
                write_sector "{" > "$output/call-changed.raw"
                dd if="$output/call-changed.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                verify_state_sector "$second" '{"номер":7,"ответ":[["вычесть",["?",0],3],[9]]}'
                verify_state_sector "$first" '{"номер":8,"ответ":null,"отказ":"запись"}'
                dd if="$disk" of="$output/call-copy.raw" bs=512 count=1 skip="$slots" 2>/dev/null
                dd if="$output/call-copy.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                verify_state_sector "$second" '{"номер":9,"ответ":[["вычесть",["?",0],3],[9]]}'
                local number=9 sectors
                for sectors in 16 32; do
                    # Второй проход добавляет две пустые страницы к тому же диску.
                    truncate -s "$((sectors * 512))" "$disk"
                    if (( sectors == 32 )); then
                        local invalid='{"версия":1,"тело":["сложить",["?",1],2],"входы":[7]}' digest request
                        digest=$(printf "%s" "$invalid" | shasum -a 256)
                        request=$(jq -ce --arg key "sha256:${digest%% *}" '."запись"=$key' <<< "$first")
                        write_sector "$invalid" > "$output/call-changed.raw"
                        dd if="$output/call-changed.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                        number=$((number + 1))
                        verify_state_sector "$request" "{\"номер\":$number,\"ответ\":null,\"отказ\":\"привязка\"}"
                        local large size candidate
                        for size in 504 505 626; do
                            large=$(jq -cn --argjson n "$size" '{"версия":1,"тело":["соединить",["?",0],""],"входы":[("я" * 109) + ("x" * ($n - 504))]}')
                            request=$(save_call "large-$size" "$large")
                            write_sector "$(cat "$stored/large-$size")" > "$output/call-changed.raw"
                            dd if="$output/call-changed.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                            number=$((number + 1))
                            candidate=$(jq -c --argjson n "$number" --argjson a "$request" '{"адрес":$a,"номер":$n,"ответ":[."тело",."входы"],"отказ":null}' <<< "$large")
                            [[ $(printf "%s" "$candidate" | wc -c) -eq $size ]]
                            if (( size == 504 )); then
                                verify_state_sector "$request" "$candidate"
                            else
                                verify_state_sector "$request" "{\"номер\":$number,\"ответ\":null,\"отказ\":\"размер\"}"
                            fi
                        done
                        # Один адрес, три представления запроса с разными байтами.
                        local padding
                        local first_overflow=$next_sector
                        for padding in "" " " "максимум"; do
                            request=$(jq -c '."запись"=("x" * 380)' <<< "$first")
                            if [[ $padding == максимум ]]; then
                                request+=$(printf "%*s" "$((504 - $(printf "%s" "$request" | wc -c)))" "")
                                [[ $(printf "%s" "$request" | wc -c) -eq 504 ]]
                            else
                                request+=$padding
                            fi
                            printf "%s" "$request" > "$output/request-$((next_sector - first_overflow)).raw"
                            digest=$(printf "%s" "$request" | shasum -a 256)
                            number=$((number + 1))
                            verify_state_sector "$request" "{\"номер\":$number,\"адрес\":null,\"ответ\":null,\"отказ\":\"запись\",\"отпечаток\":\"sha256:${digest%% *}\"}"
                        done
                    fi
                    while (( next_sector < sectors )); do
                        number=$((number + 1))
                        verify_state_sector "$second" "{\"номер\":$number,\"ответ\":[[\"вычесть\",[\"?\",0],3],[9]]}"
                    done
                    # Запрос уже в секторе 0. Повтор при заполнении не меняет ни байта.
                    cp "$disk" "$output/vz-state-expected.raw"
                    verify_state_shutdown
                done
                # Сектор 0 уже перезаписан. Читаем ключи из фактического журнала.
                local index key
                for index in 0 1 2; do
                    key=$(dd if="$disk" bs=512 skip="$((first_overflow + index))" count=1 2>/dev/null |
                        perl -0777 -ne 'print substr($_,8,unpack("V",$_))' | jq -er '."отпечаток"')
                    "$probe" прочитать-запрос "$stored" "$key" | cmp - "$output/request-$index.raw"
                done
                printf "Apple VM: %s ответов, полный журнал сохранён, продолжение после расширения\n" "$number"
                exit 0
            fi
            for run in 1 2; do
                next_sector=2
                truncate -s 0 "$disk"
                truncate -s 4096 "$disk"
                write_sector "$initial" > "$output/vz-state-seed.raw"
                dd if="$output/vz-state-seed.raw" of="$disk" bs=512 count=1 seek=1 conv=notrunc 2>/dev/null
                created='{"лист":1,"листы":["Первый лист",""],"текст":true}'
                hidden='{"лист":1,"листы":["Первый лист",""],"текст":false}'
                reopened='{"лист":2,"листы":["Первый лист","",""],"текст":true}'
                apply_event '{"клавиша":40,"фаза":"вниз"}' "$initial" "$created"
                apply_event '{"клавиша":41,"фаза":"вниз"}' "$created" "$hidden"
                apply_event '{"клавиша":41,"фаза":"повтор"}' "$hidden" "$hidden"
                apply_event '{"клавиша":40,"фаза":"вниз"}' "$hidden" "$reopened"
                if [[ $run == 1 ]]; then
                    cp "$disk" "$output/vz-state-first.raw"
                else
                    cmp "$output/vz-state-first.raw" "$disk"
                fi
            done
            reject_event() {
                local event=$1 rc=0
                write_sector "$event" > "$output/vz-state-invalid.raw"
                dd if="$output/vz-state-invalid.raw" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$output/vz-state-expected.raw"
                bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись \
                    > "$output/vz-state-invalid.stdout" 2> "$output/vz-state-invalid.stderr" || rc=$?
                [[ "$rc" == 4 && ! -s "$output/vz-state-invalid.stdout" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-state-invalid.stderr"
                cmp "$output/vz-state-expected.raw" "$disk"
            }
            reject_event '{'
            # Проверка хвоста: частично занятый сектор с нулевым заголовком не считается свободным.
            cp "$disk" "$output/vz-state-before-tail.raw"
            printf X | dd of="$disk" bs=1 seek=$((next_sector * 512 + 8)) conv=notrunc 2>/dev/null
            reject_event '{"клавиша":41,"фаза":"повтор"}'
            cp "$output/vz-state-before-tail.raw" "$disk"
            apply_event '{"клавиша":41,"фаза":"повтор"}' "$reopened" "$reopened"
            apply_event '{"клавиша":41,"фаза":"повтор"}' "$reopened" "$reopened"
            reject_event '{"клавиша":40,"фаза":"вниз"}'
            printf 'Apple VM: версии листов дописаны, повтор совпал, плохое событие, занятый хвост и заполнение отклонены\n'
            exit 0
        fi

        disk=$(mktemp "$output/vz-evaluator.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        verify_guest_request() {
            local request=$1 input=$2 status=$3 expected=$4
            /usr/bin/perl -e '
                my ($graph, $input) = @ARGV;
                my $length = length($graph) + length($input);
                die "Несовместимый размер запроса" unless length($graph) && $length <= 1016;
                print pack("V2", length($graph), length($input)), $graph, $input, "\0" x (4088 - $length);
            ' -- "$request" "$input" > "$disk"
            /usr/bin/perl -e '
                local $/;
                my ($status, $value) = @ARGV;
                my $disk = <STDIN>;
                die "Ответ превышает размер сектора" if length($value) > 504;
                substr($disk, 1024, 512) = pack("V2", length($value), $status) . $value . "\0" x (504 - length($value));
                print $disk;
            ' -- "$status" "$expected" < "$disk" > "$output/vz-evaluator-expected.raw"
            bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$output/vz-evaluator-expected.raw" "$disk"
        }
        verify_text_request() {
            local graph=$1 input=$2 status=$3 expected=$4 request answer result actual=0
            request=$(jq -ce '."шаги"[0]."аргументы"."граф"' "$graph")
            answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1) || actual=$?
            if [[ "$actual" == 0 ]]; then
                result=$(jq -er '."результат"."значение" | strings' <<< "$answer")
            else
                [[ "$actual" == 1 ]]
                result=$(jq -er '."код" | strings' <<< "$answer")
            fi
            if [[ "$status" == 2 ]]; then
                [[ "$actual" == 0 && $(printf '%s' "$result" | wc -c) -gt 504 && -z "$expected" ]]
            else
                [[ "$actual" == "$status" && "$result" == "$expected" ]]
            fi
            verify_guest_request "$request" "$input" "$status" "$expected"
        }

        graph="$shared/ARM64/перестановка.json"
        graph_bytes=$(jq -ce '."шаги"[0]."аргументы"."граф"' "$graph")
        for input in '[2,3,4]' '[5,3,4]' '[1000001,0,0]' 'неверный-граф'; do
            request=$graph_bytes
            status=0
            if [[ "$input" == неверный-граф ]]; then
                request='{'
                input='0'
                status=1
                expected=схема
            else
                if answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1); then
                    expected=$(jq -er '."результат"."значение" | strings' <<< "$answer")
                else
                    [[ $? == 1 ]]
                    status=1
                    expected=$(jq -er '."код" | strings' <<< "$answer")
                fi
            fi
            verify_guest_request "$request" "$input" "$status" "$expected"
        done

        graph="$repo/fuma/packages/замыкание-зависимостей/определение.json"
        verify_text_request "$graph" '{"выбор":["абзац:1"],"связи":{"абзац:1":["правка:2","правка:1"],"правка:1":["начало"],"правка:2":["начало","пропуск"],"начало":[],"независимая":["независимая"]}}' \
            0 '{"достигнуты":["абзац:1","начало","правка:1","правка:2"],"недоступны":["пропуск"]}'
        verify_text_request "$graph" '{"выбор":["е\u0308"],"связи":{"ё":[]}}' \
            0 "$(printf '{"достигнуты":[],"недоступны":["е\314\210"]}')"
        verify_text_request "$graph" '{"выбор":["А"],"связи":{"А":["Б"],"Б":["А"]}}' 1 цикл-зависимостей
        long_input=$(jq -cn '{"выбор":[range(43) | "узел-\(.)"],"связи":{"начало":[]}}')
        verify_text_request "$graph" "$long_input" 2 ""

        graph="$repo/fuma/packages/текстовый-буфер/разложить-строки.json"
        verify_text_request "$graph" '{"ширина":10,"продвижения":[5,5,1,null,null,11,0,1,null]}' \
            0 '[[0,2],[2,3],[4,4],[5,6],[6,8],[9,9]]'

        graph="$source_dir/фрагменты-текста.json"
        verify_text_request "$graph" '{"разделитель":" / ","строки":["ёж","🧩",""]}' 0 '"ёж / 🧩 / "'
        for size in 502 503; do
            payload=$(printf '%0*d' "$size" 0)
            input=$(jq -cn --arg payload "$payload" '{"разделитель":"","строки":[$payload]}')
            if [[ "$size" == 502 ]]; then
                verify_text_request "$graph" "$input" 0 "$(jq -cn --arg payload "$payload" '$payload')"
            else
                verify_text_request "$graph" "$input" 2 ""
            fi
        done

        /usr/bin/perl -e 'print pack("V2", 1017, 0), "\0" x 4088' > "$disk"
        cp "$disk" "$output/vz-evaluator-expected.raw"
        rc=0
        bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись \
            > "$output/vz-evaluator-invalid.stdout" 2> "$output/vz-evaluator-invalid.stderr" || rc=$?
        [[ "$rc" == 4 && ! -s "$output/vz-evaluator-invalid.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-evaluator-invalid.stderr"
        cmp "$output/vz-evaluator-expected.raw" "$disk"
        printf 'Apple VM: числовые и текстовые ответы совпали, проверены отказ и переполнение ответа\n'
        ;;
    --vz-ucd-журнал)
        [[ $# == 1 ]]
        source "$source_dir/проверить-ucd-журнал.sh.inc"
        ;;
    --vz-cldr-журнал|--vz-cldr-графы)
        [[ $# == 1 ]]
        source "$source_dir/проверить-cldr-журнал.sh.inc"
        ;;
    --vz-начальные-данные)
        [[ $# == 1 ]]
        source "$source_dir/проверить-начальный-журнал.sh.inc"
        ;;
    --vz-форма-из-семантики)
        [[ ( $# == 1 || ( $# == 2 && ( $2 == --два-перехода || $2 == --три-перехода ) ) ||
              ( $# == 3 && ( $2 == --два-перехода || $2 == --три-перехода ) && $3 == --квитанция ) ) &&
            -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        build_probe
        graph="$output/семантический-граф.json"
        definition="$output/семантическое-определение.json"
        semantics="$source_dir/семантика-логики-a64.json"
        jq -n --arg variant "${2:-}" '
            def value($index): ["путь",["переменная","вход"],$index];
            {"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],
                          "результат": (["побитовое-и",value(0),["побитовое-исключающее-или",value(1),-1]] |
                 if $variant == "--два-перехода" or $variant == "--три-перехода"
                 then ["побитовое-исключающее-или",.,value(2)] else . end |
                 if $variant == "--три-перехода"
                 then ["побитовое-и",.,["побитовое-исключающее-или",value(1),-1]] else . end)}
        ' > "$graph"
        jq -n --slurpfile graph "$graph" '
            {"схема":"fum.определение-оператора.2","идентификатор":"сверить-переход","версия":1,
             "правила":[],"определения":[],
             "шаги":[{"идентификатор":"результат","оператор":"вычислить-JSON","аргументы":{"граф":$graph[0]}}]}
        ' > "$definition"
        choose_form() {
            jq -ce -L "$source_dir" --slurpfile graph "$graph" --slurpfile semantics "$1" \
                -f "$source_dir/выбрать-форму-графа-a64.jq" "$FUMA_A64_GRAPH_FORMS"
        }
        printf '[]\n' > "$output/семантика-без-формы.json"
        jq '. + .' "$semantics" > "$output/семантика-неоднозначная.json"
        for control in семантика-без-формы семантика-неоднозначная; do
            if choose_form "$output/$control.json" > "$output/$control.stdout" 2> "$output/$control.stderr"; then
                exit 1
            fi
            grep -q 'Нет единственной семантической формы ARM64' "$output/$control.stderr"
        done
        selection=$(choose_form "$semantics")
        words=$(jq -er '."слова"|join(" ")' <<< "$selection")
        if [[ $# -ge 2 ]]; then
            if [[ $2 == --три-перехода ]]; then
                [[ $words == "8a210000 ca020000 8a210000" ]]
            else
                [[ $words == "8a210000 ca020000" ]]
            fi
            jq 'reverse' "$semantics" > "$output/семантика-обратный-порядок.json"
            [[ $(choose_form "$output/семантика-обратный-порядок.json" | jq -er '."слова"|join(" ")') == "$words" ]]
        else
            [[ $words == "8a210000" ]]
        fi
        machine="$output/семантический-граф.bin"
        jq -n --arg variant "${2:-}" '[
            {"операция":"mov","операнды":["x3","x0"]},
            {"операция":"mov","операнды":["x1","#1"]},
            {"операция":"ret","операнды":[]}
        ] + (if $variant == "--три-перехода"
             then [{"операция":"mov","операнды":["x4","x0"]}] else [] end)' > "$output/семантическая-оболочка.json"
        jq -er -L "$source_dir" --slurpfile program "$output/семантическая-оболочка.json" \
            -f "$source_dir/собрать-граф-a64.jq" "$FUMA_A64_GRAPH_FORMS" > "$output/семантическая-оболочка.words"
        shell_words=()
        while IFS= read -r word; do shell_words+=("$word"); done < "$output/семантическая-оболочка.words"
        read -r -a transitions <<< "$words"
        if [[ ${2:-} == --три-перехода ]]; then
            [[ ${#shell_words[@]} == 4 ]]
        else
            [[ ${#shell_words[@]} == 3 ]]
        fi
        emit_semantic_machine() {
            /usr/bin/perl -e 'print pack("V*", map {hex($_)} @ARGV)' -- "$@"
        }
        trace_flags=(-DFUMA_VZ -DFUMA_EXPECTED=0)
        if [[ $# -ge 2 ]]; then
            trace_flags+=(-DFUMA_CASES_TRACE)
            intermediate="$output/семантическое-промежуточное.json"
            jq --arg variant "$2" '.["шаги"][0]["аргументы"]["граф"]["результат"] |=
                (if $variant == "--три-перехода" then .[1][1] else .[1] end)' "$definition" > "$intermediate"
            if [[ $2 == --три-перехода ]]; then
                trace_flags+=(-DFUMA_CASES_TRACE_SECOND)
                second_intermediate="$output/семантическое-второе-промежуточное.json"
                jq '.["шаги"][0]["аргументы"]["граф"]["результат"] |= .[1]' "$definition" > "$second_intermediate"
                prefix=("${transitions[0]}" "${shell_words[0]}" "${transitions[1]}")
                emit_semantic_machine "${prefix[@]}" "${shell_words[3]}" "${transitions[2]}" "${shell_words[@]:1:2}" > "$machine"
                # Сдвигаем только второй снимок. Первый снимок и итог прежние.
                emit_semantic_machine "${prefix[@]}" "${transitions[2]}" "${shell_words[3]}" "${shell_words[@]:1:2}" \
                    > "$output/семантический-граф-контроль.bin"
            else
                emit_semantic_machine "${transitions[0]}" "${shell_words[0]}" "${transitions[1]}" "${shell_words[@]:1}" > "$machine"
                emit_semantic_machine "${transitions[@]}" "${shell_words[@]}" > "$output/семантический-граф-контроль.bin"
            fi
        else
            emit_semantic_machine "${transitions[@]}" "${shell_words[@]:1}" > "$machine"
        fi
        cases="$output/семантические-входы.s"
        : > "$cases"
        for input in '[0,0,0]' '[6,10,9]' '[-1,6,0]' '[-7,-1,0]' '[-1,0,0]' '[65535,255,85]'; do
            expected=$(printf '%s' "$input" | "$probe" исполнить --определение "$definition" --вход текст |
                jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))')
            row=$(jq -nr --argjson input "$input" --arg result "$expected" '
                ".quad " + (($input | map(tostring)) + [$result,"1"] | join(", "))')
            if [[ $# -ge 2 ]]; then
                first=$(printf '%s' "$input" | "$probe" исполнить --определение "$intermediate" --вход текст |
                    jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))')
                row="$row, $first"
            fi
            if [[ ${2:-} == --три-перехода ]]; then
                second=$(printf '%s' "$input" | "$probe" исполнить --определение "$second_intermediate" --вход текст |
                    jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))')
                row="$row, $second"
            fi
            printf '%s\n' "$row" >> "$cases"
        done
        assemble vz-semantic "${trace_flags[@]}" \
            "-DFUMA_GRAPH_MACHINE=\"$machine\"" "-DFUMA_CASES=\"$cases\""
        bounded "$output/vz" --проверить-arm64 "$output/vz-semantic.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        if [[ $# -ge 2 ]]; then
            assemble vz-semantic-trace-control "${trace_flags[@]}" -DFUMA_CASES_TRACE_CONTROL \
                "-DFUMA_GRAPH_MACHINE=\"$output/семантический-граф-контроль.bin\"" "-DFUMA_CASES=\"$cases\""
            bounded "$output/vz" --проверить-arm64 "$output/vz-semantic-trace-control.Image" \
                > "$output/семантика-контроль.stdout"
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$output/семантика-контроль.stdout"
            if [[ ${3:-} == --квитанция ]]; then
                jq -eRs --argjson selection "$selection" --arg variant "$2" \
                    --arg graph "$(shasum -a 256 < "$graph" | cut -d' ' -f1)" \
                    --arg image "$(shasum -a 256 < "$output/vz-semantic.Image" | cut -d' ' -f1)" \
                    --arg control "$(shasum -a 256 < "$output/vz-semantic-trace-control.Image" | cut -d' ' -f1)" \
                    '{
                        "схема":"fum.a64-vz-semantic-trace.1",
                        "сценарий":("--vz-форма-из-семантики " + $variant),
                        "слова":$selection."слова", "кодировки":$selection."кодировки",
                        "графSHA256":$graph, "образSHA256":$image, "контрольSHA256":$control,
                        "запоздалыйСнимокОтклонён":true,
                        "сверенныеСлучаи": (split("\n") | map(select(length > 0) |
                            [scan("-?[0-9]+") | tonumber] |
                            {"вход":.[0:3],"итог":.[3],"промежуточный":.[5]} +
                            (if $variant == "--три-перехода" then {"второйПромежуточный":.[6]} else {} end)))
                    }' "$cases"
                exit
            fi
            printf 'Apple VM: промежуточный переход сверён на шести входах, запоздалый снимок отклонён\n'
        fi
        printf 'Apple VM: форма из семантики %s, шесть ответов совпали с FUMA\n' "$words"
        ;;
    --vz-снимок-ввода|--vz-восстановить-ввод)
        [[ -n ${FUMA_A64_OUTPUT:-} && $# == 2 && $2 == /* && -f $2 ]] || exit 2
        umask 077
        bytes=$(stat -f %z "$2")
        (( bytes >= 512 )) || exit 65
        restore_flags=()
        if [[ $1 == --vz-восстановить-ввод ]]; then restore_flags=(-DFUMA_VZ_RESTORE_INPUT); fi
        build_vz
        assemble vz-input-snapshot -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_EXPECTED=0 -DFUMA_VZ_INPUT_SNAPSHOT ${restore_flags[@]+"${restore_flags[@]}"}
        scratch=$(mktemp -d "$output/input.XXXXXXXX")
        disk="$scratch/disk.raw"
        sectors=$(( (bytes + 511) / 512 ))
        dd if="$2" of="$scratch/input" bs=512 conv=sync 2>/dev/null
        for ((shiftBits = 0; shiftBits < 64; shiftBits += 8)); do
            printf "%b" "$(printf '\\%03o' "$(( (bytes >> shiftBits) & 255 ))")"
        done > "$scratch/length"
        dd if="$scratch/length" of="$scratch/header" bs=512 conv=sync 2>/dev/null
        head -c "$bytes" "$scratch/input" | cmp "$2" -
        cat "$scratch/header" "$scratch/input" > "$scratch/expected"
        if [[ $1 == --vz-восстановить-ввод ]]; then
            # Независимый эталон заголовка LEAP. Тело остаётся побайтно тем же.
            /usr/bin/perl -e '
                my $n = shift;
                read(STDIN, my $frame, 512) == 512 or die;
                if (ord(substr($frame, 470, 1)) == 2) {
                    $frame = substr($frame, 0, 24) . pack("Q<", $n - 512)
                        . substr($frame, 24, 8) . ("\0" x 430) . "\x03" . ("\0" x 41);
                }
                print $frame;
                while (read(STDIN, my $part, 65536)) { print $part }
            ' "$bytes" < "$scratch/input" >> "$scratch/expected"
        else
            cat "$scratch/input" >> "$scratch/expected"
        fi
        cat "$scratch/header" "$scratch/input" > "$disk"
        LC_ALL=C tr '\000-\377' '\200-\377\000-\177' < "$scratch/input" >> "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-input-snapshot.Image" "$disk" --запись
        if ! cmp "$disk" "$scratch/expected"; then
            reason=$(od -An -tu1 -j8 -N1 "$disk" | tr -d " ")
            case "$reason" in
                1|2) echo "FUMA:VZ:INPUT:REJECTED $reason" >&2 ;;
                *) exit 66 ;;
            esac
            exit 1
        fi
        printf 'FUMA:VZ:INPUT:SNAPSHOT:OK %s %s\n' "$bytes" "$sectors"
        ;;
    --vz-перенос-страниц|--vz-история-страницы|--vz-история-страницы-на-диске|--vz-учёт-кадров|--vz-подкачка-или-пересчёт|--vz-архив-истории|--vz-возврат-к-адресу|--vz-расход-адресов)
        page_timing_receipt=false
        if [[ $1 == --vz-учёт-кадров && $# == 4 && $4 == --квитанция ]]; then
            page_timing_receipt=true
            set -- "$1" "$2" "$3"
        fi
        page_cache_receipt=false
        page_cache_timing=false
        page_cache_three=false
        page_cache_adaptive=false
        page_cache_immutable_test=false
        page_cache_extend=false
        page_chain_length=1
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 5 && $4 == --цепочка-страниц ]]; then
            [[ $5 =~ ^([1-9]|1[0-6])$ ]] || exit 2
            page_chain_length=$5
            set -- "$1" "$2" "$3" --продолжить-страницу
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --продолжить-страницу ]]; then
            page_cache_extend=true
            set -- "$1" "$2" "$3" --проверить-неизменность
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --проверить-неизменность ]]; then
            page_cache_immutable_test=true
            set -- "$1" "$2" "$3" --квитанция
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --выбор-по-истории ]]; then
            page_cache_adaptive=true
            set -- "$1" "$2" "$3" --три-стратегии
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --три-стратегии ]]; then
            page_cache_three=true
            set -- "$1" "$2" "$3" --время-путей
        fi
        page_cache_format=FUMPGC02
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 6 && $4 == --время-путей && $5 == --формат ]]; then
            [[ $6 == FUMPGC01 || $6 == FUMPGC02 ]] || exit 2
            page_cache_format=$6
            set -- "$1" "$2" "$3" "$4"
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --время-путей ]]; then
            page_cache_timing=true
            page_cache_receipt=true
            set -- "$1" "$2" "$3"
        fi
        page_cache_provenance=false
        page_cache_address=4120
        if "$page_cache_adaptive"; then page_cache_address=8280; fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 6 && $4 == --сверить-происхождение ]]; then
            [[ $5 == --адрес-результата && ( $6 == 4120 || $6 == 8280 ) ]] || exit 2
            page_cache_provenance=true
            page_cache_address=$6
            set -- "$1" "$2" "$3"
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 6 ]]; then
            [[ $4 == --квитанция && $5 == --адрес-результата && ( $6 == 4120 || $6 == 8280 ) ]] || exit 2
            page_cache_address=$6
            set -- "$1" "$2" "$3" "$4"
        fi
        if [[ $1 == --vz-подкачка-или-пересчёт && $# == 4 && $4 == --квитанция ]]; then
            page_cache_receipt=true
            set -- "$1" "$2" "$3"
        fi
        [[ $# == 1 || ( $# == 3 && $2 == --окно-fumos && -f $3 ) ]] || exit 2
        [[ $1 == --vz-перенос-страниц || $# == 3 ]] || exit 2
        build_vz
        build_probe
        graph="$repo/fuma/packages/три-исполнителя/ARM64/перестановка.json"
        assembly="$output/vz-page-graph.s"
        translate_arithmetic "$graph" |
            jq -ej '."результат"."значение" | fromjson | .arm64 | strings' > "$assembly"
        page_args=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=0 -DFUMA_VZ_PAGE_PROBE "-DFUMA_GRAPH=\"$assembly\"")
        assemble vz-pages "${page_args[@]}"
        assemble vz-paging "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING
        assemble vz-paging-skip "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_PAGE_SKIP_READ
        if [[ $# == 3 ]]; then
            # Резерв охватывает как измерительный, так и исполняемый образ.
            # Гость независимо проверяет фактические границы своего образа и FDT.
            map_input=$(jq -ce '
                def pair: type=="array" and length==2 and all(.[]; type=="number" and .==floor and .>=0 and .<=4294967295);
                def region:
                    ."начало" as $a | ."длина" as $n |
                    if ($a|pair) and ($n|pair) and $n!=[0,0] then
                        ($a[1]+$n[1]) as $low |
                        ($a[0]+$n[0]+($low/4294967296|floor)) as $high |
                        if $high>4294967295 then error("Переполнение адреса") else
                            {"начало":$a,"конец":[$high,$low%4294967296]} end
                    else error("Неверная область RAM") end;
                if .["образ"]["длина"][0]!=0 or .["образ"]["длина"][1]>65536
                then error("Образ больше резерва") else
                    {"банк":(.RAM|region),
                     "занятые":[(.["образ"]|.["длина"]=[0,65536]|region),(.["дерево"]|region)],
                     "aarch64":[0,4096],"rv64":[0,4096],"данные":[0,139264]} end
            ' "$3")
            placement=$(printf '%s' "$map_input" |
                "$probe" исполнить --определение "$repo/fuma/packages/диапазоны-fumos/определение.json" --вход текст |
                jq -ce '."результат"."значение"|fromjson|select(.["статус"]=="принят")')
            # Этот стенд VZ принимает только наблюдаемый банк ниже 4 ГиБ.
            frames=$(jq -er '.["диапазоны"]["данные"]["начало"]|select(.[0]==0)|.[1]' <<< "$placement")
            image_base=$(jq -er '.["занятые"][0]["начало"]|select(.[0]==0)|.[1]' <<< "$map_input")
            "$llvm_bin/clang" --target=aarch64-none-elf -ffreestanding -fno-stack-protector \
                -fno-jump-tables -ffixed-x18 -mstrict-align -O2 -Wall -Wextra -Werror -Wframe-larger-than=256 \
                -c "$source_dir/банк-ram-fdt.c" -o "$output/vz-page-bank.o"
            [[ $("$llvm_bin/llvm-objdump" --reloc "$output/vz-page-bank.o") != *"RELOCATION RECORDS FOR"* ]]
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/vz-page-bank.o") ]]
            [[ $("$llvm_bin/llvm-nm" --defined-only "$output/vz-page-bank.o") == "0000000000000000 T покрывает_банк_ram" ]]
            "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$output/vz-page-bank.o" "$output/vz-page-bank.bin"
            bank_code="-DFUMA_PAGE_BANK_CODE=\"$output/vz-page-bank.bin\""
            assemble vz-paging-fumos "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING \
                "-DFUMA_PAGE_FRAMES=$frames" "$bank_code"
            assemble vz-paging-fumos-overlap "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING \
                "-DFUMA_PAGE_FRAMES=$image_base" "$bank_code"
            assemble vz-paging-fumos-bank-control "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING \
                "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_TEST_PAGE_BANK
            assemble vz-paging-fumos-lazy "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING \
                "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_TEST_LAZY_PAGE
            for variant in publish interrupt cached session; do
                case "$variant" in
                    publish) cache_args=(-DFUMA_TEST_PAGE_PUBLISH) ;;
                    interrupt) cache_args=(-DFUMA_TEST_PAGE_PUBLISH -DFUMA_TEST_PAGE_INTERRUPT) ;;
                    cached) cache_args=(-DFUMA_TEST_PAGE_CACHED) ;;
                    session) cache_args=(-DFUMA_TEST_PAGE_CACHED -DFUMA_SESSION_PAGE) ;;
                esac
                assemble "vz-paging-fumos-$variant" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
                    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" "${cache_args[@]}"
                [[ $(wc -c < "$output/vz-paging-fumos-$variant.Image") -le 65536 ]]
            done
            [[ $(wc -c < "$output/vz-paging-fumos.Image") -le 65536 ]]
            [[ $(wc -c < "$output/vz-paging-fumos-lazy.Image") -le 65536 ]]
        fi
        page_image=vz-pages
        temp=$(mktemp -d "$output/vz-pages.XXXXXXXX")
        trap 'rm -rf -- "$temp"' EXIT
        disk="$temp/disk.raw"
        expected="$temp/expected.raw"
        values=()
        for input in 2 3 4; do
            for factor in 4 5 6 7 8 9 10 11; do
                value=$(printf '[%s,3,%s]' "$input" "$factor" |
                    "$probe" исполнить --определение "$graph" --вход текст |
                    jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))')
                values+=("$value")
            done
        done
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            my ($dir, @values) = @ARGV;
            sub save {
                my ($name, $bytes) = @_;
                open(my $file, ">:raw", "$dir/$name") or die $!;
                print {$file} $bytes or die $!;
                close($file) or die $!;
            }
            my @pages = map {
                my $page = $_;
                join("", map {
                    pack("q<", $values[$page * 8 + $_]) . (chr(0x20 + $page * 8 + $_) x 504)
                } (0..7))
            } (0..2);
            my @hashes = map { crc32($_) } @pages;
            sub catalog {
                my ($generation, @hashes) = @_;
                my $body = pack("V5", $generation, ($generation + 2) * 8, @hashes) . ("\0" x 488);
                return $body . pack("V", crc32($body));
            }
            my @catalogs = map { catalog($_, @hashes) } (1, 2);
            sub seed {
                my ($old, @data) = @_;
                return ("\0" x 512) . $old . ("\0" x 512) . $catalogs[1] .
                    ("\0" x (4 * 512)) . join("", @data) . ("\0" x 4096);
            }
            save("seed", seed($catalogs[0], @pages));
            my @wrong = @pages;
            substr($wrong[0], 7 * 512, 8) = pack("q<", $values[7] + 1);
            save("wrong-value", seed(catalog(1, map { crc32($_) } @wrong), @wrong));
            my @corrupt = @pages;
            substr($corrupt[2], 4095, 1) = "\x01";
            save("wrong-crc", seed($catalogs[0], @corrupt));
            save("catalog", $catalogs[1]);
            save("torn", substr($catalogs[1], 0, 16) . ("\0" x 496));
            save("lazy-page", $pages[0]);
            save("lazy-record", "FUMPGC01" . pack("Q< V2", 0x123456789000, 2, $hashes[0]) . "\0" x 488);
            save("shared", $pages[2]);
            save("reused", "\x44" x 4096);
        ' -- "$temp" "${values[@]}"
        command_sector() {
            /usr/bin/perl -e 'print pack("V3", @ARGV), "\0" x 500' -- "$1" "$2" "$3" > "$temp/command"
            dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
        }
        put_sectors() {
            dd if="$temp/$1" of="$expected" bs=512 count="${3:-1}" seek="$2" conv=notrunc 2>/dev/null
        }
        guest_pages() {
            bounded "$output/vz" --проверить-arm64 "$output/$page_image.Image" "$disk" --запись
        }
        recover_pages() {
            local rc=0
            command_sector 0 "$1" "$2"
            cp "$disk" "$expected"
            guest_pages > "$output/$page_image.stdout" 2> "$output/$page_image.stderr" || rc=$?
            cp "$output/$page_image.stdout" "$temp/stdout"
            cp "$output/$page_image.stderr" "$temp/stderr"
            if [[ "${3:-успех}" == отказ ]]; then
                [[ "$rc" == 4 && ! -s "$temp/stdout" ]]
                cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/stderr"
            else
                [[ "$rc" == 0 && ! -s "$temp/stderr" ]]
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/stdout"
            fi
            cmp "$expected" "$disk"
        }
        if [[ $1 != --vz-перенос-страниц ]]; then
            source "$source_dir/проверить-историю-страницы.sh.inc"
            exit 0
        fi
        for stage in 1 2 3 4 5 6 7; do
            cp "$temp/seed" "$disk"
            command_sector "$stage" 0 0
            cp "$disk" "$expected"
            case "$stage" in
                7) put_sectors shared 32 3 ;;
                6) ;;
                *) put_sectors shared 32 8 ;;
            esac
            case "$stage" in
                2) put_sectors torn 2 ;;
                3|4|5) put_sectors catalog 2 ;;
            esac
            case "$stage" in
                4) put_sectors torn 1 ;;
                5) put_sectors catalog 1; put_sectors reused 24 8 ;;
                6) put_sectors reused 24 8 ;;
            esac
            guest_pages | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$expected" "$disk"
            case "$stage" in
                1|2) recover_pages 3 1 ;;
                3) recover_pages 3 2; recover_pages 1 1; recover_pages 2 2 ;;
                4) recover_pages 3 2; recover_pages 1 2 отказ ;;
                5) recover_pages 3 2; recover_pages 1 2; recover_pages 2 2
                   page_image=vz-paging
                   recover_pages 3 2
                   page_image=vz-paging-skip
                   recover_pages 3 2 отказ
                   if [[ $# == 3 ]]; then
                       page_image=vz-paging-fumos
                       recover_pages 3 2
                       page_image=vz-paging-fumos-overlap
                       recover_pages 3 2 отказ
                       page_image=vz-paging-fumos-bank-control
                       recover_pages 3 2 отказ
                       printf 'Apple VM: два физических кадра FUMOS с адреса %s, пересечение отклонено\n' "$frames"
                   fi
                   page_image=vz-pages ;;
                6) recover_pages 3 1 отказ ;;
                7) recover_pages 3 1
                   page_image=vz-paging
                   recover_pages 3 1
                   page_image=vz-pages ;;
            esac
            printf 'Apple VM: точка переноса %s проверена\n' "$stage"
        done
        for control in wrong-value wrong-crc; do
            cp "$temp/$control" "$disk"
            recover_pages 1 1 отказ
            page_image=vz-paging
            recover_pages 1 1 отказ
            page_image=vz-pages
        done
        if [[ $# == 3 ]]; then
            cp "$temp/seed" "$disk"
            # Источник графа сохранён в команде. Секторный диапазон кэша
            # нулевой, CRC каталога остаётся от независимого эталона.
            dd if=/dev/zero of="$disk" bs=512 count=8 seek=8 conv=notrunc 2>/dev/null
            page_image=vz-paging-fumos-lazy
            for recipe in 2 2 3 0; do
                /usr/bin/perl -e '
                    print pack("V4 Q< V2", 0, 1, 1, 0, 0x123456789000, 2, $ARGV[0]), "\0" x 480
                ' -- "$recipe" > "$temp/command"
                dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$expected"
                status=0
                guest_pages > "$temp/lazy.stdout" 2> "$temp/lazy.stderr" || status=$?
                if [[ $recipe == 2 ]]; then
                    [[ $status == 0 && ! -s "$temp/lazy.stderr" ]]
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/lazy.stdout"
                else
                    [[ $status == 4 && ! -s "$temp/lazy.stdout" ]]
                    cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/lazy.stderr"
                fi
                cmp "$disk" "$expected"
            done
            /usr/bin/perl -e 'print pack("V4 Q< V2", 0, 1, 1, 0, 0x123456789000, 2, 2), "\0" x 480' > "$temp/command"
            dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            truncate -s $((49 * 512)) "$disk"
            cp "$disk" "$temp/empty-cache"
            for variant in interrupt publish; do
                cp "$temp/empty-cache" "$disk"
                cp "$disk" "$expected"
                put_sectors lazy-page 40 8
                if [[ $variant == publish ]]; then put_sectors lazy-record 48; fi
                page_image="vz-paging-fumos-$variant"
                guest_pages | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$disk" "$expected"
                page_image=vz-paging-fumos-cached
                status=0
                guest_pages > "$temp/lazy.stdout" 2> "$temp/lazy.stderr" || status=$?
                if [[ $variant == publish ]]; then
                    [[ $status == 0 && ! -s "$temp/lazy.stderr" ]]
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/lazy.stdout"
                else
                    [[ $status == 4 && ! -s "$temp/lazy.stdout" ]]
                    cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/lazy.stderr"
                fi
                cmp "$disk" "$expected"
            done
            printf "Apple VM: в том же госте после очистки кадра второй промах прочитал подтверждение и 8 секторов без пересчёта.\n"
            printf 'Apple VM: публикация страницы подтверждена, новый гость прочитал её без вычисления\n'
            printf 'Apple VM: два холодных восстановления с промахом и попаданием, неверный и отсутствующий вход отклонены\n'
        fi
        printf 'Apple VM: два кадра RAM, версии 1 → 2 → 1, по 4096 байт через VirtIO\n'
        printf 'Apple VM: обе версии по 0x0000123456789000, первые результаты FUMA %s, %s, общая страница %s\n' "${values[0]}" "${values[8]}" "${values[16]}"
        ;;
    --vz-отказы-actlr-nmi-el1|--vz-отказы-регистров-el2-на-el1|--vz-отказы-трансляции-el1|--vz-отказы-tlbi-el1|--vz-отказы-банков-el1|--vz-расхождение-rvbar-el1|--vz-расхождения-ras-el1|--vz-расхождение-rmr-el1|--vz-чтение-actlr-el1-el0|--vz-запись-actlr-el1-el0|--vz-отказы-команд-отладки-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-actlr-nmi-el1
        source="$source_dir/проба-отказов-ctlr-nmi-el1.S"
        control=FUMA_BAD_SYS_AVAILABILITY
        words_pattern='^(d53c1023|d538c9a3)$'
        names='["MRS_RS_systemmove","MRS_RS_systemmove"]'
        rejection_level=1
        instruction_pattern='^mrs$'
        probe_flags=()
        control_flags=()
        if [[ $1 == --vz-отказы-команд-отладки-el1 ]]; then
            stem=vz-debug-instructions-el1
            words_pattern='^(d4a00a21|d4a00a22|d4a00a23|d6bf03e0|d4400a20|d5280009)$'
            names='["DCPS1_DC_exception","DCPS2_DC_exception","DCPS3_DC_exception","DRPS_64E_branch_reg","HLT_EX_exception","SYSL_RC_systeminstrs"]'
            instruction_pattern='^(dcps[123]|drps|hlt|sysl)$'
            probe_flags=(-DFUMA_DEBUG_INSTRUCTIONS)
        elif [[ $1 == --vz-отказы-регистров-el2-на-el1 || $1 == --vz-отказы-трансляции-el1 || $1 == --vz-отказы-tlbi-el1 || $1 == --vz-отказы-банков-el1 || $1 == --vz-расхождение-rvbar-el1 || $1 == --vz-расхождения-ras-el1 || $1 == --vz-расхождение-rmr-el1 ]]; then
            stem=vz-el2-register-rejections
            cases="$source_dir/прямые-отказы-el2.json"
            instruction_pattern='^(mrs|msr)$'
            if [[ $1 == --vz-отказы-трансляции-el1 ]]; then
                stem=vz-address-translation-rejections
                cases="$source_dir/отказы-трансляции-alt-el.json"
                instruction_pattern='^at$'
            elif [[ $1 == --vz-отказы-tlbi-el1 ]]; then
                stem=vz-tlbi-rejections
                cases="$source_dir/отказы-tlbi-alt-el.json"
                instruction_pattern='^(tlbi|sys)$'
            elif [[ $1 == --vz-отказы-банков-el1 ]]; then
                stem=vz-banked-register-rejections
                cases="$source_dir/отказы-банков-el1.json"
            elif [[ $1 == --vz-расхождение-rmr-el1 ]]; then
                stem=vz-rmr-el1
                cases="$source_dir/расхождение-rmr-el1.json"
            elif [[ $1 == --vz-расхождения-ras-el1 || $1 == --vz-расхождение-rmr-el1 ]]; then
                stem=vz-ras-el1
                cases="$source_dir/расхождения-ras-el1.json"
            elif [[ $1 == --vz-расхождение-rvbar-el1 ]]; then
                stem=vz-rvbar-el1
                cases="$source_dir/расхождение-rvbar-el1.json"
            fi
            jq -er '.[] | "    .inst 0x" + ."слово"' "$cases" > "$output/$stem.inc"
            words_pattern=$(jq -er '"^(" + (map(."слово") | join("|")) + ")$"' "$cases")
            names=$(jq -ce 'map(."операция" |
                if . == "A64.MRS" then "MRS_RS_systemmove"
                elif . == "A64.MSRregister" then "MSR_SR_systemmove"
                elif IN("A64.AT","A64.TLBI") then "SYS_CR_systeminstrs"
                else error("Неизвестная системная инструкция") end)' "$cases")
            probe_flags=("-DFUMA_EL2_REGISTER_REJECTIONS=\"$output/$stem.inc\"")
        elif [[ $1 == --vz-чтение-actlr-el1-el0 || $1 == --vz-запись-actlr-el1-el0 ]]; then
            stem=vz-actlr-el1-el0
            source="$source_dir/проба-чтения-actlr-el1-el0.S"
            control=FUMA_BAD_ACTLR
            words_pattern='^d5381023$'
            names='["MRS_RS_systemmove"]'
            rejection_level=0
            if [[ $1 == --vz-запись-actlr-el1-el0 ]]; then
                stem=vz-actlr-write-el1-el0
                words_pattern='^d5181023$'
                names='["MSR_SR_systemmove"]'
                instruction_pattern='^msr$'
                probe_flags=(-DFUMA_WRITE_ACTLR)
            fi
        fi
        assemble_source "$stem" "$source" ${probe_flags[@]+"${probe_flags[@]}"}
        if [[ $1 == --vz-расхождения-ras-el1 || $1 == --vz-расхождение-rmr-el1 ]]; then
            control_flags=(-DFUMA_CONTROL_EXCEPTION_CLASS=0)
        fi
        assemble_source "$stem-control" "$source" "-D$control" ${control_flags[@]+"${control_flags[@]}"} ${probe_flags[@]+"${probe_flags[@]}"}
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v pattern="$words_pattern" -v mnemonic="$instruction_pattern" \
                '$3 ~ mnemonic && $2 ~ pattern && !seen[$2]++ {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.words.json"
        profile=$(jq -ce --argjson names "$names" \
            --slurpfile words "$output/$stem.words.json" -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        if [[ $1 == --vz-расхождения-ras-el1 || $1 == --vz-расхождение-rmr-el1 ]]; then
            expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        else
            expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        fi
        jq -cn --arg scenario "$1" --argjson rejectionLevel "$rejection_level" --slurpfile words "$output/$stem.words.json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровеньОтказа":$rejectionLevel,"уровеньОбработчика":1,
              "классИсключения":0,"слова":$words[0],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-все-слоты-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-all-slots-el1
        source="$source_dir/проба-отказов-ctlr-nmi-el1.S"
        assemble_source "$stem" "$source" -DFUMA_DEBUG_SLOTS -DFUMA_DEBUG_ALL_SLOTS
        assemble_source "$stem-control" "$source" -DFUMA_DEBUG_SLOTS -DFUMA_DEBUG_ALL_SLOTS -DFUMA_BAD_DEBUG_ALL_SLOTS
        jq -nr -L "$source_dir" 'include "слоты-отладки-a64";
          debugSlotWords(true).word,debugSlotWords(false).word' > "$output/$stem.expected"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^d5[13]00[0-9a-f]([8ace][34]|[9bdf]f)$/ && $2 !~ /^d5300[0-5][8a]3$/ &&
                 $2 !~ /^d5300[0-3][ce]3$/ {print $2}' > "$output/$stem.words"
        cmp "$output/$stem.expected" "$output/$stem.words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --slurpfile words <(jq -Rn '[inputs]' < "$output/$stem.words") \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"уровеньОбработчика":1,"классИсключения":0,
              "BRPs":5,"WRPs":3,"словаИсполнения":$words[0][:40],"словаОтказа":$words[0][40:],
              "значенияСохранены":true,"подменаОтклонена":true,"образSHA256":$image,"контрольSHA256":$control}'
        ;;
    --vz-граница-слотов-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-slots-el1
        source="$source_dir/проба-отказов-ctlr-nmi-el1.S"
        assemble_source "$stem" "$source" -DFUMA_DEBUG_SLOTS
        assemble_source "$stem-control" "$source" -DFUMA_DEBUG_SLOTS -DFUMA_BAD_SYS_AVAILABILITY
        words=$("$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'tolower($0) ~ /dbg[bw][vc]r/ && $2 !~ /^(d5300583|d53005a3|d53003c3|d53003e3)$/ {print $2}' |
            jq -Rn '[inputs]')
        expected='["d5300584","d5100584","d53005a4","d51005a4","d53003c4","d51003c4","d53003e4","d51003e4","d5300683","d510069f","d53006a3","d51006bf","d53004c3","d51004df","d53004e3","d51004ff"]'
        jq -en --argjson actual "$words" --argjson expected "$expected" '$actual == $expected' >/dev/null
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --argjson words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"уровеньОбработчика":1,"классИсключения":0,
              "BRPs":5,"WRPs":3,"словаИсполнения":$words[:8],"словаОтказа":$words[8:],
              "значенияСохранены":true,"образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-smc-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-smc-el1
        source="$source_dir/проба-smc-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_SMC_RESULT
        word=$("$llvm_bin/llvm-objdump" -d "$output/$stem.o" | awk '$3=="smc" {print $2}')
        [[ "$word" == d4000a23 ]]
        printf '%s\n' "$word" | jq -Rn '[inputs]' > "$output/$stem.words.json"
        profile=$(jq -ce --argjson names '["SMC_EX_exception"]' \
            --slurpfile words "$output/$stem.words.json" -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --arg word "$word" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слово":$word,
              "доX0":"00000000ffffffff","послеX0":"00000000ffffffff",
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-переназначение-страницы-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-page-remap-el1
        source="$source_dir/проба-переназначения-страницы-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_TLBI_REMAP
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d5087815|d508831f|d508871f)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd5087815\nd508831f\nd508871f\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"значения":[7,11,7],"PARСверён":true,
              "слова":["d508871f","d508831f","d5087815"],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-адресные-tlbi-el1|--vz-tlbi-asid-el1|--vz-диапазонные-tlbi-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=${1#--}
        count=12
        geometry='{}'
        case "$1" in
            --vz-адресные-tlbi-el1) source="$source_dir/проба-адресных-tlbi-el1.S" ;;
            --vz-tlbi-asid-el1)
                source="$source_dir/проба-tlbi-asid-el1.S"
                count=4
                ;;
            --vz-диапазонные-tlbi-el1)
                source="$source_dir/проба-диапазонных-tlbi-el1.S"
                geometry='{"страниц":2}'
                ;;
        esac
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_TLBI_REMAP
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "tlbi" && ($5 == "x24" || $4 == "vmalle1os") {print $2}' |
            jq -eRn --argjson count "$count" '[inputs] | select(length == $count)' > "$output/$stem.words.json"
        names=$(jq -cn --argjson count "$count" '[range($count) | "SYS_CR_systeminstrs"]')
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$output/$stem.words.json" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --argjson profile "$profile" --argjson geometry "$geometry" --slurpfile words "$output/$stem.words.json" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"значения":([7]+[range($words[0]|length) | if .%2==0 then 11 else 7 end]),"PARСверён":true,
              "слова":$words[0],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile + $geometry'
        ;;
    --vz-начальный-sre-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-initial-sre-el1
        source="$source_dir/проба-начального-sre-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_EXPECT_ZERO
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"начальноеSRE":1,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-приоритет-gic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-gic-priority-el1
        source="$source_dir/проба-приоритета-gic-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_GIC_PRIORITY
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d5184605|d5184606|d518cca1|d538cca1|d5384605|d5384606|d538cc82)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd5184605\nd5184606\nd518cca1\nd5384605\nd5384606\nd538cc82\nd538cca1\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"маскаПоPRIbits":true,"PMRВосстановлен":true,"SREПослеЗаписи":1,
              "слова":["d538cc82","d5384605","d5384606","d5184605","d5184606","d518cca1","d538cca1"],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-активные-приоритеты-gic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-gic-apr-el1
        source="$source_dir/проба-активных-приоритетов-gic-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_GIC_APR
        words=(d518c883 d518c8bf d518c904 d518c93f d538c883 d538c885 d538c8a7 d538c904 d538c906 d538c928)
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'toupper($0) ~ /ICC_AP[01]R[01]_EL1/ {print $2}' | sort -u |
            cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --argjson words "$(printf '%s\n' "${words[@]}" | jq -Rn '[inputs]')" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"битовПриоритета":5,"SRE":1,"индексыДоступа":[0],"индексыОтказа":[1],"классИсключения":0,
              "слова":$words,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-отказы-dlr-dspsr-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-running-el1
        source="$source_dir/проба-доступа-к-отладке-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_DEBUG_RUNNING
        words=(d51b451f d51b453f d53b4507 d53b4527)
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'toupper($0) ~ /(DLR|DSPSR)_EL0/ {print $2}' | sort -u |
            cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --argjson words "$(printf '%s\n' "${words[@]}" | jq -Rn '[inputs]')" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"Halted":false,"отказов":4,"классИсключения":0,
              "слова":$words,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-канал-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-channel-el1
        source="$source_dir/проба-канала-отладки-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_DEBUG_CHANNEL
        words=(d5100045 d5100203 d5100346 d5130403 d5130503 d5300045 d5300203
               d5300204 d5300346 d5330105 d5330106 d5330403 d5330504)
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'toupper($0) ~ /MDCCINT_EL1|MDCCSR_EL0|DBGDTR|OSDTR/ {print $2}' | sort -u |
            cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --argjson words "$(printf '%s\n' "${words[@]}" | jq -Rn '[inputs]')" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"Halted":false,"MDCCINTСохранён":true,"MDCCSRСтабилен":true,
              "слова":$words,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-блокировка-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-oslock-el1
        source="$source_dir/проба-блокировки-отладки-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_OS_LOCK
        words=(d510064b d5101089 d510109f d5300644 d5300645
               d5300647 d5300648 d5301183 d5301186 d530118a)
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'toupper($0) ~ /OSLSR_EL1|OSLAR_EL1|OSECCR_EL1/ {print $2}' | sort -u |
            cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --argjson words "$(printf '%s\n' "${words[@]}" | jq -Rn '[inputs]')" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"OSLK":[1,0,1],"OSECCRСохранён":true,"проверенныеБитыOSECCR":[0,4,16],
              "слова":$words,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-границы-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-bank-el1
        source="$source_dir/проба-границ-отладки-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_DEBUG_BANK
        words=(d51003c4 d51003c6 d51003e4 d51003e6 d5100583 d5100585 d51005a3 d51005a5
               d53003c4 d53003c8 d53003e4 d53003e8 d53004c8 d53004e8
               d5300583 d5300587 d53005a3 d53005a7 d5300687 d53006a7)
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk 'toupper($0) ~ /DBG[BW][CV]R[0-9]+_EL1/ {print $2}' | sort -u |
            cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --argjson words "$(printf '%s\n' "${words[@]}" | jq -Rn '[inputs]')" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"точекОстанова":6,"точекНаблюдения":4,"классИсключения":0,
              "слова":$words,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-события-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-event-el1
        source="$source_dir/проба-событий-отладки-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_DEBUG_EVENT
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d5100240|d51003ce|d51003e0|d51003ff|d510058a|d51005a0|d51005bf|d5300240|d538520b|d538600d)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd5100240\nd51003ce\nd51003e0\nd51003ff\nd510058a\nd51005a0\nd51005bf\nd5300240\nd538520b\nd538600d\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"индексОстанова":5,"индексНаблюдения":3,"классыИсключений":[49,53],"адресЗаписиСверён":true,"записьПовторена":true,
              "слова":["d5100240","d51003ce","d51003e0","d51003ff","d510058a","d51005a0","d51005bf","d5300240","d538520b","d538600d"],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-бинарная-точка-gic-el1|--vz-разрешение-групп-gic-el1|--vz-пустая-группа0-gic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-gic-bpr-el1
        gic_mode=FUMA_GIC_BINARY_POINTS
        gic_registers='bpr[01]'
        gic_control=FUMA_BAD_GIC_BPR
        gic_observations='{"значения":[5,6]}'
        expected_words=$'d518c863\nd518c864\nd518cc63\nd518cc64\nd538c863\nd538c865\nd538cc63\nd538cc65'
        if [[ $1 == --vz-разрешение-групп-gic-el1 ]]; then
            stem=vz-gic-group-enable-el1
            gic_mode=FUMA_GIC_GROUP_ENABLE
            gic_registers='igrpen[01]'
            gic_control=FUMA_BAD_GIC_GROUP
            gic_observations='{"значения":[0,1]}'
            expected_words=$'d518ccc3\nd518ccc4\nd518cce3\nd518cce4\nd538ccc3\nd538ccc5\nd538cce3\nd538cce5'
        fi
        if [[ $1 == --vz-пустая-группа0-gic-el1 ]]; then
            stem=vz-gic-group0-empty-el1
            gic_mode=FUMA_GIC_GROUP0_EMPTY
            gic_registers='hppir0|iar0'
            gic_control=FUMA_BAD_GIC_EMPTY
            gic_observations='{"группа":0,"разрешена":false,"ответ":1023}'
            expected_words=$'d538c806\nd538c845'
        fi
        source="$source_dir/проба-активных-приоритетов-gic-el1.S"
        assemble_source "$stem" "$source" -D"$gic_mode"
        assemble_source "$stem-control" "$source" -D"$gic_mode" -D"$gic_control"
        words=$("$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v registers="$gic_registers" 'tolower($0) ~ ("icc_(" registers ")_el1") {print $2}' | sort -u)
        printf '%s\n' "$expected_words" |
            cmp - <(printf '%s\n' "$words")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --arg words "$words" --argjson observations "$gic_observations" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"SRE":1} + $observations +
             {"восстановлено":true,"подменаОтклонена":true,"слова":($words|split("\n")),
              "образSHA256":$image,"контрольSHA256":$control}'
        ;;
    --vz-sgi-gic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        source="$source_dir/проба-арбитража-gic-el1.S"
        group_results=()
        for group in 0 1; do
            group_flags=()
            word=d518cbae
            if [[ "$group" == 0 ]]; then
                group_flags=(-DFUMA_GIC_GROUP0)
                word=d518cbee
            fi
            stem="vz-sgi-gic-el1-$group"
            sgi="-DFUMA_GIC_SGI=ICC_SGI${group}R_EL1"
            assemble_source "$stem" "$source" ${group_flags[@]+"${group_flags[@]}"} "$sgi"
            assemble_source "$stem-empty" "$source" ${group_flags[@]+"${group_flags[@]}"} "$sgi" \
                -DFUMA_GIC_ZERO_TARGET -DFUMA_GIC_CHECK_PENDING=0
            assemble_source "$stem-asgi" "$source" ${group_flags[@]+"${group_flags[@]}"} \
                -DFUMA_GIC_SGI=ICC_ASGI1R_EL1 -DFUMA_GIC_CHECK_PENDING=0
            assemble_source "$stem-asgi-control" "$source" ${group_flags[@]+"${group_flags[@]}"} \
                "$sgi" -DFUMA_GIC_CHECK_PENDING=6
            for image in "$stem" "$stem-empty" "$stem-asgi" "$stem-asgi-control"; do
                expected_word=$word
                if [[ "$image" == "$stem-asgi" ]]; then expected_word=d518cbce; fi
                "$llvm_bin/llvm-objdump" -d "$output/$image.o" |
                    awk '$3 == "msr" && tolower($4) ~ /^icc_(sgi[01]r|asgi1r)_el1,$/ {print $2}' |
                    cmp <(printf '%s\n%s\n' "$expected_word" "$expected_word") -
                expect_vz_shutdown "$output/$image.Image" "$output/$image.stdout"
            done
            group_results+=("$(jq -cn --argjson group "$group" --arg word "$word" \
                --arg delivered "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg empty "$(shasum -a 256 < "$output/$stem-empty.Image" | cut -d' ' -f1)" \
                --arg asgi "$(shasum -a 256 < "$output/$stem-asgi.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$stem-asgi-control.Image" | cut -d' ' -f1)" \
                '{"группа":$group,"словоSGI":$word,"словоASGI":"d518cbce","доставлены":[1,2],
                  "ожидающиеБезПолучателя":[],"ожидающиеASGI":[],"ожидающиеКонтроля":[1,2],
                  "образSHA256":$delivered,"пустойПолучательSHA256":$empty,
                  "образASGISHA256":$asgi,"контрольSHA256":$control}')")
        done
        printf '%s\n' "${group_results[@]}" | jq -cs --arg scenario "$1" \
            '{"сценарий":$scenario,"уровень":1,"SRE":1,"получательИзMPIDR":true,"группы":.}'
        ;;
    --vz-арбитраж-gic-el1|--vz-арбитраж-группы0-gic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-gic-order-el1
        source="$source_dir/проба-арбитража-gic-el1.S"
        order_flags=()
        order_words=(d538cc4c d538cc0c d538cb6d d518cc2c d518460c)
        if [[ $1 == --vz-арбитраж-группы0-gic-el1 ]]; then
            stem=vz-gic-order0-el1
            order_flags=(-DFUMA_GIC_GROUP0)
            order_words=(d538c84c d538c80c d538cb6d d518c82c d518460c)
        fi
        assemble_source "$stem" "$source" ${order_flags[@]+"${order_flags[@]}"}
        expected_pattern=$(IFS='|'; printf '%s' "${order_words[*]}")
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v words="$expected_pattern" '$2 ~ ("^(" words ")$") && !seen[$2]++ {print $2}' | sort |
            cmp <(printf '%s\n' "${order_words[@]}" | sort) -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        assemble_source "$stem-reverse" "$source" ${order_flags[@]+"${order_flags[@]}"} -DFUMA_REVERSE_GIC_ORDER
        expect_vz_shutdown "$output/$stem-reverse.Image" "$output/$stem-reverse.stdout"
        for variant in FUMA_BAD_GIC_ORDER FUMA_BAD_GIC_THRESHOLD; do
            control="$stem-$variant"
            assemble_source "$control" "$source" ${order_flags[@]+"${order_flags[@]}"} "-D$variant"
            expect_vz_shutdown "$output/$control.Image" "$output/$control.stdout"
        done
        if [[ $1 == --vz-арбитраж-gic-el1 ]]; then
            assemble_source "$stem-split" "$source" -DFUMA_SPLIT_GIC_EOI
            assemble_source "$stem-split-reverse" "$source" -DFUMA_SPLIT_GIC_EOI -DFUMA_REVERSE_GIC_ORDER
            assemble_source "$stem-split-control" "$source" -DFUMA_SPLIT_GIC_EOI -DFUMA_BAD_GIC_DEACTIVATE
            "$llvm_bin/llvm-objdump" -d "$output/$stem-split.o" |
                awk '$2 ~ /^(d518cb2c|d518cc8c|d538cc8c)$/ && !seen[$2]++ {print $2}' | sort |
                cmp <(printf 'd518cb2c\nd518cc8c\nd538cc8c\n') -
            for image in "$stem-split" "$stem-split-reverse"; do
                expect_vz_shutdown "$output/$image.Image" "$output/$image.stdout"
            done
            expect_vz_timeout "$output/$stem-split-control.Image" "$output/$stem-split-control.stdout" "$output/$stem-split-control.stderr"
            extra=$(jq -cn \
                --arg split "$(shasum -a 256 < "$output/$stem-split.Image" | cut -d' ' -f1)" \
                --arg splitReverse "$(shasum -a 256 < "$output/$stem-split-reverse.Image" | cut -d' ' -f1)" \
                --arg splitControl "$(shasum -a 256 < "$output/$stem-split-control.Image" | cut -d' ' -f1)" \
                '{"раздельноеЗавершение":{"послеEOIRАктивно":true,"послеDIRАктивно":false,"RPRПослеEOIR":255,
                   "слова":["d538cc8c","d518cc8c","d518cb2c"],
                   "образSHA256":$split,"обратныйSHA256":$splitReverse,"контрольSHA256":$splitControl}}')
        else
            extra='{"группа":0,"SRE":1}'
        fi
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg reverse "$(shasum -a 256 < "$output/$stem-reverse.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-FUMA_BAD_GIC_ORDER.Image" | cut -d' ' -f1)" \
            --arg thresholdControl "$(shasum -a 256 < "$output/$stem-FUMA_BAD_GIC_THRESHOLD.Image" | cut -d' ' -f1)" \
            --argjson extra "$extra" --argjson words "$(jq -cn '$ARGS.positional' --args "${order_words[@]}")" \
            '{"сценарий":$scenario,"уровень":1,"порядки":[[2,1],[1,2]],"активныеПриоритеты":[64,128],"пустаяОчередь":1023,
              "слова":$words,"образSHA256":$image,"обратныйSHA256":$reverse,"контрольSHA256":$control,"подменаОтклонена":true,
              "контрольПорогаSHA256":$thresholdControl,"порогPMR":[128,255],"ожидающийПриПороге":true} + $extra'
        ;;
    --vz-публикация-кода-ic-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-ic-publish-el1
        source="$source_dir/проба-публикации-кода-ic-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_IC_PUBLISH
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d508711f|d508751f|d50b7533|d50b7b33)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd508711f\nd508751f\nd50b7533\nd50b7b33\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"доЗаписи":7,"послеПубликации":11,
              "слова":["d50b7b33","d50b7533","d508751f","d508711f"],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-чтение-tval-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-tval-el1
        source="$source_dir/проба-чтения-tval-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_TVAL_BOUND
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d53be207|d53be307)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd53be207\nd53be307\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"enable":[0,1],"границыTvalСвереныПриEnable":1,
              "слова":["d53be207","d53be307"],"состояниеВосстановлено":true,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-доступ-sp-el0)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-sp-el0
        source="$source_dir/проба-доступа-sp-el0.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_SPSEL
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2 ~ /^(d5384105|d5184104)$/ && !seen[$2]++ {print $2}' | sort |
            cmp <(printf 'd5184104\nd5384105\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"разрешеноПриSPSel":1,"отказПриSPSel":0,"уровеньОбработчика":1,
              "классИсключения":0,"слова":["d5384105","d5184104"],"состояниеВосстановлено":true,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-запрет-записи-частоты)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-cntfrq-write
        source="$source_dir/проба-записи-частоты-el1-el0.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_CNTFRQ_TRAP
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$2=="d51be004" && $3=="msr" {print $2}' |
            cmp <(printf 'd51be004\nd51be004\n') -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровниОтказа":[1,0],"уровеньОбработчика":1,
              "классИсключения":0,"слово":"d51be004","частотаСохранена":true,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-записи-pstate-el1|--vz-записи-pstate-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        level=1
        stem=vz-pstate-immediate-el1
        control=FUMA_BAD_PSTATE
        count=8
        values='{"состояниеВосстановлено":true,"записаны":[0,1]}'
        if [[ $1 == --vz-записи-pstate-el0 ]]; then
            level=0
            stem=vz-pstate-immediate-el0
            control=FUMA_BAD_PSTATE_EL0
            count=5
            values='{"состояниеВосстановлено":true,"записаны":[0,1],"отказов":3,"классИсключения":0,"уровеньОбработчика":1}'
        fi
        source="$source_dir/проба-записей-pstate-el$level.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" "-D$control"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3=="msr" && $2 ~ /^d50[03]4[01](5f|7f|9f|bf)$/ && !seen[$2]++ {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.words.json"
        names_json=$(jq -cn --argjson count "$count" '[range($count) | "MSR_SI_pstate"]')
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words "$output/$stem.words.json" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --argjson level "$level" --argjson values "$values" --slurpfile words "$output/$stem.words.json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":$level,"слова":$words[0],
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-fpen-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-fpen-el1
        source="$source_dir/проба-fpen-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_CPACR
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        words=$("$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "msr" && tolower($0) ~ /cpacr_el1/ && !seen[$2]++ {print $2}' | jq -Rn '[inputs]')
        jq -cn --arg scenario "$1" --argjson words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"образSHA256":$image,"состояниеВосстановлено":true,
              "проверкаFPEN":{"слова":$words,"классИсключения":7,"значение":7,"контрольSHA256":$control}}'
        ;;
    --vz-переключение-векторов-el1|--vz-переключение-ttbr0-el1|--vz-переключение-ttbr1-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-vector-base-el1
        source="$source_dir/проба-переключения-векторов-el1.S"
        mutation=FUMA_BAD_VBAR
        register=vbar_el1
        values='{"метки":[1,2],"классИсключения":21}'
        flags=()
        if [[ $1 == --vz-переключение-ttbr?-el1 ]]; then
            stem=vz-ttbr0-el1
            source="$source_dir/проба-переключения-ttbr0-el1.S"
            mutation=FUMA_BAD_TTBR
            register=ttbr0_el1
            values='{"значения":[7,11,7],"физическиеСтраницыСверены":true}'
            if [[ $1 == --vz-переключение-ttbr1-el1 ]]; then
                stem=vz-ttbr1-el1
                register=ttbr1_el1
                flags=(-DFUMA_TTBR1)
            fi
        fi
        assemble_source "$stem" "$source" ${flags[@]+"${flags[@]}"}
        assemble_source "$stem-control" "$source" "-D$mutation" ${flags[@]+"${flags[@]}"}
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v reg="$register" 'tolower($0) ~ ("[[:space:],]" reg "([[:space:],]|$)") && !seen[$2]++ {print $2 "\t" $3}' > "$output/$stem.accesses.tsv"
        cut -f1 "$output/$stem.accesses.tsv" | jq -Rn '[inputs]' > "$words"
        names=$(cut -f2 "$output/$stem.accesses.tsv" | jq -Rn '[inputs | if . == "mrs" then "MRS_RS_systemmove" elif . == "msr" then "MSR_SR_systemmove" else error("Неизвестный доступ") end]')
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$words" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        if [[ $1 == --vz-переключение-ttbr?-el1 ]]; then
            if [[ $1 == --vz-переключение-ttbr1-el1 ]]; then
                control_flag=-DFUMA_BAD_TCR_RESTORE
                write_pattern='tcr_el1, x(26|28)$'
                receipt_key=проверкаTCR
                effect=верхняяТрансляция
                states='[false,true,false]'
            else
                control_flag=-DFUMA_BAD_SCTLR
                write_pattern='sctlr_el1, x(26|27)$'
                receipt_key=проверкаSCTLR
                effect=трансляция
                states='[true,false,true]'
            fi
            assemble_source "$stem-register-control" "$source" "$control_flag" ${flags[@]+"${flags[@]}"}
            expect_vz_timeout "$output/$stem-register-control.Image" "$output/$stem-register-control.stdout" "$output/$stem-register-control.stderr"
            register_words=$("$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
                awk -v pattern="$write_pattern" '$3 == "msr" && tolower($0) ~ pattern {print $2}' | jq -Rn '[inputs]')
            values=$(jq -c --argjson words "$register_words" --arg key "$receipt_key" --arg effect "$effect" --argjson states "$states" \
                --arg hash "$(shasum -a 256 < "$output/$stem-register-control.Image" | cut -d' ' -f1)" \
                '. + {($key):{"слова":$words,($effect):$states,"контрольSHA256":$hash}}' <<< "$values")
        fi
        jq -cn --arg scenario "$1" --slurpfile words "$words" --argjson profile "$profile" --argjson values "$values" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слова":$words[0],
              "состояниеВосстановлено":true,"образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $values + $profile'
        ;;
    --vz-регистры-pauth-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-pauth-registers-el1
        source="$source_dir/проба-регистров-pauth-el1.S"
        assemble_source "$stem" "$source"
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "mrs" && $5 ~ /^AP(IA|IB|DA|DB|GA)Key/ ||
                 $3 == "msr" && $4 ~ /^AP(IA|IB|DA|DB|GA)Key/ {print $2}' |
            jq -Rn '[inputs]' > "$words"
        names=$(jq -cn '[range(50) | if (. % 5) | IN(1,3) then "MSR_SR_systemmove" else "MRS_RS_systemmove" end]')
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$words" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for index in 1 10; do
            control="$stem-control-$index"
            assemble_source "$control" "$source" "-DFUMA_CONTROL=$index"
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        jq -cn --arg scenario "$1" --slurpfile words "$words" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":$scenario,"уровень":1,"бит":0,"слова":$words[0],
              "регистры":([("APIA","APIB","APDA","APDB","APGA") as $prefix | ("Lo","Hi") | $prefix + "Key" + . + "_EL1"]|sort),
              "образSHA256":$image,"контролиSHA256":$controls,"состояниеВосстановлено":true} + $profile'
        ;;
    --vz-lor-регистры-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-lor-registers-el1
        source="$source_dir/проба-lor-el1.S"
        assemble_source "$stem" "$source" -DFUMA_CONTROL=0
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "mrs" && $5 ~ /^(LORC|LOREA|LORN|LORSA)_EL1$/ ||
                 $3 == "msr" && $4 ~ /^(LORC|LOREA|LORN|LORSA)_EL1,$/ {print $2}' |
            jq -Rn '[inputs]' > "$words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for index in 1 2 3 4; do
            control="$stem-control-$index"
            assemble_source "$control" "$source" "-DFUMA_CONTROL=$index"
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        jq -cn --slurpfile words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":"--vz-lor-регистры-el1","уровень":1,"LORID_EL1":"0000000000000000",
              "проверенноеЗначение":"0000000000000000","слова":$words[0],"образSHA256":$image,"контролиSHA256":$controls}'
        ;;
    --vz-таймерное-состояние-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-el1-timer-state
        source="$source_dir/проба-таймерного-состояния-el1.S"
        assemble_source "$stem" "$source" -DFUMA_CONTROL=0
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "mrs" && $5 ~ /^(CurrentEL|CTR_EL0|CNT.*_EL0)$/ ||
                 $3 == "msr" && ($4 ~ /^CNT.*_EL0,$/ || ($4 ~ /^DAIF(Set|Clr),$/ && $5 == "#0x2")) {print $2}' |
            jq -Rn '[inputs]|unique' > "$words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for index in 1 2 3 4; do
            control="$stem-control-$index"
            assemble_source "$control" "$source" "-DFUMA_CONTROL=$index"
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        jq -cn --slurpfile words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":"--vz-таймерное-состояние-el1","уровень":1,"слова":$words[0],"образSHA256":$image,
              "контролиSHA256":$controls,"таймерыВосстановлены":true}'
        ;;
    --vz-прямые-undefined-mrs-el0|--vz-прямые-undefined-msr-el0|--vz-прямые-undefined-sys-el0|--vz-прямые-перехваты-el0|--vz-отказы-dlr-dspsr-el0|--vz-перехваты-tdcc-el0|--vz-отказы-активных-приоритетов-el0|--vz-отказы-слотов-отладки-el0)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        stem="vz-${1#--vz-}"
        source="$source_dir/проба-прямых-undefined-el0.S"
        fixture=${1#--vz-}
        cases="$source_dir/$fixture.json"
        exception_class=0
        flags=()
        case "$1" in
            --vz-прямые-перехваты-el0) exception_class=24 ;;
            --vz-перехваты-tdcc-el0) exception_class=24; flags+=(-DFUMA_TDCC) ;;
            --vz-отказы-активных-приоритетов-el0) flags+=(-DFUMA_GIC_AP) ;;
            --vz-отказы-слотов-отладки-el0) flags+=(-DFUMA_DEBUG_SLOTS) ;;
        esac
        if [[ "$fixture" != прямые-* ]]; then
            if [[ ! -s ${FUMA_A64_CONDITIONAL_CASES:-} ]]; then
                printf 'Укажите файл набора условных проб в FUMA_A64_CONDITIONAL_CASES\n' >&2
                exit 2
            fi
            cases="$output/$stem.cases.json"
            jq -e --arg fixture "$fixture" '.[$fixture] | arrays | select(length>0)' \
                "$FUMA_A64_CONDITIONAL_CASES" > "$cases"
        fi
        jq -er 'if length>0 and all(.[]."слово"; test("^[0-9a-f]{8}$"))
                then .[] | "    .inst 0x" + ."слово"
                else error("Неверное машинное слово пробы EL0") end' "$cases" > "$output/$stem.inc"
        build_vz
        flags+=("-DFUMA_EXPECTED_EC=$exception_class" "-DFUMA_WORDS=\"$output/$stem.inc\"")
        assemble_source "$stem" "$source" "${flags[@]}"
        assemble_source "$stem-control" "$source" "${flags[@]}" -DFUMA_BAD
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '/<restricted>:$/{active=1;next} /<report>:$/{active=0} active && $1 ~ /:$/ {print $2}' |
            jq -Rn '[inputs]' > "$words"
        jq -e --slurpfile words "$words" 'length>0 and map(.["слово"])==$words[0]' "$cases" >/dev/null
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --slurpfile words "$words" --argjson ec "$exception_class" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"уровеньОтказа":0,"уровеньОбработчика":1,"классИсключения":$ec,"слова":$words[0],
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        ;;
    --vz-dczid-dit-el0)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-dczid-dit-el0
        source="$source_dir/проба-dczid-dit-el0.S"
        flags=(-march=armv8.5-a -DFUMA_REGISTER_EXPECTED_EC=21)
        assemble_source "$stem" "$source" "${flags[@]}"
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "mrs" && ($5 == "DIT" || ($5 == "DCZID_EL0" && $4 == "x11,")) ||
                 $3 == "msr" && $4 == "DIT," {print $2}' |
            jq -Rn '[inputs]' > "$words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for register in DCZID DIT; do
            control="$stem-control-$register"
            assemble_source "$control" "$source" "${flags[@]}" "-DFUMA_BAD_$register"
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        jq -cn --slurpfile words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":"--vz-dczid-dit-el0","уровень":0,"слова":$words[0],
              "образSHA256":$image,"контролиSHA256":$controls,"DZP":1,"DITВосстановлен":true}'
        ;;
    --vz-записи-отладки-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-debug-register-writes-el1
        source="$source_dir/проба-записей-отладки-el1.S"
        assemble_source "$stem" "$source" -DFUMA_CONTROL=0
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "mrs" && $5 ~ /^(DBGPRCR|OSDLR)_EL1$/ ||
                 $3 == "msr" && $4 ~ /^(DBGPRCR|OSDLR)_EL1,$/ {print $2}' |
            jq -Rn '[inputs]' > "$words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for index in 1 2; do
            control="$stem-control-$index"
            assemble_source "$control" "$source" "-DFUMA_CONTROL=$index"
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        jq -cn --slurpfile words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":"--vz-записи-отладки-el1","уровень":1,"слова":$words[0],"образSHA256":$image,
              "контролиSHA256":$controls,"значениеСохранено":true}'
        ;;
    --vz-dbgclaim-el1)
        [[ $# == 2 && $2 == --квитанция ]] || exit 2
        build_vz
        stem=vz-dbgclaim-el1
        source="$source_dir/проба-dbgclaim-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_CLAIM_UNCHANGED
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "msr" && $4 ~ /^DBGCLAIM(CLR|SET)_EL1,$/ {print $2}' |
            jq -Rn '[inputs]' > "$words"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --slurpfile words "$words" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":"--vz-dbgclaim-el1","уровень":1,"слова":$words[0],"образSHA256":$image,
              "контрольSHA256":$control,"состояниеВосстановлено":true,"подменаОтклонена":true}'
        ;;
    --vz-биты-системных-регистров-el1|--vz-общие-регистры-el1|--vz-запись-disr-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-system-register-bits-el1
        source="$source_dir/проба-бита-системных-регистров-el1.S"
        registers='AFSR[01]_EL1|AMAIR_EL1|SPSel'
        count=4
        flags=()
        if [[ $1 == --vz-общие-регистры-el1 ]]; then
            stem=vz-shared-registers-el1
            source="$source_dir/проба-общих-регистров-el1.S"
            registers='FPCR|FPSR|NZCV|TPIDR_EL0|TPIDRRO_EL0'
            count=5
        elif [[ $1 == --vz-запись-disr-el1 ]]; then
            stem=vz-disr-el1
            registers=DISR_EL1
            count=1
            flags=(-DFUMA_DISR)
        fi
        assemble_source "$stem" "$source" ${flags[@]+"${flags[@]}"}
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v registers="$registers" '$3 == "mrs" && $5 ~ ("^(" registers ")$") ||
                 $3 == "msr" && $4 ~ ("^(" registers "),$") {print $2}' |
            jq -Rn '[inputs]' > "$words"
        names=$(jq -cn --argjson count "$((5*count))" '[range($count) | if (. % 5) | IN(1,3) then "MSR_SR_systemmove" else "MRS_RS_systemmove" end]')
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$words" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        hashes=()
        for ((index=1; index<=count; index++)); do
            control="$stem-control-$index"
            assemble_source "$control" "$source" "-DFUMA_CONTROL=$index" ${flags[@]+"${flags[@]}"}
            expect_vz_timeout "$output/$control.Image" "$output/$control.stdout" "$output/$control.stderr"
            hashes+=("$(shasum -a 256 < "$output/$control.Image" | cut -d' ' -f1)")
        done
        if [[ $1 == --vz-запись-disr-el1 ]]; then
            jq -cn --slurpfile words "$words" \
                --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg control "${hashes[0]}" \
                '{"сценарий":"--vz-запись-disr-el1","уровень":1,"слова":$words[0],"бит":0,
                  "чтениеПослеЗаписи":"без-изменения","состояниеВосстановлено":true,
                  "образSHA256":$image,"контрольSHA256":$control}'
            exit
        fi
        if [[ $1 == --vz-общие-регистры-el1 ]]; then
            jq -cn --slurpfile words "$words" \
                --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
                '{"уровень":1,"слова":$words[0],"образSHA256":$image,
                  "контролиSHA256":$controls,"состояниеВосстановлено":true}'
            exit
        fi
        jq -cn --arg scenario "$1" --slurpfile words "$words" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --argjson controls "$(printf '%s\n' "${hashes[@]}" | jq -Rn '[inputs]')" \
            '{"сценарий":$scenario,"уровень":1,"бит":0,"слова":$words[0],"образSHA256":$image,
              "контролиSHA256":$controls,"состояниеВосстановлено":true,
              "чтениеПослеЗаписи":{"AFSR0_EL1":"без-изменения","AFSR1_EL1":"изменилось","AMAIR_EL1":"изменилось","SPSel":"изменилось"}} + $profile'
        ;;
    --vz-записи-системных-регистров-el1|--vz-записи-состояния-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-system-register-writes-el1
        count=18
        read_registers='elr_el1|far_el1|spsr_el1|mair_el1|daif'
        write_flags=()
        if [[ $1 == --vz-записи-состояния-el1 ]]; then
            stem=vz-state-writes-el1
            count=12
            read_registers='esr_el1|par_el1|dit|pan|uao'
            write_flags=(-DFUMA_STATE_WRITES)
        fi
        source="$source_dir/проба-записей-системных-регистров-el1.S"
        assemble_source "$stem" "$source" ${write_flags[@]+"${write_flags[@]}"}
        assemble_source "$stem-control" "$source" -DFUMA_BAD_SYSTEM_WRITE ${write_flags[@]+"${write_flags[@]}"}
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "msr" {print $2}' | jq -Rn '[inputs]' > "$words"
        names=$(jq -cn --argjson count "$count" '[range($count) | "MSR_SR_systemmove"]')

        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v registers="$read_registers" '$3 == "mrs" && tolower($0) ~ (", (" registers ")$") {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.reads.json"
        jq -c --slurpfile reads "$output/$stem.reads.json" '. + $reads[0]' "$words" > "$output/$stem.accesses.json"
        words="$output/$stem.accesses.json"
        names=$(jq -c '. + [range(15) | "MRS_RS_systemmove"]' <<< "$names")
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$words" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --slurpfile words "$words" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слова":$words[0],"состояниеВосстановлено":true,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-обслуживание-кэша-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-dc-el1
        source="$source_dir/проба-обслуживания-кэша-el1.S"
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_BAD_DC_EL1
        words="$output/$stem.words.json"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 == "dc" {print $2}' | jq -Rn '[inputs]' > "$words"
        names=$(jq -cn '[range(8) | "SYS_CR_systeminstrs"]')
        profile=$(jq -ce --argjson names "$names" --slurpfile words "$words" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
        jq -cn --arg scenario "$1" --slurpfile words "$words" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слова":$words[0],"значение":11,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-системные-псевдонимы-el1|--vz-права-трансляции-el1)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-system-aliases-el1
        source="$source_dir/проба-системных-псевдонимов-el1.S"
        mutation=-DFUMA_BAD_SYS_ALIAS
        disassembly_flags=(--mattr=+predres)
        instruction_pattern='^(dc|ic|tlbi|at|cfp|dvp|cpp)$'
        values='{"обнулениеБлока":true,"соседняяПамятьСохранена":true,"тождественныйPAR":true}'
        names_json=$(jq -cn '[range(7) | "SYS_CR_systeminstrs"]')
        if [[ $1 == --vz-права-трансляции-el1 ]]; then
            stem=vz-at-permissions-el1
            source="$source_dir/проба-прав-трансляции-el1.S"
            mutation=-DFUMA_BAD_AT_PERMISSION
            disassembly_flags=()
            names_json=$(jq -cn '[range(6) | "SYS_CR_systeminstrs"]')
            instruction_pattern='^at$'
            values='{"доступовПриPAN0":6,"сбойПравПриPAN1":15}'
        fi
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" "$mutation"
        "$llvm_bin/llvm-objdump" -d ${disassembly_flags[@]+"${disassembly_flags[@]}"} "$output/$stem.o" |
            awk -v pattern="$instruction_pattern" '$3 ~ pattern && !seen[$2]++ {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.words.json"
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words "$output/$stem.words.json" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        if [[ $1 == --vz-права-трансляции-el1 ]]; then
            assemble_source "$stem-mair-control" "$source" -DFUMA_BAD_MAIR
            expect_vz_timeout "$output/$stem-mair-control.Image" "$output/$stem-mair-control.stdout" "$output/$stem-mair-control.stderr"
            values=$(jq -c --arg hash "$(shasum -a 256 < "$output/$stem-mair-control.Image" | cut -d' ' -f1)" \
                '. + {"атрибутыPAR":[68,255,68],"значениеСтраницы":7,"контрольMAIRSHA256":$hash}' <<< "$values")
        fi
        jq -cn --arg scenario "$1" --slurpfile words "$output/$stem.words.json" --argjson profile "$profile" --argjson values "$values" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слова":$words[0],
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-exclusive-ram|--vz-exclusive-pair-ram|--vz-rcpc2-ram|--vz-swp-ram|--vz-ldadd-формы-ram|--vz-lse-псевдонимы-записи-ram|--vz-lse-преобразования-ram)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=${1#--}
        if [[ $1 == --vz-swp-ram ]]; then
            source="$source_dir/проба-swp.S"
            mutation=-DFUMA_BAD_SWAP
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "староеЗначениеВозвращено":true,"источникСохранён":true,
                     "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}'
            words=(38228001 38628001 38a28001 38e28001
                   78228001 78628001 78a28001 78e28001
                   b8228001 b8628001 b8a28001 b8e28001
                   f8228001 f8628001 f8a28001 f8e28001)
            paths=(SWPB_32_memop SWPLB_32_memop SWPAB_32_memop SWPALB_32_memop
                   SWPH_32_memop SWPLH_32_memop SWPAH_32_memop SWPALH_32_memop
                   SWP_32_memop SWPL_32_memop SWPA_32_memop SWPAL_32_memop
                   SWP_64_memop SWPL_64_memop SWPA_64_memop SWPAL_64_memop)
            graph_instructions=('swpb w2 w1 [x0]' 'swplb w2 w1 [x0]' 'swpab w2 w1 [x0]' 'swpalb w2 w1 [x0]'
                                'swph w2 w1 [x0]' 'swplh w2 w1 [x0]' 'swpah w2 w1 [x0]' 'swpalh w2 w1 [x0]'
                                'swp w2 w1 [x0]' 'swpl w2 w1 [x0]' 'swpa w2 w1 [x0]' 'swpal w2 w1 [x0]'
                                'swp x2 x1 [x0]' 'swpl x2 x1 [x0]' 'swpa x2 x1 [x0]' 'swpal x2 x1 [x0]')
        elif [[ $1 == --vz-ldadd-формы-ram ]]; then
            source="$source_dir/проба-ldadd.S"
            mutation=-DFUMA_BAD_ADD
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "староеЗначениеВозвращено":true,"источникСохранён":true,
                     "суммаЗаписана":true,"соседняяПамятьСохранена":true}'
            words=(38220001 38620001 38a20001 38e20001
                   78220001 78620001 78a20001 78e20001
                   b8220001 b8620001 b8a20001 b8e20001
                   f8220001 f8620001 f8a20001 f8e20001)
            paths=(LDADDB_32_memop LDADDLB_32_memop LDADDAB_32_memop LDADDALB_32_memop
                   LDADDH_32_memop LDADDLH_32_memop LDADDAH_32_memop LDADDALH_32_memop
                   LDADD_32_memop LDADDL_32_memop LDADDA_32_memop LDADDAL_32_memop
                   LDADD_64_memop LDADDL_64_memop LDADDA_64_memop LDADDAL_64_memop)
            graph_instructions=('ldaddb w2 w1 [x0]' 'ldaddlb w2 w1 [x0]' 'ldaddab w2 w1 [x0]' 'ldaddalb w2 w1 [x0]'
                                'ldaddh w2 w1 [x0]' 'ldaddlh w2 w1 [x0]' 'ldaddah w2 w1 [x0]' 'ldaddalh w2 w1 [x0]'
                                'ldadd w2 w1 [x0]' 'ldaddl w2 w1 [x0]' 'ldadda w2 w1 [x0]' 'ldaddal w2 w1 [x0]'
                                'ldadd x2 x1 [x0]' 'ldaddl x2 x1 [x0]' 'ldadda x2 x1 [x0]' 'ldaddal x2 x1 [x0]')
        elif [[ $1 == --vz-lse-псевдонимы-записи-ram ]]; then
            source="$source_dir/проба-атомарных-записей-lse.S"
            mutation=-DFUMA_BAD_LSE_STORE
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "случаевНаФорму":2,"источникСохранён":true,
                     "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}'
            forms=$(jq -ce -L "$source_dir" 'include "кодировка-a64";
                . as $catalog | [."формы"[] | select(."тип" == "Instruction.InstructionAlias" and
                  ."путь"[0:3] == ["A64","ldst","memop"]) | ."путь"[:-1]] as $paths
                | [$paths[] as $path | $catalog |
                   {name:$path[-1], word:(encodeA64Word($path; {Rn:"00000",Rs:"00010",Rt:"11111"})."слово")}]
                | select(length == 64 and (map(.word)|unique|length) == 64)' "$FUMA_A64_GRAPH_FORMS")
            words=(); paths=(); graph_instructions=()
            while read -r name word; do
                paths+=("$name")
                words+=("$word")
                mnemonic=$(printf '%s' "${name%%_*}" | tr '[:upper:]' '[:lower:]')
                if [[ $name == *_64_* ]]; then
                    graph_instructions+=("$mnemonic x2 xzr [x0]")
                else
                    graph_instructions+=("$mnemonic w2 wzr [x0]")
                fi
            done < <(jq -r '.[] | [.name,.word] | @tsv' <<< "$forms")
        elif [[ $1 == --vz-lse-преобразования-ram ]]; then
            source="$source_dir/проба-lse.S"
            mutation=-DFUMA_BAD_LSE
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "случаевНаФорму":2,"староеЗначениеВозвращено":true,"источникСохранён":true,
                     "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}'
            forms=$(jq -ce -L "$source_dir" 'include "кодировка-a64";
                . as $catalog | [."формы"[] | select(."тип" == "Instruction.Instruction" and
                  ."путь"[0:3] == ["A64","ldst","memop"] and
                  (."путь"[-1]|test("^LD(CLR|EOR|SET|SMAX|SMIN|UMAX|UMIN)"))) | ."путь"] as $names
                | [$names[] as $name | $catalog |
                   {name:$name[-1], word:(encodeA64Word($name; {Rn:"00000",Rs:"00010",Rt:"00001"})."слово")}]
                | select(length == 112 and (map(.word)|unique|length) == 112)' "$FUMA_A64_GRAPH_FORMS")
            words=(); paths=(); graph_instructions=()
            while read -r name word; do
                paths+=("$name")
                words+=("$word")
                mnemonic=$(printf '%s' "${name%%_*}" | tr '[:upper:]' '[:lower:]')
                if [[ $name == *_64_* ]]; then
                    graph_instructions+=("$mnemonic x2 x1 [x0]")
                else
                    graph_instructions+=("$mnemonic w2 w1 [x0]")
                fi
            done < <(jq -r '.[] | [.name,.word] | @tsv' <<< "$forms")
        elif [[ $1 == --vz-rcpc2-ram ]]; then
            source="$source_dir/проба-rcpc2.S"
            mutation=-DFUMA_BAD_SIGN_EXTENSION
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "смещение":-8,"знаковоеРасширение":true,"нулевоеРасширение":true,
                     "соседняяПамятьСохранена":true}'
            words=(191f8001 195f8001 199f8001 19df8001 591f8001 595f8001 599f8001 59df8001
                   991f8001 995f8001 999f8001 d91f8001 d95f8001)
            paths=(STLURB_32_ldapstl_unscaled LDAPURB_32_ldapstl_unscaled LDAPURSB_64_ldapstl_unscaled LDAPURSB_32_ldapstl_unscaled
                   STLURH_32_ldapstl_unscaled LDAPURH_32_ldapstl_unscaled LDAPURSH_64_ldapstl_unscaled LDAPURSH_32_ldapstl_unscaled
                   STLUR_32_ldapstl_unscaled LDAPUR_32_ldapstl_unscaled LDAPURSW_64_ldapstl_unscaled
                   STLUR_64_ldapstl_unscaled LDAPUR_64_ldapstl_unscaled)
            graph_instructions=('stlurb w1 [x0,#-8]' 'ldapurb w1 [x0,#-8]' 'ldapursb x1 [x0,#-8]' 'ldapursb w1 [x0,#-8]'
                                'stlurh w1 [x0,#-8]' 'ldapurh w1 [x0,#-8]' 'ldapursh x1 [x0,#-8]' 'ldapursh w1 [x0,#-8]'
                                'stlur w1 [x0,#-8]' 'ldapur w1 [x0,#-8]' 'ldapursw x1 [x0,#-8]'
                                'stlur x1 [x0,#-8]' 'ldapur x1 [x0,#-8]')
        elif [[ $1 == --vz-exclusive-pair-ram ]]; then
            source="$source_dir/проба-парной-эксклюзивной-памяти.S"
            widths='[8,16]'
            words=(88230801 88238801 887f0801 887f8801
                   c8230801 c8238801 c87f0801 c87f8801 d5033f5f)
            paths=(STXP_SP32_ldstexclp STLXP_SP32_ldstexclp LDXP_LP32_ldstexclp LDAXP_LP32_ldstexclp
                   STXP_SP64_ldstexclp STLXP_SP64_ldstexclp LDXP_LP64_ldstexclp LDAXP_LP64_ldstexclp CLREX_BN_barriers)
            graph_instructions=('stxp w3 w1 w2 [x0]' 'stlxp w3 w1 w2 [x0]' 'ldxp w1 w2 [x0]' 'ldaxp w1 w2 [x0]'
                                'stxp w3 x1 x2 [x0]' 'stlxp w3 x1 x2 [x0]' 'ldxp x1 x2 [x0]' 'ldaxp x1 x2 [x0]' 'clrex')
        else
            widths='[1,2,4,8]'
            source="$source_dir/проба-эксклюзивной-памяти.S"
            words=(08027c01 0802fc01 085f7c01 085ffc01
                   48027c01 4802fc01 485f7c01 485ffc01
                   88027c01 8802fc01 885f7c01 885ffc01
                   c8027c01 c802fc01 c85f7c01 c85ffc01 d5033f5f)
            paths=(STXRB_SR32_ldstexclr STLXRB_SR32_ldstexclr LDXRB_LR32_ldstexclr LDAXRB_LR32_ldstexclr
                   STXRH_SR32_ldstexclr STLXRH_SR32_ldstexclr LDXRH_LR32_ldstexclr LDAXRH_LR32_ldstexclr
                   STXR_SR32_ldstexclr STLXR_SR32_ldstexclr LDXR_LR32_ldstexclr LDAXR_LR32_ldstexclr
                   STXR_SR64_ldstexclr STLXR_SR64_ldstexclr LDXR_LR64_ldstexclr LDAXR_LR64_ldstexclr CLREX_BN_barriers)
            graph_instructions=('stxrb w2 w1 [x0]' 'stlxrb w2 w1 [x0]' 'ldxrb w1 [x0]' 'ldaxrb w1 [x0]'
                                'stxrh w2 w1 [x0]' 'stlxrh w2 w1 [x0]' 'ldxrh w1 [x0]' 'ldaxrh w1 [x0]'
                                'stxr w2 w1 [x0]' 'stlxr w2 w1 [x0]' 'ldxr w1 [x0]' 'ldaxr w1 [x0]'
                                'stxr w2 x1 [x0]' 'stlxr w2 x1 [x0]' 'ldxr x1 [x0]' 'ldaxr x1 [x0]' 'clrex')
        fi
        if [[ $1 == --vz-exclusive-ram || $1 == --vz-exclusive-pair-ram ]]; then
            mutation=-DFUMA_SKIP_CLREX
            values=$(jq -cn --argjson widths "$widths" '{"NZCV":"a0000000","ширинаБайт":$widths,"база":["X0"],
              "статусЗаписи":0,"статусПослеCLREX":1,"соседняяПамятьСохранена":true}')
        fi
        compare_graph_probe_words "$stem" "$1" "${words[@]}" < <(printf '%s\n' "${graph_instructions[@]}")
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" "$mutation"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v words="${words[*]}" '
                BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                $2 in wanted && !seen[$2]++ { print $2 }' | sort |
            cmp <(printf '%s\n' "${words[@]}" | sort) -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        words_json=$(jq -cn '$ARGS.positional' --args "${words[@]}")
        names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words <(printf '%s\n' "$words_json") \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        jq -cn --arg scenario "$1" --argjson values "$values" --argjson words "$words_json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":1,"слова":$words,
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
    --vz-cas-ram|--vz-casp-ram)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        if [[ $1 == --vz-casp-ram ]]; then
            stem=vz-casp-ram
            source="$source_dir/проба-casp-ram.S"
            words=(08287d4c 0828fd4c 08687d4c 0868fd4c
                    48287fec 4828ffec 48687fec 4868ffec)
            paths=(CASP_CP32_comswappr CASPL_CP32_comswappr CASPA_CP32_comswappr CASPAL_CP32_comswappr
                    CASP_CP64_comswappr CASPL_CP64_comswappr CASPA_CP64_comswappr CASPAL_CP64_comswappr)
            graph_instructions=('casp w8 w9 w12 w13 [x10]' 'caspl w8 w9 w12 w13 [x10]' 'caspa w8 w9 w12 w13 [x10]' 'caspal w8 w9 w12 w13 [x10]'
                    'casp x8 x9 x12 x13 [sp]' 'caspl x8 x9 x12 x13 [sp]' 'caspa x8 x9 x12 x13 [sp]' 'caspal x8 x9 x12 x13 [sp]')
            values='{"NZCV":"a0000000","ширинаБайт":[8,16],"база":["X10","SP"],"совпадениеПары":true,"несовпадениеКаждойПоловины":true,"соседняяПамятьСохранена":true}'
        else
            stem=vz-cas-ram
            source="$source_dir/проба-cas-ram.S"
            words=(08a97d4b 08a9fd4b 08e97d4b 08e9fd4b
                    48a97d4b 48a9fd4b 48e97d4b 48e9fd4b
                    88a97d4b 88a9fd4b 88e97d4b 88e9fd4b
                    c8a97feb c8a9ffeb c8e97feb c8e9ffeb)
            paths=(CASB_C32_comswap CASLB_C32_comswap CASAB_C32_comswap CASALB_C32_comswap
                    CASH_C32_comswap CASLH_C32_comswap CASAH_C32_comswap CASALH_C32_comswap
                    CAS_C32_comswap CASL_C32_comswap CASA_C32_comswap CASAL_C32_comswap
                    CAS_C64_comswap CASL_C64_comswap CASA_C64_comswap CASAL_C64_comswap)
            graph_instructions=('casb w9 w11 [x10]' 'caslb w9 w11 [x10]' 'casab w9 w11 [x10]' 'casalb w9 w11 [x10]'
                    'cash w9 w11 [x10]' 'caslh w9 w11 [x10]' 'casah w9 w11 [x10]' 'casalh w9 w11 [x10]'
                    'cas w9 w11 [x10]' 'casl w9 w11 [x10]' 'casa w9 w11 [x10]' 'casal w9 w11 [x10]'
                    'cas x9 x11 [sp]' 'casl x9 x11 [sp]' 'casa x9 x11 [sp]' 'casal x9 x11 [sp]')
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X10","SP"],"совпадениеИНесовпадение":true,"соседняяПамятьСохранена":true}'
        fi
        if [[ $# == 2 ]]; then
            [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
            compare_graph_probe_words "$stem" "$1" "${words[@]}" \
                < <(printf '%s\n' "${graph_instructions[@]}")
        fi
        assemble_source "$stem" "$source"
        assemble_source "$stem-control" "$source" -DFUMA_CAS_BAD_EXPECTATION
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v words="${words[*]}" '
                BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                $2 in wanted { print $2 }' | cmp <(printf '%s\n' "${words[@]}") -
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        if [[ $# == 2 ]]; then
            words_json=$(jq -cn '$ARGS.positional' --args "${words[@]}")
            names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
            profile=$(jq -ce --argjson names "$names_json" \
                --slurpfile words <(printf '%s\n' "$words_json") \
                -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
            jq -cn --argjson words "$words_json" --argjson profile "$profile" \
                --arg scenario "$1" --argjson values "$values" \
                --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":$scenario,"уровень":1,"слова":$words,"значения":$values,
                  "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        else
            printf 'Apple VM: %s форм %s подтверждены на EL1\n' "${#words[@]}" "$1"
        fi
        ;;
    --vz-ldadd-ram)
        [[ $# == 2 && $2 == --квитанция && -n ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        code=$(jq -ce -L "$source_dir" 'include "кодировка-a64";
            encodeA64Word(["A64","ldst","memop","LDADD_64_memop"];
                          {Rn:"00000",Rs:"00010",Rt:"00001"})' "$FUMA_A64_GRAPH_FORMS")
        word=$(jq -er '."слово" | select(test("^[0-9a-f]{8}$"))' <<< "$code")
        common=(-DFUMA_VZ -DFUMA_VZ_RAM_ATOMICS -DFUMA_RAM_PROBE_LDADD -march=armv8.1-a)
        assemble vz-ldadd "${common[@]}" -DFUMA_EXPECTED=42
        assemble vz-ldadd-direct "${common[@]}" -DFUMA_EXPECTED=42 "-DFUMA_RAM_LDADD_WORD=0x$word"
        cmp "$output/vz-ldadd.Image" "$output/vz-ldadd-direct.Image"
        bounded "$output/vz" --проверить-arm64 "$output/vz-ldadd-direct.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        assemble vz-ldadd-control "${common[@]}" -DFUMA_EXPECTED=43 "-DFUMA_RAM_LDADD_WORD=0x$word"
        expect_vz_timeout "$output/vz-ldadd-control.Image" "$output/vz-ldadd-control.stdout" "$output/vz-ldadd-control.stderr"
        jq -cn --argjson code "$code" \
            --arg image "$(shasum -a 256 < "$output/vz-ldadd-direct.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/vz-ldadd-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":"--vz-ldadd-ram","уровень":1,"до":41,"после":42,
              "образSHA256":$image,"контрольSHA256":$control,"кодировка":$code}'
        ;;
    --vz-атомики-ram)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция && -n ${FUMA_A64_GRAPH_FORMS:-} ) ]] || exit 2
        build_vz
        common=(-DFUMA_VZ -DFUMA_VZ_RAM_ATOMICS -DFUMA_EXPECTED=42)
        assemble vz-ram-atomics "${common[@]}"
        assemble vz-ram-atomics-control "${common[@]}" -DFUMA_RAM_NO_MMU
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            codes=$(jq -e -L "$source_dir" -f "$source_dir/кодировать-атомики-vz.jq" "$FUMA_A64_GRAPH_FORMS")
            load_word=$(jq -er '.[0]."слово" | select(test("^[0-9a-f]{8}$"))' <<< "$codes")
            store_word=$(jq -er '.[1]."слово" | select(test("^[0-9a-f]{8}$"))' <<< "$codes")
            direct=(-DFUMA_RAM_LDAXR_WORD="0x$load_word" -DFUMA_RAM_STLXR_WORD="0x$store_word")
            assemble vz-ram-atomics-direct "${common[@]}" "${direct[@]}"
            assemble vz-ram-atomics-control-direct "${common[@]}" "${direct[@]}" -DFUMA_RAM_NO_MMU
            for image in vz-ram-atomics vz-ram-atomics-control; do
                cmp "$output/$image.Image" "$output/$image-direct.Image"
                mv "$output/$image-direct.Image" "$output/$image.Image"
            done
        fi
        for image in vz-ram-atomics vz-ram-atomics-control; do
            expect_vz_shutdown "$output/$image.Image" "$output/$image.stdout"
        done
        if [[ $# == 2 ]]; then
            jq -cn --argjson codes "$codes" \
                --arg image "$(shasum -a 256 < "$output/vz-ram-atomics.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/vz-ram-atomics-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-атомики-ram", "уровень":1, "до":41, "после":42,
                  "классИсключения":37, "словоОтказа":$codes[0]."слово",
                  "образSHA256":$image, "контрольSHA256":$control, "кодировки":$codes}'
        else
            printf 'Apple VM: LDAXR/STLXR изменили RAM с 41 на 42, без MMU подтверждён Data Abort на LDAXR\n'
        fi
        ;;
--vz-логика-simd-el0|--vz-арифметика-simd-el0|--vz-сравнения-simd-el0|--vz-сдвиги-simd-el0|--vz-произведения-simd-el0|--vz-попарные-simd-el0|--vz-перестановки-simd-el0|--vz-таблицы-simd-el0|--vz-унарные-simd-el0|--vz-ширина-simd-el0|--vz-знаковые-simd-el0|--vz-накопление-simd-el0|--vz-свёртки-simd-el0|--vz-вещественные-свёртки-simd-el0|--vz-скалярная-арифметика-fp-el0|--vz-однооперандные-fp-el0|--vz-слитая-арифметика-fp-el0|--vz-условные-fp-el0|--vz-масштабированные-fp-el0|--vz-память-simd-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        disassembly_features=+fullfp16
        stem=vz-simd-logical-el0
        source="$source_dir/проба-логики-simd-el0.S"
        options=(-DFUMA_REGISTER_EXPECTED_EC=21)
        control=FUMA_BAD_SIMD
        count=16
        cases=0
        mnemonics="and|bic|orr|orn|eor|bsl|bit|bif"
        values='{"форм":8,"шириныБайт":[8,16],"старшаяПоловина8BОбнулена":true}'
        if [[ $1 == --vz-арифметика-simd-el0 ]]; then
            stem=vz-simd-arithmetic-el0
            source="$source_dir/проба-арифметики-simd-el0.S"
            control=FUMA_BAD_SIMD_QC
            count=42
            mnemonics="add|sub|sqadd|sqsub|uqadd|uqsub"
            values='{"форм":6,"насыщениеУстанавливаетQC":true,"безНасыщенияQCСохранён":true}'
        elif [[ $1 == --vz-сравнения-simd-el0 ]]; then
            stem=vz-simd-compare-el0
            source="$source_dir/проба-сравнений-simd-el0.S"
            control=FUMA_BAD_SIMD_COMPARE
            count=66
            mnemonics="smax|smin|umax|umin|cmgt|cmge|cmhi|cmhs|cmeq|cmtst"
            values='{"форм":10,"минимумМаксимум":4,"сравнения":6,"старшаяПоловинаПриQ0Обнулена":true}'
        elif [[ $1 == --vz-сдвиги-simd-el0 ]]; then
            stem=vz-simd-shift-el0
            source="$source_dir/проба-сдвигов-simd-el0.S"
            control=FUMA_BAD_SIMD_SHIFT
            count=56
            cases=224
            mnemonics="sshl|srshl|sqshl|sqrshl|ushl|urshl|uqshl|uqrshl"
            values='{"форм":8,"случаев":224,"битовСчётчика":8,"насыщениеУстанавливаетQC":true,"безНасыщенияQCСохранён":true}'
        elif [[ $1 == --vz-произведения-simd-el0 ]]; then
            stem=vz-simd-product-el0
            source="$source_dir/проба-произведений-simd-el0.S"
            control=FUMA_BAD_SIMD_PRODUCT
            count=52
            cases=104
            mnemonics="mul|mla|mls|pmul|sabd|uabd|saba|uaba|sqdmulh|sqrdmulh"
            values='{"форм":10,"случаев":104,"накоплениеЧитаетRd":true,"насыщениеУстанавливаетQC":true}'
        elif [[ $1 == --vz-попарные-simd-el0 ]]; then
            stem=vz-simd-pair-el0
            source="$source_dir/проба-попарных-simd-el0.S"
            control=FUMA_BAD_SIMD_PAIR
            count=67
            cases=134
            mnemonics="shadd|srhadd|shsub|uhadd|urhadd|uhsub|addp|smaxp|sminp|umaxp|uminp"
            values='{"форм":11,"случаев":134,"попарныхФорм":5,"половинныхФорм":6}'
        elif [[ $1 == --vz-перестановки-simd-el0 ]]; then
            stem=vz-simd-permute-el0
            source="$source_dir/проба-перестановок-simd-el0.S"
            control=FUMA_BAD_SIMD_PERMUTE
            count=66
            mnemonics="uzp1|uzp2|trn1|trn2|zip1|zip2|ext"
            values='{"форм":7,"перестановок":42,"смещенийEXT":24}'
        elif [[ $1 == --vz-таблицы-simd-el0 ]]; then
            stem=vz-simd-table-el0
            source="$source_dir/проба-таблиц-simd-el0.S"
            control=FUMA_BAD_SIMD_TABLE
            count=16
            cases=76
            mnemonics="tbl|tbx"
            values='{"форм":8,"случаев":76,"переходЧерезV31":true,"TBXСохраняетБайты":true}'
        elif [[ $1 == --vz-унарные-simd-el0 ]]; then
            stem=vz-simd-unary-el0
            source="$source_dir/проба-унарных-simd-el0.S"
            control=FUMA_BAD_SIMD_UNARY
            count=30
            cases=60
            mnemonics="rev16|rev32|rev64|cnt|rbit|not|cls|clz|mvn"
            values='{"форм":8,"случаев":60,"FPSRСохранён":true}'
        elif [[ $1 == --vz-ширина-simd-el0 ]]; then
            stem=vz-simd-width-el0
            source="$source_dir/проба-ширины-simd-el0.S"
            control=FUMA_BAD_SIMD_WIDTH
            count=30
            cases=60
            mnemonics="(xtn|sqxtn|sqxtun|uqxtn|shll)2?"
            values='{"форм":5,"случаев":60,"половиныПоQ":true,"насыщениеУстанавливаетQC":true}'
        elif [[ $1 == --vz-знаковые-simd-el0 ]]; then
            stem=vz-simd-signed-el0
            source="$source_dir/проба-знаковых-simd-el0.S"
            control=FUMA_BAD_SIMD_SIGNED
            count=63
            cases=126
            mnemonics="abs|neg|sqabs|sqneg|cmgt|cmge|cmeq|cmle|cmlt"
            values='{"форм":9,"случаев":126,"сравненийСНулём":5,"насыщениеУстанавливаетQC":true}'
        elif [[ $1 == --vz-накопление-simd-el0 ]]; then
            stem=vz-simd-accumulate-el0
            source="$source_dir/проба-накопления-simd-el0.S"
            control=FUMA_BAD_SIMD_ACCUMULATE
            count=38
            cases=76
            mnemonics="saddlp|uaddlp|sadalp|uadalp|suqadd|usqadd"
            values='{"форм":6,"случаев":76,"попарныхФорм":4,"насыщаемыхФорм":2}'
        elif [[ $1 == --vz-свёртки-simd-el0 ]]; then
            stem=vz-simd-reduce-el0
            source="$source_dir/проба-свёрток-simd-el0.S"
            control=FUMA_BAD_SIMD_REDUCE
            count=35
            cases=70
            mnemonics="addv|saddlv|uaddlv|smaxv|sminv|umaxv|uminv"
            values='{"форм":7,"случаев":70,"расширяющихФорм":2,"скалярныйРезультат":true}'
        elif [[ $1 == --vz-вещественные-свёртки-simd-el0 ]]; then
            stem=vz-simd-fp-reduce-el0
            source="$source_dir/проба-вещественных-свёрток-simd-el0.S"
            options+=(-march=armv8.4-a+fp16)
            control=FUMA_BAD_SIMD_FP_REDUCE
            count=12
            cases=84
            mnemonics="fmaxv|fminv|fmaxnmv|fminnmv"
            values='{"форм":8,"случаев":84,"сигнальныхNaN":12,"денормалейFP16":8,"денормалейFP32":4}'
        elif [[ $1 == --vz-скалярная-арифметика-fp-el0 ]]; then
            stem=vz-scalar-binary-fp-el0
            source="$source_dir/проба-скалярной-арифметики-fp-el0.S"
            options+=(-march=armv8.4-a+fp16)
            control=FUMA_BAD_SCALAR_FP
            count=27
            cases=45
            mnemonics="fmul|fdiv|fadd|fsub|fmax|fmin|fmaxnm|fminnm|fnmul"
            values='{"форм":27,"случаев":54,"невернаяОперация":3,"делениеНаНоль":3,"сравненияNaN":12,"округление":9}'
        elif [[ $1 == --vz-однооперандные-fp-el0 ]]; then
            stem=vz-scalar-unary-fp-el0
            source="$source_dir/проба-однооперандных-fp-el0.S"
            options+=(-march=armv8.5-a+fp16)
            disassembly_features=+fullfp16,+fptoint
            control=FUMA_BAD_UNARY_FP
            count=47
            cases=47
            mnemonics="fmov|fabs|fneg|fsqrt|fcvt|frint(n|p|m|z|a|x|i|32z|32x|64z|64x)"
            values='{"форм":47,"случаев":47,"преобразованийШирины":6,"округлений":29}'
        elif [[ $1 == --vz-слитая-арифметика-fp-el0 ]]; then
            stem=vz-scalar-fused-fp-el0
            source="$source_dir/проба-слитой-fp-el0.S"
            options+=(-march=armv8.4-a+fp16)
            control=FUMA_BAD_FUSED_FP
            count=12
            cases=24
            mnemonics="fn?m(add|sub)"
            values='{"форм":12,"случаев":24,"одноОкругление":12}'
        elif [[ $1 == --vz-условные-fp-el0 ]]; then
            stem=vz-scalar-conditional-fp-el0
            source="$source_dir/проба-условных-fp-el0.S"
            options+=(-march=armv8.4-a+fp16)
            control=FUMA_BAD_CONDITIONAL_FP
            count=23
            cases=50
            mnemonics="fcmp|fcmpe|fccmp|fccmpe|fcsel"
            values='{"форм":21,"случаев":50,"всегда":2}'
        elif [[ $1 == --vz-масштабированные-fp-el0 ]]; then
            stem=vz-scalar-scaled-fp-el0
            source="$source_dir/проба-масштабированных-fp-el0.S"
            options+=(-march=armv8.4-a+fp16)
            control=FUMA_BAD_SCALED_FP
            count=48
            cases=48
            mnemonics="scvtf|ucvtf|fcvtzs|fcvtzu"
            values='{"форм":24,"случаев":48,"предельныхМасштабов":24}'
        elif [[ $1 == --vz-память-simd-el0 ]]; then
            stem=vz-simd-register-memory-el0
            source="$source_dir/проба-памяти-simd-el0.S"
            control=FUMA_BAD_SIMD_MEMORY
            count=50
            cases=50
            mnemonics="ldr|str|ldur|stur"
            values='{"форм":50,"случаев":50,"байтов":[1,2,4,8,16],"способовАдресации":5}'
        fi
        assemble_source "$stem" "$source" "${options[@]}"
        assemble_source "$stem-control" "$source" "${options[@]}" -D"$control"
        "$llvm_bin/llvm-objdump" -d --mattr="$disassembly_features" "$output/$stem.o" |
            awk -v ops="$mnemonics" -v scenario="$1" '$3 ~ ("^(" ops ")$") && $3 ~ /^(tbl|tbx)$/ && $4 ~ /^v2[.]/ {
                table = $0; sub(/^[^{]*[{]/, "", table); sub(/[}].*$/, "", table)
                length_of_table = split(table, registers, /,/)
                printf "%s %s_asimdtbl_L%d_%d %s", $2, toupper($3), length_of_table, length_of_table, $3
                for (i = 4; i <= NF; i++) {
                    gsub(/[{},]/, "", $i)
                    if ($i != "") printf " %s", $i
                }
                print ""
                next
            }
            $3 ~ ("^(" ops ")$") && $3 ~ /^(rev16|rev32|rev64|cnt|rbit|not|mvn|cls|clz)$/ && $4 ~ /^v0[.]/ {
                gsub(/,/, "", $4)
                name = ($3=="mvn" ? "NOT" : toupper($3))
                print $2, name "_asimdmisc_R", $3, $4, $5
                next
            }
            $3 ~ ("^(" ops ")$") && $3 ~ /^(xtn|sqxtn|sqxtun|uqxtn|shll)2?$/ && $4 ~ /^v0[.]/ {
                gsub(/,/, "", $4); gsub(/,/, "", $5)
                name = toupper($3); sub(/2$/, "", name)
                family = (name=="SHLL" ? "S" : "N")
                printf "%s %s_asimdmisc_%s %s %s %s", $2, name, family, $3, $4, $5
                if (name=="SHLL") printf " %s", $6
                print ""
                next
            }
            scenario=="--vz-слитая-арифметика-fp-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[hsd]0,$/ {
                family = toupper(substr($4,1,1))
                gsub(/,/, "", $4); gsub(/,/, "", $5); gsub(/,/, "", $6)
                print $2, toupper($3) "_" family "_floatdp3", $3, $4, $5, $6, $7
                next
            }
            scenario=="--vz-память-simd-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[bhsdq]0,$/ && $5 ~ /^\[x11/ {
                family=($3 ~ /ur$/ ? "unscaled" : ($5 ~ /\],$/ ? "immpost" : ($6 ~ /\]!$/ ? "immpre" : ($6 ~ /^x12/ ? "regoff" : "pos"))))
                suffix=toupper(substr($4,1,1))
                if (family=="regoff" && suffix=="B") suffix="BL"
                sub(/,$/, "", $4)
                printf "%s %s_%s_ldst_%s %s %s ", $2, toupper($3), suffix, family, $3, $4
                if ($5 ~ /\],$/) {sub(/,$/, "", $5); print $5, $6}
                else if ($5 ~ /,$/) print $5 $6
                else print $5
                next
            }
            scenario=="--vz-масштабированные-fp-el0" && $3 ~ ("^(" ops ")$") && $6 ~ /^#/ {
                gsub(/,/,"",$4); gsub(/,/,"",$5)
                a=substr($4,1,1); b=substr($5,1,1)
                a=(a=="w"?"32":(a=="x"?"64":toupper(a))); b=(b=="w"?"32":(b=="x"?"64":toupper(b)))
                print $2, toupper($3) "_" a b "_float2fix", $3, $4, $5, $6
                next
            }
            scenario=="--vz-условные-fp-el0" && $3 ~ ("^(" ops ")$") {
                suffix = toupper(substr($4,1,1))
                family = ($3=="fcsel"?"floatsel":($3 ~ /^fccmp/?"floatccmp":"floatcmp"))
                if (family=="floatcmp" && $5 ~ /^#/) suffix=suffix "Z"
                printf "%s %s_%s_%s %s", $2, toupper($3), suffix, family, $3
                for (i=4; i<=NF; i++) {
                    sub(/,$/, "", $i)
                    printf " %s", $i
                }
                print ""
                next
            }
            scenario=="--vz-однооперандные-fp-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[hsd]0,$/ && $5 ~ /^[hsd]1$/ {
                family = toupper(substr($4,1,1))
                if ($3=="fcvt") family = family toupper(substr($5,1,1))
                sub(/,$/, "", $4)
                print $2, toupper($3) "_" family "_floatdp1", $3, $4, $5
                next
            }
            scenario=="--vz-скалярная-арифметика-fp-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[hsd]0,$/ {
                family = toupper(substr($4,1,1))
                gsub(/,/, "", $4); gsub(/,/, "", $5)
                print $2, toupper($3) "_" family "_floatdp2", $3, $4, $5, $6
                next
            }
            scenario=="--vz-вещественные-свёртки-simd-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[hs]0,$/ {
                family = ($4 ~ /^h/ ? "H" : "SD")
                gsub(/,/, "", $4)
                print $2, toupper($3) "_asimdall_only_" family, $3, $4, $5
                next
            }
            scenario=="--vz-свёртки-simd-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^[bhsd]0,$/ {
                gsub(/,/, "", $4)
                print $2, toupper($3) "_asimdall_only", $3, $4, $5
                next
            }
            scenario=="--vz-накопление-simd-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^v0[.]/ {
                gsub(/,/, "", $4)
                family = ($3 ~ /lp$/ ? "P" : "R")
                print $2, toupper($3) "_asimdmisc_" family, $3, $4, $5
                next
            }
            scenario=="--vz-знаковые-simd-el0" && $3 ~ ("^(" ops ")$") && $4 ~ /^v0[.]/ {
                gsub(/,/, "", $4); gsub(/,/, "", $5)
                family = ($3 ~ /^cm/ ? "Z" : "R")
                printf "%s %s_asimdmisc_%s %s %s %s", $2, toupper($3), family, $3, $4, $5
                if (family=="Z") printf " %s", $6
                print ""
                next
            }
            $3 ~ ("^(" ops ")$") && $4 ~ /^v0[.]/ {
                gsub(/,/,"",$4); gsub(/,/,"",$5); gsub(/,/,"",$6)
                family = ($3=="ext" ? "asimdext" : ($3 ~ /^(uzp|trn|zip)/ ? "asimdperm" : "asimdsame"))
                printf "%s %s_%s_only %s %s %s %s", $2, toupper($3), family, $3, $4, $5, $6
                if ($3=="ext") printf " %s", $7
                print ""
            }' > "$output/$stem.forms"
        if (( cases > 0 )); then
            [[ $(wc -l < "$output/$stem.forms") -eq "$cases" ]]
            awk '!seen[$1]++' "$output/$stem.forms" > "$output/$stem.unique"
            mv "$output/$stem.unique" "$output/$stem.forms"
        fi
        [[ $(wc -l < "$output/$stem.forms") -eq "$count" ]]
        words=(); paths=(); graph_instructions=()
        while read -r word name instruction; do
            words+=("$word")
            paths+=("$name")
            graph_instructions+=("$instruction")
        done < "$output/$stem.forms"
        compare_graph_probe_words "$stem" "$1" "${words[@]}" < <(printf '%s\n' "${graph_instructions[@]}")
        words_json=$(jq -cn '$ARGS.positional' --args "${words[@]}")
        names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words <(printf '%s\n' "$words_json") \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        case "$1" in
            --vz-логика-simd-el0|--vz-арифметика-simd-el0|--vz-сравнения-simd-el0|--vz-ширина-simd-el0|--vz-знаковые-simd-el0|--vz-свёртки-simd-el0|--vz-накопление-simd-el0)
                expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
                ;;
            *)
                expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
                ;;
        esac
        jq -cn --arg scenario "$1" --argjson values "$values" --argjson words "$words_json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":0,"классИсключения":21,"слова":$words,
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
--vz-структурная-память-simd-el0|--vz-поэлементная-память-simd-el0|--vz-парная-память-simd-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-simd-structure-memory-el0
        single=false
        generator=случаи-структурной-памяти-simd.jq
        values='{"форм":28,"случаев":28,"способовАдресации":2}'
        if [[ $1 == --vz-поэлементная-память-simd-el0 ]]; then
            single=true
            stem=vz-simd-single-memory-el0
            values='{"форм":72,"случаев":72,"способовАдресации":2}'
        elif [[ $1 == --vz-парная-память-simd-el0 ]]; then
            stem=vz-simd-pair-memory-el0
            generator=случаи-парной-памяти-simd.jq
            values='{"форм":24,"случаев":24,"способовАдресации":4}'
        fi
        cases="$output/$stem.cases.json"
        jq -e --argjson single "$single" -f "$source_dir/$generator" "$FUMA_A64_GRAPH_FORMS" > "$cases"
        {
            sed '/^\.macro address/,$d' "$source_dir/проба-памяти-simd-el0.S"
            jq -r -f "$source_dir/проба-структурной-памяти-simd.jq" "$cases"
            sed -n '/^report:/,$p' "$source_dir/проба-памяти-simd-el0.S"
        } > "$output/$stem.S"
        if [[ "$single" == true ]]; then
            old=$(jq -er '.[] | select(.name == "ST1_asisdlso_B1_1b") | .word' "$cases")
            # Для B индекс образован Q:S:size. Сбрасываем младший бит size.
            new=$(printf '%08x' "$((16#$old ^ (1 << 10)))")
        elif [[ $1 == --vz-парная-память-simd-el0 ]]; then
            old=$(jq -er '.[] | select(.name == "STP_Q_ldstpair_pre") | .word' "$cases")
            new=$(jq -er '.[] | select(.name == "STP_Q_ldstpair_post") | .word' "$cases")
        else
            old=$(jq -er '.[] | select(.name == "ST4_asisdlsep_I4_i") | .word' "$cases")
            new=$(jq -er '.[] | select(.name == "ST1_asisdlsep_I4_i4") | .word' "$cases")
        fi
        [[ $(rg -c "^    \.inst 0x$old$" "$output/$stem.S") == 1 && "$old" != "$new" ]]
        sed "s/^    \.inst 0x$old$/    .inst 0x$new/" "$output/$stem.S" > "$output/$stem-control.S"
        assemble_source "$stem" "$output/$stem.S" -DFUMA_REGISTER_EXPECTED_EC=21
        assemble_source "$stem-control" "$output/$stem-control.S" -DFUMA_REGISTER_EXPECTED_EC=21
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk '$3 ~ /^(ld|st)([1-4]r?|n?p)$/ { print $2 }' > "$output/$stem.words"
        jq -r '.[].word' "$cases" | cmp - "$output/$stem.words"
        names_json=$(jq -c '[.[].name]' "$cases")
        words_json=$(jq -c '[.[].word]' "$cases")
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words <(printf '%s\n' "$words_json") \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --argjson values "$values" --argjson words "$words_json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":0,"классИсключения":21,"слова":$words,
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
--vz-оставшаяся-память-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-remaining-memory-el0
        source="$source_dir/проба-оставшейся-памяти-el0.S"
        options=(-march=armv8.3-a -DFUMA_PAUTH_DATA_EL0 -DFUMA_REGISTER_EXPECTED_EC=21)
        assemble_source "$stem" "$source" "${options[@]}"
        for mode in OFFSET WIDTH KEY; do
            assemble_source "$stem-$mode" "$source" "${options[@]}" -DFUMA_BAD_MEMORY_"$mode"
            cmp -s "$output/$stem.Image" "$output/$stem-$mode.Image" && exit 1
        done
        "$llvm_bin/llvm-objdump" -d --mattr=+rcpc,+pauth "$output/$stem.o" |
            awk '($3=="ldr" && $4 ~ /^[sdq]30,$/) ||
                 $3 ~ /^(prfm|prfum|ldapr|ldaprb|ldaprh|ldraa|ldrab)$/ {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.words.json"
        names_json='["LDR_S_loadlit","LDR_S_loadlit","LDR_D_loadlit","LDR_D_loadlit","LDR_Q_loadlit","LDR_Q_loadlit","PRFM_P_loadlit","PRFM_P_loadlit","LDAPRB_32L_memop","LDAPRH_32L_memop","LDAPR_32L_memop","LDAPR_64L_memop","PRFUM_P_ldst_unscaled","PRFM_P_ldst_pos","LDRAA_64_ldst_pac","LDRAA_64W_ldst_pac","LDRAB_64_ldst_pac","LDRAB_64W_ldst_pac"]'
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words "$output/$stem.words.json" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        for mode in OFFSET WIDTH KEY; do
            expect_vz_timeout "$output/$stem-$mode.Image" "$output/$stem-$mode.stdout" "$output/$stem-$mode.stderr"
        done
        jq -cn --arg scenario "$1" --slurpfile words "$output/$stem.words.json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-OFFSET.Image" | cut -d' ' -f1)" \
            --arg width "$(shasum -a 256 < "$output/$stem-WIDTH.Image" | cut -d' ' -f1)" \
            --arg key "$(shasum -a 256 < "$output/$stem-KEY.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":0,"классИсключения":21,"слова":$words[0],
              "значения":{"форм":14,"случаев":18,"литеральных":4,"RCpc":4,"PAuth":4,"предвыборкиПоБазе":2},
              "образSHA256":$image,"контрольSHA256":$control,"контрольШириныSHA256":$width,
              "контрольКлючаSHA256":$key,"подменаОтклонена":true} + $profile'
        ;;
--vz-непосредственные-simd-el0|--vz-переносы-simd-el0|--vz-разноширинная-арифметика-simd-el0|--vz-арифметика-по-элементу-simd-el0|--vz-скалярная-арифметика-по-элементу-simd-el0|--vz-fp-по-элементу-simd-el0|--vz-смешанная-арифметика-по-элементу-simd-el0|--vz-скалярные-сдвиги-simd-el0|--vz-скалярные-попарные-simd-el0|--vz-скалярное-насыщение-simd-el0|--vz-скалярный-fmov-el0|--vz-скалярный-dup-el0|--vz-скалярные-операции-fp16-el0|--vz-расширенная-векторная-арифметика-el0|--vz-алиасы-битовых-полей-el0|--vz-широкие-переносы-и-ror-el0|--vz-регистровые-сдвиги-el0|--vz-векторные-унарные-fp16-el0|--vz-векторные-двухоперандные-fp16-el0|--vz-aes-el0|--vz-расписание-sha-el0|--vz-побитовые-операции-sha3-el0|--vz-sha512-el0|--vz-раунды-sha-el0|--vz-скалярные-унарные-fp16-el0|--vz-скалярные-двухоперандные-simd-el0|--vz-скалярные-унарные-simd-el0|--vz-векторные-двухоперандные-fp32-el0|--vz-векторные-унарные-simd-el0|--vz-nzcv-el0|--vz-непосредственные-и-расширенные-псевдонимы-el0|--vz-логические-псевдонимы-el0|--vz-арифметические-псевдонимы-el0|--vz-операндные-псевдонимы-битовых-полей-el0|--vz-псевдонимы-умножения-el0|--vz-непосредственные-сдвиги-векторов-el0|--vz-скалярные-сдвиги-с-насыщением-el0|--vz-элементы-simd-с-постиндексацией-el0|--vz-структуры-simd-с-постиндексацией-el0|--vz-регистровое-смещение-байта-simd-el0|--vz-псевдонимы-барьеров-el0|--vz-условные-псевдонимы-el0|--vz-esb-и-hint-el0|--vz-отказы-sys-и-sysl-el0|--vz-wfi-el1|--vz-подсказки-pauth-el0|--vz-барьеры-и-подсказки-el0|--vz-исключения-el0|--vz-отказы-исключений-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-simd-immediate-el0
        source="$source_dir/проба-непосредственных-simd-el0.S"
        control=FUMA_BAD_SIMD_IMMEDIATE
        values='{"форм":16,"случаев":16,"битРезультата":128}'
        if [[ $1 == --vz-переносы-simd-el0 ]]; then
            stem=vz-simd-insert-el0
            source="$source_dir/проба-переносов-simd-el0.S"
            control=FUMA_BAD_SIMD_INSERT
            values='{"форм":8,"случаев":8}'
        elif [[ $1 == --vz-разноширинная-арифметика-simd-el0 ]]; then
            stem=vz-simd-diff-el0
            source="$source_dir/проба-разноширинной-арифметики-simd-el0.S"
            control=FUMA_BAD_SIMD_DIFF
            values='{"форм":26,"случаев":27,"насыщениеQC":true}'
        elif [[ $1 == --vz-арифметика-по-элементу-simd-el0 ]]; then
            stem=vz-simd-element-el0
            source="$source_dir/проба-арифметики-по-элементу-simd-el0.S"
            control=FUMA_BAD_SIMD_ELEMENT
            values='{"форм":16,"случаев":16,"дорожка":3}'
        elif [[ $1 == --vz-скалярная-арифметика-по-элементу-simd-el0 ]]; then
            stem=vz-simd-scalar-element-el0
            source="$source_dir/проба-скалярной-арифметики-по-элементу-simd-el0.S"
            control=FUMA_BAD_SIMD_SCALAR_ELEMENT
            values='{"форм":7,"случаев":8,"дорожка":3,"насыщениеQC":true}'
        elif [[ $1 == --vz-fp-по-элементу-simd-el0 ]]; then
            stem=vz-simd-fp-element-el0
            source="$source_dir/проба-fp-по-элементу-simd-el0.S"
            control=FUMA_BAD_SIMD_FP_ELEMENT
            values='{"форм":16,"случаев":24,"ширины":[16,32,64]}'
        elif [[ $1 == --vz-смешанная-арифметика-по-элементу-simd-el0 ]]; then
            stem=vz-simd-mixed-element-el0
            source="$source_dir/проба-смешанной-арифметики-по-элементу-simd-el0.S"
            control=FUMA_BAD_SIMD_MIXED_ELEMENT
            values='{"форм":7,"случаев":7,"поворот":90}'
        elif [[ $1 == --vz-скалярные-сдвиги-simd-el0 ]]; then
            stem=vz-simd-scalar-shift-el0
            source="$source_dir/проба-скалярных-сдвигов-simd-el0.S"
            control=FUMA_BAD_SIMD_SCALAR_SHIFT
            values='{"форм":11,"случаев":33,"влево":[0,7,63],"вправо":[1,7,64]}'
        elif [[ $1 == --vz-скалярные-попарные-simd-el0 ]]; then
            stem=vz-simd-scalar-pair-el0
            source="$source_dir/проба-скалярных-попарных-simd-el0.S"
            control=FUMA_BAD_SIMD_SCALAR_PAIR
            values='{"форм":11,"случаев":16,"ширины":[16,32,64]}'
        elif [[ $1 == --vz-скалярное-насыщение-simd-el0 ]]; then
            stem=vz-simd-scalar-saturation-el0
            source="$source_dir/проба-скалярного-насыщения-simd-el0.S"
            control=FUMA_BAD_SATURATION
            values='{"форм":5,"случаев":10,"насыщений":5}'
        elif [[ $1 == --vz-скалярный-fmov-el0 ]]; then
            stem=vz-simd-scalar-fmov-el0
            source="$source_dir/проба-скалярного-fmov-el0.S"
            control=FUMA_BAD_IMMEDIATE
            values='{"форм":3,"случаев":6,"ширины":[16,32,64]}'
        elif [[ $1 == --vz-скалярный-dup-el0 ]]; then
            stem=vz-simd-scalar-dup-el0
            source="$source_dir/проба-скалярного-dup-el0.S"
            control=FUMA_BAD_DUP_LANE
            values='{"форм":1,"случаев":4,"ширины":[8,16,32,64]}'
        elif [[ $1 == --vz-скалярные-операции-fp16-el0 ]]; then
            stem=vz-simd-scalar-same-fp16-el0
            source="$source_dir/проба-скалярных-операций-fp16-el0.S"
            control=FUMA_BAD_FP16_COMPARE
            values='{"форм":9,"случаев":9,"ширина":16}'
        elif [[ $1 == --vz-расширенная-векторная-арифметика-el0 ]]; then
            stem=vz-simd-vector-same2-el0
            source="$source_dir/проба-расширенной-векторной-арифметики-el0.S"
            control=FUMA_BAD_DOT_SIGN
            values='{"форм":6,"случаев":6,"битВектора":128}'
        elif [[ $1 == --vz-алиасы-битовых-полей-el0 ]]; then
            stem=vz-bitfield-aliases-el0
            source="$source_dir/проба-алиасов-битовых-полей-el0.S"
            control=FUMA_BAD_BITFIELD_SIGN
            values='{"форм":10,"случаев":10,"ширины":[32,64]}'
        elif [[ $1 == --vz-широкие-переносы-и-ror-el0 ]]; then
            stem=vz-wide-moves-and-ror-el0
            source="$source_dir/проба-широких-переносов-и-ror-el0.S"
            control=FUMA_BAD_MOVE_KEEP
            values='{"форм":8,"случаев":7,"ширины":[32,64]}'
        elif [[ $1 == --vz-регистровые-сдвиги-el0 ]]; then
            stem=vz-register-shifts-el0
            source="$source_dir/проба-регистровых-сдвигов-el0.S"
            control=FUMA_BAD_SHIFT_SIGN
            values='{"форм":8,"случаев":8,"ширины":[32,64]}'
        elif [[ $1 == --vz-векторные-унарные-fp16-el0 ]]; then
            stem=vz-vector-unary-fp16-el0
            source="$source_dir/проба-векторных-унарных-fp16-el0.S"
            control=FUMA_BAD_RECIPROCAL_FLAGS
            values='{"форм":29,"случаев":29,"битВектора":128}'
        elif [[ $1 == --vz-векторные-двухоперандные-fp16-el0 ]]; then
            stem=vz-vector-binary-fp16-el0
            source="$source_dir/проба-векторных-двухоперандных-fp16-el0.S"
            control=FUMA_BAD_FP16_BINARY
            values='{"форм":24,"случаев":24,"битВектора":128}'
        elif [[ $1 == --vz-aes-el0 ]]; then
            stem=vz-aes-el0
            source="$source_dir/проба-aes-el0.S"
            control=FUMA_BAD_AES_DIRECTION
            values='{"форм":4,"случаев":4,"битВектора":128}'
        elif [[ $1 == --vz-расписание-sha-el0 ]]; then
            stem=vz-sha-schedule-el0
            source="$source_dir/проба-расписания-sha-el0.S"
            control=FUMA_BAD_SHA_SCHEDULE
            values='{"форм":3,"случаев":3,"битВектора":128}'
        elif [[ $1 == --vz-побитовые-операции-sha3-el0 ]]; then
            stem=vz-sha3-bits-el0
            source="$source_dir/проба-побитовых-операций-sha3-el0.S"
            control=FUMA_BAD_XAR_ROTATION
            values='{"форм":4,"случаев":4,"битВектора":128}'
        elif [[ $1 == --vz-sha512-el0 ]]; then
            stem=vz-sha512-el0
            source="$source_dir/проба-sha512-el0.S"
            control=FUMA_BAD_SHA512_HALF
            values='{"форм":4,"случаев":4,"битВектора":128}'
        elif [[ $1 == --vz-раунды-sha-el0 ]]; then
            stem=vz-sha-rounds-el0
            source="$source_dir/проба-раундов-sha-el0.S"
            control=FUMA_BAD_SHA_ROUND
            values='{"форм":7,"случаев":7,"битВектора":128}'
        elif [[ $1 == --vz-скалярные-унарные-fp16-el0 ]]; then
            stem=vz-scalar-unary-fp16-el0
            source="$source_dir/проба-скалярных-унарных-fp16-el0.S"
            control=FUMA_BAD_RECIPROCAL_EXPONENT
            values='{"форм":20,"случаев":20,"ширина":16}'
        elif [[ $1 == --vz-скалярные-двухоперандные-simd-el0 ]]; then
            stem=vz-scalar-binary-simd-el0
            source="$source_dir/проба-скалярных-двухоперандных-simd-el0.S"
            control=FUMA_BAD_FP_COMPARE
            values='{"форм":31,"случаев":46,"кодировок":40}'
        elif [[ $1 == --vz-скалярные-унарные-simd-el0 ]]; then
            stem=vz-scalar-unary-simd-el0
            source="$source_dir/проба-скалярных-унарных-simd-el0.S"
            control=FUMA_BAD_ROUND_TO_ODD
            values='{"форм":35,"случаев":35}'
        elif [[ $1 == --vz-отказы-исключений-el0 ]]; then
            stem=vz-exception-rejections-el0
            source="$source_dir/проба-отказов-исключений-el0.S"
            control=FUMA_BAD_CLASS
            values='{"форм":6,"случаев":6}'
        elif [[ $1 == --vz-исключения-el0 ]]; then
            stem=vz-exceptions-el0
            source="$source_dir/проба-исключений-el0.S"
            control=FUMA_BAD_SYNDROME
            values='{"форм":3,"случаев":3}'
        elif [[ $1 == --vz-барьеры-и-подсказки-el0 ]]; then
            stem=vz-barriers-and-hints-el0
            source="$source_dir/проба-барьеров-и-подсказок-el0.S"
            control=FUMA_BAD_BARRIER_VALUE
            values='{"форм":10,"случаев":1,"значениеПамяти":42}'
        elif [[ $1 == --vz-подсказки-pauth-el0 ]]; then
            stem=vz-pauth-hints-el0
            source="$source_dir/проба-подсказок-pauth-el0.S"
            control=FUMA_BAD_AUTH
            values='{"форм":13,"случаев":7}'
        elif [[ $1 == --vz-wfi-el1 ]]; then
            stem=vz-wfi-el1
            source="$source_dir/проба-wfi-el1.S"
            control=FUMA_BAD_WFI
            values='{"форм":1,"случаев":1,"irq":27,"возвратПослеWFI":true}'
        elif [[ $1 == --vz-esb-и-hint-el0 || $1 == --vz-отказы-sys-и-sysl-el0 ]]; then
            stem=vz-system-hints-el0
            source="$source_dir/проба-системных-слов-и-подсказок-el0.S"
            control=FUMA_BAD_CLASS
            values='{"форм":2,"случаев":2}'
        elif [[ $1 == --vz-условные-псевдонимы-el0 ]]; then
            stem=vz-condsel-aliases-el0
            source="$source_dir/проба-условных-псевдонимов-el0.S"
            control=FUMA_BAD_CONDSEL
            values='{"форм":10,"случаев":20}'
        elif [[ $1 == --vz-псевдонимы-барьеров-el0 ]]; then
            stem=vz-barrier-aliases-el0
            source="$source_dir/проба-псевдонимов-барьеров-el0.S"
            control=FUMA_BAD_BARRIER_ALIAS
            values='{"форм":2,"случаев":2,"чтения":[42,77]}'
        elif [[ $1 == --vz-регистровое-смещение-байта-simd-el0 ]]; then
            stem=vz-simd-byte-regoff-el0
            source="$source_dir/проба-байтовой-памяти-simd-el0.S"
            control=FUMA_BAD_REGOFF
            values='{"форм":3,"случаев":1,"байтЗагрузки":68,"словоПослеЗаписи":"8877a55544332211"}'
        elif [[ $1 == --vz-структуры-simd-с-постиндексацией-el0 ]]; then
            stem=vz-simd-structures-post-el0
            source="$source_dir/проба-структур-simd-с-постиндексацией-el0.S"
            control=FUMA_BAD_STRUCTURE_STEP
            values='{"форм":14,"случаев":14}'
        elif [[ $1 == --vz-элементы-simd-с-постиндексацией-el0 ]]; then
            stem=vz-simd-lane-post-el0
            source="$source_dir/проба-элементов-simd-с-постиндексацией-el0.S"
            control=FUMA_BAD_POST_INDEX
            values='{"форм":72,"случаев":72,"непосредственных":36,"регистровых":36,"добавкаШага":16}'
        elif [[ $1 == --vz-скалярные-сдвиги-с-насыщением-el0 ]]; then
            stem=vz-scalar-saturating-shifts-el0
            source="$source_dir/проба-скалярных-сдвигов-с-насыщением-el0.S"
            control=FUMA_BAD_ROUND_SHIFT
            values='{"форм":13,"случаев":13,"проверкаFPSR":true}'
        elif [[ $1 == --vz-непосредственные-сдвиги-векторов-el0 ]]; then
            stem=vz-vector-immediate-shifts-el0
            source="$source_dir/проба-непосредственных-сдвигов-векторов-el0.S"
            control=FUMA_BAD_VECTOR_SHIFT_ROUND
            values='{"форм":28,"случаев":30,"проверкаFPSR":true}'
        elif [[ $1 == --vz-непосредственные-и-расширенные-псевдонимы-el0 ]]; then
            stem=vz-addsub-aliases-el0
            source="$source_dir/проба-непосредственных-и-расширенных-псевдонимов-el0.S"
            control=FUMA_BAD_STACK_ALIAS
            values='{"форм":10,"случаев":10,"проверкаNZCV":true}'
        elif [[ $1 == --vz-логические-псевдонимы-el0 ]]; then
            stem=vz-logical-aliases-el0
            source="$source_dir/проба-логических-псевдонимов-el0.S"
            control=FUMA_BAD_LOGICAL_ALIAS
            values='{"форм":10,"случаев":10,"проверкаNZCV":true}'
        elif [[ $1 == --vz-арифметические-псевдонимы-el0 ]]; then
            stem=vz-integer-aliases-el0
            source="$source_dir/проба-арифметических-псевдонимов-el0.S"
            control=FUMA_BAD_SHIFT_NEG
            values='{"форм":12,"случаев":12,"проверкаNZCV":true}'
        elif [[ $1 == --vz-операндные-псевдонимы-битовых-полей-el0 ]]; then
            stem=vz-operand-bitfield-aliases-el0
            source="$source_dir/проба-операндных-псевдонимов-битовых-полей-el0.S"
            control=FUMA_BAD_BITFIELD_EXTENSION
            values='{"форм":15,"случаев":15}'
        elif [[ $1 == --vz-псевдонимы-умножения-el0 ]]; then
            stem=vz-mul-aliases-el0
            source="$source_dir/проба-псевдонимов-умножения-el0.S"
            control=FUMA_BAD_MUL_ALIAS
            values='{"форм":8,"случаев":8}'
        elif [[ $1 == --vz-nzcv-el0 ]]; then
            stem=vz-nzcv-el0
            source="$source_dir/проба-nzcv-el0.S"
            control=FUMA_BAD_XAFLAG
            values='{"форм":3,"случаев":48}'
        elif [[ $1 == --vz-векторные-унарные-simd-el0 ]]; then
            stem=vz-vector-unary-simd-el0
            source="$source_dir/проба-векторных-унарных-simd-el0.S"
            control=FUMA_BAD_VECTOR_ROUNDING
            values='{"форм":39,"случаев":39}'
        elif [[ $1 == --vz-векторные-двухоперандные-fp32-el0 ]]; then
            stem=vz-vector-binary-fp32-el0
            source="$source_dir/проба-векторных-двухоперандных-fp32-el0.S"
            control=FUMA_BAD_FML_HALF
            values='{"форм":29,"случаев":29,"битВектора":128}'
        fi
        assemble_source "$stem" "$source" -DFUMA_REGISTER_EXPECTED_EC=21
        assemble_source "$stem-control" "$source" -DFUMA_REGISTER_EXPECTED_EC=21 -D"$control"
        features=+fullfp16,+rdm,+dotprod,+complxnum,+fp16fml,+aes,+sha2,+sha3
        if [[ $1 == --vz-векторные-унарные-simd-el0 || $1 == --vz-nzcv-el0 || $1 == --vz-барьеры-и-подсказки-el0 ]]; then
            features+=,+v8.5a
        fi
        "$llvm_bin/llvm-objdump" -d --mattr="$features" --disassembler-options=no-aliases "$output/$stem.o" |
            awk -v scenario="$1" -v elementops='smlal|sqdmlal|smlsl|sqdmlsl|mul|smull|sqdmull|sqdmulh|sqrdmulh|mla|umlal|mls|umlsl|umull|sqrdmlah|sqrdmlsh' -v diffops='saddl|saddw|ssubl|ssubw|addhn|sabal|subhn|sabdl|smlal|sqdmlal|smlsl|sqdmlsl|smull|sqdmull|pmull|uaddl|uaddw|usubl|usubw|raddhn|uabal|rsubhn|uabdl|umlal|umlsl|umull' 'scenario=="--vz-переносы-simd-el0" {
                if ($3 ~ /^(dup|ins|smov|umov)$/ && ($4 ~ /^v30[.]/ || $4 ~ /^[xw]30,$/)) print $2; next
            } scenario=="--vz-разноширинная-арифметика-simd-el0" {
                if ($3 ~ ("^(" diffops ")$") && $4 ~ /^v30[.]/ && !seen[$2]++) print $2; next
            } scenario=="--vz-арифметика-по-элементу-simd-el0" {
                if ($3 ~ ("^(" elementops ")$") && $4 ~ /^v30[.]/) print $2; next
            } scenario=="--vz-скалярная-арифметика-по-элементу-simd-el0" {
                if ($3 ~ ("^(" elementops ")$") && $4 ~ /^[hs]30,$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-fp-по-элементу-simd-el0" {
                if ($3 ~ /^(fmla|fmls|fmul|fmulx)$/ && ($4 ~ /^v30[.]/ || $4 ~ /^[hsd]30,$/)) print $2; next
            } scenario=="--vz-смешанная-арифметика-по-элементу-simd-el0" {
                if ($3 ~ /^(sdot|udot|fmlal|fmlsl|fmlal2|fmlsl2|fcmla)$/ && $4 ~ /^v30[.]/) print $2; next
            } scenario=="--vz-скалярные-сдвиги-simd-el0" {
                if ($3 ~ /^(sshr|ssra|srshr|srsra|shl|ushr|usra|urshr|ursra|sri|sli)$/ && $4=="d30,") print $2; next
            } scenario=="--vz-скалярные-попарные-simd-el0" {
                if ($3 ~ /^(addp|faddp|fmaxnmp|fmaxp|fminnmp|fminp)$/ && $4 ~ /^[hsd]30,$/) print $2; next
            } scenario=="--vz-скалярное-насыщение-simd-el0" {
                if ($3 ~ /^(sqdmlal|sqdmlsl|sqdmull|sqrdmlah|sqrdmlsh)$/ && $4 ~ /^[hs]30,$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-скалярный-fmov-el0" {
                if ($3 == "fmov" && $4 ~ /^[hsd]30,$/ && $5 ~ /^#/) print $2; next
            } scenario=="--vz-скалярный-dup-el0" {
                if ($3 ~ /^(dup|mov)$/ && $4 ~ /^[bhsd]30,$/ && $5 ~ /^v29[.]/) print $2; next
            } scenario=="--vz-скалярные-операции-fp16-el0" {
                if ($3 ~ /^(fmulx|fcmeq|frecps|frsqrts|fcmge|facge|fabd|fcmgt|facgt)$/ && $4=="h30,") print $2; next
            } scenario=="--vz-расширенная-векторная-арифметика-el0" {
                if ($3 ~ /^(sdot|udot|sqrdmlah|sqrdmlsh|fcmla|fcadd)$/ && $4 ~ /^v30[.]/) print $2; next
            } scenario=="--vz-алиасы-битовых-полей-el0" {
                if ($3 ~ /^(sbfm|bfm|ubfm|sbfiz|sbfx|bfxil|ubfiz|ubfx)$/ && $4 ~ /^[wx]30,$/) print $2; next
            } scenario=="--vz-широкие-переносы-и-ror-el0" {
                if ($3 ~ /^(extr|ror|movn|movz|movk|mov)$/ && $4 ~ /^[wx]30,$/) print $2; next
            } scenario=="--vz-регистровые-сдвиги-el0" {
                if ($3 ~ /^(lslv?|lsrv?|asrv?|rorv?)$/ && $4 ~ /^[wx]30,$/) print $2; next
            } scenario=="--vz-векторные-унарные-fp16-el0" {
                if ($3 ~ /^(frint[nmpzaxi]|fcvt[nmapz][su]|[su]cvtf|fcmgt|fcmeq|fcmlt|fcmge|fcmle|fabs|fneg|frecpe|frsqrte|fsqrt)$/ && $4=="v30.8h,") print $2; next
            } scenario=="--vz-векторные-двухоперандные-fp16-el0" {
                if ($3 ~ /^f/ && $4=="v30.8h,") print $2; next
            } scenario=="--vz-aes-el0" {
                if ($3 ~ /^(aese|aesd|aesmc|aesimc)$/ && $4=="v30.16b,") print $2; next
            } scenario=="--vz-расписание-sha-el0" {
                if ($3 ~ /^(sha1h|sha1su1|sha256su0)$/ && $4 ~ /^(s30,|v30[.])/) print $2; next
            } scenario=="--vz-побитовые-операции-sha3-el0" {
                if ($3 ~ /^(eor3|bcax|rax1|xar)$/ && $4 ~ /^v30[.]/) print $2; next
            } scenario=="--vz-sha512-el0" {
                if ($3 ~ /^(sha512h|sha512h2|sha512su0|sha512su1)$/ && $4 ~ /^(q30,|v30[.])/) print $2; next
            } scenario=="--vz-раунды-sha-el0" {
                if ($3 ~ /^(sha1c|sha1p|sha1m|sha1su0|sha256h|sha256h2|sha256su1)$/ && $4 ~ /^(q30,|v30[.])/) print $2; next
            } scenario=="--vz-скалярные-унарные-fp16-el0" {
                if ($3 ~ /^(fcvt[nmapz][su]|[su]cvtf|fcmgt|fcmeq|fcmlt|fcmge|fcmle|frecpe|frecpx|frsqrte)$/ && $4=="h30,") print $2; next
            } scenario=="--vz-скалярные-двухоперандные-simd-el0" {
                if ($3 ~ /^(cmgt|cmge|cmhi|cmhs|cmeq|cmtst|add|sub|[su]q?r?shl|sqadd|sqsub|uqadd|uqsub|sqdmulh|sqrdmulh|fmulx|fcmeq|frecps|frsqrts|fcmge|facge|fabd|fcmgt|facgt)$/ && $4 ~ /^[hsd]30,$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-скалярные-унарные-simd-el0" {
                if ($3 ~ /^(suqadd|sqabs|cmgt|cmeq|cmlt|abs|sqxtn|usqadd|sqneg|cmge|cmle|neg|sqxtun|uqxtn|fcvt[nmapz][su]|[su]cvtf|fcmgt|fcmeq|fcmlt|fcmge|fcmle|frecpe|frecpx|frsqrte|fcvtxn)$/ && $4 ~ /^[ds]30,$/) print $2; next
            } scenario=="--vz-отказы-исключений-el0" {
                if ($2 ~ /^d(4000a2[23]|4400a20|4a00a2[123])$/) print $2; next
            } scenario=="--vz-исключения-el0" {
                if ($3 ~ /^(brk|udf|svc)$/) print $2; next
            } scenario=="--vz-барьеры-и-подсказки-el0" {
                if ($0 ~ /<first_access>:/) control_sequence = 1
                if ($0 ~ /<report>:/) control_sequence = 0
                if (control_sequence && ($3 ~ /^(nop|yield|sev|sevl|wfe|dmb|dsb|isb|sb|csdb)$/ || ($3 == "hint" && $2 ~ /^d503(201f|203f|209f|20bf|205f|229f)$/))) print $2
                next
            } scenario=="--vz-подсказки-pauth-el0" {
                if ($2 ~ /^d503(211f|219f|215f|21df|231f|239f|235f|23df|233f|23bf|237f|23ff|20ff)$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-wfi-el1" {
                if ($2 == "d503207f") print $2; next
            } scenario=="--vz-esb-и-hint-el0" {
                if ($2 ~ /^d503(221f|2fff)$/) print $2; next
            } scenario=="--vz-отказы-sys-и-sysl-el0" {
                if ($2 ~ /^(d508001f|d5280009)$/) print $2; next
            } scenario=="--vz-условные-псевдонимы-el0" {
                if ($3 ~ /^(csinc|csinv|csneg)$/ && $4 ~ /^[wx]30,$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-псевдонимы-барьеров-el0" {
                if ($2 ~ /^d503(309f|349f)$/) print $2; next
            } scenario=="--vz-регистровое-смещение-байта-simd-el0" {
                if (($3 ~ /^(ldr|str)$/ && $4=="b30,") || $3=="prfm") print $2; next
            } scenario=="--vz-структуры-simd-с-постиндексацией-el0" {
                if ($3 ~ /^(st[1-4]|ld[1-4])$/) print $2; next
            } scenario=="--vz-элементы-simd-с-постиндексацией-el0" {
                if ($3 ~ /^(st[1-4]|ld[1-4]r?)$/) print $2; next
            } scenario=="--vz-скалярные-сдвиги-с-насыщением-el0" {
                if ($3 ~ /^(sqshl|sqr?shrn|[su]cvtf|fcvtz[su]|sqshlu|uqshl|sqr?shrun|uqr?shrn)$/ && $4 ~ /^[ds]30,$/) print $2; next
            } scenario=="--vz-непосредственные-сдвиги-векторов-el0" {
                if ($3 ~ /^(sshr|ssra|srshr|srsra|shl|sqshl|s?q?r?shrn|[su]shll|[su]xtl|[su]cvtf|fcvtz[su]|ushr|usra|urshr|ursra|sri|sli|sqshlu|uqshl|sqr?shrun|uqr?shrn)$/ && $4 ~ /^v30[.]/) print $2; next
            } scenario=="--vz-непосредственные-и-расширенные-псевдонимы-el0" {
                if (($3=="add" && $4 ~ /^[wx]2,$/ && $5 ~ /^w?sp,$/) ||
                    ($3 ~ /^(adds|subs)$/ && $5 ~ /^[wx]0,$/ &&
                     ($7=="sxtb" || ($3=="adds" && $6=="#0x3") || ($3=="subs" && $6=="#0x9")))) print $2; next
            } scenario=="--vz-логические-псевдонимы-el0" {
                if (($3 ~ /^(mov|orr|orn)$/ && $4 ~ /^[wx]2,$/) || ($3 == "ands" && $5 ~ /^[wx]1,$/)) print $2; next
            } scenario=="--vz-арифметические-псевдонимы-el0" {
                if (($3 ~ /^(adds|subs|sub)$/ && $7=="lsl" && $8=="#1") || $3 ~ /^(sbc|sbcs)$/) print $2; next
            } scenario=="--vz-операндные-псевдонимы-битовых-полей-el0" {
                if ($3 ~ /^(sxtb|sxth|sxtw|asr|bfi|uxtb|uxth|lsr|lsl)$/ && $4 ~ /^[wx]30,$/) print $2; next
            } scenario=="--vz-псевдонимы-умножения-el0" {
                if ($3 ~ /^(madd|msub|smaddl|smsubl|umaddl|umsubl)$/ && $4 ~ /^[wx]2,$/) print $2; next
            } scenario=="--vz-nzcv-el0" {
                if ($3 ~ /^(cfinv|axflag|xaflag)$/ && !seen[$2]++) print $2; next
            } scenario=="--vz-векторные-унарные-simd-el0" {
                if ($3 ~ /^(frint[nmpzaxi]|frint(32|64)[xz]|fcvt[nmapz][su]|[su]cvtf|fcm(gt|eq|lt|ge|le)|fabs|fneg|fsqrt|[uf]recpe|[uf]rsqrte|not|fcvtn|fcvtxn|fcvtl)$/ && $4 ~ /^v(29|30)[.]/) print $2; next
            } scenario=="--vz-векторные-двухоперандные-fp32-el0" {
                if (($3 ~ /^f/ && $4=="v30.4s,") || ($3 ~ /^(orr|mov)$/ && $4=="v30.16b," && $5 ~ /^v29[.]/)) print $2; next
            } $3 ~ /^(movi|orr|fmov|mvni|bic)$/ && ($4 ~ /^d30,$/ || ($4 ~ /^v30[.]/ && $5 !~ /^#0xff$/ && $5 !~ /^#0x1$/ && $5 !~ /^#0x0$/)) {print $2}' |
            jq -Rn '[inputs]' > "$output/$stem.words.json"
        names_json='["MOVI_asimdimm_L_sl","ORR_asimdimm_L_sl","MOVI_asimdimm_L_hl","ORR_asimdimm_L_hl","MOVI_asimdimm_M_sm","MOVI_asimdimm_N_b","FMOV_asimdimm_S_s","FMOV_asimdimm_H_h","MVNI_asimdimm_L_sl","BIC_asimdimm_L_sl","MVNI_asimdimm_L_hl","BIC_asimdimm_L_hl","MVNI_asimdimm_M_sm","MOVI_asimdimm_D_ds","MOVI_asimdimm_D2_d","FMOV_asimdimm_D2_d"]'
        if [[ $1 == --vz-переносы-simd-el0 ]]; then
            names_json='["DUP_asimdins_DV_v","DUP_asimdins_DR_r","SMOV_asimdins_W_w","UMOV_asimdins_W_w","INS_asimdins_IR_r","SMOV_asimdins_X_x","UMOV_asimdins_X_x","INS_asimdins_IV_v"]'
        elif [[ $1 == --vz-разноширинная-арифметика-simd-el0 ]]; then
            names_json='["SADDL_asimddiff_L","SADDW_asimddiff_W","SSUBL_asimddiff_L","SSUBW_asimddiff_W","ADDHN_asimddiff_N","SABAL_asimddiff_L","SUBHN_asimddiff_N","SABDL_asimddiff_L","SMLAL_asimddiff_L","SQDMLAL_asimddiff_L","SMLSL_asimddiff_L","SQDMLSL_asimddiff_L","SMULL_asimddiff_L","SQDMULL_asimddiff_L","PMULL_asimddiff_L","UADDL_asimddiff_L","UADDW_asimddiff_W","USUBL_asimddiff_L","USUBW_asimddiff_W","RADDHN_asimddiff_N","UABAL_asimddiff_L","RSUBHN_asimddiff_N","UABDL_asimddiff_L","UMLAL_asimddiff_L","UMLSL_asimddiff_L","UMULL_asimddiff_L"]'
        elif [[ $1 == --vz-арифметика-по-элементу-simd-el0 ]]; then
            names_json='["SMLAL_asimdelem_L","SQDMLAL_asimdelem_L","SMLSL_asimdelem_L","SQDMLSL_asimdelem_L","MUL_asimdelem_R","SMULL_asimdelem_L","SQDMULL_asimdelem_L","SQDMULH_asimdelem_R","SQRDMULH_asimdelem_R","MLA_asimdelem_R","UMLAL_asimdelem_L","MLS_asimdelem_R","UMLSL_asimdelem_L","UMULL_asimdelem_L","SQRDMLAH_asimdelem_R","SQRDMLSH_asimdelem_R"]'
        elif [[ $1 == --vz-скалярная-арифметика-по-элементу-simd-el0 ]]; then
            names_json='["SQDMLAL_asisdelem_L","SQDMLSL_asisdelem_L","SQDMULL_asisdelem_L","SQDMULH_asisdelem_R","SQRDMULH_asisdelem_R","SQRDMLAH_asisdelem_R","SQRDMLSH_asisdelem_R"]'
        elif [[ $1 == --vz-fp-по-элементу-simd-el0 ]]; then
            names_json='["FMLA_asisdelem_RH_H","FMLS_asisdelem_RH_H","FMUL_asisdelem_RH_H","FMLA_asisdelem_R_SD","FMLA_asisdelem_R_SD","FMLS_asisdelem_R_SD","FMLS_asisdelem_R_SD","FMUL_asisdelem_R_SD","FMUL_asisdelem_R_SD","FMULX_asisdelem_RH_H","FMULX_asisdelem_R_SD","FMULX_asisdelem_R_SD","FMLA_asimdelem_RH_H","FMLS_asimdelem_RH_H","FMUL_asimdelem_RH_H","FMLA_asimdelem_R_SD","FMLA_asimdelem_R_SD","FMLS_asimdelem_R_SD","FMLS_asimdelem_R_SD","FMUL_asimdelem_R_SD","FMUL_asimdelem_R_SD","FMULX_asimdelem_RH_H","FMULX_asimdelem_R_SD","FMULX_asimdelem_R_SD"]'
        elif [[ $1 == --vz-смешанная-арифметика-по-элементу-simd-el0 ]]; then
            names_json='["SDOT_asimdelem_D","FMLAL_asimdelem_LH","FMLSL_asimdelem_LH","UDOT_asimdelem_D","FCMLA_advsimd_elt","FMLAL2_asimdelem_LH","FMLSL2_asimdelem_LH"]'
        elif [[ $1 == --vz-скалярные-сдвиги-simd-el0 ]]; then
            names_json='["SSHR_asisdshf_R","SSHR_asisdshf_R","SSHR_asisdshf_R","SSRA_asisdshf_R","SSRA_asisdshf_R","SSRA_asisdshf_R","SRSHR_asisdshf_R","SRSHR_asisdshf_R","SRSHR_asisdshf_R","SRSRA_asisdshf_R","SRSRA_asisdshf_R","SRSRA_asisdshf_R","SHL_asisdshf_R","SHL_asisdshf_R","SHL_asisdshf_R","USHR_asisdshf_R","USHR_asisdshf_R","USHR_asisdshf_R","USRA_asisdshf_R","USRA_asisdshf_R","USRA_asisdshf_R","URSHR_asisdshf_R","URSHR_asisdshf_R","URSHR_asisdshf_R","URSRA_asisdshf_R","URSRA_asisdshf_R","URSRA_asisdshf_R","SRI_asisdshf_R","SRI_asisdshf_R","SRI_asisdshf_R","SLI_asisdshf_R","SLI_asisdshf_R","SLI_asisdshf_R"]'
        elif [[ $1 == --vz-скалярные-попарные-simd-el0 ]]; then
            names_json='["ADDP_asisdpair_only","FMAXNMP_asisdpair_only_H","FADDP_asisdpair_only_H","FMAXP_asisdpair_only_H","FMINNMP_asisdpair_only_H","FMINP_asisdpair_only_H","FMAXNMP_asisdpair_only_SD","FMAXNMP_asisdpair_only_SD","FADDP_asisdpair_only_SD","FADDP_asisdpair_only_SD","FMAXP_asisdpair_only_SD","FMAXP_asisdpair_only_SD","FMINNMP_asisdpair_only_SD","FMINNMP_asisdpair_only_SD","FMINP_asisdpair_only_SD","FMINP_asisdpair_only_SD"]'
        elif [[ $1 == --vz-скалярное-насыщение-simd-el0 ]]; then
            names_json='["SQDMLAL_asisddiff_only","SQDMLSL_asisddiff_only","SQDMULL_asisddiff_only","SQRDMLAH_asisdsame2_only","SQRDMLSH_asisdsame2_only"]'
        elif [[ $1 == --vz-скалярный-fmov-el0 ]]; then
            names_json='["FMOV_H_floatimm","FMOV_H_floatimm","FMOV_S_floatimm","FMOV_S_floatimm","FMOV_D_floatimm","FMOV_D_floatimm"]'
        elif [[ $1 == --vz-скалярный-dup-el0 ]]; then
            names_json='["DUP_asisdone_only","DUP_asisdone_only","DUP_asisdone_only","DUP_asisdone_only"]'
        elif [[ $1 == --vz-скалярные-операции-fp16-el0 ]]; then
            names_json='["FMULX_asisdsamefp16_only","FCMEQ_asisdsamefp16_only","FRECPS_asisdsamefp16_only","FRSQRTS_asisdsamefp16_only","FCMGE_asisdsamefp16_only","FACGE_asisdsamefp16_only","FABD_asisdsamefp16_only","FCMGT_asisdsamefp16_only","FACGT_asisdsamefp16_only"]'
        elif [[ $1 == --vz-расширенная-векторная-арифметика-el0 ]]; then
            names_json='["SDOT_asimdsame2_D","UDOT_asimdsame2_D","SQRDMLAH_asimdsame2_only","SQRDMLSH_asimdsame2_only","FCMLA_asimdsame2_C","FCADD_asimdsame2_C"]'
        elif [[ $1 == --vz-алиасы-битовых-полей-el0 ]]; then
            names_json='["SBFM_32M_bitfield","SBFM_32M_bitfield","BFM_32M_bitfield","UBFM_32M_bitfield","UBFM_32M_bitfield","SBFM_64M_bitfield","SBFM_64M_bitfield","BFM_64M_bitfield","UBFM_64M_bitfield","UBFM_64M_bitfield"]'
        elif [[ $1 == --vz-широкие-переносы-и-ror-el0 ]]; then
            names_json='["EXTR_32_extract","EXTR_64_extract","MOVN_32_movewide","MOVZ_32_movewide","MOVN_64_movewide","MOVZ_64_movewide","MOVK_64_movewide"]'
        elif [[ $1 == --vz-регистровые-сдвиги-el0 ]]; then
            names_json='["LSLV_32_dp_2src","LSRV_32_dp_2src","ASRV_32_dp_2src","RORV_32_dp_2src","LSLV_64_dp_2src","LSRV_64_dp_2src","ASRV_64_dp_2src","RORV_64_dp_2src"]'
        elif [[ $1 == --vz-векторные-унарные-fp16-el0 ]]; then
            names_json='["FRINTN_asimdmiscfp16_R","FRINTM_asimdmiscfp16_R","FRINTP_asimdmiscfp16_R","FRINTZ_asimdmiscfp16_R","FRINTA_asimdmiscfp16_R","FRINTX_asimdmiscfp16_R","FRINTI_asimdmiscfp16_R","FCVTNS_asimdmiscfp16_R","FCVTMS_asimdmiscfp16_R","FCVTAS_asimdmiscfp16_R","FCVTPS_asimdmiscfp16_R","FCVTZS_asimdmiscfp16_R","FCVTNU_asimdmiscfp16_R","FCVTMU_asimdmiscfp16_R","FCVTAU_asimdmiscfp16_R","FCVTPU_asimdmiscfp16_R","FCVTZU_asimdmiscfp16_R","SCVTF_asimdmiscfp16_R","UCVTF_asimdmiscfp16_R","FCMGT_asimdmiscfp16_FZ","FCMEQ_asimdmiscfp16_FZ","FCMLT_asimdmiscfp16_FZ","FCMGE_asimdmiscfp16_FZ","FCMLE_asimdmiscfp16_FZ","FABS_asimdmiscfp16_R","FNEG_asimdmiscfp16_R","FRECPE_asimdmiscfp16_R","FRSQRTE_asimdmiscfp16_R","FSQRT_asimdmiscfp16_R"]'
        elif [[ $1 == --vz-векторные-двухоперандные-fp16-el0 ]]; then
            names_json='["FMAXNM_asimdsamefp16_only","FMLA_asimdsamefp16_only","FADD_asimdsamefp16_only","FMULX_asimdsamefp16_only","FCMEQ_asimdsamefp16_only","FMAX_asimdsamefp16_only","FRECPS_asimdsamefp16_only","FMINNM_asimdsamefp16_only","FMLS_asimdsamefp16_only","FSUB_asimdsamefp16_only","FMIN_asimdsamefp16_only","FRSQRTS_asimdsamefp16_only","FMAXNMP_asimdsamefp16_only","FADDP_asimdsamefp16_only","FMUL_asimdsamefp16_only","FCMGE_asimdsamefp16_only","FACGE_asimdsamefp16_only","FMAXP_asimdsamefp16_only","FDIV_asimdsamefp16_only","FMINNMP_asimdsamefp16_only","FABD_asimdsamefp16_only","FCMGT_asimdsamefp16_only","FACGT_asimdsamefp16_only","FMINP_asimdsamefp16_only"]'
        elif [[ $1 == --vz-aes-el0 ]]; then
            names_json='["AESE_B_cryptoaes","AESD_B_cryptoaes","AESMC_B_cryptoaes","AESIMC_B_cryptoaes"]'
        elif [[ $1 == --vz-расписание-sha-el0 ]]; then
            names_json='["SHA1H_SS_cryptosha2","SHA1SU1_VV_cryptosha2","SHA256SU0_VV_cryptosha2"]'
        elif [[ $1 == --vz-побитовые-операции-sha3-el0 ]]; then
            names_json='["EOR3_VVV16_crypto4","BCAX_VVV16_crypto4","RAX1_VVV2_cryptosha512_3","XAR_VVV2_crypto3_imm6"]'
        elif [[ $1 == --vz-sha512-el0 ]]; then
            names_json='["SHA512H_QQV_cryptosha512_3","SHA512H2_QQV_cryptosha512_3","SHA512SU0_VV2_cryptosha512_2","SHA512SU1_VVV2_cryptosha512_3"]'
        elif [[ $1 == --vz-раунды-sha-el0 ]]; then
            names_json='["SHA1C_QSV_cryptosha3","SHA1P_QSV_cryptosha3","SHA1M_QSV_cryptosha3","SHA1SU0_VVV_cryptosha3","SHA256H_QQV_cryptosha3","SHA256H2_QQV_cryptosha3","SHA256SU1_VVV_cryptosha3"]'
        elif [[ $1 == --vz-скалярные-унарные-fp16-el0 ]]; then
            names_json='["FCVTNS_asisdmiscfp16_R","FCVTMS_asisdmiscfp16_R","FCVTAS_asisdmiscfp16_R","SCVTF_asisdmiscfp16_R","FCMGT_asisdmiscfp16_FZ","FCMEQ_asisdmiscfp16_FZ","FCMLT_asisdmiscfp16_FZ","FCVTPS_asisdmiscfp16_R","FCVTZS_asisdmiscfp16_R","FRECPE_asisdmiscfp16_R","FRECPX_asisdmiscfp16_R","FCVTNU_asisdmiscfp16_R","FCVTMU_asisdmiscfp16_R","FCVTAU_asisdmiscfp16_R","UCVTF_asisdmiscfp16_R","FCMGE_asisdmiscfp16_FZ","FCMLE_asisdmiscfp16_FZ","FCVTPU_asisdmiscfp16_R","FCVTZU_asisdmiscfp16_R","FRSQRTE_asisdmiscfp16_R"]'
        elif [[ $1 == --vz-скалярные-двухоперандные-simd-el0 ]]; then
            names_json='["CMGT_asisdsame_only","CMGE_asisdsame_only","CMHI_asisdsame_only","CMHS_asisdsame_only","CMEQ_asisdsame_only","CMTST_asisdsame_only","ADD_asisdsame_only","SUB_asisdsame_only","SSHL_asisdsame_only","SQSHL_asisdsame_only","SRSHL_asisdsame_only","SQRSHL_asisdsame_only","USHL_asisdsame_only","UQSHL_asisdsame_only","URSHL_asisdsame_only","UQRSHL_asisdsame_only","SQADD_asisdsame_only","SQSUB_asisdsame_only","UQADD_asisdsame_only","UQSUB_asisdsame_only","SQDMULH_asisdsame_only","SQRDMULH_asisdsame_only","FMULX_asisdsame_only","FCMEQ_asisdsame_only","FRECPS_asisdsame_only","FRSQRTS_asisdsame_only","FCMGE_asisdsame_only","FACGE_asisdsame_only","FABD_asisdsame_only","FCMGT_asisdsame_only","FACGT_asisdsame_only","FMULX_asisdsame_only","FCMEQ_asisdsame_only","FRECPS_asisdsame_only","FRSQRTS_asisdsame_only","FCMGE_asisdsame_only","FACGE_asisdsame_only","FABD_asisdsame_only","FCMGT_asisdsame_only","FACGT_asisdsame_only"]'
        elif [[ $1 == --vz-скалярные-унарные-simd-el0 ]]; then
            names_json='["SUQADD_asisdmisc_R","SQABS_asisdmisc_R","CMGT_asisdmisc_Z","CMEQ_asisdmisc_Z","CMLT_asisdmisc_Z","ABS_asisdmisc_R","SQXTN_asisdmisc_N","USQADD_asisdmisc_R","SQNEG_asisdmisc_R","CMGE_asisdmisc_Z","CMLE_asisdmisc_Z","NEG_asisdmisc_R","SQXTUN_asisdmisc_N","UQXTN_asisdmisc_N","FCVTNS_asisdmisc_R","FCVTMS_asisdmisc_R","FCVTAS_asisdmisc_R","SCVTF_asisdmisc_R","FCMGT_asisdmisc_FZ","FCMEQ_asisdmisc_FZ","FCMLT_asisdmisc_FZ","FCVTPS_asisdmisc_R","FCVTZS_asisdmisc_R","FRECPE_asisdmisc_R","FRECPX_asisdmisc_R","FCVTNU_asisdmisc_R","FCVTMU_asisdmisc_R","FCVTAU_asisdmisc_R","UCVTF_asisdmisc_R","FCMGE_asisdmisc_FZ","FCMLE_asisdmisc_FZ","FCVTPU_asisdmisc_R","FCVTZU_asisdmisc_R","FRSQRTE_asisdmisc_R","FCVTXN_asisdmisc_N"]'
        elif [[ $1 == --vz-отказы-исключений-el0 ]]; then
            names_json='["HVC_EX_exception","SMC_EX_exception","HLT_EX_exception","DCPS1_DC_exception","DCPS2_DC_exception","DCPS3_DC_exception"]'
        elif [[ $1 == --vz-исключения-el0 ]]; then
            names_json='["BRK_EX_exception","UDF_only_perm_undef","SVC_EX_exception"]'
        elif [[ $1 == --vz-барьеры-и-подсказки-el0 ]]; then
            names_json='["NOP_HI_hints","YIELD_HI_hints","SEV_HI_hints","SEVL_HI_hints","WFE_HI_hints","DMB_BO_barriers","DSB_BO_barriers","ISB_BI_barriers","SB_only_barriers","CSDB_HI_hints"]'
        elif [[ $1 == --vz-подсказки-pauth-el0 ]]; then
            names_json='["PACIA1716_HI_hints","AUTIA1716_HI_hints","PACIB1716_HI_hints","AUTIB1716_HI_hints","PACIAZ_HI_hints","AUTIAZ_HI_hints","PACIBZ_HI_hints","AUTIBZ_HI_hints","PACIASP_HI_hints","AUTIASP_HI_hints","PACIBSP_HI_hints","AUTIBSP_HI_hints","XPACLRI_HI_hints"]'
        elif [[ $1 == --vz-wfi-el1 ]]; then
            names_json='["WFI_HI_hints"]'
        elif [[ $1 == --vz-esb-и-hint-el0 ]]; then
            names_json='["ESB_HI_hints","HINT_HM_hints"]'
        elif [[ $1 == --vz-отказы-sys-и-sysl-el0 ]]; then
            names_json='["SYS_CR_systeminstrs","SYSL_RC_systeminstrs"]'
        elif [[ $1 == --vz-условные-псевдонимы-el0 ]]; then
            names_json='["CSINC_32_condsel","CSINC_32_condsel","CSINV_32_condsel","CSINV_32_condsel","CSNEG_32_condsel","CSINC_64_condsel","CSINC_64_condsel","CSINV_64_condsel","CSINV_64_condsel","CSNEG_64_condsel"]'
        elif [[ $1 == --vz-псевдонимы-барьеров-el0 ]]; then
            names_json='["DSB_BO_barriers","DSB_BO_barriers"]'
        elif [[ $1 == --vz-регистровое-смещение-байта-simd-el0 ]]; then
            names_json='["LDR_B_ldst_regoff","STR_B_ldst_regoff","PRFM_P_ldst_regoff"]'
        elif [[ $1 == --vz-структуры-simd-с-постиндексацией-el0 ]]; then
            names_json='["ST4_asisdlsep_R4_r","ST1_asisdlsep_R4_r4","ST3_asisdlsep_R3_r","ST1_asisdlsep_R3_r3","ST1_asisdlsep_R1_r1","ST2_asisdlsep_R2_r","ST1_asisdlsep_R2_r2","LD4_asisdlsep_R4_r","LD1_asisdlsep_R4_r4","LD3_asisdlsep_R3_r","LD1_asisdlsep_R3_r3","LD1_asisdlsep_R1_r1","LD2_asisdlsep_R2_r","LD1_asisdlsep_R2_r2"]'
        elif [[ $1 == --vz-элементы-simd-с-постиндексацией-el0 ]]; then
            names_json='["ST1_asisdlsop_BX1_r1b","ST3_asisdlsop_BX3_r3b","ST1_asisdlsop_HX1_r1h","ST3_asisdlsop_HX3_r3h","ST1_asisdlsop_SX1_r1s","ST1_asisdlsop_DX1_r1d","ST3_asisdlsop_SX3_r3s","ST3_asisdlsop_DX3_r3d","ST2_asisdlsop_BX2_r2b","ST4_asisdlsop_BX4_r4b","ST2_asisdlsop_HX2_r2h","ST4_asisdlsop_HX4_r4h","ST2_asisdlsop_SX2_r2s","ST2_asisdlsop_DX2_r2d","ST4_asisdlsop_SX4_r4s","ST4_asisdlsop_DX4_r4d","LD1_asisdlsop_BX1_r1b","LD3_asisdlsop_BX3_r3b","LD1_asisdlsop_HX1_r1h","LD3_asisdlsop_HX3_r3h","LD1_asisdlsop_SX1_r1s","LD1_asisdlsop_DX1_r1d","LD3_asisdlsop_SX3_r3s","LD3_asisdlsop_DX3_r3d","LD1R_asisdlsop_RX1_r","LD3R_asisdlsop_RX3_r","LD2_asisdlsop_BX2_r2b","LD4_asisdlsop_BX4_r4b","LD2_asisdlsop_HX2_r2h","LD4_asisdlsop_HX4_r4h","LD2_asisdlsop_SX2_r2s","LD2_asisdlsop_DX2_r2d","LD4_asisdlsop_SX4_r4s","LD4_asisdlsop_DX4_r4d","LD2R_asisdlsop_RX2_r","LD4R_asisdlsop_RX4_r"]'
            names_json=$(jq -c '. + .' <<< "$names_json")
        elif [[ $1 == --vz-скалярные-сдвиги-с-насыщением-el0 ]]; then
            names_json='["SQSHL_asisdshf_R","SQSHRN_asisdshf_N","SQRSHRN_asisdshf_N","SCVTF_asisdshf_C","FCVTZS_asisdshf_C","SQSHLU_asisdshf_R","UQSHL_asisdshf_R","SQSHRUN_asisdshf_N","SQRSHRUN_asisdshf_N","UQSHRN_asisdshf_N","UQRSHRN_asisdshf_N","UCVTF_asisdshf_C","FCVTZU_asisdshf_C"]'
        elif [[ $1 == --vz-непосредственные-сдвиги-векторов-el0 ]]; then
            names_json='["SSHR_asimdshf_R","SSRA_asimdshf_R","SRSHR_asimdshf_R","SRSRA_asimdshf_R","SHL_asimdshf_R","SQSHL_asimdshf_R","SHRN_asimdshf_N","RSHRN_asimdshf_N","SQSHRN_asimdshf_N","SQRSHRN_asimdshf_N","SSHLL_asimdshf_L","SCVTF_asimdshf_C","FCVTZS_asimdshf_C","USHR_asimdshf_R","USRA_asimdshf_R","URSHR_asimdshf_R","URSRA_asimdshf_R","SRI_asimdshf_R","SLI_asimdshf_R","SQSHLU_asimdshf_R","UQSHL_asimdshf_R","SQSHRUN_asimdshf_N","SQRSHRUN_asimdshf_N","UQSHRN_asimdshf_N","UQRSHRN_asimdshf_N","USHLL_asimdshf_L","UCVTF_asimdshf_C","FCVTZU_asimdshf_C","SSHLL_asimdshf_L","USHLL_asimdshf_L"]'
        elif [[ $1 == --vz-непосредственные-и-расширенные-псевдонимы-el0 ]]; then
            names_json='["ADD_32_addsub_imm","ADD_64_addsub_imm","ADDS_32S_addsub_imm","ADDS_64S_addsub_imm","SUBS_32S_addsub_imm","SUBS_64S_addsub_imm","ADDS_32S_addsub_ext","ADDS_64S_addsub_ext","SUBS_32S_addsub_ext","SUBS_64S_addsub_ext"]'
        elif [[ $1 == --vz-логические-псевдонимы-el0 ]]; then
            names_json='["ORR_32_log_imm","ORR_64_log_imm","ANDS_32S_log_imm","ANDS_64S_log_imm","ORR_32_log_shift","ORR_64_log_shift","ORN_32_log_shift","ORN_64_log_shift","ANDS_32_log_shift","ANDS_64_log_shift"]'
        elif [[ $1 == --vz-арифметические-псевдонимы-el0 ]]; then
            names_json='["ADDS_32_addsub_shift","SUBS_32_addsub_shift","SUB_32_addsub_shift","SUBS_32_addsub_shift","ADDS_64_addsub_shift","SUBS_64_addsub_shift","SUB_64_addsub_shift","SUBS_64_addsub_shift","SBC_32_addsub_carry","SBCS_32_addsub_carry","SBC_64_addsub_carry","SBCS_64_addsub_carry"]'
        elif [[ $1 == --vz-операндные-псевдонимы-битовых-полей-el0 ]]; then
            names_json='["SBFM_32M_bitfield","SBFM_32M_bitfield","SBFM_32M_bitfield","BFM_32M_bitfield","UBFM_32M_bitfield","UBFM_32M_bitfield","UBFM_32M_bitfield","UBFM_32M_bitfield","SBFM_64M_bitfield","SBFM_64M_bitfield","SBFM_64M_bitfield","SBFM_64M_bitfield","BFM_64M_bitfield","UBFM_64M_bitfield","UBFM_64M_bitfield"]'
        elif [[ $1 == --vz-псевдонимы-умножения-el0 ]]; then
            names_json='["MADD_32A_dp_3src","MSUB_32A_dp_3src","MADD_64A_dp_3src","MSUB_64A_dp_3src","SMADDL_64WA_dp_3src","SMSUBL_64WA_dp_3src","UMADDL_64WA_dp_3src","UMSUBL_64WA_dp_3src"]'
        elif [[ $1 == --vz-nzcv-el0 ]]; then
            names_json='["CFINV_M_pstate","AXFLAG_M_pstate","XAFLAG_M_pstate"]'
        elif [[ $1 == --vz-векторные-унарные-simd-el0 ]]; then
            names_json='["FRINTN_asimdmisc_R","FRINTM_asimdmisc_R","FRINTP_asimdmisc_R","FRINTZ_asimdmisc_R","FRINTA_asimdmisc_R","FCVTNS_asimdmisc_R","FCVTMS_asimdmisc_R","FCVTAS_asimdmisc_R","FCVTPS_asimdmisc_R","FCVTZS_asimdmisc_R","FCVTNU_asimdmisc_R","FCVTMU_asimdmisc_R","FCVTAU_asimdmisc_R","FCVTPU_asimdmisc_R","FCVTZU_asimdmisc_R","SCVTF_asimdmisc_R","UCVTF_asimdmisc_R","FCMGT_asimdmisc_FZ","FCMEQ_asimdmisc_FZ","FCMLT_asimdmisc_FZ","FCMGE_asimdmisc_FZ","FCMLE_asimdmisc_FZ","FABS_asimdmisc_R","FNEG_asimdmisc_R","FSQRT_asimdmisc_R","FRINTX_asimdmisc_R","FRINTI_asimdmisc_R","FRINT32X_asimdmisc_R","FRINT32Z_asimdmisc_R","FRINT64X_asimdmisc_R","FRINT64Z_asimdmisc_R","FRECPE_asimdmisc_R","FRSQRTE_asimdmisc_R","URECPE_asimdmisc_R","URSQRTE_asimdmisc_R","NOT_asimdmisc_R","FCVTN_asimdmisc_N","FCVTXN_asimdmisc_N","FCVTL_asimdmisc_L"]'
        elif [[ $1 == --vz-векторные-двухоперандные-fp32-el0 ]]; then
            names_json='["FMAXNM_asimdsame_only","FMLA_asimdsame_only","FADD_asimdsame_only","FMULX_asimdsame_only","FCMEQ_asimdsame_only","FMAX_asimdsame_only","FRECPS_asimdsame_only","FMINNM_asimdsame_only","FMLS_asimdsame_only","FSUB_asimdsame_only","FMIN_asimdsame_only","FRSQRTS_asimdsame_only","FMAXNMP_asimdsame_only","FADDP_asimdsame_only","FMUL_asimdsame_only","FCMGE_asimdsame_only","FACGE_asimdsame_only","FMAXP_asimdsame_only","FDIV_asimdsame_only","FMINNMP_asimdsame_only","FABD_asimdsame_only","FCMGT_asimdsame_only","FACGT_asimdsame_only","FMINP_asimdsame_only","FMLAL_asimdsame_F","FMLSL_asimdsame_F","FMLAL2_asimdsame_F","FMLSL2_asimdsame_F","ORR_asimdsame_only"]'
        fi
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words "$output/$stem.words.json" \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        execution_level=0
        exception_class=21
        if [[ $1 == --vz-отказы-исключений-el0 || $1 == --vz-отказы-sys-и-sysl-el0 ]]; then
            exception_class=0
        elif [[ $1 == --vz-wfi-el1 ]]; then
            execution_level=1
            exception_class=null
        fi
        jq -cn --argjson level "$execution_level" --argjson exceptionClass "$exception_class" --arg scenario "$1" --argjson values "$values" --slurpfile words "$output/$stem.words.json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":$level,"слова":$words[0],
              "значения":$values,
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile + (if $exceptionClass == null then {} else {"классИсключения":$exceptionClass} end)'
        ;;
--vz-float2int-el0)
        [[ $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        stem=vz-float2int-el0
        source="$source_dir/проба-float2int-el0.S"
        options=(-march=armv8.4-a+fp16 -DFUMA_REGISTER_EXPECTED_EC=21)
        assemble_source "$stem" "$source" "${options[@]}"
        assemble_source "$stem-control" "$source" "${options[@]}" -DFUMA_BAD_ROUNDING
        "$llvm_bin/llvm-objdump" -d --mattr=+fullfp16,+jsconv "$output/$stem.o" |
            awk '
                function width(r) {
                    if (r ~ /^w/) return "32"
                    if (r ~ /^x/) return "64"
                    return toupper(substr(r,1,1))
                }
                /[[:space:]](scvtf|ucvtf|fjcvtzs|fcvt[amnpz][su]|fmov)[[:space:]]/ {
                    sub(/,$/, "", $4)
                    if ($3=="fmov" && $4 !~ /^(h1|s1|d1|x1|w1|v1[.]d\[1\])$/) next
                    suffix=width($4) width($5)
                    if ($3=="fmov" && $4=="v1.d[1]") suffix="V64I"
                    if ($3=="fmov" && $5=="v1.d[1]") suffix="64VX"
                    name=toupper($3) "_" suffix "_float2int"
                    if (!seen[name]++) print $2, name, $3, $4, $5
                }' > "$output/$stem.forms"
        [[ $(wc -l < "$output/$stem.forms") -eq 83 ]]
        words=(); paths=(); graph_instructions=()
        while read -r word name op dst src; do
            words+=("$word")
            paths+=("$name")
            graph_instructions+=("$op $dst $src")
        done < "$output/$stem.forms"
        compare_graph_probe_words "$stem" "$1" "${words[@]}" < <(printf '%s\n' "${graph_instructions[@]}")
        words_json=$(jq -cn '$ARGS.positional' --args "${words[@]}")
        names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
        profile=$(jq -ce --argjson names "$names_json" --slurpfile words <(printf '%s\n' "$words_json") \
            -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        jq -cn --arg scenario "$1" --argjson words "$words_json" --argjson profile "$profile" \
            --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
            --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
            '{"сценарий":$scenario,"уровень":0,"классИсключения":21,"слова":$words,
              "значения":{"FPCR":"0","преобразованийВЦелые":180,"обратныхФорм":12,"переносовБитов":10,"FJCVTZS":true},
              "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true} + $profile'
        ;;
--vz-fp-регистры-el0|--vz-регистры-потока-el0|--vz-bfc-el0|--vz-chkfeat-el0|--vz-32-битные-формы-el0|--vz-логические-формы-el0|--vz-однооперандные-формы-el0|--vz-cssc-отказы-el0|--vz-формы-с-переносом-el0|--vz-формы-со-стеком-el0|--vz-арифметика-со-сдвигом-el0|--vz-битовые-поля-el0|--vz-условные-формы-el0|--vz-умножение-и-деление-el0|--vz-память-el0|--vz-индексация-el0|--vz-смещения-el0|--vz-пары-el0|--vz-литералы-и-ldtr-el0|--vz-переходы-el0|--vz-регистровые-переходы-el0|--vz-адреса-pc-el0|--vz-переменные-сдвиги-el0|--vz-crc-el0|--vz-extr-el0|--vz-упорядоченная-память-el0|--vz-lor-el0|--vz-flagm-el0|--vz-pauth-данные-el0|--vz-pac-переходы-el0|--vz-pauth-lr-отказы-el0|--vz-tev-отказ-el0|--vz-возвраты-исключений-el0|--vz-возвраты-исключений-el1|--vz-hbc-отказ-el0)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        options=()
        graph_instructions=()
        body_only=0
        receipt_level=0
        expected_ec=21
        control_ec=0
        if [[ $1 == --vz-fp-регистры-el0 ]]; then
            source="$source_dir/проба-fp-регистров-el0.S"
            stem=vz-fp-registers-el0
            words=(d51b4402 d53b4403 d51b4422 d53b4423)
            values='{"FPCR":"00800000","FPSR":"08000000"}'
            profile='{"FPEN":"11"}'
        elif [[ $1 == --vz-регистры-потока-el0 ]]; then
            source="$source_dir/проба-регистров-потока-el0.S"
            stem=vz-thread-registers-el0
            words=(d53bd063 d51bd042 d53bd043 d51b4202 d53b4203)
            values='{"TPIDR_EL0":"1234000000003456","TPIDRRO_EL0":"0000000000001357","NZCV":"a0000000"}'
            profile='{}'
        elif [[ $1 == --vz-bfc-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-bfc-el0
            options+=(-march=armv8.2-a)
            words=(33180fe3 b3581fe3)
            values='{"32":"fffff0ff","64":"ffff00ffffffffff"}'
            if [[ $# == 2 ]]; then
                [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
                profile=$(
                    for word in "${words[@]}"; do
                        jq -ce --arg word "$word" -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS" |
                            jq -ce '. as $match
                                | [."алиасы"[] | select(."путь"[-1]=="BFC")]
                                | if length != 1 then error("Неоднозначная кодировка BFC")
                                  else .[0] + {"слово":$match."слово","источник":$match."источник"} end' || exit 1
                    done | jq -ces '{"кодировки":.}'
                )
            fi
        elif [[ $1 == --vz-32-битные-формы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-word-el0
            options+=(-DFUMA_WORD_EL0)
            words=(1b0a2d2c 1b0aad2d 5301094e 528acf0f 72a2468f 71000d31 6b090152 1a8a8133 1a899554 34000055 35000052
                0b0a0536 4b090557 0a0a0138 2a0a0139 4a0a013a 0a2a0538 1aca0adb 1aca0f9d)
            values='{"MADD":17,"MSUB":-13,"UBFM":2,"MOVZ_MOVK":305419896,"SUBS_imm_Z":true,"SUBS_shift_hi":true,"CSEL":3,"CSINC":4,"CBZ":true,"CBNZ":true,"ADD":13,"SUB":-1,"AND":1,"ORR":7,"EOR":6,"BIC":1,"BIC_сохраняет_Z":true,"UDIV":2,"SDIV":-2}'
            paths=(MADD_32A_dp_3src MSUB_32A_dp_3src UBFM_32M_bitfield MOVZ_32_movewide MOVK_32_movewide
                SUBS_32S_addsub_imm SUBS_32_addsub_shift CSEL_32_condsel CSINC_32_condsel CBZ_32_compbranch CBNZ_32_compbranch
                ADD_32_addsub_shift SUB_32_addsub_shift AND_32_log_shift ORR_32_log_shift EOR_32_log_shift BIC_32_log_shift UDIV_32_dp_2src SDIV_32_dp_2src)
        elif [[ $1 == --vz-логические-формы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-logic-el0
            options+=(-DFUMA_LOGIC_EL0)
            words=(2a2a052b 4a2a052b 6a0a052b 6a29012b aa2a052b ca2a052b ea0a052b ea29012b
                8a0a052b 8a2a052b aa0a052b ca0a052b)
            paths=(ORN_32_log_shift EON_32_log_shift ANDS_32_log_shift BICS_32_log_shift
                ORN_64_log_shift EON_64_log_shift ANDS_64_log_shift BICS_64_log_shift
                AND_64_log_shift BIC_64_log_shift ORR_64_log_shift EOR_64_log_shift)
            values='{"ORN32":"00000000fffffff7","EON32":"00000000fffffff6","ORN64":"fffffffffffffff7","EON64":"fffffffffffffff6","ANDS":2,"BICS":0,"AND64":"0000000000000002","BIC64":"0000000100000001","ORR64":"000000010000000b","EOR64":"0000000100000009","NZCV":["1111","1111","0000","0100"]}'
        elif [[ $1 == --vz-однооперандные-формы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-unary-el0
            options+=(-DFUMA_UNARY_EL0)
            words=(5ac0012b 5ac0052b 5ac0092b 5ac0112b 5ac0152b
                dac0012b dac0052b dac0092b dac00d2b dac0112b dac0152b)
            paths=(RBIT_32_dp_1src REV16_32_dp_1src REV_32_dp_1src CLZ_32_dp_1src CLS_32_dp_1src
                RBIT_64_dp_1src REV16_64_dp_1src REV32_64_dp_1src REV_64_dp_1src CLZ_64_dp_1src CLS_64_dp_1src)
            values='{"вход":"0123456789abcdef","результаты":["00000000f7b3d591","00000000ab89efcd","00000000efcdab89","0000000000000000","0000000000000000","f7b3d591e6a2c480","23016745ab89efcd","67452301efcdab89","efcdab8967452301","0000000000000007","0000000000000006"],"NZCV":"1111"}'
        elif [[ $1 == --vz-переходы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-branches-el0
            options+=(-DFUMA_BRANCH_EL0)
            words=(14000003 94000003 54000060 34000069 35000069 b4000069 b5000069 b6080069 37180069)
            paths=(B_only_branch_imm BL_only_branch_imm B_only_condbranch CBZ_32_compbranch CBNZ_32_compbranch
                CBZ_64_compbranch CBNZ_64_compbranch TBZ_only_testbranch TBNZ_only_testbranch)
            values='{"условныхФорм":7,"исходовНаФорму":2,"BLВозвращаетсяКСледующемуСлову":true}'
        elif [[ $1 == --vz-pauth-данные-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-pauth-data-el0
            graph_instructions=('pacia x9 sp' 'autia x9 sp' 'pacib x9 x10' 'autib x9 x10'
                'pacda x9 sp' 'autda x9 sp' 'pacdb x9 x10' 'autdb x9 x10'
                'paciza x9' 'autiza x9' 'pacizb x9' 'autizb x9' 'pacdza x9' 'autdza x9' 'pacdzb x9' 'autdzb x9'
                'xpaci x9' 'xpacd x9' 'pacga x9 x10 sp')
            options+=(-march=armv8.3-a -DFUMA_PAUTH_DATA_EL0)
            words=(dac103e9 dac113e9 dac10549 dac11549 dac10be9 dac11be9 dac10d49 dac11d49
                dac123e9 dac133e9 dac127e9 dac137e9 dac12be9 dac13be9 dac12fe9 dac13fe9
                dac143e9 dac147e9 9adf3149)
            paths=(PACIA_64P_dp_1src AUTIA_64P_dp_1src PACIB_64P_dp_1src AUTIB_64P_dp_1src
                PACDA_64P_dp_1src AUTDA_64P_dp_1src PACDB_64P_dp_1src AUTDB_64P_dp_1src
                PACIZA_64Z_dp_1src AUTIZA_64Z_dp_1src PACIZB_64Z_dp_1src AUTIZB_64Z_dp_1src
                PACDZA_64Z_dp_1src AUTDZA_64Z_dp_1src PACDZB_64Z_dp_1src AUTDZB_64Z_dp_1src
                XPACI_64Z_dp_1src XPACD_64Z_dp_1src PACGA_64P_dp_2src)
            values='{"NZCV":"a0000000","парPACиAUT":8,"подписьИзменилаАдрес":true,"XPACВосстановилАдрес":true,"PACGAМладшие32Нулевые":true}'
        elif [[ $1 == --vz-flagm-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-flagm-el0
            graph_instructions=('rmif x10 #63 #5' 'rmif x10 #63 #0' 'rmif x10 #63 #15' 'setf8 w10'
                'setf16 w10')
            options+=(-DFUMA_FLAGM_EL0)
            words=(ba1f8545 ba1f8540 ba1f854f 3a00094d 3a00494d)
            paths=(RMIF_only_rmif RMIF_only_rmif RMIF_only_rmif SETF8_only_setf SETF16_only_setf)
            values='{"RMIF":{"Rn":"8000000000000006","сдвиг":63,"маски":[5,0,15],"до":"a","после":["f","a","d"]},"SETF":{"Wn":["00000180","00010000"],"до":"2","после":["a","7"]}}'
        elif [[ $1 == --vz-упорядоченная-память-el0 || $1 == --vz-lor-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            options+=(-DFUMA_ORDERED_MEMORY_EL0)
            if [[ $1 == --vz-lor-el0 ]]; then
                stem=vz-lor-el0
                graph_instructions=('ldlarb w9 [x10]' 'ldlarh w9 [x10]' 'ldlar w9 [x10]' 'ldlar x9 [sp]'
                    'stllrb w9 [x10]' 'stllrh w9 [x10]' 'stllr w9 [x10]' 'stllr x9 [sp]')
                options+=(-DFUMA_LIMITED_ORDER_EL0)
                words=(08df7d49 48df7d49 88df7d49 c8df7fe9 089f7d49 489f7d49 889f7d49 c89f7fe9)
                paths=(LDLARB_LR32_ldstord LDLARH_LR32_ldstord LDLAR_LR32_ldstord LDLAR_LR64_ldstord
                    STLLRB_SL32_ldstord STLLRH_SL32_ldstord STLLR_SL32_ldstord STLLR_SL64_ldstord)
            else
                stem=vz-ordered-memory-el0
                graph_instructions=('ldarb w9 [x10]' 'ldarh w9 [x10]' 'ldar w9 [x10]' 'ldar x9 [sp]'
                    'stlrb w9 [x10]' 'stlrh w9 [x10]' 'stlr w9 [x10]' 'stlr x9 [sp]')
                words=(08dffd49 48dffd49 88dffd49 c8dfffe9 089ffd49 489ffd49 889ffd49 c89fffe9)
                paths=(LDARB_LR32_ldstord LDARH_LR32_ldstord LDAR_LR32_ldstord LDAR_LR64_ldstord
                    STLRB_SL32_ldstord STLRH_SL32_ldstord STLR_SL32_ldstord STLR_SL64_ldstord)
            fi
            values='{"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X10","SP"],"загрузкаРасширенаНулями":true,"соседняяПамятьСохранена":true}'
        elif [[ $1 == --vz-extr-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-extr-el0
            graph_instructions=('extr w9 w10 w11 #0' 'extr w9 w10 w11 #31' 'extr x9 x10 x11 #0' 'extr x9 x10 x11 #63')
            options+=(-DFUMA_EXTR_EL0)
            words=(138b0149 138b7d49 93cb0149 93cbfd49)
            paths=(EXTR_32_extract EXTR_32_extract EXTR_64_extract EXTR_64_extract)
            values='{"NZCV":"a0000000","Rn":"8123456581234566","Rm":"0fedcba9fedcba98","смещения":[0,31,0,63],"X":["00000000fedcba98","0000000002468acd","0fedcba9fedcba98","02468acb02468acc"]}'
        elif [[ $1 == --vz-crc-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-crc-el0
            graph_instructions=('crc32b w9 w10 w11' 'crc32h w9 w10 w11' 'crc32w w9 w10 w11' 'crc32x w9 w10 x11'
                'crc32cb w9 w10 w11' 'crc32ch w9 w10 w11' 'crc32cw w9 w10 w11' 'crc32cx w9 w10 x11')
            options+=(-DFUMA_CRC_EL0)
            words=(1acb4149 1acb4549 1acb4949 9acb4d49 1acb5149 1acb5549 1acb5949 9acb5d49)
            paths=(CRC32B_32C_dp_2src CRC32H_32C_dp_2src CRC32W_32C_dp_2src CRC32X_64C_dp_2src
                CRC32CB_32C_dp_2src CRC32CH_32C_dp_2src CRC32CW_32C_dp_2src CRC32CX_64C_dp_2src)
            values='{"NZCV":"a0000000","accumulator":"12345678","data":"8123456581234566","results":["fa1d0935","50ff6c35","c2237bed","e9cd4664","bc344c1e","c81045a4","85b94a77","a36fa721"]}'
        elif [[ $1 == --vz-переменные-сдвиги-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-variable-shifts-el0
            options+=(-DFUMA_VARIABLE_SHIFT_EL0)
            words=(1acb2149 1acb2549 1acb2949 1acb2d49 9acb2149 9acb2549 9acb2949 9acb2d49)
            paths=(LSLV_32_dp_2src LSRV_32_dp_2src ASRV_32_dp_2src RORV_32_dp_2src
                LSLV_64_dp_2src LSRV_64_dp_2src ASRV_64_dp_2src RORV_64_dp_2src)
            values='{"NZCV":"a0000000","32":[32,34],"64":[64,66],"вход":"8123456581234566","весьXНазначения":true}'
        elif [[ $1 == --vz-адреса-pc-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-pc-addresses-el0
            options+=(-DFUMA_PC_ADDRESS_EL0)
            words=(30000069 70ffff89 b0000009 f0ffffe9)
            paths=(ADR_only_pcreladdr ADR_only_pcreladdr ADRP_only_pcreladdr ADRP_only_pcreladdr)
            values='{"NZCV":"a0000000","смещенияБайт":[13,-13,4096,-4096],"PCВнеНачалаСтраницы":true}'
        elif [[ $1 == --vz-регистровые-переходы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-register-branches-el0
            options+=(-DFUMA_REGISTER_BRANCH_EL0)
            words=(d61f0120 d63f0140 d65f0160)
            paths=(BR_64_branch_reg BLR_64_branch_reg RET_64R_branch_reg)
            values='{"NZCV":"a0000000","BLRЗаписалСледующееСлово":true,"RETПрочиталX11":true}'
        elif [[ $1 == --vz-pac-переходы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-pac-branches-el0
            options+=(-march=armv8.3-a -DFUMA_PAC_BRANCH_EL0)
            words=(d61f093f d61f0d3f d71f092a d71f0d2a d63f093f d63f0d3f d73f092a d73f0d2a d65f0bff d65f0fff)
            paths=(BRAAZ_64_branch_reg BRABZ_64_branch_reg BRAA_64P_branch_reg BRAB_64P_branch_reg
                BLRAAZ_64_branch_reg BLRABZ_64_branch_reg BLRAA_64P_branch_reg BLRAB_64P_branch_reg RETAA_64E_branch_reg RETAB_64E_branch_reg)
            values='{"NZCV":"a0000000","BLRAЗаписалСледующееСлово":true,"ПодписьИзменилаАдрес":true}'
        elif [[ $1 == --vz-pauth-lr-отказы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-pauth-lr-rejection-el0
            options+=(-DFUMA_PAUTH_LR_REJECTION_EL0)
            expected_ec=0
            control_ec=24
            words=(d65f0be9 d65f0fe9)
            paths=(RETAASPPCR_64M_branch_reg RETABSPPCR_64M_branch_reg)
            values='{}'
        elif [[ $1 == --vz-возвраты-исключений-el1 ]]; then
            source="$source_dir/проба-возвратов-el1.S"
            stem=vz-exception-returns-el1
            options+=(-march=armv8.3-a)
            receipt_level=1
            words=(d69f03e0 d69f0bff d69f0fff)
            paths=(ERET_64E_branch_reg ERETAA_64E_branch_reg ERETAB_64E_branch_reg)
            values='{"уровеньНазначения":0,"NZCV":["a","5","3"],"ПодписьИзменилаАдрес":true}'
        elif [[ $1 == --vz-возвраты-исключений-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-exception-return-rejection-el0
            body_only=1
            options+=(-DFUMA_EXCEPTION_RETURN_REJECTION_EL0)
            expected_ec=0
            control_ec=24
            words=(d69f03e0 d69f0bff d69f0fff d6bf03e0)
            paths=(ERET_64E_branch_reg ERETAA_64E_branch_reg ERETAB_64E_branch_reg DRPS_64E_branch_reg)
            values='{}'
        elif [[ $1 == --vz-tev-отказ-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-tev-rejection-el0
            options+=(-DFUMA_TEV_REJECTION_EL0)
            expected_ec=0
            control_ec=24
            words=(d6ff03e0)
            paths=(TEXIT_te_branch_reg)
            values='{}'
        elif [[ $1 == --vz-hbc-отказ-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-hbc-rejection-el0
            options+=(-DFUMA_HBC_REJECTION_EL0)
            expected_ec=0
            control_ec=24
            words=(54000070)
            paths=(BC_only_condbranch)
            values='{}'
        elif [[ $1 == --vz-литералы-и-ldtr-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-literal-unpriv-el0
            options+=(-DFUMA_LITERAL_UNPRIV_EL0)
            words=(18ffffcb 5800004b 98ffffcb 385f092b 38df0beb 389f092b 785f0beb 78df092b
                789f0beb b85f092b b89f0beb f85f092b 381f0bf0 781f0930 b81f0bf0 f81f0930)
            paths=(LDR_32_loadlit LDR_64_loadlit LDRSW_64_loadlit LDTRB_32_ldst_unpriv
                LDTRSB_32_ldst_unpriv LDTRSB_64_ldst_unpriv LDTRH_32_ldst_unpriv LDTRSH_32_ldst_unpriv
                LDTRSH_64_ldst_unpriv LDTR_32_ldst_unpriv LDTRSW_64_ldst_unpriv LDTR_64_ldst_unpriv
                STTRB_32_ldst_unpriv STTRH_32_ldst_unpriv STTR_32_ldst_unpriv STTR_64_ldst_unpriv)
            values='{"NZCV":"1111","относительноPC":3,"LDTR":9,"STTR":4,"смещенияPC":[-8,8,-8],"смещениеLDTRSTTR":-16}'
        elif [[ $1 == --vz-пары-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-pair-memory-el0
            options+=(-DFUMA_PAIR_MEMORY_EL0)
            words=(287e3d2b a87f3feb 297e3d2b 697e3feb a97f3d2b 29fe3feb 69fe3d2b a9ff3feb
                28c23d2b 68c23feb a8c13d2b 283e4bf1 a83f4931 293e4bf1 a93f4931 29be4bf1
                a9bf4931 28824bf1 a8814931)
            paths=(LDNP_32_ldstnapair_offs LDNP_64_ldstnapair_offs LDP_32_ldstpair_off LDPSW_64_ldstpair_off
                LDP_64_ldstpair_off LDP_32_ldstpair_pre LDPSW_64_ldstpair_pre LDP_64_ldstpair_pre
                LDP_32_ldstpair_post LDPSW_64_ldstpair_post LDP_64_ldstpair_post STNP_32_ldstnapair_offs
                STNP_64_ldstnapair_offs STP_32_ldstpair_off STP_64_ldstpair_off STP_32_ldstpair_pre
                STP_64_ldstpair_pre STP_32_ldstpair_post STP_64_ldstpair_post)
            values='{"NZCV":"1111","элементов":2,"загрузок":11,"записей":8}'
        elif [[ $1 == --vz-смещения-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-offset-memory-el0
            options+=(-DFUMA_OFFSET_MEMORY_EL0)
            words=(385f012b 386acbeb 386a6beb 38df03eb 38eac92b 38ea692b 389f012b 38aacbeb
                38aa6beb 785f03eb 786ad92b 78df012b 78eadbeb 789f03eb 78aad92b b85f012b
                b86adbeb b89f03eb b8aad92b f85f012b f86adbeb 381f03f0 382ac930 382a6930
                781f0130 782adbf0 b81f03f0 b82ad930 f81f0130 f82adbf0)
            paths=(LDURB_32_ldst_unscaled LDRB_32B_ldst_regoff LDRB_32BL_ldst_regoff LDURSB_32_ldst_unscaled
                LDRSB_32B_ldst_regoff LDRSB_32BL_ldst_regoff LDURSB_64_ldst_unscaled LDRSB_64B_ldst_regoff
                LDRSB_64BL_ldst_regoff LDURH_32_ldst_unscaled LDRH_32_ldst_regoff LDURSH_32_ldst_unscaled
                LDRSH_32_ldst_regoff LDURSH_64_ldst_unscaled LDRSH_64_ldst_regoff LDUR_32_ldst_unscaled
                LDR_32_ldst_regoff LDURSW_64_ldst_unscaled LDRSW_64_ldst_regoff LDUR_64_ldst_unscaled
                LDR_64_ldst_regoff STURB_32_ldst_unscaled STRB_32B_ldst_regoff STRB_32BL_ldst_regoff
                STURH_32_ldst_unscaled STRH_32_ldst_regoff STUR_32_ldst_unscaled STR_32_ldst_regoff
                STUR_64_ldst_unscaled STR_64_ldst_regoff)
            values='{"NZCV":"1111","смещение":-16,"немасштабированныхФорм":13,"регистровыхФорм":17}'
        elif [[ $1 == --vz-индексация-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-indexed-memory-el0
            options+=(-DFUMA_INDEXED_MEMORY_EL0)
            words=(385f0d2b 384107eb 38df0feb 38c1052b 389f0d2b 388107eb 785f0feb 7841052b
                78df0d2b 78c107eb 789f0feb 7881052b b85f0d2b b84107eb b89f0feb b881052b
                f85f0d2b f84107eb 381f0ff0 38010530 781f0d30 780107f0 b81f0ff0 b8010530
                f81f0d30 f80107f0)
            paths=(LDRB_32_ldst_immpre LDRB_32_ldst_immpost LDRSB_32_ldst_immpre LDRSB_32_ldst_immpost
                LDRSB_64_ldst_immpre LDRSB_64_ldst_immpost LDRH_32_ldst_immpre LDRH_32_ldst_immpost
                LDRSH_32_ldst_immpre LDRSH_32_ldst_immpost LDRSH_64_ldst_immpre LDRSH_64_ldst_immpost
                LDR_32_ldst_immpre LDR_32_ldst_immpost LDRSW_64_ldst_immpre LDRSW_64_ldst_immpost
                LDR_64_ldst_immpre LDR_64_ldst_immpost STRB_32_ldst_immpre STRB_32_ldst_immpost
                STRH_32_ldst_immpre STRH_32_ldst_immpost STR_32_ldst_immpre STR_32_ldst_immpost
                STR_64_ldst_immpre STR_64_ldst_immpost)
            values='{"NZCV":"1111","смещениеПрединдексации":-16,"смещениеПостиндексации":16,"загрузок":18,"записей":8}'
        elif [[ $1 == --vz-память-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-memory-el0
            options+=(-DFUMA_MEMORY_EL0)
            words=(3940212b 39c023eb 3980212b 794013eb 79c0112b 798013eb b940092b b9800beb f940052b 39004130 790023f0 b9001130 f9000bf0)
            paths=(LDRB_32_ldst_pos LDRSB_32_ldst_pos LDRSB_64_ldst_pos LDRH_32_ldst_pos LDRSH_32_ldst_pos LDRSH_64_ldst_pos LDR_32_ldst_pos LDRSW_64_ldst_pos LDR_64_ldst_pos STRB_32_ldst_pos STRH_32_ldst_pos STR_32_ldst_pos STR_64_ldst_pos)
            values='{"NZCV":"1111","смещениеЗагрузок":8,"смещениеЗаписей":16,"загрузок":9,"записей":4}'
        elif [[ $1 == --vz-умножение-и-деление-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-muldiv-el0
            options+=(-DFUMA_MULDIV_EL0)
            words=(1b0a452b 1b0ac52b 9b0a452b 9b0ac52b 9b2a452b 9b2ac52b 9baa452b 9baac52b 9b4a7d2b 9bca7d2b
                1aca092b 1aca0d2b 9aca092b 9aca0d2b)
            paths=(MADD_32A_dp_3src MSUB_32A_dp_3src MADD_64A_dp_3src MSUB_64A_dp_3src SMADDL_64WA_dp_3src SMSUBL_64WA_dp_3src
                UMADDL_64WA_dp_3src UMSUBL_64WA_dp_3src SMULH_64_dp_3src UMULH_64_dp_3src
                UDIV_32_dp_2src SDIV_32_dp_2src UDIV_64_dp_2src SDIV_64_dp_2src)
            values='{"NZCV":"1111","делениеНаНоль":0,"результаты":["00000000ffffffc6","0000000000000048","ffffffffffffffc6","0000000000000048","ffffffffffffffc6","0000000000000048","00000004ffffffc6","fffffffb00000048","ffffffffffffffff","0000000000000004","0000000033333330","00000000fffffffe","3333333333333330","fffffffffffffffe"]}'
        elif [[ $1 == --vz-условные-формы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-conditional-el0
            options+=(-DFUMA_CONDITIONAL_EL0)
            words=(1a8a012b 1a8a052b 5a8a012b 5a8a052b 9a8a012b 9a8a052b da8a012b da8a052b
                3a4a0125 7a4a0125 3a450925 7a450925 ba4a0125 fa4a0125 ba450925 fa450925)
            paths=(CSEL_32_condsel CSINC_32_condsel CSINV_32_condsel CSNEG_32_condsel
                CSEL_64_condsel CSINC_64_condsel CSINV_64_condsel CSNEG_64_condsel
                CCMN_32_condcmp_reg CCMP_32_condcmp_reg CCMN_32_condcmp_imm CCMP_32_condcmp_imm
                CCMN_64_condcmp_reg CCMP_64_condcmp_reg CCMN_64_condcmp_imm CCMP_64_condcmp_imm)
            values='{"истинныйВыбор":3,"ложныйВыбор32":["0000000000000005","0000000000000006","00000000fffffffa","00000000fffffffb"],"ложныйВыбор64":["0000000000000005","0000000000000006","fffffffffffffffa","fffffffffffffffb"],"NZCV":{"CCMN":"0000","CCMP":"1000","ложнаяВетвь":"0101"}}'
        elif [[ $1 == --vz-битовые-поля-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-bitfield-el0
            options+=(-DFUMA_BITFIELD_EL0)
            words=(12a0024b 52a2468b 72a2468b 53041d2b 33041d2b 13041d2b
                92a0024b d2a2468b f2a2468b d3441d2b b3441d2b 93441d2b)
            paths=(MOVN_32_movewide MOVZ_32_movewide MOVK_32_movewide UBFM_32M_bitfield BFM_32M_bitfield SBFM_32M_bitfield
                MOVN_64_movewide MOVZ_64_movewide MOVK_64_movewide UBFM_64M_bitfield BFM_64M_bitfield SBFM_64M_bitfield)
            values='{"NZCV":"1111","результаты":["00000000ffedffff","0000000012340000","000000001234ffff","0000000000000009","00000000aaaaaaa9","00000000fffffff9","ffffffffffedffff","0000000012340000","ffffffff1234ffff","0000000000000009","aaaaaaaaaaaaaaa9","fffffffffffffff9"]}'
        elif [[ $1 == --vz-арифметика-со-сдвигом-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-add-shift-el0
            options+=(-DFUMA_ADD_SHIFT_EL0)
            words=(0b0a052b 2b0a052b 4b0a052b 6b0a052b 8b0a052b ab0a052b cb0a052b eb0a052b)
            paths=(ADD_32_addsub_shift ADDS_32_addsub_shift SUB_32_addsub_shift SUBS_32_addsub_shift
                ADD_64_addsub_shift ADDS_64_addsub_shift SUB_64_addsub_shift SUBS_64_addsub_shift)
            values='{"ADD32":"000000000000000d","ADD64":"000000010000000d","SUB":"00000000fffffff9","NZCV_ADDS":"0000","NZCV_SUBS32":"1000","NZCV_SUBS64":"0010"}'
        elif [[ $1 == --vz-формы-со-стеком-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-stack-el0
            options+=(-DFUMA_STACK_EL0)
            words=(110043ff 310043ff 510043ff 710043ff 0b2947ff 2b2947ff 4b2947ff 6b2947ff
                910043ff b10043ff d10043ff f10043ff 8b2947ff ab2947ff cb2947ff eb2947ff
                12001fff 32001d3f 52001d3f 72001d3f 92401fff b2401d3f d2401d3f f2401d3f)
            paths=(ADD_32_addsub_imm ADDS_32S_addsub_imm SUB_32_addsub_imm SUBS_32S_addsub_imm
                ADD_32_addsub_ext ADDS_32S_addsub_ext SUB_32_addsub_ext SUBS_32S_addsub_ext
                ADD_64_addsub_imm ADDS_64S_addsub_imm SUB_64_addsub_imm SUBS_64S_addsub_imm
                ADD_64_addsub_ext ADDS_64S_addsub_ext SUB_64_addsub_ext SUBS_64S_addsub_ext
                AND_32_log_imm ORR_32_log_imm EOR_32_log_imm ANDS_32S_log_imm
                AND_64_log_imm ORR_64_log_imm EOR_64_log_imm ANDS_64S_log_imm)
            values='{"SP":"0000000100000010","SP_ADD32":"0000000000000020","SP_SUB32":"0000000000000000","SP_ADD64":"0000000100000020","SP_SUB64":"0000000100000000","NZCV_SUBS32":"0110","NZCV_SUBS64":"0010","SP_AND":"0000000000000000","SP_ORR32":"00000000000000ff","SP_ORR64":"00000001000000ff","SP_EOR32":"000000000000005a","SP_EOR64":"000000010000005a","NZCV_ANDS":"0000"}'
        elif [[ $1 == --vz-формы-с-переносом-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-carry-el0
            options+=(-DFUMA_CARRY_EL0)
            words=(1a0a012b 3a0a012b 5a0a012b 7a0a012b 9a0a012b ba0a012b da0a012b fa0a012b)
            paths=(ADC_32_addsub_carry ADCS_32_addsub_carry SBC_32_addsub_carry SBCS_32_addsub_carry
                ADC_64_addsub_carry ADCS_64_addsub_carry SBC_64_addsub_carry SBCS_64_addsub_carry)
            values='{"ADC":"0000000000000000","ADCS":"0000000000000000","SBC32":"00000000ffffffff","SBC64":"ffffffffffffffff","NZCV":{"ADC":"1011","ADCS":"0110","SBC":"0001","SBCS":"1000"}}'
        elif [[ $1 == --vz-cssc-отказы-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-cssc-el0
            options+=(-DFUMA_CSSC_EL0)
            expected_ec=0
            control_ec=24
            words=(5ac0192b 5ac01d2b 5ac0212b dac0192b dac01d2b dac0212b)
            paths=(CTZ_32_dp_1src CNT_32_dp_1src ABS_32_dp_1src CTZ_64_dp_1src CNT_64_dp_1src ABS_64_dp_1src)
            values='{}'
        fi
        if [[ $1 == --vz-32-битные-формы-el0 || $1 == --vz-логические-формы-el0 || $1 == --vz-однооперандные-формы-el0 || $1 == --vz-cssc-отказы-el0 || $1 == --vz-формы-с-переносом-el0 || $1 == --vz-формы-со-стеком-el0 || $1 == --vz-арифметика-со-сдвигом-el0 || $1 == --vz-битовые-поля-el0 || $1 == --vz-условные-формы-el0 || $1 == --vz-умножение-и-деление-el0 || $1 == --vz-память-el0 || $1 == --vz-индексация-el0 || $1 == --vz-смещения-el0 || $1 == --vz-пары-el0 || $1 == --vz-литералы-и-ldtr-el0 || $1 == --vz-переходы-el0 || $1 == --vz-регистровые-переходы-el0 || $1 == --vz-адреса-pc-el0 || $1 == --vz-переменные-сдвиги-el0 || $1 == --vz-crc-el0 || $1 == --vz-extr-el0 || $1 == --vz-упорядоченная-память-el0 || $1 == --vz-lor-el0 || $1 == --vz-flagm-el0 || $1 == --vz-pauth-данные-el0 || $1 == --vz-pac-переходы-el0 || $1 == --vz-pauth-lr-отказы-el0 || $1 == --vz-tev-отказ-el0 || $1 == --vz-возвраты-исключений-el0 || $1 == --vz-возвраты-исключений-el1 || $1 == --vz-hbc-отказ-el0 ]]; then
            profile='{}'
            if [[ $# == 2 ]]; then
                [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
                words_json=$(jq -cn '$ARGS.positional' --args "${words[@]}")
                names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
                if [[ ${#graph_instructions[@]} -gt 0 ]]; then
                    compare_graph_probe_words "$stem" "$1" "${words[@]}" \
                        < <(printf '%s\n' "${graph_instructions[@]}")
                fi
                profile=$(jq -ce --argjson names "$names_json" \
                    --slurpfile words <(printf '%s\n' "$words_json") \
                    -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS")
            fi
        elif [[ $1 == --vz-chkfeat-el0 ]]; then
            source="$source_dir/проба-bfc-el0.S"
            stem=vz-chkfeat-el0
            options+=(-DFUMA_CHKFEAT_EL0)
            words=(d503251f d503251f d503251f)
            values='{"X16":["0000000000000000","0000000000000001","ffffffffffffffff"]}'
            if [[ $# == 2 ]]; then
                [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
                profile=$(jq -ce --arg word d503251f --argjson path '["A64","control","hints","CHKFEAT_HF_hints"]' \
                    -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS" | jq -ce '{"кодировка":.}')
            fi
        fi
        assemble_source "$stem" "$source" ${options[@]+"${options[@]}"} "-DFUMA_REGISTER_EXPECTED_EC=$expected_ec"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v words="${words[*]}" -v body_only="$body_only" '
                BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                /<first_access>:/ { in_body = 1 }
                /<report>:/ { in_body = 0 }
                (!body_only || in_body) && ($2 in wanted) { print $2 }' | cmp <(printf '%s\n' "${words[@]}") -
        case "$1" in
            --vz-crc-el0|--vz-extr-el0|--vz-упорядоченная-память-el0|--vz-lor-el0|--vz-flagm-el0|--vz-bfc-el0|--vz-chkfeat-el0|--vz-pauth-данные-el0|--vz-fp-регистры-el0|--vz-регистры-потока-el0)
                assemble_source "$stem-control" "$source" ${options[@]+"${options[@]}"} \
                    "-DFUMA_REGISTER_EXPECTED_EC=$expected_ec" "-DFUMA_REGISTER_CONTROL_EC=$control_ec"
                expect_vz_shutdown "$output/$stem-control.Image" "$output/$stem-control.stdout"
                ;;
            *)
                assemble_source "$stem-control" "$source" ${options[@]+"${options[@]}"} "-DFUMA_REGISTER_EXPECTED_EC=$control_ec"
                expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
                ;;
        esac
        if [[ $# == 2 ]]; then
            printf '%s\n' "${words[@]}" | jq -Rn --arg scenario "$1" --argjson level "$receipt_level" --argjson ec "$expected_ec" --argjson values "$values" --argjson profile "$profile" \
                --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":$scenario,"уровень":$level} + $profile +
                 {"слова":[inputs],"значения":$values,"образSHA256":$image,
                  "контрольSHA256":$control,"подменаОтклонена":true}
                 | if ($scenario | IN("--vz-cssc-отказы-el0","--vz-hbc-отказ-el0","--vz-pauth-lr-отказы-el0","--vz-tev-отказ-el0","--vz-возвраты-исключений-el0")) then . + {"классИсключения":$ec} else . end'
        else
            printf 'Apple VM: %s проверок инструкций подтверждены на EL0\n' "${#words[@]}"
        fi
        ;;
--vz-обмен-памятью|--vz-обмен-lse|--vz-обмен-lor-без-областей|--vz-конкуренция-cas)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        stem=vz-ordered-message
        options=()
        lor=false
        contention=false
        lse=false
        source="$source_dir/проба-обмена-vz.S"
        control_option=-DFUMA_MESSAGE_BAD_PAYLOAD
        if [[ $1 == --vz-обмен-lor-без-областей ]]; then
            stem=vz-lor-message
            options+=(-march=armv8.4-a -DFUMA_MESSAGE_LOR_WITHOUT_REGIONS)
            lor=true
        elif [[ $1 == --vz-обмен-lse ]]; then
            stem=vz-lse-message
            options+=(-march=armv8.1-a -DFUMA_MESSAGE_LSE)
            lse=true
            if [[ $# == 2 ]]; then
                [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
                compare_graph_probe_words "$stem" "$1" f876829f f8bf0297 \
                    < <(printf '%s\n' 'swpl x22 xzr [x20]' 'ldadda xzr x23 [x20]')
            fi
        elif [[ $1 == --vz-конкуренция-cas ]]; then
            stem=vz-cas-contention
            source="$source_dir/проба-атомарного-обмена-vz.S"
            options+=(-march=armv8.4-a)
            control_option=-DFUMA_CAS_BAD_PAIR
            contention=true
            if [[ $# == 2 ]]; then
                [[ -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
                compare_graph_probe_words "$stem" "$1" c8e8fe6c 4868fe8c \
                    < <(printf '%s\n' 'casal x8 x12 [x19]' 'caspal x8 x9 x12 x13 [x20]')
            fi
        fi
        assemble_source "$stem" "$source" ${options[@]+"${options[@]}"}
        assemble_source "$stem-control" "$source" ${options[@]+"${options[@]}"} "$control_option"
        if [[ "$contention" == true ]]; then
            "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
                awk '$2 == "c8e8fe6c" || $2 == "4868fe8c" { print $2 }' |
                cmp <(printf '%s\n' c8e8fe6c 4868fe8c) -
        fi
        if [[ "$lse" == true ]]; then
            "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
                awk '$2 == "f876829f" || $2 == "f8bf0297" { print $2 }' |
                cmp <(printf '%s\n' f876829f f8bf0297) -
        fi
        image="$output/$stem.Image"
        control="$output/$stem-control.Image"
        bounded "$output/vz" --проверить-arm64 "$image" --два-vcpu > "$output/$stem.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$stem.stdout"
        for variant in одно-ядро подмена; do
            status=0
            if [[ "$variant" == одно-ядро ]]; then
                args=("$image")
            else
                args=("$control" --два-vcpu)
            fi
            bounded "$output/vz" --проверить-arm64 "${args[@]}" \
                > "$output/$stem-$variant.stdout" 2> "$output/$stem-$variant.stderr" || status=$?
            [[ "$status" == 4 && ! -s "$output/$stem-$variant.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$stem-$variant.stderr"
        done
        if [[ $# == 2 ]]; then
            jq -cn --arg scenario "$1" --argjson lor "$lor" --argjson lse "$lse" --argjson contention "$contention" \
                --arg image "$(shasum -a 256 < "$image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$control" | cut -d' ' -f1)" \
                '{"сценарий":$scenario,"vCPU":2,"уровень":1,"раундов":4096,
                  "память":"Normal Write-Back Inner Shareable","образSHA256":$image,
                  "контрольSHA256":$control,"одноЯдроОтклонено":true,"подменаОтклонена":true}
                 + (if $lor then {"LORID_EL1":"0000000000000000","областиLOR":0,"дескрипторыLOR":0} else {} end)
                 + (if $lse then {"слова":["f876829f","f8bf0297"],"публикация":"SWPL","наблюдение":"LDADDA"} else {} end)
                 + (if $contention then {"слова":["c8e8fe6c","4868fe8c"],"победителейНаОперацию":1,
                                        "проверкаПарыПобедителя":true,"проверкаВозвратаПроигравшего":true}
                    else {} end)'
        elif [[ "$contention" == true ]]; then
            printf 'Apple VM: 4096 раундов конкуренции CASAL и CASPAL на двух vCPU\n'
        elif [[ "$lse" == true ]]; then
            printf 'Apple VM: 4096 передач через SWPL и LDADDA на двух vCPU\n'
        elif [[ "$lor" == true ]]; then
            printf 'Apple VM: 4096 передач через STLLR и LDLAR на двух vCPU без областей LOR\n'
        else
            printf 'Apple VM: 4096 передач через STLR и LDAR на двух vCPU\n'
        fi
        ;;
--vz-счётчики-el0|--vz-физический-таймер-el0|--vz-виртуальный-таймер-el0|--vz-кэш-el0|--vz-rctx-el0|--vz-обслуживание-кэша-el0|--vz-кэш-pou-el0|--vz-запрет-tpidrro-el0)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        source="$source_dir/проба-счётчиков-el0.S"
        stem=vz-counters-el0
        options=()
        expected_ec=24
        control_ec=0
        words=(d53be003 d53be023 d53be043)
        if [[ $1 == --vz-физический-таймер-el0 ]]; then
            stem=vz-physical-timer-el0
            options+=(-DFUMA_PHYSICAL_TIMER)
            words=(d53be223 d51be23f d53be243 d51be25f d53be203 d51be21f)
        elif [[ $1 == --vz-виртуальный-таймер-el0 ]]; then
            stem=vz-virtual-timer-el0
            options+=(-DFUMA_VIRTUAL_TIMER)
            words=(d53be323 d51be33f d53be343 d51be35f d53be303 d51be31f)
        elif [[ $1 == --vz-кэш-el0 ]]; then
            stem=vz-cache-el0
            options+=(-DFUMA_CACHE_EL0)
            words=(d53b0022 d50b7423)
        elif [[ $1 == --vz-rctx-el0 ]]; then
            stem=vz-rctx-el0
            options+=(-march=armv8.5-a+predres -DFUMA_RCTX_EL0)
            words=(d50b7383 d50b73e3 d50b73a3)
        elif [[ $1 == --vz-обслуживание-кэша-el0 ]]; then
            stem=vz-cache-maintenance-el0
            options+=(-march=armv8.5-a -DFUMA_CACHE_MAINTENANCE_EL0)
            words=(d50b7a23 d50b7e23 d50b7c23 d50b7d23)
        elif [[ $1 == --vz-кэш-pou-el0 ]]; then
            stem=vz-cache-pou-el0
            options+=(-DFUMA_CACHE_POU_EL0)
            words=(d50b7b23 d50b7523)
        elif [[ $1 == --vz-запрет-tpidrro-el0 ]]; then
            source="$source_dir/проба-регистров-потока-el0.S"
            stem=vz-tpidrro-rejection-el0
            options+=(-DFUMA_TPIDRRO_REJECTION)
            expected_ec=0
            control_ec=24
            words=(d51bd07f)
        fi
        assemble_source "$stem" "$source" ${options[@]+"${options[@]}"} -DFUMA_COUNTER_EXPECTED_EC="$expected_ec"
        expect_vz_shutdown "$output/$stem.Image" "$output/$stem.stdout"
        "$llvm_bin/llvm-objdump" -d "$output/$stem.o" |
            awk -v words="${words[*]}" 'BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                $2 in wanted { print $2 }' | cmp <(printf '%s\n' "${words[@]}") -
        assemble_source "$stem-control" "$source" ${options[@]+"${options[@]}"} -DFUMA_COUNTER_EXPECTED_EC="$control_ec"
        expect_vz_timeout "$output/$stem-control.Image" "$output/$stem-control.stdout" "$output/$stem-control.stderr"
        if [[ $# == 2 ]]; then
            printf '%s\n' "${words[@]}" | jq -Rn --arg scenario "$1" --argjson ec "$expected_ec" \
                --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$stem-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":$scenario,"уровеньОтказа":0,"уровеньОбработчика":1,"классИсключения":$ec,
                  "слова":[inputs],"образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true}'
        else
            printf 'Apple VM: %s системных доступов на EL0 дали исключения класса 0x%02x\n' "${#words[@]}" "$expected_ec"
        fi
        ;;
--vz-ldtr-права-el1)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ) ]] || exit 2
        build_vz
        source="$source_dir/проба-прав-ldtr-el1.S"
        words=(385f092b 38df092b 389f092b 785f092b 78df092b 789f092b b85f092b b89f092b
            f85f092b 381f0930 781f0930 b81f0930 f81f0930)
        paths=(LDTRB_32_ldst_unpriv LDTRSB_32_ldst_unpriv LDTRSB_64_ldst_unpriv LDTRH_32_ldst_unpriv
            LDTRSH_32_ldst_unpriv LDTRSH_64_ldst_unpriv LDTR_32_ldst_unpriv LDTRSW_64_ldst_unpriv
            LDTR_64_ldst_unpriv STTRB_32_ldst_unpriv STTRH_32_ldst_unpriv STTR_32_ldst_unpriv
            STTR_64_ldst_unpriv)
        assemble_source vz-unpriv-permission "$source" -DFUMA_UNPRIV_DFSC=13
        expect_vz_shutdown "$output/vz-unpriv-permission.Image" "$output/vz-unpriv-permission.stdout"
        "$llvm_bin/llvm-objdump" -d "$output/vz-unpriv-permission.o" |
            awk -v words="${words[*]}" 'BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                $2 in wanted { print $2 }' | cmp <(printf '%s\n' "${words[@]}") -
        assemble_source vz-unpriv-permission-control "$source" -DFUMA_UNPRIV_DFSC=14
        expect_vz_timeout "$output/vz-unpriv-permission-control.Image" "$output/vz-unpriv-permission-control.stdout" "$output/vz-unpriv-permission-control.stderr"
        assemble_source vz-unpriv-alias "$source" -DFUMA_UNPRIV_ALIAS
        expect_vz_shutdown "$output/vz-unpriv-alias.Image" "$output/vz-unpriv-alias.stdout"
        "$llvm_bin/llvm-objdump" -d "$output/vz-unpriv-alias.o" |
            awk -v words="${words[*]}" 'BEGIN { n = split(words, codes); for (i=1; i<=n; i++) wanted[codes[i]]=1 }
                $2 in wanted { print $2 }' | cmp <(printf '%s\n' "${words[@]}") -
        assemble_source vz-unpriv-alias-control "$source" -DFUMA_UNPRIV_ALIAS -DFUMA_UNPRIV_ALIAS_DENIED
        expect_vz_timeout "$output/vz-unpriv-alias-control.Image" "$output/vz-unpriv-alias-control.stdout" "$output/vz-unpriv-alias-control.stderr"
        if [[ $# == 2 ]]; then
            names_json=$(jq -cn '$ARGS.positional' --args "${paths[@]}")
            jq -ce --argjson names "$names_json" \
                --slurpfile words <(jq -cn '$ARGS.positional' --args "${words[@]}") \
                -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS" |
                jq -ce --arg image "$(shasum -a 256 < "$output/vz-unpriv-permission.Image" | cut -d' ' -f1)" \
                    --arg control "$(shasum -a 256 < "$output/vz-unpriv-permission-control.Image" | cut -d' ' -f1)" \
                    --arg allowed "$(shasum -a 256 < "$output/vz-unpriv-alias.Image" | cut -d' ' -f1)" \
                    --arg aliasControl "$(shasum -a 256 < "$output/vz-unpriv-alias-control.Image" | cut -d' ' -f1)" \
                    '. + {"сценарий":"--vz-ldtr-права-el1","уровеньОтказа":1,"уровеньОбработчика":1,
                      "классИсключения":37,"кодОтказа":13,"AP":"00","UAO":0,"обычныйДоступ":41,
                      "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true,
                      "разрешённыйДоступ":{"уровень":1,"AP":"01","UAO":0,"подменаОтклонена":true,
                        "образSHA256":$allowed,"контрольSHA256":$aliasControl}}'
        else
            printf 'Apple VM: 13 форм LDTR/STTR на EL1 отказали при AP=00 и прошли при AP=01\n'
        fi
        ;;
--vz-daif-el0)
    [[ $# == 1 || ( $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ) ]] || exit 2
        build_vz
        source="$source_dir/проба-daif-el0.S"
        assemble_source vz-daif-el0 "$source" -DFUMA_DAIF_EXPECTED_EC=24
        expect_vz_shutdown "$output/vz-daif-el0.Image" "$output/vz-daif-el0.stdout"
        assemble_source vz-daif-el0-control "$source" -DFUMA_DAIF_EXPECTED_EC=0
        expect_vz_timeout "$output/vz-daif-el0-control.Image" "$output/vz-daif-el0-control.stdout" "$output/vz-daif-el0-control.stderr"
        if [[ $# == 2 ]]; then
            "$llvm_bin/llvm-objdump" -d "$output/vz-daif-el0.o" |
                awk '$2 == "d50342df" || $2 == "d50342ff" {print $2}' |
                cmp <(printf 'd50342df\nd50342ff\n') -
            path='["A64","control","pstate","MSR_SI_pstate"]'
            for word in d50342df d50342ff; do
                jq -ce --arg word "$word" --argjson path "$path" \
                    -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS" || exit 1
            done | jq -ce -s --arg image "$(shasum -a 256 < "$output/vz-daif-el0.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/vz-daif-el0-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-daif-el0","уровеньОтказа":0,"уровеньОбработчика":1,"классИсключения":24,
                  "UMA":"0","образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true,"кодировки":.}'
        else
            printf 'Apple VM: DAIFSet и DAIFClr при UMA=0 дали исключения класса 0x18 на EL0\n'
        fi
        ;;
    --vz-bfm)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция && -f ${FUMA_A64_GRAPH_FORMS:-} ) ]] || exit 2
        build_vz
        assemble vz-bfm -DFUMA_VZ -DFUMA_EXPECTED=11 -DFUMA_VZ_BFM -DFUMA_EXPECTED_BFM32=0xfffff07f
        expect_vz_shutdown "$output/vz-bfm.Image" "$output/vz-bfm.stdout"
        assemble vz-bfm-control -DFUMA_VZ -DFUMA_EXPECTED=11 -DFUMA_VZ_BFM -DFUMA_EXPECTED_BFM32=0xfffff07e
        expect_vz_timeout "$output/vz-bfm-control.Image" "$output/vz-bfm-control.stdout" "$output/vz-bfm-control.stderr"
        if [[ $# == 2 ]]; then
            "$llvm_bin/llvm-objdump" -d "$output/vz-bfm.o" |
                awk '$2 == "331913e0" || $2 == "b35913e1" {print $2}' |
                cmp <(printf '331913e0\nb35913e1\n') -
            codes=$(
                jq -ce --arg word 331913e0 --argjson path '["A64","dpimm","bitfield","BFM_32M_bitfield"]' \
                    -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS"
                jq -ce --arg word b35913e1 --argjson path '["A64","dpimm","bitfield","BFM_64M_bitfield"]' \
                    -f "$source_dir/сверить-кодировку-a64.jq" "$FUMA_A64_GRAPH_FORMS"
            )
            jq -ce -s --arg image "$(shasum -a 256 < "$output/vz-bfm.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/vz-bfm-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-bfm","уровень":1,"эффект":"чистое-вычисление",
                  "образSHA256":$image,"контрольSHA256":$control,"подменаОтклонена":true,"кодировки":.}' <<< "$codes"
        else
            printf 'Apple VM: BFM 32 и 64 на EL1, подмена ожидания отклонена\n'
        fi
        ;;
    --vz-crc32)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        disk=$(mktemp "$output/vz-crc32.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_VZ_CPU -DFUMA_EXPECTED=23)
        direct=false
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            generated_word=$(jq -er -L "$source_dir" --argjson encode true \
                -f "$source_dir/сверить-crc32-vz.jq" "$FUMA_A64_GRAPH_FORMS")
            [[ "$generated_word" == 1ace418c ]]
            common+=("-DFUMA_CRC32B_WORD=0x$generated_word")
            direct=true
        fi
        assemble vz-crc32 -march=armv8-a+crc "${common[@]}" -DFUMA_CRC_FEATURE=1
        local_disassembly=$("$llvm_bin/llvm-objdump" -d "$output/vz-crc32.o")
        psci_words=$(printf '%s\n' "$local_disassembly" | awk '
            $3 == "hvc" {print earlier, previous, $2}
            $1 ~ /^[0-9a-f]+:$/ {earlier = previous; previous = $2}')
        [[ "$psci_words" == "d2800100 f2b08000 d4000002" ]]
        word=$(printf '%s\n' "$local_disassembly" | awk '$3 == "crc32b" {print $2}')
        [[ "$word" == 1ace418c ]]
        printf 5 > "$disk"
        truncate -s 4096 "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-crc32.Image" "$disk" --запись \
            > "$output/vz-crc32.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-crc32.stdout"
        # CRC-32/ISO-HDLC для ASCII "123456789" в порядке байтов little-endian.
        dd if="$disk" bs=1 skip=568 count=4 2>/dev/null | cmp <(printf '\046\071\364\313') -
        assemble vz-crc32-control -march=armv8-a+crc "${common[@]}" -DFUMA_CRC_FEATURE=15
        printf 5 > "$disk"
        truncate -s 4096 "$disk"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-crc32-control.Image" "$disk" --запись \
            > "$output/vz-crc32-control.stdout" 2> "$output/vz-crc32-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-crc32-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-crc32-control.stderr"
        cmp "$disk" <(printf 5; head -c 4095 /dev/zero)
        if [[ ${2:-} == --квитанция ]]; then
            jq -cn --arg word "$word" --argjson direct "$direct" \
                --arg image "$(shasum -a 256 < "$output/vz-crc32.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/vz-crc32-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-crc32","слово":$word,"образSHA256":$image,"контрольSHA256":$control,
                  "уровень":1,"вход":"123456789","результат":"cbf43926","подменаОтклонена":true}
                  | . + {"остановкаPSCI":{"функция":"84000008","слово":"d4000002"}}
                  | if $direct then . + {"прямаяКодировка":true} else . end'
        else
            printf 'ARM64 CRC32B: cbf43926, несовпадение признака отклонено\n'
        fi
        ;;
    --vz-fp16-отказы-el1)
        [[ $# == 1 && -f ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        source="$source_dir/проба-отказа-fp16-el1.S"
        codes=$(jq -e -L "$source_dir" -f "$source_dir/кодировать-fp16-vz.jq" "$FUMA_A64_GRAPH_FORMS")
        words=$(jq -er '.[]."слово" | select(test("^[0-9a-f]{8}$"))' <<< "$codes")
        assemble_source vz-fp16-el1-fadd "$source" -DFP16_WORD=0x4e22d420 -DEXPECTED_COUNT=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-fp16-el1-fadd.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        positive_hash=$(shasum -a 256 < "$output/vz-fp16-el1-fadd.Image" | cut -d' ' -f1)
        while IFS= read -r word; do
            image="vz-fp16-el1-$word"
            assemble_source "$image" "$source" "-DFP16_WORD=0x$word" -DEXPECTED_COUNT=1
            bounded "$output/vz" --проверить-arm64 "$output/$image.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            assemble_source "$image-control" "$source" "-DFP16_WORD=0x$word" -DEXPECTED_COUNT=1 -DFUMA_BAD_SYS_AVAILABILITY
            expect_vz_timeout "$output/$image-control.Image" "$output/$image-control.stdout" "$output/$image-control.stderr"
            jq -cn --arg word "$word" --arg positive "$positive_hash" \
                --arg image "$(shasum -a 256 < "$output/$image.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$image-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-fp16-отказы-el1","слово":$word,
                  "образSHA256":$image,"контрольSHA256":$control,"faddSHA256":$positive,
                  "уровеньОтказа":1,"уровеньОбработчика":1,"классИсключения":0}'
        done <<< "$words"
        ;;
    --vz-fp16-отказы)
        [[ $# == 1 && -n ${FUMA_A64_GRAPH_FORMS:-} ]] || exit 2
        build_vz
        disk=$(mktemp "$output/vz-fp16.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_EXPECTED=23)
        codes=$(jq -e -L "$source_dir" -f "$source_dir/кодировать-fp16-vz.jq" "$FUMA_A64_GRAPH_FORMS")
        words=$(jq -er '.[]."слово" | select(test("^[0-9a-f]{8}$"))' <<< "$codes")
        assemble vz-fp16-fadd "${common[@]}" -DFUMA_FP16_PROBE_WORD=0x4e22d420 -DFUMA_EL0_TRAP=0
        printf 5 > "$disk"
        truncate -s 4096 "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-fp16-fadd.Image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$disk" <(printf 5; head -c 511 /dev/zero; printf '\244'; head -c 3583 /dev/zero)
        positive_hash=$(shasum -a 256 < "$output/vz-fp16-fadd.Image" | cut -d' ' -f1)
        while IFS= read -r word; do
            image="vz-fp16-$word"
            assemble "$image" "${common[@]}" "-DFUMA_FP16_PROBE_WORD=0x$word" -DFUMA_EL0_TRAP=0
            printf 5 > "$disk"
            truncate -s 4096 "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/$image.Image" "$disk" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            executed=false
            if cmp -s "$disk" <(printf 5; head -c 511 /dev/zero; printf '\244'; head -c 3583 /dev/zero); then
                executed=true
            else
                cmp "$disk" <(printf 5; head -c 511 /dev/zero; printf '\243'; head -c 3583 /dev/zero)
            fi
            assemble "$image-control" "${common[@]}" "-DFUMA_FP16_PROBE_WORD=0x$word" -DFUMA_EL0_TRAP=24
            printf 5 > "$disk"
            truncate -s 4096 "$disk"
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$image-control.Image" "$disk" --запись \
                > "$output/$image-control.stdout" 2> "$output/$image-control.stderr" || status=$?
            [[ "$status" == 4 && ! -s "$output/$image-control.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$image-control.stderr"
            cmp "$disk" <(printf 5; head -c 4095 /dev/zero)
            jq -cn --arg word "$word" --arg positive "$positive_hash" --argjson executed "$executed" \
                --arg image "$(shasum -a 256 < "$output/$image.Image" | cut -d' ' -f1)" \
                --arg control "$(shasum -a 256 < "$output/$image-control.Image" | cut -d' ' -f1)" \
                '{"сценарий":"--vz-fp16-отказы","слово":$word,
                  "образSHA256":$image,"контрольSHA256":$control,"faddSHA256":$positive}
                  + (if $executed then {"уровеньИсполнения":0}
                     else {"уровеньОтказа":0,"классИсключения":0} end)'
        done <<< "$words"
        ;;
    --vz-shl)
        [[ $# == 1 ]] || exit 2
        build_vz
        disk=$(mktemp "$output/vz-shl.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_VZ_CPU -DFUMA_EXPECTED=23)
        for shift in 1 2; do
            image="vz-shl-$shift"
            witness=$(jq -ce --arg shift "$shift" '
              [."проверки"[] | select(."сценарий" == "--vz-shl" and ."вариант" == $shift)]
              | select(length == 1) | .[0]' "$source_dir/свидетельства-a64.json")
            assemble "$image" "${common[@]}" "-DFUMA_VZ_SIMD_SHIFT=$shift"
            check_system_accesses "$image" --vz-shl захват
            "$llvm_bin/llvm-objdump" -d "$output/$image.o" | awk '$3 == "shl" {print $2}' |
                cmp <(jq -er '."словоПроверки" | select(test("^[0-9a-f]{8}$"))' <<< "$witness") -
            printf 5 > "$disk"
            truncate -s 4096 "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/$image.Image" "$disk" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            jq -er '."ожидание" | select(test("^[0-9a-f]{8}( [0-9a-f]{8}){3}$"))' <<< "$witness" |
                /usr/bin/perl -ane 'print pack("V4", map { hex($_) } @F)' |
                cmp - <(dd if="$disk" bs=1 skip=576 count=16 2>/dev/null)
        done
        printf 'ARM64 SHL: сдвиги 1 и 2 подтверждены по четырём элементам\n'
        ;;
    --vz-дерево-устройств)
        [[ $# == 1 || ( $# == 2 && ( $2 == --квитанция-ram || $2 == --квитанция-gic ) ) ]] || exit 2
        fdt_flags=(-DFUMA_VZ_FDT)
        case ${2:-} in
            --квитанция-ram) fdt_flags+=(-DFUMA_VZ_FDT_RAM_RECEIPT) ;;
            --квитанция-gic) fdt_flags+=(-DFUMA_VZ_FDT_GIC_RECEIPT) ;;
        esac
        build_vz
        assemble vz-fdt -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_EXPECTED=23 "${fdt_flags[@]}"
        disk=$(mktemp "$output/vz-fdt.XXXXXXXX")
        trap 'rm -f -- "$disk" "$disk.dtb"' EXIT
        printf 5 > "$disk"
        truncate -s 32768 "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-fdt.Image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        dd if="$disk" of="$disk.dtb" bs=512 skip=1 count=32 2>/dev/null
        if [[ ${2:-} == --квитанция-ram ]]; then
            [[ $(fdtget -t u "$disk.dtb" / '#address-cells') == 2 ]]
            [[ $(fdtget -t u "$disk.dtb" / '#size-cells') == 2 ]]
            ram=$(fdtget -t u "$disk.dtb" /memory reg)
            ranges=$(od -An -v -tu4 -j 16352 -N 32 "$disk.dtb")
            size=$(wc -c < "$output/vz-fdt.Image")
            jq -en --arg ram "$ram" --arg ranges "$ranges" --argjson size "$size" '
                def cells: [scan("[0-9]+") | tonumber];
                ($ram | cells) as $m | ($ranges | cells) as $r
                | if ($m | length) != 4 or ($r | length) != 8
                    or $r[3] != 0 or $r[2] != $size or $r[7] != 0
                    or $r[6] < 40 or $r[6] > 16352 then
                    error("Неверная квитанция RAM Apple VM")
                  else {"RAM":{"начало":$m[:2],"длина":$m[2:]},
                        "образ":{"начало":[$r[1],$r[0]],"длина":[$r[3],$r[2]]},
                        "дерево":{"начало":[$r[5],$r[4]],"длина":[$r[7],$r[6]]}}
                  end'
            exit
        fi
        compatible=$(fdtget -t s "$disk.dtb" /gic compatible)
        registers=$(fdtget -t x "$disk.dtb" /gic reg)
        if [[ ${2:-} == --квитанция-gic ]]; then
            [[ "$compatible" == arm,gic-v3 && "$registers" == '0 10000000 '* ]]
            typer=$(od -An -v -tu4 -j 16380 -N 4 "$disk.dtb" | tr -d '[:space:]')
            jq -en --argjson typer "$typer" '{"GICD_TYPER":$typer}'
            exit
        fi
        interrupts=$(fdtget -t x "$disk.dtb" /timer interrupts)
        printf 'GIC compatible: %s\nGIC reg: %s\nTimer interrupts: %s\n' \
            "$compatible" "$registers" "$interrupts"
        ;;
    --vz-процессор|--vz-процессор-расширенный)
        [[ $# == 1 || ( $# == 2 && "$1" == --vz-процессор-расширенный &&
            ( "$2" == --дополнительные-id || "$2" == --полный-снимок-id || "$2" == --снимок-системных-регистров-el1 || "$2" == --управляющие || "$2" == --управляющие-и-кэш || "$2" == --управляющие-и-ctr ) ) ]] || exit 2
        build_vz
        registers=(CurrentEL MIDR_EL1 ID_AA64PFR0_EL1 ID_AA64ISAR0_EL1 ID_AA64ISAR1_EL1 ID_AA64MMFR0_EL1)
        magic=FUMAARM1
        cpu_flags=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_VZ_CPU -DFUMA_EXPECTED=23)
        if [[ "$1" == --vz-процессор-расширенный ]]; then
            magic=FUMAARM2
            cpu_flags+=(-DFUMA_VZ_CPU_EXTENDED)
            register_lists=("$source_dir/cpu-profile-extended.S.inc")
            if [[ ${2:-} == --дополнительные-id || ${2:-} == --полный-снимок-id || ${2:-} == --снимок-системных-регистров-el1 ]]; then
                magic=FUMAARM3
                cpu_flags+=(-DFUMA_VZ_CPU_EXTRA_ID)
                register_lists+=("$source_dir/cpu-profile-extra-id.S.inc")
            fi
            while read -r macro name extra; do
                [[ "$macro" == FUMA_CPU_REGISTER && "$name" =~ ^ID_AA64[A-Z0-9_]+_EL1$ && -z "$extra" ]]
                registers+=("$name")
            done < <(cat "${register_lists[@]}")
        fi
        if [[ ${2:-} == --управляющие || ${2:-} == --управляющие-и-кэш || ${2:-} == --управляющие-и-ctr ]]; then
            magic=FUMAARM4
            cpu_flags+=(-DFUMA_VZ_CPU_CONTROL)
            registers+=(CNTKCTL_EL1 CPACR_EL1 SCTLR_EL1)
        fi
        if [[ ${2:-} == --управляющие-и-кэш || ${2:-} == --управляющие-и-ctr ]]; then
            magic=FUMAARM5
            cpu_flags+=(-DFUMA_VZ_CPU_CACHE_ID)
            registers+=(CLIDR_EL1)
        fi
        if [[ ${2:-} == --управляющие-и-ctr ]]; then
            magic=FUMAARM6
            cpu_flags+=(-DFUMA_VZ_CPU_CTR)
            registers+=(CTR_EL0)
        fi
        if [[ ${2:-} == --полный-снимок-id || ${2:-} == --снимок-системных-регистров-el1 ]]; then
            case_file="$source_dir/дополнительные-регистры-id.json"
            if [[ $2 == --снимок-системных-регистров-el1 ]]; then
                case_file="$source_dir/системные-регистры-el1.json"
            fi
            jq -er '.[] | "FUMA_CPU_REGISTER " + ."кодировка"' "$case_file" > "$output/vz-cpu-more-id.inc"
            cpu_flags+=("-DFUMA_VZ_CPU_MORE_ID=\"$output/vz-cpu-more-id.inc\"")
            id_names=$(jq -er '.[]."регистр"' "$case_file")
            while IFS= read -r name; do
                registers+=("$name")
            done <<< "$id_names"
        fi
        names=$(printf '%s\n' "${registers[@]}" | jq -eRsc 'split("\n")[:-1] | select(length <= 63 and length == (unique | length))')
        assemble vz-cpu "${cpu_flags[@]}"
        if [[ -n ${case_file:-} ]]; then
            jq -r '.[] | ."слово"' "$case_file" > "$output/vz-cpu-id-expected.txt"
            "$llvm_bin/llvm-objdump" -d "$output/vz-cpu.o" |
                awk '$3 == "mrs" {print $2}' |
                tail -n "$(wc -l < "$output/vz-cpu-id-expected.txt" | tr -d '[:space:]')" |
                cmp "$output/vz-cpu-id-expected.txt" -
        fi
        disk=$(mktemp "$output/vz-cpu.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        for attempt in 1 2; do
            printf 5 > "$disk"
            truncate -s 4096 "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/vz-cpu.Image" "$disk" --запись \
                > "$output/vz-cpu-$attempt.stdout"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-cpu-$attempt.stdout"
            dd if="$disk" bs=512 skip=1 count=1 of="$output/vz-cpu-$attempt.bin" 2>/dev/null
        done
        cmp "$output/vz-cpu-1.bin" "$output/vz-cpu-2.bin"
        printf '%s' "$magic" | cmp -n 8 - "$output/vz-cpu-1.bin"
        od -An -v -tx8 -j 8 -N "$((8 * ${#registers[@]}))" "$output/vz-cpu-1.bin" |
            jq -Rs --argjson names "$names" '
              [splits("[[:space:]]+") | select(length > 0)] |
              if length != ($names | length) or any(.[]; test("^[0-9a-f]{1,16}$") | not)
              then error("Неверное представление регистров") else map(("0000000000000000" + .)[-16:]) end |
              if (.[0] != "0000000000000004" and .[0] != "0000000000000008") or .[1] == "0000000000000000"
              then error("Неверный снимок регистров")
              else to_entries | map({key: $names[.key], value}) | from_entries end'
        ;;
    --vz-запись|--vz-запись64|--vz-запись-mmu)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция ) ]] || exit 2
        build_vz
        graphs="$repo/fuma/packages/три-исполнителя"
        build_probe
        source="$graphs/ARM64/перестановка.json"
        assembly="$output/vz-write-graph.s"
        translation=$(translate_arithmetic "$source" |
            jq -ce '."результат"."значение" | fromjson')
        jq -ej '.arm64 | strings' <<< "$translation" > "$assembly"
        disk=$(mktemp "$output/vz-write.XXXXXXXX")
        trap 'rm -f -- "$disk"' EXIT
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK)
        if [[ $1 == --vz-запись-mmu ]]; then
            common+=(-DFUMA_VZ_BLOCK_MMU)
        fi
        graph_arg="-DFUMA_GRAPH=\"$assembly\""
        if [[ $1 == --vz-запись64 ]]; then
            # Вход: метка и три Int64. Выход: метка, Int64 и восьмибайтовый признак успеха.
            record_args=("${common[@]}" -DFUMA_VZ_WRITE -DFUMA_VZ_GRAPH_RECORD=0x4655 -DFUMA_EXPECTED=0)
            guest=vz-block-record
            assemble "$guest" "${record_args[@]}" "$graph_arg"
            if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
                encode_graph_binary "$translation" "$output/vz-write-graph" "$output/vz-block-record.o"
                graph_arg="-DFUMA_GRAPH_MACHINE=\"$output/vz-write-graph.bin\""
                guest=vz-block-record-machine
                assemble "$guest" "${record_args[@]}" "$graph_arg"
                compare_graph_images vz-block-record "$guest"
            fi
            cases=()
            for row in '1000000 1000000 1000000 1000001000000 1' \
                       '1000000 3 -1000000 -999999999997 1' '0 0 0 0 1' \
                       '-1000000 0 -1000000 1000000000000 1' '7 -1000000 1000000 6000000 1' \
                       '1000001 0 0 0 0' '-9223372036854775808 0 0 0 0' \
                       '0 1000001 0 0 0' '0 -1000001 0 0 0' \
                       '0 0 1000001 0 0' '0 0 -1000001 0 0' \
                       '9223372036854775807 0 0 0 0'; do
                read -r a b c expected valid <<< "$row"
                rc=0
                actual=$(printf '[%s,%s,%s]' "$a" "$b" "$c" |
                    "$probe" исполнить --определение "$source" --вход текст 2>&1) || rc=$?
                if [[ $valid == 1 ]]; then
                    [[ $rc == 0 ]]
                    jq -e --arg result "$expected" '."результат"."значение" == $result' <<< "$actual" >/dev/null
                else
                    [[ $rc == 1 ]]
                    jq -e '."код" == "диапазон-JSON"' <<< "$actual" >/dev/null
                fi
                perl -e 'print "FUMARG01", pack("q<*", @ARGV), "\xa5" x 480,
                               "FUMRES01", pack("q<*", 99, 1), "\x5a" x 488, "\x3c" x 3072' -- "$a" "$b" "$c" > "$disk"
                before=$(shasum -a 256 < "$disk" | cut -d' ' -f1)
                perl -e 'local $/; my $disk = <STDIN>;
                         substr($disk, 512, 512) = "FUMRES01" . pack("q<*", @ARGV) . ("\0" x 488);
                         print $disk' -- "$expected" "$valid" < "$disk" > "$output/vz-record-expected.raw"
                bounded "$output/vz" --проверить-arm64 "$output/$guest.Image" "$disk" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$output/vz-record-expected.raw" "$disk"
                after=$(shasum -a 256 < "$disk" | cut -d' ' -f1)
                cases+=("$(jq -cn --arg a "$a" --arg b "$b" --arg c "$c" --arg value "$expected" \
                    --argjson valid "$valid" --arg before "$before" --arg after "$after" '
                    {"аргументы":[$a,$b,$c],"значение":$value,"признакУспеха":$valid,
                     "входSHA256":$before,"дискSHA256":$after}')")
            done
            reject_record() {
                local image=$1 rc=0
                cp "$disk" "$output/vz-record-invalid.raw"
                bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись \
                    > "$output/vz-record-invalid.stdout" 2> "$output/vz-record-invalid.stderr" || rc=$?
                [[ "$rc" == 4 && ! -s "$output/vz-record-invalid.stdout" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-record-invalid.stderr"
                cmp "$output/vz-record-invalid.raw" "$disk"
            }
            # После записи отказа сохраняем существующий сектор результата в обоих контролях.
            printf BADARG01 | dd of="$disk" bs=8 count=1 conv=notrunc 2>/dev/null
            reject_record "$output/$guest.Image"
            perl -e 'print "FUMARG01", pack("q<*", 2, 3, 4)' | dd of="$disk" bs=32 count=1 conv=notrunc 2>/dev/null
            assemble vz-block-record-svc-control "${common[@]}" "$graph_arg" \
                -DFUMA_VZ_WRITE -DFUMA_VZ_GRAPH_RECORD=0x4654 -DFUMA_EXPECTED=0
            reject_record "$output/vz-block-record-svc-control.Image"
            cp "$disk" "$output/vz-record-invalid.raw"
            memory_hashes=()
            for memory_probe in 1 2 3; do
                memory_image="vz-block-record-memory-control-$memory_probe"
                assemble "$memory_image" "${record_args[@]}" "$graph_arg" "-DFUMA_RECORD_MEMORY_CONTROL=$memory_probe"
                bounded "$output/vz" --проверить-arm64 "$output/$memory_image.Image" "$disk" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$output/vz-record-invalid.raw" "$disk"
                memory_hashes+=("$(shasum -a 256 < "$output/$memory_image.Image" | cut -d' ' -f1)")
            done
            if [[ ${2:-} == --квитанция ]]; then
                mode=$1
                graph_receipt "$source" "$assembly" "${#cases[@]}" true "$guest" |
                    jq -c --arg guest "$guest" --slurpfile cases <(printf '%s\n' "${cases[@]}") \
                        --slurpfile controls <(jq -cn '$ARGS.positional' --args "${memory_hashes[@]}") '
                        def control($index; $ec; $fsc):
                            {"классИсключения":$ec,"кодОтказа":$fsc,"дискСохранён":true,
                             "образSHA256":$controls[0][$index]};
                        . + {"virtioBlock64":$cases,"уровеньВычисления":0,"уровеньVirtIO":1,"контрольВозвратаSVC":true,
                             "границаПамятиEL0":{"страницКода":1,"байтовСтраницы":4096,"данныхЧерезПамять":false,
                                 "контрольЧтенияСектора":control(0;36;13),
                                 "контрольЗаписиКода":control(1;36;15),
                                 "контрольИсполненияИзRAM":control(2;32;13)}}
                        | if $guest == "vz-block-record-machine" then . + {"прямаяКодировка":true} else . end'
            else
                printf 'VirtIO PCI Int64: %s записей, проверены метки и три отказа доступа с EL0\n' "${#cases[@]}"
            fi
            exit 0
        fi
        common+=("$graph_arg")
        receipts=()
        for case_row in '2:11:47' '5:23:95'; do
            IFS=: read -r operand expected replay <<< "$case_row"
            for pair in "$operand:$expected" "$expected:$replay"; do
                IFS=: read -r input result <<< "$pair"
                actual=$(printf '[%s,3,4]' "$input" | "$probe" исполнить --определение "$source" --вход текст |
                    jq -er '."результат"."значение"')
                [[ "$actual" == "$result" ]]
            done
            assemble vz-block-write "${common[@]}" -DFUMA_VZ_WRITE "-DFUMA_EXPECTED=$expected"
            printf '%s' "$operand" > "$disk"
            truncate -s 4096 "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/vz-block-write.Image" "$disk" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            printf '%s' "$operand" > "$output/vz-write-expected.raw"
            truncate -s 4096 "$output/vz-write-expected.raw"
            printf '%b' "\\$(printf '%03o' "$expected")" |
                dd of="$output/vz-write-expected.raw" bs=1 seek=512 conv=notrunc 2>/dev/null
            cmp "$output/vz-write-expected.raw" "$disk"
            disk_hash=$(shasum -a 256 < "$disk" | cut -d' ' -f1)
            assemble vz-block-reopen "${common[@]}" -DFUMA_VZ_SAVED_RESULT "-DFUMA_EXPECTED=$replay"
            bounded "$output/vz" --проверить-arm64 "$output/vz-block-reopen.Image" "$disk" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$output/vz-write-expected.raw" "$disk"
            if [[ ${2:-} == --квитанция ]]; then
                mode="$1:$operand:запись"
                receipts+=("$(graph_receipt "$source" "$assembly" 1 null vz-block-write |
                    jq -c --arg disk "$disk_hash" --argjson input "$operand" --argjson result "$expected" '
                        . + {"virtioBlock":{"секторВхода":0,"секторРезультата":1,
                                           "операнд":$input,"результат":$result,"дискSHA256":$disk}}')")
                mode="$1:$operand:чтение"
                receipts+=("$(graph_receipt "$source" "$assembly" 1 null vz-block-reopen |
                    jq -c --arg disk "$disk_hash" --argjson input "$expected" --argjson result "$replay" '
                        . + {"virtioBlock":{"секторВхода":1,"операнд":$input,
                                           "результат":$result,"дискSHA256":$disk}}')")
            else
                printf 'VirtIO PCI: %s → %s → сектор 1 → %s\n' "$operand" "$expected" "$replay"
            fi
        done
        printf x > "$disk"
        truncate -s 4096 "$disk"
        cp "$disk" "$output/vz-write-invalid.raw"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-block-write.Image" "$disk" --запись \
            > "$output/vz-write-invalid.stdout" 2> "$output/vz-write-invalid.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-write-invalid.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-write-invalid.stderr"
        cmp "$output/vz-write-invalid.raw" "$disk"
        if [[ ${2:-} == --квитанция ]]; then
            printf '%s\n' "${receipts[@]}"
        else
            printf 'VirtIO PCI: неверный вход отклонён, диск совпал побайтно\n'
        fi
        ;;
    --vz-блок)
        [[ $# == 1 ]]
        build_vz
        for operand in 2 5; do
            assemble "vz-block-$operand" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
                -DFUMA_VZ_BLOCK -DFUMA_EXPECTED="$((3 + 4 * operand))"
            printf '%s' "$operand" > "$output/vz-disk.raw"
            truncate -s 4096 "$output/vz-disk.raw"
            bounded "$output/vz" --проверить-arm64 "$output/vz-block-$operand.Image" "$output/vz-disk.raw" \
                > "$output/vz-block-$operand.stdout"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-block-$operand.stdout"
            printf 'VirtIO PCI: %s → %s\n' "$operand" "$((3 + 4 * operand))"
        done
        printf x > "$output/vz-disk.raw"
        truncate -s 4096 "$output/vz-disk.raw"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-block-2.Image" "$output/vz-disk.raw" \
            > "$output/vz-block-invalid.stdout" 2> "$output/vz-block-invalid.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-block-invalid.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-block-invalid.stderr"
        ;;
    --vz-metal|--vz-vulkan|--vulkan-spirv)
        [[ $# == 1 ]]
        case "$1" in
            --vz-metal)
                build_vz
                backend=vz
                option=--metal
                export_name=Metal
                ;;
            --vz-vulkan)
                prefix=${FUMA_VULKAN_PREFIX:-/opt/homebrew}
                export VK_DRIVER_FILES="${FUMA_VULKAN_ICD:-$prefix/opt/molten-vk/etc/vulkan/icd.d/MoltenVK_icd.json}"
                test -r "$VK_DRIVER_FILES"
                vulkan="$source_dir/../VZ/Vulkan"
                xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
                    -D FUMA_VZ_VULKAN -I "$vulkan" -Xcc "-I$prefix/include" -L "$prefix/lib" \
                    -Xlinker -rpath -Xlinker "$prefix/lib" "$source_dir/../VZ/Машина.swift" \
                    "$vulkan/ВычислениеVulkan.swift" -o "$output/vz-vulkan"
                codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz-vulkan"
                backend=vz-vulkan
                option=--vulkan
                export_name=Vulkan
                ;;
        esac
        build_probe
        graph="$repo/fuma/packages/три-исполнителя/ARM64/перестановка.json"
        for step in 1 2; do
            for input in 1 4; do
                plan=$(printf '{"шаг":%s,"операнд":%s}' "$step" "$input" |
                    "$probe" исполнить --определение "$repo/fuma/packages/virtio-metal-проба/определение.json" --вход текст |
                    jq -ce '."результат"."значение" | fromjson')
                result=$(jq -er '."выход"' <<< "$plan")
                if [[ "$1" != --vz-metal ]]; then
                    shader="$output/${1#--}-проба-$step.comp"
                    jq -ej '.glsl' <<< "$plan" > "$shader"
                    "${FUMA_GLSLC:-glslc}" -Werror --target-env=vulkan1.1 "$shader" -o "$shader.spv"
                    [[ "$(od -An -tx1 -N4 "$shader.spv" | tr -d '[:space:]')" == 03022307 ]]
                    if [[ "$1" == --vulkan-spirv ]]; then
                        printf 'Vulkan SPIR-V (+%s), ожидаемый выход FUMA для %s: %s\n' "$step" "$input" "$result"
                        continue
                    fi
                    shader="$shader.spv"
                else
                    shader="$output/vz-metal.metal"
                    jq -ej '.msl' <<< "$plan" > "$shader"
                fi
                expected=$(printf '[%s,3,4]' "$result" | "$probe" исполнить --определение "$graph" --вход текст |
                    jq -er '."результат"."значение"')
                assemble "${1#--}" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x107f \
                    -DFUMA_VZ_BLOCK "-DFUMA_METAL_PROBE_INPUT=$input" "-DFUMA_EXPECTED=$expected"
                bounded "$output/$backend" --проверить-arm64 "$output/${1#--}.Image" "$option" "$shader" |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                printf 'Custom VirtIO (+%s): %s → %s → %s → FUMA → %s\n' "$step" "$input" "$export_name" "$result" "$expected"
            done
        done
        ;;
    --vz-клавиатура)
        [[ $# == 1 ]]
        build_vz
        assemble vz-xhci -DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_EXPECTED=11
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-xhci.Image" --графика \
            > "$output/vz-xhci-control.stdout" 2> "$output/vz-xhci-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-xhci-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-xhci-control.stderr"
        bounded "$output/vz" --проверить-arm64 "$output/vz-xhci.Image" --клавиатура |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        assemble vz-xhci-no-doorbell -DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_EXPECTED=11 -DFUMA_XHCI_NO_DOORBELL
        assemble vz-xhci-no-port-reset -DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_EXPECTED=11 -DFUMA_XHCI_NO_PORT_RESET
        assemble vz-xhci-no-dcbaap -DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_EXPECTED=11 -DFUMA_XHCI_NO_DCBAAP
        for control in vz-xhci-no-doorbell vz-xhci-no-port-reset vz-xhci-no-dcbaap; do
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$control.Image" --клавиатура \
                > "$output/$control.stdout" 2> "$output/$control.stderr" || status=$?
            [[ "$status" == 4 && ! -s "$output/$control.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$control.stderr"
        done
        printf 'ARM64: xHCI выполнил No Op, сбросил USB-порт и выделил слот\n'
        ;;
    --vz-журнал-сеанса-из-отчётов|--vz-живой-сеанс|--vz-подготовить-живой-сеанс|--vz-графемная-правка|--vz-перенос-enter|--vz-кадры-холста|--vz-первая-полоса|--vz-сверить-историю-unix|--vz-сверить-перенос-редактора)
        [[ ( $# == 1 && $1 != --vz-сверить-историю-unix && $1 != --vz-сверить-перенос-редактора ) ||
            ( $# == 2 && $1 == --vz-сверить-перенос-редактора && $2 == /*.app && -d $2 ) ||
            ( $1 == --vz-сверить-историю-unix && ${2:-} == /* && -d $2 &&
                ( $# == 2 || ( $# == 3 && $3 == --квитанция ) ||
                  ( ( $# == 5 || ( $# == 6 && $6 == --квитанция ) ) &&
                    $3 == --записи && $4 =~ ^[1-9][0-9]*$ && $5 =~ ^[1-9][0-9]*$ ) ) ) ||
            ( $# == 2 && ( $1 == --vz-живой-сеанс || $1 == --vz-подготовить-живой-сеанс ) && $2 == /* && -f $2 && -r $2 ) ||
            ( $# == 2 && $1 == --vz-журнал-сеанса-из-отчётов && $2 == --квитанция && -n ${FUMA_A64_GRAPH_FORMS:-} ) ]] || exit 2
        if [[ ${!#} == --квитанция ]]; then exec 8>&2; else exec 8>&1; fi
        build_vz
        scratch=$(mktemp -d "$output/hid-journal.XXXXXXXX")
        stem="${scratch##*/}/hid-journal"
        build_input_graphs "$scratch"
        build_sheet_frame_probe "$scratch"
        frame_flags=()
        if [[ $1 == --vz-журнал-сеанса-из-отчётов || $1 == --vz-первая-полоса || $1 == --vz-кадры-холста ]]; then
            frame_flags+=(-DFUMA_GPU_HOLD_FRAME)
        fi
        if [[ $1 != --vz-журнал-сеанса-из-отчётов ]]; then
            frame_flags+=(-DFUMA_A64_INPUT_LF)
        fi
        editor_assemble=(assemble "$stem")
        if [[ $1 == --vz-живой-сеанс || $1 == --vz-подготовить-живой-сеанс || $1 == --vz-графемная-правка ]]; then
            editor_assemble=(assemble_editor_graphemes "$stem" "$scratch")
        fi
        "${editor_assemble[@]}" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_EXPECTED=11 -DFUMA_VZ_WRITE -DFUMA_A64_SHEET_JOURNAL -DFUMA_A64_HID_JOURNAL \
            -DFUMA_A64_HID_CHORD_JOURNAL -DFUMA_A64_SHEET_CHORD -DFUMA_A64_MIXED_JOURNAL \
            -DFUMA_A64_CANVAS_JOURNAL -DFUMA_VZ_GPU -DFUMA_A64_SHEET_DISPLAY -DFUMA_A64_SHEET_PIXELS \
            ${frame_flags[@]+"${frame_flags[@]}"} -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2 \
            "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" \
            "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"" "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\""
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            verify_sheet_image_words "$stem" "$scratch/transition.words" > "$scratch/transition.offset"
        fi
        if [[ $1 != --vz-живой-сеанс && $1 != --vz-подготовить-живой-сеанс && $1 != --vz-графемная-правка ]]; then
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
        fi
        if [[ $1 == --vz-сверить-перенос-редактора ]]; then
            /usr/bin/codesign --verify --deep --strict "$2"
            editor="$2/Contents/MacOS/fum-text-window"
            [[ -x "$editor" && -x "$2/Contents/MacOS/fum-replay-input" ]] || exit 2
            mkdir "$scratch/history"
            editor_history="$scratch/history"
            "$editor" --проверить-окно-fumos-unix --история "$editor_history" |
                cmp <(printf 'FUMA:UNIX:INPUT:WINDOW:OK\n') -
            "$editor" --экспорт-диска-fumos-unix --история "$editor_history" > "$scratch/экспорт.raw"
            if [[ $(wc -c < "$scratch/экспорт.raw") -ne 4096 ]]; then
                printf 'Неверный размер диска Unix-редактора.\n' >&2
                exit 65
            fi
            disk="$scratch/гость.raw"
            cp "$scratch/экспорт.raw" "$disk"
            # После ё вставляем A + кольцо, ставим каретку между скалярами
            # и удаляем всю графему по сохранённому диапазону UTF-8.
            /usr/bin/perl -e '
                my $input = "FUMAINP2" . pack("Q<", 5);
                $input .= pack("Q<2", 2, $_) for (0x451, 0x41, 0x030a);
                $input .= pack("Q<2", 3, 7) . pack("Q<L<2", 4, 6, 9);
                print $input, "\0" x (512 - length($input));
            ' | dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            "$editor" --повторить-ввод-fumos < "$disk" > "$scratch/эталон-unix.raw"
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$disk" "$scratch/эталон-unix.raw"

            cp "$disk" "$scratch/подмена.raw"
            printf '\000' | dd of="$scratch/подмена.raw" bs=1 seek=$((1024 + 468)) count=1 conv=notrunc 2>/dev/null
            status=0
            "$editor" --принять-диск-fumos-unix "$scratch/подмена.raw" --история "$editor_history" \
                > "$scratch/подмена.stdout" 2> "$scratch/подмена.stderr" || status=$?
            if [[ $status != 2 || -s "$scratch/подмена.stdout" ]]; then
                printf 'Импорт подменённого диска не вернул ожидаемый отказ.\n' >&2
                exit 65
            fi
            "$editor" --экспорт-диска-fumos-unix --история "$editor_history" |
                cmp "$scratch/экспорт.raw" -

            "$editor" --принять-диск-fumos-unix "$disk" --история "$editor_history" > "$scratch/импорт.txt"
            "$editor" --принять-диск-fumos-unix "$disk" --история "$editor_history" | cmp "$scratch/импорт.txt" -
            "$editor" --экспорт-диска-fumos-unix --история "$editor_history" > "$scratch/после-импорта.raw"
            cmp <(dd if="$disk" bs=512 skip=2 count=1 2>/dev/null) \
                <(dd if="$scratch/после-импорта.raw" bs=512 skip=1 count=1 2>/dev/null)
            /usr/bin/perl -0777 -ne '
                die "unexpected text/caret\n" unless substr($_, 536, 7) eq pack("C", 6) . "A\na\nё"
                    && ord(substr($_, 980, 1)) == 7;
            ' "$scratch/после-импорта.raw"
            printf 'FUMA:UNIX:VZ:EDITOR:ROUNDTRIP:OK\n'
            exit 0
        fi

        if [[ $1 == --vz-сверить-историю-unix ]]; then
            verification=$(/usr/bin/perl -MFcntl=:flock,:DEFAULT -MDigest::SHA=sha256_hex -MEncode=encode -MJSON::PP -e '
                use utf8;
                my ($dir, $output, $first, $last) = @ARGV;
                sysopen my $lock, "$dir/.fumos-unix-lock", O_RDONLY | O_NOFOLLOW or die "$!\n";
                flock $lock, LOCK_SH | LOCK_NB or die "journal busy: $!\n";
                opendir my $dh, $dir or die "$!\n";
                my $prefix = encode("UTF-8", "ввод-");
                my @files = sort grep { /^\Q$prefix\E.*\.fum$/s } readdir $dh;
                die "empty history\n" unless @files;
                $first = length $first ? 0 + $first : 1;
                $last = length $last ? 0 + $last : scalar @files;
                die "history range\n" unless $first >= 1 && $last >= $first && $last <= @files;

                sub record {
                    my ($index) = @_;
                    my $name = sprintf("%s%020d.fum", $prefix, $index);
                    sysopen my $entry, "$dir/$name", O_RDONLY | O_NOFOLLOW or die "$!\n";
                    die "not a regular record: $index\n" unless -f $entry;
                    binmode $entry or die "$!\n";
                    die "history record size: $index\n" unless read($entry, my $record, 1025) == 1024;
                    return $record;
                }

                for my $i (1 .. @files) {
                    die "history sequence: $i\n" unless $files[$i - 1] eq sprintf("%s%020d.fum", $prefix, $i);
                }
                my $previous = $first == 1 ? pack("Q<3", 0, 1, 1) . ("\0" x 488) : substr(record($first - 1), 512);
                my $base = sha256_hex($previous);
                my $hash = Digest::SHA->new(256);
                for my $index ($first .. $last) {
                    my $record = record($index);
                    my ($input, $snapshot) = unpack("a512a512", $record);
                    die "history record format: $index\n" unless substr($input, 0, 8) eq "FUMAINP2";
                    for my $file (["input", "\0" x 512], ["expected", $snapshot]) {
                        open my $disk, ">:raw", "$output/$file->[0]-$index.raw" or die "$!\n";
                        print {$disk} $input, $previous, $file->[1], "\0" x 2560 or die "$!\n";
                        close $disk or die "$!\n";
                    }
                    $hash->add($record);
                    $previous = $snapshot;
                }
                print "$first $last\n";
                print JSON::PP->new->utf8->canonical->encode({
                    схема => "fumos-unix.сверка-ввода.1",
                    основание => $first - 1,
                    последняяЗапись => $last,
                    sha256Основания => $base,
                    sha256Записей => $hash->hexdigest,
                    sha256Снимка => sha256_hex($previous),
                }), "\n";
            ' "$2" "$scratch" "${4:-}" "${5:-}")
            read -r first last <<< "$verification"
            for (( index=first; index<=last; index++ )); do
                disk="$scratch/input-$index.raw"
                if ! bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') - >&2 ||
                    ! cmp "$scratch/expected-$index.raw" "$disk" >&2; then
                    printf 'Apple VM: расхождение истории FUMOS на записи %s\n' "$index" >&2
                    exit 1
                fi
            done
            if [[ ${!#} == --квитанция ]]; then
                printf '%s\n' "${verification#*$'\n'}"
            elif [[ $# == 5 ]]; then
                printf 'FUMA:VZ:INPUT:HISTORY:OK %s %s\n' "$first" "$last"
            else
                printf 'FUMA:VZ:INPUT:HISTORY:OK %s\n' "$last"
            fi
            exit 0
        fi

        xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
            -D FUMA_FRAME_HELPER "$source_dir/ПроверкаВвода.swift" "$source_dir/ПроверкаКадра.swift" \
            -o "$scratch/window"
        codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$scratch/window"

        /usr/bin/perl -e '
            print "\0" x 512, pack("Q<3", 0, 3, 1);
            print pack("Ca60", length($_), $_) for @ARGV;
            print "\0" x (61 * 5 + 512 * 6);
        ' 'Первый лист' 'Второй лист' 'Третий лист' > "$scratch/seed.raw"
        printf '\003' | dd of="$scratch/seed.raw" bs=1 seek=$((512 + 468)) conv=notrunc 2>/dev/null
        seed_single_text() {
            /usr/bin/perl -e 'print "\0" x 512, pack("Q<3", 0, 1, 1), "\0" x (4096 - 512 - 24)' > "$1"
        }

        if [[ $1 == --vz-кадры-холста ]]; then
            build_canvas_replay_inputs "$scratch"
            for input in "$scratch"/холст-*-вход.raw; do
                canvas="${input%-вход.raw}"
                cp "$input" "$canvas-vz.raw"
                IFS= read -r frame_mode < "$canvas.кадр"
                bounded "$scratch/frame" "$output/$stem.Image" "$output/${canvas##*/}.png" \
                    "$canvas-vz.raw" "$frame_mode"
                cmp "$canvas-ожидание.raw" "$canvas-vz.raw"
            done
            live="$scratch/холст-сеанс.raw"
            cp "$scratch/холст-08-return-вход.raw" "$live"
            dd if=/dev/zero of="$live" bs=512 count=1 conv=notrunc 2>/dev/null
            bounded "$scratch/window" "$output/$stem.Image" "$live" --сеанс-холста |
                cmp <(printf 'FUMA:VZ:HID:OK\n') -
            cmp "$scratch/холст-08-return-ожидание.raw" "$live"
            for frame in "$scratch"/холст-сеанс-*.png; do
                cp "$frame" "$output/"
            done
            printf 'FUMAINP2: восемь переходов предъявлены одним сеансом, итоговый диск совпал\n'

            checkpoint="$scratch/холст-сохранение"
            mkdir "$checkpoint"
            cp "$scratch/холст-07-цикл-вход.raw" "$checkpoint/диск.raw"
            dd if=/dev/zero of="$checkpoint/диск.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            bounded "$scratch/window" "$output/$stem.Image" "$checkpoint/диск.raw" --сохранить-холст |
                cmp <(printf 'FUMA:VZ:HID:OK\n') -
            cmp "$scratch/холст-07-цикл-ожидание.raw" "$checkpoint/диск.raw"
            cp "$checkpoint/диск.raw" "$checkpoint/продолжение.raw"
            bounded "$scratch/window" "$output/$stem.Image" "$checkpoint/продолжение.raw" --возобновить-холст |
                cmp <(printf 'FUMA:VZ:HID:OK\n') -
            /usr/bin/perl -e '
                sub disk {
                    my $path = shift;
                    open my $file, "<:raw", $path or die "$path: $!";
                    local $/;
                    return <$file>;
                }
                my ($before, $full) = map { disk($_) } @ARGV;
                my $skipped = unpack("Q<", substr($before, 8, 8));
                my $total = unpack("Q<", substr($full, 8, 8));
                my $reports = substr($full, 16 + 16 * $skipped, 16 * ($total - $skipped));
                my $journal = "FUMAINP2" . pack("Q<", $total - $skipped) . $reports;
                substr($before, 0, 512) = $journal . ("\0" x (512 - length($journal)));
                substr($before, 1536, 512) = substr($full, 1024, 512);
                print $before;
            ' "$scratch/холст-07-цикл-ожидание.raw" "$scratch/холст-08-return-ожидание.raw" \
                > "$checkpoint/ожидание.raw"
            cmp "$checkpoint/ожидание.raw" "$checkpoint/продолжение.raw"
            cp "$checkpoint/холст-повтор-00.png" "$checkpoint/холст-повтор-01.png" "$output/"
            printf 'FUMAINP2: новый сеанс восстановил выбор на холсте и записал только новый Return\n'
            exit 0
        fi

        if [[ $1 == --vz-первая-полоса ]]; then
            disk="$scratch/первая-полоса.raw"
            seed_single_text "$disk"
            /usr/bin/perl -e 'print "FUMAINP2", pack("Q<3", 1, 0, 0), "\0" x 480' |
                dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            expected="$scratch/первая-полоса-ожидание.raw"
            cp "$disk" "$expected"
            dd if="$disk" of="$expected" bs=512 skip=1 seek=2 count=1 conv=notrunc 2>/dev/null
            bounded "$scratch/frame" "$output/$stem.Image" "$output/первая-полоса.png" "$disk" полоса-каретка-начало
            cmp "$expected" "$disk"

            disk="$scratch/полоса-с-переносом.raw"
            seed_single_text "$disk"
            /usr/bin/perl -e '
                print "FUMAINP2", pack("Q<9", 4, 2, 0x78, 0, 40 << 16, 0, 0, 2, 0x79), "\0" x 432;
            ' | dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            bounded "$scratch/frame" "$output/$stem.Image" "$output/полоса-с-переносом.png" "$disk" полоса-каретка-перенос

            disk="$scratch/полоса-мягкий-перенос.raw"
            /usr/bin/perl -e '
                my $text = (" " x 72) . "x";
                my $input = "FUMAINP2" . pack("Q<3", 1, 3, 71);
                my $snapshot = pack("Q<3C", 0, 1, 1, length($text)) . $text;
                $snapshot .= "\0" x (512 - length($snapshot));
                substr($snapshot, 468, 3) = pack("C3", 1, 0, 1);
                print $input, "\0" x (512 - length($input)), $snapshot, "\0" x 3072;
            ' > "$disk"
            expected="$scratch/полоса-мягкий-перенос-ожидание.raw"
            cp "$disk" "$expected"
            dd if="$disk" of="$expected" bs=512 skip=1 seek=2 count=1 conv=notrunc 2>/dev/null
            printf '\110' | dd of="$expected" bs=1 seek=$((1024 + 468)) conv=notrunc 2>/dev/null
            bounded "$scratch/frame" "$output/$stem.Image" "$output/полоса-мягкий-перенос.png" \
                "$disk" полоса-каретка-мягкий-перенос
            cmp "$expected" "$disk"
            exit 0
        fi

        if [[ $1 == --vz-перенос-enter ]]; then
            FUMA_A64_OPTION_LAYOUT="$repo/fuma/packages/раскладка-клавиатуры/опция-keyboard.json" \
                "$scratch/window" --проверить-символьные-отчёты "$scratch/пропуск-отпускания.отчёты" \
                "$scratch/пробел-отпущен-первым.отчёты" 2>"$scratch/символьные-отчёты.stderr" |
                cmp <(printf 'FUMA:VZ:TEXT:OK\n') -
            printf 'Незавершённые отчёты Apple VM при закрытии: 1. Пробел=1,Command=0,J=0\n' |
                cmp - "$scratch/символьные-отчёты.stderr"
            pause_disk="$scratch/пауза.raw"
            seed_single_text "$pause_disk"
            FUMA_A64_OPTION_LAYOUT="$repo/fuma/packages/раскладка-клавиатуры/опция-keyboard.json" \
                bounded "$scratch/window" "$output/$stem.Image" "$pause_disk" --проверить-паузу-сеанса |
                cmp <(printf 'FUMA:VZ:HID:OK\n') -
            dd if="$pause_disk" bs=1 skip=1048 count=2 2>/dev/null | cmp <(printf '\001\012') -

            close_disk="$scratch/тайм-аут-закрытия.raw"
            seed_single_text "$close_disk"
            cp "$close_disk" "$scratch/тайм-аут-закрытия-до.raw"
            close_status=0
            bounded "$scratch/window" "$output/$stem.Image" "$close_disk" --проверить-таймаут-закрытия \
                >"$scratch/тайм-аут-закрытия.stdout" 2>"$scratch/тайм-аут-закрытия.stderr" || close_status=$?
            [[ $close_status == 1 && ! -s "$scratch/тайм-аут-закрытия.stdout" ]] || exit 1
            printf 'sessionCloseTimeout\n' | cmp - "$scratch/тайм-аут-закрытия.stderr"
            cmp "$close_disk" "$scratch/тайм-аут-закрытия-до.raw"
            printf 'FUMAINP2: закрытие остановило зависшего гостя, диск прежний\n'
            for version in 1 2; do
                disk="$scratch/ввод-$version.raw"
                cp "$scratch/seed.raw" "$disk"
                if [[ $version == 2 ]]; then
                    printf '\000' | dd of="$disk" bs=1 seek=528 conv=notrunc 2>/dev/null
                fi
                /usr/bin/perl -e '
                    print "FUMAINP$ARGV[0]", pack("Q<5", 2, 0, 40 << 16, 0, 0), "\0" x 464;
                ' "$version" | dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                expected="$scratch/ожидание-$version.raw"
                cp "$disk" "$expected"
                /usr/bin/perl -e '
                    my $new = shift == 1;
                    my $text = $new ? "Первый лист" : "П\nервый лист";
                    my $snapshot = pack("Q<3", $new ? 3 : 0, $new ? 4 : 3, 1);
                    $snapshot .= pack("Ca60", length($_), $_) for ($text, "Второй лист", "Третий лист");
                    $snapshot .= "\0" x (512 - length($snapshot));
                    substr($snapshot, 468, 2) = pack("CC", $new ? 1 : 4, 0);
                    print $snapshot;
                ' "$version" | dd of="$expected" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$expected" "$disk"
                printf 'FUMAINP%s: подтверждён снимок и неизменность остальных секторов\n' "$version"
            done
            # Биты 1, 2 и 4 обозначают Пробел, левый Command и J.
            for order in 124 142 214 241 412 421; do
                disk="$scratch/аккорд-$order.raw"
                cp "$scratch/seed.raw" "$disk"
                printf '\000' | dd of="$disk" bs=1 seek=528 conv=notrunc 2>/dev/null
                /usr/bin/perl -e '
                    my @masks = (1, 3, 7);
                    push @masks, ($masks[-1] ^ $_) for split //, $ARGV[0];
                    print "FUMAINP2", pack("Q<", scalar @masks);
                    for my $mask (@masks) {
                        my @keys = (($mask & 4 ? (13) : ()), ($mask & 1 ? (44) : ()));
                        print pack("Q<C8", 0, $mask & 2 ? 8 : 0, 0, @keys, (0) x (6 - @keys));
                    }
                    print "\0" x (512 - 16 - 16 * @masks);
                ' "$order" | dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp <(dd if="$scratch/ввод-2.raw" bs=512 skip=1 2>/dev/null) \
                    <(dd if="$disk" bs=512 skip=1 2>/dev/null)
            done
            printf 'FUMAINP2: Return и шесть порядков отпускания аккорда дали одинаковый снимок\n'

            for release in пропуск-отпускания пробел-отпущен-первым; do
                release_disk="$scratch/$release.raw"
                seed_single_text "$release_disk"
                /usr/bin/perl -0777 -ne '
                    die "unexpected report count\n" unless length($_) == 7 * 16;
                    print "FUMAINP2", pack("Q<", 7), $_, "\0" x (512 - 16 - length($_));
                ' "$scratch/$release.отчёты" |
                    dd of="$release_disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$release_disk" "$scratch/$release-вход.raw"
                cp "$release_disk" "$scratch/$release-ожидание.raw"
                /usr/bin/perl -e '
                    my $snapshot = pack("Q<3", 0, 1, 1) . pack("Ca60", 2, "\nx");
                    $snapshot .= "\0" x (512 - length($snapshot));
                    substr($snapshot, 468, 1) = pack("C", 3);
                    print $snapshot;
                ' | dd of="$scratch/$release-ожидание.raw" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$release_disk" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$scratch/$release-ожидание.raw" "$release_disk"
            done
            disk="$scratch/символы.raw"
            cp "$scratch/seed.raw" "$disk"
            printf '\000' | dd of="$disk" bs=1 seek=528 conv=notrunc 2>/dev/null
            /usr/bin/perl -e '
                print "FUMAINP2", pack("Q<", 4);
                print pack("Q<2", 2, $_) for (0x78, 0x451, 0x20ac, 0x1f642);
                print "\0" x 432;
            ' | dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            expected="$scratch/символы-ожидание.raw"
            cp "$disk" "$expected"
            /usr/bin/perl -e '
                my $snapshot = pack("Q<3", 0, 3, 1);
                $snapshot .= pack("Ca60", length($_), $_) for ("Пxё€🙂ервый лист", "Второй лист", "Третий лист");
                $snapshot .= "\0" x (512 - length($snapshot));
                substr($snapshot, 468, 2) = pack("CC", 13, 0);
                print $snapshot;
            ' | dd of="$expected" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$expected" "$disk"
            printf 'FUMAINP2: символьный ввод восстановил лист и каретку\n'
            invalid="$scratch/суррогат.raw"
            cp "$scratch/seed.raw" "$invalid"
            /usr/bin/perl -e 'print "FUMAINP2", pack("Q<3", 1, 2, 0xd800), "\0" x 480' |
                dd of="$invalid" bs=512 count=1 conv=notrunc 2>/dev/null
            cp "$invalid" "$scratch/суррогат-ожидание.raw"
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$invalid" --запись-и-графика \
                > "$scratch/суррогат.stdout" 2> "$scratch/суррогат.stderr" || status=$?
            if [[ $status != 4 || -s "$scratch/суррогат.stdout" ]]; then
                printf '%s\n' 'Apple VM не подтвердила отказ на суррогате.' >&2
                exit 65
            fi
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/суррогат.stderr"
            cmp "$scratch/суррогат-ожидание.raw" "$invalid"
            printf 'FUMAINP2: суррогат отклонён, диск прежний\n'

            disk="$scratch/полоса.raw"
            seed_single_text "$disk"
            /usr/bin/perl -MJSON::PP -0777 -ne '
                my %reports = (
                    "line-break-chord" => [map([0, $_], 44 << 16, (44 << 16) | 8,
                        (44 << 24) | (13 << 16) | 8, (44 << 16) | 8, 44 << 16, 0)],
                    "escape" => [[0, 41 << 16], [0, 0]],
                    "latin-a" => [[2, 0x61]],
                    "command-keypad-enter" => [map([0, $_], 8, (40 << 16) | 8, 8, 0)],
                );
                my @reports = ([2, 0x41]);
                for my $group (@{decode_json($_)}) {
                    for my $action (@$group) {
                        die "unknown gesture: $action\n" unless exists $reports{$action};
                        push @reports, @{$reports{$action}};
                        # Проба перемещения через ё и правки в середине строки.
                        push @reports, [2, 0x451], [3, 3],
                            [2, 0x7a], [0, 42 << 16], [0, 0],
                            [0, 79 << 16], [0, 0], [0, 42 << 16], [0, 0]
                            if $action eq "latin-a";
                    }
                }
                die "input journal capacity exceeded\n" if @reports > 30;
                my $input = "FUMAINP2" . pack("Q<", scalar @reports);
                $input .= pack("Q<2", @$_) for @reports;
                print $input, "\0" x (512 - length($input));
            ' "$repo/fuma/packages/текстовый-буфер/проверка-жестов.json" |
                dd of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
            expected="$scratch/полоса-ожидание.raw"
            replay="$scratch/полоса-повтор.raw"
            cp "$disk" "$expected"
            cp "$disk" "$replay"
            /usr/bin/perl -e '
                my $snapshot = pack("Q<3", 0, 1, 1) . pack("Ca60", 4, "A\na\n");
                $snapshot .= "\0" x (512 - length($snapshot));
                substr($snapshot, 468, 1) = pack("C", 5);
                print $snapshot;
            ' | dd of="$expected" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$expected" "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$replay" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$disk" "$replay"
            printf 'FUMAINP2: одна полоса сохранила ввод и перенос строки; повтор совпал побайтно\n'
            build_unix_input_replay "$scratch" "$scratch/unix-replay"
            cp "$disk" "$scratch/unix-seed.raw"
            dd if=/dev/zero of="$scratch/unix-seed.raw" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
            "$scratch/unix-replay" < "$scratch/unix-seed.raw" > "$scratch/unix.raw"
            cmp "$disk" "$scratch/unix.raw"
            for release in пропуск-отпускания пробел-отпущен-первым; do
                "$scratch/unix-replay" < "$scratch/$release-вход.raw" > "$scratch/$release-unix.raw"
                cmp "$scratch/$release.raw" "$scratch/$release-unix.raw"
            done
            printf '%s\n' 'FUMAINP2: при пропуске отпускания J и отпускании Пробела первым получены один LF и следующий символ, диски VM и Unix совпали'
            status=0
            "$scratch/unix-replay" < "$invalid" > "$scratch/unix-invalid.raw" || status=$?
            if [[ $status != 1 || -s "$scratch/unix-invalid.raw" ]]; then
                printf '%s\n' 'Unix-повтор не подтвердил отказ на суррогате.' >&2
                exit 65
            fi
            cat "$scratch/unix-seed.raw" "$invalid" "$scratch/unix-seed.raw" |
                "$scratch/unix-replay" --stream > "$scratch/unix-stream.raw"
            {
                printf '\000'
                cat "$disk"
                printf '\001\000'
                cat "$disk"
            } | cmp - "$scratch/unix-stream.raw"
            status=0
            printf 'FUMAINP2' | "$scratch/unix-replay" --stream > "$scratch/unix-truncated.raw" || status=$?
            if [[ $status != 2 || -s "$scratch/unix-truncated.raw" ]]; then
                printf '%s\n' 'Unix-повтор не подтвердил отказ на усечённом потоке.' >&2
                exit 65
            fi
            cp "$scratch/unix-seed.raw" "$scratch/неверная-каретка.raw"
            /usr/bin/perl -0777 -i -pe '
                my $tag = pack("Q<2", 3, 3);
                my $offset = index($_, $tag, 16);
                die "missing caret report
" if $offset < 0 || $offset >= 512;
                substr($_, $offset + 8, 8) = pack("Q<", 4);
            ' "$scratch/неверная-каретка.raw"
            status=0
            "$scratch/unix-replay" < "$scratch/неверная-каретка.raw" > "$scratch/неверная-каретка-результат.raw" || status=$?
            if [[ $status != 1 || -s "$scratch/неверная-каретка-результат.raw" ]]; then
                printf '%s\n' 'Unix-повтор не подтвердил отказ на неверной каретке.' >&2
                exit 65
            fi
            printf 'FUMAINP2: Unix и Apple VM сохранили побайтно одинаковый диск\n'

            build_canvas_replay_inputs "$scratch"
            for input in "$scratch"/холст-*-вход.raw; do
                canvas="${input%-вход.raw}"
                cp "$input" "$canvas-vz.raw"
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$canvas-vz.raw" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                "$scratch/unix-replay" < "$input" > "$canvas-unix.raw"
                cmp "$canvas-ожидание.raw" "$canvas-vz.raw"
                cmp "$canvas-ожидание.raw" "$canvas-unix.raw"
            done
            printf 'FUMAINP2: восемь префиксов выбора на холсте и возврата Return совпали в VM и Unix\n'

            extended="$scratch/длинная-полоса.raw"
            /usr/bin/perl -e '
                my $input = "FUMAINP2" . pack("Q<", 16) . (pack("Q<2", 2, 0x78) x 16);
                my $seed = pack("Q<3C", 0, 1, 1, 60) . ("x" x 60);
                print $input, "\0" x (512 - length($input)), $seed, "\0" x (3584 - length($seed));
            ' > "$scratch/длинная-полоса-вход.raw"
            cp "$scratch/длинная-полоса-вход.raw" "$extended"
            "$scratch/unix-replay" < "$extended" > "$scratch/длинная-полоса-unix.raw"
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$extended" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$extended" "$scratch/длинная-полоса-unix.raw"
            /usr/bin/perl -0777 -ne '
                my $snapshot = substr($_, 1024, 512);
                die "extended snapshot\n" unless substr($snapshot, 24, 77) eq pack("C", 76) . ("x" x 76)
                    && substr($snapshot, 468, 3) eq pack("C3", 77, 0, 1);
            ' "$extended"
            restored="$scratch/длинная-полоса-продолжение.raw"
            cp "$scratch/длинная-полоса-вход.raw" "$restored"
            dd if="$extended" of="$restored" bs=512 skip=2 seek=1 count=1 conv=notrunc 2>/dev/null
            "$scratch/unix-replay" < "$restored" > "$scratch/длинная-полоса-продолжение-unix.raw"
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$restored" --запись-и-графика |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$restored" "$scratch/длинная-полоса-продолжение-unix.raw"
            /usr/bin/perl -0777 -ne '
                my $snapshot = substr($_, 1024, 512);
                die "restored extended snapshot\n" unless substr($snapshot, 24, 93) eq pack("C", 92) . ("x" x 92)
                    && substr($snapshot, 468, 3) eq pack("C3", 93, 0, 1);
            ' "$restored"
            printf 'FUMAINP2: общий снимок одной полосы расширился до 76 байт и продолжился до 92\n'
            exit 0
        fi

        if [[ $1 == --vz-графемная-правка ]]; then
            build_unix_input_replay "$scratch" "$scratch/unix-replay"
            check_live_grapheme_edit() {
                local profile=$1 mode=$2
                local live="$scratch/$profile.raw" replay="$scratch/$profile-журнал.raw"
                cp "$live" "$replay"
                FUMA_A64_OPTION_LAYOUT="$repo/fuma/packages/раскладка-клавиатуры/опция-keyboard.json" \
                    bounded "$scratch/window" "$output/$stem.Image" "$live" "$mode" |
                    cmp <(printf 'FUMA:VZ:HID:OK\n') -
                dd if="$live" of="$replay" bs=512 count=1 conv=notrunc 2>/dev/null
                "$scratch/unix-replay" < "$replay" > "$scratch/$profile-unix.raw"
                cmp "$live" "$scratch/$profile-unix.raw"
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$replay" --запись-и-графика |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$live" "$replay"
            }

            seed_single_text "$scratch/короткая.raw"
            check_live_grapheme_edit короткая --графемная-правка
            /usr/bin/perl -0777 -ne '
                my $entries = join "", map { pack("Q<2", 2, $_) } (0x41, 0x030a, 0x42);
                $entries .= pack("Q<2", 3, 0) . pack("Q<2", 3, 3) . pack("Q<L<2", 4, 0, 3) . pack("Q<2", 3, 1);
                die "unexpected grapheme edit journal\n" unless
                    substr($_, 0, 128) eq "FUMAINP2" . pack("Q<", 7) . $entries;
                die "unexpected text/caret\n" unless substr($_, 1048, 2) eq "\x01B"
                    && ord(substr($_, 1492, 1)) == 2;
            ' "$scratch/короткая.raw"

            /usr/bin/perl -e '
                my $text = ("x" x 63) . "A\xcc\x8a" . ("y" x 188);
                my $snapshot = pack("Q<3C", 0, 1, 1, length($text)) . $text;
                $snapshot .= "\0" x (512 - length($snapshot));
                substr($snapshot, 468, 3) = pack("C3", 68, 0, 1);
                print "\0" x 512, $snapshot, "\0" x 3072;
            ' > "$scratch/длинная.raw"
            check_live_grapheme_edit длинная --графемная-правка-длинная
            /usr/bin/perl -0777 -ne '
                my $entries = pack("Q<2", 3, 66) . pack("Q<L<2", 4, 63, 66) . pack("Q<4", 3, 64, 3, 71);
                die "unexpected long edit journal\n" unless
                    substr($_, 0, 80) eq "FUMAINP2" . pack("Q<", 4) . $entries;
                die "unexpected long text/caret\n" unless
                    substr($_, 1048, 252) eq pack("C", 251) . ("x" x 63) . ("y" x 188)
                    && substr($_, 1492, 3) eq pack("C3", 72, 0, 1);
            ' "$scratch/длинная.raw"

            seed_single_text "$scratch/подменённый-запрос.raw"
            /usr/bin/perl -e 'print "FUMAINP2", pack("Q<3", 1, 5, 42), "\0" x 480' |
                dd of="$scratch/подменённый-запрос.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            cp "$scratch/подменённый-запрос.raw" "$scratch/подменённый-запрос-до.raw"
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/подменённый-запрос.raw" \
                --запись-и-графика > "$scratch/подмена.stdout" 2> "$scratch/подмена.stderr" || status=$?
            [[ $status == 4 && ! -s "$scratch/подмена.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/подмена.stderr"
            cmp "$scratch/подменённый-запрос-до.raw" "$scratch/подменённый-запрос.raw"

            printf 'FUMA:VZ:INPUT:GRAPHEME:OK\n'
            exit 0
        fi

        if [[ $1 == --vz-живой-сеанс || $1 == --vz-подготовить-живой-сеанс ]]; then
            if [[ $# == 2 ]]; then
                [[ $(wc -c < "$2") -eq 4096 ]] || exit 2
                cp -- "$2" "$scratch/seed.raw"
            else
                seed_single_text "$scratch/seed.raw"
            fi
            layout="$repo/fuma/packages/раскладка-клавиатуры/опция-keyboard.json"
            if [[ $1 == --vz-подготовить-живой-сеанс ]]; then
                prepared=$(mktemp -d "$output/live-session.XXXXXXXX")
                cp "$scratch/window" "$output/vz" "$scratch/seed.raw" "$prepared/"
                cp "$output/$stem.Image" "$prepared/guest.Image"
                cp "$layout" "$prepared/option-keyboard.json"
                check_vz_input_stream "$prepared" "$scratch/поток.raw"
                (cd "$prepared" && shasum -a 256 "${live_vz_files[@]}" > SHA256SUMS)
                printf '%s\n' "$prepared"
            else
                run_live_vz_session "$scratch" "$scratch/window" "$output/$stem.Image" "$output/vz" "$layout"
            fi
            exit 0
        fi
        cp "$scratch/seed.raw" "$scratch/live.raw"
        cp "$scratch/seed.raw" "$scratch/expected.raw"
        /usr/bin/perl -e '
            print "FUMAINP1", pack("Q<", 13);
            print pack("Q<2", 0, $_) for (44 << 16, (44 << 16) | 8,
                (44 << 24) | (13 << 16) | 8, (44 << 16) | 8, 44 << 16, 0, 41 << 16, 0);
            print pack("Q<V2", 1, @$_) for ([320, 95], [200, 440], [620, 95]);
            print pack("Q<4", 0, 40 << 16, 0, 0), "\0" x 288;
        ' | dd of="$scratch/expected.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        /usr/bin/perl -e '
            print pack("Q<3", 3, 4, 1);
            print pack("Ca60", length($_), $_) for @ARGV;
            print "\0" x (61 * 4);
        ' $'П\nервый лист' 'Второй лист' 'Третий лист' '' > "$scratch/snapshot"
        printf '\001\003' | dd of="$scratch/snapshot" bs=1 seek=468 conv=notrunc 2>/dev/null
        dd if="$scratch/snapshot" of="$scratch/expected.raw" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null

        bounded "$scratch/window" "$output/$stem.Image" "$scratch/live.raw" --сеанс-и-экран |
            cmp <(printf 'FUMA:VZ:HID:OK\n') -
        cmp "$scratch/expected.raw" "$scratch/live.raw"
        cp "$scratch/seed.raw" "$scratch/replay.raw"
        dd if="$scratch/live.raw" of="$scratch/replay.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        bounded "$scratch/frame" "$output/$stem.Image" "$scratch/сеанс.png" "$scratch/replay.raw" лист-пусто >&8
        cmp "$scratch/live.raw" "$scratch/replay.raw"

        cp "$scratch/seed.raw" "$scratch/empty.raw"
        bounded "$scratch/window" "$output/$stem.Image" "$scratch/empty.raw" --сеанс-без-ввода |
            cmp <(printf 'FUMA:VZ:HID:OK\n') -
        cmp "$scratch/seed.raw" "$scratch/empty.raw"

        resumed="$scratch/продолжение"
        mkdir "$resumed"
        cp "$scratch/live.raw" "$resumed/live.raw"
        bounded "$scratch/window" "$output/$stem.Image" "$resumed/live.raw" --продолжить-сеанс |
            cmp <(printf 'FUMA:VZ:HID:OK\n') -
        cp "$scratch/live.raw" "$resumed/expected.raw"
        /usr/bin/perl -e '
            print "FUMAINP1", pack("Q<5", 5, 0, 41 << 16, 0, 0);
            print pack("Q<V2", 1, 320, 95);
            print pack("Q<4", 0, 40 << 16, 0, 0), "\0" x 416;
        ' | dd of="$resumed/expected.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        /usr/bin/perl -e '
            print pack("Q<3", 4, 5, 1);
            print pack("Ca60", length($_), $_) for @ARGV;
            print "\0" x (61 * 4);
        ' $'П\nервый лист' 'Второй лист' 'Третий лист' '' > "$resumed/snapshot"
        printf '\001\002' | dd of="$resumed/snapshot" bs=1 seek=468 conv=notrunc 2>/dev/null
        dd if="$resumed/snapshot" of="$resumed/expected.raw" bs=512 seek=3 count=1 conv=notrunc 2>/dev/null
        cmp "$resumed/expected.raw" "$resumed/live.raw"
        cp "$scratch/live.raw" "$resumed/replay.raw"
        dd if="$resumed/live.raw" of="$resumed/replay.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        bounded "$scratch/frame" "$output/$stem.Image" "$resumed/повтор.png" "$resumed/replay.raw" лист-пусто >&8
        cmp "$resumed/live.raw" "$resumed/replay.raw"
        printf 'Apple VM: следующий сеанс восстановил снимок и повторил только новые события\n' >&8

        cp "$scratch/seed.raw" "$scratch/full.raw"
        printf '\007' | dd of="$scratch/full.raw" bs=1 seek=520 conv=notrunc 2>/dev/null
        /usr/bin/perl -e 'print "FUMAINP1", pack("Q<5", 2, 0, 40 << 16, 0, 0), "\0" x 464' |
            dd of="$scratch/full.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        cp "$scratch/full.raw" "$scratch/full-expected.raw"
        dd if="$scratch/full.raw" of="$scratch/full-expected.raw" \
            bs=512 skip=1 seek=2 count=1 conv=notrunc 2>/dev/null
        bounded "$scratch/frame" "$output/$stem.Image" "$scratch/full.png" "$scratch/full.raw" сеанс-строка >&8
        cmp "$scratch/full-expected.raw" "$scratch/full.raw"

        cp "$scratch/seed.raw" "$scratch/invalid.raw"
        dd if="$scratch/live.raw" of="$scratch/invalid.raw" bs=512 count=1 conv=notrunc 2>/dev/null
        printf '\002' | dd of="$scratch/invalid.raw" bs=1 seek=16 conv=notrunc 2>/dev/null
        cp "$scratch/invalid.raw" "$scratch/invalid-expected.raw"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/invalid.raw" --запись-и-графика \
            > "$scratch/invalid.stdout" 2> "$scratch/invalid.stderr" || status=$?
        [[ $status == 4 && ! -s "$scratch/invalid.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/invalid.stderr"
        cmp "$scratch/invalid-expected.raw" "$scratch/invalid.raw"
        check_vz_report_fingerprint "$scratch/live.raw" 13
        check_vz_report_fingerprint "$scratch/empty.raw" 0
        check_vz_report_fingerprint "$resumed/live.raw" 5
        if [[ $# == 2 ]]; then
            jq -cn --arg image "$(shasum -a 256 < "$output/$stem.Image" | cut -d' ' -f1)" \
                --arg first "$(shasum -a 256 < "$scratch/live.raw" | cut -d' ' -f1)" \
                --arg resumed "$(shasum -a 256 < "$resumed/live.raw" | cut -d' ' -f1)" \
                --argjson offset "$(cat "$scratch/transition.offset")" \
                '{"сценарий":"--vz-журнал-сеанса-из-отчётов","образSHA256":$image,
                  "смещениеПереходаВОбразе":$offset,
                  "журналПервогоСеансаSHA256":$first,"журналСледующегоСеансаSHA256":$resumed,
                  "повторыПобайтно":true,"пустойВводСохранилДиск":true,"неверныйВводОтклонён":true}'
        else
            printf 'Apple VM: шесть живых кадров проверены, журналы совпали побайтно. Каталог: %s\n' "$scratch"
        fi
        ;;
    --vz-прямой-журнал-листов|--vz-журнал-и-графика|--vz-кадры-листов)
        [[ $# == 1 ]]
        build_vz
        graph="$repo/fuma/packages/текстовый-буфер/листы-и-холст.json"
        scratch=$(mktemp -d "$output/sheet-journal.XXXXXXXX")
        stem="${scratch##*/}/journal"
        emit_sheet_transition "$graph" "$scratch"
        display=()
        write_mode=--запись
        if [[ $1 != --vz-прямой-журнал-листов ]]; then
            display=(-DFUMA_A64_SHEET_DISPLAY -DFUMA_VZ_GPU -DFUMA_GPU_CAPSETS=0
                -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2)
            write_mode=--запись-и-графика
        fi
        if [[ $1 == --vz-кадры-листов ]]; then
            xcrun swiftc -parse-as-library -swift-version 6 -warnings-as-errors \
                "$source_dir/ПодготовкаШрифта.swift" -o "$scratch/font"
            font="$repo/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf"
            "$scratch/font" "$font" "$scratch/font.bin"
            display+=(-DFUMA_A64_SHEET_PIXELS -DFUMA_GPU_HOLD_FRAME "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\"")
            xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
                "$source_dir/ПроверкаКадра.swift" -o "$scratch/frame"
            codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$scratch/frame"
        fi
        assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 -DFUMA_A64_SHEET_JOURNAL \
            "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" ${display[@]+"${display[@]}"}
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            verify_sheet_image_words "$stem" "$scratch/transition.words" > "$scratch/transition.offset"
        fi
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]

        sheet_snapshot() {
            /usr/bin/perl -e '
                my ($index, $visible, @sheets) = @ARGV;
                die "Размер списка" unless @sheets && @sheets <= 8 && $index < @sheets;
                print pack("Q<3", $index, scalar @sheets, $visible);
                for my $text (@sheets) {
                    die "Строка длиннее 60 байт" if length($text) > 60;
                    print pack("Ca60", length($text), $text);
                }
                print "\0" x (61 * (8 - @sheets));
            ' -- "$@"
        }
        original='Первый лист · 🌱'
        if [[ $1 == --vz-кадры-листов ]]; then
            original=$'Первый лист\nSecond line'
        fi
        sheet_snapshot 0 1 "$original" > "$scratch/seed"
        if [[ $1 == --vz-кадры-листов ]]; then
            disk="$scratch/frames.raw"
            truncate -s 4096 "$disk"
            dd if="$scratch/seed" of="$disk" bs=512 seek=1 conv=notrunc 2>/dev/null
            slot=2
            capture_sheet_key() {
                local expected_frame=$1 key=$2
                shift 2
                /usr/bin/perl -e 'print pack("Q<2", $ARGV[0], 1), "\0" x 496' "$key" > "$scratch/event"
                dd if="$scratch/event" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$scratch/expected"
                sheet_snapshot "$@" > "$scratch/snapshot"
                dd if="$scratch/snapshot" of="$scratch/expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                bounded "$scratch/frame" "$output/$stem.Image" "$scratch/$slot-$expected_frame.png" "$disk" "$expected_frame"
                cmp "$disk" "$scratch/expected"
                slot=$((slot + 1))
            }
            capture_sheet_key лист-текст 13 0 1 "$original"
            capture_sheet_key лист-пусто 40 1 1 "$original" ''
            capture_sheet_key холст-2 41 1 0 "$original" ''
            capture_sheet_key лист-пусто 40 2 1 "$original" '' ''
            printf 'Кадры листов: %s\n' "$scratch"
            exit 0
        fi
        for run in 1 2; do
            disk="$scratch/run-$run.raw"
            truncate -s 4096 "$disk"
            dd if="$scratch/seed" of="$disk" bs=512 seek=1 conv=notrunc 2>/dev/null
            slot=2
            apply_sheet_key() {
                local key=$1 pressed=$2
                shift 2
                /usr/bin/perl -e 'print pack("Q<2", @ARGV), "\0" x 496' "$key" "$pressed" > "$scratch/event"
                dd if="$scratch/event" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$scratch/expected"
                sheet_snapshot "$@" > "$scratch/snapshot"
                dd if="$scratch/snapshot" of="$scratch/expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" "$write_mode" |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$disk" "$scratch/expected"
                slot=$((slot + 1))
            }
            apply_sheet_key 40 1 1 1 "$original" ''
            apply_sheet_key 41 1 1 0 "$original" ''
            apply_sheet_key 41 0 1 0 "$original" ''
            apply_sheet_key 40 1 2 1 "$original" '' ''
            apply_sheet_key 40 0 2 1 "$original" '' ''
            apply_sheet_key 41 1 2 0 "$original" '' ''
        done
        cmp "$scratch/run-1.raw" "$scratch/run-2.raw"
        cp "$scratch/run-2.raw" "$scratch/full.raw"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/full.raw" "$write_mode" \
            > "$scratch/full.stdout" 2> "$scratch/full.stderr" || status=$?
        [[ $status == 4 && ! -s "$scratch/full.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/full.stderr"
        cmp "$scratch/run-2.raw" "$scratch/full.raw"
        printf '%s\n' 'Apple VM: два воспроизведения шести снимков ARM64 совпали побайтно, переполнение не изменило диск'
        ;;
    --vz-прямой-переход-листа)
        [[ $# == 1 || ( $# == 2 && $2 == --квитанция && -n ${FUMA_A64_GRAPH_FORMS:-} ) ]]
        build_vz
        build_probe
        package="$repo/fuma/packages/текстовый-буфер"
        graph="$package/листы-и-холст.json"
        cases="$package/эталоны-листов.json"
        compiler="$source_dir/выпустить-переход-листа-a64.jq"
        scratch=$(mktemp -d "$output/native-sheets.XXXXXXXX")
        stem="${scratch##*/}/sheets"
        emit_sheet_transition "$graph" "$scratch"
        jq -er '.[] | [
            ."вход"."лист", (."вход"."листы"|length), (."вход"."текст"|if . then 1 else 0 end),
            ."вход"."событие"."клавиша", (."вход"."событие"."фаза"|if . == "вниз" then 1 else 0 end)
        ] | "    .quad " + (map(tostring)|join(", "))' "$cases" > "$scratch/cases.s"
        jq -er '.[] | [."ожидание"."лист", (."ожидание"."листы"|length),
            (."ожидание"."текст"|if . then 1 else 0 end)] | @tsv' "$cases" > "$scratch/transition-expected.tsv"

        # Контроли компилятора. Код клавиши входит в выпуск, изменение семантики отклоняется.
        jq '."шаги"[0]."аргументы"."граф"."переменные"[1]."значение"[2] = 42' "$graph" > "$scratch/mutant.json"
        jq -er -f "$compiler" "$scratch/mutant.json" > "$scratch/mutant.s"
        grep -Fx '    cmp x3, #42' "$scratch/mutant.s" >/dev/null
        if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
            emit_sheet_transition "$scratch/mutant.json" "$scratch" mutant
            # CMP X3, #40 и CMP X3, #42 кодируются как SUBS XZR, X3, imm12.
            awk '$0 == "f100a07f" { ++count; $0 = "f100a87f" }
                 { print } END { if (count != 1) exit 1 }' \
                "$scratch/transition.words" > "$scratch/mutant-expected.words"
            cmp "$scratch/mutant-expected.words" "$scratch/mutant.words"
        fi
        jq '."шаги"[0]."аргументы"."граф"."результат"."текст"[2] = ["null"]' "$graph" > "$scratch/unsupported.json"
        if jq -er -f "$compiler" "$scratch/unsupported.json" > /dev/null 2> "$scratch/unsupported.log"; then
            printf '%s\n' 'Компилятор принял неподдерживаемый граф' >&2
            exit 1
        fi
        grep -F 'Прямой выпуск поддерживает только проверенную форму графа листов' "$scratch/unsupported.log" >/dev/null

        jq '."шаги"[0]."аргументы"."граф"."результат"."текст" |=
            (.[2] = ["ложь"] | .[3][2] = ["истина"])' "$graph" > "$scratch/inverted.json"
        emit_sheet_transition "$scratch/inverted.json" "$scratch" inverted
        jq -er '.[] | [."ожидание"."лист", (."ожидание"."листы"|length),
            (if ."вход"."событие"."фаза" == "вниз" and ."вход"."событие"."клавиша" == 40 then 0
             elif ."вход"."событие"."фаза" == "вниз" and ."вход"."событие"."клавиша" == 41 then 1
             else ."ожидание"."текст"|if . then 1 else 0 end end)] | @tsv' "$cases" > "$scratch/inverted-expected.tsv"
        jq -ec '.[] | ."вход"' "$cases" > "$scratch/inputs.jsonl"
        cp "$graph" "$scratch/transition.json"
        count=$(jq -er length "$cases")
        for variant in transition inverted; do
            image="$stem-$variant"
            disk="$scratch/$variant.raw"
            assemble "$image" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
                -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 "-DFUMA_A64_SHEET_CODE=\"$scratch/$variant.s\"" \
                "-DFUMA_A64_SHEET_CASES=\"$scratch/cases.s\""
            if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
                verify_sheet_image_words "$image" "$scratch/$variant.words" > "$scratch/$variant.offset"
            fi
            printf 2 > "$disk"
            truncate -s 4096 "$disk"
            bounded "$output/vz" --проверить-arm64 "$output/$image.Image" "$disk" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            /usr/bin/perl -e '
                seek STDIN, 512, 0 or die $!;
                my $size = 24 * $ARGV[0];
                read(STDIN, my $data, $size) == $size or die "Неполный сектор результата";
                my @words = unpack("Q<*", $data);
                print join("\t", splice(@words, 0, 3)), "\n" while @words;
            ' "$count" < "$disk" > "$scratch/$variant-actual.tsv"
            cmp "$scratch/$variant-expected.tsv" "$scratch/$variant-actual.tsv"
            while IFS= read -r input; do
                printf '%s' "$input" | "$probe" исполнить --определение "$scratch/$variant.json" --вход текст |
                    jq -er '."результат"."значение" | fromjson |
                        [."лист", (."листы"|length), (."текст"|if . then 1 else 0 end)] | @tsv'
            done < "$scratch/inputs.jsonl" > "$scratch/$variant-interpreter.tsv"
            cmp "$scratch/$variant-actual.tsv" "$scratch/$variant-interpreter.tsv"
        done
        if [[ $# == 2 ]]; then
            jq -cn --argjson count "$count" \
                --arg normal "$(shasum -a 256 < "$output/$stem-transition.Image" | cut -d' ' -f1)" \
                --arg inverted "$(shasum -a 256 < "$output/$stem-inverted.Image" | cut -d' ' -f1)" \
                --slurpfile normalWords "$scratch/transition.words.jsonl" \
                --slurpfile invertedWords "$scratch/inverted.words.jsonl" \
                --argjson normalOffset "$(cat "$scratch/transition.offset")" \
                --argjson invertedOffset "$(cat "$scratch/inverted.offset")" \
                '{"сценарий":"--vz-прямой-переход-листа","эталоновНаГраф":$count,
                  "прямаяКодировка":true,"совпалоСИнтерпретатором":true,
                  "образSHA256":$normal,"инвертированныйОбразSHA256":$inverted,
                  "словаПерехода":$normalWords,"словаИнвертированногоПерехода":$invertedWords,
                  "смещениеПереходаВОбразе":$normalOffset,"смещениеИнвертированногоПереходаВОбразе":$invertedOffset}'
        else
            printf 'Apple VM: интерпретатор FUMA и прямой ARM64 сверили индекс, число листов и видимость текста в %s эталонах для каждого из двух графов\n' "$count"
        fi
        ;;
    --vz-сравнение-swift-arm64)
        [[ $# == 1 ]]
        build_vz
        build_probe
        bash "$source_dir/сравнить-swift-arm64.sh" "$probe" "$output/vz" "$output" "$llvm_bin"
        ;;
    --vz-цепочка-аккорда|--vz-редактор-с-аккордом|--vz-длинный-leap|--vz-граф|--vz-строки-fumos|--vz-поток-нормализации|--vz-вложенный-массив-ucd|--vz-свёртка-ucd-ascii|--vz-поле-ldml-ascii|--vz-подпись-ldml)
        string_profile=()
        editor_flags=()
        editor_link=()
        editor_boot=()
        if [[ $1 == --vz-граф ]]; then
            [[ $# == 4 && -r $2 && -r $3 && -r $4 ]]
            cmp -s "$3" "$4" && exit 2
        elif [[ $1 == --vz-строки-fumos ]]; then
            [[ $# == 3 && $2 == /* && $3 == /* && -r $2 && -r $3 ]]
        else
            [[ $# == 1 ]]
        fi
        lld=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
        [[ "$lld" == /* && -x "$lld" ]]
        linker=("$lld")
        [[ ${lld##*/} != lld ]] || linker+=(-flavor gnu)
        build_vz
        scratch=$(mktemp -d "$output/utf8-graph.XXXXXXXX")
        if [[ $1 == --vz-длинный-leap || $1 == --vz-редактор-с-аккордом || $1 == --vz-цепочка-аккорда ]]; then
            graph_options=()
            source "$repo/fuma/packages/правила-unicode/профиль-редактора.sh"
            string_profile=("${graph_options[@]}")
            if [[ $1 == --vz-редактор-с-аккордом || $1 == --vz-цепочка-аккорда ]]; then
                definition="$scratch/граф.json"
                bash "$repo/fuma/packages/три-исполнителя/подготовить-граф-аккорда.sh" > "$definition"
                bash "$repo/fuma/packages/три-исполнителя/подготовить-эталоны-клавиш.sh" \
                    "$repo/fuma/packages/текстовый-буфер/эталоны-редактора-с-аккордом.json" | jq -s . > "$scratch/эталоны.json"
                rejection=3
                jq -e 'select(length==6 and (.[2]."ожидание"."память"."текст" | contains("\n"))) |
                    .[2]."ожидание"."память"."текст" |= sub("\n";" ")' "$scratch/эталоны.json" > "$scratch/контроль.json"
                label='редактор с аккордом'
                if [[ $1 == --vz-цепочка-аккорда ]]; then
                    jq -ce -f "$repo/fuma/packages/три-исполнителя/цепочка-аккорда.jq" "$definition" > "$scratch/цепочка.json"
                    definition="$scratch/цепочка.json"
                    jq -e -f "$repo/fuma/packages/три-исполнителя/порядки-отпускания.jq" "$scratch/эталоны.json" > "$scratch/ряд.json"
                    mv "$scratch/ряд.json" "$scratch/эталоны.json"
                    jq -e 'select(length==6 and (map(."вход"."события"[3:] | map(."клавиша")) | unique | length)==6
                        and all(.[]; (."ожидание"|length)==6 and ."ожидание"[5]."аккорд"==."вход"."аккорд")) |
                        .[5]."ожидание"[5]."аккорд"."маска"=4' "$scratch/эталоны.json" > "$scratch/контроль.json"
                    rejection=6
                    label='шесть порядков отпускания клавиш аккорда'
                    if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
                        jq -c '.[]' "$scratch/эталоны.json" | while IFS= read -r row; do
                            jq -cj '."вход"' <<< "$row" |
                                "$FUMA_MESH_PROBE" исполнить --определение "$definition" --вход текст |
                                jq -e --argjson ref "$row" \
                                    '(."результат"."значение"|fromjson)==$ref."ожидание"' >/dev/null
                        done
                    fi
                fi
            else
                bash "$repo/fuma/packages/три-исполнителя/RISC-V/проверить-длинный-leap.sh" "$scratch/leap" --подготовить
                definition="$scratch/leap/граф.json"
                cp "$scratch/leap/входы.json" "$scratch/эталоны.json"
                cp "$scratch/leap/подмена.json" "$scratch/контроль.json"
                label=LEAP
                rejection=1
            fi
            build_editor_ucd "$scratch"
            editor_flags+=(-mstrict-align -ffunction-sections -fdata-sections)
            editor_boot=(-DFUMA_EDITOR_PIE)
            editor_link=(-pie --no-dynamic-linker --gc-sections "$scratch/графемы.o" "$scratch/байты.o")
            message="Apple VM — $label, число примеров $(jq length "$scratch/эталоны.json"), контроль подмены пройден"
        elif [[ $1 == --vz-граф ]]; then
            definition=$2
            cp "$3" "$scratch/эталоны.json"
            cp "$4" "$scratch/контроль.json"
            message="Apple VM: общий граф прошёл, подмена ожидания отклонена"
        elif [[ $1 == --vz-вложенный-массив-ucd ]]; then
            package="$repo/fuma/packages/разбор-ucd"
            definition="$scratch/вызов.json"
            jq -e '
                .["определения"] |= .[0:1]
                | .["определения"][0] as $record
                | if $record."вход" == "массив" and $record."выход" == "объект" then
                    .["шаги"][0]["аргументы"]["граф"] |= (
                        ."переменные" = [] |
                        ."результат" = ["вызвать", "запись", $record."идентификатор",
                            $record."версия", ["переменная", "вход"]])
                  else error("Ожидалась принятая сигнатура записи UCD") end
            ' "$package/определение-свёртки.json" > "$definition"
            printf '%s\n' '0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;' > "$scratch/запись.txt"
            perl "$package/эталон.pl" input "$scratch/запись.txt" > "$scratch/вход.jsonl"
            perl "$package/эталон.pl" rows "$scratch/запись.txt" > "$scratch/свойства.jsonl"
            perl "$package/эталон.pl" full "$scratch/запись.txt" > "$scratch/поля.jsonl"
            jq -en --slurpfile input "$scratch/вход.jsonl" --slurpfile rows "$scratch/свойства.jsonl" \
                --slurpfile fields "$scratch/поля.jsonl" '
                $rows[0] as $r |
                [{"вход": $input[0], "ожидание": {
                    "кодоваяТочка":$r[0], "скаляр":$r[1], "имя":$r[2], "категория":$r[3],
                    "классКомбинирования":$r[4], "двунаправленныйКласс":$r[5], "отражаемый":$r[6],
                    "верхнийРегистр":$r[7], "нижнийРегистр":$r[8], "титульныйРегистр":$r[9],
                    "поля":$fields[0][2]
                }}, {"вход":{"поля":$input[0]},"отказ":"тип-входа"}]
            ' > "$scratch/эталоны.json"
            jq '.[1]."отказ" = "тип-выхода"' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: вложенная запись UCD приняла массив и отклонила объект по типу входа'
        elif [[ $1 == --vz-свёртка-ucd-ascii ]]; then
            definition="$repo/fuma/packages/разбор-ucd/определение-свёртки.json"
            jq -en '
                ["Lo","0","L","","","","","N","","","","",""] as $properties |
                ([51,52,48,48] | [., "<CJK Ideograph Extension A, First>"] + $properties) as $first |
                ([52,68,66,70] | [., "<CJK Ideograph Extension A, Last>"] + $properties) as $last |
                {"строки":[null, {"смещение":0, "строка":true, "поля":$first},
                    {"смещение":54, "строка":true, "поля":$last}], "конец":true} as $input |
                [{"вход":$input, "ожидание":[null,
                    {"строка":[13312,13312,($first | .[0] = "3400")], "интервал":null},
                    {"строка":[19903,19903,($last | .[0] = "4DBF")],
                     "интервал":([13312,19903,"CJK Ideograph Extension A"] + $properties)}, null]}] +
                (["<é, First>", "<TAB\t, First>"] | map(. as $name |
                    {"вход":($input | .["строки"][1].["поля"][1] = $name), "отказ":"профиль-ascii"}))
            ' > "$scratch/эталоны.json"
            jq '.[0]."ожидание"[2]."интервал"[0] += 1' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: точный граф свёртки сверил пару First/Last и отклонил два имени вне ASCII-профиля'
        elif [[ $1 == --vz-поток-нормализации ]]; then
            definition="$repo/fuma/packages/правила-unicode/поток-нормализации.json"
            cp "$repo/fuma/packages/правила-unicode/нормализация-гость-входы.json" "$scratch/эталоны.json"
            jq '.[0]."ожидание"."выход" = "65,778,"' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: поток нормализации сверил NFC и NFD для A с кольцом и отверг подмену ответа'
        elif [[ $1 == --vz-поле-ldml-ascii ]]; then
            package="$repo/fuma/packages/ограниченный-ldml"
            definition="$package/определение.json"
            jq -e 'map(. as $row |
                {"вход": del(."ожидание")} +
                (if ($row."строка" | explode | any(. > 126))
                 then {"отказ":"профиль-ascii"} else {"ожидание":$row."ожидание"} end))' \
                "$package/пробы.json" > "$scratch/эталоны.json"
            jq '.[0]."ожидание"."значение" = "0"' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: выпущенный граф поля LDML прошёл девять ASCII-проб и отклонил два входа вне профиля'
        elif [[ $1 == --vz-подпись-ldml ]]; then
            package="$repo/fuma/packages/ограниченный-ldml"
            definition="$package/подпись.json"
            string_profile=(--профиль-подписи-ldml)
            jq -e --slurpfile sources "$package/источники.json" '
                ($sources[0]."поля" | map({key:(."файл" + ":" + ."вид"), value:."ожидание"}) |
                 from_entries) as $fields |
                {"система":"latn","шаблон":"#,##0.###","группировка":"1",
                 "псевдоним":"latn","десятичный":",","разделитель":" ",
                 "единицы":{"one":"{0} час","few":"{0} часа","many":"{0} часов","other":"{0} часа"}} as $index |
                map(."ожидание" as $expected |
                    {"вход": (del(."ожидание") + {"поля":$fields}),
                     "ожидание": (if $expected | type == "array" then
                         {"индекс":$index,"категория":$expected[0],"число":$expected[1],"подпись":$expected[2]}
                       else $expected end)}) +
                [{"вход":{"целое":1,"десятая":null,"поля":($fields |
                     .["supplemental/plurals.xml:правило-one"] = "v = 0 @integer 1")},
                  "ожидание":{"отказ":"профиль-LDML"}}]
            ' "$package/числа.json" > "$scratch/эталоны.json"
            jq '.[9]."ожидание"."подпись" = "1234 часа"' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: выпущенная подпись LDML прошла 14 числовых случаев на подготовленных полях'
        else
            definition=$2
            jq -e 'if type == "array" and length == 23 then . + [
                {"вход":{"длина":64,"байты":[range(64)]},
                 "ожидание":{"длина":64,"байты":[range(64)],"скаляры":[range(64)|[.,.,1]]}},
                {"вход":{"длина":65,"байты":[range(65)]},
                 "ожидание":{"отказ":"предел","смещение":null}}
            ] else error("Ожидались 23 исходных эталона UTF-8") end' "$3" > "$scratch/эталоны.json"
            jq 'first(.[] | select((."ожидание"."скаляры"? // []) | length > 0))
                ."ожидание"."скаляры"[0][0] |= . + 1' "$scratch/эталоны.json" > "$scratch/контроль.json"
            message='Apple VM: UTF-8-граф прошёл 25 эталонов, подмена скаляра отклонена'
        fi
        for variant in эталоны контроль; do
            if [[ -n ${editor_boot[0]:-} && $variant == контроль ]]; then
                editor_boot+=("-DFUMA_GRAPH_REJECTION=$rejection")
            fi
            "$llvm_bin/clang" --target=aarch64-none-elf ${editor_boot[@]+"${editor_boot[@]}"} -c "$source_dir/загрузка-графа-json-a64.S" -o "$scratch/boot.o"
            stem="$scratch/$variant"
            node "$source_dir/выпустить-граф-json-a64.mjs" "$definition" "$stem.json" ${string_profile[@]+"${string_profile[@]}"} > "$stem.c"
            "$llvm_bin/clang" --target=aarch64-none-elf -mgeneral-regs-only -ffreestanding -fno-builtin \
                -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror \
                ${editor_flags[@]+"${editor_flags[@]}"} -I "$source_dir" -c "$stem.c" -o "$stem.o"
            "${linker[@]}" -m aarch64elf -T "$source_dir/размещение-интерпретатора-vz.ld" \
                "$scratch/boot.o" "$stem.o" ${editor_link[@]+"${editor_link[@]}"} -o "$stem.elf"
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$stem.elf") ]]
            relocations=$("$llvm_bin/llvm-readelf" --relocations "$stem.elf")
            if [[ -n ${editor_boot[0]:-} ]]; then
                awk '/R_AARCH64_/ {++n; if ($3!="R_AARCH64_RELATIVE") bad=1} END {exit (n==0 || bad)}' <<< "$relocations"
            else
                [[ "$relocations" != *R_AARCH64_* ]]
            fi
            "$llvm_bin/llvm-objcopy" -O binary "$stem.elf" "$stem.Image"
            image_size=$(od -An -tu8 -j16 -N8 "$stem.Image" | tr -d '[:space:]')
            [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$stem.Image") ]]
            truncate -s "$image_size" "$stem.Image"
        done
        bounded "$output/vz" --проверить-arm64 "$scratch/эталоны.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        if [[ -n ${editor_boot[0]:-} ]]; then
            bounded "$output/vz" --проверить-arm64 "$scratch/контроль.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        else
            expect_vz_timeout "$scratch/контроль.Image" "$scratch/контроль.stdout" "$scratch/контроль.stderr"
        fi
        printf '%s — %s\n' "$message" "$scratch"
        ;;
    --vz-префиксы)
        [[ $# == 2 && $2 == /* && -r $2 ]]
        build_vz
        graphs="$repo/fuma/packages/три-исполнителя"
        scratch=$(mktemp -d "$output/prefixes.XXXXXXXX")
        jq -e '."шаги"[0]."аргументы"."граф" |= (
            ."результат" = (."переменные"[] | select(."имя" == "номера") | ."значение")
            | ."переменные" |= .[0:2])' "$2" > "$scratch/positions.json"
        # Изменённое тело проверяет, что выпуск зависит от узла отображения.
        jq '."шаги"[0]."аргументы"."граф"."результат"[2][1][3] = ["переменная","байт"]' \
            "$scratch/positions.json" > "$scratch/identity.json"
        for variant in positions identity; do
            identity=false
            [[ $variant != identity ]] || identity=true
            jq -er -L "$graphs" -L "$source_dir" -f "$source_dir/выпустить-префиксы-a64.jq" \
                "$scratch/$variant.json" > "$scratch/$variant.s"
            jq -nr --argjson identity "$identity" -f "$source_dir/эталоны-префиксов-a64.jq" \
                > "$scratch/$variant-cases.S"
            stem="${scratch##*/}/$variant"
            assemble "$stem" "-DFUMA_A64_PREFIX_CODE=\"$scratch/$variant.s\"" \
                "-DFUMA_A64_PREFIX_CASES=\"$scratch/$variant-cases.S\""
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        done
        printf 'Apple VM: два выпуска префиксов прошли по восемь эталонов — %s\n' "$scratch"
        ;;
    --vz-поле-объекта)
        [[ $# == 2 && $2 == /* && -r $2 ]]
        build_vz
        graphs="$repo/fuma/packages/три-исполнителя"
        scratch=$(mktemp -d "$output/object-field.XXXXXXXX")
        stem="${scratch##*/}/field"
        # Берём исходный узел из определения декодера, без замены тела узла.
        jq -e '."шаги"[0]."аргументы"."граф" |= (
            ."результат" = (."переменные"[] | select(."имя" == "байты") | ."значение")
            | ."переменные" = [])' "$2" > "$scratch/field.json"
        compiler="$source_dir/выпустить-поле-объекта-a64.jq"
        jq -er -L "$graphs" -L "$source_dir" -f "$compiler" "$scratch/field.json" > "$scratch/field.s"
        if jq -er -L "$graphs" -L "$source_dir" -f "$compiler" "$2" > "$scratch/unsupported.s" 2>"$scratch/unsupported.log"; then
            exit 1
        fi
        grep -F 'ожидает проекцию поля байты через путь' "$scratch/unsupported.log" >/dev/null
        jq '."шаги"[0]."аргументы"."граф" = false' "$scratch/field.json" > "$scratch/invalid.json"
        if jq -er -L "$graphs" -L "$source_dir" -f "$compiler" "$scratch/invalid.json" >/dev/null 2>"$scratch/invalid.log"; then
            exit 1
        fi
        grep -F 'Неподдерживаемая форма определения FUMA' "$scratch/invalid.log" >/dev/null
        assemble "$stem" "-DFUMA_A64_FIELD_CODE=\"$scratch/field.s\""
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        printf 'Apple VM: проекция поля байты прошла семь эталонов — %s\n' "$scratch"
        ;;
    --vz-графика|--vz-кадр)
        [[ $# == 1 ]]
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11
            -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU -DFUMA_EXPECTED_PCI_CAPS=7)
        if [[ $1 == --vz-кадр ]]; then
            assemble vz-gpu-frame "${common[@]}" -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 \
                -DFUMA_GPU_RESOURCE_FORMAT=2 -DFUMA_GPU_HOLD_FRAME
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/vz-gpu-frame.o") ]]
            xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
                "$source_dir/ПроверкаКадра.swift" -o "$output/vz-frame"
            codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz-frame"
            bounded "$output/vz-frame" "$output/vz-gpu-frame.Image" "$output/vz-gpu-frame.png"
            exit 0
        fi
        build_vz
        assemble vz-gpu "${common[@]}" -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/vz-gpu.o") ]]
        bounded "$output/vz" --проверить-arm64 "$output/vz-gpu.Image" --графика |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        assemble vz-gpu-control "${common[@]}" -DFUMA_GPU_CAPSETS=1 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2
        assemble vz-gpu-control-width "${common[@]}" -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=641 -DFUMA_GPU_RESOURCE_FORMAT=2
        assemble vz-gpu-control-format "${common[@]}" -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=1
        for control in vz-gpu-control vz-gpu-control-width vz-gpu-control-format; do
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$control.Image" --графика \
                > "$output/$control.stdout" 2> "$output/$control.stderr" || status=$?
            [[ "$status" == 4 && ! -s "$output/$control.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$control.stderr"
        done
        printf 'VirtIO GPU: подтверждены команды вывода кадра 640×480 через scanout 0\n'
        ;;
    --vz-pci)
        [[ $# == 1 ]]
        assemble vz-pci -DFUMA_VZ -DFUMA_EXPECTED=11 -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_EXPECTED_PCI_CAPS=3
        assemble vz-pci-control -DFUMA_VZ -DFUMA_EXPECTED=11 -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_EXPECTED_PCI_CAPS=7
        build_vz
        truncate -s 4096 "$output/vz-disk.raw"
        bounded "$output/vz" --проверить-arm64 "$output/vz-pci.Image" "$output/vz-disk.raw" > "$output/vz-pci.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-pci.stdout"
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-pci-control.Image" "$output/vz-disk.raw" \
            > "$output/vz-pci-control.stdout" 2> "$output/vz-pci-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-pci-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-pci-control.stderr"
        cat "$output/vz-pci.stdout" "$output/vz-pci-control.stderr"
        ;;
    --vz)
        [[ $# == 1 ]]
        assemble vz -DFUMA_VZ -DFUMA_EXPECTED=11
        assemble vz-control -DFUMA_VZ -DFUMA_EXPECTED=12
        build_vz
        expect_vz_shutdown "$output/vz.Image" "$output/vz.stdout"

        expect_vz_timeout "$output/vz-control.Image" "$output/vz-control.stdout" "$output/vz-control.stderr"
        cat "$output/vz.stdout" "$output/vz-control.stderr"
        ;;
    *)
        [[ $# == 1 || ( ( ${2:-} == --vz || ${2:-} == --vz-el0 ) &&
           ( $# == 2 || ( $# == 3 && $3 == --квитанция ) ) ) ]] || exit 2
        mode=$1
        graphs="$repo/fuma/packages/три-исполнителя"
        name=$(jq -er --arg mode "$mode" '.[] | select(."режим" == $mode) | ."граф"' \
            "$graphs/ARM64/эталоны.json") || exit 2
        if [[ -n ${2:-} ]]; then build_vz; fi
        build_probe
        if [[ $name == программа ]]; then
            source="$graphs/программа.json"
            fixtures="$graphs/входы.json"
        else
            source="$graphs/ARM64/$name.json"
            fixtures="$graphs/ARM64/$name-входы.json"
        fi
        translation=$(translate_arithmetic "$source" |
            jq -ce '."результат"."значение" | fromjson')
        jq -ej '.arm64 | strings' <<< "$translation" > "$output/boundary-graph.s"
        jq -e 'length > 0 and .[0]."ответ" != null' "$fixtures" >/dev/null
        rows=$(jq -cr '.[]' "$fixtures")
        while IFS= read -r row; do
            input=$(jq -ce '."вход"' <<< "$row")
            expected=$(jq -r '."ответ"' <<< "$row")
            status=0
            actual=$(printf '%s' "$input" | "$probe" исполнить --определение "$source" --вход текст 2>&1) || status=$?
            if [[ "$expected" == null ]]; then
                [[ "$status" == 1 ]]
                jq -e '."код" == "диапазон-JSON" or ."код" == "деление-JSON" or ."код" == "переполнение-JSON"' <<< "$actual" >/dev/null
            else
                [[ "$status" == 0 ]]
                [[ $(jq -er '."результат"."значение"' <<< "$actual") == "$expected" ]]
            fi
        done <<< "$rows"
        jq -r '.[] | ".quad " + ((."вход" + [."ответ" // 0, (if ."ответ" == null then 0 else 1 end)]) | map(tostring) | join(", "))' \
            "$fixtures" > "$output/boundary-cases.s"
        awk 'NR==1 {sub(/, -?[0-9]+, 1$/, ", 999999, 1")} {print}' "$output/boundary-cases.s" > "$output/boundary-control.s"
        if [[ -n ${2:-} ]]; then
            guest_args=(-DFUMA_VZ -DFUMA_EXPECTED=0)
            if [[ $2 == --vz-el0 ]]; then
                guest_args+=(-DFUMA_CASES_EL0=0x4655)
            fi
            assemble vz-boundary "${guest_args[@]}" \
                "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$output/boundary-cases.s\""
            guest=vz-boundary
            if [[ -n ${FUMA_A64_GRAPH_FORMS:-} ]]; then
                encode_graph_binary "$translation" "$output/boundary-graph" "$output/vz-boundary.o"
                assemble vz-boundary-machine "${guest_args[@]}" \
                    "-DFUMA_GRAPH_MACHINE=\"$output/boundary-graph.bin\"" "-DFUMA_CASES=\"$output/boundary-cases.s\""
                compare_graph_images vz-boundary vz-boundary-machine
                guest=vz-boundary-machine
            fi
            bounded "$output/vz" --проверить-arm64 "$output/$guest.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            assemble vz-boundary-control "${guest_args[@]}" \
                "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$output/boundary-control.s\""
            expect_vz_timeout "$output/vz-boundary-control.Image" "$output/vz-boundary-control.stdout" "$output/vz-boundary-control.stderr"
            case_count=$(jq length "$fixtures")
            if [[ $2 == --vz-el0 && $name == программа ]]; then
                assemble vz-boundary-svc-control -DFUMA_VZ -DFUMA_EXPECTED=0 -DFUMA_CASES_EL0=0x4654 \
                    "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$output/boundary-cases.s\""
                expect_vz_timeout "$output/vz-boundary-svc-control.Image" "$output/vz-boundary-svc-control.stdout" "$output/vz-boundary-svc-control.stderr"
            fi
            if [[ ${3:-} == --квитанция ]]; then
                if [[ $2 == --vz-el0 ]]; then
                    graph_receipt "$source" "$output/boundary-graph.s" "$case_count" true "$guest" |
                        jq -c --arg name "$name" --arg guest "$guest" '
                            . + {"уровни":[1,0],"контрольSVC":($name == "программа")}
                            | if $guest == "vz-boundary-machine" then . + {"прямаяКодировка":true} else . end'
                else
                    graph_receipt "$source" "$output/boundary-graph.s" "$case_count" true "$guest"
                fi
            else
                printf 'Apple VM: %s %s, входов %s, подмена результата отклонена\n' "$1" "$2" "$case_count"
            fi
            exit 0
        fi
        run_boundary() {
            assemble "$1" "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$2\""
            bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
                -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
                -no-reboot -kernel "$output/$1.Image" </dev/null
        }
        run_boundary qemu-boundary "$output/boundary-cases.s" > "$output/qemu-boundary.stdout"
        printf 'FUMA:CASES:OK\n' | cmp - "$output/qemu-boundary.stdout"
        run_boundary qemu-boundary-control "$output/boundary-control.s" > "$output/qemu-boundary-control.stdout"
        printf 'FUMA:ERROR\n' | cmp - "$output/qemu-boundary-control.stdout"
        cat "$output/qemu-boundary.stdout" "$output/qemu-boundary-control.stdout"
        ;;
esac
}
fuma_a64_timed сценарий "$guest_scenario" проверить.sh run_scenario "$@"
