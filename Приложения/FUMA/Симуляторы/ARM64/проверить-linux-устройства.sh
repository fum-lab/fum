#!/bin/bash
# Контроль штатных драйверов Linux в Apple VM. Запуск из корня FUM.
set -euo pipefail
sim=Приложения/FUMA/Симуляторы
tools=.fum-sdk/linux-build
image=${FUMA_LINUX_DEVICE_IMAGE:-"$PWD/.fum-sdk/linux-usb-gpu/Image"}
lld=${FUMA_LLD:?Укажите ld.lld из проверенного комплекта Embedded Swift}
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
test -s "$image"
(cd "$tools" && shasum -a 256 -c комплект.sha256)
work=$(mktemp -d "${TMPDIR:-/tmp}/fuma-linux-devices.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/sys"
: > "$work/input"
cat > "$work/mount-sysfs.S" <<'ASM'
.text
.global _start
_start:
    adr x0, sysfs
    adr x1, target
    mov x2, x0
    mov x3, #0
    mov x4, #0
    mov x8, #40 // mount
    svc #0
    cmp x0, #0
    cset w0, ne
    mov x8, #93 // exit
    svc #0
sysfs: .asciz "sysfs"
target: .asciz "/sys"
ASM
"$llvm_bin/clang" --target=aarch64-linux-gnu -c "$work/mount-sysfs.S" -o "$work/mount-sysfs.o"
"$lld" -m aarch64elf -static -o "$work/mount-sysfs" "$work/mount-sysfs.o"
cat > "$work/program" <<'GUEST'
#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin
/mount-sysfs
for attempt in {1..15}; do
    products=$(cat /sys/bus/usb/devices/*/product 2>/dev/null || :)
    if grep -qx 'Virtual USB Keyboard' <<< "$products" &&
       grep -qx 'Virtual USB Digitizer' <<< "$products" &&
       grep -qx 'DRIVER=virtio_gpu' /sys/class/drm/card0/device/virtio*/uevent; then
        printf '%s\n' "$products"
        printf 'FUMA:LINUX:USB:GPU:OK\n'
        exit 0
    fi
    sleep 1
done
exit 1
GUEST
chmod +x "$work/program"
{ cat "$tools/комплект.cpio.gz"
  (cd "$work"; printf '%s\n' program input mount-sysfs sys | /usr/bin/cpio -o -H newc | gzip -1)
} > "$work/test.cpio.gz"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    "$sim/VZ/Машина.swift" -o "$work/vz"
codesign --force --sign - --entitlements "$sim/vz.plist" "$work/vz"
"$work/vz" "$image" "$work/test.cpio.gz" --проверить-linux-устройства |
    tr -d '\r' | tee "$work/output"
grep -qx 'FUMA:LINUX:USB:GPU:OK' "$work/output"
grep -qx 'FUMA:OK' "$work/output"
