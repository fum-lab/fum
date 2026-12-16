#!/bin/bash
set -euo pipefail
vz=$1
image=$2
work=$(mktemp -d "$3/code.XXXXXXXX")
echo "$work"
for n in 63 64; do
    for budget in 3 4; do
        disk="$work/$budget-$n.raw"
        printf '[%s,4096]' "$budget" > "$disk"
        truncate -s 32 "$disk"
        printf C >> "$disk"
        truncate -s 4096 "$disk"
        cat "$3/add$n.fuma" >> "$disk"
        printf '%*s' "$((8192-$(wc -c < "$disk")))" '' >> "$disk"
        truncate -s 20480 "$disk"
        cp "$disk" "$work/control"
        for sector in 2 3; do
            {
                printf '\066\0\0\0\0\0\0\0%s:' "$((budget-2))"
                dd if="$disk" bs=4096 skip=1 count=1 2>/dev/null | shasum -a 256 | cut -d' ' -f1 | xxd -r -p
                printf '%016x' "$(((budget-1)*4096+8))" | xxd -r -p
                if [[ $n == 63 ]]; then printf '\000\374\000\021'; else printf '\000\000\001\021'; fi
                printf '\300\003\137\326'
                printf '%08x' "$((n+4))" | xxd -r -p
            } | dd of="$work/control" bs=1 seek=$((sector*512)) conv=notrunc 2>/dev/null
            "$vz" --проверить-arm64 "$image" "$disk" --запись > "$work/log"
            cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
            cmp "$work/control" "$disk"
        done
        echo "$budget $n $((n+4))"
    done
done

# Новый журнал исключает отказ из-за несовпадения с предыдущим SHA-256.
disk="$work/bad-return.raw"
dd if="$work/3-64.raw" of="$disk" bs=512 count=1 2>/dev/null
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
