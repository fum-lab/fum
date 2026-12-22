#!/bin/bash
# Процесс FUMA в Linux ARM64 под Apple Virtualization. Нужны vfkit и wish (Tcl/Tk).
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
trap 'rm -f "$out/листы.cpio.gz" "$out/сеанс.cpio.gz" "$out/листы.ppm" "$out/checked"; rmdir "$out"' EXIT
command -v vfkit >/dev/null && command -v wish >/dev/null || { echo "Нужны vfkit и tcl-tk" >&2; exit 1; }
export FUMA_LINUX_INITRAMFS="$out"
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then export FUMA_LINUX_FRAMES="$out"; fi
bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$linker" >&2
wish Приложения/FUMA/macOS/script/окно-linux.tcl "$dir/Image" "$out/сеанс.cpio.gz"
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then
  grep -qx 4 "$out/checked"
  echo "PASS Linux Apple VM, четыре кадра через двустороннюю консоль"
fi
