(
    here=$(dirname "$graph")
    probe="$output/modules/debug/FUMStructuringOperatorMemoryProbe"
    {
        printf '['
        cat "$here/снимок-окон.fuma"
        printf ','
        cat "$output/windowStep.fuma"
        printf ']'
    } | "$probe" исполнить --определение "$here/связать-снимок-окон.fuma" --вход текст |
        jq -ce '."результат"."значение"|fromjson' > "$output/windowSnapshot.fuma"
    compile_snapshot() {
        "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
            "${guest_args[@]}" "$@" -DFUMA_VZ_OPTIONAL_SNAPSHOT "-DFUMA_VZ_STATE_PROGRAM=\"$output/windowSnapshot.fuma\"" \
            -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    }
    build_snapshot() {
        compile_snapshot "$@"
        source "$output/link.sh"
        snapshot_image="$output/снимок-окон${1:+-$1}.Image"
        cp "$image" "$snapshot_image"
    }
    build_snapshot
    disk="$output/window.raw"
    expected="$output/window-expected.raw"
    sector() {
        /usr/bin/perl -e 'my $s=shift; die if length($s)>504; print pack("V2",length($s),0),$s,"\0"x(504-length($s))' -- "$1"
    }
    previous='[[-1,[]],[-1,[]]]'
    { sector '{}'; sector "{\"windows\":$previous}"; } > "$disk"
    truncate -s 4096 "$disk"
    slot=2
    launches=0
    while read -r measurement result; do
        actual=$(printf '{"windows":%s,"событие":{"sample":%s}}' "$previous" "$measurement" |
            "$probe" исполнить --определение "$output/windowSnapshot.fuma" --вход текст |
            jq -er '."результат"."значение"')
        if [[ $previous == "$result" ]]; then
            [[ $actual == '[]' ]] || exit 1
        else
            [[ $actual == "{\"windows\":$result}" ]]
        fi
        sector "{\"sample\":$measurement}" | dd of="$disk" bs=512 conv=notrunc 2>/dev/null
        cp "$disk" "$expected"
        if [[ $actual != '[]' ]]; then
            ((slot < 8)) || exit 1
            sector "$actual" | dd of="$expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
            slot=$((slot+1))
        fi
        "$output/vz" --проверить-arm64 "$snapshot_image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$expected" "$disk"
        launches=$((launches+1))
        previous=$result
    done <<'CASES'
[] [[-1,[]],[-1,[]]]
[1,0] [[1,[0]],[-1,[]]]
[2,3] [[2,[3]],[1,[0]]]
[1,5] [[1,[0,5]],[2,[3]]]
[3,27] [[1,[0,5]],[2,[3]]]
[3,1] [[3,[1]],[1,[0,5]]]
[1,2] [[1,[0,5,2]],[3,[1]]]
[] [[1,[0,5,2]],[3,[1]]]
[1,4] [[1,[0,5,2,4]],[3,[1]]]
[] [[1,[0,5,2,4]],[3,[1]]]
CASES
    [[ $slot == 8 && $launches == 10 ]]
    # Седьмая запись требует нового места. В ответе меняется только статус.
    sector '{"sample":[2,1]}' | dd of="$disk" bs=512 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    printf '\001' | dd of="$expected" bs=1 seek=4 conv=notrunc 2>/dev/null
    "$output/vz" --проверить-arm64 "$snapshot_image" "$disk" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$expected" "$disk"
    # Хост переносит последний снимок и повторяет сохранённое событие.
    next="$output/window-next.raw"
    dd if="$disk" of="$next" bs=512 count=1 2>/dev/null
    printf '\000' | dd of="$next" bs=1 seek=4 conv=notrunc 2>/dev/null
    dd if="$disk" of="$next" bs=512 skip=7 count=1 seek=1 conv=notrunc 2>/dev/null
    truncate -s 4096 "$next"
    cp "$next" "$output/next-expected.raw"
    sector '{"windows":[[2,[1]],[1,[0,5,2,4]]]}' |
        dd of="$output/next-expected.raw" bs=512 seek=2 conv=notrunc 2>/dev/null
    "$output/vz" --проверить-arm64 "$snapshot_image" "$next" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$output/next-expected.raw" "$next"
    cmp "$expected" "$disk"
    echo 'Apple VM: двенадцать холодных запусков, заполнение журнала окон и повтор события на новом диске'

    # Две страницы одного журнала. После границы хост меняет только событие.
    build_snapshot -DFUMA_VZ_STATE_PAGES=2
    wide="$output/window-wide.raw"
    expected="$output/window-wide-expected.raw"
    cp "$disk" "$wide"
    truncate -s 8192 "$wide"
    cp "$wide" "$expected"
    slot=8
    while read -r measurement result; do
        for target in "$wide" "$expected"; do
            sector "{\"sample\":$measurement}" | dd of="$target" bs=512 conv=notrunc 2>/dev/null
        done
        sector "{\"windows\":$result}" | dd of="$expected" bs=512 seek="$slot" conv=notrunc 2>/dev/null
        "$output/vz" --проверить-arm64 "$snapshot_image" "$wide" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$expected" "$wide"
        slot=$((slot+1))
    done <<'WIDE'
[2,1] [[2,[1]],[1,[0,5,2,4]]]
[2,2] [[2,[1,2]],[1,[0,5,2,4]]]
WIDE
    [[ $slot == 10 ]]
    echo 'Apple VM: гость продолжил журнал во второй странице и восстановил её после перезапуска'


    for pages in 0 16; do
        if compile_snapshot "-DFUMA_VZ_STATE_PAGES=$pages" 2>"$output/pages-$pages.log"; then
            exit 1
        fi
        grep -Fq 'FUMA_VZ_STATE_PAGES outside 1..15' "$output/pages-$pages.log"
    done
    build_snapshot -DFUMA_VZ_STATE_PAGES=15
    wide="$output/window-limit.raw"
    expected="$output/window-limit-expected.raw"
    # Синтетический заполненный префикс до последнего сектора.
    {
        sector '{"sample":[1,0]}'
        for ((i=1; i<119; i++)); do sector '{"windows":[[-1,[]],[-1,[]]]}'; done
    } > "$wide"
    truncate -s 61440 "$wide"
    cp "$wide" "$expected"
    sector '{"windows":[[1,[0]],[-1,[]]]}' |
        dd of="$expected" bs=512 seek=119 conv=notrunc 2>/dev/null
    "$output/vz" --проверить-arm64 "$snapshot_image" "$wide" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$expected" "$wide"
    echo 'Apple VM: записан последний сектор 15 страниц, сборка для 0 и 16 отклонена'
)
