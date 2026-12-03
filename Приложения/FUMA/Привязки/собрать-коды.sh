#!/bin/bash
# Воспроизводим две программы для всех выведенных чтений macOS 27.3.
set -euo pipefail
export LC_ALL=C
test "$#" = 2 || exit 2
gen=$1
[[ $2 =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
out=".fum-sdk/коды-$2"
b=Приложения/FUMA/Привязки
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
map="$b/коды-исходного-выпуска.json"
"$gen" --остаток-кодов-sdk "$b/Библиотеки" | cmp "$map" -
mkdir "$out"
mkdir "$out/рантайм" "$out/перевод"
set -C
jq -ceS 'to_entries | map(select(.value=="выводится") |
  .key | capture("^(?<m>[^.]+)\\.(?<t>.+)\\.init\\(rawValue:[A-Za-z0-9]+\\)$") |
  "\(.m).\(.t).rawValue(\(.t))") |
  if length==0 or (unique|length)!=length then error("ключи") else sort[] end |
  {id:., "операция":., "аргументы":{}}' "$map" > "$out/вход.jsonl"
test "$(wc -l < "$out/вход.jsonl")" -eq "$(jq '[.[]|select(.=="выводится")]|length' "$map")"
jq -cS '{id,"ошибка":"неверные-аргументы"}' "$out/вход.jsonl" > "$out/ожидание.jsonl"
# Отдельно проверяем точный тип результата перегруженного конструктора через ссылку.
t=CMFormatDescription.Extensions.Value.MPEG2VideoProfile
jq -ncS --arg t "$t" '
  {id:"make","операция":("CoreMedia."+$t+".init(rawValue:Int32)"),"аргументы":{"1":"1","сохранить":"p"}},
  {id:"read","операция":("CoreMedia."+$t+".rawValue("+$t+")"),"аргументы":{"1":"@p","сохранить":"n"}},
  {id:"type","операция":"Swift.UInt32.==(UInt32,UInt32)","аргументы":{"1":"@n","2":"1"}}' >> "$out/вход.jsonl"
jq -ncS '{id:"make","результат":"\"@p\""}, {id:"read","результат":"\"@n\""}, {id:"type","результат":"true"}' >> "$out/ожидание.jsonl"

unpack(){
  local file data
  jq -er 'to_entries[] | [.key,(.value|@base64)] | @tsv' |
  while IFS=$'\t' read -r file data; do
    [[ $file == "$2" || $file =~ ^часть-[0-9]+\.swift$ ]] || exit 2
    printf '%s' "$data" | base64 -D > "$1/$file"
    [[ $(sed -n '1p' "$1/$file") == '// @generated '* ]]
  done
}
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization
       -module-cache-path "$out/cache" -target arm64-apple-macos27.3)
"$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами --файлы < "$out/вход.jsonl" |
  unpack "$out/рантайм" Основа.swift
xcrun --sdk macosx swiftc "${flags[@]}" -module-name fum "$s"/{КаталогAPI,ПотокНативныхВызовов}.swift \
  "$sim"/{main,ПривязкиAPI}.swift "$out/рантайм/"*.swift -o "$out/fum"
"$out/fum" --поток-нативных-вызовов < "$out/вход.jsonl" | jq -cS 'del(."процесс")' | cmp "$out/ожидание.jsonl" -
"$out/fum" --перевести-вызовы-в-swift --файлы < "$out/вход.jsonl" | unpack "$out/перевод" main.swift
xcrun --sdk macosx swiftc "${flags[@]}" -module-name translated "$out/перевод/"*.swift -o "$out/program"
"$out/program" < "$out/вход.jsonl" | jq -cS 'del(."процесс")' | cmp "$out/ожидание.jsonl" -
(cd "$out" && shasum -a 256 *.jsonl рантайм/*.swift перевод/*.swift)
