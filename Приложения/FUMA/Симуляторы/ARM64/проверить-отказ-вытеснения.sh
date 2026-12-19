#!/bin/bash
# Исходный диск из проверки страницы сеанса с флагом --журнал.
set -euo pipefail
umask 077
[[ $# == 3 && -f $1/диапазон-34.raw.expected && -x $2/vz && $3 == /* ]] || exit 2
mkdir "$3"
run_disk() {
    "$2/vz" --проверить-arm64 "$2/$1.Image" "$3" --запись |
        cmp <(printf "FUMA:VZ:PSCI:OFF\n") -
    cmp "$3" "$3.expected"
}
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
    run_disk "$image" "$2" "$disk"
    echo "Проверено вытеснение на 34 страницах — $image"
done
# Убираем только квитанцию отказа и повторяем чтение в новой штатной VM.
disk="$3/cold.raw"
cp "$3/frame-missing.raw" "$disk"
dd if=/dev/zero of="$disk" bs=512 seek=4 count=1 conv=notrunc 2>/dev/null
cp "$3/vz-paging-fumos-session.raw" "$disk.expected"
run_disk vz-paging-fumos-session "$2" "$disk"
echo "Холодное чтение после отказа совпало со штатным"

# Запрашиваем полную публикацию. До отказа успевает уйти одна страница.
disk="$3/after.raw"
cp "$1/первая-выгрузка.raw.expected" "$disk.expected"
printf '\003' | dd of="$disk.expected" bs=1 seek=32 conv=notrunc 2>/dev/null
cp "$disk.expected" "$disk"
dd if=/dev/zero of="$disk" bs=512 seek=562 count=8 conv=notrunc 2>/dev/null
if cmp -s "$disk" "$disk.expected"; then exit 1; fi
cp "$disk" "$3/control.raw"
cp "$1/запись-34-3-1.raw.expected" "$3/control.raw.expected"
run_disk vz-paging-fumos-session "$2" "$3/control.raw"
printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
run_disk frame-after-flush "$2" "$disk"
cp "$disk" "$3/restart.raw"
dd if="$1/первая-выгрузка.raw.cold" of="$3/restart.raw" bs=512 count=1 conv=notrunc 2>/dev/null
dd if=/dev/zero of="$3/restart.raw" bs=512 seek=4 count=1 conv=notrunc 2>/dev/null
cp "$1/первая-выгрузка.raw.cold" "$3/restart.raw.expected"
run_disk vz-paging-fumos-session "$2" "$3/restart.raw"
echo "После первой выгрузки сохранён прежний корень и проверено холодное чтение"
# Для новой попытки берём копию с заведомо неопубликованным вторым корнем.
cp "$disk" "$3/retry.raw"
dd if=/dev/zero of="$3/retry.raw" bs=512 seek=4 count=1 conv=notrunc 2>/dev/null
cp "$3/control.raw" "$3/retry.raw.expected"
run_disk vz-paging-fumos-session "$2" "$3/retry.raw"
echo "Повторная публикация совпала с непрерывной"
