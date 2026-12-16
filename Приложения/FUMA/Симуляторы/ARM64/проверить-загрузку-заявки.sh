#!/bin/bash
set -euo pipefail
vz=$1
image=$2
program=$3
work=$(mktemp -d "$4/load.XXXXXXXX")
echo "$work"
for n in 8191 8192 12287 12288; do
    disk="$work/$n.raw"
    printf '[4,%s]' "$n" > "$disk"
    truncate -s 4096 "$disk"
    cat "$program" >> "$disk"
    printf '%*s' "$((n-$(wc -c < "$program")))" '' >> "$disk"
    truncate -s 20480 "$disk"
    cp "$disk" "$work/control"
    case "$n" in
        8191) result='2:42' ;;
        12288) result='0' ;;
        *) result='1:42' ;;
    esac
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
    echo "$n $result"
done

# Иная программа с той же длиной, адресом и результатом.
cp "$work/8192.raw" "$work/changed.raw"
sed 's/40,2/41,1/' "$program" | dd of="$work/changed.raw" bs=1 seek=4096 conv=notrunc 2>/dev/null
if cmp -s "$work/changed.raw" "$work/8192.raw"; then exit 1; fi
cp "$work/changed.raw" "$work/before"
"$vz" --проверить-arm64 "$image" "$work/changed.raw" --запись > "$work/log"
cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
cmp "$work/changed.raw" "$work/before"
# Без истории другой граф сам по себе допустим.
dd if=/dev/zero of="$work/changed.raw" bs=512 seek=2 count=2 conv=notrunc 2>/dev/null
"$vz" --проверить-arm64 "$image" "$work/changed.raw" --запись > "$work/log"
cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
[[ $(dd if="$work/changed.raw" bs=1 skip=1066 count=2 2>/dev/null) == 42 ]]
