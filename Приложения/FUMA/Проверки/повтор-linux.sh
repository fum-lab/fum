#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
arm=Симуляторы/ARM64
lld=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
if [[ -z ${FUMA_SHEETS:-} ]]; then
    export FUMA_SHEETS="$work/common"
    mkdir "$FUMA_SHEETS"
    bash "$arm/собрать-листы.sh" "$FUMA_SHEETS"
fi
for n in 1 2; do
    mkdir "$work/$n"
    FUMA_LINUX_INITRAMFS="$work/$n" bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$lld"
done
cmp "$work/1/сеанс.cpio.gz" "$work/2/сеанс.cpio.gz"
echo "PASS побайтный повтор Linux ARM64"
