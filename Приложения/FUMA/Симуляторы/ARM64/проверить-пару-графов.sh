#!/bin/bash
set -euo pipefail
umask 077
vz=${1:?Запускатель Apple VM}
image=${2:?Образ двух графов}
graph=${3:?Граф приёмки}
policy=${4:?Граф итога}
work=$(mktemp -d "${5:?Каталог проверки}/pair.XXXXXXXX")
echo "$work"
# Два блока по 1024 байта. Вход второго содержит место для ответа первого.
block() {
    local n
    n=$(wc -c < "$1")
    (( n > 0 && n + ${#2} <= 1016 )) || exit 1
    printf "\\$(printf '%03o' "$((n%256))")\\$(printf '%03o' "$((n/256))")\0\0\\$(printf '%03o' "${#2}")\0\0\0"
    cat "$1"
    printf '%s' "$2"
}
run() {
    LC_ALL=C /usr/bin/time -p "$vz" --проверить-arm64 "$image" "$1" --запись > "$work/log" 2>> "$work/$2.time"
    cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
}
single() {
    block "$1" "$2" > "$work/single"
    truncate -s 4096 "$work/single"
    cp "$work/single" "$work/control"
    printf "\\$(printf '%03o' "${#3}")\0\0\0\0\0\0\0%s" "$3" | dd of="$work/control" bs=1 seek=1024 conv=notrunc 2>/dev/null
    run "$work/single" "${4:-separate}"
    cmp "$work/single" "$work/control"
}

for spec in '1,2 1 0 11' '1,2 0 0 10' '3,3 2 1 21' '3,3 2 0 20' '1,1 0 0 00'; do
    read -r input expected same result <<< "$spec"
    disk="$work/$result.raw"
    block "$graph" "[$input]" > "$disk"
    truncate -s 2048 "$disk"
    block "$policy" "[0,0,$expected,$same]" >> "$disk"
    truncate -s 4096 "$disk"
    cp "$disk" "$work/reference"
    printf '\002\0\0\0\0\0\0\0%s' "$result" | dd of="$work/reference" bs=1 seek=1024 conv=notrunc 2>/dev/null
    run "$disk" paired
    cmp "$disk" "$work/reference"
    single "$graph" "[$input]" "${result:0:1}"
    code=$(dd if="$work/single" bs=1 skip=1032 count=1 2>/dev/null)
    single "$policy" "[0,$code,$expected,$same]" "${result:1:1}"
done
if [[ -n ${6:-} ]]; then
    # Один и тот же образ принимает длину программы с диска при каждом старте.
    for series in grant budget; do
        while read -r input && read -r answer <&3; do
            single "$6" "$input" "$answer" grant
        done < "$5/$series.inputs" 3< "$5/$series.answers"
    done
    awk '$1=="real" {n++; total+=$2} END {if(n!=13)exit 1; printf "grant %d %.2f s\n",n,total}' "$work/grant.time"
fi
for mode in paired separate; do
    awk -v mode="$mode" '$1=="real" {n++; total+=$2} END {if(n!=(mode=="paired"?5:10))exit 1; printf "%s %d %.2f s\n",mode,n,total}' "$work/$mode.time"
done
