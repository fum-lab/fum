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
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_OPTIONAL_SNAPSHOT "-DFUMA_VZ_STATE_PROGRAM=\"$output/windowSnapshot.fuma\"" \
        -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    cp "$image" "$output/снимок-окон.Image"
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
        "$output/vz" --проверить-arm64 "$output/снимок-окон.Image" "$disk" --запись |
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
    "$output/vz" --проверить-arm64 "$output/снимок-окон.Image" "$disk" --запись |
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
    "$output/vz" --проверить-arm64 "$output/снимок-окон.Image" "$next" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$output/next-expected.raw" "$next"
    cmp "$expected" "$disk"
    echo 'Apple VM: двенадцать холодных запусков, заполнение журнала окон и повтор события на новом диске'

)
