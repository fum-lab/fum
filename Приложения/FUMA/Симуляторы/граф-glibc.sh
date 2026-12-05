#!/bin/bash
set -euo pipefail
export LC_ALL=C
swiftc=${1:?Укажите абсолютный путь к swiftc}
sysroot=${2:?Укажите корень заголовков Glibc}
out=${3:?Укажите новый каталог графа}
[[ $# == 3 && "$swiftc" == /* && "$sysroot" == /* && -x "$swiftc" ]]
clang="$(dirname "$swiftc")/clang"
target_info=$("$swiftc" -print-target-info) || {
  status=$?
  printf '%s\n' "$target_info" >&2
  exit "$status"
}
target=$(jq -er '.target.triple' <<< "$target_info")
test "$target" = aarch64-unknown-linux-gnu
test -r "$sysroot/usr/include/unistd.h"
mkdir "$out"
"$clang" --target="$target" --sysroot="$sysroot" -extract-api -x c-header \
  --product-name=Glibc "$sysroot/usr/include/unistd.h" -o "$out/Glibc.symbols.json"
jq -e '.module.name=="Glibc" and .module.platform.architecture=="aarch64"
  and .module.platform.operatingSystem.name=="linux" and .module.platform.environment=="gnu"
  and (.symbols|length)>0' "$out/Glibc.symbols.json" >/dev/null
(cd "$out"; sha256sum Glibc.symbols.json > SHA256SUMS)
