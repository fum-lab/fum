#!/bin/bash
set -euo pipefail
vz=$1
image=$2
work=$(mktemp -d "$3/code.XXXXXXXX")
echo "$work"
# Столбцы задают вход и независимый эталон дисковой записи.
# Бюджет, константа, длина, страница, адрес кода, ADD, результат.
# У отказа единственный байт ответа — ASCII 0, без кода и отпечатка.
while read -r budget n bytes page address instruction result; do
    disk="$work/$budget-$n-$bytes.raw"
    printf '[%s,%s]' "$budget" "$bytes" > "$disk"
    truncate -s 32 "$disk"
    printf C >> "$disk"
    truncate -s 4096 "$disk"
    printf '%*s' "$((bytes-$(wc -c < "$3/add$n.fuma")))" '' >> "$disk"
    cat "$3/add$n.fuma" >> "$disk"
    truncate -s 20480 "$disk"
    cp "$disk" "$work/control"
    for sector in 2 3; do
        if [[ $page == отказ ]]; then
            printf '\001\0\0\0\0\0\0\0000'
        else
            printf '\066\0\0\0\0\0\0\0%s:' "$page"
            dd if="$disk" bs=1 skip=4096 count="$bytes" 2>/dev/null | shasum -a 256 | cut -d' ' -f1 | xxd -r -p
            printf '%016x%sc0035fd6%08x' "$address" "$instruction" "$result" | xxd -r -p
        fi | dd of="$work/control" bs=1 seek=$((sector*512)) conv=notrunc 2>/dev/null
        "$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
        cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$work/control" "$disk"
    done
    echo "$budget $n $bytes $page $address $result"
done <<'CASES'
3 63 4096 1 8200 00fc0011 67
4 63 4096 2 12296 00fc0011 67
3 64 4096 1 8200 00000111 68
4 64 4096 2 12296 00000111 68
4 64 8183 2 16376 00000111 68
4 64 8184 1 12288 00000111 68
3 64 8184 отказ - - -
4 64 8191 1 12288 00000111 68
4 64 8192 1 12296 00000111 68
4 64 12279 1 16376 00000111 68
4 64 12280 отказ - - -
4 64 12287 отказ - - -
CASES

# Новый журнал исключает отказ из-за несовпадения с предыдущим SHA-256.
disk="$work/bad-return.raw"
dd if="$work/3-64-4096.raw" of="$disk" bs=512 count=1 2>/dev/null
truncate -s 4096 "$disk"
sed 's/192,3,95,214/192,3,95,215/' "$3/add64.fuma" > "$work/changed.fuma"
if cmp -s "$work/changed.fuma" "$3/add64.fuma"; then exit 1; fi
cat "$work/changed.fuma" >> "$disk"
printf '%*s' "$((8192-$(wc -c < "$disk")))" '' >> "$disk"
truncate -s 20480 "$disk"
cp "$disk" "$work/control"
"$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
cmp "$work/control" "$disk"
