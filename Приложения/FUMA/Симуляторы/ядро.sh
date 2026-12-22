#!/bin/bash
# stdin содержит git archive точной ревизии из fum-lab/linux.
set -euo pipefail
test "$(uname -sm)" = 'Linux aarch64'
case ${2:-arm64} in
  arm64) serial=(SERIAL_AMBA_PL011 SERIAL_AMBA_PL011_CONSOLE) ;;
  riscv)
    export ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu-
    serial=(SERIAL_8250 SERIAL_8250_CONSOLE SERIAL_OF_PLATFORM)
    ;;
  *) printf 'Неизвестный профиль ядра: %s\n' "$2" >&2; exit 2 ;;
esac
mkdir ядро
cd ядро
if [[ ${3:-} == --архив-github ]]; then
  tar -z --strip-components=1 --exclude='*.py' -xf -
elif [[ ${3:-} == --архив-выпуска ]]; then
  tar --strip-components=1 --exclude='*.py' -xf -
else
  tar --exclude='*.py' -xf -
fi
test "$(make -s kernelversion)" = "${1:-6.12.120}"
export KBUILD_BUILD_USER=fuma KBUILD_BUILD_HOST=linux KBUILD_BUILD_TIMESTAMP='2026-12-01 00:00:00 UTC'
export KBUILD_BUILD_VERSION=1
make tinyconfig
for option in PRINTK MULTIUSER TTY "${serial[@]}" BLK_DEV_INITRD RD_GZIP BINFMT_ELF BINFMT_SCRIPT PROC_FS SYSFS TMPFS SHMEM DEVTMPFS FUTEX EPOLL EVENTFD SIGNALFD TIMERFD POSIX_TIMERS ADVISE_SYSCALLS FILE_LOCKING SYSCTL; do
  scripts/config -e "$option"
done
scripts/config -d SMP -d NET -d MODULES -d BLOCK -d LOCALVERSION_AUTO --set-str LOCALVERSION "-fuma"
scripts/config -e PCI -e PCI_HOST_GENERIC -e VIRTIO_MENU -e VIRTIO_PCI -e VIRTIO_MMIO -e VIRTIO_CONSOLE
if [[ ${ARCH:-arm64} == riscv ]]; then
  scripts/config -e 64BIT -e MMU -e RISCV_SBI -e NONPORTABLE -e RISCV_INTC -e RISCV_SBI_V01
fi
if test -f /virtio-block; then
  scripts/config -e BLOCK -e VIRTIO_BLK
fi
if test -f /usb-gpu; then
  scripts/config -e USB_SUPPORT -e USB -e USB_XHCI_HCD -e USB_XHCI_PCI -e HID -e USB_HID \
    -e INPUT -e INPUT_EVDEV -e DRM -e DRM_VIRTIO_GPU
fi
if [[ -f /kvm || ${4:-} == --kvm ]]; then
  test "${ARCH:-arm64}" = arm64
  scripts/config -e VIRTUALIZATION -e KVM
fi
make olddefconfig
if test -f /virtio-block; then
  for option in BLOCK VIRTIO_BLK VIRTIO_PCI VIRTIO_MMIO; do
    grep -qx "CONFIG_${option}=y" .config
  done
fi
make -j6 Image
sha256sum .config "arch/${ARCH:-arm64}/boot/Image"
