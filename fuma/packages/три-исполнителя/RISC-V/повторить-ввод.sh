#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -f $1 && $2 == /* && -f $2 && -w $2 && ! -L $2 ]] || exit 2
bytes=$(wc -c < "$2")
(( bytes >= 4096 && bytes % 1024 == 0 )) || exit 2
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
/usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
    -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
    -global virtio-mmio.force-legacy=false \
    -drive "if=none,id=journal,format=raw,cache=writethrough,file=$2" -device virtio-blk-device,drive=journal \
    -bios none -kernel "$1" </dev/null
