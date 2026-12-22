#!/bin/bash
# Запуск процесса FUMA под Linux ARM64 в Apple VM. Просмотр кадров после завершения гостя.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
source "$arm/выпуск-linux.sh"
dir="$PWD/.fum-sdk/linux-$release-kvm"
if [[ ! -e "$dir/Image" ]]; then
  seed="$dir/самосборка/Image"
  [[ -f $seed ]] || { echo "Для первой сборки нужен сохранённый образ FUM Linux $release ARM64." >&2; exit 1; }
  (cd "$dir/самосборка" && shasum -a 256 -c Image.sha256 >&2)
  FUMA_LINUX_BOOTSTRAP="$seed" bash "$arm/собрать-linux-virtio.sh" --kvm >&2
fi
check_image "$dir/Image"
linker=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
[[ -x $linker ]] || { echo "Не найден компоновщик lld" >&2; exit 1; }
out=$(mktemp -d "${TMPDIR:-/tmp}/fum-linux.XXXXXXXX")
export FUMA_LINUX_FRAMES="$out"
bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$linker" >&2
magick "$out/листы.ppm[0-2]" "$out/FUMA.Linux.tiff"
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then
  magick identify -format "%wx%h\n" "$out/FUMA.Linux.tiff"
  exit 0
fi
open -a Preview "$out/FUMA.Linux.tiff"
