#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -x $1 && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
probe=$1
destination=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
arm="$here/../../../Приложения/FUMA/Симуляторы/ARM64"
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
x86_translator=$(save_object "$here/машинная-форма-x86_64.jq")
examples=$(save_object "$here/входы.json")
perl "$arm/собрать-начальный-журнал.pl" "$scratch/journal.bin" "$scratch/queries.inc"
journal=$(save_object "$scratch/journal.bin")
queries=$(save_object "$scratch/queries.inc")
recipes=$(save_object "$arm/рецепты-страницы.json")

emit_variant() {
    local arch=$1 target=$2 abi=$3 features=$4 inputs=$5 recipe page
    shift 5
    local runner=("$probe" "$arch" "$scratch/$arch.bin" "$here/программа.json" "$here/переводчик.json")
    case $arch in
        rv64) runner+=("$here/RISC-V/переводчик.json") ;;
        x86_64) runner+=("$here/машинная-форма-x86_64.jq") ;;
    esac
    bash "$here/выпустить-машинную-страницу.sh" "${runner[@]}"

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
emit_variant x86_64 x86_64-none-elf sysv '["x86-64"]' \
    "$(jq -cn --args '$ARGS.positional' "$graph" "$shared" "$x86_translator" "$examples")" \
    -march=x86-64 >> "$scratch/variants"
jq -s --arg journal "$journal" --arg queries "$queries" --arg recipes "$recipes" '
    {"схема":"fum.переносимый-образ.1","варианты":.,
     "ресурсы":{"журнал-ucd":$journal,"запросы-ucd":$queries,"рецепты-страниц":$recipes}}
' "$scratch/variants" > "$scratch/образ.json"
mkdir -- "$destination"
cp -R -- "$scratch/образ.json" "$scratch/objects" "$destination/"
