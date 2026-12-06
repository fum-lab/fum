#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
build="$repo/.fum-sdk"
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-машинный-выпуск.XXXXXXXX")
trap 'rm -f -- "$output/случаи.json" "$output/api.json"; rmdir -- "$output"' EXIT

printf '%s\n' '[{"вход":[19,0,-7],"ответ":-7}]' > "$output/случаи.json"
fuma=$(bash "$own/сверить.sh" --граф-без-qemu "$own/../ARM64/минимум.json" "$output/случаи.json")
host_api=$(bash "$own/сверить.sh" --api-без-qemu)
printf '%s\n%s\n' "$fuma" "$host_api"
digest=${fuma##*SHA-256 }
[[ $digest =~ ^[0-9a-f]{64}$ && $digest == "${host_api##*SHA-256 }" ]]

head -n 1 "$repo/Приложения/FUMA/Симуляторы/linux-вход" > "$output/api.json"
status=0
rejected=$(bash "$own/сверить.sh" --граф-без-qemu "$output/api.json" "$output/случаи.json" 2>&1) || status=$?
[[ $status == 1 && $rejected == *'"код":"путь-JSON"'* && $rejected != *SHA-256* ]]
printf '%s\n' 'FUMA RV64: хостовая сверка дала тот же образ; конверт SDK отклонён до выпуска'
