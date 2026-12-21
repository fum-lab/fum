#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
base=Приложения/FUMA/Привязки
module=${2:?Укажите модуль}
[[ $module =~ ^[a-zA-Z_][a-zA-Z_0-9]*$ ]] || exit 2
dir="$base/$module"
if [[ $# == 3 ]]; then
  [[ $3 =~ ^[a-zA-Z_][a-zA-Z_0-9]*$ ]] || exit 2
  dir="$dir/$3"
  module="$module-$3"
else
  test "$#" = 2
fi
target=arm64-apple-macos27.3
work=".fum-sdk/$target/проверка-$module"
cache="$work/cache"
if [[ $2 == Swift ]]; then cache=".fum-sdk/$target/проверка-Swift/cache"; fi
mkdir -p "$work" "$cache"
input="$dir/проверка.jsonl"
count=$(jq -s 'length' "$input")
test "$count" -gt 0
test "$count" -eq "$(jq -s 'length' "$dir/ожидание.jsonl")"
"$fum" --перевести-вызовы-в-swift < "$input" | cmp "$dir/перевод.swift" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -target arm64-apple-macos14.0 -module-cache-path "$cache" "$dir/перевод.swift" -o "$work/перевод"
compare() {
  jq -cnS --arg backend "$module/$1" --slurpfile requests "$input" --slurpfile expected "$dir/ожидание.jsonl" \
    -f "$base/сверить-ответы.jq" | cmp "$dir/ожидание.jsonl" -
}
"$fum" --поток-нативных-вызовов < "$input" | compare рантайм
"$work/перевод" < "$input" | compare перевод
echo "$module $count/$count"
