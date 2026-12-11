#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -x $1 && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
probe=$1
destination=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir "$scratch/objects"

save_object() {
    local digest
    digest=$(shasum -a 256 < "$1")
    digest="sha256:${digest%% *}"
    cp -- "$1" "$scratch/objects/$digest"
    printf '%s\n' "$digest"
}

graph=$(save_object "$here/программа.json")
shared=$(save_object "$here/переводчик.json")
rv_translator=$(save_object "$here/RISC-V/переводчик.json")
examples=$(save_object "$here/входы.json")
"$probe" исполнить --определение "$here/переводчик.json" --вход текст < "$here/программа.json" |
    jq -ce '."результат"."значение" | fromjson' > "$scratch/translation.json"
jq -ec '."машиннаяФорма" | objects' "$scratch/translation.json" |
    "$probe" исполнить --определение "$here/RISC-V/переводчик.json" --вход текст |
    jq -e '."результат"."значение" | fromjson | .rv64 | strings' -r > "$scratch/rv64.S"
jq -er '.arm64 | strings' "$scratch/translation.json" > "$scratch/aarch64.S"

emit_variant() {
    local arch=$1 target=$2 abi=$3 features=$4 inputs=$5 recipe page
    shift 5
    printf '\n.balign 4096, 0\n' >> "$scratch/$arch.S"
    "$llvm/clang" --target="$target" "$@" -c "$scratch/$arch.S" -o "$scratch/$arch.o"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$scratch/$arch.o") ]]
    "$llvm/llvm-readelf" --relocations "$scratch/$arch.o" | awk '/There are no relocations/ {found=1} END {exit !found}'
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$scratch/$arch.o" "$scratch/$arch.bin"
    [[ $(wc -c < "$scratch/$arch.bin") -eq 4096 ]]
    page=$(save_object "$scratch/$arch.bin")
    jq -cn --arg arch "$arch" --arg target "$target" --argjson flags "$(printf '%s\n' "$@" | jq -Rs 'split("\n")[:-1]')" '
        {"схема":"fum.рецепт-арифметической-страницы.1","архитектура":$arch,"цель":$target,
         "флаги":$flags,"выравнивание":4096}
    ' > "$scratch/recipe.json"
    recipe=$(save_object "$scratch/recipe.json")
    jq -cn --arg arch "$arch" --arg abi "$abi" --argjson features "$features" \
        --argjson inputs "$inputs" --arg page "$page" --arg recipe "$recipe" '
        {"адрес":4120,"профиль":{"архитектура":$arch,"abi":$abi,"возможности":$features},
         "страница":$page,"рецепт":$recipe,"входы":$inputs}
    '
}

emit_variant aarch64 aarch64-none-elf aapcs64 '["a64"]' \
    "$(jq -cn --args '$ARGS.positional' "$graph" "$shared" "$examples")" -march=armv8-a > "$scratch/variants"
emit_variant rv64 riscv64-none-elf lp64 '["i","m"]' \
    "$(jq -cn --args '$ARGS.positional' "$graph" "$shared" "$rv_translator" "$examples")" \
    -march=rv64im -mabi=lp64 -mno-relax >> "$scratch/variants"
jq -s '{"схема":"fum.переносимый-образ.1","варианты":.}' "$scratch/variants" > "$scratch/образ.json"
mkdir -- "$destination"
cp -R -- "$scratch/образ.json" "$scratch/objects" "$destination/"
