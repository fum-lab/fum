#!/bin/bash
# Две независимые сборки с одним комплектом листов и локальным ключом.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
export FUMA_SHEETS="$work/common"
mkdir "$FUMA_SHEETS"
bash Симуляторы/ARM64/собрать-листы.sh "$FUMA_SHEETS"
TZ=UTC bash Android/Листы/собрать.sh "$work/first.apk"
TZ=Europe/Moscow bash Android/Листы/собрать.sh "$work/second.apk"
cmp "$work/first.apk" "$work/second.apk" || {
    echo "Повторная сборка изменила APK при неизменном комплекте" >&2
    exit 1
}
echo "PASS побайтный повтор подписанного APK"
