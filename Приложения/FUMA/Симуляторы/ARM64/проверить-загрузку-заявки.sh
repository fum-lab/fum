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
        printf "\\$(printf '%03o' "${#result}")\0\0\0\0\0\0\0%s" "$result" |
            dd of="$work/control" bs=1 seek=$((sector*512)) conv=notrunc 2>/dev/null
        "$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
        cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$work/control" "$disk"
    done
    echo "$n $result"
done
