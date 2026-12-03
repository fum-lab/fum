#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
swiftc=${1:-"$HOME/.local/bin/swiftc"}
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -static-executable)
"$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION main.swift ПривязкиAPI.swift Минимум.swift КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ЯдроAPI.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift -o fum
# Оба исполнителя читают одинаковый поток вызовов.
проверитьПоток(){
    local dir=$1 count=$2 exe=$3 expected actual input
    local expected_rows=${4:-"$dir/ожидание.jsonl"}
    local diff
    diff=$(cat Swift/Linux.diff)
    if [[ $# == 5 ]]; then diff+=$'\n'$(tail -n +3 "$5"); fi
    input="$dir/проверка.jsonl"
    test "$(wc -l <"$input")" -eq "$count"
    test "$(wc -l <"$expected_rows")" -eq "$count"
    expected=$(patch --silent --fuzz=0 --output=- "$dir/перевод.swift" <<< "$diff" | sha256sum)
    actual=$(./fum --перевести-вызовы-в-swift <"$input" | sha256sum)
    test "$expected" = "$actual"
    patch --silent --fuzz=0 --output=- "$dir/перевод.swift" <<< "$diff" |
        "$swiftc" "${flags[@]}" - -o "$exe"
    ./fum --поток-нативных-вызовов <"$input" | jq -cS 'del(."процесс")' | cmp "$expected_rows" -
    "./$exe" <"$input" | jq -cS 'del(."процесс")' | cmp "$expected_rows" -
    echo "$dir $count/$count $actual"
}
проверитьКодировки() {
    проверитьПоток Foundation/Encoding 48 перевод-кодировок Foundation/Encoding/ожидание.jsonl Foundation/Encoding/Доступность.diff
}
if [[ ${2:-} == --кодировки ]]; then
    проверитьКодировки
    exit
fi
input=данные/вход.jsonl
./fum --перевести-вызовы-в-swift <"$input" | cmp linux-перевод.swift -
"$swiftc" "${flags[@]}" linux-перевод.swift -o перевод
for exe in fum перевод; do
    if [[ $exe == fum ]]; then args=(--поток-нативных-вызовов); else args=(); fi
    "./$exe" "${args[@]}" <"$input" | jq -scS --arg parent "$$" --arg uid "$(id -u)" --arg gid "$(id -g)" '
      if (map(.["процесс"])|unique|length)!=1 or .[0]["процесс"]<=1 then error("PID") else .[] end |
      def check($value;$label):
          if .["результат"]==$value then .["результат"]=$label else error($label) end;
      if .id=="getpid" then check((.["процесс"]|tostring);"PID")
      elif .id=="getppid" then check($parent;"PPID")
      elif .id=="getuid" or .id=="geteuid" then check($uid;"UID")
      elif .id=="getgid" or .id=="getegid" then check($gid;"GID")
      else . end | del(.["процесс"])' | cmp ожидание.jsonl -
    echo "$exe OK"
done
file fum перевод
sha256sum linux-перевод.swift
проверитьПоток UniformTypeIdentifiers 14 перевод-mime UniformTypeIdentifiers/ожидание-linux.jsonl UniformTypeIdentifiers/Доступность.diff
проверитьПоток Foundation/Base64 44 перевод-base64 Foundation/Base64/ожидание.jsonl Foundation/Base64/Доступность.diff
проверитьКодировки
проверитьПоток Swift 362 перевод-кортежей
проверитьПоток Swift/FullWidth 324 перевод-полной-разрядности
проверитьПоток Swift/Text 58 перевод-текста
проверитьПоток Swift/UTF16 42 перевод-utf16
проверитьПоток Swift/Sequence 864 перевод-sequence
проверитьПоток Swift/Collection 354 перевод-collection
проверитьПоток Swift/Edits 192 перевод-edits
проверитьПоток Swift/Dictionary 260 перевод-dictionary
проверитьПоток Swift/Optional 447 перевод-optional
проверитьПоток Swift/Mutation 705 перевод-mutation
проверитьПоток Swift/Set 644 перевод-set
