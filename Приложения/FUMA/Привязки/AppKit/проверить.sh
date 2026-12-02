#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
base=Приложения/FUMA/Привязки
libs="$base/Библиотеки"
dir="$base/AppKit"
target=arm64-apple-macos27.3
work=".fum-sdk/$target/appkit"
mkdir -p "$work"
input="$dir/проверка.jsonl"
"$fum" --перевести-вызовы-в-swift < "$input" | cmp "$dir/перевод.swift" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -target arm64-apple-macos14.0 -module-cache-path "$work/cache" "$dir/перевод.swift" -o "$work/перевод"
"$fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ожидание.jsonl" -
"$work/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ожидание.jsonl" -
echo "Текст и геометрия 13/13"
