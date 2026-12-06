#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
swiftc=${FUMA_SWIFTC:-$(xcrun --find swiftc)}
target=riscv64-none-none-eabi
build="$repo/.fum-sdk"
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-swift.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT

flags=(-target "$target" -enable-experimental-feature Embedded -wmo -parse-as-library -Osize)
"$swiftc" --version

# Проба LLVM без стандартной библиотеки.
printf '%s\n' '@_silgen_name("fuma_target_probe") public func probe(_ x: Builtin.Int64, _ y: Builtin.Int64) -> Builtin.Int64 { Builtin.add_Int64(x, y) }' |
    "$swiftc" "${flags[@]}" -nostdimport -parse-stdlib -emit-object -o "$output/цель.o" -

# Затем тот же тип через стандартную библиотеку и явный C ABI.
printf '%s\n' '@_cdecl("fuma_swift_probe") public func probe(_ x: Int64, _ y: Int64) -> Int64 { x &+ y }' |
    "$swiftc" "${flags[@]}" -emit-object -o "$output/abi.o" -
header=$(LC_ALL=C "$llvm/llvm-readelf" --file-header "$output/abi.o")
[[ "$header" == *ELF64* && "$header" == *RISC-V* ]]
symbols=$("$llvm/llvm-nm" --defined-only --format=posix "$output/abi.o")
awk '$1 == "fuma_swift_probe" && $2 == "T" { found = 1 } END { exit !found }' <<< "$symbols"
printf '%s\n' 'Embedded Swift: подтверждён объект ELF64 RISC-V с точкой входа C ABI'
