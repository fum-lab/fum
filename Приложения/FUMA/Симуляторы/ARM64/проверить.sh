#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_ARM64:-/opt/homebrew/bin/qemu-system-aarch64}
output=${FUMA_A64_OUTPUT:-"$repo/.fum-sdk/голая-машина-arm64"}
[[ "$output" == /* ]] || exit 2
mkdir -p "$output"

assemble() {
    local name=$1
    shift
    "$llvm_bin/clang" --target=aarch64-none-elf \
        -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$source_dir" \
        "$@" -c "$source_dir/загрузка.S" -o "$output/$name.o"
    local relocations
    relocations=$("$llvm_bin/llvm-readelf" --relocations "$output/$name.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$output/$name.o" "$output/$name.Image"
}

encode_graph_binary() {
    local translation=$1 stem=$2
    jq -ce '."arm64Инструкции" | arrays' <<< "$translation" > "$stem.instructions.json"
    jq -er -L "$source_dir" --slurpfile program "$stem.instructions.json" \
        -f "$source_dir/собрать-граф-a64.jq" "$FUMA_A64_GRAPH_FORMS" > "$stem.words"
    /usr/bin/perl -ne 'chomp; die "Invalid A64 word" unless /\A[0-9a-f]{8}\z/; print pack("V", hex($_))' \
        "$stem.words" > "$stem.bin"
}

bounded() {
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$@"
}

build_vz() {
    if [[ -n ${FUMA_A64_GRAPH_PROBE:-} ]]; then
        [[ -x "$output/vz" ]]
        return
    fi
    xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        "$source_dir/../VZ/Машина.swift" -o "$output/vz"
    codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz"
}

build_probe() {
    if [[ -n ${FUMA_A64_GRAPH_PROBE:-} ]]; then
        probe=$FUMA_A64_GRAPH_PROBE
        [[ "$probe" == /* && -x "$probe" ]]
        return
    fi
    local build="$repo/.fum-sdk/граф-три-исполнителя"
    swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
    probe="$build/debug/FUMStructuringOperatorMemoryProbe"
}

translate_arithmetic() {
    local source=$1
    local graphs="$repo/fuma/packages/три-исполнителя"
    jq -e -L "$graphs" 'include "разобрать-форму"; graph_shape | ."вид" == "граф-JSON.1"' \
        "$source" >/dev/null
    "$probe" исполнить --определение "$graphs/переводчик.json" --вход текст < "$source"
}

build_native_graph() {
    local scratch=$1 compiler=$2 graph=$3 relocations
    jq -er -f "$compiler" "$graph" > "$scratch/transition.c"
    "$llvm_bin/clang" --target=aarch64-none-elf -ffreestanding -fno-stack-protector -fno-jump-tables \
        -O2 -Wall -Wextra -Werror -c "$scratch/transition.c" -o "$scratch/transition.o"
    relocations=$("$llvm_bin/llvm-readelf" --relocations "$scratch/transition.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$scratch/transition.o") ]]
    "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$scratch/transition.o" "$scratch/transition.bin"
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
        --argjson words "$words" --argjson cases "$cases" --argjson control "$control" \
        '{"граф": $graph, "сценарий": $mode, "sha256": {"граф": $source, "arm64": $assembly},
          "слова": $words, "образSHA256": $image, "входов": $cases, "подменаОтклонена": $control}'
}

case "${1:-}" in
    "")
        [[ $# == 0 ]]
        assemble qemu
        bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
            -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
            -no-reboot -kernel "$output/qemu.Image" </dev/null > "$output/qemu.stdout"
        printf 'FUMA:11\n' | cmp - "$output/qemu.stdout"
        cat "$output/qemu.stdout"
        ;;
    --подготовить-vz)
        [[ $# == 1 && -n ${FUMA_A64_OUTPUT:-} && -z ${FUMA_A64_GRAPH_PROBE:-} ]] || exit 2
        [[ ! -e "$output/vz" && ! -e "$output/FUMStructuringOperatorMemoryProbe" ]] || exit 2
        build_vz
        build_probe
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
                encode_graph_binary "$translation" "$output/timer-graph"
                timer_direct=true
            fi
            assemble_timer_vz() {
                local image=$1
                shift
                local graph_arg="-DFUMA_GRAPH=\"$output/timer-graph.s\""
                if [[ $timer_direct == true ]]; then
                    assemble "$image-clang" "$@" "$graph_arg"
                    assemble "$image" "$@" "-DFUMA_GRAPH_MACHINE=\"$output/timer-graph.bin\""
                    cmp "$output/$image-clang.Image" "$output/$image.Image"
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
    --vz-интерпретатор|--vz-интерпретатор-эталоны|--vz-hid-клавиатура|--vz-память-листов)
        [[ $# == 1 ]]
        swiftc=${FUMA_SWIFTC:?Укажите путь к swiftc из проверенного комплекта Embedded Swift}
        swift_bin=$(cd "$(dirname "$swiftc")" && pwd -P)
        lld=${FUMA_LLD:-"$swift_bin/ld.lld"}
        target=aarch64-none-none-elf
        lib="$swift_bin/../lib/swift/embedded/$target"
        core="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory"
        shared="$repo/fuma/packages/три-исполнителя"
        build_vz
        build_probe

        "$swiftc" -enable-experimental-feature Embedded -enable-experimental-feature Extern -wmo \
            -target "$target" -parse-as-library -package-name FUM -Osize -emit-object \
            "$core/ЗакрытыйРазбор.swift" "$core/ПределыИсполнения.swift" "$core/ГрафJSON.swift" \
            "$core/КодированиеУзлаJSON.swift" "$core/ВычислениеГрафаJSON.swift" "$core/ПоискГрафем.swift" "$core/КомпозицияОпределений.swift" \
            "$shared/ВычислительГостя.swift" -o "$output/vz-evaluator-core.o"
        flags=(--target=aarch64-none-elf -ffreestanding -fno-builtin -O2 -Wall -Wextra -Werror)
        "$llvm_bin/clang" "${flags[@]}" -c "$shared/среда-гостя.c" -o "$output/vz-evaluator-common.o"
        "$llvm_bin/clang" "${flags[@]}" -c "$source_dir/среда-интерпретатора-vz.c" -o "$output/vz-evaluator-platform.o"
        guest_args=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK
            -DFUMA_VZ_EVALUATOR -DFUMA_VZ_WRITE -DFUMA_EXPECTED=0)
        if [[ $1 == --vz-интерпретатор-эталоны ]]; then
            counts=$(bash "$shared/подготовить-гостевые-эталоны.sh" "$probe" "$output")
            read -r graph_count case_count <<< "$counts"
            guest_args+=(-DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$case_count"
                "-DFUMA_GUEST_CASES=\"$output/эталоны.S\"")
        fi
        if [[ $1 == --vz-hid-клавиатура ]]; then
            bash "$source_dir/проверить-hid-клавиатуру.sh" "$probe" "$output"
            read -r case_count < "$output/hid-эталоны.count"
            guest_args+=(-DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$case_count"
                "-DFUMA_GUEST_CASES=\"$output/hid-эталоны.S\"")
        fi
        if [[ $1 == --vz-память-листов ]]; then
            graph="$repo/fuma/packages/текстовый-буфер/листы-и-холст.json"
            jq -ce '."шаги"[0]."аргументы"."граф"' "$graph" > "$output/граф-памяти.json"
            guest_args+=("-DFUMA_VZ_STATE_PROGRAM=\"$output/граф-памяти.json\"")
        fi
        "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
            "${guest_args[@]}" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
        elf="$output/vz-evaluator.elf"
        image="$output/vz-evaluator.Image"
        embedded_libraries=()
        if [[ -f "$lib/libswiftCore.a" ]]; then
            embedded_libraries+=("$lib/libswiftCore.a")
        fi
        embedded_libraries+=("$lib/libswiftUnicodeDataTables.a" "$lib/libswiftEmbeddedPlatformPOSIX.a")
        "$lld" -m aarch64elf -pie --no-dynamic-linker -z notext -T "$source_dir/размещение-интерпретатора-vz.ld" \
            "$output/vz-evaluator-boot.o" "$output/vz-evaluator-common.o" "$output/vz-evaluator-platform.o" \
            "$output/vz-evaluator-core.o" "${embedded_libraries[@]}" -o "$elf"
        "$llvm_bin/llvm-readelf" -r "$elf" |
            awk '/R_AARCH64_/ {++n; if ($3!="R_AARCH64_RELATIVE") bad=1} END {exit (n==0 || bad)}'
        "$llvm_bin/llvm-objcopy" -O binary "$elf" "$image"
        image_size=$(od -An -tu8 -j16 -N8 "$image" | tr -d '[:space:]')
        [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$image") ]]
        truncate -s "$image_size" "$image"

        if [[ $1 == --vz-интерпретатор-эталоны ]]; then
            bounded "$output/vz" --проверить-arm64 "$image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            printf 'Apple VM: общий интерпретатор сверил %s графов на %s входах\n' "$graph_count" "$case_count"
            exit 0
        fi
        if [[ $1 == --vz-hid-клавиатура ]]; then
            bounded "$output/vz" --проверить-arm64 "$image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            printf 'Apple VM: гость сверил %s HID-эталонов\n' "$case_count"
            exit 0
        fi

        if [[ $1 == --vz-память-листов ]]; then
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

                write_sector "$event" > "$output/vz-state-event.raw"
                dd if="$output/vz-state-event.raw" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$output/vz-state-expected.raw"
                write_sector "$expected" > "$output/vz-state-next.raw"
                dd if="$output/vz-state-next.raw" of="$output/vz-state-expected.raw" \
                    bs=512 count=1 seek="$next_sector" conv=notrunc 2>/dev/null
                bounded "$output/vz" --проверить-arm64 "$image" "$disk" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$output/vz-state-expected.raw" "$disk"
                next_sector=$((next_sector + 1))
            }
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
            bounded "$output/vz" --проверить-arm64 "$output/$image.Image" > "$output/$image.stdout"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$image.stdout"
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
        word=$("$llvm_bin/llvm-objdump" -d "$output/vz-crc32.o" | awk '$3 == "crc32b" {print $2}')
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
                  | if $direct then . + {"прямаяКодировка":true} else . end'
        else
            printf 'ARM64 CRC32B: cbf43926, несовпадение признака отклонено\n'
        fi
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
        [[ $# == 1 ]]
        build_vz
        assemble vz-fdt -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 \
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_VZ_FDT -DFUMA_EXPECTED=23
        disk=$(mktemp "$output/vz-fdt.XXXXXXXX")
        trap 'rm -f -- "$disk" "$disk.dtb"' EXIT
        printf 5 > "$disk"
        truncate -s 32768 "$disk"
        bounded "$output/vz" --проверить-arm64 "$output/vz-fdt.Image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        dd if="$disk" of="$disk.dtb" bs=512 skip=1 count=32 2>/dev/null
        compatible=$(fdtget -t s "$disk.dtb" /gic compatible)
        registers=$(fdtget -t x "$disk.dtb" /gic reg)
        interrupts=$(fdtget -t x "$disk.dtb" /timer interrupts)
        printf 'GIC compatible: %s\nGIC reg: %s\nTimer interrupts: %s\n' \
            "$compatible" "$registers" "$interrupts"
        ;;
    --vz-процессор|--vz-процессор-расширенный)
        [[ $# == 1 || ( $# == 2 && "$1" == --vz-процессор-расширенный && "$2" == --дополнительные-id ) ]] || exit 2
        build_vz
        registers=(CurrentEL MIDR_EL1 ID_AA64PFR0_EL1 ID_AA64ISAR0_EL1 ID_AA64ISAR1_EL1 ID_AA64MMFR0_EL1)
        magic=FUMAARM1
        cpu_flags=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042
            -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE -DFUMA_VZ_CPU -DFUMA_EXPECTED=23)
        if [[ "$1" == --vz-процессор-расширенный ]]; then
            magic=FUMAARM2
            cpu_flags+=(-DFUMA_VZ_CPU_EXTENDED)
            register_lists=("$source_dir/cpu-profile-extended.S.inc")
            if [[ ${2:-} == --дополнительные-id ]]; then
                magic=FUMAARM3
                cpu_flags+=(-DFUMA_VZ_CPU_EXTRA_ID)
                register_lists+=("$source_dir/cpu-profile-extra-id.S.inc")
            fi
            while read -r macro name extra; do
                [[ "$macro" == FUMA_CPU_REGISTER && "$name" =~ ^ID_AA64[A-Z0-9_]+_EL1$ && -z "$extra" ]]
                registers+=("$name")
            done < <(cat "${register_lists[@]}")
        fi
        names=$(printf '%s\n' "${registers[@]}" | jq -eRsc 'split("\n")[:-1] | select(length <= 63 and length == (unique | length))')
        assemble vz-cpu "${cpu_flags[@]}"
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
                encode_graph_binary "$translation" "$output/vz-write-graph"
                graph_arg="-DFUMA_GRAPH_MACHINE=\"$output/vz-write-graph.bin\""
                guest=vz-block-record-machine
                assemble "$guest" "${record_args[@]}" "$graph_arg"
                cmp "$output/vz-block-record.Image" "$output/$guest.Image"
            fi
            cases=()
            for row in '1000000 1000000 1000000 1000001000000 1' \
                       '1000000 3 -1000000 -999999999997 1' '0 0 0 0 1' \
                       '1000001 0 0 0 0' '-9223372036854775808 0 0 0 0'; do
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
                perl -e 'print "FUMARG01", pack("q<*", @ARGV), "\0" x (4096 - 32)' -- "$a" "$b" "$c" > "$disk"
                before=$(shasum -a 256 < "$disk" | cut -d' ' -f1)
                perl -e 'local $/; my $disk = <STDIN>;
                         substr($disk, 512, 24) = "FUMRES01" . pack("q<*", @ARGV);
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
            printf BADARG01 > "$disk"
            truncate -s 4096 "$disk"
            reject_record "$output/$guest.Image"
            printf FUMARG01 > "$disk"
            truncate -s 4096 "$disk"
            assemble vz-block-record-svc-control "${common[@]}" "$graph_arg" \
                -DFUMA_VZ_WRITE -DFUMA_VZ_GRAPH_RECORD=0x4654 -DFUMA_EXPECTED=0
            reject_record "$output/vz-block-record-svc-control.Image"
            if [[ ${2:-} == --квитанция ]]; then
                mode=$1
                graph_receipt "$source" "$assembly" "${#cases[@]}" true "$guest" |
                    jq -c --arg guest "$guest" --slurpfile cases <(printf '%s\n' "${cases[@]}") '
                        . + {"virtioBlock64":$cases,"уровеньВычисления":0,"уровеньVirtIO":1,"контрольВозвратаSVC":true}
                        | if $guest == "vz-block-record-machine" then . + {"прямаяКодировка":true} else . end'
            else
                printf 'VirtIO PCI Int64: %s записей, неверные метки формата и возврата отклонены\n' "${#cases[@]}"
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
    --vz-канал-ввода|--vz-журнал-отчётов|--vz-журнал-аккорда-из-отчётов|--vz-кадр-аккорда-из-отчётов|--vz-ручной-аккорд|--vz-журнал-указателя|--vz-журнал-сеанса-из-отчётов|--vz-живой-сеанс)
        [[ $# == 1 || ( $# == 2 && $1 == --vz-живой-сеанс && $2 == /* && -f $2 && -r $2 ) ]]
        report_chord=false
        report_frame=false
        report_manual=false
        report_pointer=false
        report_mixed=false
        case "$1" in
            --vz-журнал-аккорда-из-отчётов) report_chord=true ;;
            --vz-кадр-аккорда-из-отчётов) report_chord=true; report_frame=true ;;
            --vz-ручной-аккорд) report_chord=true; report_frame=true; report_manual=true ;;
            --vz-журнал-указателя) report_frame=true; report_pointer=true ;;
            --vz-журнал-сеанса-из-отчётов|--vz-живой-сеанс) report_chord=true; report_frame=true; report_mixed=true ;;
        esac
        if [[ $1 != --vz-канал-ввода ]]; then
            build_vz
            scratch=$(mktemp -d "$output/hid-journal.XXXXXXXX")
            stem="${scratch##*/}/hid-journal"
            jq -er -f "$source_dir/выпустить-переход-листа-a64.jq" \
                "$repo/fuma/packages/текстовый-буфер/листы-и-холст.json" > "$scratch/transition.s"
            input_flags=()
            if [[ $report_chord == true ]]; then
                build_native_graph "$scratch" "$source_dir/выпустить-аккорд-a64.jq" \
                    "$repo/fuma/packages/текстовый-буфер/аккорд-переноса-строки.json"
                input_flags=(-DFUMA_A64_HID_CHORD_JOURNAL -DFUMA_A64_SHEET_CHORD
                    "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"")
            fi
            if [[ $report_pointer == true ]]; then
                build_native_graph "$scratch" "$source_dir/выпустить-выбор-холста-a64.jq" "$source_dir/выбор-холста.json"
                input_flags=(-DFUMA_A64_POINTER_JOURNAL -DFUMA_A64_CANVAS_JOURNAL
                    "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"")
            fi
            if [[ $report_mixed == true ]]; then
                mkdir "$scratch/canvas"
                build_native_graph "$scratch/canvas" "$source_dir/выпустить-выбор-холста-a64.jq" "$source_dir/выбор-холста.json"
                input_flags+=(-DFUMA_A64_MIXED_JOURNAL -DFUMA_A64_CANVAS_JOURNAL
                    "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"")
            fi
            if [[ $report_frame == true ]]; then
                build_sheet_frame_probe "$scratch"
                input_flags+=(-DFUMA_VZ_GPU -DFUMA_A64_SHEET_DISPLAY -DFUMA_A64_SHEET_PIXELS
                    -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2
                    "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\"")
                [[ $1 == --vz-живой-сеанс ]] || input_flags+=(-DFUMA_GPU_HOLD_FRAME)
            fi
            assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
                -DFUMA_EXPECTED=11 -DFUMA_VZ_WRITE -DFUMA_A64_SHEET_JOURNAL -DFUMA_A64_HID_JOURNAL \
                "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" ${input_flags[@]+"${input_flags[@]}"}
        else
            stem=vz-hid-channel
            assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x107f \
                -DFUMA_VZ_BLOCK -DFUMA_EXPECTED=11 -DFUMA_A64_VZ_LIVE_HID
        fi
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
        xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
            -D FUMA_FRAME_HELPER "$source_dir/ПроверкаВвода.swift" "$source_dir/ПроверкаКадра.swift" \
            -o "$output/vz-hid-window"
        codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz-hid-window"
        if [[ $1 != --vz-канал-ввода ]]; then
            original='Первый лист'
            if [[ $report_pointer == true || $report_mixed == true ]]; then
                seed_index=2
                seed_visible=0
                if [[ $report_mixed == true ]]; then
                    seed_index=0
                    seed_visible=1
                fi
                /usr/bin/perl -e '
                    my ($index, $visible, @sheets) = @ARGV;
                    print "\0" x 512, pack("Q<3", $index, 3, $visible);
                    print pack("Ca60", length($_), $_) for @sheets;
                    print "\0" x (61 * 5 + 512 * 6);
                ' "$seed_index" "$seed_visible" "$original" 'Второй лист' 'Третий лист' > "$scratch/seed.raw"
            else
                /usr/bin/perl -e '
                    my $text=$ARGV[0];
                    my $record=pack("Ca60", length($text), $text);
                    print "\0" x 512, pack("Q<3", 0, 1, 1), $record, "\0" x (61 * 7 + 512 * 6);
                ' "$original" > "$scratch/seed.raw"
            fi
            if [[ $1 == --vz-живой-сеанс ]]; then
                printf '\003' | dd of="$scratch/seed.raw" bs=1 seek=$((512 + 468)) conv=notrunc 2>/dev/null
                if [[ $# == 2 ]]; then
                    [[ $(wc -c < "$2") -eq 4096 ]]
                    cp -- "$2" "$scratch/seed.raw"
                fi
                cp "$scratch/seed.raw" "$scratch/live.raw"
                printf 'Каталог живого сеанса Apple VM: %s\n' "$scratch"
                /usr/bin/perl -e 'alarm 310; exec @ARGV or die $!' \
                    "$output/vz-hid-window" "$output/$stem.Image" "$scratch/live.raw" --живой-сеанс |
                    cmp <(printf 'FUMA:VZ:HID:OK\n') -
                if ! cmp -s "$scratch/seed.raw" "$scratch/live.raw"; then
                    cp "$scratch/seed.raw" "$scratch/replay.raw"
                    dd if="$scratch/live.raw" of="$scratch/replay.raw" bs=512 count=1 conv=notrunc 2>/dev/null
                    bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/replay.raw" --запись-и-графика |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                    cmp "$scratch/live.raw" "$scratch/replay.raw"
                fi
                exit 0
            fi
            input_mode=()
            expected_frame=перенос-из-отчёта
            frame_filename=перенос.png
            if [[ $report_pointer == true ]]; then
                input_mode=(--указатель-и-экран)
                expected_frame=холст-выбор-3
                frame_filename=выбор.png
                /usr/bin/perl -e 'print "FUMAPTR1", pack("Q<V6", 3, 320, 95, 200, 440, 620, 95), "\0" x 472' \
                    > "$scratch/expected-log"
            elif [[ $report_chord == true ]]; then
                printf '\003' | dd of="$scratch/seed.raw" bs=1 seek=$((512 + 468)) conv=notrunc 2>/dev/null
                input_mode=(--аккорд)
                if [[ $report_frame == true ]]; then
                    input_mode=(--аккорд-и-экран)
                fi
                if [[ $report_mixed == true ]]; then
                    input_mode=(--сеанс-и-экран)
                    expected_frame=лист-пусто
                    frame_filename=сеанс.png
                    /usr/bin/perl -e '
                        print "FUMAINP1", pack("Q<", 13);
                        print pack("Q<2", 0, $_) for (44 << 16, (44 << 16) | 8,
                            (44 << 24) | (13 << 16) | 8, (44 << 16) | 8, 44 << 16, 0, 41 << 16, 0);
                        print pack("Q<V2", 1, @$_) for ([320, 95], [200, 440], [620, 95]);
                        print pack("Q<4", 0, 40 << 16, 0, 0), "\0" x 288;
                    ' > "$scratch/expected-log"
                else
                    /usr/bin/perl -e '
                        print "FUMAHID1", pack("Q<", 6),
                            pack("Q<6", 44 << 16, (44 << 16) | 8, (44 << 24) | (13 << 16) | 8,
                                (44 << 16) | 8, 44 << 16, 0), "\0" x 448;
                    ' > "$scratch/expected-log"
                fi
            else
                /usr/bin/perl -e '
                    print "FUMAHID1", pack("Q<", 4), pack("Q<4", 40 << 16, 0, 41 << 16, 0), "\0" x 464;
                ' > "$scratch/expected-log"
            fi
            cp "$scratch/seed.raw" "$scratch/live.raw"
            cp "$scratch/seed.raw" "$scratch/expected.raw"
            dd if="$scratch/expected-log" of="$scratch/expected.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            if [[ $report_pointer == true ]]; then
                dd if="$scratch/seed.raw" of="$scratch/snapshot" bs=512 skip=1 count=1 2>/dev/null
                printf '\003' | dd of="$scratch/snapshot" bs=1 seek=456 conv=notrunc 2>/dev/null
            elif [[ $report_mixed == true ]]; then
                /usr/bin/perl -e '
                    print pack("Q<3", 3, 4, 1);
                    print pack("Ca60", length($_), $_) for @ARGV;
                    print "\0" x (61 * 4);
                ' $'П\nервый лист' 'Второй лист' 'Третий лист' '' > "$scratch/snapshot"
                printf '\001\003' | dd of="$scratch/snapshot" bs=1 seek=468 conv=notrunc 2>/dev/null
            elif [[ $report_chord == true ]]; then
                /usr/bin/perl -e '
                    my $text=$ARGV[0];
                    print pack("Q<3", 0, 1, 1), pack("Ca60", length($text), $text), "\0" x (61 * 7);
                ' $'П\nервый лист' > "$scratch/snapshot"
                printf '\004' | dd of="$scratch/snapshot" bs=1 seek=468 conv=notrunc 2>/dev/null
            else
                /usr/bin/perl -e '
                    my $text=$ARGV[0];
                    print pack("Q<3", 1, 2, 0), pack("Ca60", length($text), $text), "\0" x (61 * 7);
                ' "$original" > "$scratch/snapshot"
            fi
            dd if="$scratch/snapshot" of="$scratch/expected.raw" bs=512 seek=2 count=1 conv=notrunc 2>/dev/null
            if [[ $report_manual == true ]]; then
                /usr/bin/perl -e 'alarm 110; exec @ARGV or die $!' \
                    "$output/vz-hid-window" "$output/$stem.Image" "$scratch/live.raw" --ручной-аккорд |
                    cmp <(printf 'FUMA:VZ:HID:OK\n') -
            else
                bounded "$output/vz-hid-window" "$output/$stem.Image" "$scratch/live.raw" \
                    ${input_mode[@]+"${input_mode[@]}"} |
                    cmp <(printf 'FUMA:VZ:HID:OK\n') -
            fi
            if [[ $report_manual == true ]]; then
                /usr/bin/perl -0777 -ne '
                    my $n = length($_) / 8;
                    die "Неверный размер журнала окна" if $n != int($n) || $n < 6 || $n > 32;
                    die "Клавиши остались нажаты" unless substr($_, -8) eq "\0" x 8;
                    print "FUMAHID1", pack("Q<", $n), $_, "\0" x (496 - length($_));
                ' "$scratch/отчёты-окна.raw" > "$scratch/expected-log"
                dd if="$scratch/expected-log" of="$scratch/expected.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            fi
            cmp "$scratch/expected.raw" "$scratch/live.raw"

            cp "$scratch/seed.raw" "$scratch/replay.raw"
            dd if="$scratch/live.raw" of="$scratch/replay.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            if [[ $report_frame == true ]]; then
                bounded "$scratch/frame" "$output/$stem.Image" "$scratch/$frame_filename" "$scratch/replay.raw" "$expected_frame"
            else
                bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/replay.raw" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            fi
            cmp "$scratch/live.raw" "$scratch/replay.raw"
            if [[ $report_mixed == true ]]; then
                cp "$scratch/seed.raw" "$scratch/empty.raw"
                bounded "$output/vz-hid-window" "$output/$stem.Image" "$scratch/empty.raw" --сеанс-без-ввода |
                    cmp <(printf 'FUMA:VZ:HID:OK\n') -
                cmp "$scratch/seed.raw" "$scratch/empty.raw"

                resumed="$scratch/продолжение"
                mkdir "$resumed"
                cp "$scratch/live.raw" "$resumed/live.raw"
                bounded "$output/vz-hid-window" "$output/$stem.Image" "$resumed/live.raw" --продолжить-сеанс |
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
                bounded "$scratch/frame" "$output/$stem.Image" "$resumed/повтор.png" "$resumed/replay.raw" лист-пусто
                cmp "$resumed/live.raw" "$resumed/replay.raw"
                printf 'Apple VM: следующий сеанс восстановил снимок и повторил только новые события\n'

                cp "$scratch/seed.raw" "$scratch/full.raw"
                printf '\007' | dd of="$scratch/full.raw" bs=1 seek=520 conv=notrunc 2>/dev/null
                /usr/bin/perl -e 'print "FUMAINP1", pack("Q<5", 2, 0, 40 << 16, 0, 0), "\0" x 464' |
                    dd of="$scratch/full.raw" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$scratch/full.raw" "$scratch/full-expected.raw"
                dd if="$scratch/full.raw" of="$scratch/full-expected.raw" \
                    bs=512 skip=1 seek=2 count=1 conv=notrunc 2>/dev/null
                bounded "$scratch/frame" "$output/$stem.Image" "$scratch/full.png" "$scratch/full.raw" сеанс-строка
                cmp "$scratch/full-expected.raw" "$scratch/full.raw"
            fi

            cp "$scratch/seed.raw" "$scratch/invalid.raw"
            dd if="$scratch/live.raw" of="$scratch/invalid.raw" bs=512 count=1 conv=notrunc 2>/dev/null
            if [[ $report_mixed == true ]]; then
                printf '\002' | dd of="$scratch/invalid.raw" bs=1 seek=16 conv=notrunc 2>/dev/null
            elif [[ $report_pointer == true ]]; then
                /usr/bin/perl -e 'print pack("V", 640)' |
                    dd of="$scratch/invalid.raw" bs=1 seek=16 conv=notrunc 2>/dev/null
            else
                printf '\001' | dd of="$scratch/invalid.raw" bs=1 seek=16 conv=notrunc 2>/dev/null
            fi
            cp "$scratch/invalid.raw" "$scratch/invalid-expected.raw"
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/invalid.raw" --запись \
                > "$scratch/invalid.stdout" 2> "$scratch/invalid.stderr" || status=$?
            [[ $status == 4 && ! -s "$scratch/invalid.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/invalid.stderr"
            cmp "$scratch/invalid-expected.raw" "$scratch/invalid.raw"
            printf 'Apple VM: записанные отчёты и повтор совпали побайтно. Каталог проверки: %s\n' "$scratch"
            exit 0
        fi
        bounded "$output/vz-hid-window" "$output/vz-hid-channel.Image" |
            cmp <(printf 'FUMA:VZ:HID:OK\n') -
        status=0
        bounded "$output/vz-hid-window" "$output/vz-hid-channel.Image" --контроль \
            > "$output/vz-hid-channel-control.stdout" 2> "$output/vz-hid-channel-control.stderr" || status=$?
        [[ $status == 1 && ! -s "$output/vz-hid-channel-control.stdout" ]]
        printf 'timeout\n' | cmp - "$output/vz-hid-channel-control.stderr"
        printf '%s\n' 'Apple VM: четыре отчёта AppKit проверены в ARM64, подмена Esc отклонена'
        ;;
    --vz-xhci-адресация)
        [[ $# == 1 || ( $# == 2 && ( $2 == --отключённый-слот || $2 == --без-ep0 ) ) ]]
        build_vz
        flags=(-DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_XHCI_ADDRESS_PROBE -DFUMA_EXPECTED=11)
        case "${2:-}" in
            --отключённый-слот)
                stem=vz-xhci-address-disabled
                message='Apple VM: Address Device для отключённого слота вернул Slot Not Enabled'
                ;;
            --без-ep0)
                flags+=(-DFUMA_XHCI_ADDRESS_ENABLED -DFUMA_XHCI_ADDRESS_NO_EP0)
                stem=vz-xhci-address-no-ep0
                message='Apple VM: Address Device без Add Context для EP0 вернул TRB Error, следующий No Op прошёл'
                ;;
            *)
                flags+=(-DFUMA_XHCI_ADDRESS_ENABLED)
                stem=vz-xhci-address-enabled
                message='Apple VM: Address Device перевёл слот xHCI в Default'
                ;;
        esac
        assemble "$stem" "${flags[@]}"
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" --клавиатура |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        printf '%s\n' "$message"
        ;;
    --vz-обороты-xhci)
        [[ $# == 1 ]]
        build_vz
        flags=(-DFUMA_VZ -DFUMA_VZ_XHCI -DFUMA_XHCI_RING_WRAP -DFUMA_EXPECTED=11)
        assemble vz-xhci-wrap "${flags[@]}"
        bounded "$output/vz" --проверить-arm64 "$output/vz-xhci-wrap.Image" --клавиатура |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        assemble vz-xhci-no-event-toggle "${flags[@]}" -DFUMA_XHCI_NO_EVENT_WRAP_TOGGLE
        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-xhci-no-event-toggle.Image" --клавиатура \
            > "$output/vz-xhci-no-event-toggle.stdout" 2> "$output/vz-xhci-no-event-toggle.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-xhci-no-event-toggle.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-xhci-no-event-toggle.stderr"
        printf 'Apple VM: 39 команд xHCI выполнены, неверная фаза кольца событий отклонена\n'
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
        printf 'ARM64: xHCI выполнил No Op, сбросил USB-порт и повторно выделил освобождённый слот\n'
        ;;
    --vz-прямой-журнал-листов|--vz-журнал-и-графика|--vz-кадры-листов|--vz-журнал-аккорда|--vz-кадры-выбора-холста|--vz-сеанс-листов-и-холста)
        [[ $# == 1 ]]
        build_vz
        graph="$repo/fuma/packages/текстовый-буфер/листы-и-холст.json"
        scratch=$(mktemp -d "$output/sheet-journal.XXXXXXXX")
        stem="${scratch##*/}/journal"
        jq -er -f "$source_dir/выпустить-переход-листа-a64.jq" "$graph" > "$scratch/transition.s"
        display=()
        write_mode=--запись
        if [[ $1 == --vz-журнал-и-графика || $1 == --vz-кадры-листов || $1 == --vz-кадры-выбора-холста || $1 == --vz-сеанс-листов-и-холста ]]; then
            display=(-DFUMA_A64_SHEET_DISPLAY -DFUMA_VZ_GPU -DFUMA_GPU_CAPSETS=0
                -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2)
            write_mode=--запись-и-графика
        fi
        if [[ $1 == --vz-кадры-листов || $1 == --vz-кадры-выбора-холста || $1 == --vz-сеанс-листов-и-холста ]]; then
            build_sheet_frame_probe "$scratch"
            display+=(-DFUMA_A64_SHEET_PIXELS -DFUMA_GPU_HOLD_FRAME "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\"")
        fi
        if [[ $1 == --vz-журнал-аккорда ]]; then
            build_native_graph "$scratch" "$source_dir/выпустить-аккорд-a64.jq" \
                "$(dirname "$graph")/аккорд-переноса-строки.json"
            display+=(-DFUMA_A64_SHEET_CHORD "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"")
        fi
        if [[ $1 == --vz-кадры-выбора-холста ]]; then
            build_native_graph "$scratch" "$source_dir/выпустить-выбор-холста-a64.jq" "$source_dir/выбор-холста.json"
            display+=(-DFUMA_A64_CANVAS_JOURNAL "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"")
        fi
        if [[ $1 == --vz-сеанс-листов-и-холста ]]; then
            mkdir "$scratch/chord" "$scratch/canvas"
            build_native_graph "$scratch/chord" "$source_dir/выпустить-аккорд-a64.jq" \
                "$(dirname "$graph")/аккорд-переноса-строки.json"
            build_native_graph "$scratch/canvas" "$source_dir/выпустить-выбор-холста-a64.jq" "$source_dir/выбор-холста.json"
            display+=(-DFUMA_A64_SHEET_CHORD -DFUMA_A64_CANVAS_JOURNAL
                "-DFUMA_GRAPH_MACHINE=\"$scratch/chord/transition.bin\""
                "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"")
        fi
        assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 -DFUMA_A64_SHEET_JOURNAL \
            "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" ${display[@]+"${display[@]}"}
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
        if [[ $1 == --vz-сеанс-листов-и-холста ]]; then
            before='ПервыйSecond line'
            after=$'Первый\nSecond line'
            disk="$scratch/session.raw"
            truncate -s 4096 "$disk"
            sheet_snapshot 0 1 "$before" > "$scratch/seed"
            printf '\015' | dd of="$scratch/seed" bs=1 seek=468 conv=notrunc 2>/dev/null
            dd if="$scratch/seed" of="$disk" bs=512 seek=1 conv=notrunc 2>/dev/null
            slot=2
            capture_session() {
                local mode=$1 index=$2 visible=$3 content=$4
                shift 4
                dd if="$scratch/event" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$scratch/expected"
                if [[ $index == 0 ]]; then
                    sheet_snapshot "$index" "$visible" "$content" > "$scratch/snapshot"
                else
                    sheet_snapshot "$index" "$visible" "$content" '' > "$scratch/snapshot"
                fi
                /usr/bin/perl -e 'print pack("C14", @ARGV)' "$@" |
                    dd of="$scratch/snapshot" bs=1 seek=456 conv=notrunc 2>/dev/null
                dd if="$scratch/snapshot" of="$scratch/expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                bounded "$scratch/frame" "$output/$stem.Image" "$scratch/$slot-$mode.png" "$disk" "$mode"
                cmp "$disk" "$scratch/expected"
                slot=$((slot + 1))
            }
            session_key() {
                /usr/bin/perl -e 'print pack("C4", @ARGV), "\0" x 508' "$1" "$2" "$3" "$4" > "$scratch/event"
            }
            session_key 44 0 1 0
            capture_session сеанс-строка 0 1 "$before" 1 0 0 0 44 0 1 0 0 0 0 0 13 0
            session_key 227 8 1 0
            capture_session сеанс-строка 0 1 "$before" 2 227 0 0 44 0 1 0 227 8 1 0 13 0
            session_key 13 8 1 106
            capture_session лист-текст 0 1 "$after" 0 227 13 7 0 0 0 0 0 0 0 0 14 0
            session_key 41 8 1 0
            capture_session сеанс-холст 0 0 "$after" 0 227 13 7 0 0 0 0 0 0 0 0 14 0
            /usr/bin/perl -e 'print pack("Q<3", 200, 440, 1), "\0" x 488' > "$scratch/event"
            capture_session сеанс-выбор 0 0 "$after" 0 227 13 7 0 0 0 0 0 0 0 0 14 1
            session_key 40 8 1 0
            capture_session лист-пусто 1 1 "$after" 0 227 13 7 0 0 0 0 0 0 0 0 1 1
            printf 'Единый сеанс листов и холста: %s\n' "$scratch"
            exit 0
        fi
        if [[ $1 == --vz-кадры-выбора-холста ]]; then
            disk="$scratch/canvas.raw"
            truncate -s 4096 "$disk"
            sheet_snapshot 1 0 "$original" 'Второй лист' > "$scratch/seed"
            dd if="$scratch/seed" of="$disk" bs=512 seek=1 conv=notrunc 2>/dev/null
            slot=2
            capture_canvas_click() {
                local x=$1 y=$2 selected=$3
                /usr/bin/perl -e 'print pack("Q<2", @ARGV), "\0" x 496' "$x" "$y" > "$scratch/event"
                dd if="$scratch/event" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                cp "$disk" "$scratch/expected"
                cp "$scratch/seed" "$scratch/snapshot"
                /usr/bin/perl -e 'print pack("C", $ARGV[0])' "$selected" |
                    dd of="$scratch/snapshot" bs=1 seek=456 conv=notrunc 2>/dev/null
                dd if="$scratch/snapshot" of="$scratch/expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                bounded "$scratch/frame" "$output/$stem.Image" "$scratch/$slot-выбор-$selected.png" \
                    "$disk" "холст-выбор-$selected"
                cmp "$disk" "$scratch/expected"
                slot=$((slot + 1))
            }
            capture_canvas_click 320 95 2 # Вторая карточка.
            capture_canvas_click 200 440 1 # Кнопка «Следующий» возвращает первую.
            capture_canvas_click 620 95 1 # Промах сохраняет выбор.
            printf 'Кадры выбора холста: %s\n' "$scratch"
            exit 0
        fi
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
        if [[ $1 == --vz-журнал-аккорда ]]; then
            for layout in латиница дворак; do
                disk="$scratch/$layout.raw"
                key_j=$(jq -er '."вниз"."0" | to_entries | map(select(.value."текст" == "j"))
                    | if length == 1 then .[0].key | tonumber else error("Неоднозначная клавиша j") end' \
                    "$repo/fuma/packages/раскладка-клавиатуры/$layout.json")
                if [[ $layout == латиница ]]; then
                    prefix='П'
                    suffix='ервый лист · 🌱'
                    caret=3
                else
                    prefix='Пе'
                    suffix='рвый лист · 🌱'
                    caret=5
                fi
                [[ "$prefix$suffix" == "$original" ]]
                truncate -s 4096 "$disk"
                dd if="$scratch/seed" of="$disk" bs=512 seek=1 conv=notrunc 2>/dev/null
                /usr/bin/perl -e 'print pack("C", $ARGV[0])' "$caret" |
                    dd of="$disk" bs=1 seek=$((512 + 468)) conv=notrunc 2>/dev/null
                slot=2
                apply_chord_key() {
                    local key=$1 modifiers=$2 phase=$3 symbol=$4 visible=$5 text=$6 cursor=$7
                    shift 7
                    /usr/bin/perl -e 'print pack("C4", @ARGV), "\0" x 508' "$key" "$modifiers" "$phase" "$symbol" > "$scratch/event"
                    dd if="$scratch/event" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
                    cp "$disk" "$scratch/expected"
                    sheet_snapshot 0 "$visible" "$text" > "$scratch/snapshot"
                    /usr/bin/perl -e 'print pack("C12", @ARGV)' "$@" > "$scratch/chord-state"
                    dd if="$scratch/chord-state" of="$scratch/snapshot" bs=1 seek=456 conv=notrunc 2>/dev/null
                    /usr/bin/perl -e 'print pack("C", $ARGV[0])' "$cursor" |
                        dd of="$scratch/snapshot" bs=1 seek=468 conv=notrunc 2>/dev/null
                    dd if="$scratch/snapshot" of="$scratch/expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                    bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$disk" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                    cmp "$disk" "$scratch/expected"
                    slot=$((slot + 1))
                }
                line="$prefix"$'\n'"$suffix"
                after_caret=$((caret + 1))
                apply_chord_key 44 0 1 0 1 "$original" "$caret" 1 0 0 0 44 0 1 0
                apply_chord_key 227 8 1 0 1 "$original" "$caret" 2 227 0 0 44 0 1 0 227 8 1 0
                if [[ $layout == латиница ]]; then
                    cp "$disk" "$scratch/invalid-caret.raw"
                    /usr/bin/perl -e 'print pack("C4", $ARGV[0], 8, 1, 106)' "$key_j" |
                        dd of="$scratch/invalid-caret.raw" bs=1 count=4 conv=notrunc 2>/dev/null
                    printf '\002' | dd of="$scratch/invalid-caret.raw" bs=1 seek=$((3 * 512 + 468)) conv=notrunc 2>/dev/null
                    cp "$scratch/invalid-caret.raw" "$scratch/invalid-expected.raw"
                    status=0
                    bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/invalid-caret.raw" --запись \
                        > "$scratch/invalid.stdout" 2> "$scratch/invalid.stderr" || status=$?
                    [[ $status == 4 && ! -s "$scratch/invalid.stdout" ]]
                    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/invalid.stderr"
                    cmp "$scratch/invalid-expected.raw" "$scratch/invalid-caret.raw"
                fi
                apply_chord_key "$key_j" 8 1 106 1 "$line" "$after_caret" 0 227 "$key_j" 7
                apply_chord_key "$key_j" 8 3 106 1 "$line" "$after_caret" 0 227 "$key_j" 7
                apply_chord_key "$key_j" 8 2 106 1 "$line" "$after_caret" 0 227 "$key_j" 3
                apply_chord_key 41 8 1 0 0 "$line" "$after_caret" 0 227 "$key_j" 3
                printf 'Apple VM: %s, шесть запусков, один LF, снимки совпали побайтно\n' "$layout"
            done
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
    --vz-выбор-холста)
        [[ $# == 1 ]]
        build_vz
        scratch=$(mktemp -d "$output/canvas-selection.XXXXXXXX")
        stem="${scratch##*/}/selection"
        graph="$source_dir/выбор-холста.json"
        cases="$source_dir/эталоны-выбора-холста.json"
        build_native_graph "$scratch" "$source_dir/выпустить-выбор-холста-a64.jq" "$graph"
        jq -er '.[] | ."вход" | [(."текст"|if . then 1 else 0 end), ."число", ."выбранный", ."действие", ."строка"]
            | "    .quad " + (map(tostring) | join(", "))' "$cases" > "$scratch/cases.S"
        jq -er '.[] | ."ответ"' "$cases" | /usr/bin/perl -ne 'print pack("Q<", $_)' > "$scratch/expected"
        assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 -DFUMA_A64_CANVAS_SELECTION \
            "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" "-DFUMA_A64_SHEET_CASES=\"$scratch/cases.S\""
        printf 2 > "$scratch/disk.raw"
        truncate -s 4096 "$scratch/disk.raw"
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/disk.raw" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        count=$(jq -er length "$cases")
        dd if="$scratch/disk.raw" of="$scratch/actual" bs=1 skip=512 count=$((8 * count)) 2>/dev/null
        cmp "$scratch/expected" "$scratch/actual"
        printf 'Apple VM: выбор истории совпал с %s эталонами\n' "$count"
        ;;
    --vz-строки-fumos)
        [[ $# == 3 && $2 == /* && $3 == /* && -r $2 && -r $3 ]]
        lld=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
        [[ "$lld" == /* && -x "$lld" ]]
        linker=("$lld")
        [[ ${lld##*/} != lld ]] || linker+=(-flavor gnu)
        build_vz
        scratch=$(mktemp -d "$output/utf8-graph.XXXXXXXX")
        jq -e 'if type == "array" and length == 23 then . + [
            {"вход":{"длина":64,"байты":[range(64)]},
             "ожидание":{"длина":64,"байты":[range(64)],"скаляры":[range(64)|[.,.,1]]}},
            {"вход":{"длина":65,"байты":[range(65)]},
             "ожидание":{"отказ":"предел","смещение":null}}
        ] else error("Ожидались 23 исходных эталона UTF-8") end' "$3" > "$scratch/эталоны.json"
        jq 'first(.[] | select((."ожидание"."скаляры"? // []) | length > 0))
            ."ожидание"."скаляры"[0][0] |= . + 1' "$scratch/эталоны.json" > "$scratch/контроль.json"
        "$llvm_bin/clang" --target=aarch64-none-elf -c "$source_dir/загрузка-графа-json-a64.S" -o "$scratch/boot.o"
        for variant in эталоны контроль; do
            stem="$scratch/$variant"
            node "$source_dir/выпустить-граф-json-a64.mjs" "$2" "$stem.json" > "$stem.c"
            "$llvm_bin/clang" --target=aarch64-none-elf -mgeneral-regs-only -ffreestanding -fno-builtin \
                -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror \
                -I "$source_dir" -c "$stem.c" -o "$stem.o"
            "${linker[@]}" -m aarch64elf -T "$source_dir/размещение-интерпретатора-vz.ld" \
                "$scratch/boot.o" "$stem.o" -o "$stem.elf"
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$stem.elf") ]]
            relocations=$("$llvm_bin/llvm-readelf" --relocations "$stem.elf")
            [[ "$relocations" != *R_AARCH64_* ]]
            "$llvm_bin/llvm-objcopy" -O binary "$stem.elf" "$stem.Image"
            image_size=$(od -An -tu8 -j16 -N8 "$stem.Image" | tr -d '[:space:]')
            [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$stem.Image") ]]
            truncate -s "$image_size" "$stem.Image"
        done
        bounded "$output/vz" --проверить-arm64 "$scratch/эталоны.Image" |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        status=0
        bounded "$output/vz" --проверить-arm64 "$scratch/контроль.Image" \
            > "$scratch/контроль.stdout" 2> "$scratch/контроль.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$scratch/контроль.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/контроль.stderr"
        printf 'Apple VM: UTF-8-граф прошёл 25 эталонов, подмена скаляра отклонена — %s\n' "$scratch"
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
    --vz-прямой-аккорд)
        [[ $# == 1 ]]
        build_vz
        package="$repo/fuma/packages/текстовый-буфер"
        layouts="$repo/fuma/packages/раскладка-клавиатуры"
        scratch=$(mktemp -d "$output/chord.XXXXXXXX")
        stem="${scratch##*/}/chord"
        build_native_graph "$scratch" "$source_dir/выпустить-аккорд-a64.jq" "$package/аккорд-переноса-строки.json"
        jq -ec --slurpfile latin "$layouts/латиница.json" --slurpfile dvorak "$layouts/дворак.json" \
            -f "$source_dir/эталоны-аккорда-a64.jq" "$package/эталоны-аккорда-переноса.json" > "$scratch/cases.jsonl"
        jq -r '.input | "    .byte " + (map(tostring)|join(", "))' "$scratch/cases.jsonl" > "$scratch/cases.S"
        jq -r '.expected | @tsv' "$scratch/cases.jsonl" | /usr/bin/perl -ane 'print pack("C*", @F)' > "$scratch/expected"
        assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" \
            "-DFUMA_A64_CHORD_CASES=\"$scratch/cases.S\""
        printf 2 > "$scratch/disk.raw"
        truncate -s 4096 "$scratch/disk.raw"
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/disk.raw" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        size=$(wc -c < "$scratch/expected" | tr -d '[:space:]')
        dd if="$scratch/disk.raw" of="$scratch/actual" bs=1 skip=512 count="$size" 2>/dev/null
        cmp "$scratch/expected" "$scratch/actual"
        printf 'Apple VM: прямой выпуск аккорда сверил %s байт в %s эталонах\n' \
            "$size" "$(wc -l < "$scratch/cases.jsonl" | tr -d '[:space:]')"
        ;;
    --vz-прямой-переход-листа)
        [[ $# == 1 ]]
        build_vz
        package="$repo/fuma/packages/текстовый-буфер"
        graph="$package/листы-и-холст.json"
        cases="$package/эталоны-листов.json"
        compiler="$source_dir/выпустить-переход-листа-a64.jq"
        scratch=$(mktemp -d "$output/native-sheets.XXXXXXXX")
        stem="${scratch##*/}/sheets"
        jq -er -f "$compiler" "$graph" > "$scratch/transition.s"
        jq -er '.[] | [
            ."вход"."лист", (."вход"."листы"|length), (."вход"."текст"|if . then 1 else 0 end),
            ."вход"."событие"."клавиша", (."вход"."событие"."фаза"|if . == "вниз" then 1 else 0 end)
        ] | "    .quad " + (map(tostring)|join(", "))' "$cases" > "$scratch/cases.s"
        jq -er '.[] | [."ожидание"."лист", (."ожидание"."листы"|length),
            (."ожидание"."текст"|if . then 1 else 0 end)] | @tsv' "$cases" > "$scratch/expected.tsv"

        # Контроли компилятора. Код клавиши входит в выпуск, изменение семантики отклоняется.
        jq '."шаги"[0]."аргументы"."граф"."переменные"[1]."значение"[2] = 42' "$graph" > "$scratch/mutant.json"
        jq -er -f "$compiler" "$scratch/mutant.json" > "$scratch/mutant.s"
        grep -Fx '    cmp x3, #42' "$scratch/mutant.s" >/dev/null
        jq '."шаги"[0]."аргументы"."граф"."результат"."текст"[2] = ["ложь"]' "$graph" > "$scratch/unsupported.json"
        if jq -er -f "$compiler" "$scratch/unsupported.json" > /dev/null 2> "$scratch/unsupported.log"; then
            printf '%s\n' 'Компилятор принял неподдерживаемый граф' >&2
            exit 1
        fi
        grep -F 'Прямой выпуск поддерживает только проверенную форму графа листов' "$scratch/unsupported.log" >/dev/null

        assemble "$stem" -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK \
            -DFUMA_VZ_WRITE -DFUMA_EXPECTED=11 "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" \
            "-DFUMA_A64_SHEET_CASES=\"$scratch/cases.s\""
        [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/$stem.o") ]]
        printf 2 > "$scratch/disk.raw"
        truncate -s 4096 "$scratch/disk.raw"
        bounded "$output/vz" --проверить-arm64 "$output/$stem.Image" "$scratch/disk.raw" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        count=$(jq -er length "$cases")
        /usr/bin/perl -e '
            seek STDIN, 512, 0 or die $!;
            my $size = 24 * $ARGV[0];
            read(STDIN, my $data, $size) == $size or die "Неполный сектор результата";
            my @words = unpack("Q<*", $data);
            print join("\t", splice(@words, 0, 3)), "\n" while @words;
        ' "$count" < "$scratch/disk.raw" > "$scratch/actual.tsv"
        cmp "$scratch/expected.tsv" "$scratch/actual.tsv"
        printf 'Apple VM: прямой ARM64 сверил индекс, число листов и видимость текста в %s эталонах\n' "$count"
        ;;
    --vz-сравнение-swift-arm64)
        [[ $# == 1 ]]
        build_vz
        build_probe
        bash "$source_dir/сравнить-swift-arm64.sh" "$probe" "$output/vz" "$output" "$llvm_bin"
        ;;
    --vz-графика|--vz-кадр|--vz-два-кадра)
        [[ $# == 1 ]]
        common=(-DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11
            -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU -DFUMA_EXPECTED_PCI_CAPS=7)
        if [[ $1 != --vz-графика ]]; then
            frame_flags=()
            frame_args=()
            if [[ $1 == --vz-два-кадра ]]; then
                frame_flags=(-DFUMA_GPU_TWO_FRAMES)
                frame_args=(--два-кадра)
            fi
            assemble vz-gpu-frame "${common[@]}" -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 \
                -DFUMA_GPU_RESOURCE_FORMAT=2 -DFUMA_GPU_HOLD_FRAME ${frame_flags[@]+"${frame_flags[@]}"}
            [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$output/vz-gpu-frame.o") ]]
            xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
                "$source_dir/ПроверкаКадра.swift" -o "$output/vz-frame"
            codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz-frame"
            bounded "$output/vz-frame" "$output/vz-gpu-frame.Image" "$output/vz-gpu-frame.png" ${frame_args[@]+"${frame_args[@]}"}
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
        bounded "$output/vz" --проверить-arm64 "$output/vz.Image" > "$output/vz.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz.stdout"

        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-control.Image" \
            > "$output/vz-control.stdout" 2> "$output/vz-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-control.stderr"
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
                encode_graph_binary "$translation" "$output/boundary-graph"
                assemble vz-boundary-machine "${guest_args[@]}" \
                    "-DFUMA_GRAPH_MACHINE=\"$output/boundary-graph.bin\"" "-DFUMA_CASES=\"$output/boundary-cases.s\""
                cmp "$output/vz-boundary.Image" "$output/vz-boundary-machine.Image"
                guest=vz-boundary-machine
            fi
            bounded "$output/vz" --проверить-arm64 "$output/$guest.Image" |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            assemble vz-boundary-control "${guest_args[@]}" \
                "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$output/boundary-control.s\""
            status=0
            bounded "$output/vz" --проверить-arm64 "$output/vz-boundary-control.Image" \
                > "$output/vz-boundary-control.stdout" 2> "$output/vz-boundary-control.stderr" || status=$?
            [[ "$status" == 4 && ! -s "$output/vz-boundary-control.stdout" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-boundary-control.stderr"
            case_count=$(jq length "$fixtures")
            if [[ $2 == --vz-el0 && $name == программа ]]; then
                assemble vz-boundary-svc-control -DFUMA_VZ -DFUMA_EXPECTED=0 -DFUMA_CASES_EL0=0x4654 \
                    "-DFUMA_GRAPH=\"$output/boundary-graph.s\"" "-DFUMA_CASES=\"$output/boundary-cases.s\""
                status=0
                bounded "$output/vz" --проверить-arm64 "$output/vz-boundary-svc-control.Image" \
                    > "$output/vz-boundary-svc-control.stdout" 2> "$output/vz-boundary-svc-control.stderr" || status=$?
                [[ "$status" == 4 && ! -s "$output/vz-boundary-svc-control.stdout" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-boundary-svc-control.stderr"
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
