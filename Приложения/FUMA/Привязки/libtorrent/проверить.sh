#!/bin/bash
set -euo pipefail
fum=${1:?Передайте путь к fum с FUMA_LIBTORRENT}
probe=${2:?Передайте путь к FUMStructuringOperatorMemoryProbe}
dir=Приложения/FUMA/Привязки/libtorrent
p=.fum-sdk/lt
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

printf '{}\n' | "$probe" исполнить --определение fuma/packages/привязки-libtorrent/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' | cmp - Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиTorrent.swift
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" | cmp - "$dir/перевод.swift"
swiftc -swift-version 6 -warnings-as-errors -I "$dir/CLT" -L "$p/lib" \
    -Xlinker -rpath -Xlinker "$PWD/$p/lib" "$dir/перевод.swift" -o .fum-sdk/lt-text
"$fum" --поток-нативных-вызовов < "$dir/проверка.jsonl" > .fum-sdk/lt1 2>.fum-sdk/lt1.err
.fum-sdk/lt-text < "$dir/проверка.jsonl" > .fum-sdk/lt2 2>.fum-sdk/lt2.err
test ! -s .fum-sdk/lt1.err
test ! -s .fum-sdk/lt2.err
clang++ -std=c++17 -Wall -Wextra -Werror Приложения/FUMA/Привязки/libtorrent/проверка.cpp -L .fum-sdk/lt/lib -lfum_lt -Wl,-rpath,"$PWD/.fum-sdk/lt/lib" -o .fum-sdk/проверка-lt
.fum-sdk/проверка-lt
jq -ne --slurpfile a .fum-sdk/lt1 --slurpfile b .fum-sdk/lt2 '
  def clean: map(del(.["процесс"]));
  def value($n): $a[$n-1]["результат"]|fromjson;
  "0123456789abcdef0123456789abcdef01234567" as $v1 | "abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789" as $v2 |
  ($a|clean)==($b|clean) and ($a|map(.id))==[range(1;13)|tostring] and
  value(1)=={v1:$v1} and value(2)=={v2:$v2} and value(3)=={v1:$v1,v2:$v2} and
  all(4,5,6,11,12; $a[.-1] | .["ошибка"]=="ошибка-api" and
      .["сбой"]=={"домен":"FUMA.libtorrent","код":-1}) and
  $a[6]["ошибка"]=="неверные-аргументы" and value(8)=="@хэши" and value(9)==value(2) and
  value(10)=={v1:"0842108421084210842108421084210842108421"}'
