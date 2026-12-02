#!/bin/bash
set -euo pipefail
fum=${1:?Передайте путь к fum с FUMA_TDLIB}
probe=${2:?Передайте путь к FUMStructuringOperatorMemoryProbe}
dir=Приложения/FUMA/Привязки/tdlib
p=.fum-sdk/td
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

printf '{}\n' | "$probe" исполнить --определение fuma/packages/привязки-tdlib/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' | cmp - Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиTD.swift
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" | cmp - "$dir/перевод.swift"
swiftc -swift-version 6 -warnings-as-errors -I "$dir/CTDJson" -I "$p/include" -L "$p/lib" \
    -Xlinker -rpath -Xlinker "$PWD/$p/lib" "$dir/перевод.swift" -o .fum-sdk/td-text
"$fum" --поток-нативных-вызовов < "$dir/проверка.jsonl" > .fum-sdk/td1 2>.fum-sdk/td1.err
.fum-sdk/td-text < "$dir/проверка.jsonl" > .fum-sdk/td2 2>.fum-sdk/td2.err
test ! -s .fum-sdk/td1.err
test ! -s .fum-sdk/td2.err
jq -ne --slurpfile a .fum-sdk/td1 --slurpfile b .fum-sdk/td2 '
  def clean: map(del(.["процесс"]));
  def value($n): $a[$n-1]["результат"]|fromjson;
  def td($n): value($n)|fromjson;
  def entity($pos;$len;$kind): {"@type":"textEntity",offset:$pos,length:$len,type:{"@type":$kind}};
  ($a|clean)==($b|clean) and ($a|map(.id))==[range(1;10)|tostring] and
  td(1).entities == [entity(3;5;"textEntityTypeHashtag")] and
  td(2).entities == [] and
  td(3).text == "Ё 🙂" and td(3).entities == [entity(2;2;"textEntityTypeBold")] and
  td(4)["@type"] == "error" and td(4).code == 400 and
  td(5).text == "<a> \"Ё\"" and $a[5]["ошибка"] == "неверные-аргументы" and
  value(7) == "@копия" and td(8).entities == [] and td(9).text == value(1)'
