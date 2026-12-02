#!/bin/bash
set -euo pipefail
fum=${1:?Передайте путь к fum с FUMA_LIBGIT2}
probe=${2:?Передайте путь к FUMStructuringOperatorMemoryProbe}
dir=Приложения/FUMA/Привязки/libgit2
p=.fum-sdk/libgit2
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
hash() { git -C "$PWD" hash-object --stdin; }
printf '{}\n' | "$probe" исполнить --определение fuma/packages/привязки-libgit2/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' | cmp - Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиGit.swift
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" | cmp - "$dir/перевод.swift"
swiftc -swift-version 6 -warnings-as-errors -I "$dir/CGit2" -I "$p/include" -L "$p/lib" \
    -Xlinker -rpath -Xlinker "$PWD/$p/lib" "$dir/перевод.swift" -o .fum-sdk/git-blob
verify() {
    "$fum" --поток-нативных-вызовов < "$1" > .fum-sdk/lb1
    .fum-sdk/git-blob < "$1" > .fum-sdk/lb2
    jq -ne --arg x "$2" --arg y "$3" --slurpfile a .fum-sdk/lb1 --slurpfile b .fum-sdk/lb2 '
      def clean: map(del(.["процесс"]));
      ($a|clean) == ($b|clean) and ($a|map(.id)) == ["1","2","3","4"] and
      ([$a[:3][]["результат"]|fromjson] == ["1.9.7",$x,$y]) and
      $a[3]["ошибка"] == "неверные-аргументы"'
}
verify "$dir/проверка.jsonl" "$(hash </dev/null)" "$(printf 'FUMA\000\320\201' | hash)"
jq -c 'if .id == "2" then .["аргументы"]["1"]=([range(256)]|tojson)
  elif .id == "3" then .["аргументы"]["1"]=([range(256)]|reverse|tojson)
  elif .id == "4" then .["аргументы"]["1"]="[-1]" else . end' "$dir/проверка.jsonl" > .fum-sdk/байты.jsonl
verify .fum-sdk/байты.jsonl "$(perl -e 'print pack("C*",0..255)' | hash)" \
    "$(perl -e 'print pack("C*",reverse(0..255))' | hash)"
