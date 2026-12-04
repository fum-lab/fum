#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
generator=${2:?Укажите абсолютный путь к генератору}
graphs=${3:?Укажите каталог групп графов}
reports=${4:?Укажите каталог четырёх отчётов SIL}
runtime=${5:?Укажите каталог входных исходников рантайма}
out=${6:?Укажите новый каталог результата}
[[ $# == 6 && "$swiftc" == /* && "$generator" == /* && -x "$swiftc" && -x "$generator" ]]
groups=(Glibc-Clang Glibc-Swift Swift Foundation)
graphs_files=()
report_files=()
for group in "${groups[@]}"; do
    graphs_files+=("$graphs/$group/"*.symbols.json)
    report_files+=("$reports/$group.json")
done
mkdir "$out"
jq -s 'add' "${report_files[@]}" > "$out/отчёт.json"
"$generator" --исходник-кандидатов-linux "$out/отчёт.json" "$out/части" "${graphs_files[@]}"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization \
    -emit-sil -o /dev/null -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE \
    "$runtime/"*.swift "$out/части/"*.swift > "$out/сборка.log" 2>&1
(cd "$out/части"; LC_ALL=C sha256sum -- *.swift > ../SHA256SUMS)
