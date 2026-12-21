#!/bin/bash
set -euo pipefail
source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
output=$(mktemp -d "$repo/.build/forms-vz.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT
# Те же сборка UCD и компоновка, что в редакторе.
source "$source_dir/собрать-графемы.sh"
ucd="$repo/Источники/URL/https/www.unicode.org/Public/17.0.0/ucd"
node -e 'const b=Buffer.alloc(191*16); for(const [i,c] of [..."sjha"].entries()) b[(c.charCodeAt(0)-32)*16]=128>>i; b[(95+0x449-0x400)*16]=8; process.stdout.write(b)' > "$output/font"
for FUMA_SHEET_LATN in 0 1; do
    latn_flag=
    if [[ $FUMA_SHEET_LATN == 1 ]]; then latn_flag=-DFUMA_SHEET_LATN; fi
    build_editor_ucd "$output"
    "$llvm_bin/clang" ${latn_flag:-} --target=aarch64-none-elf "-DFUMA_A64_SHEET_FONT=\"$output/font\"" \
        "-DFUMA_EDITOR_GCB=\"$ucd/auxiliary/GraphemeBreakProperty.txt/response.body.txt\"" \
        "-DFUMA_EDITOR_INCB=\"$ucd/DerivedCoreProperties.txt/response.body.txt\"" \
        "-DFUMA_EDITOR_EMOJI=\"$ucd/emoji/emoji-data.txt/response.body.txt\"" \
        -c "$source_dir/проверить-формы-листа.S" -o "$output/frame.o"
    link=("${FUMA_LLD:-$llvm_bin/ld.lld}")
    if [[ ${link[0]##*/} == lld ]]; then link+=(-flavor gnu); fi
    "${link[@]}" -m aarch64elf --gc-sections -T "$source_dir/размещение-интерпретатора-vz.ld" "$output"/*.o -o "$output/frame.elf"
    "$llvm_bin/llvm-objcopy" -O binary "$output/frame.elf" "$output/frame.Image"
    truncate -s "$(od -An -tu8 -j16 -N8 "$output/frame.Image" | tr -d '[:space:]')" "$output/frame.Image"
    timeout -s KILL 10 "${FUMA_VZ:-$repo/.fum-sdk/голая-машина-arm64/vz}" --проверить-arm64 "$output/frame.Image" | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    echo "PASS Apple VM · LATN=$FUMA_SHEET_LATN · каретка · щелчок · исходник"
done
