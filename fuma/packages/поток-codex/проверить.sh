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
