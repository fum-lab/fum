#!/bin/bash
# Сравниваем кадры из двух независимых гостевых сеансов Apple VM.
set -euo pipefail
cd "$(dirname "$0")"
lld=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
out=$(mktemp -d)
trap 'rm -f "$out"/{FUMOS.Image,листы.ppm,empty,checked}; rmdir "$out"' EXIT
FUMA_VZ_OUT="$out" bash проверить-кадр-бустрофедона.sh --fumos-live "$lld"
FUMA_LINUX_FRAMES="$out" bash проверить-кадр-бустрофедона.sh --linux-process "$lld"
# vfkit требует аргумент initrd. FUMOS загружается без файловой системы.
printf '\0' > "$out/empty"
FUMA_CHECK_LINUX=1 timeout 30 wish ../../macOS/script/окно-linux.tcl "$out/FUMOS.Image" "$out/empty"
grep -qx 4 "$out/checked"
echo "PASS FUMOS Apple VM, четыре кадра окна совпали с Linux"
