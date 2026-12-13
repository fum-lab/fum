#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
lld=${FUMA_LLD:-"$llvm/ld.lld"}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
arm64="$repo/Приложения/FUMA/Симуляторы/ARM64"
unicode="$repo/fuma/packages/правила-unicode"
build=${FUMA_RV64_OUTPUT:-"$repo/.fum-sdk"}
[[ ( $# == 4 && ( $1 == --граф || $1 == --граф-редактора ) ) || ( $# -ge 5 && $1 == --журнал-leap ) || ( $# == 2 && $1 == --собрать-повтор-leap && $2 == /* && ! -e $2 && ! -L $2 ) || $# == 0 || ( $# == 1 && ( $1 == --журнал || $1 == --диск || $1 == --нормализация ) ) ]] || exit 2
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-ucd-catalog.XXXXXXXX")

if [[ ${1:-} == --журнал-leap ]]; then
    guest=$2
    expected_disk=$3
    shift 3
    [[ -r $guest ]]
    for disk in "$expected_disk" "$@"; do [[ $(wc -c < "$disk") -eq 4096 ]]; done
    shasum -a 256 "$expected_disk" "$@" > "$output/диски.sha256"
    for pass in 1 2; do
        replay="$output/повтор-$pass.raw"
        cp "$1" "$replay"
        bash "$own/повторить-ввод.sh" "$guest" "$replay" > "$output/leap-disk.stdout"
        printf 'FUMA:OK\n' | cmp - "$output/leap-disk.stdout"
        cmp "$expected_disk" "$replay"
    done
    reopened="$output/повтор-сохранённого.raw"
    cp "$output/повтор-1.raw" "$reopened"
    bash "$own/повторить-ввод.sh" "$guest" "$reopened" > "$output/leap-disk.stdout"
    printf 'FUMA:OK\n' | cmp - "$output/leap-disk.stdout"
    cmp "$expected_disk" "$reopened"
    shift
    for disk do
        result=0
        changed="$output/отказ.raw"
        cp "$disk" "$changed"
        bash "$own/повторить-ввод.sh" "$guest" "$changed" > "$output/leap-disk.stdout" || result=$?
        [[ $result == 1 ]]
        printf 'FUMA:NO\n' | cmp - "$output/leap-disk.stdout"
        cmp "$disk" "$changed"
    done
    shasum -c "$output/диски.sha256"
    printf 'RV64: повтор LEAP из FUMAINP2 и контрпробы прошли — %s\n' "$output"
    exit 0
fi

graph_options=()
editor_flags=()
editor_objects=()
if [[ ${1:-} == --граф-редактора || ${1:-} == --собрать-повтор-leap ]]; then
    ucd="$repo/Источники/URL/https/www.unicode.org/Public/17.0.0/ucd"
    graph_options+=(--профиль-редактора)
    editor_flags+=("-DFUMA_EDITOR_GCB=\"$ucd/auxiliary/GraphemeBreakProperty.txt/response.body.txt\""
        "-DFUMA_EDITOR_INCB=\"$ucd/DerivedCoreProperties.txt/response.body.txt\""
        "-DFUMA_EDITOR_EMOJI=\"$ucd/emoji/emoji-data.txt/response.body.txt\""
        "-DFUMA_EDITOR_UNICODE=\"$arm64/начальные-данные/ucd/UnicodeData.txt\"")
    editor_objects+=("$output/editor-ucd.o")
fi

if [[ ${1:-} == --собрать-повтор-leap ]]; then
    bash "$own/связать-переход-leap.sh" > "$output/граф-диска.json"
    node "$arm64/выпустить-граф-json-a64.mjs" "$output/граф-диска.json" --диск-leap > "$output/graph.c"
elif [[ ${1:-} == --нормализация || ${1:-} == --граф || ${1:-} == --граф-редактора ]]; then
    if [[ $1 == --граф || $1 == --граф-редактора ]]; then
        definition=$2
        cases=$3
        cmp -s "$cases" "$4" && exit 2
    else
        definition="$unicode/поток-нормализации.json"
        cases="$unicode/нормализация-гость-входы.json"
    fi
    node "$arm64/выпустить-граф-json-a64.mjs" "$definition" "$cases" ${graph_options[@]+"${graph_options[@]}"} > "$output/graph.c"
elif [[ $# == 1 ]]; then
    bash "$arm64/../подготовить-журнал-ucd.sh" "$output/journal.bin" "$output/queries.inc"
    for resource in 9 12; do
        perl -0777 -pe '
            BEGIN { $resource=shift @ARGV }
            my $count = unpack("Q<", substr($_,8,8));
            my $journal = $_;
            my @entries = grep { unpack("Q<", substr($journal,16+32*$_,8)) == $resource } 0..$count-1;
            die "expected resource $resource" unless @entries == 1;
            my $offset = unpack("Q<", substr($_,32+32*$entries[0],8));
            substr($_,$offset,1) = chr(ord(substr($_,$offset,1)) ^ 1);
        ' "$resource" "$output/journal.bin" > "$output/changed-$resource.bin"
    done
    node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/свойства.json" \
        --свойства-ucd-гостя > "$output/graph.c"
else
    node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/выбрать-кадр.json" \
        "$unicode/выбрать-кадр-входы.json" > "$output/graph.c"
fi

flags=(--target=riscv64-none-elf -march=rv64im -mabi=lp64 -mcmodel=medlow -mno-relax
    -ffreestanding -fno-builtin -fno-stack-protector -ffunction-sections -fdata-sections -O2)
if [[ ${1:-} == --граф-редактора || ${1:-} == --собрать-повтор-leap ]]; then
    node "$arm64/выпустить-граф-json-a64.mjs" "$unicode/свойства.json" --свойства-ucd-гостя > "$output/editor-ucd.c"
    "$llvm/clang" "${flags[@]}" -Wall -Wextra -Werror -I "$arm64" -c "$output/editor-ucd.c" -o "$output/editor-ucd.o"
fi
"$llvm/clang" "${flags[@]}" ${editor_flags[@]+"${editor_flags[@]}"} -Wall -Wextra -Werror -I "$arm64" -c "$output/graph.c" -o "$output/graph.o"
"$llvm/clang" "${flags[@]}" -c "$own/../среда-гостя.c" -o "$output/bytes.o"
"$llvm/clang" "${flags[@]}" -c "$own/среда-гостя.c" -o "$output/platform.o"

build_guest() {
    local variant=$1 relocations
    shift
    "$llvm/clang" "${flags[@]}" "$@" -c "$own/загрузка-интерпретатора.S" -o "$output/boot.o"
    "$lld" -m elf64lriscv --gc-sections -T "$own/размещение-интерпретатора.ld" \
        "$output/boot.o" "$output/graph.o" "$output/bytes.o" "$output/platform.o" ${editor_objects[@]+"${editor_objects[@]}"} -o "$output/$variant.elf"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$output/$variant.elf") ]]
    relocations=$("$llvm/llvm-readelf" --relocations "$output/$variant.elf")
    [[ $relocations == *"There are no relocations in this file."* ]]
}

run_guest() {
    local variant=$1 disk_args=()
    if [[ $# == 2 ]]; then
        disk_args=(-global virtio-mmio.force-legacy=false
            -drive "if=none,id=journal,format=raw,readonly=on,file=$2" -device virtio-blk-device,drive=journal)
    fi
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
        ${disk_args[@]+"${disk_args[@]}"} -bios none -kernel "$output/$variant.elf" </dev/null > "$output/$1.stdout"
}

if [[ ${1:-} == --собрать-повтор-leap ]]; then
    build_guest leap-disk -DFUMA_RV64_LEAP_DISK
    cp "$output/leap-disk.elf" "$2"
    exit 0
fi

if [[ ${1:-} == --нормализация || ${1:-} == --граф || ${1:-} == --граф-редактора ]]; then
    build_guest normalize -DFUMA_RV64_GRAPH_JSON
    run_guest normalize
    printf 'FUMA:OK\n' | cmp - "$output/normalize.stdout"
    if [[ $1 == --граф || $1 == --граф-редактора ]]; then
        cp "$4" "$output/bad-expected.json"
    else
        jq '.[0]."ожидание"."выход" = "65,778,"' "$cases" > "$output/bad-expected.json"
    fi
    node "$arm64/выпустить-граф-json-a64.mjs" "$definition" "$output/bad-expected.json" ${graph_options[@]+"${graph_options[@]}"} > "$output/graph.c"
    "$llvm/clang" "${flags[@]}" ${editor_flags[@]+"${editor_flags[@]}"} -Wall -Wextra -Werror -I "$arm64" -c "$output/graph.c" -o "$output/graph.o"
    build_guest bad-expected -DFUMA_RV64_GRAPH_JSON
    result=0
    run_guest bad-expected || result=$?
    [[ $result == 1 ]]
    printf 'FUMA:NO\n' | cmp - "$output/bad-expected.stdout"
    printf 'RV64: общий граф прошёл, подмена ожидания отклонена — %s\n' "$output"
elif [[ $# == 1 ]]; then
    journal_flags=(-DFUMA_RV64_UCD_JOURNAL "-DFUMA_INITIAL_QUERIES=\"$output/queries.inc\"")
    if [[ $1 == --диск ]]; then
        bytes=$(wc -c < "$output/journal.bin")
        disk_bytes=$(((bytes + 511) / 512 * 512))
        journal_flags+=(-DFUMA_RV64_UCD_JOURNAL_DISK "-DFUMA_UCD_JOURNAL_BYTES=$bytes"
            "-DFUMA_UCD_DISK_BYTES=$disk_bytes")
        for variant in journal changed-9 changed-12; do
            truncate -s "$disk_bytes" "$output/$variant.bin"
        done
        build_guest journal "${journal_flags[@]}"
        run_guest journal "$output/journal.bin"
        printf 'FUMA:OK\n' | cmp - "$output/journal.stdout"

        perl -e 'print pack("V7",0x110000,3,0,1,0x0300,0x036f,9),"\0" x (4096-28)' > "$output/frame.bin"
        frame_crc=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$output/frame.bin")
        cat "$output/journal.bin" "$output/frame.bin" > "$output/ready.bin"
        perl -0777 -pe 'substr($_, -4096+24, 1) = chr(0)' "$output/ready.bin" > "$output/bad-frame.bin"
        build_guest ready "${journal_flags[@]}" "-DFUMA_UCD_FRAME_CRC=$frame_crc" -DFUMA_UCD_FRAME_HITS=2
        build_guest bad-frame "${journal_flags[@]}" "-DFUMA_UCD_FRAME_CRC=$frame_crc" -DFUMA_UCD_FRAME_HITS=0
        for variant in ready bad-frame; do
            run_guest "$variant" "$output/$variant.bin"
            printf 'FUMA:OK\n' | cmp - "$output/$variant.stdout"
        done
        printf 'RV64: чтение дискового кадра GCB при промахе и пересчёт подменённого кадра прошли\n'
    else
        for variant in journal changed-9 changed-12; do
            build_guest "$variant" "${journal_flags[@]}" "-DFUMA_INITIAL_JOURNAL=\"$output/$variant.bin\""
        done
        run_guest journal
        printf 'FUMA:OK\n' | cmp - "$output/journal.stdout"
    fi
    for variant in changed-9 changed-12; do
        status=0
        if [[ $1 == --диск ]]; then
            run_guest journal "$output/$variant.bin" || status=$?
            mv "$output/journal.stdout" "$output/$variant.stdout"
        else
            run_guest "$variant" || status=$?
        fi
        [[ $status == 1 ]]
        printf 'FUMA:NO\n' | cmp - "$output/$variant.stdout"
    done
    printf 'RV64 %s: сегментация и NFC/NFD из FUMJRN01, отказ на подменах GCB и FCE — %s\n' "$1" "$output"
else
    build_guest catalog -DFUMA_RV64_GRAPH_JSON
    run_guest catalog
    printf 'FUMA:OK\n' | cmp - "$output/catalog.stdout"
    printf 'RV64: общий граф выбора кадра UCD прошёл пять случаев — %s\n' "$output"
fi
