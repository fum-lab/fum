#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
generator=${2:?Укажите абсолютный путь к генератору}
graphs=${3:?Укажите каталог групп графов}
reports=${4:?Укажите каталог отчётов SIL}
out=${5:?Укажите новый каталог результата}
[[ $# == 5 && "$swiftc" == /* && "$generator" == /* && -x "$swiftc" && -x "$generator" ]]
[[ $("$swiftc" --version | sed -n '1p') == 'Swift version 6.2.4 (swift-6.2.4-RELEASE)' ]]
groups=(Glibc-Clang Glibc-Swift Swift Foundation)
graphs_files=()
report_files=()
for group in "${groups[@]}"; do
    graphs_files+=("$graphs/$group/"*.symbols.json)
    report_files+=("$reports/$group.json")
done
mkdir "$out"
jq -s add "${report_files[@]}" > "$out/отчёт.json"
"$generator" --пробы-ссылок-linux "$out/отчёт.json" "$out/пробы" "${graphs_files[@]}"
for file in "$out/пробы/"*.swift; do
    "$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -target aarch64-unknown-linux-gnu \
        -module-name FUMASDKReferences -emit-silgen -o - "$file" |
        awk -f "$(dirname "$0")/ссылки-sil-linux-sdk.awk"
done > "$out/ссылки.tsv"
jq -rc '.symbols[].identifier.precise' "${graphs_files[@]}" > "$out/идентификаторы.txt"
jq -nS --slurpfile keys "$out/пробы/ключи.json" --rawfile refs "$out/ссылки.tsv" \
    --rawfile ids "$out/идентификаторы.txt" -f "$(dirname "$0")/итог-ссылок-linux-sdk.jq" > "$out/сопоставление.json"
jq -S '.["итог"]' "$out/сопоставление.json"
