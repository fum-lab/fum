#!/bin/bash
# Контрольные профили Linux для VirtIO Block, USB/GPU и KVM. Запуск из корня FUM.
set -euo pipefail
sim=Приложения/FUMA/Симуляторы
tools=.fum-sdk/linux-build
case "${1:-}" in
  '') profile=virtio-block; options=(BLOCK VIRTIO_BLK VIRTIO_PCI VIRTIO_MMIO) ;;
  --устройства) profile=usb-gpu; options=(USB_XHCI_PCI USB_HID DRM_VIRTIO_GPU) ;;
  --kvm) profile=kvm; options=(VIRTUALIZATION KVM KVM_COMMON) ;;
  *) exit 2 ;;
esac
[[ $# -le 1 ]]
output=".fum-sdk/linux-$profile"
module="$PWD/.git/modules/Зависимости/linux/ядро"
oid=c75c928bb4af01748aa107d9fb254e7ac79c49a9
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
kernel() { git --git-dir="$module" --work-tree="$PWD" "$@"; }
[[ $(kernel remote get-url origin) == https://github.com/fum-lab/linux.git ]]
[[ $(kernel rev-parse 'v7.3.7^{commit}') == "$oid" ]]
(cd "$tools" && shasum -a 256 -c комплект.sha256)
mkdir -p "$output"
payload=$(mktemp -d "$output/payload.XXXXXXXX")
trap 'rm -rf -- "$payload"' EXIT
kernel archive "$oid" | gzip -1 > "$payload/input"
cp "$sim/самосборка/program" "$payload/program"
chmod +x "$payload/program"
cp "$sim/ядро.sh" "$payload/kernel.sh"
cp "$sim/таблица.awk" "$payload/abi.awk"
printf '7.3.7\n' > "$payload/target"
: > "$payload/$profile"
{ cat "$tools/комплект.cpio.gz"
  (cd "$payload"; printf '%s\n' program kernel.sh abi.awk target input "$profile" |
    /usr/bin/cpio -o -H newc | gzip -1)
} > "$payload/build.cpio.gz"
.fum-sdk/bin/fum-linux .fum-sdk/linux/Image "$payload/build.cpio.gz" --собрать-ядро | tr -d '\r' > "$output/console"
grep -qx 'FUMA:OK' "$output/console"
awk '/^FUMA:CONFIG$/ {active=1; next} /^FUMA:ABI$/ {active=0} active' "$output/console" |
  base64 -D > "$output/linux.config"
for option in "${options[@]}"; do
  grep -qx "CONFIG_${option}=y" "$output/linux.config"
done
awk '/^FUMA:IMAGE$/ {active=1; next} /^FUMA:END$/ {active=0} active' "$output/console" |
  base64 -D > "$output/Image"
hash=$(awk '/^FUMA:IMAGE$/ {print prev} {prev=$0}' "$output/console")
[[ "$hash" =~ ^[0-9a-f]{64}$ ]]
printf '%s  %s\n' "$hash" "$output/Image" | shasum -a 256 -c -
