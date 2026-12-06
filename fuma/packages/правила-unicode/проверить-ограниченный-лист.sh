#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && $2 == /* && $3 == /* ]]
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)
editor=$1
legacy=$2
out=$3
mkdir "$out"
create=--создать-ограниченный-лист-unicode
read_sheet=--прочитать-ограниченный-лист-unicode

input() {
  jq -n --arg text "$1" --argjson end "$2" '{
    "лист":"00000000-0000-0000-0000-000000000001",
    "текст":$text,"начало":0,"конец":$end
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
manifest() {
  (cd "$1" && find . -type f -print | LC_ALL=C sort | while IFS= read -r file; do shasum -a 256 "$file"; done)
}

input 'क््त' 1 > "$out/вход.json"
"$editor" "$create" "$root" "$out/лист" "$out/вход.json" > "$out/квитанция.json"
manifest "$out/лист" > "$out/лист.sha256"
"$editor" "$read_sheet" "$root" "$out/лист" | cmp - "$out/квитанция.json"
manifest "$out/лист" | cmp - "$out/лист.sha256"
jq -e '
  ."профиль"."версия" == "17.0.0" and
  ."профиль"."sha256Таблиц" == "3c14158fd0bf83e5aea17982f5065461f805591cd8f3badd2948ae445595158e" and
  ."профиль"."sha256Графа" == "db60316c18a6bb34e11cc028a9bab684ccbfa6f699c331f358a453a0133634ef" and
  ."границы" == {"границы":[0,4],"границы-utf8":[0,12]} and ."началоБайт" == 0 and ."конецБайт" == 12
' "$out/квитанция.json" >/dev/null

input '🛑‍🛑' 2 > "$out/неверная-выборка.json"
reject выборка "$editor" "$create" "$root" "$out/нет-выборки" "$out/неверная-выборка.json"
[[ ! -e "$out/нет-выборки" ]]
text=$(printf '%064d' 0)
input "$text" 64 > "$out/64.json"
"$editor" "$create" "$root" "$out/лист-64" "$out/64.json" > "$out/квитанция-64.json"
jq -e '."границы"."границы-utf8" == [range(0;65)] and ."конецБайт" == 64' "$out/квитанция-64.json" >/dev/null
input "${text}0" 64 > "$out/65.json"
reject предел "$editor" "$create" "$root" "$out/лист-65" "$out/65.json"
[[ ! -e "$out/лист-65" ]]

resources="$out/подмена/fuma/packages"
mkdir -p "$resources/история-версий" "$resources/правила-unicode"
cp "$root/fuma/packages/история-версий/переход.json" "$resources/история-версий/"
cp "$root/fuma/packages/правила-unicode/"{графемы,таблицы}.json "$resources/правила-unicode/"
for name in таблицы графемы; do
  file="$resources/правила-unicode/$name.json"
  printf '\n' >> "$file"
  reject отпечаток "$editor" "$read_sheet" "$out/подмена" "$out/лист"
  cp "$root/fuma/packages/правила-unicode/$name.json" "$file"
done
manifest "$out/лист" | cmp - "$out/лист.sha256"

manifest "$legacy" > "$out/прежний.sha256"
"$editor" --состояние-истории "$root" "$legacy" > "$out/прежнее-состояние.json"
"$editor" --проверить-повторы-версий "$root" "$legacy" > "$out/прежний-повтор.json"
jq -e '."версия" == 5 and ."графем" == 2 and ."начало" == 1 and ."конец" == 1' "$out/прежнее-состояние.json" >/dev/null
jq -e '."совпало" == 3 and ."версий" == 3 and ."ошибок" == 0 and ."расхождений" == 0' "$out/прежний-повтор.json" >/dev/null
reject 'История редактора FUMA' "$editor" --состояние-истории "$root" "$out/лист"
manifest "$legacy" | cmp - "$out/прежний.sha256"
printf 'Проверены ограниченный лист Unicode 17, отказы и три прежних повтора.\n'
