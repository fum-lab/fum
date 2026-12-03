#!/bin/bash
set -euo pipefail

server=${1:?Укажите абсолютный путь к fum-mcp}
history=${2:?Укажите абсолютный путь к пустому каталогу проверки}
[[ $# = 2 && $server = /* && -x $server && $history = /* && -d $history && ! -L $history &&
   -z $(ls -A "$history") ]] || exit 2

cd "$(dirname "$0")"
fixtures=../../../Наследование
control=@sliderControl
setup=$(jq -sc '
  map(select(.id as $id |
    ["window","scroll","attach","host","red","disk","layer","assign","insert",
     "slider","sliderControl","sliderView","insertSlider"] | index($id)))[]' \
  "$fixtures/показ.jsonl" "$fixtures/рисование.jsonl" "$fixtures/слайдер.jsonl")
programs="$fixtures/обработчики.json"
keys=$(jq -cs --slurpfile p "$programs" \
  'map(."операция")+($p[0]|flatten|map(."операция"))|unique' <<<"$setup")

session() {
    { jq -c -f запрос.jq <<<"$setup"; cat; } |
        /usr/bin/perl -e 'alarm 40; exec @ARGV or die $!' "$server" --сцена "$keys" --история-сцены "$history"
}

bind() {
    jq -c --arg name "$1" --arg control "$control" '
      {jsonrpc:"2.0",id:$name,method:"tools/call",
       params:{name:"fuma_action",arguments:{command:"bind",control:$control,program:.[$name]}}}' "$programs"
}

{ bind размер; bind цвет; } | session | jq -es 'all(.[]; .result.isError == false)'
"$server" --история-сцены "$history" | jq -e '."события" == []'
first=$("$server" --обработчики-сцены "$history" "$control")
version=$(jq -er '
  ."редакции" | select(length == 2 and all(.[]; ."привязана")
  and .[1]."предыдущая" == .[0]."версия") | .[0]."версия"' <<<"$first")
"$server" --обработчики-сцены "$history" "$control" "$version" |
    jq -es --slurpfile p "$programs" '.[0]."привязка"."программа" == $p[0]."размер"'
jq -nc --arg control "$control" --arg version "$version" '
  {jsonrpc:"2.0",id:"restore",method:"tools/call",
   params:{name:"fuma_action",arguments:{command:"restore",control:$control,version:$version}}}' |
    session | jq -es 'all(.[]; .result.isError == false)'
"$server" --обработчики-сцены "$history" "$control" |
    jq -e --arg version "$version" '
      ."редакции" | length == 3 and .[2]."восстановленаИз" == $version and .[2]."предыдущая" == .[1]."версия"'
"$server" --история-сцены "$history" | jq -e '."события" == []'
