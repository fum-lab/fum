#!/bin/bash
# stdin содержит git archive точной ревизии из fum-lab/linux.
set -euo pipefail
test "$(uname -sm)" = 'Linux aarch64'
mkdir ядро
cd ядро
tar --exclude='*.py' -xf -
test "$(make -s kernelversion)" = "${1:-6.12.120}"
export KBUILD_BUILD_USER=fuma KBUILD_BUILD_HOST=linux KBUILD_BUILD_TIMESTAMP='2026-12-01 00:00:00 UTC'
export KBUILD_BUILD_VERSION=1
make tinyconfig
for option in PRINTK MULTIUSER TTY SERIAL_AMBA_PL011 SERIAL_AMBA_PL011_CONSOLE BLK_DEV_INITRD RD_GZIP BINFMT_ELF BINFMT_SCRIPT PROC_FS SYSFS TMPFS SHMEM DEVTMPFS FUTEX EPOLL EVENTFD SIGNALFD TIMERFD POSIX_TIMERS ADVISE_SYSCALLS FILE_LOCKING SYSCTL; do
  scripts/config -e "$option"
done
scripts/config -d SMP -d NET -d MODULES -d BLOCK -d LOCALVERSION_AUTO --set-str LOCALVERSION "-fuma"
scripts/config -e PCI -e PCI_HOST_GENERIC -e VIRTIO_MENU -e VIRTIO_PCI -e VIRTIO_MMIO -e VIRTIO_CONSOLE
if test -f /virtio-block; then
  scripts/config -e BLOCK -e VIRTIO_BLK
fi
if test -f /usb-gpu; then
  scripts/config -e USB_SUPPORT -e USB -e USB_XHCI_HCD -e USB_XHCI_PCI -e HID -e USB_HID \
    -e INPUT -e INPUT_EVDEV -e DRM -e DRM_VIRTIO_GPU
fi
make olddefconfig
if test -f /virtio-block; then
  for option in BLOCK VIRTIO_BLK VIRTIO_PCI VIRTIO_MMIO; do
    grep -qx "CONFIG_${option}=y" .config
  done
fi
make -j6 Image
sha256sum .config arch/arm64/boot/Image
