#!/bin/bash
# Только копии результатов профиля --журнал. Каталог проверки должен быть новым.
set -euo pipefail
umask 077
[[ $# == 3 && -d $1 && -x $2/vz && $3 == /* ]] || exit 2
mkdir "$3"
run_guest() {
    "$2/vz" --проверить-arm64 "$2/$1.Image" "$3" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$3" "$3.expected"
}
for n in 8 34; do
    source_disk="$1/журнал-$n.raw.granted"
    # Готовый ответ не разрешает затереть даже один байт выделенного слота.
    sector=$((10+24*n+17*5))
    for part in {0..16}; do
        disk="$3/$n.occupied-$part.raw"
        cp "$source_disk.before" "$disk"
        dd if="$source_disk.ready" of="$disk" bs=512 count=1 skip=5 seek=5 conv=notrunc 2>/dev/null
        printf X | dd of="$disk" bs=1 seek=$(((sector+part)*512+(part%2)*511)) conv=notrunc 2>/dev/null
        cp "$disk" "$disk.expected"
        printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        run_guest vz-paging-fumos-session "$2" "$disk"
    done
    echo "Отказ для каждой из 17 позиций занятого резерва, $n страниц"
    for mode in reference fault; do
        disk="$3/$n.$mode.raw"
        cp "$source_disk.before" "$disk"
        dd if="$source_disk.ready" of="$disk" bs=512 count=1 skip=5 seek=5 conv=notrunc 2>/dev/null
        # В обоих опытах отказ до публикации. Только fault меняет сектор 6.
        perl -0777 -pe '
            BEGIN {
                $mode=shift;
                open my $f, "<", shift or die;
                seek($f,3072,0) or die;
                read($f,$receipt,512)==512 or die;
                substr($receipt,0,8) eq "FUMGRT01" or die;
                substr($receipt,507,1)^="\x01" if $mode eq "fault";
            }
            substr($_,2048,8)="FUMADR01";
            substr($_,3072,512)=$receipt
        ' "$mode" "$source_disk.ready" "$disk" > "$disk.expected"
        run_guest "receipt-$mode" "$2" "$disk"
        # Холодное чтение с чистым полем ошибки. Исправная квитанция остаётся допустимой.
        perl -0777 -pe 'substr($_,32,16)=pack("V4",0,0,1,0); substr($_,2048,512)="\0"x512' "$disk" > "$disk.cold"
        disk="$disk.cold"
        cp "$disk" "$disk.expected"
        if [[ $mode == fault ]]; then
            printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        fi
        run_guest vz-paging-fumos-session "$2" "$disk"
        echo "Квитанция после FLUSH, $n страниц — $mode, проверены отказ и холодное чтение"
    done
done
