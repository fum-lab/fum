#!/bin/bash
set -euo pipefail
umask 077
source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
output=$(mktemp -d "${1:?Каталог сборки}/cycle.XXXXXXXX")
echo "$output"
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
graph="$repo/fuma/packages/обратная-связь/выпустить-сумму-arm64.fuma"
# Общие команды сборки исполнителя и линковки берём из того же профиля VZ.
profile="$source_dir/проверить.sh"
sed -n '/^    --vz-интерпретатор|/,/^        if .*--vz-интерпретатор-эталоны.*then/p' "$profile" |
    sed '1,2d; /build_vz$/d; /build_probe$/d; $d' > "$output/core.sh"
grep -q 'vz-evaluator-core.o' "$output/core.sh"
source "$output/core.sh"
sed -n '/^        elf=.*vz-evaluator.elf/,/^        truncate -s .*image_size/p' "$profile" > "$output/link.sh"
grep -q 'truncate -s' "$output/link.sh"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    "$source_dir/../VZ/Машина.swift" -o "$output/vz"
codesign --sign - --entitlements "$source_dir/../vz.plist" "$output/vz"
for expected in диск 10 11 расхождение; do
    extra=()
    control=-DFUMA_CYCLE_EXPECTED="$expected"
    if [[ $expected == диск ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(-DFUMA_CYCLE_DISK -DFUMA_BLK_FLUSH_REQUIRED)
    elif [[ $expected == расхождение ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        guest_args+=(-DFUMA_BAD_LAST_COMPARE)
    fi
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" ${extra[@]+"${extra[@]}"} -DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_CYCLE_GRAPH=\"$graph\"" \
        "-DFUMA_NEXT_SUM=\"$(dirname "$graph")/следующая-сумма.fuma\"" \
        "$control" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    mv "$image" "$output/$expected.Image"
    if [[ $expected == диск ]]; then
        disk="$output/cycle.raw"
        truncate -s 1m "$disk"
        for start in 0 32; do
            "$output/vz" --проверить-arm64 "$output/$expected.Image" "$disk" --запись > "$output/$start.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$start.out"
            for ((k=start; k<start+32; k++)); do
                byte=$((4*k))
                printf "\\000$(printf '\\%03o' "$byte")\\000\\021\\300\\003\\137\\326"
                printf "\\377$(printf '\\%03o' "$((255-byte))")\\377\\356\\077\\374\\240\\051"
            done >> "$output/expected.bin"
            head -c "$((512 + start*16))" "$disk" | cmp - "$output/expected.bin"
            if [[ $start == 0 ]]; then
                cp "$disk" "$output/bad.raw"
                printf '\001' | dd of="$output/bad.raw" bs=1 seek=496 conv=notrunc 2>/dev/null
                cp "$output/bad.raw" "$output/before.raw"
                status=0
                "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/bad.raw" --запись > "$output/bad.out" 2> "$output/bad.err" || status=$?
                [[ $status == 4 && ! -s "$output/bad.out" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/bad.err"
                cmp "$output/before.raw" "$output/bad.raw"
                echo 'Повреждённая версия 31 не получила продолжения'
            fi
            echo "На диске проверены $((start+32)) версии"
        done
        cp "$disk" "$output/full.raw"
        "$output/vz" --проверить-arm64 "$output/$expected.Image" "$disk" --запись > "$output/full.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/full.out"
        cmp "$disk" "$output/full.raw"
        echo 'Третья загрузка восстановила все 64 версии, диск не изменился'
        continue
    fi
    status=0
    "$output/vz" --проверить-arm64 "$output/$expected.Image" > "$output/$expected.out" 2> "$output/$expected.err" || status=$?
    if [[ $expected == 10 ]]; then
        [[ $status == 0 ]]
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$expected.out"
        echo 'A(3)=5, B(5)=10, A(7)=9, 64 версии, 128 сравнений с FUMA, 128 повторных вызовов'
    else
        [[ $status == 4 && ! -s "$output/$expected.out" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$expected.err"
        echo "Контроль $expected завершился без подтверждения"
    fi
done
