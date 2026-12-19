# Два блока по 1024 байта. Вход второго содержит место для ответа первого.
block() {
    local n
    n=$(wc -c < "$1") || return 1
    (( ${#2} <= 255 && n > 0 && n + ${#2} <= 1016 )) || exit 1
    printf "\\$(printf '%03o' "$((n%256))")\\$(printf '%03o' "$((n/256))")\0\0\\$(printf '%03o' "${#2}")\0\0\0" || return 1
    cat "$1" || return 1
    printf '%s' "$2" || return 1
}
run() {
    LC_ALL=C /usr/bin/time -p "$vz" --проверить-arm64 "$image" "$1" --запись > "$work/log" 2>> "$work/$2.time" || return 1
    cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
}
single() {
    (( ${#3} <= 255 )) || return 1
    block "$1" "$2" > "$work/single" || return 1
    truncate -s 4096 "$work/single" || return 1
    cp "$work/single" "$work/control" || return 1
    printf "\\$(printf '%03o' "${#3}")\0\0\0\0\0\0\0%s" "$3" | dd of="$work/control" bs=1 seek=1024 conv=notrunc 2>/dev/null || return 1
    run "$work/single" "${4:-separate}" || return 1
    cmp "$work/single" "$work/control"
}
session_image() {
    local candidate="${FUMA_SESSION_EVALUATOR-$images/пара-графов.Image}"
    if [[ -z ${FUMA_SESSION_EVALUATOR+x} && ! -e $candidate && ! -L $candidate ]]; then
        return 0
    fi
    [[ -f $candidate && -r $candidate && -s $candidate ]] || return 1
    printf '%s\n' "$candidate"
}
guest_answer() {
    local size answer LC_ALL=C
    block "$1" "$2" > "$work/single" || return 1
    if [[ $# == 5 ]]; then
        truncate -s 2048 "$work/single" || return 1
        block "$4" "$5" >> "$work/single" || return 1
    elif [[ $# != 3 ]]; then return 1; fi
    truncate -s 4096 "$work/single" || return 1
    cp "$work/single" "$work/control" || return 1
    run "$work/single" "$3" || return 1
    size=$(od -An -tu1 -j1024 -N1 "$work/single") || return 1
    (( size > 0 && size <= 255 )) || return 1
    answer=$(dd if="$work/single" bs=1 skip=1032 count="$((size))" 2>/dev/null) || return 1
    (( ${#answer} == size )) || return 1
    printf "\\$(printf "%03o" "$((size))")\0\0\0\0\0\0\0%s" "$answer" |
        dd of="$work/control" bs=1 seek=1024 conv=notrunc 2>/dev/null || return 1
    cmp -s "$work/single" "$work/control" || return 1
    printf '%s\n' "$answer"
}
session_pin() {
    local page_hash image_hash
    [[ $(wc -c < "$1") -eq 4096 ]] || return 1
    page_hash=$(shasum -a 256 < "$1") || return 1
    image_hash=$(shasum -a 256 < "$2") || return 1
    printf '%s %s\n' "${page_hash%% *}" "${image_hash%% *}"
}
replay_session() (
    local pin
    work=$(mktemp -d "$work/replay.XXXXXXXX") || exit 1
    cp "$1" "$work/saved" || exit 1
    cp "$image" "$work/evaluator.Image" || exit 1
    image="$work/evaluator.Image"
    pin=$(session_pin "$work/saved" "$image") || exit 1
    [[ $pin == "$2" ]] || exit 1
    cp "$work/saved" "$work/repeat" || exit 1
    dd if=/dev/zero of="$work/repeat" bs=1024 seek=1 count=1 conv=notrunc 2>/dev/null || exit 1
    run "$work/repeat" ../replay || exit 1
    cmp "$work/saved" "$work/repeat"
)
