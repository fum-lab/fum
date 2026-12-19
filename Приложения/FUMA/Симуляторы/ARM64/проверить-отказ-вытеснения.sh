#!/bin/bash
# Исходный диск из проверки страницы сеанса с флагом --журнал.
set -euo pipefail
umask 077
[[ $# == 3 && -f $1/диапазон-34.raw.expected && -x $2/vz && $3 == /* ]] || exit 2
mkdir "$3"
for image in vz-paging-fumos-session frame-missing; do
    disk="$3/$image.raw"
    cp "$1/диапазон-34.raw.expected" "$disk"
    dd if=/dev/zero of="$disk" bs=512 seek=8 count=16 conv=notrunc 2>/dev/null
    if [[ $image == frame-missing ]]; then
        cp "$disk" "$disk.expected"
        printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
    else
        cp "$1/диапазон-34.raw.expected" "$disk.expected"
        ! cmp -s "$disk" "$disk.expected" || exit 1
    fi
    "$2/vz" --проверить-arm64 "$2/$image.Image" "$disk" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$disk" "$disk.expected"
    echo "Проверено вытеснение на 34 страницах — $image"
done
# Убираем только квитанцию отказа и повторяем чтение в новой штатной VM.
disk="$3/cold.raw"
cp "$3/frame-missing.raw" "$disk"
dd if=/dev/zero of="$disk" bs=512 seek=4 count=1 conv=notrunc 2>/dev/null
"$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$disk" --запись |
    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
cmp "$disk" "$3/vz-paging-fumos-session.raw"
echo "Холодное чтение после отказа совпало со штатным"
