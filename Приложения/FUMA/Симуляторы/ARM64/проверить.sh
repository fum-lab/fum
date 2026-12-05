#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_ARM64:-/opt/homebrew/bin/qemu-system-aarch64}
output="$repo/.fum-sdk/голая-машина-arm64"
mkdir -p "$output"

assemble() {
    local name=$1
    shift
    "$llvm_bin/clang" --target=aarch64-none-elf \
        -I "$repo/fuma/packages/три-исполнителя/ARM64" \
        "$@" -c "$source_dir/загрузка.S" -o "$output/$name.o"
    local relocations
    relocations=$("$llvm_bin/llvm-readelf" --relocations "$output/$name.o")
    [[ "$relocations" == *"There are no relocations in this file."* ]]
    "$llvm_bin/llvm-objcopy" -O binary --only-section=.text "$output/$name.o" "$output/$name.Image"
}

bounded() {
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$@"
}

case "${1:-}" in
    "")
        [[ $# == 0 ]]
        assemble qemu
        bounded "$qemu" -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg \
            -smp 1 -m 128M -display none -monitor none -serial stdio -nic none \
            -no-reboot -kernel "$output/qemu.Image" </dev/null > "$output/qemu.stdout"
        printf 'FUMA:11\n' | cmp - "$output/qemu.stdout"
        cat "$output/qemu.stdout"
        ;;
    --vz)
        [[ $# == 1 ]]
        assemble vz -DFUMA_VZ -DFUMA_EXPECTED=11
        assemble vz-control -DFUMA_VZ -DFUMA_EXPECTED=12
        xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
            "$source_dir/../VZ/Машина.swift" -o "$output/vz"
        codesign --force --sign - --entitlements "$source_dir/../vz.plist" "$output/vz"
        bounded "$output/vz" --проверить-arm64 "$output/vz.Image" > "$output/vz.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz.stdout"

        status=0
        bounded "$output/vz" --проверить-arm64 "$output/vz-control.Image" \
            > "$output/vz-control.stdout" 2> "$output/vz-control.stderr" || status=$?
        [[ "$status" == 4 && ! -s "$output/vz-control.stdout" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-control.stderr"
        cat "$output/vz.stdout" "$output/vz-control.stderr"
        ;;
    *) exit 2 ;;
esac
