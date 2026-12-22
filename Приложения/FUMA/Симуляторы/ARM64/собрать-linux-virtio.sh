#!/bin/bash
# Контрольные профили Linux для VirtIO Block, USB/GPU и KVM. Запуск из корня FUM.
set -euo pipefail
sim=Приложения/FUMA/Симуляторы
tools=.fum-sdk/linux-build
case "${1:-}" in
  '') profile=virtio-block; options=(BLOCK VIRTIO_BLK VIRTIO_PCI VIRTIO_MMIO) ;;
  --устройства) profile=usb-gpu; options=(USB_XHCI_PCI USB_HID DRM_VIRTIO_GPU) ;;
  --kvm|--первичная-kvm) profile=kvm; options=(VIRTUALIZATION KVM KVM_COMMON) ;;
  *) exit 2 ;;
esac
[[ $# -le 1 ]]
source "$sim/ARM64/выпуск-linux.sh"
check_release
output=".fum-sdk/linux-$release-$profile"
bootstrap=${FUMA_LINUX_BOOTSTRAP:-.fum-sdk/linux-$release-kvm/Image}
if [[ ${1:-} == --первичная-kvm ]]; then
  [[ $(uname -sm) == "Linux aarch64" && $(uname -r) =~ ^7[.]4([.]0)?(-|$) ]] || {
    echo "Первичная сборка требует Linux $release ARM64" >&2
    exit 1
  }
else
  check_image "$bootstrap"
  (cd "$tools" && shasum -a 256 -c комплект.sha256)
fi
mkdir -p "$output"
payload=$(mktemp -d "$output/payload.XXXXXXXX")
trap 'rm -rf -- "$payload"' EXIT
archive="$output/linux-$release.tar.xz"
if [[ ! -e "$archive" ]]; then
  curl -fsSL "https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-$release.tar.xz" -o "$payload/source"
  echo "$archive_sha  $payload/source" | shasum -a 256 -c -
  mv -n "$payload/source" "$archive"
fi
echo "$archive_sha  $archive" | shasum -a 256 -c -
if [[ ${1:-} == --первичная-kvm ]]; then
  script="$PWD/$sim/ядро.sh"
  xz -dc "$archive" | (cd "$payload" && bash "$script" "$kernel_version" arm64 --архив-выпуска --kvm)
  for option in "${options[@]}"; do
    grep -qx "CONFIG_${option}=y" "$payload/ядро/.config"
  done
  image="$payload/ядро/arch/arm64/boot/Image"
  check_image "$image"
  cp "$payload/ядро/.config" "$output/linux.config"
  mv "$image" "$output/Image"
  exit 0
fi
xz -dc "$archive" | gzip -1 > "$payload/input"
cp "$sim/самосборка/program" "$payload/program"
chmod +x "$payload/program"
cp "$sim/ядро.sh" "$payload/kernel.sh"
cp "$sim/таблица.awk" "$payload/abi.awk"
echo "$kernel_version" > "$payload/target"
: > "$payload/$profile"
{ cat "$tools/комплект.cpio.gz"
  (cd "$payload"; printf '%s\n' program kernel.sh abi.awk target input "$profile" |
    /usr/bin/cpio -o -H newc | gzip -1)
} > "$payload/build.cpio.gz"
.fum-sdk/bin/fum-linux "$bootstrap" "$payload/build.cpio.gz" --собрать-ядро | tr -d '\r' > "$output/console"
grep -qx 'FUMA:OK' "$output/console"
awk '/^FUMA:CONFIG$/ {active=1; next} /^FUMA:ABI$/ {active=0} active' "$output/console" |
  base64 -D > "$output/linux.config"
for option in "${options[@]}"; do
  grep -qx "CONFIG_${option}=y" "$output/linux.config"
done
awk '/^FUMA:IMAGE$/ {active=1; next} /^FUMA:END$/ {active=0} active' "$output/console" |
  base64 -D > "$payload/Image"
hash=$(awk '/^FUMA:IMAGE$/ {print prev} {prev=$0}' "$output/console")
[[ "$hash" =~ ^[0-9a-f]{64}$ ]]
printf '%s  %s\n' "$hash" "$payload/Image" | shasum -a 256 -c -
check_image "$payload/Image"
mv "$payload/Image" "$output/Image"
