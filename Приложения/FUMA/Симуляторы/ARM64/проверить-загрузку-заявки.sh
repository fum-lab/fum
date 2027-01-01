#!/bin/bash
set -euo pipefail
vz=$1
image=$2
program=$3
work=$(mktemp -d "$4/load.XXXXXXXX")
echo "$work"
# Последний байт заявки должен быть нужен для разбора графа.
payload=$(cat "$program")
payload_bytes=$(printf '%s' "$payload" | wc -c)
while read -r budget n result; do
    disk="$work/$budget-$n.raw"
    printf '[%s,%s]' "$budget" "$n" > "$disk"
    truncate -s 4096 "$disk"
    printf '%*s' "$((n-payload_bytes))" '' >> "$disk"
    printf '%s' "$payload" >> "$disk"
    truncate -s 20480 "$disk"
    cp "$disk" "$work/control"
    for sector in 2 3; do
        if [[ $result == 0 ]]; then
            printf '\001\0\0\0\0\0\0\0000'
        else
            printf '\044\0\0\0\0\0\0\0%s:' "${result%%:*}"
            dd if="$disk" bs=1 skip=4096 count="$n" 2>/dev/null | shasum -a 256 | cut -d' ' -f1 | xxd -r -p
            printf '42'
        fi |
            dd of="$work/control" bs=1 seek=$((sector*512)) conv=notrunc 2>/dev/null
        "$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
        cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$work/control" "$disk"
    done
    echo "$budget $n $result"
done <<'CASES'
3 8191 1:42
2 8191 0
0 8191 0
4 8191 2:42
4 8192 1:42
4 12287 1:42
4 12288 0
CASES

# Новый бюджет меняет адрес той же программы. Историю переносить нельзя.
cp "$work/4-8191.raw" "$work/moved.raw"
printf 3 | dd of="$work/moved.raw" bs=1 seek=1 conv=notrunc 2>/dev/null
check_rejection() {
    cp "$1" "$work/before"
    "$vz" --проверить-arm64 "$image" "$1" --запись > "$work/log"
    cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
    cmp "$1" "$work/before"
}
check_rejection "$work/moved.raw"
# Переключение между выдачей и отказом не меняет прежние снимки.
cp "$work/4-8191.raw" "$work/revoked.raw"
printf 2 | dd of="$work/revoked.raw" bs=1 seek=1 conv=notrunc 2>/dev/null
check_rejection "$work/revoked.raw"
cp "$work/2-8191.raw" "$work/restored.raw"
printf 4 | dd of="$work/restored.raw" bs=1 seek=1 conv=notrunc 2>/dev/null
check_rejection "$work/restored.raw"

# Без истории граница проходит перед последней скобкой того же графа.
cp "$work/4-12287.raw" "$work/truncated.raw"
dd if=/dev/zero of="$work/truncated.raw" bs=512 seek=2 count=2 conv=notrunc 2>/dev/null
printf '[4,12286]' | dd of="$work/truncated.raw" conv=notrunc 2>/dev/null
check_rejection "$work/truncated.raw"

# Иная программа с той же длиной, адресом и результатом.
cp "$work/4-8192.raw" "$work/changed.raw"
printf '%s' "$(sed 's/40,2/41,1/' "$program")" | dd of="$work/changed.raw" bs=1 seek=$((4096+8192-payload_bytes)) conv=notrunc 2>/dev/null
if cmp -s "$work/changed.raw" "$work/4-8192.raw"; then exit 1; fi
check_rejection "$work/changed.raw"
# Без истории другой граф сам по себе допустим.
dd if=/dev/zero of="$work/changed.raw" bs=512 seek=2 count=2 conv=notrunc 2>/dev/null
"$vz" --проверить-arm64 "$image" "$work/changed.raw" --запись > "$work/log"
cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
[[ $(dd if="$work/changed.raw" bs=1 skip=1066 count=2 2>/dev/null) == 42 ]]

# Граф получает логическую базу свободного хвоста своей заявки.
for budget in 3 4; do
    disk="$work/base-$budget.raw"
    printf '[%s,4096]' "$budget" > "$disk"
    truncate -s 32 "$disk"
    printf B >> "$disk"
    truncate -s 4096 "$disk"
    cat "$5" >> "$disk"
    printf '%*s' "$((4096-$(wc -c < "$5")))" '' >> "$disk"
    truncate -s 20480 "$disk"
    cp "$disk" "$work/control"
    for sector in 2 3; do
        {
            printf '\062\0\0\0\0\0\0\0%s:' "$((budget-2))"
            dd if="$disk" bs=4096 skip=1 count=1 2>/dev/null | shasum -a 256 | cut -d' ' -f1 | xxd -r -p
            printf '%016x' "$(((budget-1)*4096+16))" | xxd -r -p
            printf '\001\002\003\004\005\006\007\010'
        } | dd of="$work/control" bs=1 seek=$((sector*512)) conv=notrunc 2>/dev/null
        "$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
        cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$work/control" "$disk"
    done
done

# Даже корректный JSON с готовой парой не даёт прав за пределами хвоста.
for target in 4096 8201 12288; do
    disk="$work/outside-$target.raw"
    printf '[3,4096]' > "$disk"
    truncate -s 32 "$disk"
    printf B >> "$disk"
    truncate -s 4096 "$disk"
    printf '{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":["массив",%s,["массив",1,2,3,4,5,6,7,8]]}' "$target" >> "$disk"
    printf '%*s' "$((8192-$(wc -c < "$disk")))" '' >> "$disk"
    truncate -s 20480 "$disk"
    check_rejection "$disk"
done
