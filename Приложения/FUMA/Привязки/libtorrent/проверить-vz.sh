#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
arm="$dir/../../Симуляторы/ARM64"
repo=$(cd "$dir/../../../.." && pwd -P)
prefix=${1:?Путь к установленной libtorrent}
out=${2:?Отдельный каталог сборки}
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
operation=1
if [[ ${3:-} == video ]]; then operation=2; fi
cmake -S "$dir" -B "$out" -DCMAKE_PREFIX_PATH="$prefix;/opt/homebrew/opt/openssl@3;/opt/homebrew/opt/boost"
cmake --build "$out" -j2
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -D FUMA_VZ_TORRENT -I "$dir/CLT" -L "$out" -Xlinker -rpath -Xlinker "$out" \
    -Xlinker -rpath -Xlinker "$prefix/lib" "$arm/../VZ/Машина.swift" -o "$out/vz"
codesign --force --sign - --entitlements "$arm/../vz.plist" "$out/vz"
"$llvm/clang" --target=aarch64-none-elf -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$arm" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x107f -DFUMA_VZ_BLOCK \
    -DFUMA_METAL_PROBE_INPUT=$operation -DFUMA_EXPECTED=7 -c "$arm/загрузка.S" -o "$out/dht.o"
test -z "$("$llvm/llvm-nm" --undefined-only "$out/dht.o")"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$out/dht.o" "$out/dht.Image"
options=(--dht)
if [[ $operation == 2 ]]; then
    curl -fsSL --max-time 30 https://archive.org/download/squirrel_202601/squirrel_202601_archive.torrent -o "$out/sample.torrent"
    options=(--torrent "$out/sample.torrent" "$out/download")
fi
"$out/vz" --проверить-arm64 "$out/dht.Image" "${options[@]}" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
if [[ $operation == 2 ]]; then
    echo "4ae193dddad20d32c5181bed7f71a64d68b46eb2  $out/download/squirrel_202601/Squirrel.mp4" | shasum -c -
fi
