#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -x "$1" && $2 == /* && $3 == /* ]]
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)
editor=$1
legacy=$2
out=$3
mkdir "$out"
create=--создать-потоковый-лист-unicode
read_sheet=--прочитать-потоковый-лист-unicode

input() {
  jq -n --arg text "$1" --argjson start "$2" --argjson end "$3" '{
    "лист":"00000000-0000-0000-0000-000000000001",
    "текст":$text,"начало":$start,"конец":$end,"координаты":"utf8"
  }'
}
reject() {
  local error=$1
  shift
  if "$@" > "$out/отказ.stdout" 2> "$out/отказ.stderr"; then
    printf 'Ожидался отказ %s\n' "$error" >&2
    exit 1
  fi
  [[ ! -s "$out/отказ.stdout" ]]
  grep -Fq "$error" "$out/отказ.stderr"
}

# Строка 785 GraphemeBreakTest-17.0.0, без нормализации.
witness=$(printf '\341\200\231\341\200\271\341\200\230\341\200\254\341\200\267')
prefix=$(printf '%062d' 0)
suffix=$(printf '%0200d' 0)
input "$prefix$witness$suffix" 62 71 > "$out/вход.json"
"$editor" "$create" "$root" "$out/лист" "$out/вход.json" > "$out/новый.json"
"$editor" "$read_sheet" "$root" "$out/лист" > "$out/прочитан.json"
cmp "$out/новый.json" "$out/прочитан.json"
jq -e --slurpfile input "$out/вход.json" '
  ."профиль"."версия" == "17.0.0" and
  ."профиль"."sha256Графа" == "abeb4f6990a11a3a5fbf714c1d9dbf1bdb292a0f050fd921f156a3f942ca7ba7" and
  ."границы"."границы" == ([range(0;63)] + [65,67] + [range(68;268)]) and
  ."границы"."границы-utf8" == ([range(0;63)] + [71,77] + [range(78;278)]) and
  ."состояние"."текст" == $input[0]."текст" and
  ."состояние"."начало" == 62 and ."состояние"."конец" == 63 and
  ."началоБайт" == 62 and ."конецБайт" == 71
' "$out/новый.json" >/dev/null

input "$witness" 0 6 > "$out/исторический-адрес.json"
reject 'исчезнувшаяГраница(6)' "$editor" "$create" "$root" "$out/отказ" "$out/исторический-адрес.json"
[[ ! -e "$out/отказ" ]]
input "$witness" 0 9 > "$out/общий-адрес.json"
"$editor" "$create" "$root" "$out/общая-граница" "$out/общий-адрес.json" > "$out/точный-перенос.json"
jq -e '."началоБайт" == 0 and ."конецБайт" == 9 and ."состояние"."конец" == 1' "$out/точный-перенос.json" >/dev/null
input '' 0 0 > "$out/пустой.json"
"$editor" "$create" "$root" "$out/пустой-лист" "$out/пустой.json" > "$out/пустой-результат.json"
jq -e '."границы" == {"границы":[0],"границы-utf8":[0]}' "$out/пустой-результат.json" >/dev/null

reject 'Ограниченный лист Unicode' "$editor" "$read_sheet" "$root" "$legacy"
reject 'Ограниченный лист Unicode' "$editor" --прочитать-ограниченный-лист-unicode "$root" "$out/лист"
bash "$root/fuma/packages/правила-unicode/проверить-ограниченный-лист.sh" "$editor" "$legacy" "$out/прежний"
printf 'Проверены 267 скаляров, GB9c на стыке, точный перенос и отказ на байте 6.\n'
