#!/bin/bash
set -euo pipefail
g=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$g/../../.." && pwd -P)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" "$1" "$work" "$g/детали.fuma"
jq -cn '[[220,240,64,200,60,220,220,50],[240,260,70,180,52,200,200,45],[220,240,240,200,60,220,220,50]] | map(. + [[range(256)]] | tojson)' |
"$work/граф" | jq -e '
map(fromjson) as $all |
$all[2]==[] and
all($all[:2][]; . as [$parts,$letters,$dots,$bars,$aliases,$ogham] |
  ($parts|length)==10 and ($ogham|map(.[0]))==[range(5760;5781)] and
  all($ogham[1:]|to_entries[]; ([.value[2][] |select(length>0)]|length)==2+(.key%5)) and
  ($ogham|map(.[1])|unique|length)==1 and $aliases==[[8208,45]] and ($bars|map(.[0]))==[45,8722] and $bars[0][1] < $bars[1][1] and ($letters|map(.[0]))==[98,100,111,112,113] and
  ($dots|length)==256 and
  all($dots|to_entries[]; .key as $k | .value[0]==10240+$k and
    ([.value[2][] | select(length>0) | .[0]]|all(.==3)) and
    ([.value[2][]|length>0]==[[1,2,4,8,16,32,64,128][] as $m | ($k/$m|floor)%2==1])) and
  all($letters[]; .[2][0][0]==0 and .[2][1][0]==1) and
  $letters[0][2][2][1] < $letters[1][2][2][1] and
  $letters[3][2][2][2] < $letters[0][2][2][2]) and
$all[0][0][0] != $all[1][0][0]'
