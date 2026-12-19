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
