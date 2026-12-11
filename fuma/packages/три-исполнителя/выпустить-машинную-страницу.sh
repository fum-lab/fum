#!/bin/bash
set -euo pipefail

[[ $# -ge 5 && $1 == /* && -x $1 && $3 == /* ]] || exit 2
probe=$1
arch=$2
output=$3
graph=$4
translator=$5
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

case $arch in
    aarch64) [[ $# == 5 ]]; target=aarch64-none-elf; flags=(-march=armv8-a) ;;
    rv64) [[ $# == 6 ]]; target=riscv64-none-elf; flags=(-march=rv64im -mabi=lp64 -mno-relax) ;;
    *) exit 2 ;;
esac
"$probe" исполнить --определение "$translator" --вход текст < "$graph" |
    jq -ce '."результат"."значение" | fromjson' > "$scratch/translation.json"
if [[ $arch == aarch64 ]]; then
    jq -er '.arm64 | strings' "$scratch/translation.json" > "$scratch/page.S"
else
    jq -ec '."машиннаяФорма" | objects' "$scratch/translation.json" |
        "$probe" исполнить --определение "$6" --вход текст |
        jq -er '."результат"."значение" | fromjson | .rv64 | strings' > "$scratch/page.S"
fi
printf '\n.balign 4096, 0\n' >> "$scratch/page.S"
"$llvm/clang" --target="$target" "${flags[@]}" -c "$scratch/page.S" -o "$scratch/page.o"
[[ -z $("$llvm/llvm-nm" --undefined-only "$scratch/page.o") ]]
"$llvm/llvm-readelf" --relocations "$scratch/page.o" |
    awk '/There are no relocations/ {found=1} END {exit !found}'
"$llvm/llvm-objcopy" -O binary --only-section=.text "$scratch/page.o" "$scratch/page.bin"
[[ $(wc -c < "$scratch/page.bin") -eq 4096 ]]
cp -- "$scratch/page.bin" "$output"
