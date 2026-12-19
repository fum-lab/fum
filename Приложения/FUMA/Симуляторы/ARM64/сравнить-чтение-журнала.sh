#!/bin/bash
# Каталог профиля --журнал, старый и новый каталоги образов, новый каталог замера.
set -euo pipefail
umask 077
[[ $# == 4 && -x $3/vz && $4 == /* ]] || exit 2
mkdir "$4"
source "$(dirname "$0")/проверить-продолжение-сеанса.sh"
for n in 8 34; do
    disk="$4/вход-$n"
    cp "$1/третье-$n-split-3.raw" "$disk"
    phase=3
    suffix=four!
    set_append_command
    perl -0777 -i -pe 'substr($_,12,4)=pack("V",128); $_.="\0"x(128*17*512)' "$disk"
    previous=3
    sector=$((10+24*n))
    expected_append
    for i in 1 2 3 4 5; do
        order=(2 3)
        if (( i % 2 == 0 )); then order=(3 2); fi
        for variant in "${order[@]}"; do
            copy="$4/$n-$variant"
            cp "$disk" "$copy"
            /usr/bin/time -p "$3/vz" --проверить-arm64 "${!variant}/vz-paging-fumos-session.Image" "$copy" --запись \
                > "$copy.status" 2> "$copy.$i.time"
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$copy.status"
            cmp "$disk.expected" "$copy"
            printf '%s %s %s ' "$n" "$i" "$variant"
            head -1 "$copy.$i.time"
        done
    done
done
