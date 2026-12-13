#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
arm="$root/Приложения/FUMA/Симуляторы/ARM64"
out=$1
[[ $out == /* ]]
mkdir "$out"
node "$arm/выпустить-граф-json-a64.mjs" "$here/переход.json" --поток-unix > "$out/stream.c"
clang -O2 -Wall -Wextra -Werror -I "$arm" -I "$here" "$out/stream.c" -o "$out/stream"
printf '{"x":"Я"}\r\n{}\n{' | "$out/stream" Codex > "$out/result"
printf '[12,12,1,0]\n[15,15,2,12]\n[16,15,2,-1]\n' | cmp - "$out/result"
# Повтор всего источника после остановки между байтами одной буквы.
printf '{}\n{"x":"Я"}\r\n{}\n' > "$out/source"
head -c 10 "$out/source" | "$out/stream" Codex "$out/archive" > "$out/result"
printf '[3,3,1,0]\n[10,3,1,-1]\n' | cmp - "$out/result"
"$out/stream" Codex "$out/archive" < "$out/source" > "$out/result"
printf '[15,15,2,3]\n[18,18,3,15]\n' | cmp - "$out/result"
"$out/stream" Codex "$out/archive" < "$out/source" > "$out/result"
[[ ! -s $out/result ]]
cp "$out/archive" "$out/saved"
for mismatch in short changed origin; do
    name=Codex
    case $mismatch in
        short) head -c 9 "$out/source" > "$out/input" ;;
        changed) sed 's/x/y/' "$out/source" > "$out/input" ;;
        origin) name=Git; cp "$out/source" "$out/input" ;;
    esac
    if "$out/stream" "$name" "$out/archive" < "$out/input" > "$out/result"; then exit 1; fi
    [[ ! -s $out/result ]]
    cmp "$out/saved" "$out/archive"
done
tail -c 18 "$out/archive" | cmp - "$out/source"
for origin in Codex Файл Git GitHub; do
    printf '{}\n{}\n' | "$out/stream" "$origin" > "$out/result"
    printf '[3,3,1,0]\n[6,6,2,3]\n' | cmp - "$out/result"
done
printf '{"type":"event_msg","payload":{"message":"' > "$out/long"
dd if=/dev/zero bs=65536 count=2 2>/dev/null | tr '\000' x >> "$out/long"
printf '"}}\n' >> "$out/long"
n=$(wc -c < "$out/long")
"$out/stream" Codex < "$out/long" > "$out/result"
printf '[%d,%d,1,0]\n' "$n" "$n" | cmp - "$out/result"
jq '.[0]."ожидание"[0]=8' "$here/примеры.json" > "$out/bad.json"
FUMA_RV64_OUTPUT="$out" bash "$here/../три-исполнителя/RISC-V/проверить-выбор-кадра-ucd.sh" --граф \
    "$here/переход.json" "$here/примеры.json" "$out/bad.json"
# Обработаны две записи, занято шесть логических байтов потока.
printf '{}\n{}\n' | FUMA_METRICS=1 "$out/stream" Codex > "$out/observed" 2> "$out/metrics"
printf '[3,3,1,0]\n[6,6,2,3]\n' | cmp - "$out/observed"
jq -es 'length==2 and .[0][0:2]==[1,3] and .[1][0:2]==[2,6] and
    all(.[]; .[2]>0 and .[3]>0 and .[4]==(.[0]*1000000000/.[2]|floor) and .[5]==(.[1]*1000000000/.[2]|floor))' "$out/metrics"
awk 'BEGIN {for (i=0;i<1025;i++) print "{}"}' | FUMA_METRICS=auto "$out/stream" Codex > "$out/observed" 2> "$out/metrics"
jq -es 'map(.[0:2])==[[1024,3072],[1025,3075]]' "$out/metrics"
if [[ ${FUMA_BENCH:-0} == 1 ]]; then
    awk 'BEGIN {for (i=0;i<50000;i++) print "{}"}' > "$out/load"
    for mode in 0 auto 1 1 auto 0 0 1 auto; do
        echo "Режим $mode"
        time FUMA_METRICS=$mode "$out/stream" Codex < "$out/load" > "$out/output-$mode" 2> "$out/stats-$mode"
        cmp "$out/output-0" "$out/output-$mode"
        tail -1 "$out/stats-$mode"
    done
fi
