#!/bin/bash
# Проверяем тот же макрос, который включён в гостевые образы.
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
llvm_bin=${LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed -n '/^\.macro pageTag64 /,/^\.endm/p' "$dir/страницы-vz.S.inc" > "$work/tag.S"
compile() {
    { cat "$work/tag.S"; printf '.word 0\npageTag64 testTag, %s\n' "$1"; } |
        "$llvm_bin/clang" --target=aarch64-none-elf -x assembler -c -o "$work/tag.o" -
}
compile FUMOLD01
"$llvm_bin/llvm-objcopy" -O binary "$work/tag.o" "$work/tag.bin"
perl -0777 -ne 'die unless length($_)==16 && substr($_,8) eq "FUMOLD01"' "$work/tag.bin"
for tag in FUMOLD0 FUMOLD011; do
    if compile "$tag" 2>"$work/error"; then exit 1; fi
    grep -Fq 'pageTag64 requires eight bytes' "$work/error"
done
