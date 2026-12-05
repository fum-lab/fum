#!/bin/bash
# Сверка диска, записанного гостем FUMA, со штатным VirtIO Block в Linux.
set -euo pipefail
sim=Приложения/FUMA/Симуляторы
tools=.fum-sdk/linux-build
output=.fum-sdk/linux-virtio-block
subject=.fum-sdk/голая-машина-arm64
qemu=${FUMA_QEMU_ARM64:-/opt/homebrew/bin/qemu-system-aarch64}
test -s "$output/Image"
(cd "$tools" && shasum -a 256 -c комплект.sha256)
bash "$sim/ARM64/проверить.sh" --vz-запись
work=$(mktemp -d "$output/test.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
disk="$PWD/$work/disk.raw"
printf 5 > "$disk"
truncate -s 4096 "$disk"
"$subject/vz" --проверить-arm64 "$PWD/$subject/vz-block-write.Image" "$disk" --запись |
  cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
cp "$subject/vz-write-expected.raw" "$work/expected"
cmp "$work/expected" "$disk"
: > "$work/input"
cat > "$work/program" <<'GUEST'
#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin
read -r major minor <<< "$(awk '$4=="vda" {print $1, $2; exit}' /proc/partitions)"
test -b /dev/vda || mknod /dev/vda b "$major" "$minor"
printf 5 > /expected-input
printf '\027' > /expected-output
dd if=/dev/vda bs=1 count=1 status=none | cmp /expected-input -
dd if=/dev/vda bs=1 skip=512 count=1 status=none | cmp /expected-output -
printf 'FUMA:LINUX:VIRTIO:OK\n'
GUEST
chmod +x "$work/program"
{ cat "$tools/комплект.cpio.gz"
  (cd "$work"; printf '%s\n' program input | /usr/bin/cpio -o -H newc | gzip -1)
} > "$work/test.cpio.gz"
run_linux() {
  /usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -machine virt -cpu cortex-a72 -accel tcg -smp 1 -m 768M -display none -monitor none -serial stdio \
    -nic none -no-reboot -kernel "$output/Image" -initrd "$work/test.cpio.gz" \
    -append 'console=ttyAMA0 quiet panic=1 rdinit=/init' -global virtio-mmio.force-legacy=false \
    -drive "file=$disk,if=none,format=raw,readonly=on,id=fuma" -device virtio-blk-device,drive=fuma </dev/null |
    tr -d '\r'
}
run_linux > "$output/test.stdout"
grep -qx 'FUMA:LINUX:VIRTIO:OK' "$output/test.stdout"
grep -qx 'FUMA:OK' "$output/test.stdout"
cmp "$work/expected" "$disk"
printf x | dd of="$disk" bs=1 seek=512 conv=notrunc 2>/dev/null
run_linux > "$output/control.stdout"
grep -qx 'FUMA:NO' "$output/control.stdout"
if grep -qx 'FUMA:LINUX:VIRTIO:OK' "$output/control.stdout"; then exit 1; fi
printf 'Linux VirtIO Block: сектор гостя FUMA прочитан, изменённый байт отклонён\n'
