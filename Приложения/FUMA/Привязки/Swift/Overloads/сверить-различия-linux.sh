#!/bin/bash
set -euo pipefail
export LC_ALL=C

dir=$(dirname "$0")
case "${1:-}" in
    --сопоставить)
        [[ $# == 2 ]] || exit 2
        graphs=$2
        for group in Swift расширения-Swift; do
            (cd "$graphs/$group"; shasum -a 256 -c SHA256SUMS) >&2
        done
        plan_sha=$(shasum -a 256 < "$dir/сопоставление.json" | cut -d' ' -f1)
        probes_sha=$(bash "$dir/проверить-выбор.sh" --пробы "$dir/сопоставление.json" "$dir/все.swift" |
            shasum -a 256 | cut -d' ' -f1)
        jq -es --arg planSHA "$plan_sha" --arg probesSHA "$probes_sha" \
            --slurpfile apple "$dir/выбор.json" --slurpfile linux "$dir/выбор-linux.json" \
            --slurpfile plan "$dir/сопоставление.json" -f "$dir/сверить-выбор-linux.jq" \
            "$graphs/Swift/Swift.symbols.json" "$graphs/расширения-Swift/"*.symbols.json
        exit
        ;;
    --исполнить)
        [[ $# == 4 && -x $2 && -x $3 ]] || exit 2
        runtime=$2
        swiftc=$3
        out=$4
        ;;
    *) exit 2 ;;
esac
case "$(uname -s):$(uname -m)" in
    Darwin:arm64)
        [[ $(xcrun --sdk macosx --show-sdk-version) == 27.3 ]] || exit 2
        target=(-target arm64-apple-macos27.3 -sdk "$(xcrun --sdk macosx --show-sdk-path)")
        hash=(shasum -a 256)
        ;;
    Linux:aarch64)
        target=(-target aarch64-unknown-linux-gnu -static-executable)
        hash=(sha256sum)
        ;;
    *) exit 2 ;;
esac

fixtures=$(jq -ces 'if length==1 then .[0] else error("Нужен один отчёт сравнения") end' |
    jq -ce -f "$dir/проверки-различий-SIMD.jq")
input=$(jq -c '."вход"' <<< "$fixtures")
expected=$(jq -cS '."ожидание"' <<< "$fixtures")
mkdir "$out"
printf '%s\n' "$input" | "$runtime" --перевести-вызовы-в-swift > "$out/Перевод.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors "${target[@]}" \
    -whole-module-optimization -emit-object -module-name FUMASIMDChoices "$out/Перевод.swift" -o "$out/Перевод.o"
"$swiftc" "${target[@]}" "$out/Перевод.o" -o "$out/перевод"

сверить() {
    printf '%s\n' "$input" | "$@" |
        jq -cS 'del(."процесс")' | cmp - <(printf '%s\n' "$expected")
}
сверить "$runtime" --поток-нативных-вызовов
сверить "$out/перевод"
printf 'Проверено ответов у каждого исполнителя: %s\n' "$(jq -s length <<< "$input")"
printf '%s\n' "$input" | "${hash[@]}"
printf '%s\n' "$expected" | "${hash[@]}"
